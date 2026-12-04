import '../../../core/l10n/l10n.dart';

/// 动作本身的名字(选择器 / 卡片详情 / 演示房间用;官方卡的卡名可能不同)。
/// 不认识的动作 id 返回 null,调用方自己决定显示什么。
String? motionDisplayName(AppLocalizations l10n, String? motionId) {
  return switch (motionId) {
    'squat' => l10n.motionSquat,
    'lunge' => l10n.motionLunge,
    'pushup' => l10n.motionPushup,
    'run_in_place' => l10n.motionRunInPlace,
    'jumping_jack' => l10n.motionJumpingJack,
    'high_knees' => l10n.motionHighKnees,
    'plank' => l10n.motionPlank,
    'crunch' => l10n.motionCrunch,
    'leg_raise' => l10n.motionLegRaise,
    'side_stretch' => l10n.motionSideStretch,
    'cat_cow' => l10n.motionCatCow,
    'forward_fold' => l10n.motionForwardFold,
    _ => null,
  };
}
