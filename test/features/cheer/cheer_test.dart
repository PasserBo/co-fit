import 'package:cofit/core/theme/cofit_dimens.dart';
import 'package:cofit/features/auth/provider/auth_state_provider.dart';
import 'package:cofit/features/block/provider/block_providers.dart';
import 'package:cofit/features/cheer/domain/cheer_emoji.dart';
import 'package:cofit/features/cheer/domain/entity/live_cheer.dart';
import 'package:cofit/features/cheer/provider/cheer_providers.dart';
import 'package:cofit/features/cheer/usecase/send_cheer_usecase.dart';
import 'package:cofit/features/inbox/domain/entity/inbox_item.dart';
import 'package:cofit/features/inbox/domain/inbox_repository.dart';
import 'package:cofit/features/inbox/provider/inbox_providers.dart';
import 'package:cofit/features/room/domain/entity/room_activity_snapshot.dart';
import 'package:cofit/features/room/domain/entity/room_event.dart';
import 'package:cofit/features/room/presentation/room_browser_provider.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 10, 12);

class _Inbox implements InboxRepository {
  final sent = <({String toUid, InboxItem item})>[];
  final deleted = <String>[];
  Object? throwOnSend;

  @override
  Future<void> send({required String toUid, required InboxItem item}) async {
    if (throwOnSend != null) {
      throw throwOnSend!;
    }
    sent.add((toUid: toUid, item: item));
  }

  @override
  Stream<List<InboxItem>> watch({required String userId}) =>
      const Stream.empty();

  @override
  Future<void> delete({
    required String userId,
    required Iterable<String> itemIds,
  }) async => deleted.addAll(itemIds);
}

