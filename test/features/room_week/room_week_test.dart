import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/block/provider/block_providers.dart';
import 'package:cofit/features/room_week/domain/entity/room_week.dart';
import 'package:cofit/features/room_week/domain/room_week_view.dart';
import 'package:cofit/features/room_week/presentation/view/room_week_garland_view.dart';
import 'package:cofit/features/room_week/presentation/view/room_week_sheet_view.dart';
import 'package:cofit/features/room_week/presentation/widget/week_garland.dart';
import 'package:cofit/features/room_week/provider/room_week_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 9, 12);

List<WeekBulb> _bulbs(int n, {String uid = 'lin', String color = 'coral'}) => [
  for (var i = 0; i < n; i++) WeekBulb(userId: uid, colorKey: color),
];

RoomWeek _week({
  DateTime? start,
  List<WeekBulb>? bulbs,
  int? bulbCount,
  List<int> targets = const [4, 10, 18],
  int litSegments = 0,
  int goldWeeks = 0,
}) {
  final weekStart = start ?? DateTime(2026, 12, 7);
  final list = bulbs ?? const <WeekBulb>[];
  return RoomWeek(
    weekStart: weekStart,
    endsAt: weekStart.add(const Duration(days: 7)),
    bulbs: list,
    bulbCount: bulbCount ?? list.length,
    contributorIds: {for (final bulb in list) bulb.userId},
    targets: targets,
    rewards: const [10, 20, 30],
    litSegments: litSegments,
    goldWeeks: goldWeeks,
  );
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  List<RoomWeek> weeks = const [],
  Set<String>? blocked = const {},
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        roomRecentWeeksProvider(
          'r1',
        ).overrideWith((ref) => Stream.value(weeks)),
        roomWeekClockProvider.overrideWithValue(() => _now),
        blockedUserIdsProvider.overrideWithValue(blocked),
      ],
      child: MaterialApp(
        theme: CoFitTheme.dark,
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
            disableAnimations: true,
          ),
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  group('RoomWeek.fromMap', () {
    test('读出服务端写的一周', () {
      final week = RoomWeek.fromMap({
        'weekStart': '2026-12-07',
        'endsAtMs': DateTime(2026, 12, 14).millisecondsSinceEpoch,
        'bulbs': [
          {'u': 'lin', 'c': 'coral', 'at': 1, 's': 's1'},
          {'u': 'mei', 'c': 'sky', 'at': 2, 's': 's2'},
          'junk',
        ],
        'bulbCount': 2,
        'contributors': {'lin': 1, 'mei': 1},
        'targets': [4, 10, 18],
        'rewards': [10, 20, 30],
        'litSegments': 1,
        'goldWeeks': 3,
      })!;
      expect(week.weekStart, DateTime(2026, 12, 7));
      expect(week.weekEnd, DateTime(2026, 12, 13));
      expect(week.bulbs, const [
        WeekBulb(userId: 'lin', colorKey: 'coral'),
        WeekBulb(userId: 'mei', colorKey: 'sky'),
      ]);
      expect(week.contributorIds, {'lin', 'mei'});
      expect(week.targets, [4, 10, 18]);
      expect(week.litSegments, 1);
      expect(week.goldWeeks, 3);
      expect(week.allLit, isFalse);
    });

    test('没有文档、缺起止时间 → null;其余坏字段按空', () {
      expect(RoomWeek.fromMap(null), isNull);
      expect(RoomWeek.fromMap({'weekStart': 'soon', 'endsAtMs': 1}), isNull);
      expect(RoomWeek.fromMap({'weekStart': '2026-12-07'}), isNull);
      final week = RoomWeek.fromMap({
        'weekStart': '2026-12-07',
        'endsAtMs': 1000,
        'bulbs': 'x',
        'targets': [4],
        'rewards': 'x',
        'litSegments': 9,
      })!;
      expect(week.bulbs, isEmpty);
      expect(week.rewards, [0]);
      expect(week.litSegments, 1);
    });
  });

  group('splitRoomWeeks', () {
    test('分出这一周、紧挨着的上一周、得过贴纸的周', () {
      final current = _week(bulbs: _bulbs(1));
      final last = _week(start: DateTime(2026, 11, 30), litSegments: 3);
      final older = _week(start: DateTime(2026, 11, 16), litSegments: 1);
      final dud = _week(start: DateTime(2026, 11, 9));
      final split = splitRoomWeeks([current, last, older, dud], _now);
      expect(split.current, same(current));
      expect(split.last, same(last));
      expect(split.album, [last, older]);
    });

    test('这周还没人点灯:没有这一周;上一周隔了一周以上不算「上周」', () {
      final older = _week(start: DateTime(2026, 11, 16), litSegments: 1);
      final split = splitRoomWeeks([older], _now);
      expect(split.current, isNull);
      expect(split.last, isNull);
      expect(split.album, [older]);
    });
  });

  group('garlandOf', () {
    test('还没有这一周:几个空灯泡', () {
      final view = garlandOf(null);
      expect(view.slots, garlandFallbackSlots);
      expect(view.litColorKeys, isEmpty);
      expect(view.segmentCount, 0);
    });

    test('第 1 段:画 4 个,亮了的是点灯人的颜色', () {
      final view = garlandOf(_week(bulbs: _bulbs(3)));
      expect(view.slots, 4);
      expect(view.litColorKeys, ['coral', 'coral', 'coral']);
      expect(view.remaining, 1);
      expect(view.litSegments, 0);
    });

    test('第 1 段亮了之后只画第 2 段要凑的那 6 个', () {
      final view = garlandOf(_week(bulbs: _bulbs(6), litSegments: 1));
      expect(view.slots, 6);
      expect(view.litColorKeys.length, 2);
      expect(view.remaining, 4);
    });

    test('被我屏蔽的人点的灯照样算,不显示颜色', () {
      final view = garlandOf(
        _week(
          bulbs: [
            ..._bulbs(1),
            ..._bulbs(1, uid: 'zhou', color: 'sky'),
          ],
        ),
        blockedIds: {'zhou'},
      );
      expect(view.litColorKeys, ['coral', null]);
    });

    test('全部点亮:最后一段整排亮着', () {
      final view = garlandOf(_week(bulbs: _bulbs(20), litSegments: 3));
      expect(view.allLit, isTrue);
      expect(view.slots, 8);
      expect(view.litColorKeys.length, 8);
      expect(view.remaining, 0);
    });

    test('一段要的灯泡太多:按比例缩到一行画得下', () {
      final view = garlandOf(
        _week(bulbs: _bulbs(12), targets: const [48, 120, 216]),
      );
      expect(view.slots, garlandMaxSlots);
      expect(view.litColorKeys.length, 4);
      expect(view.remaining, 36);
    });

    test('明细比总数少:缺的灯泡亮着但没有颜色', () {
      final view = garlandOf(_week(bulbs: _bulbs(1), bulbCount: 3));
      expect(view.litColorKeys, [null, null, 'coral']);
    });
  });

  test('明信片上的灯:那一周点亮的都亮着,最多一行', () {
    final view = postcardGarlandOf(_week(bulbs: _bulbs(30), litSegments: 3));
    expect(view.slots, garlandMaxSlots);
    expect(view.litColorKeys.length, garlandMaxSlots);
  });

  group('WeekGarland', () {
    testWidgets('末端的小点 = 一共几段;读屏念得出来;能点', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        WeekGarland(
          view: garlandOf(_week(bulbs: _bulbs(5), litSegments: 1)),
          semanticLabel: '本周灯串',
          onTap: () => taps++,
        ),
      );
      for (var i = 0; i < 3; i++) {
        expect(find.byKey(ValueKey('garland_pip_$i')), findsOneWidget);
      }
      expect(find.bySemanticsLabel('本周灯串'), findsOneWidget);
      await tester.tap(find.byType(WeekGarland));
      expect(taps, 1);
    });
  });

  group('RoomWeekGarlandView', () {
    testWidgets('还没人点灯:也挂着一串空灯泡', (tester) async {
      await _pump(
        tester,
        const RoomWeekGarlandView(roomId: 'r1', roomName: '早起组'),
      );
      expect(find.byKey(const ValueKey('room_week_garland')), findsOneWidget);
      expect(find.bySemanticsLabel('本周灯串:还没有人点灯'), findsOneWidget);
    });

    testWidgets('点一下打开说明面板', (tester) async {
      await _pump(
        tester,
        const RoomWeekGarlandView(roomId: 'r1', roomName: '早起组'),
        weeks: [_week(bulbs: _bulbs(3))],
      );
      expect(find.bySemanticsLabel('本周灯串:已点亮 3 盏,到下一段还差 1 盏'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('room_week_garland')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('week_sheet_progress')), findsOneWidget);
      expect(find.text('已点亮 3 盏,到下一段还差 1 盏'), findsOneWidget);
    });
  });

  group('RoomWeekSheetView', () {
    testWidgets('这一周:三段各要几盏、各给多少汗滴', (tester) async {
      await _pump(
        tester,
        const RoomWeekSheetView(roomId: 'r1', roomName: '早起组'),
        weeks: [_week(bulbs: _bulbs(5), litSegments: 1)],
      );
      expect(find.text('第 1 段 · 4 盏'), findsOneWidget);
      expect(find.text('第 3 段 · 18 盏'), findsOneWidget);
      expect(find.text('各 +30 汗滴'), findsOneWidget);
      expect(find.byKey(const ValueKey('week_postcard')), findsNothing);
    });

    testWidgets('这周还没人点灯:说怎么点第一盏;没有分段', (tester) async {
      await _pump(
        tester,
        const RoomWeekSheetView(roomId: 'r1', roomName: '早起组'),
      );
      expect(find.text('这周还没有人点灯。完成一张卡,点亮第一盏。'), findsOneWidget);
      expect(find.byKey(const ValueKey('week_sheet_segment_0')), findsNothing);
    });

    testWidgets('上周亮过:有明信片、贴纸、累计的周数', (tester) async {
      await _pump(
        tester,
        const RoomWeekSheetView(roomId: 'r1', roomName: '早起组'),
        weeks: [
          _week(
            start: DateTime(2026, 11, 30),
            bulbs: _bulbs(20),
            litSegments: 3,
            goldWeeks: 2,
          ),
        ],
      );
      expect(find.byKey(const ValueKey('week_postcard')), findsOneWidget);
      expect(find.text('一起点亮了 20 盏,亮到第 3 段'), findsOneWidget);
      expect(find.byKey(const ValueKey('week_postcard_share')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('week_sheet_gold_weeks')),
        findsOneWidget,
      );
      expect(find.text('全部点亮过 2 周'), findsOneWidget);
    });

    testWidgets('上周没亮到第 1 段:没有明信片', (tester) async {
      await _pump(
        tester,
        const RoomWeekSheetView(roomId: 'r1', roomName: '早起组'),
        weeks: [_week(start: DateTime(2026, 11, 30), bulbs: _bulbs(2))],
      );
      expect(find.byKey(const ValueKey('week_postcard')), findsNothing);
    });

    testWidgets('小屏大字不溢出', (tester) async {
      await _pump(
        tester,
        const RoomWeekSheetView(roomId: 'r1', roomName: '早起组'),
        weeks: [
          _week(bulbs: _bulbs(5), litSegments: 1),
          _week(
            start: DateTime(2026, 11, 30),
            bulbs: _bulbs(20),
            litSegments: 3,
            goldWeeks: 1,
          ),
        ],
        size: const Size(375, 667),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
