import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/deck_ref.dart';
import '../../domain/deck_traits.dart';
import '../../domain/entity/action_deck.dart';
import '../../domain/entity/action_template_card.dart';
import '../../domain/entity/official_deck.dart';
import '../../domain/playable_deck.dart';
import '../../provider/action_deck_repository_provider.dart';
import '../../provider/action_decks_provider.dart';
import '../action_template_usecase_provider.dart';
import '../deck_flows.dart';
import '../deck_texts.dart';
import '../widget/deck_card_row.dart';
import '../widget/deck_type_mix_bar.dart';
import 'card_detail_sheet_view.dart';

/// 牌组详情(redesign-deck-flows §4.4),两种状态:
///
/// - **我的**:点标题改名(预填当前显示的名字);「设为手牌」/「组牌」;⋯ 删除。
/// - **官方**:标「官方」,名字按系统语言;「用这副」/「复制并编辑」;列出基于它的我的牌组。
///
/// 两种状态里点卡都打开卡片详情。不再在这里编辑卡(在组牌页)。
class DeckDetailPageView extends ConsumerWidget {
  const DeckDetailPageView({required this.deckRef, super.key});

  /// 我的牌组 id,或 `official:<id>`。
  final String deckRef;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final myDecksAsync = ref.watch(actionDecksProvider);
    final officialDecksAsync = ref.watch(officialDecksProvider);
    final myDecks = myDecksAsync.value;
    final officialDecks = officialDecksAsync.value;
    final myNames = ref.watch(myDeckDisplayNamesProvider);
    final activeRef = ref.watch(activeDeckRefProvider);
    final cards =
        ref.watch(templateCardsProvider).value ?? const <ActionTemplateCard>[];
    final cardsById = {for (final card in cards) card.id: card};

