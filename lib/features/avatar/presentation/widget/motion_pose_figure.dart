import 'package:flutter/material.dart';

import '../../../../core/theme/cofit_colors.dart';
import '../../../action/domain/entity/action_type.dart';
import '../../../action/presentation/widget/action_type_style.dart';
import '../motion_pose.dart';
import '../renderer/avatar_renderer.dart';
import '../renderer/rig_avatar_painter.dart';

/// 某个动作的**定格**小人(卡面主视觉):白身、类型色光圈、不动。
///
/// 和房间里看到的是同一套骨架与动作数据,只是停在最有代表性的一帧,
/// 所以一屏放几十张卡也没有动画开销。[motionId] 为 null 或未知时用该类型的原型。
///
/// 纯展示组件,不读 provider:定格图直接用骨架画法,不走播放动画的
/// `AvatarRenderer`(那是动画实现的替换边界);换渲染实现时这里一起换。
class MotionPoseFigure extends StatelessWidget {
  const MotionPoseFigure({
    required this.type,
    required this.figureHeight,
    this.motionId,
    super.key,
  });

  final ActionType type;
  final String? motionId;

  /// 形体高(token,如 sizeFigureFriend)。
  final double figureHeight;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final clip = motionPoseClip(type: type, motionId: motionId);
    return RepaintBoundary(
      child: StaticAvatarFrame(
        clip: clip,
        appearance: AvatarAppearance(
          body: colors.textPrimary,
          aura: type.mainOf(colors),
          auraOpacity: CoFitOpacities.auraActive,
          ink: colors.bgApp,
        ),
        height: avatarViewboxHeight(figureHeight),
        t: motionPoseTime(clip.id),
      ),
    );
  }
}
