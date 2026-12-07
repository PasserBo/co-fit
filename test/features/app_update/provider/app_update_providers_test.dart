import 'package:cofit/core/flags/feature_flags.dart';
import 'package:cofit/core/flags/feature_flags_provider.dart';
import 'package:cofit/core/flags/feature_flags_repository.dart';
import 'package:cofit/features/app_update/domain/app_update_prefs_repository.dart';
import 'package:cofit/features/app_update/domain/app_update_status.dart';
import 'package:cofit/features/app_update/provider/app_update_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ProviderContainer container({
    FeatureFlags flags = FeatureFlags.defaults,
    int? build = 10,
    AppUpdatePrefsRepository? prefs,
  }) {
    final c = ProviderContainer(
      overrides: [
        featureFlagsRepositoryProvider.overrideWithValue(
          InMemoryFeatureFlagsRepository(flags),
        ),
        currentBuildNumberProvider.overrideWith((ref) async => build),
        appUpdatePrefsRepositoryProvider.overrideWithValue(
          prefs ?? InMemoryAppUpdatePrefsRepository(),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> settle(ProviderContainer c) async {
    await c.read(featureFlagsProvider.future);
    await c.read(currentBuildNumberProvider.future);
    await c.read(dismissedNoticeIdsProvider.future);
  }

  test('设置还没拿到时不限制', () {
    final c = container(flags: const FeatureFlags(minSupportedBuild: '99'));
    expect(c.read(appUpdateStatusProvider), AppUpdateStatus.upToDate);
  });

  test('拿到设置后按版本线判断', () async {
    final c = container(
      flags: const FeatureFlags(minSupportedBuild: '12'),
      build: 10,
    );
    c.listen(appUpdateStatusProvider, (_, _) {});
    await settle(c);
    expect(c.read(appUpdateStatusProvider), AppUpdateStatus.required);
  });

  test('建议版本:解析成构建号,填错 → null', () async {
    final ok = container(flags: const FeatureFlags(recommendedBuild: '11'));
    await settle(ok);
    expect(ok.read(recommendedBuildProvider), 11);

    final bad = container(flags: const FeatureFlags(recommendedBuild: 'x'));
    await settle(bad);
    expect(bad.read(recommendedBuildProvider), isNull);
  });

  group('visibleAppNoticeProvider', () {
    const raw = '{"id":"n1","text":{"en":"Hi"}}';

    test('有公告、没关掉过 → 显示', () async {
      final c = container(flags: const FeatureFlags(appNotice: raw));
      c.listen(visibleAppNoticeProvider, (_, _) {});
      await settle(c);
      expect(c.read(visibleAppNoticeProvider)?.id, 'n1');
    });

    test('关掉过这条 → 不显示', () async {
      final c = container(
        flags: const FeatureFlags(appNotice: raw),
        prefs: InMemoryAppUpdatePrefsRepository(dismissed: {'n1'}),
      );
      c.listen(visibleAppNoticeProvider, (_, _) {});
      await settle(c);
      expect(c.read(visibleAppNoticeProvider), isNull);
    });

    test('关掉之后立刻消失,并记到本机', () async {
      final prefs = InMemoryAppUpdatePrefsRepository();
      final c = container(
        flags: const FeatureFlags(appNotice: raw),
        prefs: prefs,
      );
      c.listen(visibleAppNoticeProvider, (_, _) {});
      await settle(c);
      await c.read(dismissedNoticeIdsProvider.notifier).dismiss('n1');
      expect(c.read(visibleAppNoticeProvider), isNull);
      expect(await prefs.dismissedNoticeIds(), {'n1'});
    });

    test('关掉过上一条,新的一条照常显示', () async {
      final c = container(
        flags: const FeatureFlags(appNotice: '{"id":"n2","text":{"en":"New"}}'),
        prefs: InMemoryAppUpdatePrefsRepository(dismissed: {'n1'}),
      );
      c.listen(visibleAppNoticeProvider, (_, _) {});
      await settle(c);
      expect(c.read(visibleAppNoticeProvider)?.id, 'n2');
    });

    test('「关掉过哪些」还没读到时先不显示', () {
      final c = container(flags: const FeatureFlags(appNotice: raw));
      expect(c.read(visibleAppNoticeProvider), isNull);
    });
  });
}
