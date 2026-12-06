/// 最近用过的牌组(房间换牌组弹层的「最近用过」)。只记在本机,按用户分开。
abstract class RecentDecksRepository {
  /// 最近用过的牌组引用(`activeDeckId` 的值),最近的在前。
  Future<List<String>> load({required String userId});

  Future<void> save({required String userId, required List<String> refs});
}

/// 本机最多记几副(显示时去掉正在用的,再取前 3)。
const recentDeckRefsLimit = 6;

/// 用了 [ref] 之后的「最近用过」:放到最前,去重,最多 [recentDeckRefsLimit] 条。
List<String> recentDeckRefsAfterUse(List<String> current, String ref) {
  return [
    ref,
    for (final existing in current)
      if (existing != ref) existing,
  ].take(recentDeckRefsLimit).toList(growable: false);
}
