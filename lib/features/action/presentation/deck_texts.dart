import '../../../core/l10n/l10n.dart';
import '../domain/deck_display_name.dart';
import '../domain/deck_traits.dart';
import '../domain/playable_deck.dart';
import 'widget/card_scene_tag_style.dart';

/// 牌组相关的显示文字(domain 只给结构,文字在这里按界面语言拼)。

/// 我的牌组的显示名:第二份起的未改名副本带编号(「安静版 2」)。
String myDeckNameText(AppLocalizations l10n, DeckDisplayName name) {
  return name.copyNumber <= 1
      ? name.name
      : l10n.actionDeckCopyNumbered(name.name, name.copyNumber);
}

/// 任意一副牌组(我的或官方)的显示名。
///
/// [myNames] 是 `myDeckDisplayNamesProvider` 的结果;找不到时退回存下来的名字。
String playableDeckNameText(
  AppLocalizations l10n,
  PlayableDeck deck,
  Map<String, DeckDisplayName> myNames,
) {
  final official = deck.official;
  if (official != null) {
    return official.name;
  }
  final mine = deck.mine!;
  return myDeckNameText(
    l10n,
    myNames[mine.id] ?? DeckDisplayName(name: mine.name),
  );
}

/// 新建牌组的默认名:「我的牌组」「我的牌组 2」…(N 由 `nextDefaultDeckNumber` 定)。
String defaultDeckNameText(AppLocalizations l10n, int number) {
  return number <= 1
      ? l10n.actionDeckSeedFallback
      : l10n.actionDeckDefaultNumbered(number);
}

/// 牌组的性格一行:共有场景(最多 [maxTags] 个)· 约几分钟;没有卡为空串。
String deckTraitsText(
  AppLocalizations l10n,
  DeckTraits traits, {
  int maxTags = 2,
}) {
  if (traits.cardCount == 0) {
    return '';
  }
  return [
    for (final tag in traits.commonTags.take(maxTags)) tag.labelOf(l10n),
    l10n.actionDeckTraitMinutes(traits.approxMinutes),
  ].join(l10n.actionDeckTraitSeparator);
}
