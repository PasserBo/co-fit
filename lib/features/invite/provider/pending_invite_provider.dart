import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_links_deep_link_source.dart';
import '../domain/entity/invite_link_entity.dart';

final deepLinkSourceProvider = Provider<AppLinksDeepLinkSource>((ref) {
  return AppLinksDeepLinkSource();
});

/// 待处理的邀请链接(pending-link 模式):
/// 启动即订阅深链;登录前到达的链接滞留在此,
/// 由 InviteLinkGate(auth+onboarding 门内)消费并 clear。
class PendingInviteNotifier extends Notifier<InviteLinkEntity?> {
  StreamSubscription<InviteLinkEntity>? _subscription;

  @override
  InviteLinkEntity? build() {
    final source = ref.watch(deepLinkSourceProvider);
    // 只订阅链接流:app_links 6 的 uriLinkStream 会把冷启动链接也发一次。
    // 再叠加 getInitialLink() 会让同一个邀请到达两次,关掉邀请 sheet 后又弹一次。
    _subscription?.cancel();
    _subscription = source.watchInvites().listen((invite) {
      state = invite;
    });
    ref.onDispose(() {
      _subscription?.cancel();
      _subscription = null;
    });
    return null;
  }

  /// 用户在 App 里粘贴的邀请(起名后的一问、「我的房间」的手动加入入口)。
  /// 和点链接走同一条路:由 InviteLinkGate 弹出邀请预览。
  void open(InviteLinkEntity invite) {
    state = invite;
  }

  void clear() {
    state = null;
  }
}

final pendingInviteProvider =
    NotifierProvider<PendingInviteNotifier, InviteLinkEntity?>(
      PendingInviteNotifier.new,
    );
