import 'entity/action_source.dart';
import 'entity/action_template_card.dart';

/// 官方卡的名字按语言取(change add-i18n,T9)。
///
/// 语言键是 `AppLocale.tag` 给的那四种(`en` / `ja` / `zh-Hans` / `zh-Hant`),
/// 和 `firestore/card_templates.json` 里每张卡的 `names` 用的键一致。

/// 当前语言没有名字时退回的语言(与 `AppLocale.fallback` 的语言键一致)。
const officialCardNameFallbackLanguage = 'en';

/// 一张官方卡显示哪个名字:
/// 1. `names[languageTag]`;
/// 2. 没有 → `names['en']`;
/// 3. 还没有 → [legacyName](`name` 字段,简体中文;旧数据只有它)。
///
/// [names] 是文档里的原始值:不存在、不是 map、值不是非空字符串,都当作没有,不抛错。
String pickOfficialCardName({
  required Object? names,
  required String languageTag,
  required String legacyName,
}) {
  if (names is! Map) {
    return legacyName;
  }
  return _readName(names[languageTag]) ??
      _readName(names[officialCardNameFallbackLanguage]) ??
      legacyName;
}

/// 别人打出的卡在本机显示哪个名字。
///
/// 出牌事件 / 在线状态里带的卡名([nameFromSender])是**对方语言**的。
/// 本机的官方卡里找得到 [templateId] → 用本机语言的名字;
/// 找不到(对方的自建卡、本机还没读到官方卡、旧客户端没带 id)→ 用对方带来的名字。
///
/// [cards] 可以直接传「全部可用卡」(官方 + 自建):只认官方卡,
/// 自建卡的名字是用户写的,不翻译。
String? localizedOfficialCardName({
  required Iterable<ActionTemplateCard> cards,
  required String? templateId,
  required String? nameFromSender,
}) {
  if (templateId == null || templateId.isEmpty) {
    return nameFromSender;
  }
  for (final card in cards) {
    if (card.id == templateId && card.source == ActionSource.official) {
      return card.name;
    }
  }
  return nameFromSender;
}

String? _readName(Object? value) {
  if (value is String && value.trim().isNotEmpty) {
    return value.trim();
  }
  return null;
}
