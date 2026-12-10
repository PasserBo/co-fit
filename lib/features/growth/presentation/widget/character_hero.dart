import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/faction.dart';
import '../../domain/growth_config.dart';
import '../growth_texts.dart';
import 'growth_bar.dart';

/// 小人页最上面的一块(纯展示):小人([figure] 由页面给)+ 阶段名 + 星 +
/// 到下一阶段的进度 + 派别。
class CharacterHero extends StatelessWidget {
  const CharacterHero({
    required this.figure,
    required this.progress,
    this.faction,
    super.key,
  });

  final Widget figure;
  final GrowthProgress progress;

  /// 派别;做得太少时为 null,不写这一行。
  final Faction? faction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(CoFitDimens.spacingLg),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusLg),
        border: Border.all(
          color: colors.borderSubtle,
          width: CoFitDimens.borderWidthHairline,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          figure,
          const SizedBox(height: CoFitDimens.spacingMd),
          Text(
            growthStageLabel(l10n, progress.stage),
            key: const ValueKey('character_stage'),
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: CoFitFontWeights.heading,
            ),
          ),
          if (progress.stars > 0) ...[
            const SizedBox(height: CoFitDimens.spacingXs),
            Text(
              l10n.growthStars(progress.stars),
              key: const ValueKey('character_stars'),
              style: textTheme.labelSmall?.copyWith(color: colors.primaryMain),
            ),
          ],
          const SizedBox(height: CoFitDimens.spacingMd),
          GrowthBar(fraction: progress.fraction),
          const SizedBox(height: CoFitDimens.spacingSm),
          Text(
            growthToGoText(l10n, progress),
            key: const ValueKey('character_to_go'),
            textAlign: TextAlign.center,
            style: textTheme.labelSmall?.copyWith(color: colors.textSecondary),
          ),
          if (faction != null) ...[
            const SizedBox(height: CoFitDimens.spacingXs),
            Text(
              factionText(l10n, faction!),
              key: const ValueKey('character_faction'),
              style: textTheme.labelSmall?.copyWith(color: colors.textTertiary),
            ),
          ],
        ],
      ),
    );
  }
}

/// 小人页上的一行入口(纯展示):图标 + 名字 + 右侧的值 + 箭头。
class CharacterEntryRow extends StatelessWidget {
  const CharacterEntryRow({
    required this.icon,
    required this.label,
    this.value,
    this.valueLeading,
    this.valueEmphasized = false,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;

  /// 右侧的文字(现在的值);null = 不写。
  final String? value;

  /// 右侧文字前面的小东西(如身体色的色点)。
  final Widget? valueLeading;

  /// 右侧的文字是在请用户做一件事(如还没选颜色):用主色、加粗。
  final bool valueEmphasized;

  /// null = 这一行只是展示,不可点、没有箭头。
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: CoFitDimens.sizeMinTapTarget,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CoFitDimens.spacingMd,
            vertical: CoFitDimens.spacingSm,
          ),
          child: Row(
            spacing: CoFitDimens.spacingMd,
            children: [
              Container(
                width: CoFitDimens.sizeCardIconBlock,
                height: CoFitDimens.sizeCardIconBlock,
                decoration: BoxDecoration(
                  color: colors.primarySubtle,
                  borderRadius: BorderRadius.circular(CoFitDimens.radiusSm),
                ),
                child: Icon(
                  icon,
                  size: CoFitDimens.sizeCardIcon,
                  color: colors.primaryMain,
                ),
              ),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.labelLarge?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: CoFitFontWeights.label,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ?valueLeading,
              if (value != null)
                Text(
                  value!,
                  style: textTheme.labelMedium?.copyWith(
                    color: valueEmphasized
                        ? colors.primaryMain
                        : colors.textSecondary,
                    fontWeight: valueEmphasized ? CoFitFontWeights.label : null,
                  ),
                ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right_rounded,
                  size: CoFitDimens.spacingXl,
                  color: colors.textTertiary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
