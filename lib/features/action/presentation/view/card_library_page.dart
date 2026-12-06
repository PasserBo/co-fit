import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/cofit_confirm_sheet.dart';
import '../../../../core/widget/floating_dock.dart';
import '../../domain/entity/action_deck.dart';
import '../../domain/entity/action_template_card.dart';
import '../../domain/entity/card_scene_tag.dart';
import '../../provider/action_deck_repository_provider.dart';
import '../../provider/action_decks_provider.dart';
import '../action_template_usecase_provider.dart';
import '../widget/deck_list_body.dart';
import '../widget/deck_name_dialog.dart';
import '../widget/library_segmented_control.dart';
import '../widget/library_tab_body.dart';
import 'card_detail_sheet_view.dart';
import 'custom_card_form_sheet_view.dart';
import 'deck_detail_page_view.dart';

/// 牌库主页(#12b 定稿 + 阶段三 #15/#16 接线)。
/// 分享给好友 / 查看全部 为 v2 功能(G4 social),首版隐藏入口。
class CardLibraryPage extends ConsumerStatefulWidget {
  const CardLibraryPage({super.key});

  @override
  ConsumerState<CardLibraryPage> createState() => _CardLibraryPageState();
}

class _CardLibraryPageState extends ConsumerState<CardLibraryPage> {
  static const _tabLibrary = 0;

  int _tabIndex = _tabLibrary;

  /// 牌库里选中的场景筛选(多选,取交集);只在这个页面里有效,离开就清空。
  final Set<CardSceneTag> _sceneFilter = {};

  void _toggleScene(CardSceneTag tag) {
    setState(() {
      if (!_sceneFilter.remove(tag)) {
        _sceneFilter.add(tag);
      }
    });
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _createCard() async {
    final created = await CustomCardFormSheetView.show(context);
    if (created == true && mounted) {
      _toast(context.l10n.actionCardCreated);
    }
  }

  void _openCardDetail(ActionTemplateCard card) {
    CardDetailSheetView.show(context, card: card);
  }

  void _openDeckDetail(ActionDeck deck) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DeckDetailPageView(deckId: deck.id),
      ),
    );
  }

  Future<void> _createDeck() async {
    final name = await showDeckNameDialog(
      context,
      title: context.l10n.actionDeckNew,
      confirmLabel: context.l10n.actionDeckCreateConfirm,
    );
    if (name == null || !mounted) {
      return;
    }
    try {
      final deck = await ref
          .read(createDeckUsecaseProvider)
          .execute(name: name);
      ref.invalidate(actionDecksProvider);
      if (mounted) {
        _openDeckDetail(deck);
      }
    } catch (error) {
      debugPrint('card_library_page.dart: $error');
      if (mounted) {
        _toast(context.l10n.actionDeckCreateFailed);
      }
    }
  }

  Future<void> _handleDeckMenu(ActionDeck deck, DeckMenuAction action) async {
    switch (action) {
      case DeckMenuAction.setActive:
        await ref.read(actionDeckRepositoryProvider).setActiveDeckId(deck.id);
        ref.invalidate(activeDeckIdProvider);
        if (mounted) {
          _toast(context.l10n.actionDeckSetActiveDone(deck.name));
        }
      case DeckMenuAction.rename:
        final name = await showDeckNameDialog(
          context,
          title: context.l10n.actionDeckRenameTitle,
          confirmLabel: context.l10n.commonSave,
          initialName: deck.name,
        );
        if (name == null || name == deck.name || !mounted) {
          return;
        }
        try {
          await ref
              .read(updateDeckUsecaseProvider)
              .execute(deck.copyWith(name: name));
          ref.invalidate(actionDecksProvider);
        } catch (error) {
          debugPrint('card_library_page.dart: $error');
          if (mounted) {
            _toast(context.l10n.actionDeckRenameFailed);
          }
        }
      case DeckMenuAction.delete:
        await _deleteDeck(deck);
    }
  }

  Future<void> _deleteDeck(ActionDeck deck) async {
    final activeDeckId = ref.read(activeDeckIdProvider).value;
    final decks = ref.read(actionDecksProvider).value ?? const <ActionDeck>[];
    final isActive = deck.id == activeDeckId;
    ActionDeck? successor;
    if (isActive) {
      for (final candidate in decks) {
        if (candidate.id != deck.id) {
          successor = candidate;
          break;
        }
      }
    }

    final l10n = context.l10n;
    final confirmed = await showCoFitConfirmSheet(
      context,
      title: l10n.actionDeckDeleteTitle(deck.name),
      message: !isActive
          ? l10n.actionDeckDeleteMessage
          : (successor == null
                ? l10n.actionDeckDeleteMessageActiveNone
                : l10n.actionDeckDeleteMessageActiveNext(successor.name)),
      confirmLabel: l10n.commonDelete,
      danger: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed != true || !mounted) {
      return;
    }
    try {
      await ref.read(deleteDeckUsecaseProvider).execute(deckId: deck.id);
      ref
        ..invalidate(actionDecksProvider)
        ..invalidate(activeDeckIdProvider);
      if (mounted) {
        _toast(
          isActive && successor != null
              ? l10n.actionDeckDeletedSwitched(deck.name, successor.name)
              : l10n.actionDeckDeleted(deck.name),
        );
      }
    } catch (error) {
      debugPrint('card_library_page.dart: $error');
      if (mounted) {
        _toast(l10n.actionDeckDeleteFailed);
      }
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
    return cardsAsync.when(
      data: (cards) => LibraryTabBody(
        cards: cards,
        selectedScenes: _sceneFilter,
        onToggleScene: _toggleScene,
        onClearScenes: () => setState(_sceneFilter.clear),
        onCreateCard: _createCard,
        onCardTap: _openCardDetail,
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
    final decksAsync = ref.watch(actionDecksProvider);
    final activeDeckId = ref.watch(activeDeckIdProvider).value;
    final cardsById = {
      for (final card in cardsAsync.value ?? <ActionTemplateCard>[])
        card.id: card,
    };

    return decksAsync.when(
      data: (decks) => DeckListBody(
        decks: decks,
        cardsById: cardsById,
        activeDeckId: activeDeckId,
        onDeckTap: _openDeckDetail,
        onDeckMenuAction: _handleDeckMenu,
        onCreateDeck: _createDeck,
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _ErrorRetry(
        message: context.l10n.actionDecksLoadFailed,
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
