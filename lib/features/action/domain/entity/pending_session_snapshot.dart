import 'package:freezed_annotation/freezed_annotation.dart';

import 'action_template_card.dart';
import 'action_type.dart';
import 'card_amount.dart';

part 'pending_session_snapshot.freezed.dart';

/// 本机正在进行的运动会话快照(本地持久化,用于 app 被杀后恢复)。
/// 只存重建一条 ActionSessionRecord 所需的最小事实;完成时刻 = startedAt + durationSec。
@freezed
abstract class PendingSessionSnapshot with _$PendingSessionSnapshot {
  const PendingSessionSnapshot._();

  const factory PendingSessionSnapshot({
    required String sessionId,
    required String roomId,
    required String userId,
    required String templateId,
    required String templateName,
    required String actionKey,
    required int durationSec,
    required DateTime startedAt,
    String? motionId,
    String? intensityLabel,
    @Default(<CardAmount>[]) List<CardAmount> amounts,

    /// 这张卡是跟着谁做的(add-follow-card):被结束后补记的记录仍然写着跟的是谁。
    String? followedUid,
  }) = _PendingSessionSnapshot;

  DateTime get endsAt => startedAt.add(Duration(seconds: durationSec));

  bool isExpiredAt(DateTime now) => !now.isBefore(endsAt);

  int remainingSecAt(DateTime now) {
    final seconds = endsAt.difference(now).inSeconds;
    return seconds < 0 ? 0 : seconds;
  }

  /// 从快照还原一张够用的卡:恢复时在卡片列表里找不到这张卡
  /// (自建卡读取失败 / 已被删除)也能把这次运动做完、记下来。
  /// 没存的字段按自建卡的约定兜底(ablyActionId 沿用类型原文)。
  ActionTemplateCard toCard() => ActionTemplateCard(
    id: templateId,
    name: templateName,
    type: ActionType.fromRaw(actionKey),
    rawType: actionKey,
    ablyActionId: actionKey,
    defaultDurationSec: durationSec,
    intensityBaseline: CardAmount.baseline(
      label: intensityLabel,
      amounts: amounts,
    ),
    motionId: motionId,
  );

  Map<String, dynamic> toMap() => {
    'sessionId': sessionId,
    'roomId': roomId,
    'userId': userId,
    'templateId': templateId,
    'templateName': templateName,
    'actionKey': actionKey,
    'durationSec': durationSec,
    'startedAt': startedAt.toUtc().toIso8601String(),
    if (motionId != null) 'motionId': motionId,
    if (intensityLabel != null) 'intensityLabel': intensityLabel,
    if (amounts.isNotEmpty)
      'amounts': [for (final amount in amounts) amount.toMap()],
    if (followedUid != null) 'followedUid': followedUid,
  };

  static String? _optional(Object? value) {
    final text = value?.toString().trim();
    return (text == null || text.isEmpty) ? null : text;
  }

  static PendingSessionSnapshot? fromMap(Object? source) {
    if (source is! Map) {
      return null;
    }
    final startedAt = DateTime.tryParse('${source['startedAt'] ?? ''}');
    final durationSec = int.tryParse('${source['durationSec'] ?? ''}');
    final sessionId = '${source['sessionId'] ?? ''}';
    if (startedAt == null || durationSec == null || sessionId.isEmpty) {
      return null;
    }
    return PendingSessionSnapshot(
      sessionId: sessionId,
      roomId: '${source['roomId'] ?? ''}',
      userId: '${source['userId'] ?? ''}',
      templateId: '${source['templateId'] ?? ''}',
      templateName: '${source['templateName'] ?? ''}',
      actionKey: '${source['actionKey'] ?? ''}',
      durationSec: durationSec,
      startedAt: startedAt.toLocal(),
      motionId: _optional(source['motionId']),
      intensityLabel: _optional(source['intensityLabel']),
      amounts: CardAmount.listFrom(source['amounts']),
      followedUid: _optional(source['followedUid']),
    );
  }
}
