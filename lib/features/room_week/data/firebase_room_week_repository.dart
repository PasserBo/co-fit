import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entity/room_week.dart';
import '../domain/room_week_repository.dart';

/// 读 `rooms/{roomId}/weeks`。第一帧可能来自本地缓存:只用于显示。
class FirebaseRoomWeekRepository implements RoomWeekRepository {
  FirebaseRoomWeekRepository({FirebaseFirestore Function()? firestore})
    : _firestore = firestore ?? (() => FirebaseFirestore.instance);

  /// 用到时才取:没初始化 Firebase 的测试里构造它不会出错。
  final FirebaseFirestore Function() _firestore;

  @override
  Stream<List<RoomWeek>> watchRecentWeeks({
    required String roomId,
    required int limit,
  }) {
    return _firestore()
        .collection('rooms')
        .doc(roomId)
        .collection('weeks')
        .orderBy('weekStart', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs) ?RoomWeek.fromMap(doc.data()),
          ],
        );
  }
}
