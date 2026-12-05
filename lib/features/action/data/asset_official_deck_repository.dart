import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/entity/official_deck.dart';
import '../domain/official_card_name.dart';
import '../domain/official_deck_repository.dart';

/// 官方牌组从随 App 打包的 `firestore/deck_templates.json` 读(SSOT 就是这个文件)。
///
/// 牌组名按 [languageTag] 给的语言键取,规则与官方卡名相同([pickOfficialCardName])。
class AssetOfficialDeckRepository implements OfficialDeckRepository {
  AssetOfficialDeckRepository({
    required String Function() languageTag,
    AssetBundle? bundle,
  }) : _languageTag = languageTag,
       _bundle = bundle ?? rootBundle;

  static const assetPath = 'firestore/deck_templates.json';

  final String Function() _languageTag;
  final AssetBundle _bundle;

  @override
  Future<List<OfficialDeck>> getOfficialDecks() async {
    final raw = await _bundle.loadString(assetPath);
    return decksFromJson(raw, languageTag: _languageTag());
  }

  /// 清单原文 → 官方牌组。不碰资源包,测试直接喂字符串。
  ///
  /// 缺 id、没有可用的卡 id 的条目跳过(不让一条坏数据挡住整份清单)。
  static List<OfficialDeck> decksFromJson(
    String raw, {
    required String languageTag,
  }) {
    final root = jsonDecode(raw);
    final list = root is Map ? root['decks'] : null;
    if (list is! List) {
      return const [];
    }
    final decks = <OfficialDeck>[];
    for (final item in list) {
      if (item is! Map) {
        continue;
      }
      final id = item['id'];
      final legacyName = item['name'];
      final cardIds = item['cardIds'];
      if (id is! String ||
          id.isEmpty ||
          legacyName is! String ||
          cardIds is! List) {
        continue;
      }
      final ids = cardIds.whereType<String>().toList(growable: false);
      if (ids.isEmpty) {
        continue;
      }
      decks.add(
        OfficialDeck(
          id: id,
          name: pickOfficialCardName(
            names: item['names'],
            languageTag: languageTag,
            legacyName: legacyName,
          ),
          cardIds: ids,
          seed: item['seed'] == true,
        ),
      );
    }
    return decks;
  }
}
