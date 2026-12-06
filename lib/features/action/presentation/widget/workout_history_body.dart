import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/entity/action_session_record.dart';
import '../../domain/entity/action_template_card.dart';
import '../../domain/entity/action_type.dart';
import '../../domain/official_card_name.dart';
import '../card_prescription_text.dart';
import 'action_type_style.dart';

/// 运动历史列表体(#18a,纯展示):
/// 顶部「本周」小结卡(次数/时长 + 7 日微柱图,均由 [records] 现算)
/// + 日期分组(今天 / 昨天 / 按界面语言写的月日)行列表 + 尾注「仅显示最近 100 条」。
class WorkoutHistoryBody extends StatelessWidget {
  const WorkoutHistoryBody({
    required this.records,
    required this.now,
    this.header,
    this.memoSummaries = const {},
    this.cards = const [],
    this.onRecordTap,
    super.key,
  });

  /// 按 completedAt 倒序(repository 保证)。
  final List<ActionSessionRecord> records;
  final DateTime now;

  /// 列表最上方的附加内容(今日进度);由页面传入。
  final Widget? header;

  /// 记录 id → memo 的一行摘要(感受 · 文字);没有 memo 的记录不在表里。
  final Map<String, String> memoSummaries;

  /// 现在可用的卡:官方卡的名字按当前语言显示(记录里存的是完成时的语言)。
  final List<ActionTemplateCard> cards;

  /// 点一条记录(打开 memo 详情)。null = 行不可点。
  final ValueChanged<ActionSessionRecord>? onRecordTap;

  DateTime _dayOf(DateTime time) => DateTime(time.year, time.month, time.day);

  String _groupLabel(AppLocalizations l10n, DateTime day) {
    final today = _dayOf(now);
    if (day == today) {
      return l10n.actionHistoryToday;
    }
    if (day == today.subtract(const Duration(days: 1))) {
      return l10n.actionHistoryYesterday;
    }
    return l10n.monthDay(day);
  }

  String _timeLabel(DateTime time) {
    final local = time.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    // 分组(保持倒序)
    final groups = <DateTime, List<ActionSessionRecord>>{};
    for (final record in records) {
      groups
          .putIfAbsent(_dayOf(record.completedAt.toLocal()), () => [])
          .add(record);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        CoFitDimens.spacingLg,
        CoFitDimens.spacingXs,
        CoFitDimens.spacingLg,
        CoFitDimens.spacingLg,
      ),
      children: [
        if (header != null) ...[
          header!,
          const SizedBox(height: CoFitDimens.spacingSm),
        ],
        _WeekSummaryCard(records: records, now: now),
        for (final entry in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.only(
              top: CoFitDimens.spacingLg,
              bottom: CoFitDimens.spacingSm,
            ),
            child: Text(
              _groupLabel(l10n, entry.key),
              style: textTheme.labelMedium?.copyWith(
                color: colors.textTertiary,
                fontWeight: CoFitFontWeights.label,
              ),
            ),
          ),
          for (final record in entry.value)
            Padding(
              padding: const EdgeInsets.only(bottom: CoFitDimens.spacingSm),
              child: _RecordRow(
                record: record,
                name: sessionCardName(cards: cards, record: record),
                timeLabel: _timeLabel(record.completedAt),
                memoSummary: memoSummaries[record.sessionId],
                onTap: onRecordTap == null ? null : () => onRecordTap!(record),
              ),
            ),
        ],
        Padding(
          padding: const EdgeInsets.only(top: CoFitDimens.spacingXs),
          child: Text(
            l10n.actionHistoryLimitNote,
            textAlign: TextAlign.center,
            style: textTheme.labelSmall?.copyWith(color: colors.textDisabled),
          ),
        ),
      ],
    );
  }
}

class _WeekSummaryCard extends StatelessWidget {
  const _WeekSummaryCard({required this.records, required this.now});

  final List<ActionSessionRecord> records;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final restStyle = textTheme.bodySmall?.copyWith(color: colors.textTertiary);

    final today = DateTime(now.year, now.month, now.day);
    // 近 7 天(含今天),index 0 = 6 天前 … index 6 = 今天
    final dayMinutes = List<int>.filled(7, 0);
    var weekCount = 0;
    for (final record in records) {
      final completed = record.completedAt.toLocal();
      final day = DateTime(completed.year, completed.month, completed.day);
      final offset = today.difference(day).inDays;
      if (offset < 0 || offset > 6) {
        continue;
      }
      dayMinutes[6 - offset] += (record.durationSec / 60).round();
      weekCount++;
    }
    final weekMinutes = dayMinutes.fold<int>(0, (a, b) => a + b);
    final maxMinutes = dayMinutes
        .fold<int>(0, (a, b) => a > b ? a : b)
        .clamp(1, 1 << 30);

