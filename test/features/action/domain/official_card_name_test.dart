import 'package:cofit/core/l10n/app_locale.dart';
import 'package:cofit/features/action/domain/entity/action_source.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/domain/official_card_name.dart';
import 'package:flutter_test/flutter_test.dart';

const _names = <String, dynamic>{
  'en': 'Push-up',
  'ja': '腕立て伏せ',
  'zh-Hans': '俯卧撑',
  'zh-Hant': '伏地挺身',
};

String _pick(Object? names, String languageTag) => pickOfficialCardName(
  names: names,
  languageTag: languageTag,
  legacyName: '俯卧撑',
);

ActionTemplateCard _card(
  String id,
  String name, {
  ActionSource source = ActionSource.official,
}) => ActionTemplateCard(
  id: id,
  name: name,
  type: ActionType.strength,
  rawType: 'strength',
  source: source,
  ablyActionId: id,
  defaultDurationSec: 60,
);

void main() {
  group('pickOfficialCardName', () {
    test('四种语言各取各的名字', () {
      expect(_pick(_names, 'en'), 'Push-up');
      expect(_pick(_names, 'ja'), '腕立て伏せ');
      expect(_pick(_names, 'zh-Hans'), '俯卧撑');
      expect(_pick(_names, 'zh-Hant'), '伏地挺身');
    });

    test('语言键就是 AppLocale.tag 给的那四种', () {
      for (final locale in AppLocale.supported) {
        expect(_names.containsKey(AppLocale.tag(locale)), isTrue);
      }
      expect(
        officialCardNameFallbackLanguage,
        AppLocale.tag(AppLocale.fallback),
      );
    });

    test('当前语言缺译 → 英文名', () {
      final names = {'en': 'Push-up', 'zh-Hans': '俯卧撑'};
      expect(_pick(names, 'ja'), 'Push-up');
      expect(_pick(names, 'zh-Hant'), 'Push-up');
    });

    test('当前语言的值是空串 / 不是字符串 → 英文名', () {
      expect(_pick({'en': 'Push-up', 'ja': '  '}, 'ja'), 'Push-up');
      expect(_pick({'en': 'Push-up', 'ja': 3}, 'ja'), 'Push-up');
    });

    test('当前语言和英文都没有 → 旧的 name', () {
      expect(_pick({'zh-Hant': '伏地挺身'}, 'ja'), '俯卧撑');
      expect(_pick(<String, dynamic>{}, 'en'), '俯卧撑');
    });

    test('没有 names(旧数据 / 线上还没更新)→ 旧的 name', () {
      expect(_pick(null, 'en'), '俯卧撑');
      expect(_pick(null, 'zh-Hans'), '俯卧撑');
    });

    test('names 类型不对 → 旧的 name,不抛错', () {
      expect(_pick('Push-up', 'en'), '俯卧撑');
      expect(_pick(['Push-up'], 'en'), '俯卧撑');
      expect(_pick(42, 'en'), '俯卧撑');
    });

    test('不认识的语言键 → 英文名', () {
      expect(_pick(_names, 'ko'), 'Push-up');
    });

    test('名字两端的空白会去掉', () {
      expect(_pick({'en': ' Push-up '}, 'en'), 'Push-up');
    });

    test('Firestore 给的 Map<Object?, Object?> 也认', () {
      final Map<Object?, Object?> names = {'en': 'Push-up', 'ja': '腕立て伏せ'};
      expect(_pick(names, 'ja'), '腕立て伏せ');
    });
  });

  group('localizedOfficialCardName(别人打出的卡)', () {
    // 本机是日文:官方卡的名字已经是日文。
    final cards = [
      _card('squat', 'スクワット'),
      _card('pushup', '腕立て伏せ'),
      _card('my_custom', '朝のストレッチ', source: ActionSource.custom),
    ];

    test('本机有这张官方卡 → 用本机语言的名字,不用对方带来的', () {
      expect(
        localizedOfficialCardName(
          cards: cards,
          templateId: 'squat',
          nameFromSender: 'Squat',
        ),
        'スクワット',
      );
    });

    test('对方没带名字(旧客户端)也能补上本机的名字', () {
      expect(
        localizedOfficialCardName(
          cards: cards,
          templateId: 'pushup',
          nameFromSender: null,
        ),
        '腕立て伏せ',
      );
    });

    test('本机找不到这个 id(对方的自建卡)→ 用对方带来的名字', () {
      expect(
        localizedOfficialCardName(
          cards: cards,
          templateId: 'their_custom_card',
          nameFromSender: 'Desk stretch',
        ),
        'Desk stretch',
      );
    });

    test('id 撞上本机的自建卡 → 不认,用对方带来的名字', () {
      expect(
        localizedOfficialCardName(
          cards: cards,
          templateId: 'my_custom',
          nameFromSender: 'Desk stretch',
        ),
        'Desk stretch',
      );
    });

    test('没有 id / 本机还没读到官方卡 → 用对方带来的名字', () {
      expect(
        localizedOfficialCardName(
          cards: cards,
          templateId: null,
          nameFromSender: 'Squat',
        ),
        'Squat',
      );
      expect(
        localizedOfficialCardName(
          cards: cards,
          templateId: '',
          nameFromSender: 'Squat',
        ),
        'Squat',
      );
      expect(
        localizedOfficialCardName(
          cards: const [],
          templateId: 'squat',
          nameFromSender: 'Squat',
        ),
        'Squat',
      );
    });

    test('都没有 → null,调用方自己决定显示什么', () {
      expect(
        localizedOfficialCardName(
          cards: const [],
          templateId: null,
          nameFromSender: null,
        ),
        isNull,
      );
    });
  });
}
