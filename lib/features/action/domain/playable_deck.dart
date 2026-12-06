import 'deck_ref.dart';
import 'entity/action_deck.dart';
import 'entity/official_deck.dart';

/// 能当手牌的一副牌组:用户自己的,或官方的。
///
/// 纯派生的读模型,不存储。显示名要语言与编号,由 presentation 按
/// `deckDisplayNames` / [OfficialDeck.name] 取,不放在这里。
class PlayableDeck {
  PlayableDeck.mine(ActionDeck deck)
    : ref = deck.id,
      mine = deck,
      official = null;

  PlayableDeck.official(OfficialDeck deck)
    : ref = officialDeckRef(deck.id),
      mine = null,
      official = deck;

  /// 写进 `activeDeckId` 的值。
  final String ref;
  final ActionDeck? mine;
  final OfficialDeck? official;

  bool get isOfficial => official != null;

  /// 原样的卡 id(可能含线上已经没有的卡,显示时再过滤)。
  List<String> get cardIds => mine?.cardIds ?? official!.cardIds;

  /// 官方牌组自己的 id,或我的副本记下的来源;都没有为 null。
  String? get basedOnOfficialId => official?.id ?? mine?.officialDeckId;

  @override
  bool operator ==(Object other) =>
      other is PlayableDeck &&
      other.ref == ref &&
      other.mine == mine &&
      other.official == official;

  @override
  int get hashCode => Object.hash(ref, mine, official);
}

/// 新用户默认用的官方牌组:清单里第一副 `seed` 为 true 的;没有就第一副;清单为空为 null。
OfficialDeck? defaultOfficialDeck(List<OfficialDeck> officialDecks) {
  for (final deck in officialDecks) {
    if (deck.seed) {
      return deck;
    }
  }
  return officialDecks.isEmpty ? null : officialDecks.first;
}

/// 按 `activeDeckId` 解析出手牌牌组(design.md §1):
///
/// 1. 指向官方牌组且清单里有 → 它;
/// 2. 指向我的牌组且找得到 → 它;
/// 3. 否则我的牌组不为空 → 第一副(旧用户的行为不变);
/// 4. 否则 → [defaultOfficialDeck](新用户什么都不用写)。
PlayableDeck? resolveActiveDeck({
  required String? activeRef,
  required List<ActionDeck> myDecks,
  required List<OfficialDeck> officialDecks,
}) {
  final officialId = officialDeckIdOfRef(activeRef);
  if (officialId != null) {
    for (final deck in officialDecks) {
      if (deck.id == officialId) {
        return PlayableDeck.official(deck);
      }
    }
  } else if (activeRef != null) {
    for (final deck in myDecks) {
      if (deck.id == activeRef) {
        return PlayableDeck.mine(deck);
      }
    }
  }
  if (myDecks.isNotEmpty) {
    return PlayableDeck.mine(myDecks.first);
  }
  final fallback = defaultOfficialDeck(officialDecks);
  return fallback == null ? null : PlayableDeck.official(fallback);
}

/// 按引用找牌组(我的或官方);找不到为 null。
PlayableDeck? playableDeckOfRef({
  required String ref,
  required List<ActionDeck> myDecks,
  required List<OfficialDeck> officialDecks,
}) {
  final officialId = officialDeckIdOfRef(ref);
  if (officialId != null) {
    for (final deck in officialDecks) {
      if (deck.id == officialId) {
        return PlayableDeck.official(deck);
      }
    }
    return null;
  }
  for (final deck in myDecks) {
    if (deck.id == ref) {
      return PlayableDeck.mine(deck);
    }
  }
  return null;
}
