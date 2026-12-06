/// 「当前手牌是哪副牌组」的引用(存在用户资料的 `activeDeckId` 里)。
///
/// - `official:<官方牌组 id>`:直接用官方牌组,不复制(redesign-deck-flows)。
/// - 其他:用户自己的牌组 id。
///
/// 自己的牌组 id 是 uuid 或 `deck_N`,不会以这个前缀开头。
const officialDeckRefPrefix = 'official:';

/// 指向官方牌组 [officialDeckId] 的引用。
String officialDeckRef(String officialDeckId) =>
    '$officialDeckRefPrefix$officialDeckId';

/// [ref] 指向官方牌组时返回官方牌组 id,否则 null。
String? officialDeckIdOfRef(String? ref) {
  if (ref == null || !ref.startsWith(officialDeckRefPrefix)) {
    return null;
  }
  final id = ref.substring(officialDeckRefPrefix.length);
  return id.isEmpty ? null : id;
}
