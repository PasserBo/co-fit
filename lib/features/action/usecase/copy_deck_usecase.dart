import '../domain/action_deck_repository.dart';
import '../domain/entity/action_deck.dart';
import '../domain/playable_deck.dart';
import 'create_deck_usecase.dart';

/// 把一副牌组复制成我的(官方牌组的「复制并编辑」、
/// 新建牌组的「从官方牌组」与「复制当前手牌」)。
///
/// 命名(design.md §2):
/// - 官方牌组,或「指向官方」(带来源且没改过名)的我的牌组 → 副本记下来源,
///   没改过名,按语言显示官方名;[storedName] 是复制那一刻的显示名,存下来给旧版本看。
/// - 其余(用户写过名字的牌组)→ 用 [defaultName](「我的牌组 N」)。
///
/// 被复制的是正在用的**官方**牌组时,副本接替成为手牌(改官方手牌只能先复制,
/// 改完要用的是副本)。复制自己的手牌(新建牌组 → 复制当前手牌)不换手牌:
/// 新牌组不抢手牌。
class CopyDeckUsecase {
  CopyDeckUsecase(this._repository, this._create);

  final ActionDeckRepository _repository;
  final CreateDeckUsecase _create;

  Future<ActionDeck> execute({
    required PlayableDeck source,
    required String storedName,
    required String defaultName,
    required String? currentHandRef,
  }) async {
    final officialId = source.isOfficial
        ? source.official!.id
        : (source.mine!.nameEdited ? null : source.mine!.officialDeckId);
    final copy = await _create.execute(
      name: clampDeckName(officialId != null ? storedName : defaultName),
      cardIds: source.cardIds,
      officialDeckId: officialId,
      currentHandRef: currentHandRef,
    );
    if (source.isOfficial && currentHandRef == source.ref) {
      await _repository.setActiveDeckId(copy.id);
    }
    return copy;
  }
}
