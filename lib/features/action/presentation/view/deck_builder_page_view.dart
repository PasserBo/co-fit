import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/analytics/analytics_tracker.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/app_bar_filled_action.dart';
import '../../../../core/widget/dashed_border.dart';
import '../../domain/card_source_filter.dart';
import '../../domain/deck_card_edit.dart';
import '../../domain/deck_traits.dart';
import '../../domain/entity/action_deck.dart';
import '../../domain/entity/action_template_card.dart';
import '../../domain/entity/card_scene_tag.dart';
import '../../domain/playable_deck.dart';
import '../../provider/action_deck_repository_provider.dart';
import '../../provider/action_decks_provider.dart';
import '../action_template_usecase_provider.dart';
import '../card_prescription_text.dart';
import '../deck_flows.dart';
import '../deck_texts.dart';
import '../widget/action_type_style.dart';
import '../widget/deck_type_mix_bar.dart';
import '../widget/library_tab_body.dart';
import 'card_detail_sheet_view.dart';

/// 组牌页(redesign-deck-flows §4.5,取代「牌组详情里的编辑 + 加卡弹层」)。
///
/// 上面是这副牌的卡位(长按拖动排序,点一下拿掉)和实时统计;下面是牌库
/// (来源 / 场景筛选),点一下加进去或拿掉,长按看卡片详情。
/// 每次改动先改本地显示、马上保存,并给出可以撤销的提示;保存失败恢复到
/// 最后一次保存成功的样子。「完成」回到进来的地方。只编辑我的牌组。
class DeckBuilderPageView extends ConsumerStatefulWidget {
  const DeckBuilderPageView({required this.deckId, super.key});

  final String deckId;

  @override
  ConsumerState<DeckBuilderPageView> createState() =>
      _DeckBuilderPageViewState();
}

class _DeckBuilderPageViewState extends ConsumerState<DeckBuilderPageView> {
  /// 本地的卡(界面以它为准);第一次拿到牌组时初始化。
  List<String>? _cardIds;

  /// 最后一次保存成功的卡(保存失败时恢复到这里)。
  List<String> _saved = const [];

  /// 最后一次发出去保存的卡(不一定已经存好)。离开页面时和本地不一样,
  /// 说明最后几下改动还排在正在进行的保存后面,要补发一次。
  List<String> _issued = const [];

  bool _saving = false;
  bool _dirty = false;

  /// 正在进行的这一轮保存(`_saving` 为 true 时有效)。
  Future<void>? _saveRun;

  CardSourceFilter _source = CardSourceFilter.all;
  final Set<CardSceneTag> _scenes = {};

  /// 这一次组牌的改动次数,离开时汇总成一条 `deck_builder_closed`。
  int _addedCount = 0;
  int _removedCount = 0;
  int _movedCount = 0;
  int _undoCount = 0;

  /// dispose 里不能再读 provider,先拿好。
  late final AnalyticsTracker _tracker;
  late final ProviderContainer _container;

  @override
  void initState() {
    super.initState();
    _tracker = ref.read(analyticsTrackerProvider);
    _container = ProviderScope.containerOf(context, listen: false);
  }

  @override
  void dispose() {
    final cardIds = _cardIds;
    if (cardIds != null) {
      _flushPending(cardIds);
      unawaited(
        _tracker.log(AnalyticsEvents.deckBuilderClosed, {
          AnalyticsEvents.pAddedCount: _addedCount,
          AnalyticsEvents.pRemovedCount: _removedCount,
          AnalyticsEvents.pMovedCount: _movedCount,
          AnalyticsEvents.pUndoCount: _undoCount,
          AnalyticsEvents.pCardCount: cardIds.length,
        }),
      );
    }
    super.dispose();
  }

  /// 离开页面时还没发出去的改动:直接补发(同一台设备上的写入按发出顺序生效,
  /// 会排在正在进行的那次后面)。页面已经关了,失败只记日志。
  void _flushPending(List<String> cardIds) {
    if (listEquals(cardIds, _issued)) {
      return;
    }
    final deck = _deckIn(_container.read(actionDecksProvider).value);
    if (deck == null) {
      return;
    }
    final container = _container;
    unawaited(
      container
          .read(updateDeckUsecaseProvider)
          .execute(deck.copyWith(cardIds: cardIds))
          .then(
            (_) => container.invalidate(actionDecksProvider),
            onError: (Object error) =>
                debugPrint('deck_builder_page_view.dart flush: $error'),
          ),
    );
  }

  ActionDeck? _deckIn(List<ActionDeck>? decks) {
    for (final deck in decks ?? const <ActionDeck>[]) {
      if (deck.id == widget.deckId) {
        return deck;
      }
    }
    return null;
  }

