import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/app_bar_filled_action.dart';
import '../../../auth/presentation/user_bootstrap_provider.dart';
import '../../../avatar/presentation/idle_avatar_figure.dart';
import '../../../block/domain/block_filter.dart';
import '../../../block/provider/block_providers.dart';
import '../../../invite/domain/invite_link_format.dart';
import '../../../invite/provider/pending_invite_provider.dart';
import '../../domain/entity/room_presence_member.dart';
import '../../domain/entity/user_activity_status_entity.dart';
import '../../provider/room_info_provider.dart';
import '../join_room_provider.dart';
import '../room_browser_provider.dart';
import '../room_navigation.dart';
import 'room_create_page_view.dart';
import 'room_discover_page_view.dart';
import 'room_members_sheet_view.dart';
import '../../../notification/provider/push_offer_request_provider.dart';

/// 「我的房间」(#20c 定稿,替代旧 RoomBrowsePage/RoomCommunityPage):
/// 已加入房间列表(presence 副行 + 当前/进入)+ ＋新建 +
/// 页尾「手动输入房间 ID」次要入口 + 空态双 CTA。
class MyRoomsPageView extends ConsumerWidget {
  const MyRoomsPageView({required this.userId, super.key});

  final String userId;

  Future<void> _manualJoin(BuildContext context, WidgetRef ref) async {
    final joined = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (_) => _ManualJoinSheet(userId: userId),
    );
    if (joined == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.roomJoinedToast)));
    }
  }

  /// 进入房间:切回房间 tab 并收起本页(本页也可能从「我的」页打开)。
  void _enterRoom(BuildContext context, WidgetRef ref, String roomId) {
    enterJoinedRoom(ref, Navigator.of(context), roomId: roomId);
  }

  /// 建房页成功后自己负责收起所有工具页并进房。
  void _createRoom(BuildContext context) {
    RoomCreatePageView.push(context, userId: userId);
  }

  void _discoverRooms(BuildContext context) {
    RoomDiscoverPageView.push(context, userId: userId);
  }

  Future<void> _handleRemovedRoom(
    BuildContext context,
    WidgetRef ref,
    String roomId,
  ) async {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.roomGoneRemoved)));
    await cleanupRemovedRoom(ref, roomId: roomId, userId: userId);
  }

  Future<void> _handleDissolvedRoom(
    BuildContext context,
    WidgetRef ref,
    String roomId,
  ) async {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.roomGoneDissolved)));
    // 懒清理:移除残留 membership(leaveRoom 容忍房间不存在)+ Ably 离场。
    await cleanupRemovedRoom(ref, roomId: roomId, userId: userId);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final browser = ref.watch(roomBrowserProvider);
    final joinedRoomIds = browser.joinedRoomIds;
    final focusedRoomId = browser.focusedRoomId;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.roomMyRoomsTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.roomDiscoverAction,
            onPressed: () => _discoverRooms(context),
            icon: const Icon(Icons.explore_rounded),
          ),
          // 空态自带居中「新建房间」CTA,此处不再重复入口
          if (joinedRoomIds.isNotEmpty)
            AppBarFilledAction(
              icon: Icons.add,
              label: context.l10n.roomNewShort,
              onPressed: () => _createRoom(context),
            ),
        ],
      ),
      body: SafeArea(
        child: joinedRoomIds.isEmpty
            ? _EmptyRooms(
                onCreate: () => _createRoom(context),
                onDiscover: () => _discoverRooms(context),
                onManualJoin: () => _manualJoin(context, ref),
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        CoFitDimens.spacingLg,
                        CoFitDimens.spacingXs,
                        CoFitDimens.spacingLg,
                        CoFitDimens.spacingSm,
                      ),
                      itemCount: joinedRoomIds.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: CoFitDimens.spacingSm),
                      itemBuilder: (context, index) {
                        final roomId = joinedRoomIds[index];
                        return _RoomRow(
                          roomId: roomId,
                          userId: userId,
                          isCurrent: roomId == focusedRoomId,
                          // 在线 / 运动人数不计入被屏蔽的人(add-block-user)
                          members: visibleToViewer(
                            ref.watch(roomPresenceByIdProvider(roomId)),
                            ref.watch(blockedUserIdsProvider),
                            (m) => m.userId,
                            selfUserId: userId,
                          ),
                          onEnter: () => _enterRoom(context, ref, roomId),
                          onDissolved: () =>
                              _handleDissolvedRoom(context, ref, roomId),
                          onRemoved: () =>
                              _handleRemovedRoom(context, ref, roomId),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(CoFitDimens.spacingSm),
                    child: TextButton(
                      onPressed: () => _manualJoin(context, ref),
                      child: Text.rich(
                        TextSpan(
                          text: context.l10n.roomHaveIdLead,
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.textDisabled,
                          ),
                          children: [
                            TextSpan(
                              text: context.l10n.roomHaveIdAction,
                              style: textTheme.labelSmall?.copyWith(
                                color: colors.textSecondary,
                                fontWeight: CoFitFontWeights.label,
                                decoration: TextDecoration.underline,
                                decorationColor: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _RoomRow extends ConsumerWidget {
  const _RoomRow({
    required this.roomId,
    required this.userId,
    required this.isCurrent,
    required this.members,
    required this.onEnter,
    required this.onDissolved,
    required this.onRemoved,
  });

  final String roomId;
  final String userId;
  final bool isCurrent;
  final List<RoomPresenceMember> members;
  final VoidCallback onEnter;
  final VoidCallback onDissolved;

  /// 被房主移出(房间仍在,但 members 不含自己)→ 点按清理。
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final roomInfoAsync = ref.watch(roomInfoProvider(roomId));
    final roomInfo = roomInfoAsync.value;
    final isDissolved = roomInfoAsync.hasValue && roomInfo == null;
    final isRemoved = wasRemovedFromRoom(roomInfo, userId);
    final isGone = isDissolved || isRemoved;
    final isOwner = roomInfo?.ownerId == userId;

    final activeCount = members
        .where(
          (m) => m.activityStatus.activityState == UserActivityState.active,
        )
        .length;

    return GestureDetector(
      onTap: isDissolved ? onDissolved : (isRemoved ? onRemoved : onEnter),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(CoFitDimens.spacingMd),
        decoration: BoxDecoration(
          color: colors.bgSurface,
          borderRadius: BorderRadius.circular(CoFitDimens.radiusLg),
          border: Border.all(
            color: isCurrent ? colors.primaryBorder : colors.borderSubtle,
            width: CoFitDimens.borderWidthHairline,
          ),
        ),
        child: Row(
          spacing: CoFitDimens.spacingMd,
          children: [
            IdleAvatarFigure(
              figureHeight: CoFitDimens.sizeDeckStackHeight,
              withHeadRing: isCurrent,
              dimmed: !isCurrent,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          isDissolved
                              ? context.l10n.roomTileDissolved
                              : isRemoved
                              ? context.l10n.roomTileRemoved(roomInfo!.name)
                              : (roomInfo?.name.isNotEmpty == true
                                    ? roomInfo!.name
                                    : roomId),
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: CoFitFontWeights.heading,
                            color: isGone
                                ? colors.textTertiary
                                : colors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isOwner) ...[
                        const SizedBox(width: CoFitDimens.spacingSm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: CoFitDimens.spacingXs,
                            vertical: CoFitDimens.spacingXs / 2,
                          ),
                          decoration: BoxDecoration(
                            color: colors.typeCoreSubtle,
                            borderRadius: BorderRadius.circular(
                              CoFitDimens.radiusSm,
                            ),
                            border: Border.all(
                              color: colors.statusPaused.withValues(
                                alpha: CoFitOpacities.border,
                              ),
                              width: CoFitDimens.borderWidthHairline,
                            ),
                          ),
                          child: Text(
                            context.l10n.roomOwnerBadge,
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.statusPaused,
                              fontWeight: CoFitFontWeights.label,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: CoFitDimens.spacingXs / 2),
                  if (isGone)
                    Text(
                      context.l10n.roomTileTapToRemove,
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.textDisabled,
                      ),
                    )
                  else
                    Row(
                      spacing: CoFitDimens.spacingXs,
                      children: [
                        if (activeCount > 0)
                          _ShimmerDot(color: colors.statusActive),
                        Flexible(
                          child: Text(
                            activeCount > 0
                                ? context.l10n.roomTileActive(
                                    activeCount,
                                    members.length,
                                  )
                                : (members.isEmpty
                                      ? context.l10n.roomTileNobodyOnline
                                      : context.l10n.roomTileNobodyActive(
                                          members.length,
                                        )),
                            style: textTheme.labelSmall?.copyWith(
                              color: activeCount > 0
                                  ? colors.primaryMain
                                  : colors.textTertiary,
                              fontWeight: activeCount > 0
                                  ? CoFitFontWeights.label
                                  : null,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            if (!isGone)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: CoFitDimens.spacingMd,
                  vertical: CoFitDimens.spacingXs,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
                  border: Border.all(
                    color: isCurrent
                        ? colors.primaryBorder
                        : colors.borderStrong,
                    width: CoFitDimens.borderWidthHairline,
                  ),
                ),
                child: Text(
                  isCurrent
                      ? context.l10n.roomTileCurrent
                      : context.l10n.roomTileEnter,
                  style: textTheme.labelSmall?.copyWith(
                    color: isCurrent
                        ? colors.primaryMain
                        : colors.textSecondary,
                    fontWeight: CoFitFontWeights.heading,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// presence 呼吸绿点(#20c,shimmer 周期 token)。
class _ShimmerDot extends StatefulWidget {
  const _ShimmerDot({required this.color});

  final Color color;

  @override
  State<_ShimmerDot> createState() => _ShimmerDotState();
}

class _ShimmerDotState extends State<_ShimmerDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: CoFitMotion.shimmer,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(
        begin: CoFitOpacities.border,
        end: 1,
      ).animate(_controller),
      child: Container(
        width: CoFitDimens.sizeRoomDot,
        height: CoFitDimens.sizeRoomDot,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      ),
    );
  }
}

class _EmptyRooms extends StatelessWidget {
  const _EmptyRooms({
    required this.onCreate,
    required this.onDiscover,
    required this.onManualJoin,
  });

  final VoidCallback onCreate;
  final VoidCallback onDiscover;
  final VoidCallback onManualJoin;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(CoFitDimens.spacing3xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: CoFitDimens.spacingLg,
          children: [
            const IdleAvatarFigure(figureHeight: CoFitDimens.sizeFigureHero),
            Column(
              spacing: CoFitDimens.spacingXs,
              children: [
                Text(
                  context.l10n.roomMyRoomsEmptyTitle,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: CoFitFontWeights.heading,
                  ),
                ),
                Text(
                  context.l10n.roomMyRoomsEmptyBody,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textTertiary,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CoFitDimens.spacingSm,
              children: [
                FilledButton(
                  onPressed: onCreate,
                  child: Text(context.l10n.roomCreateAction),
                ),
                OutlinedButton.icon(
                  onPressed: onDiscover,
                  icon: const Icon(Icons.explore_rounded),
                  label: Text(context.l10n.roomDiscoverAction),
                ),
                TextButton(
                  onPressed: onManualJoin,
                  child: Text(
                    context.l10n.roomManualJoinButton,
                    style: TextStyle(color: colors.textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ManualJoinSheet extends ConsumerStatefulWidget {
  const _ManualJoinSheet({required this.userId});

  final String userId;

  @override
  ConsumerState<_ManualJoinSheet> createState() => _ManualJoinSheetState();
}

class _ManualJoinSheetState extends ConsumerState<_ManualJoinSheet> {
  final _controller = TextEditingController();
  bool _isJoining = false;
  String? _errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final input = _controller.text.trim();
    if (input.isEmpty) {
      setState(() => _errorMessage = context.l10n.roomIdRequired);
      return;
    }
    // 认出邀请链接:关掉输入框,和点链接一样弹出邀请预览(spec「在加入房间的入口粘贴邀请」)
    final invite = InviteLinkFormat.findInText(input);
    if (invite != null) {
      final pending = ref.read(pendingInviteProvider.notifier);
      Navigator.of(context).pop(false);
      pending.open(invite);
      return;
    }
    final roomId = input;
    setState(() {
      _isJoining = true;
      _errorMessage = null;
    });
    // 输入的是自己已在的房间:照常走加入,但不算一次新加入
    final wasMember = ref
        .read(roomBrowserProvider)
        .joinedRoomIds
        .contains(roomId);
    try {
      await ref
          .read(joinRoomUsecaseProvider)
          .execute(roomId: roomId, userId: widget.userId);
      if (!wasMember) {
        unawaited(
          ref.read(analyticsTrackerProvider).log(AnalyticsEvents.roomJoined, {
            AnalyticsEvents.pSource: AnalyticsEvents.sourceId,
          }),
        );
      }
      await ref.read(userBootstrapProvider.notifier).refreshJoinedRooms();
      // 加入后询问通知(spec: 首次请求通知权限);手输 ID 时不一定知道房间名
      ref
          .read(pushOfferRequestProvider.notifier)
          .requestAfterJoin(
            ref.read(roomInfoProvider(roomId)).value?.name ?? '',
          );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (error) {
      debugPrint('join room by id failed: $error');
      if (mounted) {
        setState(() {
          _isJoining = false;
          _errorMessage = context.l10n.roomJoinFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: CoFitDimens.spacingXl,
          right: CoFitDimens.spacingXl,
          top: CoFitDimens.spacingXl,
          bottom:
              CoFitDimens.spacingXl + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.roomManualJoinTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: CoFitFontWeights.heading,
              ),
            ),
            const SizedBox(height: CoFitDimens.spacingLg),
            // 多行:单行框会把粘贴进来的换行删掉,链接和下一行的字会粘在一起。
            TextField(
              controller: _controller,
              enabled: !_isJoining,
              autofocus: true,
              minLines: 1,
              maxLines: 3,
              keyboardType: TextInputType.multiline,
              decoration: InputDecoration(labelText: context.l10n.roomIdLabel),
            ),
            const SizedBox(height: CoFitDimens.spacingLg),
            SizedBox(
              height: CoFitDimens.sizeMinTapTarget,
              child: FilledButton(
                onPressed: _isJoining ? null : _join,
                child: _isJoining
                    ? SizedBox(
                        width: CoFitDimens.spacingLg,
                        height: CoFitDimens.spacingLg,
                        child: CircularProgressIndicator(
                          strokeWidth: CoFitDimens.borderWidthFocus,
                          color: colors.primaryOn,
                        ),
                      )
                    : Text(context.l10n.roomJoin),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: CoFitDimens.spacingMd),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.statusDanger),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
