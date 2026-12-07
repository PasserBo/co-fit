import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/cofit_colors.dart';
import '../../../core/theme/cofit_dimens.dart';
import '../../auth/presentation/user_bootstrap_provider.dart';
import '../../profile/provider/just_onboarded_provider.dart';
import '../domain/entity/invite_link_entity.dart';
import '../provider/pending_invite_provider.dart';
import 'view/invite_preview_sheet_view.dart';
import 'widget/invite_paste_sheet.dart';

/// 邀请深链消费点。包在 AppShell 外层(已过 auth+onboarding 门):
/// - 挂载时消费滞留的 pending 链接(登录前点开的情况);
/// - 运行中新链接到达时经 ref.listen 消费。
/// 消费 = clear provider + 弹邀请预览 sheet(防叠弹由 _isShowingSheet 保证)。
///
/// 刚起完名的账号第一次进来时,没有房间、也没有等着弹的邀请,就问一次
/// 「有邀请链接吗?」(spec「起名后可以粘贴邀请」);粘贴认出的邀请同样写进
/// pending,由这里弹预览。
class InviteLinkGate extends ConsumerStatefulWidget {
  const InviteLinkGate({required this.userId, required this.child, super.key});

  final String userId;
  final Widget child;

  @override
  ConsumerState<InviteLinkGate> createState() => _InviteLinkGateState();
}

class _InviteLinkGateState extends ConsumerState<InviteLinkGate> {
  bool _isShowingSheet = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _consumePending();
        _maybeAskForInvite();
      }
    });
  }

  void _consumePending() {
    final invite = ref.read(pendingInviteProvider);
    if (invite == null || _isShowingSheet) {
      return;
    }
    ref.read(pendingInviteProvider.notifier).clear();
    _showInviteSheet(invite);
  }

  /// 起名后问一次「有邀请链接吗?」。条件:这个账号刚起完名、没有等着弹的邀请、
  /// 还没有加入任何房间。加入了哪些房间要等启动流程读完才知道,读完之前先不决定。
  void _maybeAskForInvite() {
    final justOnboarded = ref.read(justOnboardedProvider.notifier);
    if (!justOnboarded.isMarked(widget.userId)) {
      return;
    }
    if (_isShowingSheet || ref.read(pendingInviteProvider) != null) {
      // 点邀请链接打开 App 的:直接弹预览,不再问
      justOnboarded.consume(widget.userId);
      return;
    }
    final bootstrap = ref.read(userBootstrapProvider);
    if (bootstrap.userId != widget.userId || !bootstrap.phase.isSettled) {
      return;
    }
    justOnboarded.consume(widget.userId);
    if (bootstrap.joinedRoomIds.isEmpty) {
      _showPasteSheet();
    }
  }

  Future<void> _showPasteSheet() async {
    final pending = ref.read(pendingInviteProvider.notifier);
    await _showSheet<InviteLinkEntity>((_) => const InvitePasteSheet(), (
      invite,
    ) {
      if (invite != null) {
        // 关闭后由 _showSheet 的收尾经 _consumePending 弹预览
        pending.open(invite);
      }
    });
  }

  Future<void> _showInviteSheet(InviteLinkEntity invite) {
    return _showSheet<void>(
      (_) => InvitePreviewSheetView(invite: invite, userId: widget.userId),
      null,
    );
  }

  /// 邀请相关的 sheet 一次只开一个。关闭后再看一眼 pending:
  /// sheet 开着时可能又来了新链接,或者刚粘贴了邀请。
  Future<void> _showSheet<T>(
    WidgetBuilder builder,
    void Function(T? result)? onClosed,
  ) async {
    _isShowingSheet = true;
    try {
      final result = await showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(CoFitDimens.radiusLg),
          ),
        ),
        builder: builder,
      );
      onClosed?.call(result);
    } finally {
      _isShowingSheet = false;
      if (mounted) {
        _consumePending();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<InviteLinkEntity?>(pendingInviteProvider, (_, next) {
      if (next != null) {
        _consumePending();
      }
    });
    // 加入了哪些房间读完后,再看要不要问「有邀请链接吗?」
    ref.listen<bool>(
      userBootstrapProvider.select((state) => state.phase.isSettled),
      (_, settled) {
        if (settled) {
          _maybeAskForInvite();
        }
      },
    );
    return widget.child;
  }
}
