import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/entity/action_template_card.dart';
import '../card_prescription_text.dart';
import 'action_type_style.dart';

/// 牌组详情里的一行卡:类型色条 + 名字 + 「类型 · 时长」,点一下看卡片详情。
class DeckCardRow extends StatelessWidget {
  const DeckCardRow({required this.card, this.onTap, super.key});

  final ActionTemplateCard card;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: CoFitDimens.sizeMinTapTarget,
        ),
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
                color: card.type.mainOf(colors),
                borderRadius: BorderRadius.circular(CoFitDimens.radiusXs),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.name,
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: CoFitFontWeights.heading,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    [
                      card.type.labelOf(l10n),
                      cardDurationText(l10n, card.defaultDurationSec),
                    ].join(l10n.actionDeckTraitSeparator),
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_right_rounded, color: colors.textTertiary),
          ],
        ),
      ),
    );
  }
}
