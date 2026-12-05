import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/entity/action_source.dart';
import '../../domain/entity/action_template_card.dart';
import '../card_prescription_text.dart';
import 'action_type_style.dart';
import 'card_face_parts.dart';
import 'card_scene_tag_style.dart';

/// 动作卡片(卡面 v2「豆豆姿势卡」)— 牌库 / 牌组里复用的纯展示组件。
///
/// 解剖:顶部类型色条 → 花色 + 时长 → 小人定格在这个动作上
/// → 名称 → 底行「量 · 来源」+ 场景图标(最多 [maxSceneIcons] 个)。
/// 官方卡不标来源(绝大多数卡都是官方的);自建 / 好友分享的在底行写明。
///
/// 宽度由父级决定(横滑列表给固定子项宽度,网格由布局计算),组件内不写死宽度。
class ActionCard extends StatelessWidget {
  const ActionCard({
    required this.card,
    this.selected = false,
    this.editing = false,
    this.onTap,
    this.onShare,
    this.onRemove,
    super.key,
  });

  /// 卡面上最多放几个场景图标(再多就挤掉量的文字;完整的在卡片详情里)。
  static const maxSceneIcons = 3;

  final ActionTemplateCard card;

  /// 已入组态:focus 描边 + 光晕 + ✓ 角标。
  /// ⚠ 有氧卡类型色与品牌色同为 lime,选中必须靠 ✓ 角标区分,不能只靠绿框。
  final bool selected;

  /// 编辑态:右上角悬浮移除角标。
  final bool editing;

  final VoidCallback? onTap;

  /// 不为 null 时(仅自建卡)在时长旁显示分享入口。
  final VoidCallback? onShare;
  final VoidCallback? onRemove;

  /// 底行文字:卡上的量(15 个 · 5 kg)· 来源;官方卡没有量时为空。
  String _metaLabel(AppLocalizations l10n) {
    return [
      for (final amount in card.amounts) cardAmountText(l10n, amount),
      if (card.source == ActionSource.custom) l10n.actionCardSourceCustom,
      if (card.source == ActionSource.friendShared) l10n.actionCardSourceFriend,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final typeMain = card.type.mainOf(colors);
    final sceneTags = card.tags.take(maxSceneIcons).toList(growable: false);

    final body = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
        border: Border.all(
          color: selected ? colors.borderFocus : colors.borderSubtle,
          width: selected
              ? CoFitDimens.borderWidthFocus
              : CoFitDimens.borderWidthHairline,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: colors.borderFocus.withValues(
                    alpha: CoFitOpacities.glow,
                  ),
                  blurRadius: CoFitDimens.blurGlow,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: CoFitDimens.sizeCardTypeBar, color: typeMain),
          Padding(
            padding: const EdgeInsets.all(CoFitDimens.spacingSm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CardFaceHeader(
                  type: card.type,
                  showLabel: false,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: CoFitDimens.spacingXs,
                    children: [
                      Text(
                        cardDurationText(l10n, card.defaultDurationSec),
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.textTertiary,
                        ),
                        maxLines: 1,
                      ),
                      if (card.source == ActionSource.custom && onShare != null)
                        GestureDetector(
                          onTap: onShare,
                          behavior: HitTestBehavior.opaque,
                          child: Icon(
                            Icons.arrow_outward,
                            size: CoFitDimens.sizeCardIcon,
                            color: colors.primaryMain,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: CoFitDimens.spacingXs),
                CardPosePanel(
                  type: card.type,
                  motionId: card.motionId,
                  figureHeight: CoFitDimens.sizeFigureFriend,
                ),
                const SizedBox(height: CoFitDimens.spacingSm),
                Text(
                  card.name,
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: CoFitDimens.spacingXs),
                Row(
                  spacing: CoFitDimens.spacingXs,
                  children: [
                    Expanded(
                      child: Text(
                        _metaLabel(l10n),
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textTertiary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final tag in sceneTags)
                      Icon(
                        tag.icon,
                        key: ValueKey('card_scene_${tag.key}'),
                        size: CoFitDimens.sizeCardSceneIcon,
                        color: colors.textTertiary,
                        semanticLabel: tag.labelOf(l10n),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(onTap: onTap, child: body),
        if (selected)
          Positioned(
            top: CoFitDimens.spacingXs,
            right: CoFitDimens.spacingXs,
            child: _CheckBadge(colors: colors),
          ),
        if (editing)
          Positioned(
            // 视觉锚点 -6px;再补偿角标自带的命中扩大 padding
            top: -(CoFitDimens.sizeRemoveBadgeOffset + CoFitDimens.spacingSm),
            right: -(CoFitDimens.sizeRemoveBadgeOffset + CoFitDimens.spacingSm),
            child: _RemoveBadge(colors: colors, onRemove: onRemove),
          ),
      ],
    );
  }
}

class _CheckBadge extends StatelessWidget {
  const _CheckBadge({required this.colors});

  final CoFitColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: CoFitDimens.sizeCheckBadge,
      height: CoFitDimens.sizeCheckBadge,
      decoration: BoxDecoration(
        color: colors.primaryMain,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.check,
        size: CoFitDimens.sizeCardIcon,
        color: colors.primaryOn,
      ),
    );
  }
}

class _RemoveBadge extends StatelessWidget {
  const _RemoveBadge({required this.colors, this.onRemove});

  final CoFitColors colors;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onRemove,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        // 19px 圆是设计定死的视觉尺寸,达不到 minTapTarget;
        // 用透明 padding 扩大命中区域缓解。
        padding: const EdgeInsets.all(CoFitDimens.spacingSm),
        child: Container(
          width: CoFitDimens.sizeRemoveBadge,
          height: CoFitDimens.sizeRemoveBadge,
          decoration: BoxDecoration(
            color: colors.statusDanger,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.close,
            size: CoFitDimens.sizeCardIcon,
            color: colors.textPrimary,
          ),
        ),
      ),
    );
  }
}
