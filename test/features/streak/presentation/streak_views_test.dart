import 'package:cofit/core/analytics/analytics_events.dart';
import 'package:cofit/core/analytics/analytics_provider.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/daily_goal/provider/daily_goal_providers.dart';
import 'package:cofit/features/home_sheet/domain/entity/home_sheet_layout.dart';
import 'package:cofit/features/home_sheet/presentation/module/home_sheet_module.dart';
import 'package:cofit/features/streak/domain/streak_status.dart';
import 'package:cofit/features/streak/presentation/view/streak_history_card_view.dart';
import 'package:cofit/features/streak/presentation/view/streak_module_view.dart';
import 'package:cofit/features/streak/presentation/widget/streak_summary.dart';
import 'package:cofit/features/streak/presentation/widget/workout_calendar.dart';
import 'package:cofit/features/workout_stats/domain/entity/workout_month.dart';
import 'package:cofit/features/workout_stats/domain/entity/workout_summary.dart';
import 'package:cofit/features/workout_stats/provider/workout_stats_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/analytics/recording_analytics_tracker.dart';

const _progress = StreakStatus(
  count: 4,
  longest: 6,
  periodDays: 2,
  target: 3,
  periodQualified: false,
);

Future<void> _pumpPlain(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: CoFitTheme.dark,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  );
}

int _litDots(WidgetTester tester) => tester
    .widgetList(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('streak_dot_on_'),
      ),
    )
    .length;

int _allDots(WidgetTester tester) => tester
    .widgetList(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('streak_dot_'),
      ),
    )
    .length;

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(ValueKey(key))).data!;

/// 可在测试里改的个人运动汇总。
class _Summary extends Notifier<WorkoutSummary?> {
  _Summary(this._initial);
  final WorkoutSummary? _initial;

  @override
  WorkoutSummary? build() => _initial;

  void set(WorkoutSummary? next) => state = next;
}

late NotifierProvider<_Summary, WorkoutSummary?> _summary;
late DateTime _now;
var _tracker = RecordingAnalyticsTracker();
final _monthsAsked = <({int year, int month})>[];

WorkoutSummary _weekSummary({
  required int days,
  required int current,
  int longest = 6,
  DateTime? first,
}) {
  final qualified = days >= 3;
  return WorkoutSummary(
    totalCards: 20,
    firstActiveDate: first ?? DateTime(2026, 10, 20),
    lastActiveDate: DateTime(2026, 12, 9),
    streak: WorkoutStreak(
      current: current,
      longest: longest,
      target: 3,
      aliveThrough: DateTime(2026, 12, qualified ? 20 : 13),
    ),
    period: WorkoutPeriod(
      start: DateTime(2026, 12, 7),
      end: DateTime(2026, 12, 13),
      days: days,
      target: 3,
      qualified: qualified,
    ),
  );
}

