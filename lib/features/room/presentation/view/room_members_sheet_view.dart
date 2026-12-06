import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/cofit_confirm_sheet.dart';
import '../../../../firestore/ably_state_machine.dart';
import '../../../auth/presentation/user_bootstrap_provider.dart';
import '../../../avatar/presentation/idle_avatar_figure.dart';
import '../../../block/domain/block_filter.dart';
import '../../../block/presentation/view/block_confirm_sheet_view.dart';
import '../../../block/presentation/view/blocked_users_page_view.dart';
import '../../../block/provider/block_providers.dart';
import '../../../block/usecase/block_user_usecase.dart';
import '../../domain/entity/room_info_entity.dart';
import '../../domain/entity/room_presence_member.dart';
import '../../provider/member_nickname_provider.dart';
import '../../provider/room_info_provider.dart';
import '../join_room_provider.dart';
import '../room_browser_provider.dart';
import '../widget/room_member_actions_sheet.dart';
import '../widget/room_scene.dart';
import 'report_sheet_view.dart';

/// 成员管理 sheet(stub 协议:无定稿设计,功能优先;UGC 合规必需)。
/// 成员列表 = Firestore `members`(memberIds)∪ presence 在线成员;
/// 点别人的行出操作面板:任何成员都能「屏蔽」「举报」,房主另有「移出」
/// (二次确认);被移出者靠懒清理感知。
/// 被自己屏蔽的成员不出现在列表和顶部人数里,末尾用一行说明有几位
/// (change add-block-user)。
class RoomMembersSheetView extends ConsumerStatefulWidget {
  const RoomMembersSheetView({
    required this.roomId,
    required this.viewerId,
    super.key,
  });

  final String roomId;
  final String viewerId;

  static Future<void> show(
    BuildContext context, {
    required String roomId,
    required String viewerId,
  }) {
    // 不开 isScrollControlled:由 Flutter 默认把 sheet 高度封顶,列表内滚动。
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (_) => RoomMembersSheetView(roomId: roomId, viewerId: viewerId),
    );
  }

  @override
  ConsumerState<RoomMembersSheetView> createState() =>
      _RoomMembersSheetViewState();
}

class _RoomMembersSheetViewState extends ConsumerState<RoomMembersSheetView> {
  String get roomId => widget.roomId;
  String get viewerId => widget.viewerId;

  /// 操作反馈走 sheet 内联(SnackBar 会被本 sheet 挡住)。
  String? _errorMessage;
  String? _noticeMessage;
  String? _removingUserId;

  /// 点一位成员:屏蔽 / 举报 /(房主)移出。
  Future<void> _openMemberActions({
    required String memberUserId,
    required String displayName,
    required bool canRemove,
    required bool memberIsOwner,
    required bool viewerIsOwner,
    required String roomName,
  }) async {
    final action = await RoomMemberActionsSheet.show(
      context,
      memberName: displayName,
      canRemove: canRemove,
    );
    if (action == null || !mounted) {
      return;
    }
    switch (action) {
      case RoomMemberAction.block:
        final notDone = await BlockConfirmSheetView.show(
          context,
          viewerId: viewerId,
          targetUserId: memberUserId,
          targetName: displayName,
          roomId: roomId,
          viewerIsRoomOwner: viewerIsOwner,
          targetIsRoomOwner: memberIsOwner,
        );
        if (notDone == null || !mounted) {
          return;
        }
        final l10n = context.l10n;
        setState(() {
          // 屏蔽已成功(那一行会自己消失);后续步骤没成的要说清楚。
          _errorMessage = notDone.contains(BlockFollowUp.removal)
              ? l10n.blockRemovalFailed
              : notDone.contains(BlockFollowUp.report)
              ? l10n.blockReportFailed
              : null;
          _noticeMessage = notDone.isEmpty ? l10n.blockDone(displayName) : null;
        });
      case RoomMemberAction.report:
        final submitted = await ReportSheetView.show(
          context,
          roomId: roomId,
          roomName: roomName,
          reporterId: viewerId,
          initialTargetUserId: memberUserId,
        );
        if (submitted == true && mounted) {
          setState(() {
            _errorMessage = null;
            _noticeMessage = context.l10n.blockReportReceived;
          });
        }
      case RoomMemberAction.remove:
        await _confirmAndRemove(
          memberUserId: memberUserId,
          displayName: displayName,
        );
    }
  }

