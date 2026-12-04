import '../../../core/l10n/l10n.dart';
import '../../action/domain/entity/action_source.dart';
import '../../action/domain/entity/action_template_card.dart';
import '../../avatar/presentation/motion_names.dart';
import '../../room/domain/entity/room_presence_member.dart';
import '../../room/domain/entity/user_activity_status_entity.dart';
import '../domain/entity/welcome_tour_demo.dart';

// 演示数据([WelcomeTourDemo],只有键)→ 当前语言下可以直接交给
// 手牌 / 场景组件的展示数据。给人看的字都在这里按语言取。

/// 演示手牌:卡名 = 动作名。强度照官方卡的样子存档位的键,不是显示文字。
List<ActionTemplateCard> welcomeTourCards(AppLocalizations l10n) {
  return [
    for (final card in WelcomeTourDemo.cards)
      ActionTemplateCard(
        id: card.id,
        name: motionDisplayName(l10n, card.motionId) ?? card.id,
        type: card.type,
        rawType: card.rawType,
        source: ActionSource.official,
        ablyActionId: card.ablyActionId,
        defaultDurationSec: card.defaultDurationSec,
        intensityBaseline: <String, dynamic>{'label': card.intensity},
        motionId: card.motionId,
        order: card.order,
      ),
  ];
}

/// 示例小人:都在运动中。`remainingSec` 留空,气泡只显示动作名。
List<RoomPresenceMember> welcomeTourSampleMembers(AppLocalizations l10n) {
  return [
    for (final member in WelcomeTourDemo.sampleMembers)
      RoomPresenceMember(
        clientId: member.userId,
        userId: member.userId,
        nickname: l10n.tourSampleNickname(member.label),
        activityStatus: UserActivityStatusEntity(
          activityState: UserActivityState.active,
          actionKey: member.actionKey,
          templateName: motionDisplayName(l10n, member.motionId),
          motionId: member.motionId,
        ),
      ),
  ];
}
