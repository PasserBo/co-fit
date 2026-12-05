/// 屏蔽的过滤规则(change add-block-user,design.md §4)。
/// 「房间里有谁」的每个出口都调这里,不各写各的判断——场景、人数、成员表、
/// 举报候选、发现页因此天然一致。纯函数,不依赖别的 feature 的类型。
library;

/// 去掉 [userIdOf] 落在 [blockedIds] 里的项,顺序不变。
/// 名单为空时原样返回(不复制)。
List<T> withoutBlocked<T>(
  List<T> items,
  Set<String> blockedIds,
  String Function(T item) userIdOf,
) {
  if (blockedIds.isEmpty) {
    return items;
  }
  return [
    for (final item in items)
      if (!blockedIds.contains(userIdOf(item))) item,
  ];
}

/// 把成员的 uid 列表拆成「看得到的」与「已屏蔽的」,各自保持原顺序。
/// [selfUserId] 永远算看得到的(名单里不会有自己,这里只是兜底)。
({List<String> visible, List<String> blocked}) splitBlocked(
  List<String> userIds,
  Set<String> blockedIds, {
  String? selfUserId,
}) {
  if (blockedIds.isEmpty) {
    return (visible: userIds, blocked: const []);
  }
  final visible = <String>[];
  final blocked = <String>[];
  for (final id in userIds) {
    if (id != selfUserId && blockedIds.contains(id)) {
      blocked.add(id);
    } else {
      visible.add(id);
    }
  }
  return (visible: visible, blocked: blocked);
}

/// 某个用户实际看得到的成员:去掉被屏蔽的人。
/// [blockedIds] 为 null = 名单还没读到,这时只留 [selfUserId] 自己——宁可晚一拍
/// 显示别人,也不让被屏蔽的人在启动的一瞬间闪出来。
List<T> visibleToViewer<T>(
  List<T> items,
  Set<String>? blockedIds,
  String Function(T item) userIdOf, {
  required String selfUserId,
}) {
  if (blockedIds == null) {
    return [
      for (final item in items)
        if (userIdOf(item) == selfUserId) item,
    ];
  }
  return withoutBlocked(items, blockedIds, userIdOf);
}
