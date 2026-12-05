import 'dart:convert';
import 'dart:io';

import 'package:cofit/core/l10n/app_locale.dart';
import 'package:cofit/features/action/data/asset_official_deck_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// 检查官方牌组数据本身(`firestore/deck_templates.json`,SSOT,随 App 打包)。
/// `flutter test` 的工作目录是仓库根。
void main() {
  final raw = File(AssetOfficialDeckRepository.assetPath).readAsStringSync();
  final decks = ((jsonDecode(raw) as Map<String, dynamic>)['decks'] as List)
      .cast<Map<String, dynamic>>();
  final cards =
      ((jsonDecode(File('firestore/card_templates.json').readAsStringSync())
                  as Map<String, dynamic>)['templates']
              as List)
          .cast<Map<String, dynamic>>();
  final cardsById = {for (final c in cards) c['id'] as String: c};
  final languageTags = AppLocale.supported.map(AppLocale.tag).toList();

  test('清单已登记为随 App 打包的资源', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- ${AssetOfficialDeckRepository.assetPath}'));
  });

  test('id 不重复;四种语言的名字都有、不为空、同一种语言里不重名', () {
    final ids = <String>{};
    final seen = {for (final tag in languageTags) tag: <String>{}};
    for (final deck in decks) {
      final id = deck['id'] as String;
      expect(ids.add(id), isTrue, reason: '重复 id $id');
      final names = deck['names'] as Map<String, dynamic>;
      expect(names.keys.toSet(), languageTags.toSet(), reason: id);
      for (final tag in languageTags) {
        final name = names[tag] as String;
        expect(name.trim(), isNotEmpty, reason: '$id 的 $tag');
        expect(name, name.trim(), reason: '$id 的 $tag 两端有空白');
        expect(seen[tag]!.add(name), isTrue, reason: '$tag 里「$name」重名');
      }
      expect(names['zh-Hans'], deck['name'], reason: id);
    }
  });

  test('每副牌只用正式的官方卡,且不放要哑铃 / 跳绳的卡', () {
    for (final deck in decks) {
      final id = deck['id'];
      final cardIds = (deck['cardIds'] as List).cast<String>();
      expect(cardIds, isNotEmpty, reason: '$id');
      for (final cardId in cardIds) {
        final card = cardsById[cardId];
        expect(card, isNotNull, reason: '$id 用了不存在的卡 $cardId');
        expect(
          const ['dumbbell', 'rope'],
          isNot(contains(card!['equipment'])),
          reason: '$id 里的 $cardId 要器械',
        );
      }
    }
  });

  test('至少一副播种给新用户;默认手牌(第一副播种的)全是不用垫子、安静的卡', () {
    final seeded = decks.where((d) => d['seed'] == true).toList();
    expect(seeded, isNotEmpty);
    for (final deck in decks) {
      expect(deck['seed'], isA<bool>(), reason: '${deck['id']}');
    }
    for (final cardId in (seeded.first['cardIds'] as List).cast<String>()) {
      final card = cardsById[cardId]!;
      expect(card['equipment'], 'none', reason: cardId);
      expect(card['tags'], contains('quiet'), reason: cardId);
    }
  });

  test('App 按每种语言读出来的牌组就是数据里那一种', () {
    for (final tag in languageTags) {
      final parsed = AssetOfficialDeckRepository.decksFromJson(
        raw,
        languageTag: tag,
      );
      expect(parsed.map((d) => d.id), decks.map((d) => d['id']));
      for (var i = 0; i < decks.length; i++) {
        expect(parsed[i].name, (decks[i]['names'] as Map)[tag]);
        expect(parsed[i].cardIds, decks[i]['cardIds']);
        expect(parsed[i].seed, decks[i]['seed']);
      }
    }
  });

  test('坏数据不抛错:缺字段的条目跳过,不是清单就给空', () {
    expect(
      AssetOfficialDeckRepository.decksFromJson('[]', languageTag: 'en'),
      isEmpty,
    );
    final parsed = AssetOfficialDeckRepository.decksFromJson(
      jsonEncode({
        'decks': [
          {'id': 'no_cards', 'name': '空', 'cardIds': <String>[]},
          {
            'name': '没有 id',
            'cardIds': ['squat'],
          },
          'not a map',
          {
            'id': 'ok',
            'name': '好的',
            'cardIds': ['squat', 3],
          },
        ],
      }),
      languageTag: 'ja',
    );
    expect(parsed, hasLength(1));
    expect(parsed.single.id, 'ok');
    // 没有 names → 用 name;没有 seed → 不播种
    expect(parsed.single.name, '好的');
    expect(parsed.single.cardIds, ['squat']);
    expect(parsed.single.seed, isFalse);
  });
}
