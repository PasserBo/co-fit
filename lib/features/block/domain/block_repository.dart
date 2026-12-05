import 'entity/blocked_user.dart';

/// 屏蔽名单的读写接口。实现在 data/。
abstract interface class BlockRepository {
  /// [userId] 的屏蔽名单,变化时推送。本地的改动(含离线时)立刻反映在这里,
  /// 不等服务端确认。
  Stream<List<BlockedUser>> watchBlocked({required String userId});

  /// 把 [blockedUserId] 加进 [userId] 的名单;已在名单里时不变。
  /// 返回的 Future 在服务端确认后才完成(离线时会一直挂着)。
  Future<void> block({
    required String userId,
    required String blockedUserId,
    String? roomId,
  });

  /// 从名单里移除;不在名单里时不变。
  Future<void> unblock({required String userId, required String blockedUserId});
}
