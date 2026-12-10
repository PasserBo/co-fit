import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/floating_dock.dart';
import '../../domain/card_source_filter.dart';
import '../../domain/entity/action_deck.dart';
import '../../domain/entity/action_template_card.dart';
import '../../domain/entity/card_scene_tag.dart';
import '../../domain/entity/official_deck.dart';
import '../../domain/playable_deck.dart';
import '../../provider/action_deck_repository_provider.dart';
import '../../provider/action_decks_provider.dart';
import '../action_template_usecase_provider.dart';
import '../deck_flows.dart';
import '../../../mastery/presentation/widget/mastery_dots.dart';
import '../../../mastery/provider/mastery_providers.dart';
import '../deck_list_entries.dart';
import '../widget/deck_list_body.dart';
import '../widget/library_segmented_control.dart';
import '../widget/library_tab_body.dart';
import 'card_detail_sheet_view.dart';
import 'custom_card_form_sheet_view.dart';

/// 牌库主页(#12b 定稿 + 阶段三 #15/#16 接线;redesign-deck-flows 分「卡牌 / 牌组」两段)。
/// 分享给好友 / 查看全部 为 v2 功能(G4 social),首版隐藏入口。
class CardLibraryPage extends ConsumerStatefulWidget {
  const CardLibraryPage({super.key});

  @override
  ConsumerState<CardLibraryPage> createState() => _CardLibraryPageState();
}

class _CardLibraryPageState extends ConsumerState<CardLibraryPage> {
  static const _tabLibrary = 0;

  int _tabIndex = _tabLibrary;

  /// 牌库里选中的来源与场景筛选;只在这个页面里有效,离开就清空。
  CardSourceFilter _source = CardSourceFilter.all;
  final Set<CardSceneTag> _sceneFilter = {};

  void _toggleScene(CardSceneTag tag) {
    setState(() {
      if (!_sceneFilter.remove(tag)) {
        _sceneFilter.add(tag);
      }
    });
  }

  Future<void> _createCard() async {
    final created = await CustomCardFormSheetView.show(context);
    if (created == true && mounted) {
      DeckFlows.toast(context, context.l10n.actionCardCreated);
    }
  }

  void _openCardDetail(ActionTemplateCard card) {
    CardDetailSheetView.show(
      context,
      card: card,
      from: AnalyticsEvents.sourceLibrary,
    );
  }

  Future<void> _handleDeckMenu(String deckId, DeckMenuAction action) async {
    final decks = ref.read(actionDecksProvider).value ?? const <ActionDeck>[];
    ActionDeck? deck;
    for (final candidate in decks) {
      if (candidate.id == deckId) {
        deck = candidate;
        break;
      }
    }
    if (deck == null) {
      return;
    }
    switch (action) {
      case DeckMenuAction.setActive:
        await DeckFlows.use(
          context,
          PlayableDeck.mine(deck),
          from: AnalyticsEvents.sourceLibrary,
        );
      case DeckMenuAction.rename:
        await DeckFlows.rename(context, deck);
      case DeckMenuAction.delete:
        await DeckFlows.delete(context, deck);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardsAsync = ref.watch(templateCardsProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              // 左侧为悬浮 dock 让位(#12b mock 顶栏左缩进)
              padding: const EdgeInsets.fromLTRB(
                CoFitDimens.spacingLg +
                    FloatingDock.collapsedWidth +
                    CoFitDimens.spacingSm,
                CoFitDimens.spacingSm,
                CoFitDimens.spacingLg,
                CoFitDimens.spacingSm,
              ),
              child: LibrarySegmentedControl(
                labels: [
                  context.l10n.actionLibraryTabCards,
                  context.l10n.actionLibraryTabDecks,
                ],
                index: _tabIndex,
                onChanged: (index) => setState(() => _tabIndex = index),
              ),
            ),
            Expanded(
              child: _tabIndex == _tabLibrary
                  ? _buildLibraryTab(cardsAsync)
                  : _buildDeckTab(cardsAsync),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLibraryTab(AsyncValue<List<ActionTemplateCard>> cardsAsync) {
    final mastery = ref.watch(masteryByCardProvider);
    return cardsAsync.when(
      data: (cards) => LibraryTabBody(
        cards: cards,
        source: _source,
        onSourceChanged: (source) {
          if (source == _source) {
            return;
          }
          setState(() => _source = source);
          DeckFlows.log(context, AnalyticsEvents.librarySourceFiltered, {
            AnalyticsEvents.pFilter: source.name,
          });
        },
        selectedScenes: _sceneFilter,
        onToggleScene: _toggleScene,
        onClearScenes: () => setState(_sceneFilter.clear),
        onCreateCard: _createCard,
        onCardTap: _openCardDetail,
        // 做过的卡下面有熟练度的进度点(add-card-mastery);没做过的不放。
        cardFooter: (card) => switch (mastery?[card.id]) {
          null => null,
          final status => MasteryDots(status: status),
        },
        // 分享给好友 / 查看全部 为 v2(social),首版不放入口。
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _ErrorRetry(
        message: context.l10n.actionCardsLoadFailed,
        onRetry: () => ref.invalidate(templateCardsProvider),
      ),
    );
  }

  Widget _buildDeckTab(AsyncValue<List<ActionTemplateCard>> cardsAsync) {
    final l10n = context.l10n;
    final decksAsync = ref.watch(actionDecksProvider);
    final officialDecks =
        ref.watch(officialDecksProvider).value ?? const <OfficialDeck>[];
    final myNames = ref.watch(myDeckDisplayNamesProvider);
    final activeRef = ref.watch(activeDeckRefProvider);
    final cardsById = {
      for (final card in cardsAsync.value ?? <ActionTemplateCard>[])
        card.id: card,
    };

    DeckListEntry entryOf(PlayableDeck deck) =>
        deckListEntryOf(l10n, deck, cardsById: cardsById, myNames: myNames);

    return decksAsync.when(
      data: (decks) => DeckListBody(
        mine: [for (final deck in decks) entryOf(PlayableDeck.mine(deck))],
        official: [
          for (final deck in officialDecks)
            entryOf(PlayableDeck.official(deck)),
        ],
        activeRef: activeRef,
        onDeckTap: (deckRef) => DeckFlows.openDetail(context, deckRef),
        onMyDeckMenuAction: _handleDeckMenu,
        onCreateDeck: () => DeckFlows.createNew(context),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _ErrorRetry(
        message: l10n.actionDecksLoadFailed,
        onRetry: () => ref.invalidate(actionDecksProvider),
      ),
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  const _ErrorRetry({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: CoFitDimens.spacingSm,
        children: [
          Text(
            message,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.textTertiary),
            textAlign: TextAlign.center,
          ),
          TextButton(onPressed: onRetry, child: Text(context.l10n.commonRetry)),
        ],
      ),
    );
  }
}