    if (myDecks == null || officialDecks == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final deck = playableDeckOfRef(
      ref: deckRef,
      myDecks: myDecks,
      officialDecks: officialDecks,
    );
    if (deck == null) {
      // 刷新中还是旧列表(刚建的牌组可能还不在里面):先等。
      if (myDecksAsync.isLoading || officialDecksAsync.isLoading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      // 牌组被删除(如另一设备、或这一页刚删了它)或官方清单里已经没有 → 离开。
      DeckFlows.leaveMissingDeckPage(context);
      return const Scaffold(body: SizedBox.shrink());
    }

    final name = playableDeckNameText(l10n, deck, myNames);
    final deckCards = cardsOfDeck(deck.cardIds, cardsById);
    final traits = deckTraitsOf(deckCards);
    final isActive = deck.ref == activeRef;
    final mine = deck.mine;
    final official = deck.official;

    OfficialDeck? basedOn;
    final basedOnId = mine?.officialDeckId;
    if (basedOnId != null) {
      for (final candidate in officialDecks) {
        if (candidate.id == basedOnId) {
          basedOn = candidate;
          break;
        }
      }
    }
    final copies = official == null
        ? const <ActionDeck>[]
        : [
            for (final candidate in myDecks)
              if (candidate.officialDeckId == official.id) candidate,
          ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: mine != null
            ? GestureDetector(
                key: const ValueKey('deck_detail_rename'),
                onTap: () => DeckFlows.rename(context, mine),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: CoFitDimens.spacingSm,
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(
                      Icons.edit_outlined,
                      size: CoFitDimens.sizeCardIcon,
                      color: colors.textTertiary,
                    ),
                  ],
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: CoFitDimens.spacingSm,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _Badge(text: l10n.actionCardSourceOfficial, subtle: true),
                ],
              ),
        actions: [
          if (isActive)
            Padding(
              padding: const EdgeInsets.only(right: CoFitDimens.spacingSm),
              child: Center(child: _Badge(text: l10n.actionDeckActiveBadge)),
            ),
          if (mine != null)
            PopupMenuButton<int>(
              key: const ValueKey('deck_detail_menu'),
              color: colors.bgSurface,
              icon: Icon(Icons.more_horiz_rounded, color: colors.textTertiary),
              onSelected: (_) async {
                final deleted = await DeckFlows.delete(context, mine);
                if (deleted && context.mounted) {
                  Navigator.of(context).maybePop();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 0,
                  child: Text(
                    l10n.actionDeckMenuDelete,
                    style: TextStyle(color: colors.statusDanger),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  CoFitDimens.spacingLg,
                  0,
                  CoFitDimens.spacingLg,
                  CoFitDimens.spacingLg,
                ),
                children: [
                  if (basedOn != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        key: const ValueKey('deck_detail_based_on'),
                        onPressed: () => DeckFlows.openDetail(
                          context,
                          officialDeckRef(basedOn!.id),
                        ),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(
                            0,
                            CoFitDimens.sizeMinTapTarget,
                          ),
                        ),
                        child: Text(
                          l10n.actionDeckBasedOnOfficial(basedOn.name),
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.primaryMain,
                          ),
                        ),
                      ),
                    ),
                  Text(
                    [
                      l10n.actionDeckCardCount(traits.cardCount),
                      if (traits.cardCount > 0) deckTraitsText(l10n, traits),
                    ].join(l10n.actionDeckTraitSeparator),
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: CoFitDimens.spacingSm),
                  DeckTypeMixBar(typeCounts: traits.typeCounts),
                  const SizedBox(height: CoFitDimens.spacingLg),
                  if (deckCards.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(CoFitDimens.spacing2xl),
                      child: Text(
                        l10n.actionDeckDetailEmpty,
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textTertiary,
                        ),
                      ),
                    ),
                  for (final (index, card) in deckCards.indexed)
                    Padding(
                      key: ValueKey('deck_detail_card_${index}_${card.id}'),
                      padding: const EdgeInsets.only(
                        bottom: CoFitDimens.spacingSm,
                      ),
                      child: DeckCardRow(
                        card: card,
                        onTap: () => CardDetailSheetView.show(
                          context,
                          card: card,
                          from: AnalyticsEvents.sourceDeckDetail,
                        ),
                      ),
                    ),
                  if (copies.isNotEmpty) ...[
                    const SizedBox(height: CoFitDimens.spacingLg),
                    Text(
                      l10n.actionDeckCopiesOfThis,
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: CoFitDimens.spacingSm),
                    for (final copy in copies)
                      _LinkRow(
                        key: ValueKey('deck_detail_copy_${copy.id}'),
                        text: playableDeckNameText(
                          l10n,
                          PlayableDeck.mine(copy),
                          myNames,
                        ),
                        onTap: () => DeckFlows.openDetail(context, copy.id),
                      ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CoFitDimens.spacingLg,
                CoFitDimens.spacingSm,
                CoFitDimens.spacingLg,
                CoFitDimens.spacingLg,
              ),
              child: Row(
                spacing: CoFitDimens.spacingSm,
                children: [
                  Expanded(
                    child: SizedBox(
                      height: CoFitDimens.sizeMinTapTarget,
                      child: OutlinedButton(
                        key: const ValueKey('deck_detail_secondary'),
                        onPressed: () => DeckFlows.edit(
                          context,
                          deck,
                          from: AnalyticsEvents.sourceDeckDetail,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.textPrimary,
                          side: BorderSide(
                            color: colors.borderStrong,
                            width: CoFitDimens.borderWidthHairline,
                          ),
                        ),
                        child: Text(
                          official != null
                              ? l10n.actionDeckCopyAndEdit
                              : l10n.actionDeckBuild,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SizedBox(
                      height: CoFitDimens.sizeMinTapTarget,
                      child: FilledButton(
                        key: const ValueKey('deck_detail_primary'),
                        onPressed: isActive
                            ? null
                            : () => DeckFlows.use(
                                context,
                                deck,
                                from: AnalyticsEvents.sourceDeckDetail,
                              ),
                        child: Text(
                          isActive
                              ? l10n.actionDeckActiveBadge
                              : (official != null
                                    ? l10n.actionDeckUse
                                    : l10n.actionDeckSetAsHand),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, this.subtle = false});

  final String text;

  /// true = 中性底色(「官方」);false = 主色(「使用中」)。
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CoFitDimens.spacingSm,
        vertical: CoFitDimens.spacingXs / 2,
      ),
      decoration: BoxDecoration(
        color: subtle ? colors.bgDeep : colors.primarySubtle,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusSm),
        border: Border.all(
          color: subtle ? colors.borderStrong : colors.primaryBorder,
          width: CoFitDimens.borderWidthHairline,
        ),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: subtle ? colors.textSecondary : colors.primaryMain,
          fontWeight: CoFitFontWeights.label,
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.text, required this.onTap, super.key});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: CoFitDimens.sizeMinTapTarget,
        ),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.labelLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: colors.textTertiary),
          ],
        ),
      ),
    );
  }
}
