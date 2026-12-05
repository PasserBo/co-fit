import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../avatar/presentation/renderer/avatar_renderer.dart';
import '../../../avatar/presentation/widget/motion_pose_figure.dart';
import '../../domain/entity/action_type.dart';
import 'action_suit_mark.dart';
import 'action_type_style.dart';

/// 卡面 v2 各尺寸共用的零件(牌库小卡 / 详情大卡 / 创建预览)。

/// 卡面顶行:花色(+ 类型名,类型色),右侧放调用方给的内容(时长…)。
///
/// 小卡宽度有限,英文、日文的类型名放不下:小卡只画花色([showLabel] = false,
/// 类型靠花色与颜色认),大卡才写类型名;写的时候放不下就整体缩小,不截断。
class CardFaceHeader extends StatelessWidget {
  const CardFaceHeader({
    required this.type,
    this.showLabel = true,
    this.trailing,
    super.key,
  });

  final ActionType type;
  final bool showLabel;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final label = type.labelOf(context.l10n);

    return Row(
      spacing: CoFitDimens.spacingXs,
      children: [
        // 不写类型名时,花色带上类型名给读屏用。
        Semantics(
          label: showLabel ? null : label,
          child: ActionSuitMark(type: type),
        ),
        Expanded(
          child: showLabel
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: type.mainOf(colors),
                      fontWeight: CoFitFontWeights.label,
                    ),
                    maxLines: 1,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        ?trailing,
      ],
    );
  }
}

/// 卡面主视觉:类型淡底上的小人。默认是定格在这个动作上的静态小人;
/// 详情大卡可以用 [figure] 换成会动的预览。
///
/// 面板高度按 [figureHeight] 定(小人视框高),宽度撑满父级。
class CardPosePanel extends StatelessWidget {
  const CardPosePanel({
    required this.type,
    required this.figureHeight,
    this.motionId,
    this.figure,
    super.key,
  });

  final ActionType type;
  final String? motionId;

  /// 形体高(token,如 sizeFigureFriend)。
  final double figureHeight;

  /// 不为 null 时代替默认的定格小人(需自行按 [figureHeight] 定尺寸)。
  final Widget? figure;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;

    return Container(
      height: avatarViewboxHeight(figureHeight),
      alignment: Alignment.center,
      // 卧姿的小人比视框宽,超出淡底的部分裁掉,不压到卡片边框外。
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: type.subtleOf(colors),
        borderRadius: BorderRadius.circular(CoFitDimens.radiusSm),
      ),
      child:
          figure ??
          MotionPoseFigure(
            type: type,
            motionId: motionId,
            figureHeight: figureHeight,
          ),
    );
  }
}
