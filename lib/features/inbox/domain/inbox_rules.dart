import 'entity/inbox_item.dart';

/// 留下超过这么久的记录不再显示(spec away-inbox: 过期不再显示)。
const inboxMaxAge = Duration(days: 7);

/// 「你不在时」里最多列几条,其余合成一句「还有 N 条」。
const inboxVisibleLines = 3;

/// 把留给我的记录分成「现在该显示的」与「过期该删掉的」(纯函数)。
///
/// - 被我屏蔽的人的记录不显示(也不删:解除屏蔽后没过期的还会出现);
/// - [blockedIds] 为 null = 屏蔽名单还没读到:和房间页一样,这时什么都不显示;
/// - 本机刚写还没有服务端时间的(`createdAt == null`)按「刚刚」算。
({List<InboxItem> visible, List<InboxItem> expired}) partitionInbox({
  required List<InboxItem> items,
  required Set<String>? blockedIds,
  required DateTime now,
  Duration maxAge = inboxMaxAge,
}) {
  final visible = <InboxItem>[];
  final expired = <InboxItem>[];
  for (final item in items) {
    final createdAt = item.createdAt;
    if (createdAt != null && now.difference(createdAt) > maxAge) {
      expired.add(item);
      continue;
    }
    if (blockedIds == null || blockedIds.contains(item.fromUid)) {
      continue;
    }
    visible.add(item);
  }
  return (visible: visible, expired: expired);
}
