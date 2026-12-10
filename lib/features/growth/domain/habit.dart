import '../../workout_stats/domain/entity/card_stat.dart';

/// 习惯动作从第几阶段起才有(总设计 §3.1:阶段 2「热身」解锁)。
const growthHabitFromStage = 2;

/// 习惯动作 = 做得最多的那张卡的动作(spec character-growth: 习惯动作)。
///
/// [stats]:每张卡做过几次;[motionIdByCard]:现在认识的卡 → 它的动作 id
/// (没有动作的卡不在里面,或值为 null)。次数一样时取最近做过的那张;
/// 再一样按卡的 id 排,保证结果稳定。阶段不够、没做过带动作的卡 → null。
String? habitMotionOf({
  required int stage,
  required Map<String, CardStat> stats,
  required Map<String, String?> motionIdByCard,
}) {
  if (stage < growthHabitFromStage) {
    return null;
  }
  CardStat? best;
  for (final stat in stats.values) {
    final motionId = motionIdByCard[stat.templateId];
    if (stat.total <= 0 || motionId == null || motionId.isEmpty) {
      continue;
    }
    if (best == null || _moreHabitual(stat, best)) {
      best = stat;
    }
  }
  return best == null ? null : motionIdByCard[best.templateId];
}

bool _moreHabitual(CardStat a, CardStat b) {
  if (a.total != b.total) {
    return a.total > b.total;
  }
  final aLast = a.lastAt?.millisecondsSinceEpoch ?? 0;
  final bLast = b.lastAt?.millisecondsSinceEpoch ?? 0;
  if (aLast != bLast) {
    return aLast > bLast;
  }
  return a.templateId.compareTo(b.templateId) < 0;
}