RoomEvent _cheer({
  String id = 'e1',
  String room = 'r1',
  String from = 'zhou',
  String target = 'lin',
  String emoji = 'fire',
  String session = 's1',
  DateTime? at,
}) => RoomEvent(
  eventId: id,
  roomId: room,
  userId: from,
  type: RoomEventType.cheer,
  timestamp: at ?? _now,
  payload: RoomEventPayload(
    schemaVersion: 1,
    actionKey: RoomEventType.cheer,
    durationSec: 0,
    remainingSec: 0,
    sessionId: session,
    customData: {'targetUserId': target, 'emoji': emoji},
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('表情:按键取;不认识的键用第一个;键不重复', () {
    expect(CheerEmojis.of('fire').glyph, '🔥');
    expect(CheerEmojis.of('nope').key, CheerEmojis.clap);
    expect(CheerEmojis.of(null).key, CheerEmojis.clap);
    expect({
      for (final e in CheerEmojis.all) e.key,
    }, hasLength(CheerEmojis.all.length));
  });

  group('LiveCheer.fromEvent', () {
    test('加油消息', () {
      final cheer = LiveCheer.fromEvent(_cheer())!;
      expect(cheer.fromUid, 'zhou');
      expect(cheer.targetUid, 'lin');
      expect(cheer.emojiKey, 'fire');
      expect(cheer.sessionId, 's1');
      expect(cheer.roomId, 'r1');
    });

    test('不是加油、没有目标、自己给自己 → 不算', () {
      expect(
        LiveCheer.fromEvent(
          _cheer().copyWith(type: RoomEventType.actionStarted),
        ),
        isNull,
      );
      expect(LiveCheer.fromEvent(_cheer(target: ' ')), isNull);
      expect(LiveCheer.fromEvent(_cheer(from: 'lin', target: 'lin')), isNull);
    });

    test('经过序列化再读回来也认得', () {
      final cheer = LiveCheer.fromEvent(RoomEvent.fromMap(_cheer().toMap()))!;
      expect(cheer.targetUid, 'lin');
      expect(cheer.emojiKey, 'fire');
    });
  });

  test('房间的运动状态不受加油消息影响(旧版本收到也一样)', () {
    const snapshot = RoomActivitySnapshot(roomId: 'r1');
    expect(identical(snapshot.apply(_cheer()), snapshot), isTrue);
  });

  group('SendCheerUsecase', () {
    late _Inbox inbox;
    late List<RoomEvent> published;
    Object? throwOnPublish;

    SendCheerUsecase usecase() => SendCheerUsecase(
      publish: (event) async {
        if (throwOnPublish != null) {
          throw throwOnPublish!;
        }
        published.add(event);
      },
      inbox: inbox,
      now: () => _now,
    );

    Future<RoomEvent> send() => usecase().execute(
      roomId: 'r1',
      fromUid: 'zhou',
      targetUid: 'lin',
      targetSessionId: 's1',
      emojiKey: 'fire',
      cardName: '深蹲',
    );

    setUp(() {
      inbox = _Inbox();
      published = [];
      throwOnPublish = null;
    });

    test('发一条房间消息,并给对方留一条记录', () async {
      final event = await send();
      await pumpEventQueue();

      expect(published.single, same(event));
      expect(event.type, RoomEventType.cheer);
      expect(event.userId, 'zhou');
      expect(event.roomId, 'r1');
      expect(event.payload.sessionId, 's1');
      expect(event.payload.customData, {
        'targetUserId': 'lin',
        'emoji': 'fire',
      });

      final sent = inbox.sent.single;
      expect(sent.toUid, 'lin');
      expect(sent.item.id, 'cheer_zhou_s1');
      expect(sent.item.emoji, 'fire');
      expect(sent.item.cardName, '深蹲');
    });

    test('房间消息发不出去:抛出,也不留记录', () async {
      throwOnPublish = StateError('disconnected');
      await expectLater(send(), throwsStateError);
      await pumpEventQueue();
      expect(inbox.sent, isEmpty);
    });

    test('记录写不成(已经留过 / 离线):不算失败', () async {
      inbox.throwOnSend = StateError('permission-denied');
      await send();
      await pumpEventQueue();
      expect(published, hasLength(1));
    });

    test('不能给自己加油;缺参数报错', () async {
      await expectLater(
        usecase().execute(
          roomId: 'r1',
          fromUid: 'lin',
          targetUid: 'lin',
          targetSessionId: 's1',
          emojiKey: 'fire',
        ),
        throwsArgumentError,
      );
      await expectLater(
        usecase().execute(
          roomId: 'r1',
          fromUid: 'zhou',
          targetUid: 'lin',
          targetSessionId: ' ',
          emojiKey: 'fire',
        ),
        throwsArgumentError,
      );
      expect(published, isEmpty);
    });
  });

  group('正在显示的加油', () {
    late _Inbox inbox;
    late bool foreground;
    Set<String>? blocked;

    ProviderContainer build({String self = 'lin'}) {
      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue(self),
          blockedUserIdsProvider.overrideWith((ref) => blocked),
          cheerClockProvider.overrideWithValue(() => _now),
          appInForegroundProvider.overrideWithValue(() => foreground),
          inboxRepositoryProvider.overrideWithValue(inbox),
        ],
      );
      addTearDown(container.dispose);
      container.listen(liveCheersProvider, (_, _) {});
      return container;
    }

    void ingest(ProviderContainer container, RoomEvent event) => container
        .read(roomBrowserProvider.notifier)
        .ingestRoomEvent(roomId: event.roomId, event: event);

    setUp(() {
      inbox = _Inbox();
      foreground = true;
      blocked = const {};
    });

    test('收到加油:被加油的人头顶显示,到时间消失', () {
      fakeAsync((async) {
        final container = build(self: 'chen');
        ingest(container, _cheer());
        async.flushMicrotasks();

        expect(
          container.read(roomLiveCheersProvider('r1'))['lin']!.emojiKey,
          'fire',
        );
        expect(container.read(roomLiveCheersProvider('r2')), isEmpty);
        // 第三个人看到:不是给我的
        expect(container.read(selfLiveCheerProvider), isNull);
        expect(inbox.deleted, isEmpty);

        async.elapse(CoFitMotion.cheerPop - const Duration(milliseconds: 1));
        expect(container.read(roomLiveCheersProvider('r1')), isNotEmpty);
        async.elapse(const Duration(milliseconds: 2));
        expect(container.read(roomLiveCheersProvider('r1')), isEmpty);
      });
    });

    test('同一条消息只显示一次;后来的加油替换前一个并重新计时', () {
      fakeAsync((async) {
        final container = build(self: 'chen');
        ingest(container, _cheer(id: 'e1', emoji: 'fire'));
        async.elapse(const Duration(milliseconds: 1500));
        ingest(container, _cheer(id: 'e2', from: 'wang', emoji: 'heart'));
        async.flushMicrotasks();
        expect(
          container.read(roomLiveCheersProvider('r1'))['lin']!.eventId,
          'e2',
        );

        // 第一条的定时器到点时不会把第二条收掉
        async.elapse(const Duration(milliseconds: 1500));
        expect(
          container.read(roomLiveCheersProvider('r1'))['lin']!.emojiKey,
          'heart',
        );
        async.elapse(CoFitMotion.cheerPop);
        expect(container.read(roomLiveCheersProvider('r1')), isEmpty);
      });
    });

    test('给我的加油、App 在前台:显示在自己头上,并删掉留给我的那条记录', () {
      fakeAsync((async) {
        final container = build(self: 'lin');
        container.listen(selfLiveCheerProvider, (_, _) {});
        // 发在我没看着的另一个房间也一样
        ingest(container, _cheer(room: 'r2'));
        async.flushMicrotasks();

        expect(container.read(selfLiveCheerProvider)!.fromUid, 'zhou');
        expect(inbox.deleted, ['cheer_zhou_s1']);
        async.elapse(CoFitMotion.cheerPop + const Duration(milliseconds: 1));
        expect(container.read(selfLiveCheerProvider), isNull);
      });
    });

    test('给我的加油、App 不在前台:记录留着(回来在「你不在时」看到)', () {
      fakeAsync((async) {
        foreground = false;
        final container = build(self: 'lin');
        ingest(container, _cheer());
        async.flushMicrotasks();

        expect(inbox.deleted, isEmpty);
        async.elapse(CoFitMotion.cheerPop + const Duration(milliseconds: 1));
      });
    });

    test('发出的人或被加油的人被我屏蔽:不显示', () {
      fakeAsync((async) {
        blocked = {'zhou'};
        final container = build(self: 'lin');
        ingest(container, _cheer(id: 'e1'));
        ingest(container, _cheer(id: 'e2', from: 'wang', target: 'zhou'));
        async.flushMicrotasks();

        expect(container.read(liveCheersProvider), isEmpty);
        expect(inbox.deleted, isEmpty);
      });
    });

    test('屏蔽名单还没读到:不显示', () {
      fakeAsync((async) {
        blocked = null;
        final container = build(self: 'chen');
        ingest(container, _cheer());
        async.flushMicrotasks();
        expect(container.read(liveCheersProvider), isEmpty);
      });
    });

    test('太旧的消息(重连后补到的)不显示', () {
      fakeAsync((async) {
        final container = build(self: 'chen');
        ingest(
          container,
          _cheer(at: _now.subtract(const Duration(minutes: 2))),
        );
        async.flushMicrotasks();
        expect(container.read(liveCheersProvider), isEmpty);
      });
    });

    test('别的房间消息不受影响:运动事件不当成加油', () {
      fakeAsync((async) {
        final container = build(self: 'chen');
        ingest(container, _cheer().copyWith(type: RoomEventType.actionStarted));
        async.flushMicrotasks();
        expect(container.read(liveCheersProvider), isEmpty);
      });
    });
  });

  test('加过油的记在本次运行里:同一个人的下一张卡不算加过', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final sent = container.read(sentCheersProvider.notifier);
    expect(sent.contains('lin', 's1'), isFalse);
    sent.add('lin', 's1');
    expect(sent.contains('lin', 's1'), isTrue);
    expect(sent.contains('lin', 's2'), isFalse);
    expect(sent.contains('zhou', 's1'), isFalse);
  });
}
