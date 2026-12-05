import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/dashed_border.dart';
import '../../domain/entity/action_source.dart';
import '../../domain/entity/action_template_card.dart';
import '../../domain/card_scene_filter.dart';
import '../../domain/entity/action_type.dart';
import '../../domain/entity/card_scene_tag.dart';
import 'action_card.dart';
import 'action_type_style.dart';
import 'scene_tag_filter_bar.dart';

/// 牌库 tab(#12b):创建卡片横幅 + 场景筛选条 + 按类型分区的横滑卡片列。
/// 纯展示:数据、选中的筛选与回调全部由外部注入。
class LibraryTabBody extends StatelessWidget {
  const LibraryTabBody({
    required this.cards,
    this.selectedScenes = const <CardSceneTag>{},
    this.onToggleScene,
    this.onClearScenes,
    this.onCreateCard,
    this.onCardTap,
    this.onShareCard,
    this.onSeeAll,
    super.key,
  });

  final List<ActionTemplateCard> cards;

  /// 选中的场景标签:只显示同时带有这些标签的卡。
  final Set<CardSceneTag> selectedScenes;

  /// null = 不显示筛选条。
  final ValueChanged<CardSceneTag>? onToggleScene;
  final VoidCallback? onClearScenes;
  final VoidCallback? onCreateCard;
  final ValueChanged<ActionTemplateCard>? onCardTap;
  final ValueChanged<ActionTemplateCard>? onShareCard;
  final ValueChanged<ActionType>? onSeeAll;

  @override
  Widget build(BuildContext context) {
    // 筛选条列的是全部卡里出现过的标签(不随筛选结果变少,否则选了就取消不掉)。
    final sceneTags = onToggleScene == null
        ? const <CardSceneTag>[]
        : sceneTagsIn(cards);
    final visible = cardsMatchingScenes(cards, selectedScenes);
    final sections = [
      for (final type in ActionType.values)
        (type, visible.where((card) => card.type == type).toList()),
    ].where((section) => section.$2.isNotEmpty).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: CoFitDimens.spacingSm),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CoFitDimens.spacingLg,
          ),
          child: _CreateCardBanner(onTap: onCreateCard),
        ),
        if (sceneTags.isEmpty)
          const SizedBox(height: CoFitDimens.spacingLg)
        else ...[
          const SizedBox(height: CoFitDimens.spacingSm),
          SceneTagFilterBar(
            tags: sceneTags,
            selected: selectedScenes,
            onToggle: onToggleScene!,
            padding: const EdgeInsets.symmetric(
              horizontal: CoFitDimens.spacingLg,
            ),
          ),
          const SizedBox(height: CoFitDimens.spacingSm),
        ],
        if (sections.isEmpty && selectedScenes.isNotEmpty)
          _NoMatch(onClear: onClearScenes),
        for (final (type, sectionCards) in sections) ...[
          _TypeSection(
            type: type,
            cards: sectionCards,
            onCardTap: onCardTap,
            onShareCard: onShareCard,
            onSeeAll: onSeeAll,
          ),
          const SizedBox(height: CoFitDimens.spacingLg),
        ],
      ],
    );
  }
}

/// 选中的场景没有任何卡同时符合。
class _NoMatch extends StatelessWidget {
  const _NoMatch({this.onClear});

  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;

    return Padding(
      padding: const EdgeInsets.all(CoFitDimens.spacing2xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: CoFitDimens.spacingSm,
        children: [
          Text(
            context.l10n.actionLibraryFilterEmpty,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.textTertiary),
          ),
          if (onClear != null)
            TextButton(
              onPressed: onClear,
              child: Text(context.l10n.actionLibraryFilterClear),
            ),
        ],
      ),
    );
  }
}

class _CreateCardBanner extends StatelessWidget {
  const _CreateCardBanner({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: DashedBorder(
        color: colors.primaryBorder,
        radius: CoFitDimens.radiusLg,
        child: Container(
          padding: const EdgeInsets.all(CoFitDimens.spacingMd),
          decoration: BoxDecoration(
            color: colors.primaryMain.withValues(alpha: CoFitOpacities.faint),
            borderRadius: BorderRadius.circular(CoFitDimens.radiusLg),
          ),
          child: Row(
            spacing: CoFitDimens.spacingMd,
            children: [
              Container(
                width: CoFitDimens.sizeBannerIcon,
                height: CoFitDimens.sizeBannerIcon,
                decoration: BoxDecoration(
                  color: colors.primaryMain,
                  borderRadius: BorderRadius.circular(CoFitDimens.radiusSm),
                ),
                child: Icon(
                  Icons.add,
                  size: CoFitDimens.sizeCardIcon,
                  color: colors.primaryOn,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.actionCardCreate,
                      style: textTheme.titleSmall,
                    ),
                    Text(
                      context.l10n.actionLibraryCreateCardHint,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textTertiary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeSection extends StatelessWidget {
  const _TypeSection({
    required this.type,
    required this.cards,
    this.onCardTap,
    this.onShareCard,
    this.onSeeAll,
  });

  final ActionType type;
  final List<ActionTemplateCard> cards;
  final ValueChanged<ActionTemplateCard>? onCardTap;
  final ValueChanged<ActionTemplateCard>? onShareCard;
  final ValueChanged<ActionType>? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            CoFitDimens.spacingLg,
            0,
            CoFitDimens.spacingLg,
            CoFitDimens.spacingSm,
          ),
          child: Row(
            spacing: CoFitDimens.spacingSm,
            children: [
              Container(
                width: CoFitDimens.sizeSectionDot,
                height: CoFitDimens.sizeSectionDot,
                decoration: BoxDecoration(
                  color: type.mainOf(colors),
                  borderRadius: BorderRadius.circular(CoFitDimens.radiusXs),
                ),
              ),
              Text(
                type.sectionTitleOf(context.l10n),
                style: textTheme.titleSmall,
              ),
              Text(
                '${cards.length}',
                style: textTheme.labelSmall?.copyWith(
                  color: colors.textDisabled,
                ),
              ),
              const Spacer(),
              if (onSeeAll != null)
                GestureDetector(
                  onTap: () => onSeeAll!(type),
                  behavior: HitTestBehavior.opaque,
                  child: Text(
                    context.l10n.actionLibrarySeeAll,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: CoFitDimens.spacingLg,
          ),
          child: Row(
            spacing: CoFitDimens.spacingSm,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final card in cards)
                SizedBox(
                  width: CoFitDimens.sizeLibraryCardItem,
                  child: ActionCard(
                    card: card,
                    onTap: onCardTap == null ? null : () => onCardTap!(card),
                    onShare:
                        card.source == ActionSource.custom &&
                            onShareCard != null
                        ? () => onShareCard!(card)
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
