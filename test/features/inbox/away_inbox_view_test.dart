import 'dart:async';

import 'package:cofit/core/analytics/analytics_events.dart';
import 'package:cofit/core/analytics/analytics_provider.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/auth/provider/auth_state_provider.dart';
import 'package:cofit/features/block/provider/block_providers.dart';
import 'package:cofit/features/home_sheet/domain/entity/home_sheet_layout.dart';
import 'package:cofit/features/home_sheet/presentation/module/home_sheet_module.dart';
import 'package:cofit/features/inbox/domain/entity/inbox_item.dart';
import 'package:cofit/features/inbox/domain/inbox_repository.dart';
import 'package:cofit/features/inbox/presentation/view/away_inbox_module_view.dart';
import 'package:cofit/features/inbox/presentation/widget/away_inbox_summary.dart';
import 'package:cofit/features/inbox/provider/inbox_providers.dart';
import 'package:cofit/features/room/provider/member_nickname_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/analytics/recording_analytics_tracker.dart';

final _now = DateTime(2026, 12, 10, 12);

InboxItem _cheer(String from, {String session = 's1', String emoji = 'fire'}) =>
    InboxItem(
      id: 'cheer_${from}_$session',
      type: InboxItemTypes.cheer,
      fromUid: from,
      roomId: 'r1',
      sessionId: session,
      emoji: emoji,
      createdAt: _now.subtract(const Duration(minutes: 3)),
    );

InboxItem _follow(String from, {String? card = '深蹲'}) => InboxItem(
  id: 'follow_${from}_s9',
  type: InboxItemTypes.follow,
  fromUid: from,
  roomId: 'r1',
  sessionId: 's9',
  cardName: card,
  createdAt: _now.subtract(const Duration(minutes: 1)),
);

/// 像 Firestore:删掉之后监听马上收到新的列表。
class _Repo implements InboxRepository {
  _Repo(this.items);

  List<InboxItem> items;
  final controller = StreamController<List<InboxItem>>.broadcast();
  final deleted = <String>[];

  @override
  Stream<List<InboxItem>> watch({required String userId}) async* {
    yield items;
    yield* controller.stream;
  }

  @override
  Future<void> send({required String toUid, required InboxItem item}) async {}

  @override
  Future<void> delete({
    required String userId,
    required Iterable<String> itemIds,
  }) async {
    deleted.addAll(itemIds);
    items = [
      for (final item in items)
        if (!itemIds.contains(item.id)) item,
    ];
    controller.add(items);
  }
}

const _names = {'zhou': '小周', 'chen': '小陈', 'wang': '小王'};
var _tracker = RecordingAnalyticsTracker();

Future<(ProviderContainer, _Repo)> _pumpModule(
  WidgetTester tester,
  List<InboxItem> items, {
  Set<String>? blocked = const {},
}) async {
  final repo = _Repo(items);
  _tracker = RecordingAnalyticsTracker();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        analyticsTrackerProvider.overrideWithValue(_tracker),
        currentUserIdProvider.overrideWithValue('me'),
        inboxRepositoryProvider.overrideWithValue(repo),
        inboxClockProvider.overrideWithValue(() => _now),
        blockedUserIdsProvider.overrideWith((ref) => blocked),
        memberNicknameProvider.overrideWith(
          (ref, uid) => Stream.value(_names[uid]),
        ),
      ],
      child: MaterialApp(
        theme: CoFitTheme.dark,
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: AwayInboxModuleView(),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return (
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp))),
    repo,
  );
}

String _line(WidgetTester tester, int i) =>
    tester.widget<Text>(find.byKey(ValueKey('away_inbox_line_$i'))).data!;