Future<ProviderContainer> _pumpView(
  WidgetTester tester,
  Widget child, {
  WorkoutSummary? summary,
  Map<String, Map<int, int>> months = const {},
}) async {
  _now = DateTime(2026, 12, 9, 12);
  _summary = NotifierProvider(() => _Summary(summary));
  _tracker = RecordingAnalyticsTracker();
  _monthsAsked.clear();
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        analyticsTrackerProvider.overrideWithValue(_tracker),
        dailyGoalClockProvider.overrideWithValue(() => _now),
        workoutSummaryProvider.overrideWith(
          (ref) => Stream.value(ref.watch(_summary)),
        ),
        workoutMonthProvider.overrideWith((ref, key) {
          _monthsAsked.add(key);
          return Stream.value(
            WorkoutMonth(
              year: key.year,
              month: key.month,
              days: months[WorkoutMonth.idOf(key.year, key.month)] ?? const {},
            ),
          );
        }),
      ],
      child: MaterialApp(
        theme: CoFitTheme.dark,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

void main() {
  group('StreakSummary(纯展示)', () {
    testWidgets('本周进行中:连续几周、点亮的天数、还差几天', (tester) async {
      await _pumpPlain(tester, const StreakSummary(status: _progress));

      expect(_text(tester, 'streak_value'), '连续 4 周');
      expect(_text(tester, 'streak_hint'), '本周再动 1 天就算数');
      expect(_allDots(tester), 3);
      expect(_litDots(tester), 2);
      expect(find.byKey(const ValueKey('streak_longest')), findsNothing);
    });

    testWidgets('本周已算数', (tester) async {
      await _pumpPlain(
        tester,
        const StreakSummary(
          status: StreakStatus(
            count: 5,
            longest: 6,
            periodDays: 4,
            target: 3,
            periodQualified: true,
          ),
        ),
      );

      expect(_text(tester, 'streak_value'), '连续 5 周');
      expect(_text(tester, 'streak_hint'), '本周已算数');
      // 动的天数超过门槛:点数不变,全亮
      expect(_allDots(tester), 3);
      expect(_litDots(tester), 3);
    });

    testWidgets('断了:不显示 0,提示重新开始并写最长连胜', (tester) async {
      await _pumpPlain(
        tester,
        const StreakSummary(
          status: StreakStatus(
            count: 0,
            longest: 6,
            periodDays: 0,
            target: 3,
            periodQualified: false,
          ),
        ),
      );

      expect(_text(tester, 'streak_value'), '重新开始');
      expect(_text(tester, 'streak_hint'), '最长连续 6 周');
      expect(find.textContaining('0 周'), findsNothing);
      expect(_litDots(tester), 0);
    });

    testWidgets('断了但这周已经动过:说还差几天', (tester) async {
      await _pumpPlain(
        tester,
        const StreakSummary(
          status: StreakStatus(
            count: 0,
            longest: 6,
            periodDays: 1,
            target: 3,
            periodQualified: false,
          ),
        ),
      );
      expect(_text(tester, 'streak_value'), '重新开始');
      expect(_text(tester, 'streak_hint'), '本周再动 2 天就算数');
    });

    testWidgets('从没有过连胜:开始连胜', (tester) async {
      await _pumpPlain(
        tester,
        const StreakSummary(
          status: StreakStatus(
            count: 0,
            longest: 0,
            periodDays: 1,
            target: 3,
            periodQualified: false,
          ),
        ),
      );
      expect(_text(tester, 'streak_value'), '开始连胜');
      expect(_text(tester, 'streak_hint'), '本周再动 2 天就算数');
    });

    testWidgets('运动历史页的写法:最长连胜单独写在右边', (tester) async {
      await _pumpPlain(
        tester,
        const StreakSummary(
          status: StreakStatus(
            count: 0,
            longest: 6,
            periodDays: 0,
            target: 3,
            periodQualified: false,
          ),
          longestAsTrailing: true,
        ),
      );
      expect(_text(tester, 'streak_longest'), '最长连续 6 周');
      expect(_text(tester, 'streak_hint'), '本周再动 3 天就算数');
    });

    testWidgets('小屏 + 大字号不溢出', (tester) async {
      await _pumpPlain(
        tester,
        const StreakSummary(status: _progress, longestAsTrailing: true),
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('WorkoutCalendar(纯展示)', () {
    Widget calendar({
      int year = 2026,
      int month = 12,
      Map<int, int> counts = const {},
      VoidCallback? onPrevious,
      VoidCallback? onNext,
      int firstWeekday = DateTime.monday,
    }) {
      return WorkoutCalendar(
        year: year,
        month: month,
        counts: counts,
        today: DateTime(2026, 12, 9),
        firstWeekday: firstWeekday,
        onPrevious: onPrevious,
        onNext: onNext,
      );
    }

    testWidgets('出过牌的日子点亮,张数越多越深', (tester) async {
      await _pumpPlain(tester, calendar(counts: {3: 1, 5: 4, 7: 2}));

      expect(_text(tester, 'calendar_month'), '2026年12月');
      expect(find.byKey(const ValueKey('calendar_day_3_low')), findsOneWidget);
      expect(find.byKey(const ValueKey('calendar_day_7_mid')), findsOneWidget);
      expect(find.byKey(const ValueKey('calendar_day_5_high')), findsOneWidget);
      expect(find.byKey(const ValueKey('calendar_day_4_none')), findsOneWidget);
      // 这个月 31 天都画出来
      expect(
        find.byKey(const ValueKey('calendar_day_31_none')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('calendar_day_32_none')), findsNothing);
    });

    testWidgets('今天有描边', (tester) async {
      await _pumpPlain(tester, calendar());
      BoxDecoration decorationOf(int day) =>
          tester
                  .widget<Container>(
                    find.byKey(ValueKey('calendar_day_${day}_none')),
                  )
                  .decoration!
              as BoxDecoration;
      expect(decorationOf(9).border, isNotNull);
      expect(decorationOf(8).border, isNull);
    });

    testWidgets('一行是一周:周一开头时 12/7(周一)在最左一列', (tester) async {
      await _pumpPlain(tester, calendar());
      final monday = tester.getCenter(
        find.byKey(const ValueKey('calendar_day_7_none')),
      );
      final tuesday = tester.getCenter(
        find.byKey(const ValueKey('calendar_day_8_none')),
      );
      final sunday = tester.getCenter(
        find.byKey(const ValueKey('calendar_day_13_none')),
      );
      final first = tester.getCenter(
        find.byKey(const ValueKey('calendar_day_1_none')),
      );
      expect(monday.dy, tuesday.dy);
      expect(monday.dy, sunday.dy);
      expect(monday.dx, lessThan(tuesday.dx));
      // 12/1 是周二:在第二列,与 12/8 同一列
      expect(first.dx, tuesday.dx);
      expect(first.dy, lessThan(monday.dy));
    });

    testWidgets('周日开头时 12/6(周日)在最左一列', (tester) async {
      await _pumpPlain(tester, calendar(firstWeekday: DateTime.sunday));
      final sunday = tester.getCenter(
        find.byKey(const ValueKey('calendar_day_6_none')),
      );
      final monday = tester.getCenter(
        find.byKey(const ValueKey('calendar_day_7_none')),
      );
      expect(sunday.dy, monday.dy);
      expect(sunday.dx, lessThan(monday.dx));
    });

    testWidgets('翻月按钮:没有回调时点了没反应', (tester) async {
      var previous = 0;
      await _pumpPlain(tester, calendar(onPrevious: () => previous++));

      await tester.tap(find.byKey(const ValueKey('calendar_previous')));
      await tester.tap(find.byKey(const ValueKey('calendar_next')));
      expect(previous, 1);
      expect(
        tester
            .widget<IconButton>(find.byKey(const ValueKey('calendar_next')))
            .onPressed,
        isNull,
      );
    });

    testWidgets('小屏 + 大字号不溢出', (tester) async {
      await _pumpPlain(
        tester,
        SingleChildScrollView(child: calendar(counts: {5: 12, 28: 3})),
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('今日面板「连胜」模块', () {
    testWidgets('没有汇总:不出现,模块状态为 empty', (tester) async {
      final container = await _pumpView(tester, const StreakModuleView());

      expect(find.byKey(const ValueKey('home_sheet_streak')), findsNothing);
      final spec = homeSheetModuleRegistry[HomeSheetModuleIds.streak]!;
      expect(container.read(spec.status), HomeSheetModuleStatus.empty);
    });

    testWidgets('有汇总:显示连胜与本周进度', (tester) async {
      final container = await _pumpView(
        tester,
        const StreakModuleView(),
        summary: _weekSummary(days: 2, current: 4),
      );

      expect(_text(tester, 'streak_value'), '连续 4 周');
      expect(_litDots(tester), 2);
      final spec = homeSheetModuleRegistry[HomeSheetModuleIds.streak]!;
      expect(container.read(spec.status), HomeSheetModuleStatus.content);
    });

    testWidgets('本周刚算数:更新为新的连胜', (tester) async {
      final container = await _pumpView(
        tester,
        const StreakModuleView(),
        summary: _weekSummary(days: 2, current: 4),
      );

      container.read(_summary.notifier).set(_weekSummary(days: 3, current: 5));
      await tester.pump();
      await tester.pump();

      expect(_text(tester, 'streak_value'), '连续 5 周');
      expect(_text(tester, 'streak_hint'), '本周已算数');
      expect(_litDots(tester), 3);
      await tester.pumpAndSettle();
    });

    testWidgets('过了零点进入新的一周:本周进度归零,连胜还在', (tester) async {
      final container = await _pumpView(
        tester,
        const StreakModuleView(),
        summary: _weekSummary(days: 3, current: 5),
      );
      expect(_litDots(tester), 3);

      _now = DateTime(2026, 12, 14, 8);
      container.read(currentDayProvider.notifier).refresh();
      await tester.pump();

      expect(_text(tester, 'streak_value'), '连续 5 周');
      expect(_litDots(tester), 0);
      expect(_text(tester, 'streak_hint'), '本周再动 3 天就算数');
    });

    testWidgets('点模块:进运动历史,并记一次 home_module_tapped', (tester) async {
      await _pumpView(
        tester,
        const StreakModuleView(),
        summary: _weekSummary(days: 2, current: 4),
      );

      await tester.tap(find.byKey(const ValueKey('home_sheet_streak')));
      await tester.pump();

      expect(_tracker.paramsOf(AnalyticsEvents.homeModuleTapped).single, {
        AnalyticsEvents.pModule: 'streak',
      });
    });

    test('默认布局里连胜排在今日进度后面', () {
      final modules = HomeSheetLayout.defaults.modules;
      expect(
        modules.indexOf(HomeSheetModuleIds.streak),
        modules.indexOf(HomeSheetModuleIds.dailyProgress) + 1,
      );
    });
  });

  group('运动历史页的连胜 + 日历', () {
    testWidgets('没有汇总:不出现', (tester) async {
      await _pumpView(tester, const StreakHistoryCardView());
      expect(find.byKey(const ValueKey('history_streak')), findsNothing);
      expect(_monthsAsked, isEmpty);
    });

    testWidgets('显示连胜、最长连胜和当前月份的日历', (tester) async {
      await _pumpView(
        tester,
        const StreakHistoryCardView(),
        summary: _weekSummary(days: 2, current: 4),
        months: {
          '2026-12': {7: 1, 9: 4},
        },
      );

      expect(_text(tester, 'streak_value'), '连续 4 周');
      expect(_text(tester, 'streak_longest'), '最长连续 6 周');
      expect(_text(tester, 'calendar_month'), '2026年12月');
      expect(find.byKey(const ValueKey('calendar_day_7_low')), findsOneWidget);
      expect(find.byKey(const ValueKey('calendar_day_9_high')), findsOneWidget);
    });

    testWidgets('往前翻到第一次运动的月份为止,不能翻到当前月份之后', (tester) async {
      await _pumpView(
        tester,
        const StreakHistoryCardView(),
        summary: _weekSummary(
          days: 2,
          current: 4,
          first: DateTime(2026, 10, 20),
        ),
        months: {
          '2026-11': {30: 2},
          '2026-10': {20: 1},
        },
      );
      IconButton button(String key) =>
          tester.widget<IconButton>(find.byKey(ValueKey(key)));

      // 当前月份:不能往后
      expect(button('calendar_next').onPressed, isNull);
      expect(button('calendar_previous').onPressed, isNotNull);

      await tester.tap(find.byKey(const ValueKey('calendar_previous')));
      await tester.pump();
      await tester.pump();
      expect(_text(tester, 'calendar_month'), '2026年11月');
      expect(find.byKey(const ValueKey('calendar_day_30_mid')), findsOneWidget);
      expect(button('calendar_next').onPressed, isNotNull);

      await tester.tap(find.byKey(const ValueKey('calendar_previous')));
      await tester.pump();
      await tester.pump();
      expect(_text(tester, 'calendar_month'), '2026年10月');
      expect(find.byKey(const ValueKey('calendar_day_20_low')), findsOneWidget);
      // 第一次运动的月份:不能再往前
      expect(button('calendar_previous').onPressed, isNull);

      await tester.tap(find.byKey(const ValueKey('calendar_next')));
      await tester.pump();
      await tester.pump();
      expect(_text(tester, 'calendar_month'), '2026年11月');
    });

    testWidgets('第一次运动就在这个月:两边都不能翻', (tester) async {
      await _pumpView(
        tester,
        const StreakHistoryCardView(),
        summary: _weekSummary(
          days: 1,
          current: 0,
          longest: 0,
          first: DateTime(2026, 12, 9),
        ),
      );
      IconButton button(String key) =>
          tester.widget<IconButton>(find.byKey(ValueKey(key)));
      expect(button('calendar_previous').onPressed, isNull);
      expect(button('calendar_next').onPressed, isNull);
      // 还没有过连胜:不写最长连胜
      expect(find.byKey(const ValueKey('streak_longest')), findsNothing);
    });
  });
}
