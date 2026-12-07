import 'package:cofit/features/block/provider/block_providers.dart';
import 'package:cofit/features/room/domain/entity/action_session.dart';
import 'package:cofit/features/room/domain/entity/room_activity_snapshot.dart';
import 'package:cofit/features/room/domain/entity/room_presence_member.dart';
import 'package:cofit/features/room/domain/entity/user_activity_status_entity.dart';
import 'package:cofit/features/room/domain/room_company.dart';
import 'package:cofit/features/room/presentation/room_browser_provider.dart';
import 'package:cofit/features/room/provider/room_company_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedBrowser extends RoomBrowserNotifier {
  _FixedBrowser(this._state);

  final RoomBrowserState _state;

  @override
  RoomBrowserState build() => _state;
}

RoomPresenceMember _member(String id, {bool active = false}) =>
    RoomPresenceMember(
      clientId: 'c-$id',
      userId: id,
      activityStatus: UserActivityStatusEntity(
        activityState: active
            ? UserActivityState.active
            : UserActivityState.idle,
      ),
    );

void main() {
  final now = DateTime(2026, 12, 7, 12);

  ActionSession session(String userId, {required DateTime endsAt}) =>
      ActionSession(
        sessionId: 's-$userId',
        roomId: 'r1',
        userId: userId,
        actionKey: 'strength',
        durationSec: 60,
        startedAt: endsAt.subtract(const Duration(minutes: 1)),
        status: ActionSessionStatus.active,
        endsAt: endsAt,
        lastEventAt: endsAt.subtract(const Duration(minutes: 1)),
      );

  RoomCompany read(RoomBrowserState state, {Set<String>? blocked = const {}}) {
    final container = ProviderContainer(
      overrides: [
        roomBrowserProvider.overrideWith(() => _FixedBrowser(state)),
        blockedUserIdsProvider.overrideWithValue(blocked),
      ],
    );
    addTearDown(container.dispose);
    return container.read(roomCompanyReaderProvider)(
      selfUserId: 'me',
      now: now,
    );
  }

  test('事件流里的会话优先于在线名单自带的状态', () {
    final state = RoomBrowserState(
      joinedRoomIds: const ['r1'],
      presenceByRoom: {
        // a 的在线名单还是 idle,但事件流里 a 正在做一张卡
        // b 的在线名单写着 active,但事件流里 b 的卡已经到点
        'r1': [_member('me'), _member('a'), _member('b', active: true)],
      },
      activityByRoom: {
        'r1': RoomActivitySnapshot(
          roomId: 'r1',
          sessionsByUser: {
            'a': session('a', endsAt: now.add(const Duration(seconds: 30))),
            'b': session('b', endsAt: now.subtract(const Duration(seconds: 5))),
          },
        ),
      },
    );
    expect(
      read(state),
      const RoomCompany(othersActive: 2, othersExercising: true),
    );
  });

  test('只有在线名单:按名单自带的状态', () {
    final state = RoomBrowserState(
      joinedRoomIds: const ['r1'],
      presenceByRoom: {
        'r1': [_member('me', active: true), _member('a')],
      },
    );
    expect(
      read(state),
      const RoomCompany(othersActive: 1, othersExercising: false),
    );
  });

  test('只看已加入的房间;被屏蔽的人不算', () {
    final state = RoomBrowserState(
      joinedRoomIds: const ['r1'],
      presenceByRoom: {
        'r1': [_member('me'), _member('blocked', active: true)],
        'left': [_member('a'), _member('b')],
      },
    );
    expect(read(state, blocked: {'blocked'}), RoomCompany.none);
  });
}
