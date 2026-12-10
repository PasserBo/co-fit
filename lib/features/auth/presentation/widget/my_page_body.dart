import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/floating_dock.dart';

/// 「我的」页纯展示层(10a 形象优先,2026-08-01 决议:内容收敛到已实现功能)。
/// 英雄区(占位小人 + 名字 + 可选「编辑形象」,回调为 null 时隐藏)+ 真实数据统计块 + 账号分组 + 退出登录。
/// 10a 中的 连续打卡 / 灵动岛 / 串门 等未实现功能不做;「通知」分组只放已实现的推送开关
/// (change add-partner-start-push,沿用 10a「通知与隐私」的开关行样式)。
class MyPageBody extends StatelessWidget {
  const MyPageBody({
    required this.displayName,
    required this.handle,
    required this.roomCount,
    required this.deckCount,
    required this.cardCount,
    this.email,
    this.sessionCount,
    this.totalDurationMin,
    this.onEditAvatar,
    this.onEditNickname,
    this.onOpenHistory,
    this.onOpenMyRooms,
    this.onDiscoverRooms,
    this.onCreateRoom,
    this.onSignOut,
    this.onDeleteAccount,
    this.onOpenPrivacyPolicy,
    this.onOpenTerms,
    this.partnerStartPushOn,
    this.onPartnerStartPushChanged,
    this.onOpenSystemNotificationSettings,
    this.blockedUserCount = 0,
    this.asSettings = false,
    this.onClose,
    this.onOpenBlockedUsers,
    super.key,
  });

  /// 作为「设置」显示:标题是「设置」,不放统计格与「运动」分组(归小人页)。
  final bool asSettings;

  /// 标题行右侧的关闭按钮(设置 → 回到小人页);null = 不显示。
  final VoidCallback? onClose;

  final String displayName;

  /// @handle(uid 截断,G5 占位)。
  final String handle;
  final int roomCount;
  final int deckCount;
  final int cardCount;
  final String? email;

  /// 运动统计(M3 会话历史;null = 数据未加载,不显示该分组)。
  final int? sessionCount;
  final int? totalDurationMin;
  final VoidCallback? onEditAvatar;
  final VoidCallback? onEditNickname;

  /// 点运动统计行 → 运动历史页(#18)。
  final VoidCallback? onOpenHistory;

  /// 房间分组(我的房间 / 发现公开房间 / 新建房间);三者都为 null 时不显示该分组。
  final VoidCallback? onOpenMyRooms;
  final VoidCallback? onDiscoverRooms;
  final VoidCallback? onCreateRoom;
  final VoidCallback? onSignOut;

  /// 删除账号(Apple 上架要求);null 时不显示该入口。
  final VoidCallback? onDeleteAccount;

  /// 法律文档(两者都为 null 时不显示「关于」分组)。
  final VoidCallback? onOpenPrivacyPolicy;
  final VoidCallback? onOpenTerms;

  /// 「伙伴开始运动时通知我」开关的当前值;null 时不显示「通知」分组。
  final bool? partnerStartPushOn;
  final ValueChanged<bool>? onPartnerStartPushChanged;

  /// 系统通知权限被拒时非 null:分组里多一行说明,点了去系统设置。
  final VoidCallback? onOpenSystemNotificationSettings;

