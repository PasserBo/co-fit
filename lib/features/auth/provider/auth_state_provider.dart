import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_usecase_providers.dart';

/// Firebase 登录态流。AuthGate 据此做 登录页/onboarding/主壳 三态门控。
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(watchAuthStateUsecaseProvider).execute();
});

/// 当前登录用户的 uid;未登录(或登录态还没读到)为 null。
/// 只需要「我是谁」的 provider 读这个,测试里也只用覆盖它。
final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider).value?.uid;
});
