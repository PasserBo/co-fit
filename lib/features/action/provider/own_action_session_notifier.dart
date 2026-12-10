import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics_events.dart';
import '../../../core/analytics/analytics_provider.dart';
import '../../../firestore/ably_state_machine.dart';
import '../../room/domain/entity/user_activity_status_entity.dart';
import '../../room/domain/room_company.dart';
import '../../inbox/domain/entity/inbox_item.dart';
import '../../inbox/provider/inbox_providers.dart';
import '../../notification/provider/notification_providers.dart';
import '../../room/provider/own_activity_status_provider.dart';
import '../../room/provider/room_company_provider.dart';
import '../domain/entity/action_template_card.dart';
import '../domain/entity/pending_session_snapshot.dart';
import '../domain/entity/template_card_session.dart';
import '../presentation/action_template_usecase_provider.dart';
import '../usecase/recover_pending_session_usecase.dart';
import 'action_session_history_providers.dart';
import 'pending_session_providers.dart';
import 'action_decks_provider.dart';

/// 自己的运动会话生命周期(实测问题 1 的修复):
/// play → 发布 started 事件 + **写 presence.activity(active)**(晚进房者的快照来源)
///       + 本地倒计时;
/// 计时结束 → 发布 completed 事件 + presence.activity 回 idle。
///
/// 两条通道输出同一形状(UserActivityStatusEntity 的 map),
/// 与事件流折叠(RoomActivitySnapshot)天然互补。
///
/// 本地持久化:play 时写 PendingSessionSnapshot,complete 时清;
/// 冷启动经 [recoverPending] 补记过期会话或恢复进行中的倒计时
/// (修复「会话中 app 被杀 → 打卡记录丢失」)。
///
/// 倒计时在后台不可靠(iOS 挂起时 Timer 不走),回到前台时经
/// [completeIfOverdue] 核对一次:已到点就立即完成。
class OwnActionSessionNotifier extends Notifier<TemplateCardSession?> {
  Timer? _completionTimer;
  ActionTemplateCard? _activeCard;

  /// 正在做的这张卡是跟着谁做的(add-follow-card);不是跟做为 null。
  String? _followedUid;

  @override
  TemplateCardSession? build() {
    final lifecycle = AppLifecycleListener(onResume: completeIfOverdue);
    ref.onDispose(() {
      _completionTimer?.cancel();
      lifecycle.dispose();
    });
    return null;
  }

  DateTime _now() => ref.read(ownActionSessionClockProvider)();

  /// [fromRecommendation]:这张卡是点了今日推荐之后打出的(只用于埋点)。
  ///
  /// [followedUid]:跟着这位朋友做(add-follow-card)。这时 [card] 是按对方的状态
  /// 组出来的(时长 = 对方的剩余时间,可能是不在自己卡片列表里的临时卡),
  /// 所以不按 id 去查卡,直接用它。[followedCardName] 是对方那边显示的卡名,
  /// 写进留给对方的「某某跟你一起做了…」里。
  Future<void> play({
    required ActionTemplateCard card,
    required String roomId,
    required String userId,
    bool fromRecommendation = false,
    String? followedUid,
    String? followedCardName,
  }) async {
    if (followedUid == null) {
      await ref
          .read(selectTemplateCardUsecaseProvider)
          .execute(templateId: card.id);
    } else {
      await ref
          .read(actionTemplateSelectionRepositoryProvider)
          .setSelectedTemplateCard(card);
    }
    final session = await ref
        .read(startTemplateCardActionUsecaseProvider)
        .execute(roomId: roomId, userId: userId, followedUid: followedUid);

    await _updatePresence(
      roomId: roomId,
      userId: userId,
      status: UserActivityStatusEntity(
        activityState: UserActivityState.active,
        actionKey: card.rawType,
        durationSec: card.defaultDurationSec,
        remainingSec: card.defaultDurationSec,
        sessionId: session.sessionId,
        templateId: card.id,
        templateName: card.name,
        motionId: card.motionId,
        followedUid: followedUid,
        updatedAtEpochMs: session.startedAt.millisecondsSinceEpoch,
      ),
    );

    _armTimer(Duration(seconds: card.defaultDurationSec));
    _activeCard = card;
    _followedUid = followedUid;
    state = session;

    // 告诉被跟的人「某某跟你一起做」:对方不在前台时回来能看到;失败不影响运动。
    if (followedUid != null) {
      unawaited(
        ref
            .read(inboxRepositoryProvider)
            .send(
              toUid: followedUid,
              item: InboxItem.outgoing(
                type: InboxItemTypes.follow,
                fromUid: userId,
                roomId: roomId,
                sessionId: session.sessionId,
                cardName: followedCardName ?? card.name,
              ),
            )
            .catchError((Object error) {
              debugPrint('follow inbox write failed: $error');
            }),
      );
    }

    // 告诉服务端「开始运动了」,由它推送给伙伴;失败不影响运动。
    unawaited(_signalStart(session));
    unawaited(
      ref.read(analyticsTrackerProvider).log(AnalyticsEvents.cardStarted, {
        AnalyticsEvents.pDurationSec: card.defaultDurationSec,
        AnalyticsEvents.pHandKind: ?_handKind(),
        AnalyticsEvents.pFromRecommendation: AnalyticsEvents.flag(
          fromRecommendation,
        ),
        AnalyticsEvents.pFollowed: AnalyticsEvents.flag(followedUid != null),
      }),
    );

    // 持久化失败不影响会话(只是失去被杀后的恢复能力)。
    unawaited(
      ref
          .read(pendingSessionRepositoryProvider)
          .save(
            PendingSessionSnapshot(
              sessionId: session.sessionId,
              roomId: roomId,
              userId: userId,
              templateId: card.id,
              templateName: card.name,
              actionKey: card.rawType,
              durationSec: card.defaultDurationSec,
              startedAt: session.startedAt,
              motionId: card.motionId,
              intensityLabel: card.intensityLabel.isEmpty
                  ? null
                  : card.intensityLabel,
              amounts: card.amounts,
              followedUid: followedUid,
            ),
          )
          .catchError((Object error) {
            debugPrint('pendingSession save failed: $error');
          }),
    );
  }

