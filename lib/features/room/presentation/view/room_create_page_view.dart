import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_provider.dart';
import '../../../invite/presentation/share_invite.dart';
import '../../../invite/provider/invite_usecase_providers.dart';
import '../../domain/entity/room_info_entity.dart';
import '../create_room_provider.dart';
import '../room_navigation.dart';
import '../widget/room_created_sheet.dart';
import '../widget/room_visibility_option.dart';
import '../../../notification/provider/push_offer_request_provider.dart';

/// 新建房间整页(change add-room-create-and-discovery,无定稿设计,沿用 #20 系文字语言):
/// 房名(必填)/ 简介 / 可见性(默认公开)→「创建并进入」→ 收起所有工具页、
/// 回到房间 tab 并聚焦新房间,再在房间页上弹 #20b「已就绪」分享卡。
class RoomCreatePageView extends ConsumerStatefulWidget {
  const RoomCreatePageView({required this.userId, super.key});

  final String userId;

  static Future<void> push(BuildContext context, {required String userId}) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoomCreatePageView(userId: userId),
      ),
    );
  }

  @override
  ConsumerState<RoomCreatePageView> createState() => _RoomCreatePageViewState();
}

class _RoomCreatePageViewState extends ConsumerState<RoomCreatePageView> {
  @override
  void initState() {
    super.initState();
    // Notifier 是 app 级单例,每次进页先复位(否则带着上次的输入/结果)。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(createRoomProvider.notifier).reset();
      }
    });
  }

  /// 建好房间后到离开本页前(进入房间要等实时连接,可能要几秒)仍算忙,
  /// 否则按钮恢复可点,再点一次会建出第二个房间。
  bool _entering = false;

  Future<void> _submit() async {
    if (_entering) {
      return;
    }
    FocusScope.of(context).unfocus();
    final notifier = ref.read(createRoomProvider.notifier);
    await notifier.submit(ownerId: widget.userId);
    if (!mounted) {
      return;
    }
    final state = ref.read(createRoomProvider);
    final roomId = state.createdRoomId;
    final hash = state.createdShareLinkHash;
    if (roomId == null || hash == null) {
      return; // 失败:错误文案在页面上,输入保留
    }
    setState(() => _entering = true);
    final navigator = Navigator.of(context);
    final roomName = state.name.trim();
    // enterJoinedRoom 会关掉本页,之后不能再用 ref:先拿到 notifier 与链接
    final pushOffer = ref.read(pushOfferRequestProvider.notifier);
    final sharer = ref.read(inviteSharerProvider);
    final analytics = ref.read(analyticsTrackerProvider);
    final link = ref
        .read(buildInviteLinkUsecaseProvider)
        .link(roomId: roomId, hash: hash);
    await enterJoinedRoom(ref, navigator, roomId: roomId, refreshJoined: true);
    if (!navigator.mounted) {
      return;
    }
    await RoomCreatedSheet.show(
      navigator.context,
      roomName: roomName,
      link: link,
      onShare: (text) => shareInviteAndLog(
        sharer: sharer,
        analytics: analytics,
        text: text,
        source: AnalyticsEvents.sourceRoomCreated,
      ),
    );
    // 邀请卡收起后询问通知(spec: 首次请求通知权限)
    pushOffer.requestAfterCreate(roomName);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(createRoomProvider);
    final notifier = ref.read(createRoomProvider.notifier);
    final busy = state.isSubmitting || _entering;
    final canSubmit = !busy && state.name.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.roomCreateAction)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  CoFitDimens.spacingLg,
                  CoFitDimens.spacingSm,
                  CoFitDimens.spacingLg,
                  CoFitDimens.spacingLg,
                ),
                children: [
                  Text(
                    context.l10n.roomCreateIntro,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: CoFitDimens.spacingXl),
                  TextField(
                    key: const Key('room-create-name'),
                    enabled: !busy,
                    autofocus: true,
                    maxLength: RoomInfoLimits.nameMaxLength,
                    textInputAction: TextInputAction.next,
                    onChanged: notifier.updateName,
                    decoration: InputDecoration(
                      labelText: context.l10n.roomNameLabel,
                      hintText: context.l10n.roomCreateNameHint,
                    ),
                  ),
                  const SizedBox(height: CoFitDimens.spacingSm),
                  TextField(
                    key: const Key('room-create-description'),
                    enabled: !busy,
                    maxLength: RoomInfoLimits.descriptionMaxLength,
                    minLines: 2,
                    maxLines: 4,
                    onChanged: notifier.updateDescription,
                    decoration: InputDecoration(
                      labelText: context.l10n.roomCreateDescriptionLabel,
                      hintText: context.l10n.roomCreateDescriptionHint,
                    ),
                  ),
                  const SizedBox(height: CoFitDimens.spacingLg),
                  Text(
                    context.l10n.roomCreateVisibilityTitle,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: CoFitDimens.spacingSm),
                  RoomVisibilityOption(
                    icon: Icons.public_rounded,
                    title: context.l10n.roomVisibilityPublic,
                    subtitle: context.l10n.roomCreatePublicSubtitle,
                    selected: state.visibility == RoomVisibility.public,
                    onTap: busy
                        ? null
                        : () =>
                              notifier.updateVisibility(RoomVisibility.public),
                  ),
                  const SizedBox(height: CoFitDimens.spacingSm),
                  RoomVisibilityOption(
                    icon: Icons.link_rounded,
                    title: context.l10n.roomVisibilityUnlisted,
                    subtitle: context.l10n.roomCreateUnlistedSubtitle,
                    selected: state.visibility == RoomVisibility.unlisted,
                    onTap: busy
                        ? null
                        : () => notifier.updateVisibility(
                            RoomVisibility.unlisted,
                          ),
                  ),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: CoFitDimens.spacingLg),
                    Text(
                      context.l10n.roomCreateFailed,
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.statusDanger,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CoFitDimens.spacingLg,
                CoFitDimens.spacingSm,
                CoFitDimens.spacingLg,
                CoFitDimens.spacingLg,
              ),
              child: SizedBox(
                width: double.infinity,
                height: CoFitDimens.sizeMinTapTarget,
                child: FilledButton(
                  key: const Key('room-create-submit'),
                  onPressed: canSubmit ? _submit : null,
                  child: busy
                      ? SizedBox(
                          width: CoFitDimens.spacingLg,
                          height: CoFitDimens.spacingLg,
                          child: CircularProgressIndicator(
                            strokeWidth: CoFitDimens.borderWidthFocus,
                            color: colors.primaryOn,
                          ),
                        )
                      : Text(context.l10n.roomCreateSubmit),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
