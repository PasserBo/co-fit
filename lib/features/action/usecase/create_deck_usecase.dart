import 'package:uuid/uuid.dart';

import '../domain/action_deck_repository.dart';
import '../domain/entity/action_deck.dart';

/// 新建牌组。cardIds 允许为空(先建组后加卡)、有序、允许重复(G3 决议)。
class CreateDeckUsecase {
  CreateDeckUsecase(this._repository, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  static const int nameMaxLength = 20;

  final ActionDeckRepository _repository;
  final Uuid _uuid;

  /// [officialDeckId]:复制自哪副官方牌组(没改过名的副本按语言显示官方名)。
  ///
  /// [currentHandRef]:此刻手牌牌组的引用。用户还没有选过手牌(新用户用的是
  /// 默认官方牌组,什么都没写)时先把它记下来,否则建了第一副自己的牌组后,
  /// 手牌会按「有自己的牌组就用第一副」跳到新牌组上。
  Future<ActionDeck> execute({
    required String name,
    List<String> cardIds = const [],
    String? officialDeckId,
    String? currentHandRef,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty || trimmedName.length > nameMaxLength) {
      throw ArgumentError.value(
        name,
        'name',
        'Deck name must be 1..$nameMaxLength characters.',
      );
    }
    final deck = ActionDeck(
      id: _uuid.v4(),
      name: trimmedName,
      cardIds: List.unmodifiable(cardIds),
      officialDeckId: officialDeckId,
    );
    if (currentHandRef != null && await _repository.getActiveDeckId() == null) {
      await _repository.setActiveDeckId(currentHandRef);
    }
    await _repository.createDeck(deck);
    return deck;
  }
}

/// 名字超长时截到上限(官方名、默认名进来时用;用户输入由表单拦)。
String clampDeckName(String name) {
  final trimmed = name.trim();
  return trimmed.length <= CreateDeckUsecase.nameMaxLength
      ? trimmed
      : trimmed.substring(0, CreateDeckUsecase.nameMaxLength);
}