  /// 开始这张卡时手牌是官方牌组还是我的(埋点 `hand_kind`);还没读到为 null。
  String? _handKind() {
    try {
      final hand = ref.read(activePlayableDeckProvider);
      if (hand == null) {
        return null;
      }
      return hand.isOfficial
          ? AnalyticsEvents.kindOfficial
          : AnalyticsEvents.kindMine;
    } catch (_) {
      return null;
    }
  }

  void _armTimer(Duration remaining) {
    _completionTimer?.cancel();
    _completionTimer = Timer(remaining, () => unawaited(complete()));
  }

  /// 冷启动恢复(bootstrap 在房间订阅完成后调用):
  /// 过期 → usecase 已补记,刷新历史;进行中 → 重建 state + 剩余倒计时 + presence。
  /// 卡片列表里找不到这张卡(自建卡读取失败 / 已被删除)时用快照还原的卡继续,
  /// 不丢这次运动。
  Future<void> recoverPending({
    required String userId,
    required List<ActionTemplateCard> cards,
  }) async {
    final result = await ref
        .read(recoverPendingSessionUsecaseProvider)
        .execute(userId: userId);
    switch (result) {
      case NoPendingSession():
        return;
      case ExpiredSessionRecorded():
        ref.invalidate(recentSessionsProvider);
        return;
      case SessionStillRunning(:final snapshot):
        if (state != null) {
          return; // 本进程已有会话,不覆盖
        }
        ActionTemplateCard? found;
        for (final c in cards) {
          if (c.id == snapshot.templateId) {
            found = c;
            break;
          }
        }
        final card = found ?? snapshot.toCard();
        final now = _now();
        final remaining = snapshot.remainingSecAt(now);
        _activeCard = card;
        _followedUid = snapshot.followedUid;
        state = TemplateCardSession(
          templateId: snapshot.templateId,
          sessionId: snapshot.sessionId,
          roomId: snapshot.roomId,
          userId: snapshot.userId,
          status: TemplateCardSessionStatus.started,
          startedAt: snapshot.startedAt,
        );
        _armTimer(Duration(seconds: remaining));
        await _updatePresence(
          roomId: snapshot.roomId,
          userId: userId,
          status: UserActivityStatusEntity(
            activityState: UserActivityState.active,
            actionKey: snapshot.actionKey,
            durationSec: snapshot.durationSec,
            remainingSec: remaining,
            sessionId: snapshot.sessionId,
            templateId: snapshot.templateId,
            templateName: snapshot.templateName,
            motionId: snapshot.motionId ?? card.motionId,
            followedUid: snapshot.followedUid,
            updatedAtEpochMs: now.millisecondsSinceEpoch,
          ),
        );
    }
  }

  /// 回到前台时调用:倒计时已经过点(后台里 Timer 没走)就立即完成。
  void completeIfOverdue() {
    final session = state;
    final card = _activeCard;
    if (session == null || card == null) {
      return;
    }
    final endsAt = session.startedAt.add(
      Duration(seconds: card.defaultDurationSec),
    );
    if (!_now().isBefore(endsAt)) {
      unawaited(complete());
    }
  }

