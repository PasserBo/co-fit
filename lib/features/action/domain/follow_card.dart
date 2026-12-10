import '../../room/domain/entity/user_activity_status_entity.dart';
import 'entity/action_source.dart';
import 'entity/action_template_card.dart';
import 'entity/action_type.dart';

/// 朋友这张卡剩余时间少于这么多秒就不给跟了(是内容:跟上去也来不及做)。
const followMinRemainingSec = 10;

/// 能不能跟着朋友做他正在做的这张卡;能 → 返回要打出的卡,不能 → null
/// (spec follow-card: 跟着朋友做同一张卡 / 时间与动作对齐)。
///
/// - 对方必须正在做(没有暂停)、知道是哪一次(有 sessionId)、剩余时间够;
///   自己不能正在做卡。
/// - 卡:对方的卡在 [cards](我现在可用的卡)里 → 用我这张(名字是我的语言);
///   否则用对方状态里的名字、类型、动作临时组一张(不进任何牌组)。
/// - 时长一律改成对方此刻的剩余秒数:两个人同时做完。
ActionTemplateCard? followCardOf({
  required UserActivityStatusEntity status,
  required bool selfExercising,
  required List<ActionTemplateCard> cards,
  int minRemainingSec = followMinRemainingSec,
}) {
  final sessionId = status.sessionId;
  final remaining = status.remainingSec ?? 0;
  if (selfExercising ||
      status.activityState != UserActivityState.active ||
      sessionId == null ||
      remaining < minRemainingSec) {
    return null;
  }
  final templateId = status.templateId;
  if (templateId != null) {
    for (final card in cards) {
      if (card.id == templateId) {
        return card.copyWith(defaultDurationSec: remaining);
      }
    }
  }
  final rawType = status.actionKey ?? '';
  final name = status.templateName ?? rawType;
  if (name.isEmpty) {
    return null;
  }
  return ActionTemplateCard(
    id: templateId ?? 'follow-$sessionId',
    name: name,
    type: ActionType.fromRaw(rawType),
    rawType: rawType,
    source: ActionSource.friendShared,
    ablyActionId: rawType,
    defaultDurationSec: remaining,
    motionId: status.motionId,
  );
}
