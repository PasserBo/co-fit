import 'dart:async';

import 'package:cofit/core/analytics/analytics_events.dart';
import 'package:cofit/core/analytics/analytics_provider.dart';
import 'package:cofit/features/action/data/action_template_event_repository.dart';
import 'package:cofit/features/action/data/in_memory_pending_session_repository.dart';
import 'package:cofit/features/action/domain/action_session_history_repository.dart';
import 'package:cofit/features/action/domain/entity/action_session_record.dart';
import 'package:cofit/features/action/domain/entity/action_source.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/domain/entity/card_amount.dart';
import 'package:cofit/features/action/domain/entity/pending_session_snapshot.dart';
import 'package:cofit/features/action/domain/entity/template_card_session.dart';
import 'package:cofit/features/action/domain/select_template_card_usecase.dart';
import 'package:cofit/features/action/domain/start_template_card_action_usecase.dart';
import 'package:cofit/features/action/presentation/action_template_usecase_provider.dart';
import 'package:cofit/features/action/provider/action_session_history_providers.dart';
import 'package:cofit/features/action/provider/own_action_session_notifier.dart';
import 'package:cofit/features/action/provider/pending_session_providers.dart';
import 'package:cofit/features/action/usecase/record_completed_session_usecase.dart';
import 'package:cofit/features/action/usecase/recover_pending_session_usecase.dart';
import 'package:cofit/features/inbox/domain/entity/inbox_item.dart';
import 'package:cofit/features/inbox/domain/inbox_repository.dart';
import 'package:cofit/features/inbox/provider/inbox_providers.dart';
import 'package:cofit/features/notification/provider/notification_providers.dart';
import 'package:cofit/features/notification/usecase/signal_workout_start_usecase.dart';
import 'package:cofit/features/room/domain/entity/room_event.dart';
import 'package:cofit/features/room/domain/room_company.dart';
import 'package:cofit/features/room/provider/own_activity_status_provider.dart';
import 'package:cofit/features/room/provider/room_company_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/analytics/recording_analytics_tracker.dart';

/// 像 Firestore:写入立即进本地(读得到),[ack] 决定服务端何时确认。
class _History implements ActionSessionHistoryRepository {
  final recorded = <ActionSessionRecord>[];
  Completer<void>? ack;

  @override
  Future<void> recordSession(ActionSessionRecord record) {
    recorded.add(record);
    return ack?.future ?? Future.value();
  }

  @override
  Future<List<ActionSessionRecord>> fetchRecentSessions({
    required String userId,
    int limit = 100,
  }) async => List.of(recorded);
}

class _Events implements ActionTemplateEventRepository {
  final published = <RoomEvent>[];
  Object? throwOnPublish;

  @override
  Future<void> publishRoomEvent({required RoomEvent event}) async {
    if (throwOnPublish != null) {
      throw throwOnPublish!;
    }
    published.add(event);
  }
}

class _Select implements SelectTemplateCardUsecase {
  _Select(this.card);

  final ActionTemplateCard card;

  @override
  Future<ActionTemplateCard> execute({required String templateId}) async =>
      card;
}

class _Start implements StartTemplateCardActionUsecase {
  _Start(this.now);

  final DateTime Function() now;

  /// 最近一次开始时带的「跟着谁做」。
  String? followedUid;
  Object? throwOnStart;

  @override
  Future<TemplateCardSession> execute({
    required String roomId,
    required String userId,
    String? followedUid,
  }) async {
    if (throwOnStart != null) {
      throw throwOnStart!;
    }
    this.followedUid = followedUid;
    return TemplateCardSession(
      templateId: 'squat',
      sessionId: 'played',
      roomId: roomId,
      userId: userId,
      status: TemplateCardSessionStatus.started,
      startedAt: now(),
    );
  }
}

class _Inbox implements InboxRepository {
  final sent = <({String toUid, InboxItem item})>[];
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
  }) async {}
}

class _NoSignal implements SignalWorkoutStartUsecase {
  @override
  Future<void> execute({
    required String userId,
    required String roomId,
    required String sessionId,
    required DateTime startedAt,
  }) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final startedAt = DateTime(2026, 11, 26, 23, 55);
  const card = ActionTemplateCard(
    id: 'squat',
    name: '深蹲',
    type: ActionType.strength,
    rawType: 'strength',
    source: ActionSource.official,
    ablyActionId: 'squat',
    defaultDurationSec: 300,
  );
  final snapshot = PendingSessionSnapshot(
    sessionId: 's1',
    roomId: 'room',
    userId: 'me',
    templateId: 'my-card',
    templateName: '自建深蹲',
    actionKey: 'strength',
    durationSec: 300,
    startedAt: startedAt,
    intensityLabel: '中等',
    amounts: [CardAmount.of(CardAmountKind.reps, 15)],
  );

