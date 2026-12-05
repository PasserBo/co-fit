import 'package:cofit/core/analytics/analytics_provider.dart';
import 'package:cofit/core/analytics/analytics_tracker.dart';
import 'package:cofit/core/theme/cofit_colors.dart';
import 'package:cofit/features/block/data/in_memory_block_repository.dart';
import 'package:cofit/features/block/provider/block_providers.dart';
import 'package:cofit/features/block/usecase/block_user_usecase.dart';
import 'package:cofit/features/room/data/firebase_report_repository.dart';
import 'package:cofit/features/room/domain/entity/room_info_entity.dart';
import 'package:cofit/features/room/domain/entity/room_presence_member.dart';
import 'package:cofit/features/room/presentation/join_room_provider.dart';
import 'package:cofit/features/room/presentation/room_browser_provider.dart';
import 'package:cofit/features/room/presentation/view/report_sheet_view.dart';
import 'package:cofit/features/room/presentation/view/room_members_sheet_view.dart';
import 'package:cofit/features/room/provider/member_nickname_provider.dart';
import 'package:cofit/features/room/provider/room_info_provider.dart';
import 'package:cofit/features/room/usecase/submit_report_usecase.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _roomId = 'room-1';

final _room = RoomInfoEntity.fromMap({
  'roomId': _roomId,
  'name': '晨练小队',
  'ownerId': 'owner',
  'members': {
    'owner': {'role': 'owner'},
    'alice': {'role': 'member'},
    'bob': {'role': 'member'},
  },
});

const _presence = [
  RoomPresenceMember(clientId: 'c1', userId: 'owner', nickname: '队长'),
  RoomPresenceMember(clientId: 'c2', userId: 'alice', nickname: '小爱'),
];

/// 记下提交的举报;[fail] 为 true 时提交抛出。
class _FakeReportRepository implements FirebaseReportRepository {
  final List<Map<String, String?>> submitted = [];
  bool fail = false;

  @override
  Future<void> submit({
    required String reporterId,
    required String roomId,
    String? targetUserId,
    required String reason,
  }) async {
    if (fail) {
      throw StateError('report failed');
    }
    submitted.add({
      'reporterId': reporterId,
      'roomId': roomId,
      'targetUserId': targetUserId,
      'reason': reason,
    });
  }
}

/// 记下上报的统计事件。
class _RecordingTracker implements AnalyticsTracker {
  final List<List<Object>> events = [];

  @override
  Future<void> log(String name, [Map<String, Object> params = const {}]) async {
    events.add([name, params]);
  }
}

late InMemoryBlockRepository _blocks;
late _RecordingTracker _tracker;
late _FakeReportRepository _reports;
late List<String> _removed;
var _failRemoval = false;

/// IdleAvatarFigure 有常驻呼吸动画,pumpAndSettle 永远不会稳定 → 定量 pump。
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required String viewerId,
}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        roomInfoProvider(_roomId).overrideWith((ref) => Stream.value(_room)),
        roomPresenceByIdProvider(_roomId).overrideWithValue(_presence),
        // 离线成员 bob 的昵称走 profile
        memberNicknameProvider('bob').overrideWith((ref) => Stream.value('鲍勃')),
        blockRepositoryProvider.overrideWithValue(_blocks),
        blockUserIdProvider.overrideWith((ref) => viewerId),
        firebaseReportRepositoryProvider.overrideWithValue(_reports),
        analyticsTrackerProvider.overrideWithValue(_tracker),
        blockUserUsecaseProvider.overrideWith(
          (ref) => BlockUserUsecase(
            ref.watch(blockRepositoryProvider),
            submitReport:
                ({
                  required reporterId,
                  required roomId,
                  required targetUserId,
                  required reason,
                }) => SubmitReportUsecase(_reports).execute(
                  reporterId: reporterId,
                  roomId: roomId,
                  targetUserId: targetUserId,
                  reason: reason,
                ),
            removeMember:
                ({
                  required roomId,
                  required ownerId,
                  required memberUserId,
                }) async {
                  if (_failRemoval) {
                    throw StateError('removal failed');
                  }
                  _removed.add(memberUserId);
                },
          ),
        ),
      ],
      child: MaterialApp(
        theme: ThemeData(
          brightness: Brightness.dark,
        ).copyWith(extensions: [CoFitColors.dark]),
        home: Scaffold(body: child),
      ),
    ),
  );
}

Future<void> _pumpMembers(
  WidgetTester tester, {
  required String viewerId,
}) async {
  await _pump(
    tester,
    RoomMembersSheetView(roomId: _roomId, viewerId: viewerId),
    viewerId: viewerId,
  );
  await _settle(tester);
}

/// 确认面板里的「屏蔽」按钮(操作面板关掉之后,界面上只剩这一个)。
Finder get _confirmBlockButton => find.widgetWithText(FilledButton, '屏蔽');

