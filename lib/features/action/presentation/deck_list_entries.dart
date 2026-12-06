import '../../../core/l10n/l10n.dart';
import '../domain/deck_display_name.dart';
import '../domain/deck_traits.dart';
import '../domain/entity/action_template_card.dart';
import '../domain/playable_deck.dart';
import 'deck_texts.dart';
import 'widget/deck_list_body.dart';

/// 一副牌组 → 牌组段的一行(牌库「牌组」段与房间的「全部牌组」共用)。
DeckListEntry deckListEntryOf(
  AppLocalizations l10n,
  PlayableDeck deck, {
  required Map<String, ActionTemplateCard> cardsById,
  required Map<String, DeckDisplayName> myNames,
}) {
  final cards = cardsOfDeck(deck.cardIds, cardsById);
  final traits = deckTraitsOf(cards);
  return DeckListEntry(
    ref: deck.ref,
    name: playableDeckNameText(l10n, deck, myNames),
    cardCount: traits.cardCount,
    traits: deckTraitsText(l10n, traits),
    accentType: cards.isEmpty ? null : cards.first.type,
  );
}
