import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics_events.dart';
import '../../../core/analytics/analytics_provider.dart';
import '../../auth/provider/auth_state_provider.dart';
import '../data/app_links_deep_link_source.dart';
import '../domain/entity/invite_link_entity.dart';
import '../domain/invite_link_format.dart';

final deepLinkSourceProvider = Provider<AppLinksDeepLinkSource>((ref) {
  return AppLinksDeepLinkSource();
});

/// 待处理的邀请链接(pending-link 模式):
/// 启动即订阅深链;登录前到达的链接滞留在此,
/// 由 InviteLinkGate(auth+onboarding 门内)消费并 clear。
class PendingInviteNotifier extends Notifier<InviteLinkEntity?> {
  StreamSubscription<ReceivedInviteLink>? _subscription;

  @override
  InviteLinkEntity? build() {
    final source = ref.watch(deepLinkSourceProvider);
    // 只订阅链接流:app_links 6 的 uriLinkStream 会把冷启动链接也发一次。
    // 再叠加 getInitialLink() 会让同一个邀请到达两次,关掉邀请 sheet 后又弹一次。
    _subscription?.cancel();
    _subscription = source.watchInvites().listen((received) {
      state = received.invite;
      unawaited(_logOpened(received.kind));
    });
    ref.onDispose(() {
      _subscription?.cancel();
      _subscription = null;
    });
    return null;
  }

  /// `invite_link_opened`:点开那一刻就发,登录前点开、登录后才看到邀请的也算。
  /// 冷启动时链接可能比登录态先到,所以等登录态的第一个值再判断 signed_in。
  /// 统计失败绝不影响邀请本身。
  Future<void> _logOpened(InviteLinkKind kind) async {
    // 等的期间要有人在听:Riverpod 3 会暂停没人听的 provider,`.future` 就一直不完成。
    final auth = ref.listen(authStateProvider.future, (_, _) {});
    try {
      final user = await auth.read();
      await ref
          .read(analyticsTrackerProvider)
          .log(AnalyticsEvents.inviteLinkOpened, {
            AnalyticsEvents.pLinkKind: switch (kind) {
              InviteLinkKind.scheme => AnalyticsEvents.linkKindScheme,
              InviteLinkKind.web => AnalyticsEvents.linkKindWeb,
            },
            AnalyticsEvents.pSignedIn: AnalyticsEvents.flag(user != null),
          });
    } catch (_) {
      // 登录态读不到(测试里没有 Firebase 等):不记这一条。
    } finally {
      auth.close();
    }
  }

  /// 用户在 App 里粘贴的邀请(起名后的一问、「我的房间」的手动加入入口)。
  /// 和点链接走同一条路:由 InviteLinkGate 弹出邀请预览。不记 `invite_link_opened`。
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
