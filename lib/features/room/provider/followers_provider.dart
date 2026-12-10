import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/provider/auth_state_provider.dart';
import '../../block/provider/block_providers.dart';
import '../domain/entity/action_session.dart';
import '../presentation/room_browser_provider.dart';

/// 此刻正跟着我做的人(change add-follow-card):跟做的人 uid → 他那张卡的 sessionId。
/// 看我加入的所有房间;被我屏蔽的人不算;屏蔽名单还没读到时为空。
final followersOfSelfProvider = Provider<Map<String, String>>((ref) {
  final selfId = ref.watch(currentUserIdProvider);
  final blocked = ref.watch(blockedUserIdsProvider);
  if (selfId == null || blocked == null) {
    return const {};
  }
  final activity = ref.watch(
    roomBrowserProvider.select((state) => state.activityByRoom),
  );
  final followers = <String, String>{};
  for (final snapshot in activity.values) {
    for (final session in snapshot.sessionsByUser.values) {
      if (session.followedUid == selfId &&
          session.status == ActionSessionStatus.active &&
          session.userId != selfId &&
          !blocked.contains(session.userId)) {
        followers[session.userId] = session.sessionId;
      }
    }
  }
  return followers;
});
