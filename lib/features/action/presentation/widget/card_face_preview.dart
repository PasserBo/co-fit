import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/entity/action_source.dart';
import '../../domain/entity/action_type.dart';
import '../card_prescription_text.dart';
import 'action_type_style.dart';
import 'card_face_parts.dart';

/// 卡面预览(纯展示,#16a 实时预览 / #16b 详情大图共用;卡面 v2「豆豆姿势卡」):
/// 顶部类型色条 → 花色 + 类型名(+ 来源徽章)→ 小人定格在这个动作上
/// → 名称 → 「时长 · 强度」→ 量。
/// [large] = #16b 详情版(更宽、小人更大)。
class CardFacePreview extends StatelessWidget {
  const CardFacePreview({
    required this.name,
    required this.type,
    required this.durationSec,
    this.motionId,
    this.figure,
    this.intensityLabel,
    this.amountsText,
    this.source,
    this.large = false,
    super.key,
  });

  final String name;
  final ActionType type;
  final int durationSec;

  /// 卡上指定的小人动作;null 或不认识 → 该类型的原型动作。
  final String? motionId;

  /// 不为 null 时代替定格小人(详情里放会动的预览);
  /// 尺寸按 [figureHeight] 给。
  final Widget? figure;

  /// 卡上存着的强度标签(不是显示文字);认得出的档位按界面语言显示。
  final String? intensityLabel;

  /// 卡上的量(「15 个 · 5 kg」);null 或空 = 不显示这一行。
  final String? amountsText;

  /// null = 不显示来源徽章(创建表单预览态)。
  final ActionSource? source;
  final bool large;

  /// 卡面上小人的形体高:详情大卡用 hero 尺寸,预览用房间里好友小人的尺寸。
  double get figureHeight =>
      large ? CoFitDimens.sizeFigureHero : CoFitDimens.sizeFigureFriend;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final typeColor = type.mainOf(colors);
    final l10n = context.l10n;

    final meta = [
      cardDurationText(l10n, durationSec),
      if (intensityLabel != null && intensityLabel!.isNotEmpty)
        cardIntensityName(l10n, intensityLabel!),
    ].join(' · ');

    // 小屏 375 下创建预览缩窄(#16a 附注)。
    final compact =
        MediaQuery.sizeOf(context).width <= CoFitDimens.sizeAuthFormMaxWidth;
    final width = large
        ? CoFitDimens.sizeCardPreviewLg
        : (compact
              ? CoFitDimens.sizeCardPreviewCompact
              : CoFitDimens.sizeCardPreview);

    return Container(
      width: width,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.bgDeep,
        borderRadius: BorderRadius.circular(
          large ? CoFitDimens.radiusLg : CoFitDimens.radiusMd,
        ),
        border: Border.all(
          color: colors.borderStrong,
          width: CoFitDimens.borderWidthHairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: CoFitDimens.sizeCardTypeBar, color: typeColor),
          Padding(
            padding: const EdgeInsets.all(CoFitDimens.spacingSm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                CardFaceHeader(
                  type: type,
                  trailing: source == null
                      ? null
                      : _SourceBadge(source: source!),
                ),
                const SizedBox(height: CoFitDimens.spacingXs),
                CardPosePanel(
                  type: type,
                  motionId: motionId,
                  figureHeight: figureHeight,
                  figure: figure,
                ),
                const SizedBox(height: CoFitDimens.spacingSm),
                Text(
                  name.isEmpty ? l10n.actionCardUnnamed : name,
                  style: (large ? textTheme.titleMedium : textTheme.labelLarge)
                      ?.copyWith(fontWeight: CoFitFontWeights.heading),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: CoFitDimens.spacingXs),
                Text(
                  meta,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.textTertiary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (amountsText != null && amountsText!.isNotEmpty) ...[
                  const SizedBox(height: CoFitDimens.spacingXs),
                  Text(
                    amountsText!,
                    key: const ValueKey('card_face_amounts'),
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.source});

  final ActionSource source;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final isCustom = source == ActionSource.custom;
    final l10n = context.l10n;
    final label = switch (source) {
      ActionSource.official => l10n.actionCardSourceOfficial,
      ActionSource.custom => l10n.actionCardSourceCustom,
      ActionSource.friendShared => l10n.actionCardSourceFriend,
    };
    final color = switch (source) {
      ActionSource.official => colors.textTertiary,
      ActionSource.custom => colors.primaryMain,
      ActionSource.friendShared => colors.statusInfo,
    };

    return Container(
      padding: const EdgeInsets.all(CoFitDimens.spacingXs),
      decoration: BoxDecoration(
        color: isCustom ? colors.primarySubtle : colors.bgSurface,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusSm),
        border: Border.all(
          color: isCustom ? colors.primaryBorder : colors.borderStrong,
          width: CoFitDimens.borderWidthHairline,
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: CoFitFontWeights.label,
        ),
      ),
    );
  }
}
