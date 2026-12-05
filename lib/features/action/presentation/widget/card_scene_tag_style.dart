import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/entity/card_scene_tag.dart';

/// [CardSceneTag] 的展示层映射(文案 / 图标)。
extension CardSceneTagStyle on CardSceneTag {
  /// 标签叫什么(安静 / Quiet / 静か);按界面语言取。
  String labelOf(AppLocalizations l10n) => switch (this) {
    CardSceneTag.quiet => l10n.actionTagQuiet,
    CardSceneTag.desk => l10n.actionTagDesk,
    CardSceneTag.noSweat => l10n.actionTagNoSweat,
    CardSceneTag.bed => l10n.actionTagBed,
    CardSceneTag.walk => l10n.actionTagWalk,
  };

  IconData get icon => switch (this) {
    CardSceneTag.quiet => Icons.volume_off_rounded,
    CardSceneTag.desk => Icons.chair_alt_rounded,
    CardSceneTag.noSweat => Icons.checkroom_rounded,
    CardSceneTag.bed => Icons.weekend_rounded,
    CardSceneTag.walk => Icons.directions_walk_rounded,
  };
}