void main() {
  setUp(() {
    _blocks = InMemoryBlockRepository();
    _reports = _FakeReportRepository();
    _tracker = _RecordingTracker();
    _removed = [];
    _failRemoval = false;
  });

  group('RoomMembersSheetView', () {
    testWidgets('显示全部成员、在线状态;没有被屏蔽的人时没有折叠行', (tester) async {
      await _pumpMembers(tester, viewerId: 'owner');

      expect(find.text('3 名成员 · 2 人在线'), findsOneWidget);
      expect(find.text('队长(我)'), findsOneWidget);
      expect(find.text('小爱'), findsOneWidget);
      expect(find.text('鲍勃'), findsOneWidget); // profile 昵称
      expect(find.text('房主'), findsOneWidget);
      expect(find.text('在线'), findsNWidgets(2));
      expect(find.text('离线'), findsOneWidget);
      expect(find.textContaining('已屏蔽的用户'), findsNothing);
    });

    testWidgets('房主点别人的行:屏蔽、举报、移出房间', (tester) async {
      await _pumpMembers(tester, viewerId: 'owner');

      await tester.tap(find.text('小爱'));
      await _settle(tester);

      expect(find.text('屏蔽'), findsOneWidget);
      expect(find.text('举报'), findsOneWidget);
      expect(find.text('移出房间'), findsOneWidget);
    });

    testWidgets('普通成员点别人的行:有屏蔽和举报,没有移出', (tester) async {
      await _pumpMembers(tester, viewerId: 'alice');

      await tester.tap(find.text('鲍勃'));
      await _settle(tester);

      expect(find.text('屏蔽'), findsOneWidget);
      expect(find.text('举报'), findsOneWidget);
      expect(find.text('移出房间'), findsNothing);
    });

    testWidgets('自己那一行点了没有操作', (tester) async {
      await _pumpMembers(tester, viewerId: 'alice');

      await tester.tap(find.text('小爱(我)'));
      await _settle(tester);

      expect(find.text('屏蔽'), findsNothing);
    });

    testWidgets('移出房间 → 二次确认', (tester) async {
      await _pumpMembers(tester, viewerId: 'owner');

      await tester.tap(find.text('小爱'));
      await _settle(tester);
      await tester.tap(find.text('移出房间'));
      await _settle(tester);

      expect(find.text('移出「小爱」?'), findsOneWidget);
      await tester.tap(find.text('取消'));
      await _settle(tester);
      expect(find.text('移出「小爱」?'), findsNothing);
    });

    testWidgets('被屏蔽的成员不在列表和人数里,末尾有一行说明人数', (tester) async {
      await _blocks.block(userId: 'alice', blockedUserId: 'owner');
      await _pumpMembers(tester, viewerId: 'alice');

      expect(find.text('2 名成员 · 1 人在线'), findsOneWidget);
      expect(find.text('队长'), findsNothing);
      expect(find.text('鲍勃'), findsOneWidget);
      expect(find.text('1 位已屏蔽的用户'), findsOneWidget);
    });

    testWidgets('屏蔽名单读到之前不显示别人', (tester) async {
      await _pump(
        tester,
        const RoomMembersSheetView(roomId: _roomId, viewerId: 'alice'),
        viewerId: 'alice',
      );
      // 第一帧:名单的流还没给出第一个值 → 别人一个都不显示
      expect(find.text('队长'), findsNothing);
      expect(find.text('鲍勃'), findsNothing);
      await _settle(tester);
      expect(find.text('队长'), findsOneWidget);
    });
  });

  group('屏蔽确认', () {
    testWidgets('普通成员屏蔽别人:说明后果,没有「同时移出」,确认后那一行消失', (tester) async {
      await _pumpMembers(tester, viewerId: 'alice');

      await tester.tap(find.text('鲍勃'));
      await _settle(tester);
      await tester.tap(find.text('屏蔽'));
      await _settle(tester);

      expect(find.text('屏蔽「鲍勃」?'), findsOneWidget);
      expect(find.textContaining('对方不会被告知'), findsOneWidget);
      expect(find.textContaining('仍可能在你们共同的房间里看到你'), findsOneWidget);
      expect(find.text('同时举报'), findsOneWidget);
      expect(find.text('同时移出本房间'), findsNothing);
      expect(find.textContaining('这是对方的房间'), findsNothing);

      await tester.tap(_confirmBlockButton);
      await _settle(tester);

      expect([for (final u in _blocks.of('alice')) u.userId], ['bob']);
      expect(_blocks.of('alice').single.roomId, _roomId);
      expect(find.text('鲍勃'), findsNothing);
      expect(find.text('已屏蔽「鲍勃」'), findsOneWidget);
      expect(find.text('1 位已屏蔽的用户'), findsOneWidget);
      expect(_reports.submitted, isEmpty);
      expect(_removed, isEmpty);
      expect(_tracker.events.single, [
        'user_blocked',
        {
          'source': 'members_sheet',
          'also_reported': 0,
          'also_removed': 0,
          'target_is_owner': 0,
        },
      ]);
    });

    testWidgets('取消:什么都不变', (tester) async {
      await _pumpMembers(tester, viewerId: 'alice');

      await tester.tap(find.text('鲍勃'));
      await _settle(tester);
      await tester.tap(find.text('屏蔽'));
      await _settle(tester);
      await tester.tap(find.text('取消'));
      await _settle(tester);

      expect(_blocks.of('alice'), isEmpty);
      expect(find.text('鲍勃'), findsOneWidget);
      expect(_tracker.events, isEmpty);
    });

    testWidgets('屏蔽房主:多一句提示', (tester) async {
      await _pumpMembers(tester, viewerId: 'alice');

      await tester.tap(find.text('队长'));
      await _settle(tester);
      await tester.tap(find.text('屏蔽'));
      await _settle(tester);

      expect(find.textContaining('这是对方的房间'), findsOneWidget);
    });

    testWidgets('同时举报:默认不选;选了之后提交一条针对对方的举报', (tester) async {
      await _pumpMembers(tester, viewerId: 'alice');

      await tester.tap(find.text('鲍勃'));
      await _settle(tester);
      await tester.tap(find.text('屏蔽'));
      await _settle(tester);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      await tester.tap(find.text('同时举报'));
      await _settle(tester);
      await tester.tap(_confirmBlockButton);
      await _settle(tester);

      expect(_reports.submitted.single, {
        'reporterId': 'alice',
        'roomId': _roomId,
        'targetUserId': 'bob',
        'reason': '[block]',
      });
      expect([for (final u in _blocks.of('alice')) u.userId], ['bob']);
    });

    testWidgets('房主屏蔽成员:「同时移出本房间」默认选中,确认后移出', (tester) async {
      await _pumpMembers(tester, viewerId: 'owner');

      await tester.tap(find.text('小爱'));
      await _settle(tester);
      await tester.tap(find.text('屏蔽'));
      await _settle(tester);

      expect(find.text('同时移出本房间'), findsOneWidget);
      final removeSwitch = tester.widget<Switch>(
        find.descendant(
          of: find.byKey(const ValueKey('block-also-remove')),
          matching: find.byType(Switch),
        ),
      );
      expect(removeSwitch.value, isTrue);

      await tester.tap(_confirmBlockButton);
      await _settle(tester);

      expect([for (final u in _blocks.of('owner')) u.userId], ['alice']);
      expect(_removed, ['alice']);
      expect((_tracker.events.single[1] as Map)['also_removed'], 1);
    });

    testWidgets('房主取消「同时移出」:只屏蔽', (tester) async {
      await _pumpMembers(tester, viewerId: 'owner');

      await tester.tap(find.text('小爱'));
      await _settle(tester);
      await tester.tap(find.text('屏蔽'));
      await _settle(tester);
      await tester.tap(find.text('同时移出本房间'));
      await _settle(tester);
      await tester.tap(_confirmBlockButton);
      await _settle(tester);

      expect([for (final u in _blocks.of('owner')) u.userId], ['alice']);
      expect(_removed, isEmpty);
    });

    testWidgets('移出失败:保持屏蔽,说明移出没成', (tester) async {
      _failRemoval = true;
      await _pumpMembers(tester, viewerId: 'owner');

      await tester.tap(find.text('小爱'));
      await _settle(tester);
      await tester.tap(find.text('屏蔽'));
      await _settle(tester);
      await tester.tap(_confirmBlockButton);
      await _settle(tester);

      expect([for (final u in _blocks.of('owner')) u.userId], ['alice']);
      expect(find.textContaining('移出没有成功'), findsOneWidget);
      expect((_tracker.events.single[1] as Map)['also_removed'], 0);
    });

    testWidgets('屏蔽失败:留在确认面板上并提示', (tester) async {
      _blocks.failWrites = true;
      await _pumpMembers(tester, viewerId: 'alice');

      await tester.tap(find.text('鲍勃'));
      await _settle(tester);
      await tester.tap(find.text('屏蔽'));
      await _settle(tester);
      await tester.tap(_confirmBlockButton);
      await _settle(tester);

      expect(find.text('屏蔽失败,请重试'), findsOneWidget);
      expect(find.text('屏蔽「鲍勃」?'), findsOneWidget);
      expect(_tracker.events, isEmpty);
    });
  });

  group('ReportSheetView', () {
    Future<void> pumpReport(
      WidgetTester tester, {
      String? initialTargetUserId,
    }) async {
      await _pump(
        tester,
        ReportSheetView(
          roomId: _roomId,
          roomName: '晨练小队',
          reporterId: 'alice',
          initialTargetUserId: initialTargetUserId,
        ),
        viewerId: 'alice',
      );
      await _settle(tester);
    }

    testWidgets('lists room + other members as targets, requires reason', (
      tester,
    ) async {
      await pumpReport(tester);

      expect(find.text('房间内容'), findsOneWidget);
      expect(find.text('队长'), findsOneWidget);
      expect(find.text('鲍勃'), findsOneWidget);
      expect(find.text('小爱'), findsNothing); // 不含自己

      await tester.ensureVisible(find.text('提交举报'));
      await tester.tap(find.text('提交举报'));
      await tester.pump();
      expect(find.text('请填写举报原因'), findsOneWidget);
    });

    testWidgets('举报对象是房间时没有「同时屏蔽」;选了成员才出现,默认不选', (tester) async {
      await pumpReport(tester);
      expect(find.text('同时屏蔽此人'), findsNothing);

      await tester.tap(find.text('鲍勃'));
      await _settle(tester);
      expect(find.text('同时屏蔽此人'), findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

      await tester.tap(find.text('房间内容'));
      await _settle(tester);
      expect(find.text('同时屏蔽此人'), findsNothing);
    });

    testWidgets('从成员表进来时预选了那位成员', (tester) async {
      await pumpReport(tester, initialTargetUserId: 'bob');

      expect(find.text('同时屏蔽此人'), findsOneWidget);
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, '鲍勃'),
      );
      expect(chip.selected, isTrue);
    });

    testWidgets('已屏蔽的成员不在举报候选里', (tester) async {
      await _blocks.block(userId: 'alice', blockedUserId: 'owner');
      await pumpReport(tester);

      expect(find.text('队长'), findsNothing);
      expect(find.text('鲍勃'), findsOneWidget);
    });

    testWidgets('只举报:不产生屏蔽', (tester) async {
      await pumpReport(tester, initialTargetUserId: 'bob');

      await tester.enterText(find.byType(TextField), '昵称不当');
      await tester.ensureVisible(find.text('提交举报'));
      await tester.tap(find.text('提交举报'));
      await _settle(tester);

      expect(_reports.submitted.single['targetUserId'], 'bob');
      expect(_blocks.of('alice'), isEmpty);
    });

    testWidgets('同时屏蔽:举报提交,对方进屏蔽名单', (tester) async {
      await pumpReport(tester, initialTargetUserId: 'bob');

      await tester.enterText(find.byType(TextField), '昵称不当');
      await tester.tap(find.text('同时屏蔽此人'));
      await _settle(tester);
      await tester.ensureVisible(find.text('提交举报'));
      await tester.tap(find.text('提交举报'));
      await _settle(tester);

      expect(_reports.submitted.single, {
        'reporterId': 'alice',
        'roomId': _roomId,
        'targetUserId': 'bob',
        'reason': '昵称不当',
      });
      expect([for (final u in _blocks.of('alice')) u.userId], ['bob']);
      expect(_tracker.events.single, [
        'user_blocked',
        {
          'source': 'report_sheet',
          'also_reported': 1,
          'also_removed': 0,
          'target_is_owner': 0,
        },
      ]);
    });

    testWidgets('同时屏蔽但屏蔽失败:不提交举报,提示重试', (tester) async {
      _blocks.failWrites = true;
      await pumpReport(tester, initialTargetUserId: 'bob');

      await tester.enterText(find.byType(TextField), '昵称不当');
      await tester.tap(find.text('同时屏蔽此人'));
      await _settle(tester);
      await tester.ensureVisible(find.text('提交举报'));
      await tester.tap(find.text('提交举报'));
      await _settle(tester);

      expect(find.text('屏蔽失败,请重试'), findsOneWidget);
      expect(_reports.submitted, isEmpty);
    });
  });

  group('removed-member helpers', () {
    test(
      'wasRemovedFromRoom is true only for non-members of an existing room',
      () {
        expect(wasRemovedFromRoom(_room, 'alice'), isFalse);
        expect(wasRemovedFromRoom(_room, 'owner'), isFalse);
        expect(wasRemovedFromRoom(_room, 'carol'), isTrue);
        expect(wasRemovedFromRoom(null, 'carol'), isFalse);
        // 缓存快照(可能是加入前的旧文档)绝不触发清理
        expect(
          wasRemovedFromRoom(_room.copyWith(fromCache: true), 'carol'),
          isFalse,
        );
      },
    );

    test('roomMemberIdsOf orders owner → memberIds → presence-only', () {
      const extra = [RoomPresenceMember(clientId: 'c9', userId: 'ghost')];
      expect(roomMemberIdsOf(_room, [..._presence, ...extra]), [
        'owner',
        'alice',
        'bob',
        'ghost',
      ]);
    });
  });
}
