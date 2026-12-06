import '../domain/entity/action_deck.dart';
import 'update_deck_usecase.dart';

/// 给我的牌组改名(改名输入框预填的是当前显示的名字)。
///
/// 文字和 [displayedName] 一样 = 没改,不保存,返回 false;
/// 改了 → 存用户写的名字,并标记改过名(之后不再随语言显示官方名)。
class RenameDeckUsecase {
  RenameDeckUsecase(this._update);

  final UpdateDeckUsecase _update;

  Future<bool> execute({
    required ActionDeck deck,
    required String displayedName,
    required String newName,
  }) async {
    if (newName.trim() == displayedName.trim()) {
      return false;
    }
    await _update.execute(deck.copyWith(name: newName, nameEdited: true));
    return true;
  }
}
