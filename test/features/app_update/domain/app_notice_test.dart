import 'package:cofit/features/app_update/domain/app_notice.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppNotice.parse', () {
    test('完整的一条公告', () {
      final notice = AppNotice.parse(
        '{"id":"2026-12-20-sync","text":{"en":"Sync issue","zh-Hans":"同步出了点问题"},'
        '"url":"https://example.com/status"}',
      );
      expect(notice, isNotNull);
      expect(notice!.id, '2026-12-20-sync');
      expect(notice.texts, {'en': 'Sync issue', 'zh-Hans': '同步出了点问题'});
      expect(notice.url, Uri.parse('https://example.com/status'));
    });

    test('空串 / 只有空白 → 没有公告', () {
      expect(AppNotice.parse(''), isNull);
      expect(AppNotice.parse('   '), isNull);
    });

    test('不是 JSON / 不是对象 → 没有公告', () {
      expect(AppNotice.parse('hello'), isNull);
      expect(AppNotice.parse('["a"]'), isNull);
      expect(AppNotice.parse('{"id":'), isNull);
    });

    test('没有 id / id 为空 → 没有公告', () {
      expect(AppNotice.parse('{"text":{"en":"x"}}'), isNull);
      expect(AppNotice.parse('{"id":"  ","text":{"en":"x"}}'), isNull);
      expect(AppNotice.parse('{"id":3,"text":{"en":"x"}}'), isNull);
    });

    test('一种语言的正文都没有 → 没有公告', () {
      expect(AppNotice.parse('{"id":"a"}'), isNull);
      expect(AppNotice.parse('{"id":"a","text":{}}'), isNull);
      expect(AppNotice.parse('{"id":"a","text":{"en":"  "}}'), isNull);
      expect(AppNotice.parse('{"id":"a","text":"hi"}'), isNull);
    });

    test('正文里不是字符串的语言被忽略', () {
      final notice = AppNotice.parse('{"id":"a","text":{"en":"x","ja":1}}');
      expect(notice!.texts, {'en': 'x'});
    });

    test('链接只认 https;其他当作没有链接,公告照常', () {
      expect(
        AppNotice.parse(
          '{"id":"a","text":{"en":"x"},"url":"http://e.com"}',
        )!.url,
        isNull,
      );
      expect(
        AppNotice.parse(
          '{"id":"a","text":{"en":"x"},"url":"javascript:1"}',
        )!.url,
        isNull,
      );
      expect(
        AppNotice.parse('{"id":"a","text":{"en":"x"},"url":42}')!.url,
        isNull,
      );
      expect(AppNotice.parse('{"id":"a","text":{"en":"x"}}')!.url, isNull);
    });
  });

  group('textFor', () {
    final notice = AppNotice.parse(
      '{"id":"a","text":{"en":"English","zh-Hans":"简体"}}',
    )!;

    test('有这种语言 → 用它', () {
      expect(notice.textFor('zh-Hans'), '简体');
    });

    test('没有这种语言 → 英文', () {
      expect(notice.textFor('ja'), 'English');
    });

    test('英文也没有 → 不显示', () {
      final zhOnly = AppNotice.parse('{"id":"b","text":{"zh-Hans":"简体"}}')!;
      expect(zhOnly.textFor('ja'), isNull);
    });
  });
}
