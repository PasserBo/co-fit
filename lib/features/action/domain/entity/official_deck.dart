import 'package:freezed_annotation/freezed_annotation.dart';

part 'official_deck.freezed.dart';

/// 官方牌组:按场景组好的一副牌,用来主推「运动零食」。
///
/// 数据在 `firestore/deck_templates.json`(SSOT,随 App 打包)。
/// 现在只用于给新用户播种牌组;牌组的管理与浏览方式以后再定。
@freezed
abstract class OfficialDeck with _$OfficialDeck {
  const factory OfficialDeck({
    required String id,

    /// 已按当前语言取好的名字。
    required String name,

    /// 官方卡 id,有序,允许重复。
    required List<String> cardIds,

    /// true = 播种给新用户(按清单顺序,第一副是默认手牌)。
    required bool seed,
  }) = _OfficialDeck;
}
