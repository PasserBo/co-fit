import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n_provider.dart';
import '../../auth/provider/auth_state_provider.dart';
import '../data/asset_official_deck_repository.dart';
import '../data/firebase_action_deck_repository.dart';
import '../data/in_memory_action_deck_repository.dart';
import '../data/shared_preferences_recent_decks_repository.dart';
import '../domain/action_deck_repository.dart';
import '../domain/entity/official_deck.dart';
import '../domain/official_deck_repository.dart';
import '../domain/recent_decks_repository.dart';
import '../usecase/copy_deck_usecase.dart';
import '../usecase/create_deck_usecase.dart';
import '../usecase/delete_deck_usecase.dart';
import '../usecase/ensure_fallback_deck_usecase.dart';
import '../usecase/rename_deck_usecase.dart';
import '../usecase/switch_active_deck_usecase.dart';
import '../usecase/update_deck_usecase.dart';

/// DI:牌组仓库(A2 云端化)。
/// 已登录 → Firestore(users/{uid}/decks + profile.activeDeckId);
/// 未登录(widgetbook/测试)→ 空 in-memory 兜底。
final actionDeckRepositoryProvider = Provider<ActionDeckRepository>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return InMemoryActionDeckRepository();
  }
  return FirebaseActionDeckRepository(userId: user.uid);
});

/// DI:官方牌组清单(随 App 打包的 `firestore/deck_templates.json`)。
/// 牌组名取读取那一刻的系统语言(iOS 换系统语言会重启 App,和官方卡名一样)。
final officialDeckRepositoryProvider = Provider<OfficialDeckRepository>((ref) {
  return AssetOfficialDeckRepository(
    languageTag: () => ref.read(appLanguageTagProvider),
  );
});

/// 官方牌组清单。读不到时给空清单(手牌会退回兜底牌组),不让它挡住手牌。
final officialDecksProvider = FutureProvider<List<OfficialDeck>>((ref) async {
  try {
    return await ref.watch(officialDeckRepositoryProvider).getOfficialDecks();
  } catch (_) {
    return const <OfficialDeck>[];
  }
});

/// DI:最近用过的牌组(本机)。
final recentDecksRepositoryProvider = Provider<RecentDecksRepository>((ref) {
  return SharedPreferencesRecentDecksRepository();
});

/// 兜底牌组的名字取建牌组那一刻的系统语言;写进去之后是用户自己的内容。
final ensureFallbackDeckUsecaseProvider = Provider<EnsureFallbackDeckUsecase>((
  ref,
) {
  final l10n = ref.watch(appLocalizationsProvider);
  return EnsureFallbackDeckUsecase(
    ref.watch(actionDeckRepositoryProvider),
    fallbackDeckName: l10n.actionDeckSeedFallback,
  );
});

final createDeckUsecaseProvider = Provider<CreateDeckUsecase>((ref) {
  return CreateDeckUsecase(ref.watch(actionDeckRepositoryProvider));
});

final copyDeckUsecaseProvider = Provider<CopyDeckUsecase>((ref) {
  return CopyDeckUsecase(
    ref.watch(actionDeckRepositoryProvider),
    ref.watch(createDeckUsecaseProvider),
  );
});

final updateDeckUsecaseProvider = Provider<UpdateDeckUsecase>((ref) {
  return UpdateDeckUsecase(ref.watch(actionDeckRepositoryProvider));
});

final renameDeckUsecaseProvider = Provider<RenameDeckUsecase>((ref) {
  return RenameDeckUsecase(ref.watch(updateDeckUsecaseProvider));
});

final deleteDeckUsecaseProvider = Provider<DeleteDeckUsecase>((ref) {
  return DeleteDeckUsecase(ref.watch(actionDeckRepositoryProvider));
});

final switchActiveDeckUsecaseProvider = Provider<SwitchActiveDeckUsecase>((
  ref,
) {
  return SwitchActiveDeckUsecase(
    ref.watch(actionDeckRepositoryProvider),
    ref.watch(recentDecksRepositoryProvider),
    userId: ref.watch(authStateProvider).value?.uid,
  );
});