  late DateTime now;
  late InMemoryPendingSessionRepository pending;
  late _History history;
  late _Events events;
  late _Start start;
  late _Inbox inbox;
  late ProviderContainer container;
  late RecordingAnalyticsTracker tracker;
  // 完成那一刻房间里有没有别人;null = 算不出来。
  RoomCompany? company;
  String? companySelf;
  DateTime? companyAt;

  setUp(() {
    tracker = RecordingAnalyticsTracker();
    company = RoomCompany.none;
    companySelf = null;
    companyAt = null;
    now = startedAt.add(const Duration(minutes: 1));
    pending = InMemoryPendingSessionRepository();
    history = _History();
    events = _Events();
    start = _Start(() => now);
    inbox = _Inbox();
    container = ProviderContainer(
      overrides: [
        inboxRepositoryProvider.overrideWithValue(inbox),
        ownActionSessionClockProvider.overrideWithValue(() => now),
        pendingSessionRepositoryProvider.overrideWithValue(pending),
        actionSessionHistoryRepositoryProvider.overrideWithValue(history),
        actionTemplateEventRepositoryProvider.overrideWithValue(events),
        analyticsTrackerProvider.overrideWithValue(tracker),
        roomCompanyReaderProvider.overrideWithValue(({
          required selfUserId,
          required now,
        }) {
          companySelf = selfUserId;
          companyAt = now;
          return company ?? (throw StateError('presence unavailable'));
        }),
        recordCompletedSessionUsecaseProvider.overrideWith(
          (ref) => RecordCompletedSessionUsecase(history, now: () => now),
        ),
        recoverPendingSessionUsecaseProvider.overrideWith(
          (ref) =>
              RecoverPendingSessionUsecase(pending, history, now: () => now),
        ),
        recentSessionsProvider.overrideWith(
          (ref) => history.fetchRecentSessions(userId: 'me'),
        ),
        selectTemplateCardUsecaseProvider.overrideWithValue(_Select(card)),
        startTemplateCardActionUsecaseProvider.overrideWithValue(start),
        signalWorkoutStartUsecaseProvider.overrideWithValue(_NoSignal()),
      ],
    );
    addTearDown(container.dispose);
  });

  OwnActionSessionNotifier notifier() =>
      container.read(ownActionSessionProvider.notifier);

  /// 用冷启动恢复把一个进行中的会话放进 notifier(不经 play 的 Ably / 推送链路)。
  Future<void> resume({List<ActionTemplateCard> cards = const [card]}) async {
    await pending.save(snapshot.copyWith(templateId: card.id));
    await notifier().recoverPending(userId: 'me', cards: cards);
    expect(container.read(ownActionSessionProvider), isNotNull);
  }

  group('complete', () {
    test('房间事件发不出去:记录照样落库,快照清掉,presence 回 idle', () async {
      await resume();
      expect(container.read(ownActivityStatusProvider), isNotNull);
      events.throwOnPublish = StateError('ably suspended');
      now = startedAt.add(const Duration(minutes: 5));

      await notifier().complete();
      await pumpEventQueue();

      expect(history.recorded.single.sessionId, 's1');
      expect(await pending.load(), isNull);
      expect(container.read(ownActionSessionProvider), isNull);
      expect(container.read(ownActivityStatusProvider), isNull);
    });

    test('离线(服务端迟迟不确认):最近记录立即带上这张卡,快照不等确认就清', () async {
      history.ack = Completer<void>();
      await resume();
      expect(await container.read(recentSessionsProvider.future), isEmpty);
      now = startedAt.add(const Duration(minutes: 5));

      await notifier().complete();
      await pumpEventQueue();

      final recent = await container.read(recentSessionsProvider.future);
      expect(recent.single.sessionId, 's1');
      expect(await pending.load(), isNull);
      expect(events.published.single.type, RoomEventType.actionCompleted);
    });
  });

