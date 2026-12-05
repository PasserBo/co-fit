import 'entity/action_template_card.dart';
import 'entity/card_scene_tag.dart';

/// 按场景筛卡的规则(牌库的筛选条用)。

/// 同时带有 [selected] 里**全部**标签的卡,保持原顺序;一个都没选 = 全部卡。
///
/// 自建卡没有标签,所以只要选了任何一个标签就不会出现。
List<ActionTemplateCard> cardsMatchingScenes(
  Iterable<ActionTemplateCard> cards,
  Set<CardSceneTag> selected,
) {
  if (selected.isEmpty) {
    return cards.toList(growable: false);
  }
  return cards
      .where((card) => selected.every(card.tags.contains))
      .toList(growable: false);
}

/// 这批卡里出现过的标签,按词表顺序。筛选条只列这些:
/// 没有任何卡带的标签,选了一定是空的,不值得占位置。
List<CardSceneTag> sceneTagsIn(Iterable<ActionTemplateCard> cards) {
  final present = <CardSceneTag>{};
  for (final card in cards) {
    present.addAll(card.tags);
  }
  return [
    for (final tag in CardSceneTag.values)
      if (present.contains(tag)) tag,
  ];
}
