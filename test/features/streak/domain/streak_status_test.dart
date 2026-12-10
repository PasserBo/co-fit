import 'package:cofit/features/streak/domain/calendar_heat.dart';
import 'package:cofit/features/streak/domain/streak_status.dart';
import 'package:cofit/features/workout_stats/domain/entity/workout_summary.dart';
import 'package:flutter_test/flutter_test.dart';

/// 最近活跃的一周是 12/7(周一)–12/13;按参数给连胜与本周进度。
WorkoutSummary _summary({
  int current = 0,
  int longest = 0,
  DateTime? aliveThrough,
  int days = 0,
  bool qualified = false,
  int totalCards = 5,
  bool withPeriod = true,
}) {
  return WorkoutSummary(
    totalCards: totalCards,
    streak: WorkoutStreak(
      current: current,
      longest: longest,
      target: 3,
      aliveThrough: aliveThrough,
    ),
    period: withPeriod
        ? WorkoutPeriod(
            start: DateTime(2026, 12, 7),
            end: DateTime(2026, 12, 13),
            days: days,
            target: 3,
            qualified: qualified,
          )
        : null,
  );
}

void main() {
  group('streakStatusOf', () {
    test('没有汇总、或一张都没完成过 → 不显示', () {
      expect(streakStatusOf(null, DateTime(2026, 12, 9)), isNull);
      expect(
        streakStatusOf(_summary(totalCards: 0), DateTime(2026, 12, 9)),
        isNull,
      );
    });

    test('本周进行中:连胜照旧,本周几天 / 要几天', () {
      final status = streakStatusOf(
        _summary(
          current: 4,
          longest: 6,
          aliveThrough: DateTime(2026, 12, 13),
          days: 2,
        ),
        DateTime(2026, 12, 9, 22, 30),
      )!;
      expect(
        status,
        const StreakStatus(
          count: 4,
          longest: 6,
          periodDays: 2,
          target: 3,
          periodQualified: false,
        ),
      );
      expect(status.daysToGo, 1);
      expect(status.broken, isFalse);
    });

    test('本周已算数', () {
      final status = streakStatusOf(
        _summary(
          current: 5,
          longest: 6,
          aliveThrough: DateTime(2026, 12, 20),
          days: 3,
          qualified: true,
        ),
        DateTime(2026, 12, 12),
      )!;
      expect(status.count, 5);
      expect(status.periodQualified, isTrue);
      expect(status.daysToGo, 0);
    });

    test('新的一周还没出过牌:连胜还在,本周从 0 开始', () {
      final status = streakStatusOf(
        _summary(
          current: 5,
          longest: 6,
          aliveThrough: DateTime(2026, 12, 20),
          days: 3,
          qualified: true,
        ),
        DateTime(2026, 12, 15),
      )!;
      expect(status.count, 5);
      expect(status.periodDays, 0);
      expect(status.periodQualified, isFalse);
      expect(status.daysToGo, 3);
    });

    test('到 aliveThrough 当天还在,过了就断:不显示 0,而是 broken + 最长', () {
      final summary = _summary(
        current: 5,
        longest: 6,
        aliveThrough: DateTime(2026, 12, 20),
        days: 3,
        qualified: true,
      );
      expect(streakStatusOf(summary, DateTime(2026, 12, 20))!.count, 5);

      final after = streakStatusOf(summary, DateTime(2026, 12, 21))!;
      expect(after.count, 0);
      expect(after.broken, isTrue);
      expect(after.longest, 6);
      expect(after.periodDays, 0);
    });

    test('从没算数过:不是 broken', () {
      final status = streakStatusOf(_summary(days: 1), DateTime(2026, 12, 9))!;
      expect(status.count, 0);
      expect(status.broken, isFalse);
      expect(status.daysToGo, 2);
    });

    test('汇总里没有周期信息、门槛为 0:不除零,门槛至少 1', () {
      final status = streakStatusOf(
        const WorkoutSummary(totalCards: 1),
        DateTime(2026, 12, 9),
      )!;
      expect(status.target, 1);
      expect(status.periodDays, 0);
    });
  });

  test('日历热度分档', () {
    expect(calendarHeatOf(0), CalendarHeat.none);
    expect(calendarHeatOf(-1), CalendarHeat.none);
    expect(calendarHeatOf(1), CalendarHeat.low);
    expect(calendarHeatOf(2), CalendarHeat.mid);
    expect(calendarHeatOf(3), CalendarHeat.mid);
    expect(calendarHeatOf(4), CalendarHeat.high);
    expect(calendarHeatOf(12), CalendarHeat.high);
  });
}
