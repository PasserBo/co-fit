import 'dart:convert';

import 'package:cofit/firestore/ably_service.dart';
import 'package:cofit/firestore/realtime_identity.dart';
import 'package:flutter_test/flutter_test.dart';

/// 读侧核对身份(change move-realtime-auth-to-server design.md §4)。
void main() {
  group('连接身份规则(与服务端 functions/src/realtime_token/logic.ts 一致)', () {
    test('账号 → cofit-<uid>', () {
      expect(realtimeClientIdFor('u1'), 'cofit-u1');
    });

    test('cofit-<uid> → 账号;别的格式不认', () {
      expect(userIdOfRealtimeClientId('cofit-u1'), 'u1');
      expect(userIdOfRealtimeClientId('cofit-'), isNull);
      expect(userIdOfRealtimeClientId('other-u1'), isNull);
      expect(userIdOfRealtimeClientId(''), isNull);
      expect(userIdOfRealtimeClientId(null), isNull);
    });
  });

  group('verifiedRealtimeUserId', () {
    test('内容里的账号与连接身份一致 → 认', () {
      expect(
        verifiedRealtimeUserId(clientId: 'cofit-u1', claimedUserId: 'u1'),
        'u1',
      );
    });

    test('冒充:内容写别人的账号 → 不认', () {
      expect(
        verifiedRealtimeUserId(clientId: 'cofit-u1', claimedUserId: 'u2'),
        isNull,
      );
    });

    test('内容没写账号 → 用连接身份', () {
      expect(
        verifiedRealtimeUserId(clientId: 'cofit-u1', claimedUserId: null),
        'u1',
      );
    });

    test('连接身份不是本 App 的 → 不认', () {
      expect(
        verifiedRealtimeUserId(clientId: 'intruder', claimedUserId: 'u1'),
        isNull,
      );
      expect(
        verifiedRealtimeUserId(clientId: null, claimedUserId: 'u1'),
        isNull,
      );
    });
  });

  group('在线成员', () {
    test('身份一致 → {clientId, userId, data}', () {
      final member = verifiedPresenceMember(
        clientId: 'cofit-u1',
        data: {'userId': 'u1', 'nickname': '小爱'},
      );
      expect(member, {
        'clientId': 'cofit-u1',
        'userId': 'u1',
        'data': {'userId': 'u1', 'nickname': '小爱'},
      });
    });

    test('冒充别人上线 → 丢掉', () {
      expect(
        verifiedPresenceMember(
          clientId: 'cofit-attacker',
          data: {'userId': 'victim', 'nickname': '受害者'},
        ),
        isNull,
      );
    });

    test('数据是 JSON 字符串也能读', () {
      final member = verifiedPresenceMember(
        clientId: 'cofit-u1',
        data: jsonEncode({'userId': 'u1'}),
      );
      expect(member?['userId'], 'u1');
    });

    test('没有数据 → 用连接身份', () {
      final member = verifiedPresenceMember(clientId: 'cofit-u1', data: null);
      expect(member?['userId'], 'u1');
    });
  });

  group('房间事件', () {
    test('身份一致 → 原样(userId 不变)', () {
      final payload = verifiedRoomEventPayload(
        clientId: 'cofit-u1',
        data: {'userId': 'u1', 'type': 'card_started'},
      );
      expect(payload, {'userId': 'u1', 'type': 'card_started'});
    });

    test('冒充别人出牌 → 丢掉', () {
      expect(
        verifiedRoomEventPayload(
          clientId: 'cofit-attacker',
          data: {'userId': 'victim', 'type': 'card_started'},
        ),
        isNull,
      );
    });

    test('没写 userId → 用连接身份补上', () {
      final payload = verifiedRoomEventPayload(
        clientId: 'cofit-u1',
        data: {'type': 'card_started'},
      );
      expect(payload?['userId'], 'u1');
    });

    test('空内容、解析不了的字符串 → 丢掉', () {
      expect(
        verifiedRoomEventPayload(clientId: 'cofit-u1', data: null),
        isNull,
      );
      expect(
        verifiedRoomEventPayload(clientId: 'cofit-u1', data: 'not json'),
        isNull,
      );
    });
  });
}
