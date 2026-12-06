import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/features/auth/presentation/auth_error_text.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ja = lookupAppLocalizations(const Locale('ja'));

  FirebaseAuthException e(String code) =>
      FirebaseAuthException(code: code, message: 'raw English from Firebase');

  test('邮箱登录:常见错误码换成文案,不显示 Firebase 的原文', () {
    String text(String code) =>
        authErrorText(en, e(code), fallback: 'fallback', emailFlow: true);
    expect(text('wrong-password'), en.authErrorWrongCredentials);
    expect(text('invalid-credential'), en.authErrorWrongCredentials);
    expect(text('user-not-found'), en.authErrorWrongCredentials);
    expect(text('email-already-in-use'), en.authErrorEmailInUse);
    expect(text('weak-password'), en.authErrorWeakPassword);
    expect(text('invalid-email'), en.authErrorInvalidEmail);
    expect(text('network-request-failed'), en.authErrorNetwork);
    expect(text('something-new'), 'fallback');
  });

  test('Apple / Google:invalid-credential 是配置问题,只显示兜底句', () {
    expect(
      authErrorText(
        ja,
        e('invalid-credential'),
        fallback: ja.authAppleSignInFailed,
      ),
      ja.authAppleSignInFailed,
    );
    expect(
      authErrorText(ja, e('too-many-requests'), fallback: 'x'),
      ja.authErrorTooManyRequests,
    );
  });
}
