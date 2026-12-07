import 'dart:async';
import 'dart:convert';

import 'package:ably_flutter/ably_flutter.dart' as ably;

import 'realtime_identity.dart';

class AblyService {
  /// 凭证由 [authCallback] 向服务端领(change move-realtime-auth-to-server),
  /// 安装包里没有实时服务的 key。
  ///
  /// [clientId] 仍要在这里填:连上之前就会进 presence,SDK 那时还不知道凭证里的身份,
  /// 没填会拒绝 enter。它必须与服务端签的一致(规则见 realtime_identity.dart)。
  AblyService({
    required String clientId,
    required ably.AuthCallback authCallback,
  }) : _realtime = ably.Realtime(
         options: ably.ClientOptions(
           clientId: clientId,
           authCallback: authCallback,
           autoConnect: false,
         ),
       );

  final ably.Realtime _realtime;

  ably.Realtime get realtime => _realtime;

  Future<void> connect() async {
    _realtime.connect();
  }

  Future<void> disconnect() async {
    _realtime.close();
  }

  Stream<ably.ConnectionStateChange> watchConnectionState() {
    return _realtime.connection.on();
  }

  Stream<ably.ChannelStateChange> watchRoomChannelState({
    required String roomId,
  }) {
    return _getRoomChannel(roomId).on();
  }

  ably.ChannelState getRoomChannelState(String roomId) {
    return _getRoomChannel(roomId).state;
  }

  Future<void> publishRoomEvent({
    required String roomId,
    required String eventName,
    required Map<String, dynamic> payload,
  }) async {
    final channel = _getRoomChannel(roomId);
    await channel.publish(name: eventName, data: payload);
  }

  /// 房间事件。只认发送方连接身份与内容里 `userId` 一致的(design.md §4),
  /// 对不上的丢掉;内容里没写 `userId` 时用连接身份补上。
  Stream<Map<String, dynamic>> watchRoomEvents({required String roomId}) {
    final channel = _getRoomChannel(roomId);
    return channel
        .subscribe()
        .map(
          (message) => verifiedRoomEventPayload(
            clientId: message.clientId,
            data: message.data,
          ),
        )
        .where((event) => event != null)
        .cast<Map<String, dynamic>>();
  }

  /// 进入房间 presence。[activity] 为当前运动状态快照
  /// (UserActivityStatusEntity 的 map);不传则以 idle 形态进入。
  /// [nickname] 随 presence 下发(G5:成员昵称不额外读库)。
  /// 注意:enter 会整包写 data,若用户运动中途进入新房间必须带上 activity,
  /// 否则晚进房者看不到进行中的动作。
  Future<void> enterPresence({
    required String roomId,
    required String userId,
    String? nickname,
    Map<String, dynamic>? activity,
  }) async {
    final channel = _getRoomChannel(roomId);
    await channel.presence.enter({
      'userId': userId,
      'nickname': ?nickname,
      'activity': ?activity,
    });
  }

  Future<void> leavePresence({required String roomId}) async {
    final channel = _getRoomChannel(roomId);
    await channel.presence.leave();
  }

  /// **整包替换** presence data(Ably update 语义,无 merge)。
  /// 调用方必须始终带上 `userId` 键,否则读侧会退化用 clientId 当 userId。
  Future<void> updatePresenceData({
    required String roomId,
    required Map<String, dynamic> data,
  }) async {
    final channel = _getRoomChannel(roomId);
    await channel.presence.update(data);
  }

  /// 顺序必须是 **先订阅、后取快照**:自己 enter 的回显若落在
  /// `presence.get()` 与 `subscribe()` 之间,会被丢掉且之后无人再触发,
  /// 表现为「进房后看不到自己」。每次变更后重新 get 整表(顺序串行)。
  Stream<List<Map<String, dynamic>>> watchPresence({required String roomId}) {
    final channel = _getRoomChannel(roomId);
    late final StreamController<List<Map<String, dynamic>>> controller;
    StreamSubscription<ably.PresenceMessage>? updates;
    var chain = Future<void>.value();

    void refresh() {
      chain = chain.then((_) async {
        if (controller.isClosed) {
          return;
        }
        try {
          controller.add(await _getPresenceMembers(roomId));
        } catch (error, stack) {
          controller.addError(error, stack);
        }
      });
    }

    controller = StreamController<List<Map<String, dynamic>>>(
      onListen: () {
        updates = channel.presence.subscribe().listen((_) => refresh());
        refresh();
      },
      onCancel: () async {
        await updates?.cancel();
        await controller.close();
      },
    );
    return controller.stream;
  }

  Future<List<Map<String, dynamic>>> _getPresenceMembers(String roomId) async {
    final channel = _getRoomChannel(roomId);
    final members = await channel.presence.get();
    return members
        .map(
          (member) => verifiedPresenceMember(
            clientId: member.clientId,
            data: member.data,
          ),
        )
        .whereType<Map<String, dynamic>>()
        .toList(growable: false);
  }

  ably.RealtimeChannel _getRoomChannel(String roomId) {
    final channelName = 'room:$roomId:events';
    return _realtime.channels.get(channelName);
  }

  Future<void> dispose() async {
    _realtime.close();
  }
}

/// 实时服务的消息内容统一成 `Map<String, dynamic>`;认不出的给空表。
Map<String, dynamic> normalizeRealtimeData(Object? rawData) {
  if (rawData is Map<String, dynamic>) {
    return rawData;
  }
  if (rawData is Map) {
    return rawData.map((key, value) => MapEntry(key.toString(), value));
  }
  if (rawData is String) {
    try {
      final decoded = jsonDecode(rawData);
      if (decoded is Map) {
        return decoded.map((key, value) => MapEntry(key.toString(), value));
      }
    } catch (_) {
      return <String, dynamic>{};
    }
  }
  return <String, dynamic>{};
}

/// 在线成员一条:`{clientId, userId, data}`;身份对不上返回 null(design.md §4)。
Map<String, dynamic>? verifiedPresenceMember({
  required String? clientId,
  required Object? data,
}) {
  final memberData = normalizeRealtimeData(data);
  final userId = verifiedRealtimeUserId(
    clientId: clientId,
    claimedUserId: memberData['userId'],
  );
  if (userId == null) {
    return null;
  }
  return {'clientId': clientId, 'userId': userId, 'data': memberData};
}

/// 房间事件内容;空内容或身份对不上返回 null(design.md §4)。
Map<String, dynamic>? verifiedRoomEventPayload({
  required String? clientId,
  required Object? data,
}) {
  final payload = normalizeRealtimeData(data);
  if (payload.isEmpty) {
    return null;
  }
  final userId = verifiedRealtimeUserId(
    clientId: clientId,
    claimedUserId: payload['userId'],
  );
  if (userId == null) {
    return null;
  }
  return {...payload, 'userId': userId};
}
