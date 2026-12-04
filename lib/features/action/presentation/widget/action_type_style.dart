import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../domain/entity/action_type.dart';

/// [ActionType] 的展示层映射(文案/图标/语义色)。
/// 颜色取 CoFitColors 的 type.* token;牌库分区标题等场景可复用。
extension ActionTypeStyle on ActionType {
  /// 类型叫什么(力量 / Strength / 筋力);按界面语言取。
  String labelOf(AppLocalizations l10n) => switch (this) {
    ActionType.strength => l10n.actionTypeStrength,
    ActionType.cardio => l10n.actionTypeCardio,
    ActionType.core => l10n.actionTypeCore,
    ActionType.flexibility => l10n.actionTypeFlexibility,
  };

  /// 牌库分区标题(#12b mock:力量训练/有氧训练/核心)
  String sectionTitleOf(AppLocalizations l10n) => switch (this) {
    ActionType.strength => l10n.actionLibrarySectionStrength,
    ActionType.cardio => l10n.actionLibrarySectionCardio,
    ActionType.core => l10n.actionTypeCore,
    ActionType.flexibility => l10n.actionTypeFlexibility,
  };

  IconData get icon => switch (this) {
    ActionType.strength => Icons.fitness_center,
    ActionType.cardio => Icons.directions_run,
    ActionType.core => Icons.self_improvement,
    ActionType.flexibility => Icons.accessibility_new,
  };

  Color mainOf(CoFitColors colors) => switch (this) {
    ActionType.strength => colors.typeStrength,
    ActionType.cardio => colors.typeCardio,
    ActionType.core => colors.typeCore,
    ActionType.flexibility => colors.typeFlexibility,
  };

  Color subtleOf(CoFitColors colors) => switch (this) {
    ActionType.strength => colors.typeStrengthSubtle,
    ActionType.cardio => colors.typeCardioSubtle,
    ActionType.core => colors.typeCoreSubtle,
    ActionType.flexibility => colors.typeFlexibilitySubtle,
  };
}
