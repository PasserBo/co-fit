import 'package:freezed_annotation/freezed_annotation.dart';

part 'official_deck.freezed.dart';

/// 官方牌组:按场景组好的一副牌,用来主推「运动零食」。
///
/// 数据在 `firestore/deck_templates.json`(SSOT,随 App 打包)。
/// 可以直接当手牌用(不复制),也可以复制成我的再改(redesign-deck-flows);
/// 新用户什么都不写,手牌就是默认的那一副(`defaultOfficialDeck`)。
@freezed
abstract class OfficialDeck with _$OfficialDeck {
  const factory OfficialDeck({
    required String id,

    /// 已按当前语言取好的名字。
    required String name,

    /// 官方卡 id,有序,允许重复。
    required List<String> cardIds,

    /// true = 推给新用户(清单里第一副为 true 的是新用户的默认手牌)。
    required bool seed,
  }) = _OfficialDeck;
}
