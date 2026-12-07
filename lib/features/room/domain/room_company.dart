/// 完成一张卡那一刻「房间里有没有别人」(change add-launch-analytics T2,
/// 埋点 `card_completed` 的 `others_active` / `others_exercising`)。
///
/// 口径(docs/analytics/events.md「上线漏斗」):
/// - 只看自己所在的房间;同时在几个房间时取在线的别人最多的那个
///   (一样多时取有人在运动的那个);
/// - 自己不算,被自己屏蔽的人也不算(和房间里看到的一致);
/// - 「在线」= 在房间的在线名单里;「在运动」= 在线且正在做一张卡。
library;

/// 房间在线名单里的一个人:是谁、此刻是不是在做一张卡。
typedef RoomCompanyMember = ({String userId, bool exercising});

/// 一次完成时的分档结果。
class RoomCompany {
  const RoomCompany({
    required this.othersActive,
    required this.othersExercising,
  });

  static const none = RoomCompany(othersActive: 0, othersExercising: false);

  /// 封顶后的在线人数:0 / 1 / 2(2 = 2 人及以上)。
  static const activeCap = 2;

  /// 在线的其他人数,已封顶到 [activeCap]。
  final int othersActive;

  /// 有没有其他人也在做一张卡。
  final bool othersExercising;

  @override
  bool operator ==(Object other) =>
      other is RoomCompany &&
      other.othersActive == othersActive &&
      other.othersExercising == othersExercising;

  @override
  int get hashCode => Object.hash(othersActive, othersExercising);

  @override
  String toString() =>
      'RoomCompany(othersActive: $othersActive, '
      'othersExercising: $othersExercising)';
}

/// [rooms]:自己所在的每个房间此刻的在线名单(可能含自己、可能同一人多端重复)。
/// [blockedIds] 为 null = 屏蔽名单还没读到:和房间页一样,这时谁都不算。
RoomCompany roomCompanyOf({
  required Iterable<List<RoomCompanyMember>> rooms,
  required String selfUserId,
  required Set<String>? blockedIds,
}) {
  if (blockedIds == null) {
    return RoomCompany.none;
  }
  var bestCount = 0;
  var bestExercising = false;
  for (final members in rooms) {
    final exercisingById = <String, bool>{};
    for (final member in members) {
      final id = member.userId;
      if (id == selfUserId || blockedIds.contains(id)) {
        continue;
      }
      // 同一个人多端在线:任一端在运动就算在运动。
      exercisingById[id] = (exercisingById[id] ?? false) || member.exercising;
    }
    final count = exercisingById.length;
    final exercising = exercisingById.values.any((e) => e);
    final better =
        count > bestCount ||
        (count == bestCount && exercising && !bestExercising);
    if (better) {
      bestCount = count;
      bestExercising = exercising;
    }
  }
  return RoomCompany(
    othersActive: bestCount > RoomCompany.activeCap
        ? RoomCompany.activeCap
        : bestCount,
    othersExercising: bestExercising,
  );
}