  /// 「已屏蔽的用户」一行(change add-block-user):行尾显示人数(0 时不显示);
  /// [onOpenBlockedUsers] 为 null 时不显示这一行。
  final int blockedUserCount;
  final VoidCallback? onOpenBlockedUsers;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        CoFitDimens.spacingLg,
        CoFitDimens.spacingSm,
        CoFitDimens.spacingLg,
        CoFitDimens.spacingLg,
      ),
      children: [
        Padding(
          // 标题行给悬浮 dock 让位(同牌库页)
          padding: const EdgeInsets.only(
            left: FloatingDock.collapsedWidth + CoFitDimens.spacingSm,
            bottom: CoFitDimens.spacingSm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  asSettings ? l10n.characterSettings : l10n.authMeTitle,
                  style: textTheme.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (onClose != null)
                IconButton(
                  key: const ValueKey('settings_close'),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: onClose,
                  icon: const Icon(Icons.close_rounded),
                  color: colors.textSecondary,
                  constraints: const BoxConstraints(
                    minWidth: CoFitDimens.sizeMinTapTarget,
                    minHeight: CoFitDimens.sizeMinTapTarget,
                  ),
                ),
            ],
          ),
        ),
        _HeroCard(
          displayName: displayName,
          handle: handle,
          onEditAvatar: onEditAvatar,
        ),
        if (!asSettings) ...[
          const SizedBox(height: CoFitDimens.spacingMd),
          Row(
            spacing: CoFitDimens.spacingSm,
            children: [
              Expanded(
                child: _StatTile(
                  value: '$roomCount',
                  label: l10n.authMeStatRooms,
                  valueColor: colors.primaryMain,
                ),
              ),
              Expanded(
                child: _StatTile(
                  value: '$deckCount',
                  label: l10n.authMeStatDecks,
                  valueColor: colors.statusPaused,
                ),
              ),
              Expanded(
                child: _StatTile(
                  value: '$cardCount',
                  label: l10n.authMeStatCards,
                  valueColor: colors.textPrimary,
                ),
              ),
            ],
          ),
        ],
        if (!asSettings &&
            sessionCount != null &&
            totalDurationMin != null) ...[
          const SizedBox(height: CoFitDimens.spacingLg),
          _GroupLabel(l10n.authMeGroupWorkouts),
          _SettingsGroup(
            children: [
              _SettingsRow(
                iconColor: colors.statusActive,
                iconBg: colors.primarySubtle,
                icon: Icons.timer_outlined,
                label: l10n.authMeTotalDuration,
                trailing: l10n.authMeTotalDurationValue(totalDurationMin!),
                onTap: onOpenHistory,
              ),
              _SettingsRow(
                iconColor: colors.statusInfo,
                iconBg: colors.typeFlexibilitySubtle,
                icon: Icons.check_circle_outline_rounded,
                label: l10n.authMeSessionCount,
                trailing: l10n.authMeSessionCountValue(sessionCount!),
                onTap: onOpenHistory,
              ),
            ],
          ),
        ],
        if (onOpenMyRooms != null ||
            onDiscoverRooms != null ||
            onCreateRoom != null) ...[
          const SizedBox(height: CoFitDimens.spacingLg),
          _GroupLabel(l10n.authMeGroupRooms),
          _SettingsGroup(
            children: [
              if (onOpenMyRooms != null)
                _SettingsRow(
                  iconColor: colors.primaryMain,
                  iconBg: colors.primarySubtle,
                  icon: Icons.home_rounded,
                  label: l10n.authMeMyRooms,
                  trailing: l10n.authMeRoomCountValue(roomCount),
                  onTap: onOpenMyRooms,
                ),
              if (onDiscoverRooms != null)
                _SettingsRow(
                  iconColor: colors.statusInfo,
                  iconBg: colors.typeFlexibilitySubtle,
                  icon: Icons.explore_rounded,
                  label: l10n.authMeDiscoverRooms,
                  trailing: '',
                  onTap: onDiscoverRooms,
                ),
              if (onCreateRoom != null)
                _SettingsRow(
                  iconColor: colors.statusPaused,
                  iconBg: colors.typeCoreSubtle,
                  icon: Icons.add_rounded,
                  label: l10n.authMeCreateRoom,
                  trailing: '',
                  onTap: onCreateRoom,
                ),
            ],
          ),
        ],
        if (partnerStartPushOn != null) ...[
          const SizedBox(height: CoFitDimens.spacingLg),
          _GroupLabel(l10n.authMeGroupNotifications),
          _SettingsGroup(
            children: [
              _SettingsToggleRow(
                iconColor: colors.primaryMain,
                iconBg: colors.primarySubtle,
                icon: Icons.notifications_active_outlined,
                label: l10n.authMePartnerStartPush,
                value: partnerStartPushOn!,
                onChanged: onPartnerStartPushChanged,
              ),
              if (onOpenSystemNotificationSettings != null)
                _SettingsRow(
                  iconColor: colors.statusPaused,
                  iconBg: colors.typeCoreSubtle,
                  icon: Icons.notifications_off_outlined,
                  label: l10n.authMeSystemNotificationsOff,
                  trailing: l10n.authMeOpenSettings,
                  onTap: onOpenSystemNotificationSettings,
                ),
            ],
          ),
        ],
        const SizedBox(height: CoFitDimens.spacingLg),
        _GroupLabel(l10n.authMeGroupAccount),
        _SettingsGroup(
          children: [
            _SettingsRow(
              iconColor: colors.primaryMain,
              iconBg: colors.primarySubtle,
              icon: Icons.badge_outlined,
              label: l10n.authNicknameLabel,
              trailing: displayName,
              onTap: onEditNickname,
            ),
            _SettingsRow(
              iconColor: colors.statusPaused,
              iconBg: colors.typeCoreSubtle,
              icon: Icons.mail_outline_rounded,
              label: l10n.authEmailLabel,
              trailing: email ?? l10n.authMeEmailNotLinked,
            ),
            if (onOpenBlockedUsers != null)
              _SettingsRow(
                iconColor: colors.textSecondary,
                iconBg: colors.bgOverlay,
                icon: Icons.block_rounded,
                label: l10n.blockListTitle,
                trailing: blockedUserCount > 0 ? '$blockedUserCount' : '',
                onTap: onOpenBlockedUsers,
              ),
          ],
        ),
        if (onOpenPrivacyPolicy != null || onOpenTerms != null) ...[
          const SizedBox(height: CoFitDimens.spacingLg),
          _GroupLabel(l10n.authMeGroupAbout),
          _SettingsGroup(
            children: [
              if (onOpenPrivacyPolicy != null)
                _SettingsRow(
                  iconColor: colors.textSecondary,
                  iconBg: colors.bgOverlay,
                  icon: Icons.privacy_tip_outlined,
                  label: l10n.authPrivacyPolicy,
                  trailing: '',
                  onTap: onOpenPrivacyPolicy,
                ),
              if (onOpenTerms != null)
                _SettingsRow(
                  iconColor: colors.textSecondary,
                  iconBg: colors.bgOverlay,
                  icon: Icons.description_outlined,
                  label: l10n.authTermsOfUse,
                  trailing: '',
                  onTap: onOpenTerms,
                ),
            ],
          ),
        ],
        const SizedBox(height: CoFitDimens.spacingLg),
        // 退出登录:独立 danger 卡片(README §5)
        GestureDetector(
          onTap: onSignOut,
          child: Container(
            padding: const EdgeInsets.symmetric(
              vertical: CoFitDimens.spacingMd,
            ),
            decoration: BoxDecoration(
              color: colors.bgSurface,
              borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
              border: Border.all(
                color: colors.borderSubtle,
                width: CoFitDimens.borderWidthHairline,
              ),
            ),
            child: Center(
              child: Text(
                l10n.authSignOut,
                style: textTheme.labelLarge?.copyWith(
                  color: colors.statusDanger,
                ),
              ),
            ),
          ),
        ),
        if (onDeleteAccount != null) ...[
          const SizedBox(height: CoFitDimens.spacingSm),
          GestureDetector(
            onTap: onDeleteAccount,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: CoFitDimens.spacingMd,
              ),
              child: Center(
                child: Text(
                  l10n.authDeleteAccount,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textTertiary,
                    decoration: TextDecoration.underline,
                    decorationColor: colors.textTertiary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.displayName,
    required this.handle,
    this.onEditAvatar,
  });

  final String displayName;
  final String handle;
  final VoidCallback? onEditAvatar;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        // #10a hero 渐变底:surface → deep 的斜向过渡
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.bgSurface, colors.bgDeep],
        ),
        borderRadius: BorderRadius.circular(CoFitDimens.radiusXl),
        border: Border.all(
          color: colors.borderSubtle,
          width: CoFitDimens.borderWidthHairline,
        ),
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // 顶部 lime 光晕
          Positioned(
            top: -CoFitDimens.sizeHeroGlow / 4,
            child: Container(
              width: CoFitDimens.sizeHeroGlow,
              height: CoFitDimens.sizeHeroGlow,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    colors.primaryMain.withValues(alpha: CoFitOpacities.glow),
                    colors.primaryMain.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(CoFitDimens.spacingXl),
            child: Column(
              children: [
                _HeroFigure(color: colors.primaryMain),
                const SizedBox(height: CoFitDimens.spacingMd),
                Text(
                  displayName,
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: CoFitDimens.spacingXs),
                Text(
                  '@$handle',
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.textTertiary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (onEditAvatar != null) ...[
                  const SizedBox(height: CoFitDimens.spacingMd),
                  GestureDetector(
                    onTap: onEditAvatar,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CoFitDimens.spacingLg,
                        vertical: CoFitDimens.spacingSm,
                      ),
                      decoration: ShapeDecoration(
                        color: colors.primaryMain,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        context.l10n.authMeEditBuddy,
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.primaryOn,
                          fontWeight: CoFitFontWeights.heading,
                        ),
                      ),
                    ),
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

/// 英雄区占位小人(头 + 身),比例按 #10a mock 从总高推导;接 Rive 后替换。
class _HeroFigure extends StatelessWidget {
  const _HeroFigure({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    const height = CoFitDimens.sizeFigureHero;
    final head = height * 0.38;
    final bodyW = height * 0.47;
    final bodyH = height * 0.58;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: head,
          height: head,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: CoFitOpacities.subtle),
                spreadRadius: CoFitDimens.spacingXs,
              ),
            ],
          ),
        ),
        SizedBox(height: height * 0.04),
        Container(
          width: bodyW,
          height: bodyH,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(CoFitDimens.radiusLg),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  final String value;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: CoFitDimens.spacingMd),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(color: valueColor),
          ),
          const SizedBox(height: CoFitDimens.spacingXs),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(color: colors.textTertiary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    return Padding(
      padding: const EdgeInsets.only(
        left: CoFitDimens.spacingXs,
        bottom: CoFitDimens.spacingSm,
      ),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: colors.textDisabled),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: CoFitDimens.borderWidthHairline,
                color: colors.borderSubtle,
                indent:
                    CoFitDimens.sizeCardIconBlock + CoFitDimens.spacingMd * 2,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    final row = Padding(
      padding: const EdgeInsets.all(CoFitDimens.spacingMd),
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
            child: Icon(icon, size: CoFitDimens.sizeCardIcon, color: iconColor),
          ),
          Expanded(
            child: Text(label, style: textTheme.bodyMedium, maxLines: 1),
          ),
          Flexible(
            child: Text(
              trailing,
              style: textTheme.bodySmall?.copyWith(color: colors.textTertiary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.chevron_right_rounded,
              size: CoFitDimens.sizeCardIcon,
              color: colors.textTertiary,
            ),
        ],
      ),
    );

    if (onTap == null) {
      return row;
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: row,
    );
  }
}

/// 开关行(10a「通知与隐私」):图标块 + 文案 + 开关,整行可点。
class _SettingsToggleRow extends StatelessWidget {
  const _SettingsToggleRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return MergeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CoFitDimens.spacingMd,
            vertical: CoFitDimens.spacingXs,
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
                child: Text(
                  label,
                  style: textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                activeTrackColor: colors.primaryMain,
                activeThumbColor: colors.primaryOn,
                inactiveTrackColor: colors.bgOverlay,
                inactiveThumbColor: colors.textTertiary,
                trackOutlineColor: WidgetStatePropertyAll(colors.borderSubtle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
