import 'entity/action_source.dart';
import 'entity/action_template_card.dart';

/// 牌库「卡牌」段的来源筛选:一次选一个,默认全部(redesign-deck-flows)。
enum CardSourceFilter { all, official, mine }

/// 符合来源筛选的卡,保持原顺序。和场景筛选(`cardsMatchingScenes`)叠加时先后都行。
List<ActionTemplateCard> cardsMatchingSource(
  Iterable<ActionTemplateCard> cards,
  CardSourceFilter filter,
) {
  return switch (filter) {
    CardSourceFilter.all => cards.toList(growable: false),
    CardSourceFilter.official =>
      cards
          .where((card) => card.source == ActionSource.official)
          .toList(growable: false),
    CardSourceFilter.mine =>
      cards
          .where((card) => card.source == ActionSource.custom)
          .toList(growable: false),
  };
}
