import '../domain/action_deck_repository.dart';
import '../domain/entity/action_deck.dart';
import '../domain/entity/action_template_card.dart';

/// 首启种子牌组。幂等:已有任何牌组则不再播种;固定 deck id。
/// 按 SSOT 模板 id 指定(docs/default_card_templates.md §4);线上缺卡时跳过该 id,
/// 一张都没有(老模板集)则退回按下标取卡的旧规则。
///
/// 牌组名由调用方传入([deckNames],与 [seedCardIds] 一一对应):这是给人看的文字,
/// 接线处按播种那一刻的系统语言取;写进去之后就是用户自己的内容,不再跟语言变。
class SeedDefaultDecksUsecase {
  SeedDefaultDecksUsecase(this._repository, {required this.deckNames})
    : assert(deckNames.length == seedCardIds.length);

  /// 三个默认牌组的名字,顺序同 [seedCardIds]。
  final List<String> deckNames;

  static const _seedSizes = [5, 4, 3];
  static const seedCardIds = [
    ['neck_stretch', 'side_bend', 'calf_raise', 'wall_sit', 'breathing'],
    ['cat_cow', 'jumping_jack', 'squat', 'forward_fold'],
    ['squat', 'plank', 'march'],
  ];

  final ActionDeckRepository _repository;

  Future<void> execute({required List<ActionTemplateCard> cards}) async {
    if (cards.isEmpty) {
      return;
    }
    final existing = await _repository.getDecks();
    if (existing.isNotEmpty) {
      return;
    }

    final available = cards.map((c) => c.id).toSet();
    for (var i = 0; i < seedCardIds.length; i++) {
      var cardIds = seedCardIds[i]
          .where(available.contains)
          .toList(growable: false);
      if (cardIds.isEmpty) {
        cardIds = List.generate(
          _seedSizes[i],
          (j) => cards[(i * 2 + j) % cards.length].id,
        );
      }
      await _repository.createDeck(
        ActionDeck(id: 'deck_${i + 1}', name: deckNames[i], cardIds: cardIds),
      );
    }

    final activeDeckId = await _repository.getActiveDeckId();
    if (activeDeckId == null) {
      await _repository.setActiveDeckId('deck_1');
    }
  }
}
