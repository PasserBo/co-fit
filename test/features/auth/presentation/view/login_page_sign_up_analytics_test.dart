// 登录页的使用统计(change add-launch-analytics):新账号建好记一次
// `sign_up_completed`(带 method);老账号登录、登录失败都不记。
import 'package:cofit/core/analytics/analytics_events.dart';
import 'package:cofit/core/analytics/analytics_provider.dart';
import 'package:cofit/core/flags/feature_flags.dart';
import 'package:cofit/core/flags/feature_flags_provider.dart';
import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/auth/domain/repository/auth_repository.dart';
import 'package:cofit/features/auth/presentation/view/login_page_view.dart';
import 'package:cofit/features/auth/provider/auth_repository_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../core/analytics/recording_analytics_tracker.dart';

/// 这里的树没有挂多语言代理,页面显示的是简体中文。
final _l10n = lookupAppLocalizations(AppLocale.zhHans);

class _FakeAdditionalUserInfo extends Fake implements AdditionalUserInfo {
  _FakeAdditionalUserInfo({required this.isNewUser});

  @override
  final bool isNewUser;
}

class _FakeUserCredential extends Fake implements UserCredential {
  _FakeUserCredential({required bool isNewUser})
    : additionalUserInfo = _FakeAdditionalUserInfo(isNewUser: isNewUser);

  @override
  final AdditionalUserInfo? additionalUserInfo;
}

/// 登录 / 注册都返回同一种结果:[isNewUser] 决定是不是新账号,
/// [error] 非空时直接抛出(模拟登录失败)。
class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.isNewUser = false, this.error});

  final bool isNewUser;
  final Object? error;
  final calls = <String>[];

  Future<UserCredential> _result(String call) async {
    calls.add(call);
    if (error != null) {
      throw error!;
    }
    return _FakeUserCredential(isNewUser: isNewUser);
  }

  @override
  Future<UserCredential> signInWithApple() => _result('apple');

  @override
  Future<UserCredential> signInWithGoogle() => _result('google');

  @override
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) => _result('email_sign_in');

  @override
  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) => _result('email_register');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Future<void> _pump(
  WidgetTester tester, {
  required _FakeAuthRepository repo,
  required RecordingAnalyticsTracker tracker,
  bool googleEnabled = false,
}) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        featureFlagsProvider.overrideWith(
          (ref) async => FeatureFlags(authGoogleEnabled: googleEnabled),
        ),
        authRepositoryProvider.overrideWithValue(repo),
        analyticsTrackerProvider.overrideWithValue(tracker),
      ],
      child: MaterialApp(theme: CoFitTheme.dark, home: const LoginPageView()),
    ),
  );
  // 等远程开关(异步)落下来,Google 按钮才会出现。
  await tester.pump();
  await tester.pump();
}

/// 页面有常驻动画,不能 pumpAndSettle。
Future<void> _tapAndPump(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
  await tester.pump();
}

/// 展开邮箱表单并填好邮箱 / 密码;[register] 为 true 时切到注册模式。
Future<void> _fillEmailForm(
  WidgetTester tester, {
  required bool register,
}) async {
  await _tapAndPump(tester, find.text(_l10n.authUseEmail));
  await tester.enterText(find.byType(TextFormField).at(0), 'new@example.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'password123');
  await tester.pump();
  if (register) {
    await _tapAndPump(tester, find.text(_l10n.authSwitchToRegister));
  }
}

Future<void> _submitEmailForm(WidgetTester tester, {required bool register}) {
  return _tapAndPump(
    tester,
    find.widgetWithText(
      FilledButton,
      register ? _l10n.authRegister : _l10n.authSignIn,
    ),
  );
}

void main() {
  late RecordingAnalyticsTracker tracker;

  setUp(() => tracker = RecordingAnalyticsTracker());

  group('Apple', () {
    testWidgets('新账号:记 sign_up_completed,method = apple', (tester) async {
      final repo = _FakeAuthRepository(isNewUser: true);
      await _pump(tester, repo: repo, tracker: tracker);

      await _tapAndPump(tester, find.text(_l10n.authSignInWithApple));

      expect(repo.calls, ['apple']);
      expect(tracker.paramsOf(AnalyticsEvents.signUpCompleted), [
        {AnalyticsEvents.pMethod: AnalyticsEvents.methodApple},
      ]);
    });

    testWidgets('老账号登录:不记', (tester) async {
      final repo = _FakeAuthRepository();
      await _pump(tester, repo: repo, tracker: tracker);

      await _tapAndPump(tester, find.text(_l10n.authSignInWithApple));

      expect(repo.calls, ['apple']);
      expect(tracker.names, isEmpty);
    });

    testWidgets('登录失败:不记', (tester) async {
      final repo = _FakeAuthRepository(
        isNewUser: true,
        error: FirebaseAuthException(code: 'invalid-credential'),
      );
      await _pump(tester, repo: repo, tracker: tracker);

      await _tapAndPump(tester, find.text(_l10n.authSignInWithApple));

      expect(repo.calls, ['apple']);
      expect(tracker.names, isEmpty);
    });
  });

  group('Google', () {
    testWidgets('新账号:记 sign_up_completed,method = google', (tester) async {
      final repo = _FakeAuthRepository(isNewUser: true);
      await _pump(tester, repo: repo, tracker: tracker, googleEnabled: true);

      await _tapAndPump(tester, find.text(_l10n.authSignInWithGoogle));

      expect(repo.calls, ['google']);
      expect(tracker.paramsOf(AnalyticsEvents.signUpCompleted), [
        {AnalyticsEvents.pMethod: AnalyticsEvents.methodGoogle},
      ]);
    });

    testWidgets('老账号登录:不记', (tester) async {
      final repo = _FakeAuthRepository();
      await _pump(tester, repo: repo, tracker: tracker, googleEnabled: true);

      await _tapAndPump(tester, find.text(_l10n.authSignInWithGoogle));

      expect(repo.calls, ['google']);
      expect(tracker.names, isEmpty);
    });
  });

  group('邮箱', () {
    testWidgets('注册成功:记 sign_up_completed,method = email', (tester) async {
      final repo = _FakeAuthRepository(isNewUser: true);
      await _pump(tester, repo: repo, tracker: tracker);

      await _fillEmailForm(tester, register: true);
      await _submitEmailForm(tester, register: true);

      expect(repo.calls, ['email_register']);
      expect(tracker.paramsOf(AnalyticsEvents.signUpCompleted), [
        {AnalyticsEvents.pMethod: AnalyticsEvents.methodEmail},
      ]);
    });

    testWidgets('注册失败(邮箱已被占用):不记', (tester) async {
      final repo = _FakeAuthRepository(
        error: FirebaseAuthException(code: 'email-already-in-use'),
      );
      await _pump(tester, repo: repo, tracker: tracker);

      await _fillEmailForm(tester, register: true);
      await _submitEmailForm(tester, register: true);

      expect(repo.calls, ['email_register']);
      expect(tracker.names, isEmpty);
    });

    testWidgets('老账号登录:不记', (tester) async {
      final repo = _FakeAuthRepository();
      await _pump(tester, repo: repo, tracker: tracker);

      await _fillEmailForm(tester, register: false);
      await _submitEmailForm(tester, register: false);

      expect(repo.calls, ['email_sign_in']);
      expect(tracker.names, isEmpty);
    });
  });
}
