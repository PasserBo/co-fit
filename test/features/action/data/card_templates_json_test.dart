import 'dart:convert';
import 'dart:io';

import 'package:cofit/core/l10n/app_locale.dart';
import 'package:cofit/features/action/data/firebase_action_template_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// 检查官方卡数据本身(`firestore/card_templates.json`,SSOT)的多语言名字。
/// `flutter test` 的工作目录是仓库根。
void main() {
  final file = File('firestore/card_templates.json');
  final templates =
      ((jsonDecode(file.readAsStringSync())
                  as Map<String, dynamic>)['templates']
              as List)
          .cast<Map<String, dynamic>>();
  final languageTags = AppLocale.supported.map(AppLocale.tag).toList();

  // 平假名、片假名、汉字(含扩展 A)、全角符号。
  final cjk = RegExp(r'[　-ヿ㐀-䶿一-鿿＀-￯]');
  final kana = RegExp(r'[぀-ヿ]');

  test('一共 32 张卡,语言键是 en / ja / zh-Hans / zh-Hant', () {
    expect(templates, hasLength(32));
    expect(languageTags, ['en', 'ja', 'zh-Hans', 'zh-Hant']);
  });

  test('每张卡四种语言的名字都有,且不为空', () {
    for (final t in templates) {
      final id = t['id'];
      final names = t['names'];
      expect(names, isA<Map<String, dynamic>>(), reason: '$id 没有 names');
      for (final tag in languageTags) {
        final value = (names as Map<String, dynamic>)[tag];
        expect(value, isA<String>(), reason: '$id 缺少 $tag');
        expect((value as String).trim(), isNotEmpty, reason: '$id 的 $tag 为空');
        expect(value, value.trim(), reason: '$id 的 $tag 两端有空白');
      }
      expect(
        (names as Map<String, dynamic>).keys.toSet(),
        languageTags.toSet(),
        reason: '$id 的 names 有多余的键',
      );
    }
  });

  test('简体中文名与 name 相同(旧版 App 只认 name)', () {
    for (final t in templates) {
      expect(
        (t['names'] as Map<String, dynamic>)['zh-Hans'],
        t['name'],
        reason: '${t['id']}',
      );
    }
  });

  test('英文名里没有中日文字符', () {
    for (final t in templates) {
      final en = (t['names'] as Map<String, dynamic>)['en'] as String;
      expect(cjk.hasMatch(en), isFalse, reason: '${t['id']}: $en');
      expect(
        RegExp(r"^[A-Z][A-Za-z' -]*$").hasMatch(en),
        isTrue,
        reason: '${t['id']}: $en(首字母大写,只含字母、空格、连字符、撇号)',
      );
    }
  });

  test('中文名里没有假名;日文名、繁中名没有照抄英文', () {
    final latin = RegExp(r'[A-Za-z]');
    for (final t in templates) {
      final names = t['names'] as Map<String, dynamic>;
      final id = t['id'];
      expect(kana.hasMatch(names['zh-Hans'] as String), isFalse, reason: '$id');
      expect(kana.hasMatch(names['zh-Hant'] as String), isFalse, reason: '$id');
      expect(latin.hasMatch(names['ja'] as String), isFalse, reason: '$id');
      expect(
        latin.hasMatch(names['zh-Hant'] as String),
        isFalse,
        reason: '$id',
      );
    }
  });

  test('同一种语言里卡名不重复', () {
    for (final tag in languageTags) {
      final seen = <String, String>{};
      for (final t in templates) {
        final name = (t['names'] as Map<String, dynamic>)[tag] as String;
        expect(
          seen.containsKey(name),
          isFalse,
          reason: '$tag: ${t['id']} 与 ${seen[name]} 都叫 $name',
        );
        seen[name] = t['id'] as String;
      }
    }
  });

  test('App 按每种语言读出来的卡名就是数据里那一种', () {
    for (final t in templates) {
      final data = Map<String, dynamic>.of(t)..remove('id');
      for (final tag in languageTags) {
        final card = FirebaseActionTemplateRepository.cardFromData(
          t['id'] as String,
          data,
          languageTag: tag,
        );
        expect(card.name, (t['names'] as Map<String, dynamic>)[tag]);
      }
    }
  });
}
