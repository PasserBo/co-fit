import '../../action/domain/entity/action_type.dart';

/// 做得太少时不给派别(几张卡说明不了偏好)。
const factionMinCards = 5;

/// 某一类占到这个比例以上、而且是最多的,才算这一类的派别;否则是均衡。
const factionDominantShare = 0.4;

/// 派别:用户偏好哪一类运动(spec character-growth: 派别)。只描述,不评判。
sealed class Faction {
  const Faction();
}

/// 明显偏向某一类。
class TypeFaction extends Faction {
  const TypeFaction(this.type);
  final ActionType type;

  @override
  bool operator ==(Object other) => other is TypeFaction && other.type == type;

  @override
  int get hashCode => type.hashCode;
}

/// 各类都做。
class BalancedFaction extends Faction {
  const BalancedFaction();

  @override
  bool operator ==(Object other) => other is BalancedFaction;

  @override
  int get hashCode => 0;
}

/// [typeCounts]:类型原文(运动记录里的 actionKey)→ 完成的张数。
/// 累计不到 [factionMinCards] 张 → null。
Faction? factionOf(Map<String, int> typeCounts) {
  final byType = <ActionType, int>{};
  var total = 0;
  for (final entry in typeCounts.entries) {
    if (entry.value <= 0) {
      continue;
    }
    final type = ActionType.fromRaw(entry.key);
    byType[type] = (byType[type] ?? 0) + entry.value;
    total += entry.value;
  }
  if (total < factionMinCards) {
    return null;
  }
  final top = topTypeOf(typeCounts)!;
  final second = byType.entries
      .where((e) => e.key != top)
      .fold<int>(0, (best, e) => e.value > best ? e.value : best);
  final topCount = byType[top]!;
  return topCount / total >= factionDominantShare && topCount > second
      ? TypeFaction(top)
      : const BalancedFaction();
}

/// 做得最多的类型(并列时按 [ActionType.values] 的顺序取靠前的);一张都没有 → null。
ActionType? topTypeOf(Map<String, int> typeCounts) {
  final byType = <ActionType, int>{};
  for (final entry in typeCounts.entries) {
    if (entry.value > 0) {
      final type = ActionType.fromRaw(entry.key);
      byType[type] = (byType[type] ?? 0) + entry.value;
    }
  }
  ActionType? top;
  for (final type in ActionType.values) {
    final count = byType[type] ?? 0;
    if (count > 0 && (top == null || count > byType[top]!)) {
      top = type;
    }
  }
  return top;
}
