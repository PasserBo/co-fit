import 'entity/action_deck.dart';
import 'entity/official_deck.dart';

/// 我的一副牌组该怎么显示名字。拼成文字(编号的格式)在 presentation。
class DeckDisplayName {
  const DeckDisplayName({required this.name, this.copyNumber = 1});

  /// 显示的名字:用户写的,或当前语言的官方名。
  final String name;

  /// 同一副官方牌组有多份没改过名的副本时,这是第几份(从 1 起);
  /// 1 = 不加编号。
  final int copyNumber;

  @override
  bool operator ==(Object other) =>
      other is DeckDisplayName &&
      other.name == name &&
      other.copyNumber == copyNumber;

  @override
  int get hashCode => Object.hash(name, copyNumber);

  @override
  String toString() => 'DeckDisplayName($name, $copyNumber)';
}

/// 我的牌组 → 显示名(add-deck-sharing 的牌组名规则,这次只用到自己看的部分):
///
/// - 带来源且没改过名 → 来源官方牌组在当前语言的名字([officialDecks] 已按语言取好);
///   清单里找不到这副官方牌组时退回存下来的名字。
/// - 同一副官方牌组的多份没改过名的副本,按 [myDecks] 的顺序(创建顺序)从第二份起编号。
/// - 其余 → 存下来的名字。
Map<String, DeckDisplayName> deckDisplayNames({
  required List<ActionDeck> myDecks,
  required List<OfficialDeck> officialDecks,
}) {
  final officialNames = {for (final deck in officialDecks) deck.id: deck.name};
  final copiesSeen = <String, int>{};
  return {
    for (final deck in myDecks)
      deck.id: () {
        final sourceId = deck.officialDeckId;
        if (sourceId == null || deck.nameEdited) {
          return DeckDisplayName(name: deck.name);
        }
        final copyNumber = (copiesSeen[sourceId] ?? 0) + 1;
        copiesSeen[sourceId] = copyNumber;
        return DeckDisplayName(
          name: officialNames[sourceId] ?? deck.name,
          copyNumber: copyNumber,
        );
      }(),
  };
}

/// 新建牌组的默认名「我的牌组 N」里的 N:[taken] 里还没出现过的最小正整数。
///
/// [taken] 是现有牌组正在显示的名字,[nameOf] 把 N 拼成名字(文字在 presentation)。
/// N = 1 时 [nameOf] 可以返回不带数字的名字。
int nextDefaultDeckNumber(
  Iterable<String> taken,
  String Function(int number) nameOf,
) {
  final used = taken.toSet();
  var number = 1;
  while (used.contains(nameOf(number))) {
    number++;
  }
  return number;
}