  /// 改成 [next],提示 [message] 并提供撤销(恢复到改之前)。
  void _apply(List<String> next, String message) {
    final before = _cardIds ?? const <String>[];
    setState(() => _cardIds = next);
    _save();
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: l10n.actionDeckBuilderUndo,
            onPressed: () {
              if (!mounted) {
                return;
              }
              _undoCount++;
              setState(() => _cardIds = before);
              _save();
            },
          ),
        ),
      );
  }

  /// 保存本地的最新状态;正在保存时排在后面,只存最后一份。
  void _save() {
    if (_saving) {
      _dirty = true;
      return;
    }
    _saving = true;
    _saveRun = _runSaves();
  }

  Future<void> _runSaves() async {
    try {
      do {
        _dirty = false;
        // 页面已经关了:剩下的改动由 dispose 补发(_flushPending)。
        if (!mounted) {
          return;
        }
        final deck = _deckIn(await _freshDecks());
        final target = _cardIds;
        if (!mounted || deck == null || target == null) {
          return;
        }
        _issued = target;
        final ok = await DeckFlows.saveCards(context, deck, target);
        if (!ok) {
          _dirty = false;
          _issued = _saved;
          if (mounted) {
            setState(() => _cardIds = _saved);
          }
          return;
        }
        _saved = target;
      } while (_dirty);
    } finally {
      _saving = false;
    }
  }

  /// 我的牌组列表;正在重读时等读完。保存会整份写名字和卡,重读中拿到的旧列表
  /// 可能没有刚建的这副、或还是改名前的名字。读失败退回手上的旧列表。
  Future<List<ActionDeck>?> _freshDecks() async {
    final decks = ref.read(actionDecksProvider);
    if (!decks.isLoading) {
      return decks.value;
    }
    try {
      return await ref.read(actionDecksProvider.future);
    } catch (_) {
      return decks.value;
    }
  }

  /// 服务端的这副牌组变了(卡片详情里改的、另一台设备改的):本地没有没存的
  /// 改动时跟上。正在保存或有改动排着队时不动,以本地为准。
  void _adoptIfIdle(AsyncValue<List<ActionDeck>> next) {
    final local = _cardIds;
    if (next.isLoading ||
        !next.hasValue ||
        _saving ||
        local == null ||
        !listEquals(local, _saved)) {
      return;
    }
    final deck = _deckIn(next.value);
    if (deck == null || listEquals(deck.cardIds, local)) {
      return;
    }
    setState(() {
      _cardIds = deck.cardIds;
      _saved = deck.cardIds;
      _issued = deck.cardIds;
    });
  }

  void _toggle(ActionTemplateCard card) {
    final current = _cardIds ?? const <String>[];
    final l10n = context.l10n;
    final removing = current.contains(card.id);
    if (removing) {
      _removedCount++;
    } else {
      _addedCount++;
    }
    _apply(
      cardIdsWithToggled(current, card.id),
      removing
          ? l10n.actionDeckBuilderRemoved(card.name)
          : l10n.actionDeckBuilderAdded(card.name),
    );
  }

  void _removeAt(int index, ActionTemplateCard? card) {
    final next = [...?_cardIds]..removeAt(index);
    _removedCount++;
    _apply(
      next,
      context.l10n.actionDeckBuilderRemoved(
        card?.name ?? context.l10n.actionDeckCardDeleted,
      ),
    );
  }

  void _move(int oldIndex, int newIndex) {
    // ReorderableListView 给的 newIndex 是「插入到原列表的哪个位置之前」。
    final target = newIndex > oldIndex ? newIndex - 1 : newIndex;
    if (target == oldIndex) {
      return;
    }
    _movedCount++;
    _apply(
      cardIdsMoved(_cardIds ?? const <String>[], oldIndex, target),
      context.l10n.actionDeckBuilderMoved,
    );
  }

  Future<void> _showDetail(ActionTemplateCard card) async {
    // 卡片详情里也能改这副牌组,它按存好的数据改:先等这边的保存都落地、
    // 列表读完,免得它在旧数据上改、盖掉刚才的改动。关掉之后的变化由
    // _adoptIfIdle 跟上。
    while (_saving) {
      await _saveRun;
    }
    if (!mounted) {
      return;
    }
    await _freshDecks();
    if (!mounted) {
      return;
    }
    await CardDetailSheetView.show(
      context,
      card: card,
      from: AnalyticsEvents.sourceBuilder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    ref.listen(actionDecksProvider, (_, next) => _adoptIfIdle(next));
    final decksAsync = ref.watch(actionDecksProvider);
    final decks = decksAsync.value;
    final myNames = ref.watch(myDeckDisplayNamesProvider);
    final cardsAsync = ref.watch(templateCardsProvider);
    final cards = cardsAsync.value ?? const <ActionTemplateCard>[];
    final cardsById = {for (final card in cards) card.id: card};
    final deck = _deckIn(decks);

    if (decks != null && deck == null && !decksAsync.isLoading) {
      // 牌组被删除(如另一设备)→ 离开。刷新中不算:刚建 / 刚复制的牌组
      // 进来时列表还在重读,旧列表里没有它。
      DeckFlows.leaveMissingDeckPage(context);
      return const Scaffold(body: SizedBox.shrink());
    }
    if (deck == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_cardIds == null) {
      _cardIds = deck.cardIds;
      _saved = deck.cardIds;
      _issued = deck.cardIds;
    }
    final cardIds = _cardIds!;
    final traits = deckTraitsOf(cardsOfDeck(cardIds, cardsById));
    final name = playableDeckNameText(l10n, PlayableDeck.mine(deck), myNames);

    // 「撤销」提示只对这一页有效:离开时收起,免得留在上一页点了没反应。
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: GestureDetector(
            key: const ValueKey('deck_builder_rename'),
            // 改名会整份写名字和卡:带上本地最新的卡,免得写回旧的卡。
            onTap: () => DeckFlows.rename(
              context,
              deck.copyWith(cardIds: _cardIds ?? deck.cardIds),
            ),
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
          ),
          actions: [
            AppBarFilledAction(
              key: const ValueKey('deck_builder_done'),
              icon: Icons.check_rounded,
              label: l10n.commonDone,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CoFitDimens.spacingLg,
                ),
                child: Text(
                  l10n.actionDeckBuilderSlotsHint,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.textTertiary,
                  ),
                ),
              ),
              const SizedBox(height: CoFitDimens.spacingSm),
              SizedBox(
                height: CoFitDimens.sizeFanCardHeight,
                child: cardIds.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: CoFitDimens.spacingLg,
                        ),
                        child: DashedBorder(
                          color: colors.borderStrong,
                          radius: CoFitDimens.radiusMd,
                          child: Center(
                            child: Text(
                              l10n.actionDeckBuilderEmpty,
                              key: const ValueKey('deck_builder_empty'),
                              textAlign: TextAlign.center,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.textTertiary,
                              ),
                            ),
                          ),
                        ),
                      )
                    : ReorderableListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: CoFitDimens.spacingLg,
                        ),
                        itemCount: cardIds.length,
                        onReorder: _move,
                        itemBuilder: (context, index) {
                          final card = cardsById[cardIds[index]];
                          return Padding(
                            key: ValueKey(
                              'deck_slot_${index}_${cardIds[index]}',
                            ),
                            padding: const EdgeInsets.only(
                              right: CoFitDimens.spacingSm,
                            ),
                            child: _SlotCard(
                              card: card,
                              onTap: () => _removeAt(index, card),
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  CoFitDimens.spacingLg,
                  CoFitDimens.spacingMd,
                  CoFitDimens.spacingLg,
                  CoFitDimens.spacingSm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: CoFitDimens.spacingSm,
                  children: [
                    Text(
                      [
                        l10n.actionDeckCardCount(traits.cardCount),
                        if (traits.cardCount > 0)
                          deckTraitsText(l10n, traits, maxTags: 3),
                      ].join(l10n.actionDeckTraitSeparator),
                      key: const ValueKey('deck_builder_stats'),
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    DeckTypeMixBar(typeCounts: traits.typeCounts),
                  ],
                ),
              ),
              Divider(
                color: colors.borderSubtle,
                height: CoFitDimens.spacingLg,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CoFitDimens.spacingLg,
                ),
                child: Text(
                  l10n.actionDeckBuilderLibraryHint,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.textTertiary,
                  ),
                ),
              ),
              Expanded(
                child: cardsAsync.isLoading && cards.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : LibraryTabBody(
                        cards: cards,
                        source: _source,
                        onSourceChanged: (source) =>
                            setState(() => _source = source),
                        selectedScenes: _scenes,
                        onToggleScene: (tag) => setState(() {
                          if (!_scenes.remove(tag)) {
                            _scenes.add(tag);
                          }
                        }),
                        onClearScenes: () => setState(_scenes.clear),
                        showCreateBanner: false,
                        markedCardIds: cardIds.toSet(),
                        onCardTap: _toggle,
                        onCardLongPress: _showDetail,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 卡位里的一张卡:类型色条 + 名字 + 时长。点一下拿掉(长按拖动由列表处理)。
class _SlotCard extends StatelessWidget {
  const _SlotCard({required this.card, required this.onTap});

  /// null = 线上已经没有这张卡。
  final ActionTemplateCard? card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: CoFitDimens.sizeFanCardWidth,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.bgSurface,
          borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
          border: Border.all(
            color: colors.borderStrong,
            width: CoFitDimens.borderWidthHairline,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: CoFitDimens.sizeCardTypeBar,
              color: card?.type.mainOf(colors) ?? colors.statusIdle,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(CoFitDimens.spacingXs),
                child: Text(
                  card?.name ?? l10n.actionDeckCardDeleted,
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: CoFitFontWeights.heading,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (card != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  CoFitDimens.spacingXs,
                  0,
                  CoFitDimens.spacingXs,
                  CoFitDimens.spacingXs,
                ),
                child: Text(
                  cardDurationText(l10n, card!.defaultDurationSec),
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.textTertiary,
                  ),
                  maxLines: 1,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
