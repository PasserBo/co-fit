// DRAFT MODEL: UI 改造期间预估的数据模型,尚未与后端确认(G3 决议 2026-08-01)。
// 只存不可推导的最小事实:张数/总时长/缩略配色均由 cardIds 关联卡片现算;
// 「当前使用中牌组」是用户级偏好,放 ActionDeckRepository.activeDeckId,不放本 entity。
import 'package:freezed_annotation/freezed_annotation.dart';

part 'action_deck.freezed.dart';

/// 用户自己的牌组。官方牌组是 [OfficialDeck],不复制进这里也能当手牌。
@freezed
abstract class ActionDeck with _$ActionDeck {
  const factory ActionDeck({
    required String id,

    /// 存下来的名字:用户写的,或复制官方牌组那一刻的官方名。
    /// 给人看的名字用 `deckDisplayNames` 算([officialDeckId] 存在且没改过名时显示官方名)。
    required String name,

    /// 引用 card_templates 文档 id。有序(= 扇形手牌展开顺序、拖动排序结果),允许重复。
    required List<String> cardIds,

    /// 从哪副官方牌组复制来的(redesign-deck-flows);自己从空白建的为 null。
    String? officialDeckId,

    /// 用户改过名没有。只对带 [officialDeckId] 的牌组有意义:
    /// 没改过名就按当前语言显示官方名,改过就原样显示 [name]。
    @Default(false) bool nameEdited,
  }) = _ActionDeck;
}
