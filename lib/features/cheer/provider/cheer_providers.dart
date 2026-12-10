import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/cofit_dimens.dart';
import '../../action/presentation/action_template_usecase_provider.dart';
import '../../auth/provider/auth_state_provider.dart';
import '../../block/provider/block_providers.dart';
import '../../inbox/domain/entity/inbox_item.dart';
import '../../inbox/provider/inbox_providers.dart';
import '../../room/domain/entity/room_event.dart';
import '../../room/presentation/room_browser_provider.dart';
import '../domain/entity/live_cheer.dart';
import '../usecase/send_cheer_usecase.dart';

final sendCheerUsecaseProvider = Provider<SendCheerUsecase>((ref) {
  return SendCheerUsecase(
    publish: (event) => ref
        .read(actionTemplateEventRepositoryProvider)
        .publishRoomEvent(event: event),
    inbox: ref.watch(inboxRepositoryProvider),
  );
});

/// 这次打开 App 以来,我给谁的哪张卡加过油(spec: 一张卡只能加油一次)。
/// 只记在内存里:重启后服务端的记录仍然挡着重复留言。
class SentCheersNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  static String keyOf(String targetUid, String sessionId) =>
      '$targetUid|$sessionId';

  bool contains(String targetUid, String sessionId) =>
      state.contains(keyOf(targetUid, sessionId));

  void add(String targetUid, String sessionId) {
    state = {...state, keyOf(targetUid, sessionId)};
  }
}

final sentCheersProvider = NotifierProvider<SentCheersNotifier, Set<String>>(
  SentCheersNotifier.new,
);

/// 现在几点(测试里覆盖)。
final cheerClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});

/// App 此刻是不是在前台(测试里覆盖)。null(还没有生命周期信息)按在前台算。
final appInForegroundProvider = Provider<bool Function()>((ref) {
  return () {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  };
});

/// 正在显示的加油:房间 → 被加油的人 → 那一次加油。每个人头顶同时只显示最新的一个,
/// [CoFitMotion.cheerPop] 之后消失。
///
/// 来源是房间实时消息里的 `cheer`。过屏蔽过滤:发出的人或被加油的人被我屏蔽的不显示;
/// 屏蔽名单还没读到时都不显示。被加油的是自己、且 App 在前台 → 轻触感,
/// 并把留给我的那条记录删掉(当场看到了,不必再进「你不在时」)。
class LiveCheersNotifier extends Notifier<Map<String, Map<String, LiveCheer>>> {
  /// 太旧的消息不显示(重连后补到的历史消息)。
  static const freshness = Duration(seconds: 10);

  final _handled = <String>{};
  final _timers = <String, Timer>{};

  @override
  Map<String, Map<String, LiveCheer>> build() {
    ref.onDispose(() {
      for (final timer in _timers.values) {
        timer.cancel();
      }
      _timers.clear();
    });
    ref.listen<Map<String, List<RoomEvent>>>(
      roomBrowserProvider.select((state) => state.eventsByRoom),
      (_, next) => _scan(next),
      fireImmediately: true,
    );
    return const {};
  }

  void _scan(Map<String, List<RoomEvent>> eventsByRoom) {
    for (final events in eventsByRoom.values) {
      for (final event in events) {
        if (event.type != RoomEventType.cheer || !_handled.add(event.eventId)) {
          continue;
        }
        final cheer = LiveCheer.fromEvent(event);
        if (cheer != null) {
          _show(cheer);
        }
      }
    }
  }

  void _show(LiveCheer cheer) {
    final now = ref.read(cheerClockProvider)();
    if (now.difference(cheer.at).abs() > freshness) {
      return;
    }
    final blocked = ref.read(blockedUserIdsProvider);
    if (blocked == null ||
        blocked.contains(cheer.fromUid) ||
        blocked.contains(cheer.targetUid)) {
      return;
    }
    final room = {...?state[cheer.roomId], cheer.targetUid: cheer};
    state = {...state, cheer.roomId: room};

    final slot = '${cheer.roomId}|${cheer.targetUid}';
    _timers.remove(slot)?.cancel();
    _timers[slot] = Timer(CoFitMotion.cheerPop, () {
      _timers.remove(slot);
      _hide(cheer);
    });

    final selfId = ref.read(currentUserIdProvider);
    if (cheer.targetUid == selfId && ref.read(appInForegroundProvider)()) {
      unawaited(HapticFeedback.lightImpact());
      unawaited(
        ref
            .read(inboxControllerProvider.notifier)
            .markSeen(
              type: InboxItemTypes.cheer,
              fromUid: cheer.fromUid,
              sessionId: cheer.sessionId,
            ),
      );
    }
  }

  void _hide(LiveCheer cheer) {
    final room = state[cheer.roomId];
    if (room == null || room[cheer.targetUid]?.eventId != cheer.eventId) {
      return;
    }
    final nextRoom = {...room}..remove(cheer.targetUid);
    final next = {...state};
    if (nextRoom.isEmpty) {
      next.remove(cheer.roomId);
    } else {
      next[cheer.roomId] = nextRoom;
    }
    state = next;
  }
}

final liveCheersProvider =
    NotifierProvider<LiveCheersNotifier, Map<String, Map<String, LiveCheer>>>(
      LiveCheersNotifier.new,
    );

/// 某个房间里正在显示的加油:被加油的人 → 那一次。
final roomLiveCheersProvider = Provider.family<Map<String, LiveCheer>, String>((
  ref,
  roomId,
) {
  return ref.watch(liveCheersProvider.select((state) => state[roomId])) ??
      const {};
});

/// 正在显示的、给我的加油(不管发在哪个房间:我的小人不随房间切换)。
final selfLiveCheerProvider = Provider<LiveCheer?>((ref) {
  final selfId = ref.watch(currentUserIdProvider);
  if (selfId == null) {
    return null;
  }
  LiveCheer? latest;
  for (final room in ref.watch(liveCheersProvider).values) {
    final cheer = room[selfId];
    if (cheer != null && (latest == null || cheer.at.isAfter(latest.at))) {
      latest = cheer;
    }
  }
  return latest;
});
