import '../domain/action_deck_repository.dart';
import '../domain/deck_ref.dart';
import '../domain/entity/action_deck.dart';
import '../domain/entity/action_template_card.dart';

/// G3 stub:内存牌组仓库。
/// 用真实模板卡的 id 播种示例牌组,保证 UI 能关联出卡片;无卡时返回空列表。
/// 示例牌组的名字只是占位([seedNames],测试 / 预览用),不是给用户看的文案。
class InMemoryActionDeckRepository implements ActionDeckRepository {
  InMemoryActionDeckRepository({
    List<ActionTemplateCard> seedCards = const [],
    List<String> seedNames = defaultSeedNames,
  }) : assert(seedNames.length == _seedSizes.length),
       _decks = List.of(_seedDecks(seedCards, seedNames)) {
    _activeDeckId = _decks.isEmpty ? null : _decks.first.id;
  }

  static const defaultSeedNames = ['Deck 1', 'Deck 2', 'Deck 3'];
  static const _seedSizes = [5, 4, 3];

  final List<ActionDeck> _decks;
  String? _activeDeckId;

  static List<ActionDeck> _seedDecks(
    List<ActionTemplateCard> cards,
    List<String> names,
  ) {
    if (cards.isEmpty) {
      return const [];
    }
    return List.generate(_seedSizes.length, (i) {
      final cardIds = List.generate(
        _seedSizes[i],
        (j) => cards[(i * 2 + j) % cards.length].id,
      );
      return ActionDeck(id: 'deck_${i + 1}', name: names[i], cardIds: cardIds);
    });
  }

  @override
  Future<List<ActionDeck>> getDecks() async => List.unmodifiable(_decks);

  @override
  Future<void> createDeck(ActionDeck deck) async {
    _decks.removeWhere((existing) => existing.id == deck.id);
    _decks.add(deck);
  }

  @override
  Future<void> updateDeck(ActionDeck deck) async {
    final index = _decks.indexWhere((existing) => existing.id == deck.id);
    if (index < 0) {
      throw StateError('Deck not found: ${deck.id}');
    }
    _decks[index] = deck;
  }

  @override
  Future<void> deleteDeck(String deckId) async {
    _decks.removeWhere((existing) => existing.id == deckId);
    if (_activeDeckId == deckId) {
      _activeDeckId = null;
    }
  }

  @override
  Future<String?> getActiveDeckId() async => _activeDeckId;

  @override
  Future<void> setActiveDeckId(String? deckId) async {
    if (deckId == null) {
      _activeDeckId = null;
      return;
    }
    if (officialDeckIdOfRef(deckId) != null ||
        _decks.any((deck) => deck.id == deckId)) {
      _activeDeckId = deckId;
    }
  }
}
