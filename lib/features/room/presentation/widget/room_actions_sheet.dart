import 'package:flutter/material.dart';

import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';

/// 房间操作 sheet 可返回的动作。
enum RoomSheetAction {
  leave,
  editInfo,
  invite,
  members,
  toggleMute,
  report,
  dissolve,
}

/// 房间操作 sheet(#17a 定稿):
/// 房主版 = 房名 + amber「房主」徽章 + 编辑房间信息 / 邀请好友 / 成员管理 /
/// 举报 / 解散房间(红);成员版 = 房名 + 房间成员(只读)/ 举报 /
/// 「退出房间」红字行。
/// 成员管理与举报为 UGC 合规必需项(App Store 指南 1.2)。
/// 两版都在举报前多一行「静音通知 / 取消静音」(change add-partner-start-push;
/// [isPushMuted] 为 null 时不显示)。
/// 纯展示:选择动作后以 Navigator.pop(RoomSheetAction) 返回。
class RoomActionsSheet extends StatelessWidget {
  const RoomActionsSheet({
    required this.roomName,
    required this.isOwner,
    this.isPushMuted,
    super.key,
  });

  final String roomName;
  final bool isOwner;

  /// 这个房间的伙伴推送是否已静音;null = 不显示静音行。
  final bool? isPushMuted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    // 房主版有 5 行,小屏 + 大字时可能超过 sheet 默认封顶高度 → 可滚动。
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(CoFitDimens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: CoFitDimens.spacingSm,
              children: [
                Flexible(
                  child: Text(
                    roomName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: CoFitFontWeights.heading,
                    ),
                  ),
                ),
                if (isOwner)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: CoFitDimens.spacingSm,
                      vertical: CoFitDimens.spacingXs / 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.typeCoreSubtle,
                      borderRadius: BorderRadius.circular(CoFitDimens.radiusSm),
                      border: Border.all(
                        color: colors.statusPaused.withValues(
                          alpha: CoFitOpacities.border,
                        ),
                        width: CoFitDimens.borderWidthHairline,
                      ),
                    ),
                    child: Text(
                      '房主',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.statusPaused,
                        fontWeight: CoFitFontWeights.label,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: CoFitDimens.spacingMd),
            if (isOwner) ...[
              RoomActionRow(
                icon: Icons.edit_outlined,
                iconColor: colors.primaryMain,
                iconBg: colors.primarySubtle,
                title: '编辑房间信息',
                subtitle: '名称 · 描述 · 可见性',
                showChevron: true,
                onTap: () =>
                    Navigator.of(context).pop(RoomSheetAction.editInfo),
              ),
              Divider(
                height: CoFitDimens.borderWidthHairline,
                color: colors.borderSubtle,
              ),
              RoomActionRow(
                icon: Icons.ios_share_rounded,
                iconColor: colors.typeFlexibility,
                iconBg: colors.typeFlexibilitySubtle,
                title: '邀请好友',
                subtitle: '分享房间链接',
                showChevron: true,
                onTap: () => Navigator.of(context).pop(RoomSheetAction.invite),
              ),
              Divider(
                height: CoFitDimens.borderWidthHairline,
                color: colors.borderSubtle,
              ),
              RoomActionRow(
                icon: Icons.group_outlined,
                iconColor: colors.statusInfo,
                iconBg: colors.typeFlexibilitySubtle,
                title: '成员管理',
                subtitle: '查看成员 · 移出成员',
                showChevron: true,
                onTap: () => Navigator.of(context).pop(RoomSheetAction.members),
              ),
              Divider(
                height: CoFitDimens.borderWidthHairline,
                color: colors.borderSubtle,
              ),
              if (isPushMuted != null) ...[
                _MuteRow(isMuted: isPushMuted!),
                Divider(
                  height: CoFitDimens.borderWidthHairline,
                  color: colors.borderSubtle,
                ),
              ],
              _ReportRow(),
              Divider(
                height: CoFitDimens.borderWidthHairline,
                color: colors.borderSubtle,
              ),
              RoomActionRow(
                icon: Icons.close_rounded,
                iconColor: colors.statusDanger,
                iconBg: colors.statusDanger.withValues(
                  alpha: CoFitOpacities.dangerFaint,
                ),
                title: '解散房间',
                titleColor: colors.statusDanger,
                subtitle: '房主无法退出,只能解散 · 不可撤销',
                onTap: () =>
                    Navigator.of(context).pop(RoomSheetAction.dissolve),
              ),
            ] else ...[
              RoomActionRow(
                icon: Icons.group_outlined,
                iconColor: colors.statusInfo,
                iconBg: colors.typeFlexibilitySubtle,
                title: '房间成员',
                subtitle: '查看成员 · 在线状态',
                showChevron: true,
                onTap: () => Navigator.of(context).pop(RoomSheetAction.members),
              ),
              Divider(
                height: CoFitDimens.borderWidthHairline,
                color: colors.borderSubtle,
              ),
              if (isPushMuted != null) ...[
                _MuteRow(isMuted: isPushMuted!),
                Divider(
                  height: CoFitDimens.borderWidthHairline,
                  color: colors.borderSubtle,
                ),
              ],
              _ReportRow(),
              Divider(
                height: CoFitDimens.borderWidthHairline,
                color: colors.borderSubtle,
              ),
              RoomActionRow(
                icon: Icons.logout_rounded,
                iconColor: colors.statusDanger,
                iconBg: colors.statusDanger.withValues(
                  alpha: CoFitOpacities.dangerFaint,
                ),
                title: '退出房间',
                titleColor: colors.statusDanger,
                subtitle: '退出后需重新受邀或输入房间 ID',
                onTap: () => Navigator.of(context).pop(RoomSheetAction.leave),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 静音通知行(房主/成员共用):伙伴在这个房间开始运动时不推送。
class _MuteRow extends StatelessWidget {
  const _MuteRow({required this.isMuted});

  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    return RoomActionRow(
      icon: isMuted
          ? Icons.notifications_active_outlined
          : Icons.notifications_off_outlined,
      iconColor: colors.statusPaused,
      iconBg: colors.typeCoreSubtle,
      title: isMuted ? '取消静音' : '静音通知',
      subtitle: isMuted ? '恢复伙伴开始运动的通知' : '伙伴在这里开始运动时不通知我',
      onTap: () => Navigator.of(context).pop(RoomSheetAction.toggleMute),
    );
  }
}

/// 举报行(房主/成员共用)。
class _ReportRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    return RoomActionRow(
      icon: Icons.flag_outlined,
      iconColor: colors.textSecondary,
      iconBg: colors.bgOverlay,
      title: '举报',
      subtitle: '举报房间内容或成员',
      showChevron: true,
      onTap: () => Navigator.of(context).pop(RoomSheetAction.report),
    );
  }
}

/// 操作面板里的一行:图标块 + 标题 + 副标题(成员操作面板也用它)。
class RoomActionRow extends StatelessWidget {
  const RoomActionRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    this.titleColor,
    this.showChevron = false,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final Color? titleColor;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: CoFitDimens.spacingMd,
          horizontal: CoFitDimens.spacingXs,
        ),
        child: Row(
          spacing: CoFitDimens.spacingMd,
          children: [
            Container(
              width: CoFitDimens.sizeCardIconBlock,
              height: CoFitDimens.sizeCardIconBlock,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(CoFitDimens.radiusSm),
              ),
              child: Icon(
                icon,
                size: CoFitDimens.sizeCardIcon,
                color: iconColor,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.labelLarge?.copyWith(
                      color: titleColor ?? colors.textPrimary,
                      fontWeight: CoFitFontWeights.heading,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.textTertiary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (showChevron)
              Icon(
                Icons.chevron_right_rounded,
                size: CoFitDimens.sizeCardIcon,
                color: colors.textTertiary,
              ),
          ],
        ),
      ),
    );
  }
}