    return Container(
      padding: const EdgeInsets.all(CoFitDimens.spacingMd),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusLg),
        border: Border.all(
          color: colors.borderSubtle,
          width: CoFitDimens.borderWidthHairline,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.actionHistoryThisWeek,
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.textTertiary,
                    fontWeight: CoFitFontWeights.label,
                  ),
                ),
                const SizedBox(height: CoFitDimens.spacingXs),
                Text.rich(
                  TextSpan(
                    children: [
                      ..._emphasizeNumber(
                        l10n.actionHistoryWeekWorkouts(weekCount),
                        weekCount,
                        numberStyle: textTheme.titleLarge?.copyWith(
                          color: colors.primaryMain,
                          fontWeight: CoFitFontWeights.heading,
                        ),
                        restStyle: restStyle,
                      ),
                      TextSpan(text: ' · ', style: restStyle),
                      ..._emphasizeNumber(
                        l10n.commonDurationMinutes(weekMinutes),
                        weekMinutes,
                        numberStyle: textTheme.titleLarge?.copyWith(
                          fontWeight: CoFitFontWeights.heading,
                        ),
                        restStyle: restStyle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: CoFitDimens.sizeHistoryChartHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: CoFitDimens.spacingXs,
              children: [
                for (var i = 0; i < 7; i++)
                  Container(
                    width: CoFitDimens.sizeHistoryChartBar,
                    height: dayMinutes[i] == 0
                        ? CoFitDimens.sizeHistoryChartBar
                        : CoFitDimens.sizeHistoryChartHeight *
                              (dayMinutes[i] / maxMinutes).clamp(0.2, 1.0),
                    decoration: BoxDecoration(
                      color: dayMinutes[i] == 0
                          ? colors.textPrimary.withValues(
                              alpha: CoFitOpacities.chartEmpty,
                            )
                          : (i == 6
                                ? colors.primaryMain
                                : colors.primaryMain.withValues(
                                    alpha: CoFitOpacities.chartDim,
                                  )),
                      borderRadius: BorderRadius.circular(CoFitDimens.radiusXs),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 一句「3 次」「25 min」里把数字单独加重:数字在句子里的位置、前后的字
/// 由各语言的文案决定,这里只负责找到它换个样式。
List<TextSpan> _emphasizeNumber(
  String text,
  int number, {
  required TextStyle? numberStyle,
  required TextStyle? restStyle,
}) {
  final digits = '$number';
  final at = text.indexOf(digits);
  if (at < 0) {
    return [TextSpan(text: text, style: restStyle)];
  }
  final end = at + digits.length;
  return [
    if (at > 0) TextSpan(text: text.substring(0, at), style: restStyle),
    TextSpan(text: digits, style: numberStyle),
    if (end < text.length)
      TextSpan(text: text.substring(end), style: restStyle),
  ];
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({
    required this.record,
    required this.name,
    required this.timeLabel,
    this.memoSummary,
    this.onTap,
  });

  final ActionSessionRecord record;
  final String name;
  final String timeLabel;
  final String? memoSummary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final type = ActionType.fromRaw(record.actionKey);
    final minutes = (record.durationSec / 60).round().clamp(1, 999);
    final l10n = context.l10n;
    final prescription = sessionPrescriptionText(l10n, record);

    final row = Container(
      key: ValueKey('history_record_${record.sessionId}'),
      padding: const EdgeInsets.symmetric(
        horizontal: CoFitDimens.spacingMd,
        vertical: CoFitDimens.spacingSm,
      ),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
        border: Border.all(
          color: colors.borderSubtle,
          width: CoFitDimens.borderWidthHairline,
        ),
      ),
      child: Row(
        spacing: CoFitDimens.spacingMd,
        children: [
          Container(
            width: CoFitDimens.sizeCardTypeBar,
            height: CoFitDimens.sizeTypeBarHeight,
            decoration: BoxDecoration(
              color: type.mainOf(colors),
              borderRadius: BorderRadius.circular(CoFitDimens.radiusXs),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: CoFitFontWeights.heading,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  [
                    type.labelOf(l10n),
                    l10n.commonDurationMinutes(minutes),
                    if (prescription.isNotEmpty) prescription,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.textTertiary,
                  ),
                ),
                if (memoSummary != null)
                  Text(
                    memoSummary!,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          Text(
            timeLabel,
            style: textTheme.labelSmall?.copyWith(color: colors.textDisabled),
          ),
        ],
      ),
    );
    if (onTap == null) {
      return row;
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: row,
    );
  }
}
