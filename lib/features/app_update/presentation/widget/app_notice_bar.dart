import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';

/// 房间页顶部的公告条(纯展示):和连接状态提示条同一位置、同一样式,
/// 多一个可选的「查看详情」和关闭按钮。
class AppNoticeBar extends StatelessWidget {
  const AppNoticeBar({
    required this.text,
    required this.onDismiss,
    this.onDetails,
    super.key,
  });

  /// 公告正文(已按界面语言选好)。
  final String text;

  /// 没有链接时为 null,不显示「查看详情」。
  final VoidCallback? onDetails;
  final VoidCallback onDismiss;

  /// 正文最多显示几行(公告应当很短;再长就省略)。
  static const maxLines = 3;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final accent = colors.primaryMain;

    return Container(
      padding: const EdgeInsetsDirectional.only(start: CoFitDimens.spacingMd),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusLg),
        border: Border.all(
          color: accent.withValues(alpha: CoFitOpacities.border),
          width: CoFitDimens.borderWidthHairline,
        ),
      ),
      child: Row(
        spacing: CoFitDimens.spacingSm,
        children: [
          Icon(
            Icons.campaign_rounded,
            size: CoFitDimens.sizeCardIcon,
            color: accent,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: CoFitDimens.spacingSm,
              ),
              child: Text(
                text,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.textPrimary,
                ),
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (onDetails != null)
            TextButton(
              key: const ValueKey('app_notice_details'),
              onPressed: onDetails,
              style: TextButton.styleFrom(
                foregroundColor: accent,
                textStyle: textTheme.labelSmall,
                minimumSize: const Size.square(CoFitDimens.sizeMinTapTarget),
                padding: const EdgeInsets.symmetric(
                  horizontal: CoFitDimens.spacingSm,
                ),
              ),
              child: Text(context.l10n.appNoticeDetails),
            ),
          IconButton(
            key: const ValueKey('app_notice_dismiss'),
            tooltip: context.l10n.commonClose,
            onPressed: onDismiss,
            iconSize: CoFitDimens.sizeCardIcon,
            color: colors.textSecondary,
            constraints: const BoxConstraints.tightFor(
              width: CoFitDimens.sizeMinTapTarget,
              height: CoFitDimens.sizeMinTapTarget,
            ),
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}
