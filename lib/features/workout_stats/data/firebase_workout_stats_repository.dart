import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entity/card_stat.dart';
import '../domain/entity/workout_month.dart';
import '../domain/entity/workout_summary.dart';
import '../domain/workout_stats_repository.dart';

/// 读 `users/{uid}/stats/*`。第一帧可能来自本地缓存:只用于显示,
/// 不据此做任何写入或清理(CLAUDE.md 的 snapshots() 约定)。
class FirebaseWorkoutStatsRepository implements WorkoutStatsRepository {
  FirebaseWorkoutStatsRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _stats(String userId) =>
      _firestore.collection('users').doc(userId).collection('stats');

  @override
  Stream<WorkoutSummary?> watchSummary({required String userId}) {
    return _stats(userId)
        .doc('summary')
        .snapshots()
        .map((snapshot) => WorkoutSummary.fromMap(snapshot.data()));
  }

  @override
  Stream<Map<String, CardStat>> watchCardStats({required String userId}) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('card_stats')
        .snapshots()
        .map(
          (snapshot) => {
            for (final doc in snapshot.docs)
              doc.id: ?CardStat.fromMap(doc.id, doc.data()),
          },
        );
  }

  @override
  Stream<WorkoutMonth> watchMonth({
    required String userId,
    required int year,
    required int month,
  }) {
    return _stats(userId)
        .doc('month_${WorkoutMonth.idOf(year, month)}')
        .snapshots()
        .map(
          (snapshot) =>
              WorkoutMonth.fromMap(snapshot.data(), year: year, month: month),
        );
  }
}
