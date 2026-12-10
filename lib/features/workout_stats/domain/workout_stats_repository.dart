import 'entity/card_stat.dart';
import 'entity/workout_month.dart';
import 'entity/workout_summary.dart';

/// 个人运动汇总(只读:由服务端在每条运动记录写入时更新)。
/// 实现在 data/firebase_workout_stats_repository.dart。
abstract class WorkoutStatsRepository {
  /// 汇总;还没有(从没完成过卡,或更新后还没出过牌)时发出 null。
  Stream<WorkoutSummary?> watchSummary({required String userId});

  /// 每张卡做过几次:卡 id → 次数。一张都没做过时发出空表。
  Stream<Map<String, CardStat>> watchCardStats({required String userId});

  /// 某个月每天完成的卡数;那个月没有记录时发出空的月份。
  Stream<WorkoutMonth> watchMonth({
    required String userId,
    required int year,
    required int month,
  });
}
