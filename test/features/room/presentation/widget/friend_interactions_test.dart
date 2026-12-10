import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/auth/provider/auth_state_provider.dart';
import 'package:cofit/features/avatar/presentation/renderer/vector_avatar_renderer.dart';
import 'package:cofit/features/block/provider/block_providers.dart';
import 'package:cofit/features/room/domain/entity/action_session.dart';
import 'package:cofit/features/room/domain/entity/room_activity_snapshot.dart';
import 'package:cofit/features/room/domain/entity/room_event.dart';
import 'package:cofit/features/room/domain/entity/room_presence_member.dart';
import 'package:cofit/features/room/domain/entity/user_activity_status_entity.dart';
import 'package:cofit/features/room/presentation/room_browser_provider.dart';
import 'package:cofit/features/room/presentation/widget/avatar_bubble.dart';
import 'package:cofit/features/room/presentation/widget/friend_actions_sheet.dart';
import 'package:cofit/features/room/presentation/widget/room_scene.dart';
import 'package:cofit/features/room/provider/followers_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _emojis = <FriendCheerOption>[
  (key: 'clap', glyph: '👏', label: '鼓掌'),
  (key: 'fire', glyph: '🔥', label: '火'),
  (key: 'muscle', glyph: '💪', label: '肌肉'),
  (key: 'heart', glyph: '❤️', label: '爱心'),
  (key: 'star', glyph: '🌟', label: '星星'),
];

RoomPresenceMember _member(
  String id, {
  UserActivityState state = UserActivityState.idle,
  String? followedUid,
}) => RoomPresenceMember(
  clientId: 'c-$id',
  userId: id,
  nickname: id,
  activityStatus: UserActivityStatusEntity(
    activityState: state,
    sessionId: state == UserActivityState.idle ? null : 's-$id',
    templateName: state == UserActivityState.idle ? null : '深蹲',
    actionKey: state == UserActivityState.idle ? null : 'strength',
    remainingSec: 40,
    followedUid: followedUid,
  ),
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: CoFitTheme.dark,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: Scaffold(body: child),
      ),
    ),
  );
}

class _FixedBrowser extends RoomBrowserNotifier {
  _FixedBrowser(this._state);

  final RoomBrowserState _state;

  @override
  RoomBrowserState build() => _state;
}

