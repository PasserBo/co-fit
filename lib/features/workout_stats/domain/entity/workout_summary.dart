// Firestore 文档: users/{uid}/stats/summary(个人运动汇总,只有服务端写)。
// 形状与算法见 docs/spec/changes/add-workout-streak/design.md §3–§4,
// 服务端在 functions/src/workout_summary/。
import 'package:freezed_annotation/freezed_annotation.dart';

part 'workout_summary.freezed.dart';

/// 连胜(由服务端按当前规则算好;客户端只拿今天去比,见 `streak_status.dart`)。
@freezed
abstract class WorkoutStreak with _$WorkoutStreak {
  const factory WorkoutStreak({
    /// 连续算数的周期数(截至最近活跃的那个周期)。
    @Default(0) int current,

    /// 达到过的最长连胜,只增不减。
    @Default(0) int longest,

    /// 一个周期里要动几天才算数。
    @Default(0) int target,

    /// 到这一天(含,本地日历日)为止连胜还在;没有连胜时为 null。
    DateTime? aliveThrough,
  }) = _WorkoutStreak;
}

/// 最近活跃的那个周期(起步规则下是一周)。
@freezed
abstract class WorkoutPeriod with _$WorkoutPeriod {
  const factory WorkoutPeriod({
    required DateTime start,
    required DateTime end,
    @Default(0) int days,
    @Default(0) int target,
    @Default(false) bool qualified,
  }) = _WorkoutPeriod;
}

/// 个人运动汇总:成长点、连胜、类型分布等共用的一份数。
@freezed
abstract class WorkoutSummary with _$WorkoutSummary {
  const WorkoutSummary._();

  const factory WorkoutSummary({
    /// 完成的卡,全部。
    @Default(0) int totalCards,

    /// 计入奖励的卡(每个当地日的前 N 张)。
    @Default(0) int countedCards,

    /// 计入奖励的卡里「一起做」的张数。
    @Default(0) int togetherCards,

    /// 成长点,只增不减。
    @Default(0) int growthPoints,

    /// 靠做卡挣到的汗滴累计(不含房间奖励、不扣花掉的;余额见 `sweatBalanceOf`)。
    @Default(0) int sweatEarned,

    /// 类型(记录里的 actionKey)→ 张数。
    @Default(<String, int>{}) Map<String, int> typeCounts,

    /// 出过牌的当地日总数。
    @Default(0) int activeDays,
    DateTime? firstActiveDate,
    DateTime? lastActiveDate,
    @Default(WorkoutStreak()) WorkoutStreak streak,
    WorkoutPeriod? period,
  }) = _WorkoutSummary;

  /// 文档不存在 / 不是 map → null。单个字段缺失或类型不对按 0 / 空处理,永不抛出。
  static WorkoutSummary? fromMap(Map<String, dynamic>? source) {
    if (source == null) {
      return null;
    }
    final streak = _map(source['streak']);
    final period = _map(source['period']);
    final periodStart = parseLocalDate(period['start']);
    final periodEnd = parseLocalDate(period['end']);
    final rawTypes = source['typeCounts'];
    return WorkoutSummary(
      totalCards: _count(source['totalCards']),
      countedCards: _count(source['countedCards']),
      togetherCards: _count(source['togetherCards']),
      growthPoints: _count(source['growthPoints']),
      sweatEarned: _count(source['sweatEarned']),
      typeCounts: {
        if (rawTypes is Map)
          for (final entry in rawTypes.entries)
            if (entry.key is String && _count(entry.value) > 0)
              entry.key as String: _count(entry.value),
      },
      activeDays: _count(source['activeDays']),
      firstActiveDate: parseLocalDate(source['firstActiveDate']),
      lastActiveDate: parseLocalDate(source['lastActiveDate']),
      streak: WorkoutStreak(
        current: _count(streak['current']),
        longest: _count(streak['longest']),
        target: _count(streak['target']),
        aliveThrough: parseLocalDate(streak['aliveThrough']),
      ),
      period: periodStart == null || periodEnd == null
          ? null
          : WorkoutPeriod(
              start: periodStart,
              end: periodEnd,
              days: _count(period['days']),
              target: _count(period['target']),
              qualified: period['qualified'] == true,
            ),
    );
  }

  static Map<Object?, Object?> _map(Object? value) =>
      value is Map ? value : const <Object?, Object?>{};

  static int _count(Object? value) =>
      value is num && value >= 0 ? value.toInt() : 0;
}

final _datePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// 服务端写的当地日期 `YYYY-MM-DD` → 本地日历日(零点);不是这个写法为 null。
DateTime? parseLocalDate(Object? value) {
  if (value is! String) {
    return null;
  }
  final match = _datePattern.firstMatch(value);
  if (match == null) {
    return null;
  }
  return DateTime(
    int.parse(match.group(1)!),
    int.parse(match.group(2)!),
    int.parse(match.group(3)!),
  );
}
