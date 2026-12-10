// 新账号起名页的使用统计(change add-launch-analytics):
// 起好名字、资料保存成功才记 `onboarding_completed`;保存失败不记。
// 「刚起完名」标记(change add-invite-landing T7):保存成功留着,失败撤回。
import 'package:cofit/core/analytics/analytics_events.dart';
import 'package:cofit/core/analytics/analytics_provider.dart';
import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/profile/domain/entity/user_profile_entity.dart';
import 'package:cofit/features/profile/domain/repository/user_profile_repository.dart';
import 'package:cofit/features/profile/presentation/view/onboarding_page_view.dart';
import 'package:cofit/features/profile/provider/just_onboarded_provider.dart';
import 'package:cofit/features/profile/provider/user_profile_repository_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../core/analytics/recording_analytics_tracker.dart';

/// 这里的树没有挂多语言代理,页面显示的是简体中文。
final _l10n = lookupAppLocalizations(AppLocale.zhHans);

class _FakeUserProfileRepository implements UserProfileRepository {
  _FakeUserProfileRepository({this.error});

  /// 非空时 createProfile 抛出(模拟保存失败)。
  final Object? error;
  final created = <UserProfileEntity>[];

  @override
  Future<void> createProfile(UserProfileEntity profile) async {
    if (error != null) {
      throw error!;
    }
    created.add(profile);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Future<void> _pump(
  WidgetTester tester, {
  required _FakeUserProfileRepository repo,
  required RecordingAnalyticsTracker tracker,
}) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        userProfileRepositoryProvider.overrideWithValue(repo),
        analyticsTrackerProvider.overrideWithValue(tracker),
      ],
      child: MaterialApp(
        theme: CoFitTheme.dark,
        home: const OnboardingPageView(userId: 'new-user'),
      ),
    ),
  );
  await tester.pump();
}

String? _justOnboarded(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(OnboardingPageView)),
).read(justOnboardedProvider);

/// 填好名字、点「进入」。小人有常驻动画,不能 pumpAndSettle。
Future<void> _submitNickname(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField), '小明');
  await tester.pump();
  final enter = find.widgetWithText(FilledButton, _l10n.profileEnterApp);
  await tester.ensureVisible(enter);
  await tester.pump();
  await tester.tap(enter);
  await tester.pump();
  await tester.pump();
}

void main() {
  group('首次进入时选身体色', _bodyColorTests);

  late RecordingAnalyticsTracker tracker;

  setUp(() => tracker = RecordingAnalyticsTracker());

  testWidgets('保存成功:记一次 onboarding_completed(无参数)', (tester) async {
    final repo = _FakeUserProfileRepository();
    await _pump(tester, repo: repo, tracker: tracker);

    await _submitNickname(tester);

    expect(repo.created.single.nickname, '小明');
    expect(tracker.names, [AnalyticsEvents.onboardingCompleted]);
    expect(
      tracker.paramsOf(AnalyticsEvents.onboardingCompleted).single,
      isEmpty,
    );
    expect(_justOnboarded(tester), 'new-user');
  });

  testWidgets('保存失败:不记,页面显示失败提示', (tester) async {
    final repo = _FakeUserProfileRepository(error: Exception('offline'));
    await _pump(tester, repo: repo, tracker: tracker);

    await _submitNickname(tester);

    expect(find.text(_l10n.profileSaveFailed), findsOneWidget);
    expect(tracker.names, isEmpty);
    expect(_justOnboarded(tester), isNull);
  });
}

// 首次进入时选身体色(change add-character-growth T11)。
void _bodyColorTests() {
  testWidgets('不选颜色:资料里记下默认的白色', (tester) async {
    final repo = _FakeUserProfileRepository();
    await _pump(tester, repo: repo, tracker: RecordingAnalyticsTracker());
    expect(find.text(_l10n.profileOnboardingColorLabel), findsOneWidget);
    expect(
      find.byKey(const ValueKey('body_color_selected_white')),
      findsOneWidget,
    );

    await _submitNickname(tester);

    expect(repo.created.single.avatarConfig['bodyColor'], 'white');
  });

  testWidgets('选一个颜色:勾跟着走,保存进资料', (tester) async {
    final repo = _FakeUserProfileRepository();
    await _pump(tester, repo: repo, tracker: RecordingAnalyticsTracker());

    await tester.tap(find.byKey(const ValueKey('body_color_mint')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('body_color_selected_mint')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('body_color_selected_white')),
      findsNothing,
    );

    await _submitNickname(tester);

    expect(repo.created.single.avatarConfig['bodyColor'], 'mint');
    expect(repo.created.single.nickname, '小明');
  });

  testWidgets('小屏 + 大字号不溢出', (tester) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userProfileRepositoryProvider.overrideWithValue(
            _FakeUserProfileRepository(),
          ),
          analyticsTrackerProvider.overrideWithValue(
            RecordingAnalyticsTracker(),
          ),
        ],
        child: MaterialApp(
          theme: CoFitTheme.dark,
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(375, 667),
              textScaler: TextScaler.linear(1.3),
            ),
            child: OnboardingPageView(userId: 'new-user'),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
