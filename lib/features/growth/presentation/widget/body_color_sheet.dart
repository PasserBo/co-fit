import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_avatar_colors.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../growth_texts.dart';

/// 选身体色的面板(change add-character-growth;无定稿设计,沿用底部弹层样式)。
/// 纯展示:一排色块,当前的有描边和勾;点一个以 Navigator.pop 返回它的键。
class BodyColorSheet extends StatelessWidget {
  const BodyColorSheet({required this.current, super.key});

  /// 现在的身体色(键)。
  final String current;

  static Future<String?> show(BuildContext context, {required String current}) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (_) => BodyColorSheet(current: current),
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
              l10n.bodyColorTitle,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: CoFitFontWeights.heading,
              ),
            ),
            const SizedBox(height: CoFitDimens.spacingXs),
            Text(
              l10n.bodyColorHint,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: CoFitDimens.spacingLg),
            BodyColorSwatches(
              current: current,
              onPick: (key) => Navigator.of(context).pop(key),
            ),
          ],
        ),
      ),
    );
  }
}

/// 一排身体色的色块(选色面板与首次进入的页面共用)。纯展示:
/// [current] 那一个有描边和勾;点一个回调它的键;[onPick] 为 null = 不可点。
class BodyColorSwatches extends StatelessWidget {
  const BodyColorSwatches({
    required this.current,
    required this.onPick,
    super.key,
  });

  /// 现在的身体色(键)。
  final String current;
  final ValueChanged<String>? onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: CoFitDimens.spacingMd,
      runSpacing: CoFitDimens.spacingMd,
      children: [
        for (final key in CoFitAvatarColors.keys)
          _Swatch(
            colorKey: key,
            selected: key == current,
            label: bodyColorName(l10n, key),
            onTap: onPick == null ? null : () => onPick!(key),
          ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.colorKey,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final String colorKey;
  final bool selected;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        key: ValueKey('body_color_$colorKey'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: CoFitDimens.sizeBodySwatch,
          height: CoFitDimens.sizeBodySwatch,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: CoFitAvatarColors.of(colorKey),
            border: Border.all(
              color: selected ? colors.primaryMain : colors.borderStrong,
              width: selected
                  ? CoFitDimens.borderWidthProgressRing
                  : CoFitDimens.borderWidthHairline,
            ),
          ),
          child: selected
              ? Icon(
                  Icons.check_rounded,
                  key: ValueKey('body_color_selected_$colorKey'),
                  size: CoFitDimens.spacingXl,
                  color: colors.primaryOn,
                )
              : null,
        ),
      ),
    );
  }
}
