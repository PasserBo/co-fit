import '../domain/action_deck_repository.dart';
import '../domain/entity/action_deck.dart';
import '../domain/entity/action_template_card.dart';
import '../domain/entity/official_deck.dart';

/// 首启播种牌组。幂等:已有任何牌组则不再播种;固定 deck id(`deck_1`、`deck_2`…)。
///
/// 播种哪几副、叫什么、放哪些卡,都来自官方牌组清单([officialDecks],
/// `firestore/deck_templates.json` 里 `seed` 为 true 的那些,按清单顺序;
/// 第一副成为默认手牌)。名字是播种那一刻系统语言的名字,
/// 写进去之后就是用户自己的内容,不再跟语言变。
///
/// 线上缺卡时跳过该 id;某副牌一张卡都不在线上就不播种这副。
/// 一副都播不出来(清单读不到、线上是很旧的卡集)时退回一副「前几张卡」的牌组,
/// 保证新用户进房间时手里有牌。
class SeedDefaultDecksUsecase {
  SeedDefaultDecksUsecase(this._repository, {required this.fallbackDeckName});

  /// 兜底牌组的名字(给人看的文字,由接线处按系统语言取)。
  final String fallbackDeckName;

  /// 兜底牌组最多放几张卡。
  static const fallbackDeckSize = 5;

  final ActionDeckRepository _repository;

  Future<void> execute({
    required List<ActionTemplateCard> cards,
    required List<OfficialDeck> officialDecks,
  }) async {
    if (cards.isEmpty) {
      return;
    }
    final existing = await _repository.getDecks();
    if (existing.isNotEmpty) {
      return;
    }

    final available = cards.map((c) => c.id).toSet();
    final seeds = <({String name, List<String> cardIds})>[
      for (final deck in officialDecks)
        if (deck.seed)
          (
            name: deck.name,
            cardIds: deck.cardIds
                .where(available.contains)
                .toList(growable: false),
          ),
    ].where((seed) => seed.cardIds.isNotEmpty).toList();

    if (seeds.isEmpty) {
      seeds.add((
        name: fallbackDeckName,
        cardIds: cards
            .take(fallbackDeckSize)
            .map((c) => c.id)
            .toList(growable: false),
      ));
    }

    for (var i = 0; i < seeds.length; i++) {
      await _repository.createDeck(
        ActionDeck(
          id: 'deck_${i + 1}',
          name: seeds[i].name,
          cardIds: seeds[i].cardIds,
        ),
      );
    }

    final activeDeckId = await _repository.getActiveDeckId();
    if (activeDeckId == null) {
      await _repository.setActiveDeckId('deck_1');
    }
  }
}
