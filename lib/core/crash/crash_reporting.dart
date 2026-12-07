import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// 崩溃上报(Firebase Crashlytics,change add-launch-safety-net M2)。
///
/// - 未捕获的 Dart 错误(框架错误 + 异步错误)与原生崩溃都上报。
/// - **debug 构建不上报**:关掉收集(含原生崩溃),也不接管错误回调。
/// - **不设置用户标识**:隐私表里「崩溃数据」是不关联身份的;
///   要改这条,隐私政策 / PrivacyInfo / App Store Connect 三处一起改。
abstract final class CrashReporting {
  /// Firebase 初始化之后、`runApp` 之前调用一次。失败只记日志,不挡启动。
  static Future<void> install() async {
    try {
      final crashlytics = FirebaseCrashlytics.instance;
      await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
      if (kDebugMode) {
        return;
      }
      FlutterError.onError = crashlytics.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        crashlytics.recordError(error, stack, fatal: true);
        return true;
      };
    } catch (error) {
      debugPrint('crash reporting: install failed $error');
    }
  }
}
