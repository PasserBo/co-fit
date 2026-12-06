import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/entity/action_type.dart';
import 'action_type_style.dart';

/// 一副牌组里四种类型的比例条(牌组详情、组牌页)。没有卡时是一条空轨道。
class DeckTypeMixBar extends StatelessWidget {
  const DeckTypeMixBar({required this.typeCounts, super.key});

  final Map<ActionType, int> typeCounts;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final l10n = context.l10n;
    final parts = [
      for (final type in ActionType.values)
        if ((typeCounts[type] ?? 0) > 0) (type, typeCounts[type]!),
    ];

    return Semantics(
      label: [
        l10n.actionDeckTypeMix,
        for (final (type, count) in parts) '${type.labelOf(l10n)} $count',
      ].join(l10n.actionDeckTraitSeparator),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(CoFitDimens.radiusXs),
        child: SizedBox(
          height: CoFitDimens.sizeCardTypeBar,
          child: parts.isEmpty
              ? ColoredBox(color: colors.borderSubtle)
              : Row(
                  children: [
                    for (final (type, count) in parts)
                      Expanded(
                        flex: count,
                        child: ColoredBox(color: type.mainOf(colors)),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
