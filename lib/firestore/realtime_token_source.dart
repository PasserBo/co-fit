import 'dart:async';

import 'package:ably_flutter/ably_flutter.dart' as ably;
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 向服务端领实时连接的短期凭证(change move-realtime-auth-to-server)。
/// 设计:docs/spec/changes/move-realtime-auth-to-server/design.md §3
abstract interface class RealtimeTokenSource {
  /// 当前登录账号的凭证字符串。领不到时抛 [RealtimeTokenUnavailable]。
  Future<String> fetchToken();
}

/// 领不到凭证(没网、未登录、服务端出错)。不带服务端原文。
class RealtimeTokenUnavailable implements Exception {
  const RealtimeTokenUnavailable(this.code);

  final String code;

  @override
  String toString() => 'RealtimeTokenUnavailable($code)';
}

/// 线上实现:callable `issueRealtimeToken`(us-central1,与其他函数同区)。
class FirebaseRealtimeTokenSource implements RealtimeTokenSource {
  FirebaseRealtimeTokenSource({FirebaseFunctions Function()? functions})
    : _functions =
          functions ??
          (() => FirebaseFunctions.instanceFor(region: functionsRegion));

  static const String functionsRegion = 'us-central1';
  static const String functionName = 'issueRealtimeToken';
  static const Duration timeout = Duration(seconds: 15);

  /// 用到时才取:没初始化 Firebase 的测试里构造它不会出错。
  final FirebaseFunctions Function() _functions;

  @override
  Future<String> fetchToken() async {
    final Object? data;
    try {
      final result = await _functions()
          .httpsCallable(
            functionName,
            options: HttpsCallableOptions(timeout: timeout),
          )
          .call<Object?>();
      data = result.data;
    } on FirebaseFunctionsException catch (e) {
      throw RealtimeTokenUnavailable(e.code);
    } catch (_) {
      throw const RealtimeTokenUnavailable('unknown');
    }
    return tokenFromResponse(data);
  }

  /// 函数返回 `{token, expiresAtMs, clientId}`;只取 `token`。
  @visibleForTesting
  static String tokenFromResponse(Object? data) {
    final token = data is Map ? data['token'] : null;
    if (token is! String || token.isEmpty) {
      throw const RealtimeTokenUnavailable('empty-token');
    }
    return token;
  }
}

final realtimeTokenSourceProvider = Provider<RealtimeTokenSource>(
  (ref) => FirebaseRealtimeTokenSource(),
);

/// 交给实时服务 SDK 的认证回调:首次连接、快到期、被拒后 SDK 都会来要。
///
/// - 每次都去服务端领新的,不缓存(design §3.2:没有缓存就没有设备时钟不准导致反复交旧凭证)。
/// - 同一时刻只发一个请求,并发的调用共用它。
/// - 失败一律抛异常、**绝不返回 null**:`ably_flutter` 1.2.43 的 iOS 桥接收到 null
///   会先报错再按成功回调一次(design §2.3)。
class RealtimeAuthCallback {
  RealtimeAuthCallback(this._source);

  final RealtimeTokenSource _source;
  Future<String>? _inFlight;

  Future<Object> call(ably.TokenParams params) => fetch();

  Future<String> fetch() {
    return _inFlight ??= _fetchOnce().whenComplete(() => _inFlight = null);
  }

  Future<String> _fetchOnce() async {
    final stopwatch = Stopwatch()..start();
    try {
      final token = await _source.fetchToken();
      if (kDebugMode) {
        debugPrint('[realtime] token in ${stopwatch.elapsedMilliseconds}ms');
      }
      return token;
    } on RealtimeTokenUnavailable catch (e) {
      if (kDebugMode) {
        debugPrint(
          '[realtime] token failed (${e.code}) after '
          '${stopwatch.elapsedMilliseconds}ms',
        );
      }
      rethrow;
    } catch (_) {
      if (kDebugMode) {
        debugPrint('[realtime] token failed (unknown)');
      }
      throw const RealtimeTokenUnavailable('unknown');
    }
  }
}
