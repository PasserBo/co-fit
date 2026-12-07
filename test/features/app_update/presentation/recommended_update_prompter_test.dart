import 'package:cofit/core/flags/feature_flags.dart';
import 'package:cofit/core/flags/feature_flags_provider.dart';
import 'package:cofit/core/navigation/app_shell_index_provider.dart';
import 'package:cofit/features/action/provider/own_action_session_notifier.dart';
import 'package:cofit/features/app_update/domain/app_update_prefs_repository.dart';
import 'package:cofit/features/app_update/presentation/view/recommended_update_prompter.dart';
import 'package:cofit/features/app_update/provider/app_update_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_update_test_support.dart';

void main() {
  const title = '有新版本了';

  Future<ProviderContainer> pumpPrompter(
    WidgetTester tester, {
    FeatureFlags flags = const FeatureFlags(recommendedBuild: '11'),
    int build = 10,
    InMemoryAppUpdatePrefsRepository? prefs,
    FakeOwnActionSession? session,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        // 每次都是新的一套 provider(同一个测试里重新 pump 也不沿用上一次的)。
        key: UniqueKey(),
        overrides: [
          featureFlagsRepositoryProvider.overrideWithValue(
            MutableFeatureFlagsRepository(flags),
          ),
          currentBuildNumberProvider.overrideWith((ref) async => build),
          appUpdatePrefsRepositoryProvider.overrideWithValue(
            prefs ?? InMemoryAppUpdatePrefsRepository(),
          ),
          ownActionSessionProvider.overrideWith(
            () => session ?? FakeOwnActionSession(),
          ),
        ],
        child: testApp(
          home: const RecommendedUpdatePrompter(
            child: Scaffold(body: Text('房间')),
          ),
        ),
      ),
    );
    await settle(tester);
    return ProviderScope.containerOf(tester.element(find.text('房间')));
  }

  testWidgets('低于建议版本:进房间页提示一次,有「去更新」和「以后再说」', (tester) async {
    final prefs = InMemoryAppUpdatePrefsRepository();
    await pumpPrompter(tester, prefs: prefs);

    expect(find.text(title), findsOneWidget);
    expect(find.text('去更新'), findsOneWidget);
    expect(find.text('以后再说'), findsOneWidget);
    // 弹出时就记下,不论选哪个
    expect(await prefs.lastPromptedRecommendedBuild(), 11);

    await tester.tap(find.text('以后再说'));
    await settle(tester);
    expect(find.text(title), findsNothing);
  });

  testWidgets('同一个建议版本提示过 → 不再提示', (tester) async {
    await pumpPrompter(
      tester,
      prefs: InMemoryAppUpdatePrefsRepository(promptedBuild: 11),
    );
    expect(find.text(title), findsNothing);
  });

  testWidgets('建议版本调高 → 再提示一次', (tester) async {
    await pumpPrompter(
      tester,
      flags: const FeatureFlags(recommendedBuild: '12'),
      prefs: InMemoryAppUpdatePrefsRepository(promptedBuild: 11),
    );
    expect(find.text(title), findsOneWidget);
  });

  testWidgets('版本够新 / 低于最低支持版本:都不出现这个提示', (tester) async {
    await pumpPrompter(tester, build: 11);
    expect(find.text(title), findsNothing);

    await pumpPrompter(
      tester,
      flags: const FeatureFlags(
        minSupportedBuild: '11',
        recommendedBuild: '12',
      ),
    );
    expect(find.text(title), findsNothing);
  });

  testWidgets('正在运动时先不提示,运动结束后再提示', (tester) async {
    final session = FakeOwnActionSession(runningSession());
    final prefs = InMemoryAppUpdatePrefsRepository();
    await pumpPrompter(tester, session: session, prefs: prefs);
    expect(find.text(title), findsNothing);
    expect(await prefs.lastPromptedRecommendedBuild(), isNull);

    session.set(null);
    await settle(tester);
    expect(find.text(title), findsOneWidget);
  });

  testWidgets('不在房间 tab 时先不提示,回到房间 tab 再提示', (tester) async {
    final container = await pumpPrompter(tester, flags: FeatureFlags.defaults);
    container.read(appShellIndexProvider.notifier).set(1);
    final repo =
        container.read(featureFlagsRepositoryProvider)
            as MutableFeatureFlagsRepository;
    repo.flags = const FeatureFlags(recommendedBuild: '11');
    container.invalidate(featureFlagsProvider);
    await settle(tester);
    expect(find.text(title), findsNothing);

    container.read(appShellIndexProvider.notifier).set(0);
    await settle(tester);
    expect(find.text(title), findsOneWidget);
  });
}
