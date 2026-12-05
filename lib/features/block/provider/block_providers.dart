import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/provider/auth_state_provider.dart';
import '../../room/presentation/join_room_provider.dart';
import '../data/firebase_block_repository.dart';
import '../domain/block_repository.dart';
import '../domain/entity/blocked_user.dart';
import '../usecase/block_user_usecase.dart';
import '../usecase/unblock_user_usecase.dart';

/// 接线(测试里覆盖)。
final blockRepositoryProvider = Provider<BlockRepository>((ref) {
  return FirebaseBlockRepository();
});

/// 屏蔽名单属于哪个用户;未登录为 null。
final blockUserIdProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider).value?.uid;
});

/// 当前登录用户的屏蔽名单。跟着登录用户走:换账号后是新账号的名单。
final blockedUsersProvider = StreamProvider<List<BlockedUser>>((ref) {
  final userId = ref.watch(blockUserIdProvider);
  if (userId == null) {
    return Stream.value(const <BlockedUser>[]);
  }
  return ref.watch(blockRepositoryProvider).watchBlocked(userId: userId);
});

/// 被屏蔽者的 uid 集合,过滤用。
///
/// **null = 名单还没读到第一帧**:这时房间里只显示自己,避免被屏蔽的人在
/// 启动的一瞬间闪出来(spec room-safety「重新打开 App」)。读取出错按空名单
/// 处理——不能因为名单读不到就让房间一直空着。
final blockedUserIdsProvider = Provider<Set<String>?>((ref) {
  final blocked = ref.watch(blockedUsersProvider);
  if (blocked.hasValue) {
    return {for (final user in blocked.requireValue) user.userId};
  }
  return blocked.hasError ? const <String>{} : null;
});

final blockUserUsecaseProvider = Provider<BlockUserUsecase>((ref) {
  final submitReport = ref.watch(submitReportUsecaseProvider);
  final removeMember = ref.watch(removeRoomMemberUsecaseProvider);
  return BlockUserUsecase(
    ref.watch(blockRepositoryProvider),
    submitReport:
        ({
          required reporterId,
          required roomId,
          required targetUserId,
          required reason,
        }) => submitReport.execute(
          reporterId: reporterId,
          roomId: roomId,
          targetUserId: targetUserId,
          reason: reason,
        ),
    removeMember:
        ({required roomId, required ownerId, required memberUserId}) =>
            removeMember.execute(
              roomId: roomId,
              ownerId: ownerId,
              memberUserId: memberUserId,
            ),
  );
});

final unblockUserUsecaseProvider = Provider<UnblockUserUsecase>((ref) {
  return UnblockUserUsecase(ref.watch(blockRepositoryProvider));
});
