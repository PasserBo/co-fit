import '../../../core/l10n/l10n.dart';
import '../../action/domain/entity/action_type.dart';
import '../domain/faction.dart';
import '../domain/growth_config.dart';

/// 阶段的名字(按阶段序号取);配置里的阶段比文案多时,多出来的没有名字。
String? growthStageName(AppLocalizations l10n, int stage) {
  return switch (stage) {
    1 => l10n.growthStageName1,
    2 => l10n.growthStageName2,
    3 => l10n.growthStageName3,
    4 => l10n.growthStageName4,
    5 => l10n.growthStageName5,
    _ => null,
  };
}

/// 「阶段 2 · 热身」;没有名字的阶段只写「阶段 N」。
String growthStageLabel(AppLocalizations l10n, int stage) {
  final name = growthStageName(l10n, stage);
  return name == null
      ? l10n.growthStageNumber(stage)
      : l10n.growthStageLabel(stage, name);
}

/// 进度条下面的一句:到下一阶段(或下一颗星)还差多少。
String growthToGoText(AppLocalizations l10n, GrowthProgress progress) {
  return progress.atTopStage
      ? l10n.growthToNextStar(progress.toGo)
      : l10n.growthToNextStage(progress.toGo);
}

/// 派别的一句话。
String factionText(AppLocalizations l10n, Faction faction) {
  return switch (faction) {
    BalancedFaction() => l10n.factionBalanced,
    TypeFaction(:final type) => switch (type) {
      ActionType.strength => l10n.factionStrength,
      ActionType.cardio => l10n.factionCardio,
      ActionType.core => l10n.factionCore,
      ActionType.flexibility => l10n.factionFlexibility,
    },
  };
}

/// 身体色读屏时怎么念(按键取;不认识的键念默认色)。
String bodyColorName(AppLocalizations l10n, String key) {
  return switch (key) {
    'coral' => l10n.bodyColorCoral,
    'sun' => l10n.bodyColorSun,
    'sky' => l10n.bodyColorSky,
    'mint' => l10n.bodyColorMint,
    'lilac' => l10n.bodyColorLilac,
    _ => l10n.bodyColorWhite,
  };
}
