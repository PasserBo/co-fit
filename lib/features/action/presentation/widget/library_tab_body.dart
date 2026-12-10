import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/dashed_border.dart';
import '../../domain/entity/action_source.dart';
import '../../domain/entity/action_template_card.dart';
import '../../domain/card_scene_filter.dart';
import '../../domain/card_source_filter.dart';
import '../../domain/entity/action_type.dart';
import '../../domain/entity/card_scene_tag.dart';
import 'action_card.dart';
import 'action_type_style.dart';
import 'scene_tag_filter_bar.dart';

/// 牌库 tab(#12b):创建卡片横幅 + 来源筛选 + 场景筛选条 + 按类型分区的横滑卡片列。
/// 组牌页的下半部分也用它(不显示创建横幅,在牌组里的卡打勾,长按看详情)。
/// 纯展示:数据、选中的筛选与回调全部由外部注入。
class LibraryTabBody extends StatelessWidget {
  const LibraryTabBody({
    required this.cards,
    this.source = CardSourceFilter.all,
    this.onSourceChanged,
    this.selectedScenes = const <CardSceneTag>{},
    this.onToggleScene,
    this.onClearScenes,
    this.showCreateBanner = true,
    this.onCreateCard,
    this.onCardTap,
    this.onCardLongPress,
    this.markedCardIds = const <String>{},
    this.onShareCard,
    this.onSeeAll,
    this.cardFooter,
    this.padding = const EdgeInsets.symmetric(vertical: CoFitDimens.spacingSm),
    super.key,
  });

  final List<ActionTemplateCard> cards;

  /// 来源筛选(全部 / 官方 / 我做的);[onSourceChanged] 为 null 时不显示。
  final CardSourceFilter source;
  final ValueChanged<CardSourceFilter>? onSourceChanged;

  /// 选中的场景标签:只显示同时带有这些标签的卡。
  final Set<CardSceneTag> selectedScenes;

  /// null = 不显示筛选条。
  final ValueChanged<CardSceneTag>? onToggleScene;
  final VoidCallback? onClearScenes;
  final bool showCreateBanner;
  final VoidCallback? onCreateCard;
  final ValueChanged<ActionTemplateCard>? onCardTap;
  final ValueChanged<ActionTemplateCard>? onCardLongPress;

  /// 打勾的卡(组牌页:已经在牌组里的卡)。
  final Set<String> markedCardIds;
  final ValueChanged<ActionTemplateCard>? onShareCard;
  final ValueChanged<ActionType>? onSeeAll;

  /// 每张卡下方的附加内容(牌库页放熟练度的进度点);返回 null = 这张卡下面不放。
  final Widget? Function(ActionTemplateCard card)? cardFooter;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    // 筛选条列的是全部卡里出现过的标签(不随筛选结果变少,否则选了就取消不掉)。
    final sceneTags = onToggleScene == null
        ? const <CardSceneTag>[]
        : sceneTagsIn(cards);
    final visible = cardsMatchingScenes(
      cardsMatchingSource(cards, source),
      selectedScenes,
    );
    final filtering =
        selectedScenes.isNotEmpty || source != CardSourceFilter.all;
    final sections = [
      for (final type in ActionType.values)
        (type, visible.where((card) => card.type == type).toList()),
    ].where((section) => section.$2.isNotEmpty).toList();

    return ListView(
      padding: padding,
      children: [
        if (showCreateBanner)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CoFitDimens.spacingLg,
            ),
            child: _CreateCardBanner(onTap: onCreateCard),
          ),
        if (onSourceChanged != null) ...[
          if (showCreateBanner) const SizedBox(height: CoFitDimens.spacingSm),
          _SourceFilterBar(selected: source, onChanged: onSourceChanged!),
        ],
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
        if (sections.isEmpty && filtering)
          _NoMatch(onClear: selectedScenes.isEmpty ? null : onClearScenes),
        for (final (type, sectionCards) in sections) ...[
          _TypeSection(
            type: type,
            cards: sectionCards,
            onCardTap: onCardTap,
            onCardLongPress: onCardLongPress,
            markedCardIds: markedCardIds,
            onShareCard: onShareCard,
            onSeeAll: onSeeAll,
            cardFooter: cardFooter,
          ),
          const SizedBox(height: CoFitDimens.spacingLg),
        ],
      ],
    );
  }
}

/// 来源筛选:一次选一个(全部 / 官方 / 我做的)。
class _SourceFilterBar extends StatelessWidget {
  const _SourceFilterBar({required this.selected, required this.onChanged});

  final CardSourceFilter selected;
  final ValueChanged<CardSourceFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final l10n = context.l10n;
    String label(CardSourceFilter filter) => switch (filter) {
      CardSourceFilter.all => l10n.actionLibrarySourceAll,
      CardSourceFilter.official => l10n.actionLibrarySourceOfficial,
      CardSourceFilter.mine => l10n.actionLibrarySourceMine,
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: CoFitDimens.spacingLg),
      child: Row(
        spacing: CoFitDimens.spacingSm,
        children: [
          for (final filter in CardSourceFilter.values)
            GestureDetector(
              key: ValueKey('library_source_${filter.name}'),
              onTap: () => onChanged(filter),
              behavior: HitTestBehavior.opaque,
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: CoFitDimens.sizeMinTapTarget,
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(
                  horizontal: CoFitDimens.spacingMd,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CoFitDimens.spacingMd,
                    vertical: CoFitDimens.spacingXs,
                  ),
                  decoration: BoxDecoration(
                    color: filter == selected
                        ? colors.primaryMain
                        : colors.bgSurface,
                    borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
                  ),
                  child: Text(
                    label(filter),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: filter == selected
                          ? colors.primaryOn
                          : colors.textSecondary,
                      fontWeight: filter == selected
                          ? CoFitFontWeights.heading
                          : CoFitFontWeights.label,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 选中的筛选没有任何卡同时符合。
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
    this.onCardLongPress,
    this.markedCardIds = const <String>{},
    this.onShareCard,
    this.onSeeAll,
    this.cardFooter,
  });

  final Widget? Function(ActionTemplateCard card)? cardFooter;
  final ActionType type;
  final List<ActionTemplateCard> cards;
  final ValueChanged<ActionTemplateCard>? onCardTap;
  final ValueChanged<ActionTemplateCard>? onCardLongPress;
  final Set<String> markedCardIds;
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
                  key: ValueKey('library_card_${card.id}'),
                  width: CoFitDimens.sizeLibraryCardItem,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onLongPress: onCardLongPress == null
                            ? null
                            : () => onCardLongPress!(card),
                        child: ActionCard(
                          card: card,
                          selected: markedCardIds.contains(card.id),
                          onTap: onCardTap == null
                              ? null
                              : () => onCardTap!(card),
                          onShare:
                              card.source == ActionSource.custom &&
                                  onShareCard != null
                              ? () => onShareCard!(card)
                              : null,
                        ),
                      ),
                      if (cardFooter?.call(card) case final footer?)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: CoFitDimens.spacingXs,
                          ),
                          child: footer,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