  Future<void> _confirmAndRemove({
    required String memberUserId,
    required String displayName,
  }) async {
    final confirmed = await showCoFitConfirmSheet(
      context,
      title: context.l10n.roomRemoveMemberTitle(displayName),
      message: context.l10n.roomRemoveMemberMessage,
      confirmLabel: context.l10n.roomRemoveMemberConfirm,
      danger: true,
      icon: Icons.person_remove_outlined,
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() {
      _errorMessage = null;
      _noticeMessage = null;
      _removingUserId = memberUserId;
    });
    try {
      await ref
          .read(removeRoomMemberUsecaseProvider)
          .execute(
            roomId: roomId,
            ownerId: viewerId,
            memberUserId: memberUserId,
          );
      // 成功反馈 = 列表实时少一行(roomInfoProvider 为快照流),无需 toast。
    } catch (error) {
      debugPrint('remove member failed: $error');
      if (mounted) {
        setState(
          () =>
              _errorMessage = context.l10n.roomRemoveMemberFailed(displayName),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _removingUserId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final roomInfoAsync = ref.watch(roomInfoProvider(roomId));
    final roomInfo = roomInfoAsync.value;
    final presence = ref.watch(roomPresenceByIdProvider(roomId));
    final presenceByUid = {for (final m in presence) m.userId: m};
    final isViewerOwner = roomInfo?.ownerId == viewerId;

    // 屏蔽过滤:名单里的人不进列表、不进人数;名单还没读到时只显示自己。
    final blockedIds = ref.watch(blockedUserIdsProvider);
    final allIds = roomMemberIdsOf(roomInfo, presence);
    final split = blockedIds == null
        ? (
            visible: [
              for (final id in allIds)
                if (id == viewerId) id,
            ],
            blocked: const <String>[],
          )
        : splitBlocked(allIds, blockedIds, selfUserId: viewerId);
    final ids = split.visible;
    final onlineCount = visibleToViewer(
      presence,
      blockedIds,
      (m) => m.userId,
      selfUserId: viewerId,
    ).length;
    final hiddenCount = split.blocked.length;
    final roomName = roomInfo?.name.isNotEmpty == true
        ? roomInfo!.name
        : roomId;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(CoFitDimens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.roomMembersTitle,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: CoFitFontWeights.heading,
              ),
            ),
            const SizedBox(height: CoFitDimens.spacingXs),
            Text(
              context.l10n.roomMembersSummary(ids.length, onlineCount),
              textAlign: TextAlign.center,
              style: textTheme.labelSmall?.copyWith(color: colors.textTertiary),
            ),
            const SizedBox(height: CoFitDimens.spacingMd),
            if (roomInfoAsync.isLoading && roomInfo == null)
              const Padding(
                padding: EdgeInsets.all(CoFitDimens.spacingXl),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: ids.length + (hiddenCount > 0 ? 1 : 0),
                  separatorBuilder: (_, _) => Divider(
                    height: CoFitDimens.borderWidthHairline,
                    color: colors.borderSubtle,
                  ),
                  itemBuilder: (context, index) {
                    if (index >= ids.length) {
                      return _BlockedMembersRow(
                        count: hiddenCount,
                        onTap: () => BlockedUsersPageView.push(
                          context,
                          userId: viewerId,
                        ),
                      );
                    }
                    final uid = ids[index];
                    final presenceMember = presenceByUid[uid];
                    final memberIsOwner = uid == roomInfo?.ownerId;
                    final canRemove =
                        isViewerOwner && uid != viewerId && !memberIsOwner;
                    return _MemberRow(
                      uid: uid,
                      isSelf: uid == viewerId,
                      isOwner: memberIsOwner,
                      presenceMember: presenceMember,
                      isRemoving: _removingUserId == uid,
                      onTap: uid == viewerId
                          ? null
                          : (name) => _openMemberActions(
                              memberUserId: uid,
                              displayName: name,
                              canRemove: canRemove,
                              memberIsOwner: memberIsOwner,
                              viewerIsOwner: isViewerOwner,
                              roomName: roomName,
                            ),
                    );
                  },
                ),
              ),
            if (_errorMessage != null || _noticeMessage != null) ...[
              const SizedBox(height: CoFitDimens.spacingSm),
              Text(
                _errorMessage ?? _noticeMessage!,
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  color: _errorMessage != null
                      ? colors.statusDanger
                      : colors.textTertiary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 成员表末尾的一行:这个房间里有几位已屏蔽的用户(不显示昵称),点了去名单。
class _BlockedMembersRow extends StatelessWidget {
  const _BlockedMembersRow({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: CoFitDimens.sizeMinTapTarget,
        ),
        child: Row(
          spacing: CoFitDimens.spacingMd,
          children: [
            SizedBox(
              width: CoFitDimens.sizeDeckStackWidth,
              child: Icon(
                Icons.visibility_off_outlined,
                size: CoFitDimens.sizeCardIcon,
                color: colors.textTertiary,
              ),
            ),
            Expanded(
              child: Text(
                context.l10n.blockMembersHiddenRow(count),
                style: textTheme.labelMedium?.copyWith(
                  color: colors.textTertiary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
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

class _MemberRow extends ConsumerWidget {
  const _MemberRow({
    required this.uid,
    required this.isSelf,
    required this.isOwner,
    required this.presenceMember,
    required this.isRemoving,
    required this.onTap,
  });

  final String uid;
  final bool isSelf;
  final bool isOwner;
  final RoomPresenceMember? presenceMember;
  final bool isRemoving;

  /// 点这一行(带上显示出来的名字);自己那一行为 null,不可点。
  final ValueChanged<String>? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final online = presenceMember != null;

    // 昵称优先级:presence 下发 → users/{uid} profile → uid 截断
    final presenceName = presenceMember?.nickname?.trim();
    final profileName = (presenceName == null || presenceName.isEmpty)
        ? ref.watch(memberNicknameProvider(uid)).value
        : null;
    final name = (presenceName != null && presenceName.isNotEmpty)
        ? presenceName
        : (profileName ??
              RoomScene.displayName(
                RoomPresenceMember(clientId: uid, userId: uid),
              ));

    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: CoFitDimens.spacingSm),
      child: Row(
        spacing: CoFitDimens.spacingMd,
        children: [
          IdleAvatarFigure(
            figureHeight: CoFitDimens.sizeDeckStackHeight,
            withHeadRing: online,
            dimmed: !online,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: CoFitDimens.spacingSm,
                  children: [
                    Flexible(
                      child: Text(
                        isSelf ? context.l10n.roomMemberSelf(name) : name,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: CoFitFontWeights.label,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isOwner) _OwnerBadge(),
                  ],
                ),
                Row(
                  spacing: CoFitDimens.spacingXs,
                  children: [
                    Container(
                      width: CoFitDimens.sizeRoomDot,
                      height: CoFitDimens.sizeRoomDot,
                      decoration: BoxDecoration(
                        color: online ? colors.statusActive : colors.statusIdle,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Text(
                      online
                          ? context.l10n.roomMemberOnline
                          : context.l10n.roomMemberOffline,
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (isRemoving)
            SizedBox(
              width: CoFitDimens.sizeCardIcon,
              height: CoFitDimens.sizeCardIcon,
              child: CircularProgressIndicator(
                strokeWidth: CoFitDimens.borderWidthFocus,
                color: colors.statusDanger,
              ),
            )
          else if (onTap != null)
            Icon(
              Icons.more_horiz_rounded,
              size: CoFitDimens.sizeCardIcon,
              color: colors.textTertiary,
            ),
        ],
      ),
    );

    if (onTap == null || isRemoving) {
      return row;
    }
    return GestureDetector(
      key: ValueKey('member-row-$uid'),
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap!(name),
      child: row,
    );
  }
}

class _OwnerBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CoFitDimens.spacingXs,
        vertical: CoFitDimens.spacingXs / 2,
      ),
      decoration: BoxDecoration(
        color: colors.typeCoreSubtle,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusSm),
        border: Border.all(
          color: colors.statusPaused.withValues(alpha: CoFitOpacities.border),
          width: CoFitDimens.borderWidthHairline,
        ),
      ),
      child: Text(
        context.l10n.roomOwnerBadge,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colors.statusPaused,
          fontWeight: CoFitFontWeights.label,
        ),
      ),
    );
  }
}

/// 房间成员(含离线)的 uid 列表,有序:房主 → memberIds 顺序 → 仅在 presence 里的。
List<String> roomMemberIdsOf(
  RoomInfoEntity? roomInfo,
  List<RoomPresenceMember> presence,
) {
  final ids = <String>[];
  if (roomInfo != null) {
    ids.add(roomInfo.ownerId);
    for (final id in roomInfo.memberIds) {
      if (!ids.contains(id)) {
        ids.add(id);
      }
    }
  }
  for (final m in presence) {
    if (!ids.contains(m.userId)) {
      ids.add(m.userId);
    }
  }
  return ids;
}

/// 清理入口:当前用户已不在房间成员列表(被房主移出)时为 true。
/// 缓存快照一律不算(可能是加入前缓存的旧文档,会把自己误踢出去)。
bool wasRemovedFromRoom(RoomInfoEntity? roomInfo, String userId) {
  return roomInfo != null && !roomInfo.fromCache && !roomInfo.isMember(userId);
}

/// 被移出 / 房间解散后的本地清理:删残留 membership → Ably 离场 → 刷新已加入列表。
/// 全部成功返回 true;失败不打扰用户,下次检测到时再试。
Future<bool> cleanupRemovedRoom(
  WidgetRef ref, {
  required String roomId,
  required String userId,
}) async {
  var ok = true;
  try {
    await ref
        .read(leaveRoomUsecaseProvider)
        .execute(roomId: roomId, userId: userId);
  } catch (_) {
    ok = false;
  }
  try {
    await ref.read(ablyRuntimeProvider.notifier).leaveRoom(roomId: roomId);
  } catch (_) {
    // presence 离场失败靠 Ably 超时兜底;之后不会再对它重申。
  }
  try {
    await ref.read(userBootstrapProvider.notifier).refreshJoinedRooms();
  } catch (_) {
    ok = false;
  }
  return ok;
}
