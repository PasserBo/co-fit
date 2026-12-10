import 'package:flutter/material.dart';

import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';

/// 一条横向进度条(纯展示):成长到下一阶段的进度、熟练度到下一档的进度共用。
class GrowthBar extends StatelessWidget {
  const GrowthBar({required this.fraction, this.color, super.key});

  /// 0–1。
  final double fraction;

  /// 填充色;不给用主色。
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(CoFitDimens.sizeGrowthBar),
      child: SizedBox(
        height: CoFitDimens.sizeGrowthBar,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: colors.borderStrong),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: fraction.clamp(0.0, 1.0),
              child: ColoredBox(color: color ?? colors.primaryMain),
            ),
          ],
        ),
      ),
    );
  }
}
