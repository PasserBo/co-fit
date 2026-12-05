import 'package:cofit/features/action/data/firebase_action_template_repository.dart';
import 'package:cofit/features/action/domain/entity/action_source.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:flutter_test/flutter_test.dart';

/// `card_templates/{id}` 文档的内容(与 `firestore/card_templates.json` 同形状,不含 id)。
Map<String, dynamic> _doc({Object? names = _allNames}) => {
  'name': '俯卧撑',
  'names': ?names,
  'type': 'strength',
  'ablyActionId': 'pushup',
  'defaultDurationSec': 45,
  'intensityBaseline': {
    'label': '挑战',
    'amounts': [
      {'kind': 'reps', 'value': 10, 'unit': '个'},
    ],
  },
  'equipment': 'mat',
  'order': 30,
  'motionId': 'pushup',
};

const _allNames = <String, dynamic>{
  'en': 'Push-up',
  'ja': '腕立て伏せ',
  'zh-Hans': '俯卧撑',
  'zh-Hant': '伏地挺身',
};

String _nameIn(String languageTag, {Object? names = _allNames}) =>
    FirebaseActionTemplateRepository.cardFromData(
      'pushup',
      _doc(names: names),
      languageTag: languageTag,
    ).name;

void main() {
  group('FirebaseActionTemplateRepository.cardFromData', () {
    test('卡名按语言键取', () {
      expect(_nameIn('en'), 'Push-up');
      expect(_nameIn('ja'), '腕立て伏せ');
      expect(_nameIn('zh-Hans'), '俯卧撑');
      expect(_nameIn('zh-Hant'), '伏地挺身');
    });

    test('某张卡没有日文名 → 英文名', () {
      expect(
        _nameIn('ja', names: {'en': 'Push-up', 'zh-Hans': '俯卧撑'}),
        'Push-up',
      );
    });

    test('旧数据没有 names → 用 name', () {
      expect(_nameIn('en', names: null), '俯卧撑');
      expect(_doc(names: null).containsKey('names'), isFalse);
    });

    test('names 不是 map → 用 name,不抛错', () {
      expect(_nameIn('en', names: 'Push-up'), '俯卧撑');
      expect(_nameIn('ja', names: 7), '俯卧撑');
    });

    test('其余字段不受语言影响', () {
      final en = FirebaseActionTemplateRepository.cardFromData(
        'pushup',
        _doc(),
        languageTag: 'en',
      );
      expect(en.id, 'pushup');
      expect(en.type, ActionType.strength);
      expect(en.rawType, 'strength');
      expect(en.source, ActionSource.official);
      expect(en.ablyActionId, 'pushup');
      expect(en.defaultDurationSec, 45);
      expect(en.motionId, 'pushup');
      expect(en.order, 30);
      // 强度标签与量照旧存中文值,显示时再映射(不在这里换)。
      expect(en.intensityLabel, '挑战');
      expect(en.amounts.single.unit, '个');
    });

    test('name 仍是必填:缺了照旧报错(旧版 App 只认它)', () {
      final data = _doc()..remove('name');
      expect(
        () => FirebaseActionTemplateRepository.cardFromData(
          'pushup',
          data,
          languageTag: 'en',
        ),
        throwsStateError,
      );
    });
  });
}
