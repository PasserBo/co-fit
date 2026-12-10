import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/calendar_heat.dart';

/// 运动日历的一个月(纯展示):出过牌的日子点亮,张数越多越深;今天有描边。
/// 每一行是一周(从 [firstWeekday] 开始),所以一行里亮了几格 = 那一周动了几天。
class WorkoutCalendar extends StatelessWidget {
  const WorkoutCalendar({
    required this.year,
    required this.month,
    required this.counts,
    required this.today,
    this.firstWeekday = DateTime.monday,
    this.onPrevious,
    this.onNext,
    super.key,
  });

  final int year;
  final int month;

  /// 日(1–31)→ 当天完成的卡数。
  final Map<int, int> counts;

  /// 今天(本地日历日)。
  final DateTime today;

  /// 一周从星期几开始(`DateTime.monday` = 1 … `DateTime.sunday` = 7)。
  final int firstWeekday;

  /// 翻到上个月 / 下个月;null = 不能再翻(按钮置灰)。
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    final first = DateTime(year, month);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final leading = (first.weekday - firstWeekday + 7) % 7;
    final weeks = ((leading + daysInMonth) / 7).ceil();
    final todayDay = DateTime(today.year, today.month, today.day);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _MonthButton(
              buttonKey: const ValueKey('calendar_previous'),
              icon: Icons.chevron_left,
              tooltip: l10n.calendarPreviousMonth,
              onPressed: onPrevious,
            ),
            Expanded(
              child: Text(
                l10n.yearMonth(first),
                key: const ValueKey('calendar_month'),
                textAlign: TextAlign.center,
                style: textTheme.labelLarge?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: CoFitFontWeights.label,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _MonthButton(
              buttonKey: const ValueKey('calendar_next'),
              icon: Icons.chevron_right,
              tooltip: l10n.calendarNextMonth,
              onPressed: onNext,
            ),
          ],
        ),
        ExcludeSemantics(
          child: Row(
            children: [
              for (final label in l10n.narrowWeekdays(
                firstWeekday: firstWeekday,
              ))
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.textTertiary,
                    ),
                    maxLines: 1,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: CoFitDimens.spacingXs),
        for (var week = 0; week < weeks; week++)
          Padding(
            padding: const EdgeInsets.only(top: CoFitDimens.spacingXs),
            child: Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: _dayCell(
                      context,
                      day: week * 7 + column - leading + 1,
                      daysInMonth: daysInMonth,
                      today: todayDay,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _dayCell(
    BuildContext context, {
    required int day,
    required int daysInMonth,
    required DateTime today,
  }) {
    if (day < 1 || day > daysInMonth) {
      return const SizedBox(height: CoFitDimens.sizeCalendarCell);
    }
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final l10n = context.l10n;
    final date = DateTime(year, month, day);
    final count = counts[day] ?? 0;
    final heat = calendarHeatOf(count);
    final isToday = date == today;
    final isFuture = date.isAfter(today);

    final fill = switch (heat) {
      CalendarHeat.none => null,
      CalendarHeat.low => colors.primaryMain.withValues(
        alpha: CoFitOpacities.chartDim,
      ),
      CalendarHeat.mid => colors.primaryMain.withValues(
        alpha: CoFitOpacities.heatMid,
      ),
      CalendarHeat.high => colors.primaryMain,
    };
    final textColor = switch (heat) {
      CalendarHeat.none =>
        isFuture ? colors.textDisabled : colors.textSecondary,
      CalendarHeat.low => colors.textPrimary,
      CalendarHeat.mid || CalendarHeat.high => colors.primaryOn,
    };

    return Semantics(
      label: count > 0
          ? l10n.calendarDayCards(l10n.monthDay(date), count)
          : l10n.monthDay(date),
      child: ExcludeSemantics(
        child: Center(
          child: Container(
            key: ValueKey('calendar_day_${day}_${heat.name}'),
            width: CoFitDimens.sizeCalendarCell,
            height: CoFitDimens.sizeCalendarCell,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              border: isToday
                  ? Border.all(
                      color: colors.borderFocus,
                      width: CoFitDimens.borderWidthFocus,
                    )
                  : null,
            ),
            // 大字号下数字缩小,不撑破格子。
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(CoFitDimens.spacingXs),
                child: Text(
                  '$day',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: textColor),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthButton extends StatelessWidget {
  const _MonthButton({
    required this.buttonKey,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  /// 给里面的按钮本身(测试据此读它能不能点)。
  final Key buttonKey;
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    return IconButton(
      key: buttonKey,
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      color: colors.textSecondary,
      disabledColor: colors.textDisabled,
      constraints: const BoxConstraints(
        minWidth: CoFitDimens.sizeMinTapTarget,
        minHeight: CoFitDimens.sizeMinTapTarget,
      ),
    );
  }
}
