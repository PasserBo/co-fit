import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/mastery.dart';
import '../mastery_texts.dart';

/// 牌库卡片下方的熟练度(纯展示):档位名 + 几个进度点(到下一档走了多少)。
/// 不显示总次数;最高档全亮。
class MasteryDots extends StatelessWidget {
  const MasteryDots({required this.status, super.key});

  final MasteryStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final lit = masteryLitDots(status);
    final l10n = context.l10n;
    final name = masteryTierName(l10n, status.tier);

    return Semantics(
      label: status.isTopTier
          ? name
          : '$name, ${l10n.masteryToNext(status.toGo, masteryTierName(l10n, status.tier + 1))}',
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: CoFitDimens.spacingXs,
          children: [
            Flexible(
              child: Text(
                name,
                key: const ValueKey('mastery_tier_name'),
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: colors.textTertiary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            for (var i = 0; i < masteryDotCount; i++)
              Container(
                key: ValueKey(
                  i < lit ? 'mastery_dot_on_$i' : 'mastery_dot_off_$i',
                ),
                width: CoFitDimens.sizeMasteryDot,
                height: CoFitDimens.sizeMasteryDot,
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
