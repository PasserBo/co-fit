import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';

/// 小人页点「汗滴」出来的面板(change add-sweat-drops;种子版本):
/// 现在有多少、怎么来的、能用在哪。纯展示。
class SweatSheet extends StatelessWidget {
  const SweatSheet({required this.balance, super.key});

  final int balance;

  static Future<void> show(BuildContext context, {required int balance}) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (_) => SweatSheet(balance: balance),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(CoFitDimens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.sweatName,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: CoFitFontWeights.heading,
              ),
            ),
            const SizedBox(height: CoFitDimens.spacingSm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.water_drop_rounded, color: colors.statusInfo),
                const SizedBox(width: CoFitDimens.spacingXs),
                Text(
                  '$balance',
                  key: const ValueKey('sweat_sheet_balance'),
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: CoFitFontWeights.heading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: CoFitDimens.spacingMd),
            Text(
              l10n.sweatSheetHow,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: CoFitDimens.spacingSm),
            Text(
              l10n.sweatSheetUse,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
