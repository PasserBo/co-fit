import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../daily_goal/provider/daily_goal_providers.dart';
import '../../workout_stats/provider/workout_stats_providers.dart';
import '../domain/streak_status.dart';

/// 连胜此刻该显示什么;还没有汇总(从没完成过卡,或更新后还没出过牌)为 null。
/// 跟着「今天是哪一天」变:过了零点、过了周末不用重新读数据也会更新。
final streakStatusProvider = Provider<StreakStatus?>((ref) {
  return streakStatusOf(
    ref.watch(workoutSummaryProvider).value,
    ref.watch(currentDayProvider),
  );
});
