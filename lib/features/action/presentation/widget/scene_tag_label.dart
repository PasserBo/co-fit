import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/entity/card_scene_tag.dart';
import 'card_scene_tag_style.dart';

/// 带文字的场景标签(图标 + 名称),只读:卡片详情里列出这张卡的全部场景。
class SceneTagLabel extends StatelessWidget {
  const SceneTagLabel({required this.tag, super.key});

  final CardSceneTag tag;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CoFitDimens.spacingSm,
        vertical: CoFitDimens.spacingXs,
      ),
      decoration: BoxDecoration(
        color: colors.bgDeep,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusSm),
        border: Border.all(
          color: colors.borderSubtle,
          width: CoFitDimens.borderWidthHairline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: CoFitDimens.spacingXs,
        children: [
          Icon(
            tag.icon,
            size: CoFitDimens.sizeCardIcon,
            color: colors.textSecondary,
          ),
          Text(
            tag.labelOf(context.l10n),
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
