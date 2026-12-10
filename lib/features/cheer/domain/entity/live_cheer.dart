import '../../../room/domain/entity/room_event.dart';

/// 房间里刚发生的一次加油(从房间实时消息 `cheer` 解析出来,只活几秒)。
class LiveCheer {
  const LiveCheer({
    required this.eventId,
    required this.roomId,
    required this.fromUid,
    required this.targetUid,
    required this.sessionId,
    required this.emojiKey,
    required this.at,
  });

  final String eventId;
  final String roomId;
  final String fromUid;
  final String targetUid;

  /// 被加油的人那张卡。
  final String sessionId;
  final String emojiKey;
  final DateTime at;

  /// 不是加油、或缺目标 → null。自己给自己的不算。
  static LiveCheer? fromEvent(RoomEvent event) {
    if (event.type != RoomEventType.cheer) {
      return null;
    }
    final target = event.payload.customData['targetUserId']?.toString().trim();
    if (target == null || target.isEmpty || target == event.userId) {
      return null;
    }
    return LiveCheer(
      eventId: event.eventId,
      roomId: event.roomId,
      fromUid: event.userId,
      targetUid: target,
      sessionId: event.payload.sessionId,
      emojiKey: event.payload.customData['emoji']?.toString() ?? '',
      at: event.timestamp,
    );
  }
}
