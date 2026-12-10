import 'entity/room_week.dart';

/// 房间的本周灯串(只读:由服务端在成员完成卡时更新)。
/// 实现在 data/firebase_room_week_repository.dart。
abstract class RoomWeekRepository {
  /// 房间最近 [limit] 周,从新到旧;一周都没有时发出空表。
  Stream<List<RoomWeek>> watchRecentWeeks({
    required String roomId,
    required int limit,
  });
}
