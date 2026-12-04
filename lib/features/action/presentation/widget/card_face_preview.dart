import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/entity/action_source.dart';
import '../../domain/entity/action_type.dart';
import '../card_prescription_text.dart';
import 'action_type_style.dart';

/// 卡面预览(纯展示,#16a 实时预览 / #16b 详情大图共用):
/// 顶部类型色条 + 图标块 + 名称 + 「类型 · 时长 · 强度」meta。
/// [large] = #16b 详情版(更宽、带来源徽章与投影)。
class CardFacePreview extends StatelessWidget {
  const CardFacePreview({
    required this.name,
    required this.type,
    required this.durationSec,
    this.intensityLabel,
    this.amountsText,
    this.source,
    this.large = false,
    super.key,
  });

  final String name;
  final ActionType type;
  final int durationSec;

  /// 卡上存着的强度标签(不是显示文字);认得出的档位按界面语言显示。
  final String? intensityLabel;

  /// 卡上的量(「15 个 · 5 kg」);null 或空 = 不显示这一行。
  final String? amountsText;

  /// null = 不显示来源徽章(创建表单预览态)。
  final ActionSource? source;
  final bool large;

  String _durationLabel(AppLocalizations l10n) {
    if (durationSec < Duration.secondsPerMinute) {
      return l10n.actionDurationSeconds(durationSec);
    }
    final minutes = (durationSec / Duration.secondsPerMinute).round();
    return l10n.commonDurationMinutes(minutes);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final typeColor = type.mainOf(colors);
    final l10n = context.l10n;

    final meta = [
      type.labelOf(l10n),
      _durationLabel(l10n),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: CoFitDimens.sizeCardIconBlock,
                      height: CoFitDimens.sizeCardIconBlock,
                      decoration: BoxDecoration(
                        color: type.subtleOf(colors),
                        borderRadius: BorderRadius.circular(
                          CoFitDimens.radiusSm,
                        ),
                      ),
                      child: Icon(
                        type.icon,
                        size: CoFitDimens.sizeCardIcon,
                        color: typeColor,
                      ),
                    ),
                    if (source != null) _SourceBadge(source: source!),
                  ],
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
