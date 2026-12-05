import 'package:cofit/core/analytics/analytics_provider.dart';
import 'package:cofit/core/analytics/analytics_tracker.dart';
import 'package:cofit/core/theme/cofit_colors.dart';
import 'package:cofit/features/block/data/in_memory_block_repository.dart';
import 'package:cofit/features/block/presentation/view/blocked_users_page_view.dart';
import 'package:cofit/features/block/provider/block_providers.dart';
import 'package:cofit/features/room/provider/member_nickname_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// IdleAvatarFigure 有常驻呼吸动画,pumpAndSettle 永远不会稳定 → 定量 pump。
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

/// 记下上报的统计事件。
class _RecordingTracker implements AnalyticsTracker {
  final List<List<Object>> events = [];

  @override
  Future<void> log(String name, [Map<String, Object> params = const {}]) async {
    events.add([name, params]);
  }
}

void main() {
  late InMemoryBlockRepository blocks;
  late _RecordingTracker tracker;

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          blockRepositoryProvider.overrideWithValue(blocks),
          blockUserIdProvider.overrideWith((ref) => 'zhou'),
          analyticsTrackerProvider.overrideWithValue(tracker),
          memberNicknameProvider(
            'lin',
          ).overrideWith((ref) => Stream.value('小林')),
          // 读不到资料 = 对方已注销
          memberNicknameProvider(
            'gone',
          ).overrideWith((ref) => Stream.value(null)),
        ],
        child: MaterialApp(
          theme: ThemeData(
            brightness: Brightness.dark,
          ).copyWith(extensions: [CoFitColors.dark]),
          home: const BlockedUsersPageView(userId: 'zhou'),
        ),
      ),
    );
    await _settle(tester);
  }

  setUp(() {
    blocks = InMemoryBlockRepository();
    tracker = _RecordingTracker();
  });

  testWidgets('名单为空:一句说明', (tester) async {
    await pumpPage(tester);

    expect(find.text('已屏蔽的用户'), findsOneWidget);
    expect(find.textContaining('这里还没有人'), findsOneWidget);
    expect(find.text('解除屏蔽'), findsNothing);
  });

  testWidgets('每行是对方现在的昵称;已注销的账号也列出来', (tester) async {
    await blocks.block(userId: 'zhou', blockedUserId: 'lin');
    await blocks.block(userId: 'zhou', blockedUserId: 'gone');
    await pumpPage(tester);

    expect(find.text('小林'), findsOneWidget);
    expect(find.text('已注销的用户'), findsOneWidget);
    expect(find.text('解除屏蔽'), findsNWidgets(2));
  });

  testWidgets('解除不需要确认,那一行立刻消失', (tester) async {
    await blocks.block(userId: 'zhou', blockedUserId: 'lin');
    await pumpPage(tester);

    await tester.tap(find.text('解除屏蔽'));
    await _settle(tester);

    expect(blocks.of('zhou'), isEmpty);
    expect(find.text('小林'), findsNothing);
    expect(tracker.events.single, [
      'user_unblocked',
      {'source': 'blocked_list'},
    ]);
    expect(find.textContaining('这里还没有人'), findsOneWidget);
  });

  testWidgets('已注销的账号也能解除', (tester) async {
    await blocks.block(userId: 'zhou', blockedUserId: 'gone');
    await pumpPage(tester);

    await tester.tap(find.text('解除屏蔽'));
    await _settle(tester);

    expect(blocks.of('zhou'), isEmpty);
  });

  testWidgets('解除失败:那一行还在,并提示', (tester) async {
    await blocks.block(userId: 'zhou', blockedUserId: 'lin');
    await pumpPage(tester);
    blocks.failWrites = true;

    await tester.tap(find.text('解除屏蔽'));
    await _settle(tester);

    expect(find.text('小林'), findsOneWidget);
    expect(find.text('解除失败,请重试'), findsOneWidget);
    expect(tracker.events, isEmpty);
  });
}
