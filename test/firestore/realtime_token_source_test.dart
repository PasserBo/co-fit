import 'dart:async';

import 'package:ably_flutter/ably_flutter.dart' as ably;
import 'package:cofit/firestore/realtime_token_source.dart';
import 'package:flutter_test/flutter_test.dart';

/// 可控的假凭证来源:每次 fetchToken 都记一次,由测试决定何时、以什么结果完成。
class _FakeSource implements RealtimeTokenSource {
  final List<Completer<String>> pending = [];

  @override
  Future<String> fetchToken() {
    final completer = Completer<String>();
    pending.add(completer);
    return completer.future;
  }
}

class _ThrowingSource implements RealtimeTokenSource {
  _ThrowingSource(this.error);

  final Object error;

  @override
  Future<String> fetchToken() async => throw error;
}

void main() {
  final params = ably.TokenParams();

  group('RealtimeAuthCallback', () {
    test('领到时把凭证字符串交给 SDK', () async {
      final source = _FakeSource();
      final callback = RealtimeAuthCallback(source);
      final result = callback.call(params);
      source.pending.single.complete('tok-1');
      expect(await result, 'tok-1');
    });

    test('领不到时抛 RealtimeTokenUnavailable,绝不返回 null', () async {
      final callback = RealtimeAuthCallback(
        _ThrowingSource(const RealtimeTokenUnavailable('unauthenticated')),
      );
      await expectLater(
        callback.call(params),
        throwsA(
          isA<RealtimeTokenUnavailable>().having(
            (e) => e.code,
            'code',
            'unauthenticated',
          ),
        ),
      );
    });

    test('其他异常也统一成 RealtimeTokenUnavailable(不带原文)', () async {
      final callback = RealtimeAuthCallback(
        _ThrowingSource(StateError('secret detail')),
      );
      await expectLater(
        callback.call(params),
        throwsA(
          isA<RealtimeTokenUnavailable>().having(
            (e) => e.toString(),
            'toString',
            isNot(contains('secret')),
          ),
        ),
      );
    });

    test('同一时刻只发一个请求,并发调用共用结果', () async {
      final source = _FakeSource();
      final callback = RealtimeAuthCallback(source);
      final a = callback.call(params);
      final b = callback.call(params);
      expect(source.pending, hasLength(1));
      source.pending.single.complete('tok-shared');
      expect(await a, 'tok-shared');
      expect(await b, 'tok-shared');
    });

    test('不缓存:上一次结束后再要,会重新去服务端领', () async {
      final source = _FakeSource();
      final callback = RealtimeAuthCallback(source);
      final first = callback.call(params);
      source.pending[0].complete('tok-1');
      await first;
      final second = callback.call(params);
      expect(source.pending, hasLength(2));
      source.pending[1].complete('tok-2');
      expect(await second, 'tok-2');
    });

    test('失败之后再要,会重新领(不会卡在失败的结果上)', () async {
      final source = _FakeSource();
      final callback = RealtimeAuthCallback(source);
      final first = callback.call(params);
      source.pending[0].completeError(
        const RealtimeTokenUnavailable('unavailable'),
      );
      await expectLater(first, throwsA(isA<RealtimeTokenUnavailable>()));
      final second = callback.call(params);
      source.pending[1].complete('tok-after-retry');
      expect(await second, 'tok-after-retry');
    });
  });

  group('FirebaseRealtimeTokenSource.tokenFromResponse', () {
    test('取 token 字段', () {
      expect(
        FirebaseRealtimeTokenSource.tokenFromResponse({
          'token': 'tok-1',
          'expiresAtMs': 1,
          'clientId': 'cofit-u1',
        }),
        'tok-1',
      );
    });

    test('没有 / 空 / 类型不对 → empty-token', () {
      for (final data in <Object?>[
        null,
        'tok',
        <String, Object?>{},
        {'token': ''},
        {'token': 42},
      ]) {
        expect(
          () => FirebaseRealtimeTokenSource.tokenFromResponse(data),
          throwsA(
            isA<RealtimeTokenUnavailable>().having(
              (e) => e.code,
              'code',
              'empty-token',
            ),
          ),
          reason: '$data',
        );
      }
    });
  });
}
