import 'package:cofit/features/workout_stats/domain/entity/workout_month.dart';
import 'package:cofit/features/workout_stats/domain/entity/workout_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WorkoutSummary.fromMap', () {
    test('文档不存在 → null', () {
      expect(WorkoutSummary.fromMap(null), isNull);
    });

    test('服务端写的形状', () {
      final summary = WorkoutSummary.fromMap({
        'schemaVersion': 1,
        'totalCards': 23,
        'countedCards': 21,
        'togetherCards': 5,
        'growthPoints': 26,
        'typeCounts': {'strength': 12, 'cardio': 11, 'empty': 0},
        'activeDays': 14,
        'firstActiveDate': '2026-11-16',
        'lastActiveDate': '2026-12-09',
        'weekDays': {'2026-12-07': 2},
        'streak': {
          'current': 3,
          'longest': 6,
          'target': 3,
          'latestQualifiedWeek': '2026-11-30',
          'aliveThrough': '2026-12-13',
        },
        'period': {
          'start': '2026-12-07',
          'end': '2026-12-13',
          'days': 2,
          'target': 3,
          'qualified': false,
        },
      })!;

      expect(summary.totalCards, 23);
      expect(summary.countedCards, 21);
      expect(summary.togetherCards, 5);
      expect(summary.growthPoints, 26);
      expect(summary.typeCounts, {'strength': 12, 'cardio': 11});
      expect(summary.activeDays, 14);
      expect(summary.firstActiveDate, DateTime(2026, 11, 16));
      expect(summary.lastActiveDate, DateTime(2026, 12, 9));
      expect(
        summary.streak,
        WorkoutStreak(
          current: 3,
          longest: 6,
          target: 3,
          aliveThrough: DateTime(2026, 12, 13),
        ),
      );
      expect(
        summary.period,
        WorkoutPeriod(
          start: DateTime(2026, 12, 7),
          end: DateTime(2026, 12, 13),
          days: 2,
          target: 3,
        ),
      );
    });

    test('字段缺失或类型不对:按 0 / 空处理,不抛', () {
      final summary = WorkoutSummary.fromMap({
        'totalCards': 'many',
        'growthPoints': -3,
        'typeCounts': 'x',
        'firstActiveDate': 20261116,
        'streak': 'none',
        'period': {'start': '2026-12-07', 'end': 'soon'},
      })!;

      expect(summary.totalCards, 0);
      expect(summary.growthPoints, 0);
      expect(summary.typeCounts, isEmpty);
      expect(summary.firstActiveDate, isNull);
      expect(summary.streak, const WorkoutStreak());
      expect(summary.period, isNull);
    });
  });

  test('parseLocalDate 只认 YYYY-MM-DD', () {
    expect(parseLocalDate('2026-12-07'), DateTime(2026, 12, 7));
    expect(parseLocalDate('2026-12-7'), isNull);
    expect(parseLocalDate('2026-12-07T00:00:00Z'), isNull);
    expect(parseLocalDate(null), isNull);
    expect(parseLocalDate(20261207), isNull);
  });

  group('WorkoutMonth', () {
    test('月份的写法', () {
      expect(WorkoutMonth.idOf(2026, 12), '2026-12');
      expect(WorkoutMonth.idOf(2027, 1), '2027-01');
    });

    test('文档不存在 → 空的月份', () {
      final month = WorkoutMonth.fromMap(null, year: 2026, month: 12);
      expect(month.days, isEmpty);
      expect(month.countOn(7), 0);
    });

    test('只认 1–31 的日和正的张数', () {
      final month = WorkoutMonth.fromMap(
        {
          'month': '2026-12',
          'days': {'3': 1, '5': 4, '0': 2, '32': 1, 'x': 3, '9': 0, '10': 'a'},
        },
        year: 2026,
        month: 12,
      );
      expect(month.days, {3: 1, 5: 4});
      expect(month.countOn(5), 4);
      expect(
        month,
        const WorkoutMonth(year: 2026, month: 12, days: {3: 1, 5: 4}),
      );
    });
  });
}
