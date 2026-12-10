import '../domain/action_session_history_repository.dart';
import '../domain/entity/action_session_record.dart';
import '../domain/entity/action_template_card.dart';
import '../domain/entity/template_card_session.dart';

/// 会话完成后落库打卡记录(users/{uid}/sessions)。
/// 由 OwnActionSessionNotifier.complete() fire-and-forget 调用,
/// 失败不阻塞 UI 与 presence 流。
///
/// completedAt 不晚于 startedAt + 时长:iOS 挂起 App 时倒计时要等回到前台才触发,
/// 23:55 开始的 5 分钟卡到第二天 8 点才完成,也要记在 0:00(与被杀补记同一口径)。
class RecordCompletedSessionUsecase {
  RecordCompletedSessionUsecase(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final ActionSessionHistoryRepository _repository;
  final DateTime Function() _now;

  /// [othersExercising]:完成这一刻房间里有没有别人也在做一张卡(算不出来传 null);
  /// [followedUid]:这张卡是跟着谁做的。两项都给个人运动汇总用(「一起做」)。
  Future<ActionSessionRecord> execute({
    required TemplateCardSession session,
    required ActionTemplateCard card,
    bool? othersExercising,
    String? followedUid,
  }) async {
    final now = _now();
    final endsAt = session.startedAt.add(
      Duration(seconds: card.defaultDurationSec),
    );
    final record = ActionSessionRecord(
      sessionId: session.sessionId,
      roomId: session.roomId,
      userId: session.userId,
      templateId: session.templateId,
      templateName: card.name,
      actionKey: card.rawType,
      motionId: card.motionId,
      intensityLabel: card.intensityLabel.isEmpty ? null : card.intensityLabel,
      amounts: card.amounts,
      durationSec: card.defaultDurationSec,
      startedAt: session.startedAt,
      completedAt: now.isAfter(endsAt) ? endsAt : now,
      utcOffsetMinutes: now.timeZoneOffset.inMinutes,
      othersExercising: othersExercising,
      followedUid: followedUid,
    );
    await _repository.recordSession(record);
    return record;
  }
}
