import '../../../action/domain/entity/action_type.dart';
import '../../../action/domain/entity/card_intensity.dart';

/// 演示手牌里的一张官方卡:只有键与数值,没有给人看的字。
///
/// 卡名按 [motionId] 的动作名在 presentation(`welcome_tour_demo_content.dart`)
/// 里换成当前语言的文字——演示在登录前出现,每种语言都要对。
/// [intensity] 是强度档位的键([CardIntensity],与官方卡数据里存的值相同),
/// 要显示时和别的卡一样按键取文案。
class WelcomeTourDemoCard {
  const WelcomeTourDemoCard({
    required this.id,
    required this.type,
    required this.rawType,
    required this.ablyActionId,
    required this.defaultDurationSec,
    required this.intensity,
    required this.motionId,
    required this.order,
  });

  final String id;
  final ActionType type;
  final String rawType;
  final String ablyActionId;
  final int defaultDurationSec;
  final String intensity;
  final String motionId;
  final int order;
}

/// 一个示例小人:只有键。昵称是「示例 + [label]」,动作名按 [motionId] 取,
/// 同样在 presentation 里按语言换成文字。
class WelcomeTourSampleMember {
  const WelcomeTourSampleMember({
    required this.userId,
    required this.label,
    required this.actionKey,
    required this.motionId,
  });

  final String userId;

  /// 区分几个示例小人的字母(A / B / C),各语言通用。
  final String label;

  /// 动作类型原文(= 官方卡的 `type`)。
  final String actionKey;
  final String motionId;
}

/// 登录前演示房间的固定数据(规格 `welcome-tour`,design §3)。
///
/// 全部是 Dart 常量,不读云端、不注册 asset:演示在登录前且可能离线。
/// 演示卡与 `firestore/card_templates.json` 的一致性由单测锁住
/// (`welcome_tour_demo_test.dart`),改 SSOT 时那条测试会红。
abstract final class WelcomeTourDemo {
  static const roomId = 'demo_room';
  static const selfUserId = 'demo_self';

  /// 演示里打出的卡一律按这个时长倒计时(决议 2026-11-13:约 10 秒)。
  static const sessionDurationSec = 10;

  /// 演示手牌:4 张有 clip 的官方卡(字段逐项对齐 SSOT)。
  static const cards = <WelcomeTourDemoCard>[
    WelcomeTourDemoCard(
      id: 'squat',
      type: ActionType.strength,
      rawType: 'strength',
      ablyActionId: 'squat',
      defaultDurationSec: 60,
      intensity: CardIntensity.moderate,
      motionId: 'squat',
      order: 10,
    ),
    WelcomeTourDemoCard(
      id: 'jumping_jack',
      type: ActionType.cardio,
      rawType: 'cardio',
      ablyActionId: 'jumping_jack',
      defaultDurationSec: 45,
      intensity: CardIntensity.moderate,
      motionId: 'jumping_jack',
      order: 90,
    ),
    WelcomeTourDemoCard(
      id: 'plank',
      type: ActionType.core,
      rawType: 'core',
      ablyActionId: 'plank',
      defaultDurationSec: 45,
      intensity: CardIntensity.challenging,
      motionId: 'plank',
      order: 170,
    ),
    WelcomeTourDemoCard(
      id: 'pushup',
      type: ActionType.strength,
      rawType: 'strength',
      ablyActionId: 'pushup',
      defaultDurationSec: 45,
      intensity: CardIntensity.challenging,
      motionId: 'pushup',
      order: 30,
    ),
  ];

  /// 3 个示例小人,各做一个**不在演示手牌里**的动作,
  /// 让用户打出的动作一定是新的。场景只看 state + motionId,
  /// 气泡 chip 只显示动作名,不显示会走偏的剩余时间。
  /// 昵称带示例标注、不是真人名字(规格要求)。
  static const sampleMembers = <WelcomeTourSampleMember>[
    WelcomeTourSampleMember(
      userId: 'demo_sample_1',
      label: 'A',
      actionKey: 'cardio',
      motionId: 'run_in_place',
    ),
    WelcomeTourSampleMember(
      userId: 'demo_sample_2',
      label: 'B',
      actionKey: 'cardio',
      motionId: 'high_knees',
    ),
    WelcomeTourSampleMember(
      userId: 'demo_sample_3',
      label: 'C',
      actionKey: 'core',
      motionId: 'crunch',
    ),
  ];
}
