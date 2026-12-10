import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/streak_status.dart';
import '../streak_texts.dart';

/// 连胜的一行摘要(纯展示):火苗 + 「连续 N 周」+ 本周动了几天的小圆点 + 一句提示。
/// 只认 [StreakStatus],不知道规则是按周还是按天算的。
class StreakSummary extends StatefulWidget {
  const StreakSummary({
    required this.status,
    this.pulseTick = 0,
    this.longestAsTrailing = false,
    super.key,
  });

  final StreakStatus status;

  /// 每 +1 播一次强调(火苗放大再回弹):本周刚算数时用。
  final int pulseTick;

  /// 在右上角单独写最长连胜(运动历史页);这时提示那一行不再说最长连胜。
  final bool longestAsTrailing;

  @override
  State<StreakSummary> createState() => _StreakSummaryState();
}

class _StreakSummaryState extends State<StreakSummary>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: CoFitMotion.goalReachedPulse,
  );
  late final Animation<double> _pulseScale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: CoFitDecor.goalReachedPulseScale,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 1,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: CoFitDecor.goalReachedPulseScale,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeIn)),
      weight: 1,
    ),
  ]).animate(_pulse);

  @override
  void didUpdateWidget(StreakSummary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulseTick != oldWidget.pulseTick) {
      _pulse.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final status = widget.status;
    final alive = status.count > 0;
    final showLongest = widget.longestAsTrailing && status.longest > 0;

    return Row(
      children: [
        ScaleTransition(
          scale: _pulseScale,
          child: Container(
            // 与今日进度环同一个直径:两块上下排列时左边对齐。
            width: CoFitDimens.sizeProgressRing,
            height: CoFitDimens.sizeProgressRing,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: alive ? colors.primarySubtle : null,
              border: Border.all(
                color: alive ? colors.primaryBorder : colors.borderStrong,
                width: CoFitDimens.borderWidthHairline,
              ),
            ),
            child: Icon(
              Icons.local_fire_department_rounded,
              size: CoFitDimens.spacingXl,
              color: alive ? colors.primaryMain : colors.textTertiary,
            ),
          ),
        ),
        const SizedBox(width: CoFitDimens.spacingMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.streakLabel,
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.textTertiary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (showLongest) ...[
                    const SizedBox(width: CoFitDimens.spacingSm),
                    Text(
                      l10n.streakLongestWeeks(status.longest),
                      key: const ValueKey('streak_longest'),
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.textTertiary,
                      ),
                      maxLines: 1,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: CoFitDimens.spacingXs),
              Text(
                streakValueText(l10n, status),
                key: const ValueKey('streak_value'),
                style: textTheme.titleMedium?.copyWith(
                  color: colors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: CoFitDimens.spacingXs),
              Row(
                children: [
                  _PeriodDots(status: status),
                  const SizedBox(width: CoFitDimens.spacingSm),
                  Flexible(
                    child: Text(
                      streakHintText(
                        l10n,
                        status,
                        longestWhenIdle: !widget.longestAsTrailing,
                      ),
                      key: const ValueKey('streak_hint'),
                      style: textTheme.labelSmall?.copyWith(
                        color: status.periodQualified
                            ? colors.primaryMain
                            : colors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 本周动了几天:要几天就画几个点,动过的点亮。
class _PeriodDots extends StatelessWidget {
  const _PeriodDots({required this.status});

  final StreakStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final lit = status.periodDays > status.target
        ? status.target
        : status.periodDays;
    return Semantics(
      label: context.l10n.streakWeekProgressSemantics(lit, status.target),
      child: ExcludeSemantics(
        child: Row(
          key: const ValueKey('streak_dots'),
          mainAxisSize: MainAxisSize.min,
          spacing: CoFitDimens.spacingXs,
          children: [
            for (var i = 0; i < status.target; i++)
              AnimatedContainer(
                key: ValueKey(
                  i < lit ? 'streak_dot_on_$i' : 'streak_dot_off_$i',
                ),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : CoFitMotion.progressRoll,
                width: CoFitDimens.sizeStreakDot,
                height: CoFitDimens.sizeStreakDot,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < lit ? colors.primaryMain : colors.borderStrong,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
