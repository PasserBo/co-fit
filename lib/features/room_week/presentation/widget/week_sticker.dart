import 'package:flutter/material.dart';

import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';

/// 本周贴纸(种子版本:一枚圆章,上面是那一周的日期)。全部点亮的那一周是金色的。
/// 纯展示。
class WeekSticker extends StatelessWidget {
  const WeekSticker({
    required this.label,
    required this.gold,
    required this.semanticLabel,
    super.key,
  });

  /// 圆章上的字(那一周的第一天)。
  final String label;
  final bool gold;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final tone = gold ? colors.statusPaused : colors.primaryMain;
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Container(
          width: CoFitDimens.sizeWeekSticker,
          height: CoFitDimens.sizeWeekSticker,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(CoFitDimens.spacingXs),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: tone.withValues(alpha: CoFitOpacities.subtle),
            border: Border.all(
              color: tone,
              width: CoFitDimens.borderWidthFocus,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                gold ? Icons.auto_awesome_rounded : Icons.lightbulb_rounded,
                size: CoFitDimens.sizeCardIcon,
                color: tone,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: tone,
                    fontWeight: CoFitFontWeights.heading,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