  group('card_completed 带上房间里有没有别人(add-launch-analytics T6)', () {
    test('房间里 1 人在线、有人在运动:others_active=1、others_exercising=1', () async {
      company = const RoomCompany(othersActive: 1, othersExercising: true);
      await resume();
      now = startedAt.add(const Duration(minutes: 5));

      await notifier().complete();
      await pumpEventQueue();

      expect(tracker.paramsOf(AnalyticsEvents.cardCompleted).single, {
        AnalyticsEvents.pDurationSec: 300,
        AnalyticsEvents.pOthersActive: 1,
        AnalyticsEvents.pOthersExercising: 1,
      });
      // 按自己的 uid、完成那一刻算
      expect(companySelf, 'me');
      expect(companyAt, startedAt.add(const Duration(minutes: 5)));
      // 同一个结果也写进运动记录(个人运动汇总的「一起做」,add-workout-streak)
      expect(history.recorded.single.othersExercising, isTrue);
    });

    test('只有自己:两个参数都是 0', () async {
      await resume();
      now = startedAt.add(const Duration(minutes: 5));

      await notifier().complete();
      await pumpEventQueue();

      final params = tracker.paramsOf(AnalyticsEvents.cardCompleted).single;
      expect(params[AnalyticsEvents.pOthersActive], 0);
      expect(params[AnalyticsEvents.pOthersExercising], 0);
      expect(history.recorded.single.othersExercising, isFalse);
    });

    test('算不出来:不带这两个参数,完成照常记下', () async {
      company = null;
      await resume();
      now = startedAt.add(const Duration(minutes: 5));

      await notifier().complete();
      await pumpEventQueue();

      expect(tracker.paramsOf(AnalyticsEvents.cardCompleted).single, {
        AnalyticsEvents.pDurationSec: 300,
      });
      expect(history.recorded.single.sessionId, 's1');
      expect(history.recorded.single.othersExercising, isNull);
    });
  });

  group('card_started 带上是不是从今日推荐打出的(add-launch-analytics T7)', () {
    test('从今日推荐打出:from_recommendation=1', () async {
      await notifier().play(
        card: card,
        roomId: 'room',
        userId: 'me',
        fromRecommendation: true,
      );
      await pumpEventQueue();

      final params = tracker.paramsOf(AnalyticsEvents.cardStarted).single;
      expect(params[AnalyticsEvents.pDurationSec], 300);
      expect(params[AnalyticsEvents.pFromRecommendation], 1);
    });

    test('普通出牌:from_recommendation=0', () async {
      await notifier().play(card: card, roomId: 'room', userId: 'me');
      await pumpEventQueue();

      final params = tracker.paramsOf(AnalyticsEvents.cardStarted).single;
      expect(params[AnalyticsEvents.pFromRecommendation], 0);
      expect(params[AnalyticsEvents.pFollowed], 0);
      // 普通出牌:不带跟着谁,也不给任何人留言
      expect(start.followedUid, isNull);
      expect(container.read(ownActivityStatusProvider)!.followedUid, isNull);
      expect(inbox.sent, isEmpty);
    });
  });

