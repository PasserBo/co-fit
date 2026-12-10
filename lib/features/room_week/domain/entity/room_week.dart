// Firestore 文档: rooms/{roomId}/weeks/{weekStart}(房间的本周灯串,只有服务端写)。
// 形状见 docs/spec/changes/add-room-weekly-goal/design.md §2,
// 服务端在 functions/src/room_week/。

/// 一个灯泡:谁点的、点的时候的身体色键。
class WeekBulb {
  const WeekBulb({required this.userId, required this.colorKey});

  final String userId;
  final String colorKey;

  @override
  bool operator ==(Object other) =>
      other is WeekBulb && other.userId == userId && other.colorKey == colorKey;

  @override
  int get hashCode => Object.hash(userId, colorKey);
}

/// 房间的一周。
class RoomWeek {
  const RoomWeek({
    required this.weekStart,
    required this.endsAt,
    this.bulbs = const [],
    this.bulbCount = 0,
    this.contributorIds = const {},
    this.targets = const [],
    this.rewards = const [],
    this.litSegments = 0,
    this.goldWeeks = 0,
  });

  /// 这一周的第一天(房主当地的日历日)。
  final DateTime weekStart;

  /// 这一周结束的时刻。
  final DateTime endsAt;

  /// 按点亮的先后排;很多的时候只有最近的一部分。
  final List<WeekBulb> bulbs;

  /// 这周一共点亮了几个(可能比 [bulbs] 多)。
  final int bulbCount;

  /// 这周点过灯的人。
  final Set<String> contributorIds;

  /// 每一段需要的灯泡数,从小到大。
  final List<int> targets;

  /// 每一段点亮时点过灯的人各得多少汗滴;与 [targets] 等长。
  final List<int> rewards;

  /// 已经点亮了几段。
  final int litSegments;

  /// 房间累计全部点亮的周数(含这一周)。
  final int goldWeeks;

  int get segmentCount => targets.length;

  /// 是不是全部点亮了。
  bool get allLit => segmentCount > 0 && litSegments >= segmentCount;

  /// 周的最后一天(显示「12/7 – 12/13」用)。
  DateTime get weekEnd =>
      DateTime(weekStart.year, weekStart.month, weekStart.day + 6);

  /// 文档不存在、缺起止时间 → null。其余字段缺失或类型不对按空 / 0。永不抛出。
  static RoomWeek? fromMap(Map<String, dynamic>? source) {
    if (source == null) {
      return null;
    }
    final weekStart = _date(source['weekStart']);
    final endsAtMs = source['endsAtMs'];
    if (weekStart == null || endsAtMs is! num || endsAtMs <= 0) {
      return null;
    }
    final rawBulbs = source['bulbs'];
    final bulbs = <WeekBulb>[
      if (rawBulbs is List)
        for (final raw in rawBulbs)
          if (raw is Map && raw['u'] is String)
            WeekBulb(
              userId: raw['u'] as String,
              colorKey: raw['c'] is String ? raw['c'] as String : '',
            ),
    ];
    final rawContributors = source['contributors'];
    final targets = _counts(source['targets']);
    final rewards = _counts(source['rewards']);
    final bulbCount = _count(source['bulbCount']);
    return RoomWeek(
      weekStart: weekStart,
      endsAt: DateTime.fromMillisecondsSinceEpoch(endsAtMs.toInt()),
      bulbs: List.unmodifiable(bulbs),
      bulbCount: bulbCount < bulbs.length ? bulbs.length : bulbCount,
      contributorIds: {
        if (rawContributors is Map)
          for (final key in rawContributors.keys)
            if (key is String) key,
      },
      targets: targets,
      rewards: [
        for (var i = 0; i < targets.length; i++)
          i < rewards.length ? rewards[i] : 0,
      ],
      litSegments: _count(source['litSegments']).clamp(0, targets.length),
      goldWeeks: _count(source['goldWeeks']),
    );
  }

  static int _count(Object? value) =>
      value is num && value >= 0 ? value.toInt() : 0;

  static List<int> _counts(Object? value) => [
    if (value is List)
      for (final item in value) _count(item),
  ];

  static final _datePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  static DateTime? _date(Object? value) {
    final match = value is String ? _datePattern.firstMatch(value) : null;
    if (match == null) {
      return null;
    }
    return DateTime(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }
}
