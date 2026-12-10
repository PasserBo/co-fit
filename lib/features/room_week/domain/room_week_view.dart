import 'entity/room_week.dart';

/// 还没有任何一周的记录时,灯串先画几个空灯泡(服务端默认第 1 段按 2 人算 = 4 个)。
const garlandFallbackSlots = 4;

/// 灯串一行最多画几个灯泡;这一段要的更多时按比例缩。
const garlandMaxSlots = 16;

/// 相册里最多留几周。
const albumWeeks = 12;

/// 房间最近几周分成:正在进行的这一周、紧挨着的上一周、得过贴纸的周。
class RoomWeeks {
  const RoomWeeks({this.current, this.last, this.album = const []});

  static const empty = RoomWeeks();

  /// 这一周;这周还没有人点过灯时为 null。
  final RoomWeek? current;

  /// 刚结束的那一周;那一周没人点过灯时为 null。
  final RoomWeek? last;

  /// 点亮过至少一段的周,从新到旧(含这一周)。
  final List<RoomWeek> album;
}

/// [newestFirst]:房间最近的几周,从新到旧。纯函数。
RoomWeeks splitRoomWeeks(List<RoomWeek> newestFirst, DateTime now) {
  RoomWeek? current;
  RoomWeek? last;
  for (final week in newestFirst) {
    if (week.endsAt.isAfter(now)) {
      current ??= week;
    } else if (last == null &&
        now.difference(week.endsAt) < const Duration(days: 7)) {
      last = week;
    }
  }
  return RoomWeeks(
    current: current,
    last: last,
    album: [
      for (final week in newestFirst)
        if (week.litSegments > 0) week,
    ],
  );
}

/// 灯串现在该画成什么样(纯函数的结果)。
class GarlandView {
  const GarlandView({
    required this.slots,
    required this.litColorKeys,
    required this.litSegments,
    required this.segmentCount,
    required this.remaining,
  });

  /// 这一段一共画几个灯泡。
  final int slots;

  /// 已经亮了的灯泡的颜色键,从左到右;null = 不显示颜色(被我屏蔽的人点的)。
  final List<String?> litColorKeys;

  final int litSegments;
  final int segmentCount;

  /// 到下一段还差几个;全部点亮后为 0。
  final int remaining;

  bool get allLit => segmentCount > 0 && litSegments >= segmentCount;
}

/// 灯串只画「正在凑的这一段」:上一段的目标到下一段的目标之间的灯泡。
/// 全部点亮后整排都亮着。[blockedIds] 里的人点的灯照样算,只是不显示颜色。
GarlandView garlandOf(
  RoomWeek? week, {
  Set<String> blockedIds = const {},
  int maxSlots = garlandMaxSlots,
}) {
  if (week == null || week.targets.isEmpty) {
    return const GarlandView(
      slots: garlandFallbackSlots,
      litColorKeys: [],
      litSegments: 0,
      segmentCount: 0,
      remaining: garlandFallbackSlots,
    );
  }
  final lit = week.litSegments;
  final allLit = week.allLit;
  // 全部点亮后画最后一段,整段都亮。
  final segment = allLit ? week.segmentCount - 1 : lit;
  final from = segment == 0 ? 0 : week.targets[segment - 1];
  final to = week.targets[segment];
  final span = to - from < 1 ? 1 : to - from;
  final done = allLit ? span : (week.bulbCount - from).clamp(0, span);
  final slots = span > maxSlots ? maxSlots : span;
  final litSlots = span > maxSlots
      ? (done * maxSlots / span).floor().clamp(0, maxSlots)
      : done;
  // 颜色取最近点亮的那几个(明细可能比总数少:不够的按不显示颜色)。
  final recent = week.bulbs.length > litSlots
      ? week.bulbs.sublist(week.bulbs.length - litSlots)
      : week.bulbs;
  return GarlandView(
    slots: slots,
    litColorKeys: [
      for (var i = 0; i < litSlots - recent.length; i++) null,
      for (final bulb in recent)
        blockedIds.contains(bulb.userId) ? null : bulb.colorKey,
    ],
    litSegments: lit,
    segmentCount: week.segmentCount,
    remaining: allLit ? 0 : to - week.bulbCount,
  );
}

/// 明信片上的那串灯:那一周点亮的灯泡全亮着(太多时只画最近的 [maxSlots] 个)。
GarlandView postcardGarlandOf(
  RoomWeek week, {
  Set<String> blockedIds = const {},
  int maxSlots = garlandMaxSlots,
}) {
  final shown = week.bulbs.length > maxSlots
      ? week.bulbs.sublist(week.bulbs.length - maxSlots)
      : week.bulbs;
  return GarlandView(
    slots: shown.isEmpty ? 1 : shown.length,
    litColorKeys: [
      for (final bulb in shown)
        blockedIds.contains(bulb.userId) ? null : bulb.colorKey,
    ],
    litSegments: week.litSegments,
    segmentCount: week.segmentCount,
    remaining: 0,
  );
}