  group('跟着朋友做(add-follow-card)', () {
    // 按朋友的状态组出来的卡:时长 = 对方的剩余时间;可能不在自己的卡片列表里。
    final followCard = card.copyWith(
      id: 'friends-card',
      name: '遛狗小跑',
      defaultDurationSec: 40,
    );

    Future<void> follow() => notifier().play(
      card: followCard,
      roomId: 'room',
      userId: 'me',
      followedUid: 'lin',
      followedCardName: '遛狗小跑(对方的写法)',
    );

    test('不按 id 查卡,直接用这张;开始事件与自己的运动状态都带上跟着谁', () async {
      await follow();
      await pumpEventQueue();

      // 选中的就是传进来的这张(_Select 只会返回 card,没被用到)
      expect(
        await container
            .read(actionTemplateSelectionRepositoryProvider)
            .getSelectedTemplateCard(),
        same(followCard),
      );
      expect(start.followedUid, 'lin');
      final status = container.read(ownActivityStatusProvider)!;
      expect(status.followedUid, 'lin');
      expect(status.durationSec, 40);
      expect(status.templateName, '遛狗小跑');
    });

    test('给被跟的人留一条「跟你一起做」,卡名用对方那边的写法', () async {
      await follow();
      await pumpEventQueue();

      final sent = inbox.sent.single;
      expect(sent.toUid, 'lin');
      expect(sent.item.id, 'follow_me_played');
      expect(sent.item.type, InboxItemTypes.follow);
      expect(sent.item.fromUid, 'me');
      expect(sent.item.roomId, 'room');
      expect(sent.item.cardName, '遛狗小跑(对方的写法)');
    });

    test('留言写不成:不影响运动', () async {
      inbox.throwOnSend = StateError('permission-denied');
      await follow();
      await pumpEventQueue();

      expect(container.read(ownActionSessionProvider), isNotNull);
    });

    test('开始失败:没有会话,也不给对方留言', () async {
      start.throwOnStart = StateError('ably down');
      await expectLater(follow(), throwsStateError);
      await pumpEventQueue();

      expect(container.read(ownActionSessionProvider), isNull);
      expect(inbox.sent, isEmpty);
    });

    test('埋点:跟做的 followed=1,普通出牌 followed=0', () async {
      await follow();
      await pumpEventQueue();
      expect(
        tracker
            .paramsOf(AnalyticsEvents.cardStarted)
            .single[AnalyticsEvents.pFollowed],
        1,
      );
    });

    test('做完:记录里的时长是对齐后的时长,并写着跟的是谁', () async {
      await follow();
      now = now.add(const Duration(seconds: 40));
      await notifier().complete();
      await pumpEventQueue();

      final record = history.recorded.single;
      expect(record.followedUid, 'lin');
      expect(record.durationSec, 40);
      // (templateId 来自开始用例返回的会话,这里的替身固定返回 squat,不在此断言)
      expect(record.templateName, '遛狗小跑');
    });

    test('做完之后再打一张普通的卡:不再带着跟的是谁', () async {
      await follow();
      now = now.add(const Duration(seconds: 40));
      await notifier().complete();
      await notifier().play(card: card, roomId: 'room', userId: 'me');
      now = now.add(const Duration(minutes: 5));
      await notifier().complete();
      await pumpEventQueue();

      expect(history.recorded.last.followedUid, isNull);
      expect(start.followedUid, isNull);
      expect(inbox.sent, hasLength(1));
    });

    test('本机快照带着跟的是谁:被结束后补记的记录也写着', () async {
      await follow();
      await pumpEventQueue();
      expect((await pending.load())!.followedUid, 'lin');

      // 模拟被系统结束:新的进程里只有快照
      final saved = (await pending.load())!;
      final fresh = InMemoryPendingSessionRepository();
      await fresh.save(saved);
      final later = saved.endsAt.add(const Duration(hours: 1));
      final result = await RecoverPendingSessionUsecase(
        fresh,
        history,
        now: () => later,
      ).execute(userId: 'me');

      expect(result, isA<ExpiredSessionRecorded>());
      expect(history.recorded.single.followedUid, 'lin');
      expect(history.recorded.single.othersExercising, isNull);
    });

    test('冷启动恢复进行中的跟做:运动状态仍带着跟的是谁,做完照样记下', () async {
      await pending.save(
        snapshot.copyWith(templateId: card.id, followedUid: 'lin'),
      );
      await notifier().recoverPending(userId: 'me', cards: const [card]);
      expect(container.read(ownActivityStatusProvider)!.followedUid, 'lin');

      now = startedAt.add(const Duration(minutes: 5));
      await notifier().complete();
      await pumpEventQueue();
      expect(history.recorded.single.followedUid, 'lin');
    });
  });

  group('回到前台', () {
    test('还没到点:不完成', () async {
      await resume();
      now = startedAt.add(const Duration(minutes: 4));
      notifier().completeIfOverdue();
      await pumpEventQueue();
      expect(container.read(ownActionSessionProvider), isNotNull);
      expect(history.recorded, isEmpty);
    });

    test('后台期间已到点:立即完成,完成时刻记在到点那一刻', () async {
      await resume();
      // 23:55 开始的 5 分钟卡,第二天 8 点才回到前台
      now = DateTime(2026, 11, 27, 8);
      notifier().completeIfOverdue();
      await pumpEventQueue();
      expect(container.read(ownActionSessionProvider), isNull);
      expect(
        history.recorded.single.completedAt,
        startedAt.add(const Duration(minutes: 5)),
      );
    });
  });

  group('冷启动恢复', () {
    test('卡片列表里找不到这张卡:用快照还原继续,完成时照样记下', () async {
      await pending.save(snapshot);
      await notifier().recoverPending(userId: 'me', cards: const [card]);

      final session = container.read(ownActionSessionProvider);
      expect(session?.sessionId, 's1');
      expect(await pending.load(), isNotNull);

      now = startedAt.add(const Duration(minutes: 5));
      await notifier().complete();
      await pumpEventQueue();

      final record = history.recorded.single;
      expect(record.templateId, 'my-card');
      expect(record.templateName, '自建深蹲');
      expect(record.durationSec, 300);
      expect(record.intensityLabel, '中等');
      expect(record.amounts, [CardAmount.of(CardAmountKind.reps, 15)]);
      expect(await pending.load(), isNull);
    });
  });
}
