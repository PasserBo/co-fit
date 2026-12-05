import 'dart:convert';
import 'dart:io';

import 'package:cofit/core/l10n/app_locale.dart';
import 'package:cofit/features/action/data/firebase_action_template_repository.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/avatar/presentation/renderer/motion_clip_library.dart';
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

  test('一共 40 张卡,语言键是 en / ja / zh-Hans / zh-Hant', () {
    expect(templates, hasLength(40));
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

  group('专属动作(change complete-motion-clips)', () {
    test('每张官方卡都指定了 App 认识的动作,且动作的类型与卡的类型一致', () {
      final exercises = MotionClipLibrary.exercises.map((c) => c.id).toSet();
      for (final t in templates) {
        final id = t['id'];
        final motionId = t['motionId'];
        expect(motionId, isA<String>(), reason: '$id 没有 motionId:官方卡必须有专属动作');
        expect(
          exercises,
          contains(motionId),
          reason: '$id 的动作 $motionId App 不认识(先做动作再上架)',
        );
        expect(
          MotionClipLibrary.typeOf[motionId],
          ActionType.fromRaw(t['type'] as String),
          reason: '$id 的动作 $motionId 类型与卡不一致',
        );
      }
    });

    test('除了共用走路的两张卡,每张卡的动作都不一样', () {
      final byMotion = <String, List<String>>{};
      for (final t in templates) {
        byMotion
            .putIfAbsent(t['motionId'] as String, () => [])
            .add(t['id'] as String);
      }
      final shared = {
        for (final entry in byMotion.entries)
          if (entry.value.length > 1) entry.key: entry.value,
      };
      expect(shared, {
        'walk': ['march', 'walk_break'],
      });
    });
  });

  group('场景标签(docs/default_card_templates.md §2b)', () {
    final root = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final vocabulary = (root['tagVocabulary'] as List).cast<String>();

    void expectValidTags(Map<String, dynamic> t, String where) {
      final id = t['id'];
      final tags = t['tags'];
      expect(
        tags,
        isA<List<dynamic>>(),
        reason: '$where $id 没有 tags(没有标签就写 [])',
      );
      final list = (tags as List).cast<String>();
      for (final tag in list) {
        expect(vocabulary, contains(tag), reason: '$where $id 的标签 $tag 不在词表里');
      }
      expect(list.toSet(), hasLength(list.length), reason: '$where $id 的标签重复');
      final ordered = [
        ...list,
      ]..sort((a, b) => vocabulary.indexOf(a).compareTo(vocabulary.indexOf(b)));
      expect(list, ordered, reason: '$where $id 的标签要按词表顺序');
    }

    test('词表就是这 5 个(改词表要同时改 §2b 的判定标准)', () {
      expect(vocabulary, ['quiet', 'desk', 'no_sweat', 'bed', 'walk']);
    });

    test('每张卡都有 tags,只用词表里的值、不重复、按词表顺序', () {
      for (final t in templates) {
        expectValidTags(t, '模板');
      }
    });

    test('App 读出来的标签就是数据里那些', () {
      for (final t in templates) {
        final card = FirebaseActionTemplateRepository.cardFromData(
          t['id'] as String,
          Map<String, dynamic>.of(t)..remove('id'),
          languageTag: 'en',
        );
        expect(
          card.tags.map((tag) => tag.key),
          t['tags'],
          reason: '${t['id']}',
        );
      }
    });

    test('正式卡不带草稿字段 draft', () {
      for (final t in templates) {
        expect(t.containsKey('draft'), isFalse, reason: '${t['id']}');
      }
    });

    test('草稿卡:id 与卡名不和正式卡冲突,四语齐全,标签合法,写了动作计划', () {
      final draftsFile = File('firestore/card_template_drafts.json');
      if (!draftsFile.existsSync()) {
        return;
      }
      final drafts =
          ((jsonDecode(draftsFile.readAsStringSync())
                      as Map<String, dynamic>)['drafts']
                  as List)
              .cast<Map<String, dynamic>>();
      final officialIds = templates.map((t) => t['id']).toSet();
      final officialNames = {
        for (final tag in languageTags)
          tag: {
            for (final t in templates)
              (t['names'] as Map<String, dynamic>)[tag] as String,
          },
      };
      final draftIds = <Object?>{};
      for (final t in drafts) {
        final id = t['id'];
        expect(officialIds, isNot(contains(id)), reason: '草稿 $id 与正式卡同 id');
        expect(draftIds.add(id), isTrue, reason: '草稿 $id 重复');
        final names = t['names'] as Map<String, dynamic>;
        expect(names.keys.toSet(), languageTags.toSet(), reason: '草稿 $id');
        for (final tag in languageTags) {
          final name = names[tag] as String;
          expect(name.trim(), isNotEmpty, reason: '草稿 $id 的 $tag');
          expect(
            officialNames[tag],
            isNot(contains(name)),
            reason: '草稿 $id 的 $tag 名「$name」与正式卡重名',
          );
        }
        expect(names['zh-Hans'], t['name'], reason: '草稿 $id');
        expectValidTags(t, '草稿');
        final plan = (t['draft'] as Map<String, dynamic>?)?['motionPlan'];
        expect(plan, isA<String>(), reason: '草稿 $id 缺少 draft.motionPlan');
        expect((plan as String).trim(), isNotEmpty, reason: '草稿 $id');
      }
    });
  });
}
