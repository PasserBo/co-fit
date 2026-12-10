import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/action_session_history_repository.dart';
import '../domain/entity/action_session_record.dart';
import '../domain/entity/pending_session_snapshot.dart';
import '../domain/pending_session_repository.dart';

/// 恢复结果:无 / 已过期并补记打卡 / 仍在进行(由调用方恢复计时与 presence)。
sealed class PendingSessionRecovery {
  const PendingSessionRecovery();
}

class NoPendingSession extends PendingSessionRecovery {
  const NoPendingSession();
}

class ExpiredSessionRecorded extends PendingSessionRecovery {
  const ExpiredSessionRecorded(this.record);
  final ActionSessionRecord record;
}

class SessionStillRunning extends PendingSessionRecovery {
  const SessionStillRunning(this.snapshot);
  final PendingSessionSnapshot snapshot;
}

/// 冷启动 / 重新登录时调用:
/// - 快照不属于当前用户 → 丢弃;
/// - endsAt 已过 → 以 endsAt 为 completedAt 补记一条打卡(修复「会话中被杀则记录丢失」),清快照;
/// - 仍在进行 → 原样返回,调用方恢复倒计时与 presence(快照保留,完成时再清)。
/// 补记失败时**保留快照**,下次启动再试。
class RecoverPendingSessionUsecase {
  RecoverPendingSessionUsecase(
    this._pending,
    this._history, {
    DateTime Function()? now,
    Duration ackWait = const Duration(seconds: 2),
  }) : _now = now ?? DateTime.now,
       _ackWait = ackWait;

  final PendingSessionRepository _pending;
  final ActionSessionHistoryRepository _history;
  final DateTime Function() _now;
  final Duration _ackWait;

  Future<PendingSessionRecovery> execute({required String userId}) async {
    final snapshot = await _pending.load();
    if (snapshot == null) {
      return const NoPendingSession();
    }
    if (snapshot.userId != userId) {
      await _pending.clear();
      return const NoPendingSession();
    }
    final now = _now();
    if (!snapshot.isExpiredAt(now)) {
      return SessionStillRunning(snapshot);
    }
    final record = ActionSessionRecord(
      sessionId: snapshot.sessionId,
      roomId: snapshot.roomId,
      userId: snapshot.userId,
      templateId: snapshot.templateId,
      templateName: snapshot.templateName,
      actionKey: snapshot.actionKey,
      durationSec: snapshot.durationSec,
      startedAt: snapshot.startedAt,
      completedAt: snapshot.endsAt,
      motionId: snapshot.motionId,
      intensityLabel: snapshot.intensityLabel,
      amounts: snapshot.amounts,
      // 当时房间里有没有别人已经无从知道:不带 othersExercising;
      // 跟着谁做是开始时就定下的,照样记下(算一起做)。
      utcOffsetMinutes: now.timeZoneOffset.inMinutes,
      followedUid: snapshot.followedUid,
    );
    // 写入发出即进 Firestore 本地缓存(离线由 SDK 补发),但服务端确认要等联网——
    // 离线冷启动不能卡在这里。只等 [_ackWait]:期间报错 = 写入没发出去,保留快照
    // 下次再补;还没回 = 已排队,清快照(再补一次会变成对已有记录的 update,被 rules 拒绝)。
    final write = _history.recordSession(record);
    try {
      await write.timeout(_ackWait);
    } on TimeoutException {
      unawaited(
        write.catchError((Object error) {
          debugPrint('recover pending session write failed: $error');
        }),
      );
    }
    await _pending.clear();
    return ExpiredSessionRecorded(record);
  }
}
