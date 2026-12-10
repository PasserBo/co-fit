import '../../workout_stats/domain/entity/workout_summary.dart';

/// 连胜此刻该显示什么(纯函数的结果,spec workout-streak)。
class StreakStatus {
  const StreakStatus({
    required this.count,
    required this.longest,
    required this.periodDays,
    required this.target,
    required this.periodQualified,
  });

  /// 现在连续几个周期;没有连胜(还没开始或已经断了)为 0。
  final int count;

  /// 达到过的最长连胜。
  final int longest;

  /// 当前周期里已经动了几天。
  final int periodDays;

  /// 一个周期里要动几天才算数(至少 1)。
  final int target;

  /// 当前周期已经算数。
  final bool periodQualified;

  /// 有过连胜、现在断了:界面不显示 0,而是提示重新开始并写最长连胜。
  bool get broken => count == 0 && longest > 0;

  /// 当前周期还差几天算数。
  int get daysToGo => periodDays >= target ? 0 : target - periodDays;

  @override
  bool operator ==(Object other) =>
      other is StreakStatus &&
      other.count == count &&
      other.longest == longest &&
      other.periodDays == periodDays &&
      other.target == target &&
      other.periodQualified == periodQualified;

  @override
  int get hashCode =>
      Object.hash(count, longest, periodDays, target, periodQualified);

  @override
  String toString() =>
      'StreakStatus(count: $count, longest: $longest, '
      'period: $periodDays/$target, qualified: $periodQualified)';
}

/// 汇总 + 今天(本地日历日)→ 连胜的显示。
///
/// 规则(按周还是按天、门槛几天)在服务端;这里只拿今天去比两件事:
/// - 今天有没有过 `aliveThrough` → 连胜还在不在;
/// - 今天在不在最近活跃的那个周期里 → 当前周期动了几天(不在 = 新周期还没出过牌 = 0)。
///
/// 还没有汇总、或一张卡都没完成过 → null(连胜不出现)。
StreakStatus? streakStatusOf(WorkoutSummary? summary, DateTime today) {
  if (summary == null || summary.totalCards <= 0) {
    return null;
  }
  final day = DateTime(today.year, today.month, today.day);
  final streak = summary.streak;
  final period = summary.period;

  final aliveThrough = streak.aliveThrough;
  final alive =
      streak.current > 0 && aliveThrough != null && !day.isAfter(aliveThrough);
  final inPeriod =
      period != null && !day.isBefore(period.start) && !day.isAfter(period.end);
  final rawTarget = streak.target > 0 ? streak.target : (period?.target ?? 0);

  return StreakStatus(
    count: alive ? streak.current : 0,
    longest: streak.longest,
    periodDays: inPeriod ? period.days : 0,
    target: rawTarget > 0 ? rawTarget : 1,
    periodQualified: inPeriod && period.qualified,
  );
}
