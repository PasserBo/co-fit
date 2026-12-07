import 'package:cofit/core/flags/feature_flags.dart';
import 'package:cofit/core/flags/feature_flags_provider.dart';
import 'package:cofit/features/app_update/domain/app_update_prefs_repository.dart';
import 'package:cofit/features/app_update/presentation/view/app_notice_banner_view.dart';
import 'package:cofit/features/app_update/presentation/widget/app_notice_bar.dart';
import 'package:cofit/features/app_update/provider/app_update_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_update_test_support.dart';

/// 和房间页一样的接法:有正文才放公告条。
class _NoticeSlot extends ConsumerWidget {
  const _NoticeSlot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = ref.watch(visibleAppNoticeProvider);
    final text = appNoticeTextFor(context, notice);
    return Scaffold(
      body: Column(
        children: [
          if (notice != null && text != null)
            AppNoticeBannerView(notice: notice, text: text),
          const Text('房间'),
        ],
      ),
    );
  }
}

void main() {
  const both =
      '{"id":"n1","text":{"en":"Sync is delayed","zh-Hans":"实时同步出了点问题,我们正在修复"},'
      '"url":"https://example.com/status"}';

  Future<void> pumpSlot(
    WidgetTester tester, {
    required String notice,
    Locale locale = const Locale('zh'),
    InMemoryAppUpdatePrefsRepository? prefs,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        // 每次都是新的一套 provider(同一个测试里重新 pump 也不沿用上一次的)。
        key: UniqueKey(),
        overrides: [
          featureFlagsRepositoryProvider.overrideWithValue(
            MutableFeatureFlagsRepository(FeatureFlags(appNotice: notice)),
          ),
          appUpdatePrefsRepositoryProvider.overrideWithValue(
            prefs ?? InMemoryAppUpdatePrefsRepository(),
          ),
        ],
        child: testApp(locale: locale, home: const _NoticeSlot()),
      ),
    );
    await settle(tester);
  }

  testWidgets('按界面语言显示公告', (tester) async {
    await pumpSlot(tester, notice: both);
    expect(find.text('实时同步出了点问题,我们正在修复'), findsOneWidget);
    expect(find.text('查看详情'), findsOneWidget);
  });

  testWidgets('没有这种语言 → 英文', (tester) async {
    await pumpSlot(tester, notice: both, locale: const Locale('ja'));
    expect(find.text('Sync is delayed'), findsOneWidget);
  });

  testWidgets('这种语言和英文都没有 → 不显示', (tester) async {
    await pumpSlot(
      tester,
      notice: '{"id":"n1","text":{"zh-Hans":"只有中文"}}',
      locale: const Locale('ja'),
    );
    expect(find.byType(AppNoticeBar), findsNothing);
  });

  testWidgets('关掉之后消失,并记到本机', (tester) async {
    final prefs = InMemoryAppUpdatePrefsRepository();
    await pumpSlot(tester, notice: both, prefs: prefs);
    await tester.tap(find.byKey(const ValueKey('app_notice_dismiss')));
    await settle(tester);
    expect(find.byType(AppNoticeBar), findsNothing);
    expect(await prefs.dismissedNoticeIds(), {'n1'});
  });

  testWidgets('关掉过的这一条:重新打开也不出现;换了一条新的又出现', (tester) async {
    await pumpSlot(
      tester,
      notice: both,
      prefs: InMemoryAppUpdatePrefsRepository(dismissed: {'n1'}),
    );
    expect(find.byType(AppNoticeBar), findsNothing);

    await pumpSlot(
      tester,
      notice: '{"id":"n2","text":{"zh-Hans":"新的一条"}}',
      prefs: InMemoryAppUpdatePrefsRepository(dismissed: {'n1'}),
    );
    expect(find.text('新的一条'), findsOneWidget);
  });

  testWidgets('没有链接 → 不显示「查看详情」', (tester) async {
    await pumpSlot(tester, notice: '{"id":"n3","text":{"zh-Hans":"维护通知"}}');
    expect(find.text('维护通知'), findsOneWidget);
    expect(find.byKey(const ValueKey('app_notice_details')), findsNothing);
  });

  testWidgets('小屏 + 大字:长公告不溢出', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 568),
          textScaler: TextScaler.linear(1.3),
        ),
        child: testApp(
          locale: const Locale('ja'),
          home: Scaffold(
            body: AppNoticeBar(
              text: 'リアルタイム同期に問題が発生しています。現在修正中です。ご不便をおかけして申し訳ありません。' * 2,
              onDetails: () {},
              onDismiss: () {},
            ),
          ),
        ),
      ),
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}
