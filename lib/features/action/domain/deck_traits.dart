import 'entity/action_template_card.dart';
import 'entity/action_type.dart';
import 'entity/card_scene_tag.dart';

/// 一副牌组的「性格」:几张、约多久、共有哪些场景、四种类型各几张。
/// 牌组行的性格一行、牌组详情与组牌页的统计都从这里取。
class DeckTraits {
  const DeckTraits({
    required this.cardCount,
    required this.totalSec,
    required this.commonTags,
    required this.typeCounts,
  });

  /// 能关联到的卡的张数(线上已经没有的卡不算)。
  final int cardCount;
  final int totalSec;

  /// 每一张卡都带的场景标签,按词表顺序。一张卡都没有或有一张自建卡时为空。
  final List<CardSceneTag> commonTags;

  /// 每种类型几张,四种类型都在(没有的为 0)。
  final Map<ActionType, int> typeCounts;

  /// 约几分钟(四舍五入,至少 1;没有卡为 0)。
  int get approxMinutes {
    if (totalSec <= 0) {
      return 0;
    }
    final minutes = (totalSec / 60).round();
    return minutes < 1 ? 1 : minutes;
  }
}

DeckTraits deckTraitsOf(List<ActionTemplateCard> cards) {
  final typeCounts = {for (final type in ActionType.values) type: 0};
  var totalSec = 0;
  Set<CardSceneTag>? common;
  for (final card in cards) {
    typeCounts[card.type] = typeCounts[card.type]! + 1;
    totalSec += card.defaultDurationSec;
    final tags = card.tags.toSet();
    common = common == null ? tags : common.intersection(tags);
  }
  final shared = common ?? const <CardSceneTag>{};
  return DeckTraits(
    cardCount: cards.length,
    totalSec: totalSec,
    commonTags: [
      for (final tag in CardSceneTag.values)
        if (shared.contains(tag)) tag,
    ],
    typeCounts: typeCounts,
  );
}

/// 牌组里能关联到的卡,按牌组顺序(线上已经没有的 id 跳过,重复的照留)。
List<ActionTemplateCard> cardsOfDeck(
  Iterable<String> cardIds,
  Map<String, ActionTemplateCard> cardsById,
) {
  return [
    for (final id in cardIds)
      if (cardsById[id] != null) cardsById[id]!,
  ];
}
