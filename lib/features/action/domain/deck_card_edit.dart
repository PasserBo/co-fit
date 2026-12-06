// 改一副牌组里的卡的规则(卡片详情的勾选、组牌页的点加点掉)。

/// 牌组里有这张卡 → 拿掉所有这张;没有 → 加到最后。
List<String> cardIdsWithToggled(List<String> cardIds, String cardId) {
  return cardIds.contains(cardId)
      ? cardIdsWithout(cardIds, cardId)
      : [...cardIds, cardId];
}

/// 拿掉牌组里所有的这张卡。
List<String> cardIdsWithout(List<String> cardIds, String cardId) {
  return [
    for (final id in cardIds)
      if (id != cardId) id,
  ];
}

/// 把 [oldIndex] 的卡移到 [newIndex](拖动排序;[newIndex] 是放下后的位置)。
List<String> cardIdsMoved(List<String> cardIds, int oldIndex, int newIndex) {
  final next = [...cardIds];
  final moved = next.removeAt(oldIndex);
  next.insert(newIndex.clamp(0, next.length), moved);
  return next;
}
