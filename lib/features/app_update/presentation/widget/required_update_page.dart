import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../avatar/presentation/idle_avatar_figure.dart';

/// 「请更新」页(纯展示):版本低于最低支持版本时挡在所有页面之前,
/// 唯一的操作是「去更新」。
///
/// 放在 `MaterialApp.builder` 里、Navigator 之外:这里没有 Overlay,
/// 不要用 Tooltip / 弹层。
class RequiredUpdatePage extends StatelessWidget {
  const RequiredUpdatePage({required this.onUpdate, super.key});

  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: CoFitDimens.sizeAuthFormMaxWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.all(CoFitDimens.spacing3xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: CoFitDimens.spacingLg,
                  children: [
                    const Center(
                      child: IdleAvatarFigure(
                        figureHeight: CoFitDimens.sizeFigureHero,
                      ),
                    ),
                    Column(
                      spacing: CoFitDimens.spacingXs,
                      children: [
                        Text(
                          l10n.appUpdateRequiredTitle,
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: CoFitFontWeights.heading,
                          ),
                        ),
                        Text(
                          l10n.appUpdateRequiredBody,
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                    FilledButton(
                      key: const ValueKey('app_update_required_update'),
                      onPressed: onUpdate,
                      child: Text(l10n.appUpdateAction),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
