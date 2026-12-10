import 'package:flutter/painting.dart';

import '../../../core/theme/cofit_avatar_colors.dart';
import '../../../core/theme/cofit_colors.dart';
import '../../action/domain/entity/action_type.dart';
import '../../action/presentation/widget/action_type_style.dart';
import '../domain/entity/avatar_look.dart';
import 'renderer/avatar_renderer.dart';

/// 外环从第几阶段起出现、从第几阶段起带纹样、从第几阶段起加粗加亮
/// (add-character-growth design.md §7 的种子版本)。
const growthRingFromStage = 2;
const growthPatternFromStage = 4;
const growthBoldFromStage = 5;

/// 小人升阶时头顶冒出来的记号(和加油的表情同一个位置、同一种动法)。
const levelUpGlyph = '🎉';

/// [look] 的身体色(没选过 / 不认识的键 = 默认白)。
Color bodyColorOfLook(AvatarLook look) => CoFitAvatarColors.of(look.bodyColor);

/// 成长阶段 → 画在小人身上的记号。房间里的小人与小人页上的大号小人共用。
AvatarGrowthMarks growthMarksOf(AvatarLook look, CoFitColors colors) {
  final badgeType = look.badge == null ? null : ActionType.fromRaw(look.badge!);
  return AvatarGrowthMarks(
    outerRing: look.stage >= growthRingFromStage,
    patterned: look.stage >= growthPatternFromStage,
    bold: look.stage >= growthBoldFromStage,
    stars: look.stars,
    badge: switch (badgeType) {
      null => null,
      ActionType.strength => AvatarBadgeShape.diamond,
      ActionType.cardio => AvatarBadgeShape.triangle,
      ActionType.core => AvatarBadgeShape.circle,
      ActionType.flexibility => AvatarBadgeShape.leaf,
    },
    badgeColor: badgeType?.mainOf(colors),
  );
}