  /// 会话结束(计时到点;也可由未来的「提前结束」入口调用)。
  ///
  /// 顺序:先发出打卡记录的写入,再清本机快照,最后才发房间事件 / 改 presence。
  /// 房间事件发不出去(Ably 断线 / 挂起)不能让记录丢掉,也不能挡住 presence 回 idle。
  Future<void> complete() async {
    final session = state;
    final card = _activeCard;
    _completionTimer?.cancel();
    if (session == null || card == null) {
      return;
    }
    final followedUid = _followedUid;
    state = null;
    _activeCard = null;
    _followedUid = null;

    // 完成这一刻房间里有没有别人:埋点要用,也写进记录(个人运动汇总的「一起做」)。
    final company = _roomCompany(session.userId);

    // 1. 打卡记录落库:写入一旦发出就进 Firestore 本地缓存(离线由 SDK 补发),
    //    之后才清快照。服务端确认要等联网,所以不等它。
    final recording = ref
        .read(recordCompletedSessionUsecaseProvider)
        .execute(
          session: session,
          card: card,
          othersExercising: company?.othersExercising,
          followedUid: followedUid,
        );
    // 读最近记录时本地缓存带着未确认的写入:立即刷新,离线也能马上算进今日进度 / memo;
    // 服务端确认后再刷一次。
    ref.invalidate(recentSessionsProvider);
    unawaited(
      recording.then((_) => ref.invalidate(recentSessionsProvider)).catchError((
        Object error,
      ) {
        debugPrint('recordCompletedSession failed: $error');
      }),
    );
    unawaited(
      ref.read(pendingSessionRepositoryProvider).clear().catchError((Object e) {
        debugPrint('pendingSession clear failed: $e');
      }),
    );
    unawaited(
      ref.read(analyticsTrackerProvider).log(AnalyticsEvents.cardCompleted, {
        AnalyticsEvents.pDurationSec: card.defaultDurationSec,
        if (company != null) ...{
          AnalyticsEvents.pOthersActive: company.othersActive,
          AnalyticsEvents.pOthersExercising: AnalyticsEvents.flag(
            company.othersExercising,
          ),
        },
      }),
    );

    // 2. 房间事件:失败只记日志(presence 回 idle 仍会让伙伴看到结束)。
    try {
      await ref
          .read(completeTemplateCardActionUsecaseProvider)
          .execute(session: session, card: card);
    } catch (error) {
      debugPrint('action_completed publish failed: $error');
    }

    await _updatePresence(
      roomId: session.roomId,
      userId: session.userId,
      status: UserActivityStatusEntity(
        activityState: UserActivityState.idle,
        updatedAtEpochMs: _now().millisecondsSinceEpoch,
      ),
    );
  }

  /// 完成这一刻房间里有没有别人(埋点 `others_active` / `others_exercising`);
  /// 算不出来就不带这两个参数,绝不影响完成。
  RoomCompany? _roomCompany(String userId) {
    try {
      return ref.read(roomCompanyReaderProvider)(
        selfUserId: userId,
        now: _now(),
      );
    } catch (error) {
      debugPrint('room company unavailable: $error');
      return null;
    }
  }

  Future<void> _signalStart(TemplateCardSession session) async {
    try {
      await ref
          .read(signalWorkoutStartUsecaseProvider)
          .execute(
            userId: session.userId,
            roomId: session.roomId,
            sessionId: session.sessionId,
            startedAt: session.startedAt,
          );
    } catch (error) {
      debugPrint('workout start signal failed: $error');
    }
  }

  Future<void> _updatePresence({
    required String roomId,
    required String userId,
    required UserActivityStatusEntity status,
  }) {
    // 同步单一事实源:重连重申/进新房间时由 AblyRuntimeNotifier 读取。
    ref
        .read(ownActivityStatusProvider.notifier)
        .set(status.activityState == UserActivityState.idle ? null : status);
    // 广播到所有已订阅房间:同一个人同时在几个房间,运动状态处处一致
    // (事件流只发到打牌的那间;其余房间靠 presence 快照反哺折叠)。
    return ref.read(ablyRuntimeProvider.notifier).reassertPresence();
  }
}

/// 现在几点(测试里覆盖)。
final ownActionSessionClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});

final ownActionSessionProvider =
    NotifierProvider<OwnActionSessionNotifier, TemplateCardSession?>(
      OwnActionSessionNotifier.new,
    );
