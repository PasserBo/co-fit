import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../inbox/domain/entity/inbox_item.dart';
import '../../inbox/domain/inbox_repository.dart';
import '../../room/domain/entity/room_event.dart';

/// 给正在运动的朋友加油(spec room-cheer):
/// 1. 房间实时消息——所有在线的人立刻在对方小人头顶看到表情;发不出去就抛出,
///    调用方提示「没有发出去」;
/// 2. 给对方留一条记录——对方不在前台时回来能在「你不在时」看到;写不成只记日志
///    (同一张卡已经留过会被服务端拒绝,这是冷却,不是错误)。
class SendCheerUsecase {
  SendCheerUsecase({
    required Future<void> Function(RoomEvent event) publish,
    required InboxRepository inbox,
    Uuid? uuid,
    DateTime Function()? now,
  }) : _publish = publish,
       _inbox = inbox,
       _uuid = uuid ?? const Uuid(),
       _now = now ?? DateTime.now;

  final Future<void> Function(RoomEvent event) _publish;
  final InboxRepository _inbox;
  final Uuid _uuid;
  final DateTime Function() _now;

  /// 返回发出去的那条房间消息(调用方可以立刻在本机显示,不等回声)。
  Future<RoomEvent> execute({
    required String roomId,
    required String fromUid,
    required String targetUid,
    required String targetSessionId,
    required String emojiKey,
    String? cardName,
  }) async {
    if (roomId.trim().isEmpty ||
        fromUid.trim().isEmpty ||
        targetUid.trim().isEmpty ||
        targetSessionId.trim().isEmpty) {
      throw ArgumentError('roomId / fromUid / targetUid / sessionId required.');
    }
    if (fromUid == targetUid) {
      throw ArgumentError('Cannot cheer yourself.');
    }
    final event = RoomEvent(
      eventId: _uuid.v4(),
      roomId: roomId,
      userId: fromUid,
      type: RoomEventType.cheer,
      timestamp: _now(),
      payload: RoomEventPayload(
        schemaVersion: 1,
        actionKey: RoomEventType.cheer,
        durationSec: 0,
        remainingSec: 0,
        sessionId: targetSessionId,
        customData: {'targetUserId': targetUid, 'emoji': emojiKey},
      ),
    );
    await _publish(event);

    unawaited(
      _inbox
          .send(
            toUid: targetUid,
            item: InboxItem.outgoing(
              type: InboxItemTypes.cheer,
              fromUid: fromUid,
              roomId: roomId,
              sessionId: targetSessionId,
              emoji: emojiKey,
              cardName: cardName,
            ),
          )
          .catchError((Object error) {
            debugPrint('cheer inbox write failed: $error');
          }),
    );
    return event;
  }
}
