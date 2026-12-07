import 'package:cofit/core/analytics/analytics_events.dart';
import 'package:cofit/core/analytics/analytics_provider.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/invite/domain/entity/invite_link_entity.dart';
import 'package:cofit/features/invite/provider/pending_invite_provider.dart';
import 'package:cofit/features/room/data/firebase_room_repository.dart';
import 'package:cofit/features/room/data/room_repository_provider.dart';
import 'package:cofit/features/room/domain/entity/room_info_entity.dart';
import 'package:cofit/features/room/presentation/create_room_provider.dart';
import 'package:cofit/features/room/presentation/room_browser_provider.dart';
import 'package:cofit/features/room/presentation/view/my_rooms_page_view.dart';
import 'package:cofit/features/room/presentation/view/public_room_preview_sheet_view.dart';
import 'package:cofit/features/room/provider/room_info_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/analytics/recording_analytics_tracker.dart';
import '../../invite/fake_deep_link_source.dart';

/// 建房 / 加入的统计(add-launch-analytics T4):`room_created`、`room_joined`。
/// 口径见 docs/analytics/events.md「上线漏斗」。
class _FakeRoomRepository implements FirebaseRoomRepository {
  Object? createError;
  Object? joinError;
  final joinedRoomIds = <String>[];

  @override
  Future<RoomInfoEntity> createRoomWithMembership({
    required RoomInfoEntity room,
  }) async {
    if (createError != null) {
      throw createError!;
    }
    return room;
  }

  @override
  Future<void> joinRoom({
    required String roomId,
    required String userId,
  }) async {
    if (joinError != null) {
      throw joinError!;
    }
    joinedRoomIds.add(roomId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _BrowserNotifier extends RoomBrowserNotifier {
  _BrowserNotifier(this.joinedRoomIds);

  final List<String> joinedRoomIds;

  @override
  RoomBrowserState build() => RoomBrowserState(
    joinedRoomIds: joinedRoomIds,
    focusedRoomId: joinedRoomIds.firstOrNull,
    isReady: true,
  );
}

RoomInfoEntity _publicRoom() => const RoomInfoEntity(
  roomId: 'r-public',
  name: '晨练小队',
  description: '',
  visibility: RoomVisibility.public,
  ownerId: 'owner',
  shareLinkHash: 'h',
  shareSalt: 's',
  memberIds: ['owner'],
);

void main() {
  late _FakeRoomRepository repository;
  late RecordingAnalyticsTracker tracker;

  setUp(() {
    repository = _FakeRoomRepository();
    tracker = RecordingAnalyticsTracker();
  });

  group('room_created(CreateRoomNotifier.submit)', () {
    ProviderContainer container() {
      final container = ProviderContainer(
        overrides: [
          firebaseRoomRepositoryProvider.overrideWithValue(repository),
          analyticsTrackerProvider.overrideWithValue(tracker),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('公开房间建好后发 visibility=public', () async {
      final notifier = container().read(createRoomProvider.notifier)
        ..updateName('晨练小队');

      await notifier.submit(ownerId: 'u1');

      expect(tracker.names, ['room_created']);
      expect(tracker.paramsOf(AnalyticsEvents.roomCreated), [
        {'visibility': 'public'},
      ]);
    });

    test('仅邀请的房间建好后发 visibility=unlisted', () async {
      final notifier = container().read(createRoomProvider.notifier)
        ..updateName('晨练小队')
        ..updateVisibility(RoomVisibility.unlisted);

      await notifier.submit(ownerId: 'u1');

      expect(tracker.paramsOf(AnalyticsEvents.roomCreated), [
        {'visibility': 'unlisted'},
      ]);
    });

    test('建房失败不发', () async {
      repository.createError = Exception('offline');
      final c = container();
      final notifier = c.read(createRoomProvider.notifier)..updateName('晨练小队');

      await notifier.submit(ownerId: 'u1');

      expect(c.read(createRoomProvider).errorMessage, isNotNull);
      expect(tracker.names, isEmpty);
    });
  });

  group('room_joined source=discover(公开房间预览)', () {
    Future<void> openPreview(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            firebaseRoomRepositoryProvider.overrideWithValue(repository),
            analyticsTrackerProvider.overrideWithValue(tracker),
          ],
          child: MaterialApp(
            theme: CoFitTheme.dark,
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => PublicRoomPreviewSheetView.show(
                    context,
                    room: _publicRoom(),
                    userId: 'u1',
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('加入成功发 source=discover', (tester) async {
      await openPreview(tester);

      await tester.tap(find.byKey(const Key('public-room-join')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(repository.joinedRoomIds, ['r-public']);
      expect(tracker.names, ['room_joined']);
      expect(tracker.paramsOf(AnalyticsEvents.roomJoined), [
        {'source': 'discover'},
      ]);
    });

    testWidgets('加入失败不发', (tester) async {
      repository.joinError = Exception('offline');
      await openPreview(tester);

      await tester.tap(find.byKey(const Key('public-room-join')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('加入失败,请检查网络后重试'), findsOneWidget);
      expect(tracker.names, isEmpty);
    });
  });

  group('room_joined source=id(我的房间 · 输入房间号)', () {
    Future<void> joinById(WidgetTester tester, String roomId) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            firebaseRoomRepositoryProvider.overrideWithValue(repository),
            analyticsTrackerProvider.overrideWithValue(tracker),
            roomBrowserProvider.overrideWith(() => _BrowserNotifier(['r1'])),
            roomInfoProvider.overrideWith(
              (ref, roomId) => const Stream.empty(),
            ),
            deepLinkSourceProvider.overrideWithValue(FakeDeepLinkSource()),
          ],
          child: MaterialApp(
            theme: CoFitTheme.dark,
            home: const MyRoomsPageView(userId: 'u1'),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.textContaining('粘贴或输入加入', findRichText: true));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(find.byType(TextField), roomId);
      await tester.tap(find.widgetWithText(FilledButton, '加入'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('加入一个原来不在的房间发 source=id', (tester) async {
      await joinById(tester, ' r2 ');

      expect(repository.joinedRoomIds, ['r2']);
      expect(tracker.names, ['room_joined']);
      expect(tracker.paramsOf(AnalyticsEvents.roomJoined), [
        {'source': 'id'},
      ]);
    });

    testWidgets('输入的是已在的房间:照常加入,但不发', (tester) async {
      await joinById(tester, 'r1');

      expect(repository.joinedRoomIds, ['r1']);
      expect(tracker.names, isEmpty);
    });

    testWidgets('加入失败不发', (tester) async {
      repository.joinError = StateError('Room does not exist: r9');
      await joinById(tester, 'r9');

      expect(find.text('加入失败,请检查房间 ID 后重试'), findsOneWidget);
      expect(tracker.names, isEmpty);
    });

    // add-invite-landing T7:spec「在加入房间的入口粘贴邀请」
    testWidgets('粘贴的是邀请:不按房间 ID 加入,关掉输入框交给邀请预览', (tester) async {
      await joinById(
        tester,
        '加入我的房间「午休组」:\nhttps://cofit-lmdyd.web.app/r/r5?h=abc',
      );

      final container = ProviderScope.containerOf(
        tester.element(find.byType(MyRoomsPageView)),
      );
      expect(
        container.read(pendingInviteProvider),
        const InviteLinkEntity(roomId: 'r5', hash: 'abc'),
      );
      expect(find.byType(TextField), findsNothing);
      expect(repository.joinedRoomIds, isEmpty);
      expect(tracker.names, isEmpty);
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
