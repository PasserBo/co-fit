import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../avatar/presentation/idle_avatar_figure.dart';
import '../../../room/provider/member_nickname_provider.dart';
import '../../provider/block_providers.dart';

/// 已屏蔽的用户(change add-block-user;stub 协议:无定稿设计)。
/// 每行 = 变暗的小人 + 对方**现在**的昵称 + 「解除屏蔽」;对方已注销时显示
/// 「已注销的用户」,仍可解除。解除不二次确认,成功 = 这一行消失。
class BlockedUsersPageView extends ConsumerStatefulWidget {
  const BlockedUsersPageView({required this.userId, super.key});

  final String userId;

  static Future<void> push(BuildContext context, {required String userId}) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlockedUsersPageView(userId: userId),
      ),
    );
  }

  @override
  ConsumerState<BlockedUsersPageView> createState() =>
      _BlockedUsersPageViewState();
}

class _BlockedUsersPageViewState extends ConsumerState<BlockedUsersPageView> {
  final Set<String> _unblocking = {};
  bool _failed = false;

  Future<void> _unblock(String blockedUserId) async {
    setState(() {
      _unblocking.add(blockedUserId);
      _failed = false;
    });
    try {
      await ref
          .read(unblockUserUsecaseProvider)
          .execute(userId: widget.userId, blockedUserId: blockedUserId);
      ref.read(analyticsTrackerProvider).log(AnalyticsEvents.userUnblocked, {
        AnalyticsEvents.pSource: AnalyticsEvents.sourceBlockedList,
      });
    } catch (_) {
      if (mounted) {
        setState(() => _failed = true);
      }
    } finally {
      if (mounted) {
        setState(() => _unblocking.remove(blockedUserId));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final blocked = ref.watch(blockedUsersProvider);
    final users = blocked.value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.blockListTitle)),
      body: SafeArea(
        child: blocked.isLoading && !blocked.hasValue
            ? const Center(child: CircularProgressIndicator())
            : users.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(CoFitDimens.spacing2xl),
                  child: Text(
                    l10n.blockListEmpty,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                ),
              )
            : Column(
                children: [
                  if (_failed)
                    Padding(
                      padding: const EdgeInsets.all(CoFitDimens.spacingMd),
                      child: Text(
                        l10n.blockListUnblockFailed,
                        textAlign: TextAlign.center,
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.statusDanger,
                        ),
                      ),
                    ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CoFitDimens.spacingLg,
                        vertical: CoFitDimens.spacingSm,
                      ),
                      itemCount: users.length,
                      separatorBuilder: (_, _) => Divider(
                        height: CoFitDimens.borderWidthHairline,
                        color: colors.borderSubtle,
                      ),
                      itemBuilder: (context, index) {
                        final uid = users[index].userId;
                        return _BlockedUserRow(
                          key: ValueKey(uid),
                          uid: uid,
                          isUnblocking: _unblocking.contains(uid),
                          onUnblock: () => _unblock(uid),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _BlockedUserRow extends ConsumerWidget {
  const _BlockedUserRow({
    required this.uid,
    required this.isUnblocking,
    required this.onUnblock,
    super.key,
  });

  final String uid;
  final bool isUnblocking;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    // 读不到资料 = 对方已注销(或还没有昵称);加载中先留空,不闪「已注销」。
    final nickname = ref.watch(memberNicknameProvider(uid));
    final name = nickname.isLoading && !nickname.hasValue
        ? ''
        : (nickname.value ?? l10n.blockListDeletedUser);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: CoFitDimens.spacingSm),
      child: Row(
        spacing: CoFitDimens.spacingMd,
        children: [
          const IdleAvatarFigure(
            figureHeight: CoFitDimens.sizeDeckStackHeight,
            withHeadRing: false,
            dimmed: true,
          ),
          Expanded(
            child: Text(
              name,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: CoFitFontWeights.label,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            height: CoFitDimens.sizeMinTapTarget,
            child: TextButton(
              onPressed: isUnblocking ? null : onUnblock,
              child: isUnblocking
                  ? SizedBox(
                      width: CoFitDimens.sizeCardIcon,
                      height: CoFitDimens.sizeCardIcon,
                      child: CircularProgressIndicator(
                        strokeWidth: CoFitDimens.borderWidthFocus,
                        color: colors.primaryMain,
                      ),
                    )
                  : Text(l10n.blockListUnblock),
            ),
          ),
        ],
      ),
    );
  }
}
