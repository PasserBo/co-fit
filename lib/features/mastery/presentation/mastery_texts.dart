import '../../../core/l10n/l10n.dart';

/// 档位的名字(按档位序号取,0 = 新);配置里的档位比文案多时,多出来的用最后一个名字。
String masteryTierName(AppLocalizations l10n, int tier) {
  return switch (tier) {
    <= 0 => l10n.masteryTierNew,
    1 => l10n.masteryTierHandy,
    2 => l10n.masteryTierSkilled,
    3 => l10n.masteryTierSignature,
    _ => l10n.masteryTierShiny,
  };
}
