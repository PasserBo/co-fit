import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/provider/auth_state_provider.dart';
import '../data/firebase_workout_stats_repository.dart';
import '../domain/entity/workout_month.dart';
import '../domain/entity/workout_summary.dart';
import '../domain/workout_stats_repository.dart';

final workoutStatsRepositoryProvider = Provider<WorkoutStatsRepository>((ref) {
  return FirebaseWorkoutStatsRepository();
});

/// 个人运动汇总;未登录或还没有汇总时为 null。
/// 完成一张卡后服务端几秒内更新,这里自动收到新值。
final workoutSummaryProvider = StreamProvider<WorkoutSummary?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) {
    return Stream.value(null);
  }
  return ref.watch(workoutStatsRepositoryProvider).watchSummary(userId: userId);
});

/// 某个月每天完成的卡数(运动日历翻到哪个月读哪个月)。
final workoutMonthProvider = StreamProvider.autoDispose
    .family<WorkoutMonth, ({int year, int month})>((ref, key) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) {
        return Stream.value(WorkoutMonth(year: key.year, month: key.month));
      }
      return ref
          .watch(workoutStatsRepositoryProvider)
          .watchMonth(userId: userId, year: key.year, month: key.month);
    });
