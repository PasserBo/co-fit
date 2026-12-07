import 'package:cofit/core/analytics/analytics_events.dart';
import 'package:cofit/core/analytics/analytics_provider.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/auth/presentation/user_bootstrap_provider.dart';
import 'package:cofit/features/invite/domain/entity/invite_link_entity.dart';
import 'package:cofit/features/invite/presentation/view/invite_preview_sheet_view.dart';
import 'package:cofit/features/room/data/firebase_room_repository.dart';
import 'package:cofit/features/room/data/room_repository_provider.dart';
import 'package:cofit/features/room/domain/entity/room_info_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/analytics/recording_analytics_tracker.dart';

/// 邀请预览里的加入统计(add-launch-analytics T4):`room_joined` source=invite;
/// 本来就在房间里、点邀请直接进去的不发。
class _FakeRoomRepository implements FirebaseRoomRepository {
  Object? joinError;
  final joinedRoomIds = <String>[];

  @override
  Future<RoomInfoEntity?> fetchRoomInfo({
    required String roomId,
    bool serverOnly = false,
  }) async {
    return RoomInfoEntity(
      roomId: roomId,
      name: '晨练小队',
      description: '',
      visibility: RoomVisibility.unlisted,
      ownerId: 'owner',
      shareLinkHash: 'h',
      shareSalt: 's',
    );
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

/// 只给出「已加入哪些房间」;userId 为空,refreshJoinedRooms 不会去读 Firestore。
class _BootstrapNotifier extends UserBootstrapNotifier {
  _BootstrapNotifier(this.joinedRoomIds);

  final List<String> joinedRoomIds;

  @override
  UserBootstrapState build() =>
      UserBootstrapState(joinedRoomIds: joinedRoomIds);
}

void main() {
  late _FakeRoomRepository repository;
  late RecordingAnalyticsTracker tracker;

  setUp(() {
    repository = _FakeRoomRepository();
    tracker = RecordingAnalyticsTracker();
  });

  Future<void> openInvite(
    WidgetTester tester, {
    List<String> joinedRoomIds = const [],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          firebaseRoomRepositoryProvider.overrideWithValue(repository),
          analyticsTrackerProvider.overrideWithValue(tracker),
          userBootstrapProvider.overrideWith(
            () => _BootstrapNotifier(joinedRoomIds),
          ),
        ],
        child: MaterialApp(
          theme: CoFitTheme.dark,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => const InvitePreviewSheetView(
                    invite: InviteLinkEntity(roomId: 'r1', hash: 'h'),
                    userId: 'u1',
                  ),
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

  testWidgets('加入一个原来不在的房间发 source=invite', (tester) async {
    await openInvite(tester);

    await tester.tap(find.widgetWithText(FilledButton, '加入房间'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(repository.joinedRoomIds, ['r1']);
    expect(tracker.names, ['room_joined']);
    expect(tracker.paramsOf(AnalyticsEvents.roomJoined), [
      {'source': 'invite'},
    ]);
  });

  testWidgets('本来就在房间里,点「进入房间」不发', (tester) async {
    await openInvite(tester, joinedRoomIds: ['r1']);

    await tester.tap(find.widgetWithText(FilledButton, '进入房间'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(repository.joinedRoomIds, isEmpty);
    expect(tracker.names, isEmpty);
  });

  testWidgets('加入失败不发', (tester) async {
    repository.joinError = Exception('offline');
    await openInvite(tester);

    await tester.tap(find.widgetWithText(FilledButton, '加入房间'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('加入失败,请重试'), findsOneWidget);
    expect(tracker.names, isEmpty);
  });
}
