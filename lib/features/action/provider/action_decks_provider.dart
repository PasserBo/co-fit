import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/provider/auth_state_provider.dart';
import '../domain/deck_display_name.dart';
import '../domain/entity/action_deck.dart';
import '../domain/entity/action_template_card.dart';
import '../domain/entity/official_deck.dart';
import '../domain/playable_deck.dart';
import '../presentation/action_template_usecase_provider.dart';
import 'action_deck_repository_provider.dart';

/// 我的牌组(按创建顺序)。卡读到之后先跑一次兜底(只在极端情况下建牌组)。
final actionDecksProvider = FutureProvider<List<ActionDeck>>((ref) async {
  final cards =
      ref.watch(templateCardsProvider).value ?? const <ActionTemplateCard>[];
  if (cards.isNotEmpty) {
    final officialDecks = await ref.watch(officialDecksProvider.future);
    await ref
        .watch(ensureFallbackDeckUsecaseProvider)
        .execute(cards: cards, officialDecks: officialDecks);
  }
  return ref.watch(actionDeckRepositoryProvider).getDecks();
});

/// 存下来的「当前牌组」引用(我的牌组 id 或 `official:<id>`);没选过为 null。
final activeDeckIdProvider = FutureProvider<String?>((ref) {
  return ref.watch(actionDeckRepositoryProvider).getActiveDeckId();
});

/// 当前手牌牌组(我的或官方),按 `resolveActiveDeck` 解析;
/// 牌组、清单或存下来的手牌引用还没读到时为 null(引用没读到就解析,
/// 冷启动会先闪一下默认官方牌组)。引用读失败按「没选过」解析。
final activePlayableDeckProvider = Provider<PlayableDeck?>((ref) {
  final decks = ref.watch(actionDecksProvider).value;
  final officialDecks = ref.watch(officialDecksProvider).value;
  final activeRef = ref.watch(activeDeckIdProvider);
  if (decks == null || officialDecks == null || _firstLoad(activeRef)) {
    return null;
  }
  return resolveActiveDeck(
    activeRef: activeRef.value,
    myDecks: decks,
    officialDecks: officialDecks,
  );
});

/// 当前手牌的引用(用来标「使用中」);还没读到为 null。
final activeDeckRefProvider = Provider<String?>((ref) {
  return ref.watch(activePlayableDeckProvider)?.ref;
});

/// 当前手牌:使用中牌组里、仍然存在的卡,按牌组顺序。
final activeHandProvider = Provider<List<ActionTemplateCard>>((ref) {
  final cards =
      ref.watch(templateCardsProvider).value ?? const <ActionTemplateCard>[];
  final byId = {for (final card in cards) card.id: card};
  return [
    for (final id
        in ref.watch(activePlayableDeckProvider)?.cardIds ?? const <String>[])
      if (byId[id] != null) byId[id]!,
  ];
});

/// 手牌数据是否还在加载(牌组、官方清单、手牌引用或卡片任一未就绪)。
final activeHandLoadingProvider = Provider<bool>((ref) {
  return ref.watch(actionDecksProvider).isLoading ||
      ref.watch(officialDecksProvider).isLoading ||
      _firstLoad(ref.watch(activeDeckIdProvider)) ||
      ref.watch(templateCardsProvider).isLoading;
});

/// 第一次读还没有结果(刷新时带着旧值不算)。
bool _firstLoad(AsyncValue<Object?> value) =>
    !value.hasValue && !value.hasError;

/// 我的牌组 → 显示名(没改过名的副本按当前语言显示官方名、多份副本带编号)。
final myDeckDisplayNamesProvider = Provider<Map<String, DeckDisplayName>>((
  ref,
) {
  return deckDisplayNames(
    myDecks: ref.watch(actionDecksProvider).value ?? const <ActionDeck>[],
    officialDecks:
        ref.watch(officialDecksProvider).value ?? const <OfficialDeck>[],
  );
});

/// 最近用过的牌组引用(本机,最近的在前;还没读到为空)。
final recentDeckRefsProvider = FutureProvider<List<String>>((ref) async {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) {
    return const <String>[];
  }
  try {
    return await ref.watch(recentDecksRepositoryProvider).load(userId: uid);
  } catch (_) {
    return const <String>[];
  }
});
