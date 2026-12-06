import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/l10n/l10n.dart';

/// 登录 / 注册 / 重置密码失败时给人看的句子(change add-i18n,T7)。
///
/// 不显示 Firebase 自带的 `message`:它只有英文,而且是给开发者看的。
/// 认得出的错误码换成文案表里的句子,其余用调用方给的 [fallback]。
///
/// [emailFlow]:邮箱登录时 `invalid-credential` 等于「邮箱或密码错误」;
/// Apple / Google 登录时同一个码说明是配置问题,只显示 [fallback]。
String authErrorText(
  AppLocalizations l10n,
  FirebaseAuthException error, {
  required String fallback,
  bool emailFlow = false,
}) {
  switch (error.code) {
    case 'network-request-failed':
      return l10n.authErrorNetwork;
    case 'too-many-requests':
      return l10n.authErrorTooManyRequests;
    case 'user-disabled':
      return l10n.authErrorUserDisabled;
  }
  if (!emailFlow) {
    return fallback;
  }
  return switch (error.code) {
    'invalid-email' => l10n.authErrorInvalidEmail,
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' ||
    'INVALID_LOGIN_CREDENTIALS' => l10n.authErrorWrongCredentials,
    'email-already-in-use' => l10n.authErrorEmailInUse,
    'weak-password' => l10n.authErrorWeakPassword,
    _ => fallback,
  };
}
