/// 卡片的场景标签:这张卡在哪儿能做、会不会吵、会不会出汗。
///
/// 词表与判定标准在 `docs/default_card_templates.md` §2b,数据在
/// `firestore/card_templates.json`(顶层 `tagVocabulary` + 每张卡的 `tags`)。
/// [key] 是数据里的值,**只加不改**;显示文字与图标在 presentation 按枚举取。
/// 枚举顺序 = 词表顺序 = 界面上的排列顺序。
enum CardSceneTag {
  quiet('quiet'),
  desk('desk'),
  noSweat('no_sweat'),
  bed('bed'),
  walk('walk');

  const CardSceneTag(this.key);

  final String key;

  static CardSceneTag? fromKey(Object? raw) {
    if (raw is! String) {
      return null;
    }
    for (final tag in values) {
      if (tag.key == raw) {
        return tag;
      }
    }
    return null;
  }

  /// 文档里的 `tags` 原始值 → 标签列表。
  ///
  /// 不是数组、数组里有不认识的值(以后新加的标签、脏数据)都不抛错:
  /// 不认识的丢掉,重复的只留一个,结果按词表顺序排。
  static List<CardSceneTag> listFrom(Object? raw) {
    if (raw is! Iterable) {
      return const [];
    }
    final found = <CardSceneTag>{};
    for (final item in raw) {
      final tag = fromKey(item);
      if (tag != null) {
        found.add(tag);
      }
    }
    if (found.isEmpty) {
      return const [];
    }
    return [
      for (final tag in values)
        if (found.contains(tag)) tag,
    ];
  }
}
