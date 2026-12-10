// Firestore 文档: users/{uid}/stats/month_YYYY-MM(一个月里每天完成几张,只有服务端写)。

/// 一个月里每天完成的卡数(运动日历用)。
class WorkoutMonth {
  const WorkoutMonth({
    required this.year,
    required this.month,
    this.days = const {},
  });

  final int year;
  final int month;

  /// 日(1–31)→ 张数;没出过牌的日子不在表里。
  final Map<int, int> days;

  /// 文档 id 里的月份写法:`2026-12`。
  static String idOf(int year, int month) =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';

  int countOn(int day) => days[day] ?? 0;

  /// 文档不存在 / 字段不对 → 这个月没有记录。永不抛出。
  factory WorkoutMonth.fromMap(
    Map<String, dynamic>? source, {
    required int year,
    required int month,
  }) {
    final raw = source?['days'];
    return WorkoutMonth(
      year: year,
      month: month,
      days: {
        if (raw is Map)
          for (final entry in raw.entries)
            if (_day(entry.key) case final day?)
              if (entry.value is num && (entry.value as num) > 0)
                day: (entry.value as num).toInt(),
      },
    );
  }

  static int? _day(Object? key) {
    final day = key is String ? int.tryParse(key) : (key is int ? key : null);
    return day != null && day >= 1 && day <= 31 ? day : null;
  }

  @override
  bool operator ==(Object other) =>
      other is WorkoutMonth &&
      other.year == year &&
      other.month == month &&
      other.days.length == days.length &&
      other.days.entries.every((e) => days[e.key] == e.value);

  @override
  int get hashCode => Object.hash(
    year,
    month,
    Object.hashAllUnordered(
      days.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}
