import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../growth/presentation/widget/growth_bar.dart';
import '../../domain/mastery.dart';
import '../mastery_texts.dart';

/// 卡片详情里的「我和这张卡」(纯展示,spec card-mastery):
/// 档位、做过几次、再几次到下一档、第一次是哪天、一起做过几次。
/// [status] 为 null = 还没做过。
class CardMasterySection extends StatelessWidget {
  const CardMasterySection({
    required this.status,
    this.firstAt,
    this.togetherCount = 0,
    super.key,
  });

  final MasteryStatus? status;
  final DateTime? firstAt;
  final int togetherCount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final status = this.status;
    final secondary = textTheme.labelSmall?.copyWith(
      color: colors.textSecondary,
    );

    return Container(
      padding: const EdgeInsets.all(CoFitDimens.spacingMd),
      decoration: BoxDecoration(
        color: colors.bgApp,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
        border: Border.all(
          color: colors.borderSubtle,
          width: CoFitDimens.borderWidthHairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.masterySectionTitle,
            style: textTheme.labelSmall?.copyWith(color: colors.textTertiary),
          ),
          const SizedBox(height: CoFitDimens.spacingXs),
          if (status == null)
            Text(
              l10n.masteryNeverDone,
              key: const ValueKey('mastery_never'),
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    masteryTierName(l10n, status.tier),
                    key: const ValueKey('mastery_tier'),
                    style: textTheme.titleMedium?.copyWith(
                      color: colors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  l10n.masteryDoneCount(status.count),
                  key: const ValueKey('mastery_count'),
                  style: secondary,
                ),
              ],
            ),
            const SizedBox(height: CoFitDimens.spacingSm),
            GrowthBar(fraction: status.fraction),
            if (!status.isTopTier) ...[
              const SizedBox(height: CoFitDimens.spacingXs),
              Text(
                l10n.masteryToNext(
                  status.toGo,
                  masteryTierName(l10n, status.tier + 1),
                ),
                key: const ValueKey('mastery_to_next'),
                style: secondary,
              ),
            ],
            if (firstAt != null || togetherCount > 0) ...[
              const SizedBox(height: CoFitDimens.spacingSm),
              Wrap(
                spacing: CoFitDimens.spacingMd,
                runSpacing: CoFitDimens.spacingXs,
                children: [
                  if (firstAt != null)
                    Text(
                      l10n.masteryFirstDone(l10n.monthDay(firstAt!)),
                      key: const ValueKey('mastery_first'),
                      style: secondary,
                    ),
                  if (togetherCount > 0)
                    Text(
                      l10n.masteryTogether(togetherCount),
                      key: const ValueKey('mastery_together'),
                      style: secondary,
                    ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
