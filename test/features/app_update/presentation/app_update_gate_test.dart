import 'package:cofit/core/flags/feature_flags.dart';
import 'package:cofit/core/flags/feature_flags_provider.dart';
import 'package:cofit/features/action/provider/own_action_session_notifier.dart';
import 'package:cofit/features/app_update/domain/app_update_prefs_repository.dart';
import 'package:cofit/features/app_update/presentation/view/app_update_gate.dart';
import 'package:cofit/features/app_update/presentation/widget/required_update_page.dart';
import 'package:cofit/features/app_update/provider/app_update_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_update_test_support.dart';

void main() {
  const homeKey = ValueKey('home');

  Future<FakeOwnActionSession> pumpGate(
    WidgetTester tester, {
    required MutableFeatureFlagsRepository flags,
    int? build = 10,
    bool exercising = false,
  }) async {
    final session = FakeOwnActionSession(exercising ? runningSession() : null);
    await tester.pumpWidget(
      ProviderScope(
        // 每次都是新的一套 provider(同一个测试里重新 pump 也不沿用上一次的)。
        key: UniqueKey(),
        overrides: [
          featureFlagsRepositoryProvider.overrideWithValue(flags),
          currentBuildNumberProvider.overrideWith((ref) async => build),
          appUpdatePrefsRepositoryProvider.overrideWithValue(
            InMemoryAppUpdatePrefsRepository(),
          ),
          ownActionSessionProvider.overrideWith(() => session),
        ],
        child: testApp(
          builder: (context, child) => AppUpdateGate(child: child!),
          home: const Scaffold(body: Text('房间', key: homeKey)),
        ),
      ),
    );
    await settle(tester);
    return session;
  }

  testWidgets('低于最低支持版本:只看到「请更新」页,看不到原来的页面', (tester) async {
    await pumpGate(
      tester,
      flags: MutableFeatureFlagsRepository(
        const FeatureFlags(minSupportedBuild: '12'),
      ),
    );
    expect(find.byType(RequiredUpdatePage), findsOneWidget);
    expect(find.byKey(homeKey), findsNothing);
    expect(find.text('请更新 CoFit'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('app_update_required_update')),
      findsOneWidget,
    );
  });

  testWidgets('版本够新 / 只是低于建议版本:照常进入', (tester) async {
    await pumpGate(
      tester,
      flags: MutableFeatureFlagsRepository(
        const FeatureFlags(minSupportedBuild: '10', recommendedBuild: '11'),
      ),
    );
    expect(find.byType(RequiredUpdatePage), findsNothing);
    expect(find.byKey(homeKey), findsOneWidget);
  });

  testWidgets('设置填错 / 读不到本机版本号:照常进入', (tester) async {
    await pumpGate(
      tester,
      flags: MutableFeatureFlagsRepository(
        const FeatureFlags(minSupportedBuild: 'twelve'),
      ),
    );
    expect(find.byKey(homeKey), findsOneWidget);

    await pumpGate(
      tester,
      flags: MutableFeatureFlagsRepository(
        const FeatureFlags(minSupportedBuild: '99'),
      ),
      build: null,
    );
    expect(find.byKey(homeKey), findsOneWidget);
  });

  testWidgets('正在运动时不挡;这张卡结束后出现「请更新」页', (tester) async {
    final session = await pumpGate(
      tester,
      flags: MutableFeatureFlagsRepository(
        const FeatureFlags(minSupportedBuild: '12'),
      ),
      exercising: true,
    );
    expect(find.byKey(homeKey), findsOneWidget);
    expect(find.byType(RequiredUpdatePage), findsNothing);

    session.set(null);
    await settle(tester);
    expect(find.byType(RequiredUpdatePage), findsOneWidget);
    expect(find.byKey(homeKey), findsNothing);
  });

  testWidgets('回到前台时重新拉设置:期间被调高就出现「请更新」页', (tester) async {
    final flags = MutableFeatureFlagsRepository(FeatureFlags.defaults);
    await pumpGate(tester, flags: flags);
    expect(find.byKey(homeKey), findsOneWidget);

    flags.flags = const FeatureFlags(minSupportedBuild: '12');
    // 按真机的顺序退到后台再回来(AppLifecycleListener 只认相邻的状态切换)。
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
    }
    await settle(tester);

    expect(flags.loads, greaterThanOrEqualTo(2));
    expect(find.byType(RequiredUpdatePage), findsOneWidget);
  });

  testWidgets('「请更新」页在日文 / 英文下有对应文案', (tester) async {
    for (final (locale, title) in [
      (const Locale('en'), 'Please update CoFit'),
      (const Locale('ja'), 'CoFit をアップデートしてください'),
    ]) {
      await tester.pumpWidget(
        ProviderScope(
          child: testApp(
            locale: locale,
            home: RequiredUpdatePage(onUpdate: () {}),
          ),
        ),
      );
      await settle(tester);
      expect(find.text(title), findsOneWidget);
    }
  });
}
