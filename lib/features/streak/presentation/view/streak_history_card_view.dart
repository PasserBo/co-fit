import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/cofit_dimens.dart';
import '../../../daily_goal/provider/daily_goal_providers.dart';
import '../../../home_sheet/presentation/widget/home_sheet_panel.dart';
import '../../../workout_stats/provider/workout_stats_providers.dart';
import '../../provider/streak_providers.dart';
import '../widget/streak_summary.dart';
import '../widget/workout_calendar.dart';

/// 运动历史页顶部的连胜 + 运动日历。还没有汇总时不出现。
/// 日历可以往前翻到第一次运动的那个月,不能翻到当前月份之后。
class StreakHistoryCardView extends ConsumerStatefulWidget {
  const StreakHistoryCardView({super.key});

  @override
  ConsumerState<StreakHistoryCardView> createState() =>
      _StreakHistoryCardViewState();
}

class _StreakHistoryCardViewState extends ConsumerState<StreakHistoryCardView> {
  /// 用户翻到的月份(那个月的 1 日);null = 跟着当前月份。
  DateTime? _picked;

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(streakStatusProvider);
    if (status == null) {
      return const SizedBox.shrink();
    }
    final summary = ref.watch(workoutSummaryProvider).value;
    final today = ref.watch(currentDayProvider);
    final current = DateTime(today.year, today.month);
    final firstActive = summary?.firstActiveDate;
    final earliest =
        firstActive == null ||
            DateTime(firstActive.year, firstActive.month).isAfter(current)
        ? current
        : DateTime(firstActive.year, firstActive.month);

    var shown = _picked ?? current;
    if (shown.isAfter(current)) {
      shown = current;
    } else if (shown.isBefore(earliest)) {
      shown = earliest;
    }
    // 读取中或读取失败:显示空的格子,不挡其余内容。
    final month = ref
        .watch(workoutMonthProvider((year: shown.year, month: shown.month)))
        .value;

    return HomeSheetModuleFrame(
      key: const ValueKey('history_streak'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StreakSummary(status: status, longestAsTrailing: true),
          const SizedBox(height: CoFitDimens.spacingSm),
          WorkoutCalendar(
            year: shown.year,
            month: shown.month,
            counts: month?.days ?? const {},
            today: today,
            // 一周从星期几开始跟着服务端的规则(最近活跃那一周的第一天)。
            firstWeekday: summary?.period?.start.weekday ?? DateTime.monday,
            onPrevious: shown.isAfter(earliest)
                ? () => setState(
                    () => _picked = DateTime(shown.year, shown.month - 1),
                  )
                : null,
            onNext: shown.isBefore(current)
                ? () => setState(
                    () => _picked = DateTime(shown.year, shown.month + 1),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