void main() {
  group('FriendActionsSheet', () {
    Future<FriendAction?> open(
      WidgetTester tester, {
      bool cheered = false,
      String? followCardName,
      Size size = const Size(390, 844),
      double textScale = 1,
    }) async {
      FriendAction? result;
      var closed = false;
      await _pump(
        tester,
        Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () async {
                result = await FriendActionsSheet.show(
                  context,
                  name: '小林',
                  cardName: '深蹲',
                  emojis: _emojis,
                  cheered: cheered,
                  followCardName: followCardName,
                );
                closed = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
        size: size,
        textScale: textScale,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      addTearDown(() => expect(closed || result == null, isTrue));
      return result;
    }

    testWidgets('写着是谁、在做什么;一排表情;没有跟做的条件时没有按钮', (tester) async {
      await open(tester);

      expect(find.text('小林'), findsOneWidget);
      expect(find.text('正在做「深蹲」'), findsOneWidget);
      expect(find.text('给 TA 加油'), findsOneWidget);
      for (final emoji in _emojis) {
        expect(
          find.byKey(ValueKey('friend_sheet_emoji_${emoji.key}')),
          findsOneWidget,
        );
      }
      expect(find.byKey(const ValueKey('friend_sheet_follow')), findsNothing);
    });

    testWidgets('点一个表情:面板关闭,返回这个表情的键', (tester) async {
      FriendAction? result;
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await FriendActionsSheet.show(
                context,
                name: '小林',
                cardName: '深蹲',
                emojis: _emojis,
              );
            },
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('friend_sheet_emoji_fire')));
      await tester.pumpAndSettle();

      expect(result, isA<FriendCheerAction>());
      expect((result! as FriendCheerAction).emojiKey, 'fire');
      expect(find.text('给 TA 加油'), findsNothing);
    });

    testWidgets('已经加过油:写明加过了,表情点了没有反应', (tester) async {
      await open(tester, cheered: true);

      expect(find.text('这张卡已经加过油了'), findsOneWidget);
      expect(find.text('给 TA 加油'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('friend_sheet_emoji_fire')));
      await tester.pumpAndSettle();
      // 面板还开着
      expect(find.text('这张卡已经加过油了'), findsOneWidget);
    });

    testWidgets('可以跟做:有「跟 TA 做」这张卡的按钮,点了返回跟做', (tester) async {
      FriendAction? result;
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await FriendActionsSheet.show(
                context,
                name: '小林',
                cardName: '深蹲',
                emojis: _emojis,
                followCardName: '深蹲',
              );
            },
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('跟 TA 做「深蹲」'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('friend_sheet_follow')));
      await tester.pumpAndSettle();
      expect(result, isA<FriendFollowAction>());
    });

    testWidgets('小屏 + 大字号不溢出', (tester) async {
      await open(
        tester,
        followCardName: '一个名字非常非常非常非常非常非常长的自建卡',
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('RoomScene:点朋友、头顶的表情、同拍', () {
    Widget scene({
      required List<RoomPresenceMember> members,
      Set<String> offline = const {},
      Map<String, AvatarReaction> reactions = const {},
      ValueChanged<RoomPresenceMember>? onFriendTap,
    }) => RoomScene(
      renderer: const VectorAvatarRenderer(),
      members: members,
      offlineUserIds: offline,
      selfUserId: 'me',
      reactions: reactions,
      onFriendTap: onFriendTap,
    );

    testWidgets('点在线朋友的小人回调这个人;离线的点了没有反应', (tester) async {
      final tapped = <String>[];
      await _pump(
        tester,
        scene(
          members: [
            _member('me'),
            _member('lin', state: UserActivityState.active),
            _member('gone'),
          ],
          offline: const {'gone'},
          onFriendTap: (member) => tapped.add(member.userId),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('friend_tap_lin')));
      expect(tapped, ['lin']);
      expect(find.byKey(const ValueKey('friend_tap_gone')), findsNothing);
      await tester.tap(find.text('gone'), warnIfMissed: false);
      expect(tapped, ['lin']);
    });

    testWidgets('有人被加油:TA 头顶冒出表情,别人头顶没有', (tester) async {
      await _pump(
        tester,
        scene(
          members: [
            _member('me'),
            _member('lin', state: UserActivityState.active),
            _member('zhou'),
          ],
          reactions: const {'lin': AvatarReaction(glyph: '🔥', token: 'e1')},
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('🔥'), findsOneWidget);
      final lin = tester.widget<AvatarBubble>(
        find.byKey(const ValueKey('c-lin')),
      );
      final zhou = tester.widget<AvatarBubble>(
        find.byKey(const ValueKey('c-zhou')),
      );
      expect(lin.reaction!.glyph, '🔥');
      expect(zhou.reaction, isNull);
      // 表情在小人上方
      expect(
        tester.getCenter(find.text('🔥')).dy,
        lessThan(tester.getTopLeft(find.byKey(const ValueKey('c-lin'))).dy + 1),
      );
    });

    testWidgets('跟做:跟的人用被跟的人的相位,两个人都按时钟对齐;旁人不变', (tester) async {
      await _pump(
        tester,
        scene(
          members: [
            _member('me'),
            _member('lin', state: UserActivityState.active),
            _member(
              'zhou',
              state: UserActivityState.active,
              followedUid: 'lin',
            ),
            _member('chen', state: UserActivityState.active),
          ],
        ),
      );
      await tester.pump();
      AvatarBubble bubble(String id) =>
          tester.widget<AvatarBubble>(find.byKey(ValueKey('c-$id')));

      expect(bubble('zhou').phaseSeed, RoomScene.phaseSeedOf('lin'));
      expect(bubble('zhou').phaseSeed, bubble('lin').phaseSeed);
      expect(bubble('zhou').clockSynced, isTrue);
      expect(bubble('lin').clockSynced, isTrue);
      expect(bubble('chen').clockSynced, isFalse);
      expect(bubble('chen').phaseSeed, RoomScene.phaseSeedOf('chen'));
    });

    test('已经做完(待机)的人身上残留的「跟着谁」不算', () {
      final members = [
        _member('lin', state: UserActivityState.active),
        _member('zhou', followedUid: 'lin'),
      ];
      expect(RoomScene.followedIdsOf(members), isEmpty);
    });
  });

  group('运动状态里的「跟着谁」', () {
    final at = DateTime(2026, 12, 10, 12);

    RoomEvent started({String? followedUid}) => RoomEvent(
      eventId: 'e1',
      roomId: 'r1',
      userId: 'zhou',
      type: RoomEventType.actionStarted,
      timestamp: at,
      payload: RoomEventPayload(
        schemaVersion: 1,
        actionKey: 'strength',
        durationSec: 40,
        remainingSec: 40,
        sessionId: 's-zhou',
        customData: {
          'templateId': 'squat',
          'templateName': '深蹲',
          'followedUid': ?followedUid,
        },
      ),
    );

    test('开始事件带着:折叠出的会话与状态都带着', () {
      final snapshot = const RoomActivitySnapshot(
        roomId: 'r1',
      ).apply(started(followedUid: 'lin'));
      expect(snapshot.sessionsByUser['zhou']!.followedUid, 'lin');
      expect(
        snapshot
            .activityStatusOf('zhou', at.add(const Duration(seconds: 5)))!
            .followedUid,
        'lin',
      );
    });

    test('普通的开始事件:没有', () {
      final snapshot = const RoomActivitySnapshot(
        roomId: 'r1',
      ).apply(started());
      expect(snapshot.sessionsByUser['zhou']!.followedUid, isNull);
    });

    test('在线名单里的状态带着(晚进房的人):同样折叠进来;序列化不丢', () {
      final status = UserActivityStatusEntity(
        activityState: UserActivityState.active,
        sessionId: 's-zhou',
        actionKey: 'strength',
        durationSec: 40,
        remainingSec: 30,
        followedUid: 'lin',
        updatedAtEpochMs: at.millisecondsSinceEpoch,
      );
      final map = userActivityStatusEntityToMap(status);
      expect(map['followedUid'], 'lin');
      expect(UserActivityStatusEntity.fromMap(map).followedUid, 'lin');
      // 旧版本不发这个键
      expect(
        UserActivityStatusEntity.fromMap({
          'activityState': 'active',
        }).followedUid,
        isNull,
      );

      final snapshot = const RoomActivitySnapshot(
        roomId: 'r1',
      ).applyPresenceStatus(userId: 'zhou', status: status);
      expect(snapshot.sessionsByUser['zhou']!.followedUid, 'lin');
    });
  });

  group('followersOfSelfProvider', () {
    final at = DateTime(2026, 12, 10, 12);

    ActionSession session(
      String userId, {
      String? followedUid,
      ActionSessionStatus status = ActionSessionStatus.active,
    }) => ActionSession(
      sessionId: 's-$userId',
      roomId: 'r1',
      userId: userId,
      actionKey: 'strength',
      durationSec: 40,
      startedAt: at,
      status: status,
      endsAt: at.add(const Duration(seconds: 40)),
      lastEventAt: at,
      followedUid: followedUid,
    );

    ProviderContainer build(
      Map<String, ActionSession> sessions, {
      Set<String>? blocked = const {},
      String? self = 'me',
    }) {
      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue(self),
          blockedUserIdsProvider.overrideWith((ref) => blocked),
          roomBrowserProvider.overrideWith(
            () => _FixedBrowser(
              RoomBrowserState(
                joinedRoomIds: const ['r1'],
                activityByRoom: {
                  'r1': RoomActivitySnapshot(
                    roomId: 'r1',
                    sessionsByUser: sessions,
                  ),
                },
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('正在跟着我做的人 → 他那张卡', () {
      final container = build({
        'zhou': session('zhou', followedUid: 'me'),
        'chen': session('chen', followedUid: 'lin'),
        'wang': session('wang'),
      });
      expect(container.read(followersOfSelfProvider), {'zhou': 's-zhou'});
    });

    test('已经做完的、被我屏蔽的不算;屏蔽名单没读到时为空', () {
      final sessions = {
        'done': session(
          'done',
          followedUid: 'me',
          status: ActionSessionStatus.completed,
        ),
        'chen': session('chen', followedUid: 'me'),
      };
      expect(
        build(sessions, blocked: {'chen'}).read(followersOfSelfProvider),
        isEmpty,
      );
      expect(
        build(sessions, blocked: null).read(followersOfSelfProvider),
        isEmpty,
      );
      expect(build(sessions).read(followersOfSelfProvider), {'chen': 's-chen'});
    });
  });

  group('按时钟对齐的循环进度', () {
    test('只和时钟有关:同一时刻、同一周期 → 同一进度', () {
      const period = Duration(milliseconds: 1600);
      final now = DateTime.fromMicrosecondsSinceEpoch(1600000 * 1000 + 400000);
      expect(clockPhaseOf(now, period), closeTo(0.25, 1e-9));
      expect(clockPhaseOf(now.add(period * 3), period), closeTo(0.25, 1e-9));
      expect(
        clockPhaseOf(now.add(const Duration(milliseconds: 800)), period),
        closeTo(0.75, 1e-9),
      );
    });

    test('周期为 0 不除零', () {
      expect(clockPhaseOf(DateTime(2026), Duration.zero), 0);
    });
  });
}
