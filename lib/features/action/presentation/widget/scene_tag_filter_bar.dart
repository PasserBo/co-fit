import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/entity/card_scene_tag.dart';
import 'card_scene_tag_style.dart';

/// 场景筛选条:一排可多选的标签(安静 / 工位 / 不出汗…),放不下时横向滑动。
/// 纯展示:选中了哪些由外部持有,点一下通过 [onToggle] 通知。
class SceneTagFilterBar extends StatelessWidget {
  const SceneTagFilterBar({
    required this.tags,
    required this.selected,
    required this.onToggle,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  /// 要列出来的标签,按显示顺序。
  final List<CardSceneTag> tags;
  final Set<CardSceneTag> selected;
  final ValueChanged<CardSceneTag> onToggle;

  /// 横向滚动内容两端的留白(与页面边距对齐)。
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        spacing: CoFitDimens.spacingSm,
        children: [
          for (final tag in tags)
            _SceneTagChip(
              key: ValueKey('scene_filter_${tag.key}'),
              tag: tag,
              selected: selected.contains(tag),
              onTap: () => onToggle(tag),
            ),
        ],
      ),
    );
  }
}

class _SceneTagChip extends StatelessWidget {
  const _SceneTagChip({
    required this.tag,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final CardSceneTag tag;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final foreground = selected ? colors.primaryOn : colors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        // 视觉上是一枚矮胶囊;上下的透明留白把可点区域补到 minTapTarget。
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: CoFitDimens.sizeMinTapTarget,
          ),
          child: Center(
            widthFactor: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: CoFitDimens.spacingMd,
                vertical: CoFitDimens.spacingXs,
              ),
              decoration: BoxDecoration(
                color: selected ? colors.primaryMain : colors.bgSurface,
                borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
                border: Border.all(
                  color: selected ? colors.primaryMain : colors.borderSubtle,
                  width: CoFitDimens.borderWidthHairline,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: CoFitDimens.spacingXs,
                children: [
                  Icon(
                    tag.icon,
                    size: CoFitDimens.sizeCardIcon,
                    color: foreground,
                  ),
                  Text(
                    tag.labelOf(context.l10n),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: foreground,
                      fontWeight: selected
                          ? CoFitFontWeights.heading
                          : CoFitFontWeights.label,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