void main() {
  group('AwayInboxSummary(纯展示)', () {
    testWidgets('标题、几句话、还有几条、知道了', (tester) async {
      var dismissed = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: CoFitTheme.dark,
          home: Scaffold(
            body: AwayInboxSummary(
              lines: const ['小周 给你加油 🔥', '小陈 跟你一起做了「深蹲」'],
              moreCount: 4,
              onDismiss: () => dismissed++,
            ),
          ),
        ),
      );

      expect(find.text('你不在时'), findsOneWidget);
      expect(find.text('小周 给你加油 🔥'), findsOneWidget);
      expect(find.text('还有 4 条'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('away_inbox_dismiss')));
      expect(dismissed, 1);
    });

    testWidgets('没有更多时不写「还有」;小屏 + 大字号不溢出', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: CoFitTheme.dark,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 568),
              textScaler: TextScaler.linear(1.3),
            ),
            child: Scaffold(
              body: AwayInboxSummary(
                lines: const ['一个名字特别特别特别长的朋友 跟你一起做了「一张名字也特别特别长的自建卡片」'],
                moreCount: 0,
                onDismiss: () {},
              ),
            ),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('away_inbox_more')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('今日面板「你不在时」模块', () {
    testWidgets('没有记录:不出现,模块状态为 empty', (tester) async {
      final (container, _) = await _pumpModule(tester, const []);

      expect(find.byKey(const ValueKey('home_sheet_away_inbox')), findsNothing);
      final spec = homeSheetModuleRegistry[HomeSheetModuleIds.awayInbox]!;
      expect(container.read(spec.status), HomeSheetModuleStatus.empty);
    });

    testWidgets('写着谁给我加了油、谁跟我一起做了哪张卡', (tester) async {
      final (container, _) = await _pumpModule(tester, [
        _follow('chen'),
        _cheer('zhou'),
      ]);

      expect(_line(tester, 0), '小陈 跟你一起做了「深蹲」');
      expect(_line(tester, 1), '小周 给你加油 🔥');
      expect(find.byKey(const ValueKey('away_inbox_more')), findsNothing);
      final spec = homeSheetModuleRegistry[HomeSheetModuleIds.awayInbox]!;
      expect(container.read(spec.status), HomeSheetModuleStatus.content);
    });

    testWidgets('读不到名字(已注销)写成「有人」;没有卡名的跟做', (tester) async {
      await _pumpModule(tester, [
        _follow('ghost', card: null),
        _cheer('ghost', emoji: 'unknown-key'),
      ]);

      expect(_line(tester, 0), '有人 跟你一起做了一张');
      // 不认识的表情键显示成第一个表情
      expect(_line(tester, 1), '有人 给你加油 👏');
    });

    testWidgets('很多条:只列最近 3 条,其余合成一句', (tester) async {
      await _pumpModule(tester, [
        for (var i = 0; i < 9; i++) _cheer('zhou', session: 's$i'),
      ]);

      expect(find.byKey(const ValueKey('away_inbox_line_2')), findsOneWidget);
      expect(find.byKey(const ValueKey('away_inbox_line_3')), findsNothing);
      expect(find.text('还有 6 条'), findsOneWidget);
    });

    testWidgets('被我屏蔽的人的不出现;只剩他的时整块不出现', (tester) async {
      await _pumpModule(
        tester,
        [_cheer('chen'), _cheer('zhou')],
        blocked: {'chen'},
      );
      expect(_line(tester, 0), '小周 给你加油 🔥');
      expect(find.byKey(const ValueKey('away_inbox_line_1')), findsNothing);

      await _pumpModule(tester, [_cheer('chen')], blocked: {'chen'});
      expect(find.byKey(const ValueKey('home_sheet_away_inbox')), findsNothing);
    });

    testWidgets('屏蔽名单还没读到:不出现', (tester) async {
      await _pumpModule(tester, [_cheer('zhou')], blocked: null);
      expect(find.byKey(const ValueKey('home_sheet_away_inbox')), findsNothing);
    });

    testWidgets('知道了:这一块消失,显示着的记录都删掉,并记一次埋点', (tester) async {
      final (_, repo) = await _pumpModule(tester, [
        _follow('chen'),
        _cheer('zhou'),
      ]);

      await tester.tap(find.byKey(const ValueKey('away_inbox_dismiss')));
      await tester.pump();
      await tester.pump();

      expect(repo.deleted, ['follow_chen_s9', 'cheer_zhou_s1']);
      expect(find.byKey(const ValueKey('home_sheet_away_inbox')), findsNothing);
      expect(_tracker.paramsOf(AnalyticsEvents.awayInboxDismissed).single, {
        AnalyticsEvents.pCount: 2,
      });
    });

    testWidgets('埋点里的条数封顶 9', (tester) async {
      await _pumpModule(tester, [
        for (var i = 0; i < 14; i++) _cheer('zhou', session: 's$i'),
      ]);
      await tester.tap(find.byKey(const ValueKey('away_inbox_dismiss')));
      await tester.pump();

      expect(
        _tracker
            .paramsOf(AnalyticsEvents.awayInboxDismissed)
            .single[AnalyticsEvents.pCount],
        9,
      );
    });
  });

  test('默认布局里「你不在时」紧跟在「刚才这张」后面,排在今日进度前面', () {
    final modules = HomeSheetLayout.defaults.modules;
    expect(
      modules.indexOf(HomeSheetModuleIds.awayInbox),
      modules.indexOf(HomeSheetModuleIds.lastSessionMemo) + 1,
    );
    expect(
      modules.indexOf(HomeSheetModuleIds.awayInbox),
      lessThan(modules.indexOf(HomeSheetModuleIds.dailyProgress)),
    );
  });
}
