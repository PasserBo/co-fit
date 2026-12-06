import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics_events.dart';
import '../../../core/analytics/analytics_provider.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widget/cofit_confirm_sheet.dart';
import '../domain/deck_card_edit.dart';
import '../domain/deck_display_name.dart';
import '../domain/entity/action_deck.dart';
import '../domain/entity/official_deck.dart';
import '../domain/playable_deck.dart';
import '../provider/action_deck_repository_provider.dart';
import '../provider/action_decks_provider.dart';
import 'deck_texts.dart';
import 'view/deck_builder_page_view.dart';
import 'view/deck_detail_page_view.dart';
import 'view/new_deck_sheet_view.dart';
import 'widget/deck_name_dialog.dart';

/// 牌库、牌组详情、卡片详情、房间共用的牌组动线(redesign-deck-flows)。
///
/// 每一步 await 之后页面都可能已经关掉,所以一律经 [ProviderContainer] 读写,
/// 不用 `WidgetRef`;提示用调用方的 context(还挂着才提示)。
abstract final class DeckFlows {
  static ProviderContainer _container(BuildContext context) =>
      ProviderScope.containerOf(context, listen: false);

  static void toast(BuildContext context, String message) {
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// 记一条使用数据(docs/analytics/events.md「牌组」);失败不影响功能。
  static void log(
    BuildContext context,
    String name, [
    Map<String, Object> params = const {},
  ]) {
    _log(_container(context), name, params);
  }

  static void _log(
    ProviderContainer container,
    String name, [
    Map<String, Object> params = const {},
  ]) {
    unawaited(container.read(analyticsTrackerProvider).log(name, params));
  }

  /// 牌组是官方的还是我的;有官方来源时带上官方牌组 id。
  static Map<String, Object> _kindParams(PlayableDeck deck) {
    final officialId = deck.basedOnOfficialId;
    return {
      AnalyticsEvents.pDeckKind: deck.isOfficial
          ? AnalyticsEvents.kindOfficial
          : AnalyticsEvents.kindMine,
      AnalyticsEvents.pOfficialDeckId: ?officialId,
    };
  }

  /// 写完牌组之后让依赖它的显示刷新。
  static void _refresh(ProviderContainer container) {
    container
      ..invalidate(actionDecksProvider)
      ..invalidate(activeDeckIdProvider)
      ..invalidate(recentDeckRefsProvider);
  }

  /// 这一页展示的牌组没了(另一台设备删了 / 官方清单里没了 / 这一页刚删了它):
  /// 离开这一页。调用方只在列表**读完**之后判断——刷新中拿到的还是旧列表,
  /// 刚建的牌组还不在里面,不能当成被删。这一页在最上面就正常返回;被别的页面
  /// 盖着就只把它自己移走;已经在退出(比如刚删完正在返回)就什么都不做,
  /// 免得把下面的页面也关掉。在 build 里调用。
  static void leaveMissingDeckPage(BuildContext context) {
    final route = ModalRoute.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted || route == null) {
        return;
      }
      final navigator = Navigator.of(context);
      if (route.isCurrent) {
        if (navigator.canPop()) {
          navigator.pop();
        }
      } else if (route.isActive && !route.isFirst) {
        navigator.removeRoute(route);
      }
    });
  }

  /// 正在建 / 复制牌组:连点只建一副(第二下直接忽略)。
  static bool _creating = false;

  static List<ActionDeck> _myDecks(ProviderContainer container) =>
      container.read(actionDecksProvider).value ?? const <ActionDeck>[];

  static List<OfficialDeck> _officialDecks(ProviderContainer container) =>
      container.read(officialDecksProvider).value ?? const <OfficialDeck>[];

  /// 一副牌组此刻的显示名。
  static String nameOf(BuildContext context, PlayableDeck deck) {
    final container = _container(context);
    return playableDeckNameText(
      context.l10n,
      deck,
      container.read(myDeckDisplayNamesProvider),
    );
  }

  /// 新建牌组的默认名(「我的牌组」「我的牌组 2」…,避开正在显示的名字)。
  static String nextDefaultName(BuildContext context) {
    final container = _container(context);
    final l10n = context.l10n;
    final names = container.read(myDeckDisplayNamesProvider).values;
    final taken = names.map((name) => myDeckNameText(l10n, name));
    final number = nextDefaultDeckNumber(
      taken,
      (n) => defaultDeckNameText(l10n, n),
    );
    return defaultDeckNameText(l10n, number);
  }

  static Future<void> openDetail(BuildContext context, String deckRef) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DeckDetailPageView(deckRef: deckRef),
      ),
    );
  }

  /// 打开我的牌组的组牌页;返回时组牌页已经关掉。
  /// [from] 是从哪儿进来的(埋点 `source`)。
  static Future<void> openBuilder(
    BuildContext context,
    String deckId, {
    required String from,
  }) {
    log(context, AnalyticsEvents.deckBuilderOpened, {
      AnalyticsEvents.pSource: from,
    });
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DeckBuilderPageView(deckId: deckId),
      ),
    );
  }

  /// 把这副牌组设为手牌(官方牌组不复制)。成功返回 true。
  /// [announce] = false 时成功不提示(房间里换牌组,手牌重新发牌本身就是反馈)。
  static Future<bool> use(
    BuildContext context,
    PlayableDeck deck, {
    required String from,
    bool announce = true,
  }) async {
    final container = _container(context);
    final l10n = context.l10n;
    final name = nameOf(context, deck);
    try {
      await container
          .read(switchActiveDeckUsecaseProvider)
          .execute(
            ref: deck.ref,
            previousRef: container.read(activeDeckRefProvider),
          );
      _refresh(container);
      _log(container, AnalyticsEvents.deckSetAsHand, {
        ..._kindParams(deck),
        AnalyticsEvents.pSource: from,
      });
      if (announce && context.mounted) {
        toast(context, l10n.actionDeckSetActiveDone(name));
      }
      return true;
    } catch (error) {
      debugPrint('deck_flows.dart use: $error');
      if (context.mounted) {
        toast(context, l10n.actionDeckSaveFailed);
      }
      return false;
    }
  }

  /// 复制成我的;失败提示并返回 null。被复制的正是手牌时,副本接替成为手牌。
  static Future<ActionDeck?> copy(
    BuildContext context,
    PlayableDeck source, {
    required String from,
    required String start,
  }) async {
    if (_creating) {
      return null;
    }
    final container = _container(context);
    final l10n = context.l10n;
    final storedName = nameOf(context, source);
    final defaultName = nextDefaultName(context);
    final countBefore = _myDecks(container).length;
    _creating = true;
    try {
      final copy = await container
          .read(copyDeckUsecaseProvider)
          .execute(
            source: source,
            storedName: storedName,
            defaultName: defaultName,
            currentHandRef: container.read(activeDeckRefProvider),
          );
      _refresh(container);
      final officialId = copy.officialDeckId;
      _log(container, AnalyticsEvents.deckCreated, {
        AnalyticsEvents.pStart: start,
        AnalyticsEvents.pSource: from,
        AnalyticsEvents.pOfficialDeckId: ?officialId,
        AnalyticsEvents.pMyDeckCount: countBefore + 1,
      });
      return copy;
    } catch (error) {
      debugPrint('deck_flows.dart copy: $error');
      if (context.mounted) {
        toast(context, l10n.actionDeckCopyFailed);
      }
      return null;
    } finally {
      _creating = false;
    }
  }

  /// 复制成我的,然后进组牌页。官方牌组详情里复制后进组牌页记作
  /// `deck_detail_copy`(和「我的牌组详情 → 组牌」分开)。
  static Future<void> copyAndBuild(
    BuildContext context,
    PlayableDeck source, {
    required String from,
    required String start,
  }) async {
    final copy = await DeckFlows.copy(
      context,
      source,
      from: from,
      start: start,
    );
    if (copy != null && context.mounted) {
      await openBuilder(
        context,
        copy.id,
        from: from == AnalyticsEvents.sourceDeckDetail
            ? AnalyticsEvents.sourceDeckDetailCopy
            : from,
      );
    }
  }

  /// 编辑一副牌组:我的直接进组牌页;官方的不能直接改,入口本身写的就是
  /// 「复制并编辑」,所以不再确认,直接复制一份进副本的组牌页。
  static Future<void> edit(
    BuildContext context,
    PlayableDeck deck, {
    required String from,
  }) async {
    final mine = deck.mine;
    if (mine != null) {
      await openBuilder(context, mine.id, from: from);
      return;
    }
    await copyAndBuild(
      context,
      deck,
      from: from,
      start: AnalyticsEvents.startOfficial,
    );
  }

  /// 「新建牌组」:先选起点,再进组牌页。
  static Future<void> createNew(BuildContext context) async {
    final start = await NewDeckSheetView.show(context);
    if (start == null || !context.mounted) {
      return;
    }
    final container = _container(context);
    switch (start) {
      case NewDeckFromOfficial(:final deck):
        await copyAndBuild(
          context,
          PlayableDeck.official(deck),
          from: AnalyticsEvents.sourceNewDeckSheet,
          start: AnalyticsEvents.startOfficial,
        );
      case NewDeckCopyHand():
        final hand = container.read(activePlayableDeckProvider);
        if (hand != null) {
          await copyAndBuild(
            context,
            hand,
            from: AnalyticsEvents.sourceNewDeckSheet,
            start: AnalyticsEvents.startHand,
          );
        }
      case NewDeckBlank():
        final created = await _createDeck(
          context,
          cardIds: const [],
          from: AnalyticsEvents.sourceNewDeckSheet,
          start: AnalyticsEvents.startBlank,
        );
        if (created != null && context.mounted) {
          await openBuilder(
            context,
            created.id,
            from: AnalyticsEvents.sourceNewDeckSheet,
          );
        }
    }
  }

  /// 「新建一副并加入」:默认名的新牌组,里面只有 [cardId]。
  static Future<ActionDeck?> createWithCard(
    BuildContext context,
    String cardId,
  ) async {
    final created = await _createDeck(
      context,
      cardIds: [cardId],
      from: AnalyticsEvents.sourceCardDetail,
      start: AnalyticsEvents.startSingleCard,
    );
    if (created != null && context.mounted) {
      toast(context, context.l10n.actionCardAddedToDeck(created.name));
    }
    return created;
  }

  static Future<ActionDeck?> _createDeck(
    BuildContext context, {
    required List<String> cardIds,
    required String from,
    required String start,
  }) async {
    if (_creating) {
      return null;
    }
    final container = _container(context);
    final l10n = context.l10n;
    final countBefore = _myDecks(container).length;
    _creating = true;
    try {
      final created = await container
          .read(createDeckUsecaseProvider)
          .execute(
            name: nextDefaultName(context),
            cardIds: cardIds,
            currentHandRef: container.read(activeDeckRefProvider),
          );
      _refresh(container);
      _log(container, AnalyticsEvents.deckCreated, {
        AnalyticsEvents.pStart: start,
        AnalyticsEvents.pSource: from,
        AnalyticsEvents.pMyDeckCount: countBefore + 1,
      });
      return created;
    } catch (error) {
      debugPrint('deck_flows.dart create: $error');
      if (context.mounted) {
        toast(context, l10n.actionDeckCreateFailed);
      }
      return null;
    } finally {
      _creating = false;
    }
  }

  /// 改名:预填当前显示的名字;没改文字等于没改。
  static Future<void> rename(BuildContext context, ActionDeck deck) async {
    final container = _container(context);
    final l10n = context.l10n;
    final displayed = nameOf(context, PlayableDeck.mine(deck));
    final name = await showDeckNameDialog(
      context,
      title: l10n.actionDeckRenameTitle,
      confirmLabel: l10n.commonSave,
      initialName: displayed,
    );
    if (name == null || !context.mounted) {
      return;
    }
    try {
      final changed = await container
          .read(renameDeckUsecaseProvider)
          .execute(deck: deck, displayedName: displayed, newName: name);
      if (changed) {
        _refresh(container);
      }
    } catch (error) {
      debugPrint('deck_flows.dart rename: $error');
      if (context.mounted) {
        toast(context, l10n.actionDeckRenameFailed);
      }
    }
  }

  /// 删除我的牌组(确认后)。删的是手牌时,手牌换成剩下的第一副;
  /// 一副都不剩就换成默认官方牌组。删掉了返回 true。
  static Future<bool> delete(BuildContext context, ActionDeck deck) async {
    final container = _container(context);
    final l10n = context.l10n;
    final deckName = nameOf(context, PlayableDeck.mine(deck));
    final isActive = container.read(activeDeckRefProvider) == deck.id;
    final countBefore = _myDecks(container).length;
    String? nextName;
    var nextIsOfficial = false;
    if (isActive) {
      ActionDeck? successor;
      for (final candidate in _myDecks(container)) {
        if (candidate.id != deck.id) {
          successor = candidate;
          break;
        }
      }
      if (successor != null) {
        nextName = nameOf(context, PlayableDeck.mine(successor));
      } else {
        final fallback = defaultOfficialDeck(_officialDecks(container));
        nextName = fallback?.name;
        nextIsOfficial = true;
      }
    }

    final confirmed = await showCoFitConfirmSheet(
      context,
      title: l10n.actionDeckDeleteTitle(deckName),
      message: !isActive || nextName == null
          ? l10n.actionDeckDeleteMessage
          : (nextIsOfficial
                ? l10n.actionDeckDeleteMessageActiveOfficial(nextName)
                : l10n.actionDeckDeleteMessageActiveNext(nextName)),
      confirmLabel: l10n.commonDelete,
      danger: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed != true || !context.mounted) {
      return false;
    }
    try {
      await container.read(deleteDeckUsecaseProvider).execute(deckId: deck.id);
      _refresh(container);
      _log(container, AnalyticsEvents.deckDeleted, {
        AnalyticsEvents.pWasHand: AnalyticsEvents.flag(isActive),
        AnalyticsEvents.pMyDeckCount: countBefore > 0 ? countBefore - 1 : 0,
      });
      if (context.mounted) {
        toast(
          context,
          isActive && nextName != null
              ? l10n.actionDeckDeletedSwitched(deckName, nextName)
              : l10n.actionDeckDeleted(deckName),
        );
      }
      return true;
    } catch (error) {
      debugPrint('deck_flows.dart delete: $error');
      if (context.mounted) {
        toast(context, l10n.actionDeckDeleteFailed);
      }
      return false;
    }
  }

  /// 把 [deck] 的卡换成 [cardIds] 并保存;失败提示并返回 false。
  static Future<bool> saveCards(
    BuildContext context,
    ActionDeck deck,
    List<String> cardIds,
  ) async {
    final container = _container(context);
    final l10n = context.l10n;
    try {
      await container
          .read(updateDeckUsecaseProvider)
          .execute(deck.copyWith(cardIds: cardIds));
      container.invalidate(actionDecksProvider);
      return true;
    } catch (error) {
      debugPrint('deck_flows.dart saveCards: $error');
      if (context.mounted) {
        toast(context, l10n.actionDeckSaveFailed);
      }
      return false;
    }
  }

  /// 卡片详情的勾选:有就拿掉(所有这张),没有就加到最后。
  static Future<bool> toggleCard(
    BuildContext context,
    ActionDeck deck,
    String cardId,
  ) {
    return saveCards(context, deck, cardIdsWithToggled(deck.cardIds, cardId));
  }

  /// 我的牌组的显示名表(给纯组件用)。
  static Map<String, DeckDisplayName> myNames(BuildContext context) =>
      _container(context).read(myDeckDisplayNamesProvider);
}
