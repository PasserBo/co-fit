import 'dart:async';

import '../domain/block_repository.dart';
import '../domain/entity/blocked_user.dart';

/// 测试用。改动立刻推给 [watchBlocked] 的订阅者(和真实实现的本地回显一致)。
/// [failWrites] 为 true 时屏蔽与解除都抛出;[hangWrites] 为 true 时写入生效但
/// 返回的 Future 不完成(模拟离线:本地已生效,服务端还没确认)。
class InMemoryBlockRepository implements BlockRepository {
  final Map<String, Map<String, BlockedUser>> _byUser = {};
  final Map<String, Set<StreamController<List<BlockedUser>>>> _listeners = {};
  bool failWrites = false;
  bool hangWrites = false;
  bool failReads = false;

  List<BlockedUser> of(String userId) =>
      List.unmodifiable(_byUser[userId]?.values ?? const <BlockedUser>[]);

  @override
  Stream<List<BlockedUser>> watchBlocked({required String userId}) {
    if (failReads) {
      return Stream.error(StateError('read failed'));
    }
    // 订阅的那一刻先给当前名单,之后每次改动同步推送(不用 async*:生成器
    // 恢复之前发生的改动会丢)。
    late final StreamController<List<BlockedUser>> controller;
    controller = StreamController<List<BlockedUser>>(
      onListen: () {
        controller.add(of(userId));
        _listeners.putIfAbsent(userId, () => {}).add(controller);
      },
      onCancel: () {
        _listeners[userId]?.remove(controller);
        return controller.close();
      },
    );
    return controller.stream;
  }

  void _emit(String userId) {
    for (final controller in [...?_listeners[userId]]) {
      controller.add(of(userId));
    }
  }

  @override
  Future<void> block({
    required String userId,
    required String blockedUserId,
    String? roomId,
  }) {
    if (failWrites) {
      return Future.error(StateError('write failed'));
    }
    _byUser
        .putIfAbsent(userId, () => {})
        .putIfAbsent(
          blockedUserId,
          () => BlockedUser(userId: blockedUserId, roomId: roomId),
        );
    _emit(userId);
    return hangWrites ? Completer<void>().future : Future.value();
  }

  @override
  Future<void> unblock({
    required String userId,
    required String blockedUserId,
  }) {
    if (failWrites) {
      return Future.error(StateError('write failed'));
    }
    _byUser[userId]?.remove(blockedUserId);
    _emit(userId);
    return hangWrites ? Completer<void>().future : Future.value();
  }
}
