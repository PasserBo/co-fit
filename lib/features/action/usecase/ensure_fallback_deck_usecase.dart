import '../domain/action_deck_repository.dart';
import '../domain/entity/action_deck.dart';
import '../domain/entity/action_template_card.dart';
import '../domain/entity/official_deck.dart';
import '../domain/playable_deck.dart';

/// 新用户不再复制任何牌组:手牌直接是默认官方牌组(`resolveActiveDeck` 第 4 步),
/// 什么都不用写(add-official-decks T12)。
///
/// 只有一种情况要写:卡已经读到、用户自己一副牌组都没有、而默认官方牌组里
/// 一张卡都对不上线上的卡(清单读不到、线上是很旧的卡集)。这时建一副
/// 「前几张卡」的兜底牌组(固定 id `deck_1`)并设为手牌,保证进房间时手里有牌。
class EnsureFallbackDeckUsecase {
  EnsureFallbackDeckUsecase(this._repository, {required this.fallbackDeckName});

  /// 兜底牌组的名字(给人看的文字,由接线处按系统语言取)。
  final String fallbackDeckName;

  /// 兜底牌组最多放几张卡。
  static const fallbackDeckSize = 5;

  static const fallbackDeckId = 'deck_1';

  final ActionDeckRepository _repository;

  Future<void> execute({
    required List<ActionTemplateCard> cards,
    required List<OfficialDeck> officialDecks,
  }) async {
    if (cards.isEmpty) {
      return;
    }
    final available = {for (final card in cards) card.id};
    final defaultDeck = defaultOfficialDeck(officialDecks);
    if (defaultDeck != null && defaultDeck.cardIds.any(available.contains)) {
      return;
    }
    if ((await _repository.getDecks()).isNotEmpty) {
      return;
    }
    await _repository.createDeck(
      ActionDeck(
        id: fallbackDeckId,
        name: fallbackDeckName,
        cardIds: cards
            .take(fallbackDeckSize)
            .map((card) => card.id)
            .toList(growable: false),
      ),
    );
    await _repository.setActiveDeckId(fallbackDeckId);
  }
}
