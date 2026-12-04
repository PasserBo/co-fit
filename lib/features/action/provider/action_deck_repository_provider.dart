import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n_provider.dart';
import '../../auth/provider/auth_state_provider.dart';
import '../data/firebase_action_deck_repository.dart';
import '../data/in_memory_action_deck_repository.dart';
import '../domain/action_deck_repository.dart';
import '../usecase/create_deck_usecase.dart';
import '../usecase/delete_deck_usecase.dart';
import '../usecase/seed_default_decks_usecase.dart';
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

/// 默认牌组的名字取播种那一刻的系统语言;写进去之后是用户自己的内容。
final seedDefaultDecksUsecaseProvider = Provider<SeedDefaultDecksUsecase>((
  ref,
) {
  final l10n = ref.watch(appLocalizationsProvider);
  return SeedDefaultDecksUsecase(
    ref.watch(actionDeckRepositoryProvider),
    deckNames: [
      l10n.actionDeckSeedStudy,
      l10n.actionDeckSeedMorning,
      l10n.actionDeckSeedSpare,
    ],
  );
});

final createDeckUsecaseProvider = Provider<CreateDeckUsecase>((ref) {
  return CreateDeckUsecase(ref.watch(actionDeckRepositoryProvider));
});

final updateDeckUsecaseProvider = Provider<UpdateDeckUsecase>((ref) {
  return UpdateDeckUsecase(ref.watch(actionDeckRepositoryProvider));
});

final deleteDeckUsecaseProvider = Provider<DeleteDeckUsecase>((ref) {
  return DeleteDeckUsecase(ref.watch(actionDeckRepositoryProvider));
});
