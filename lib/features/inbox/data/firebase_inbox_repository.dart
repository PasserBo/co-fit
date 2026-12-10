import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entity/inbox_item.dart';
import '../domain/inbox_repository.dart';

class FirebaseInboxRepository implements InboxRepository {
  FirebaseInboxRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// 一次最多读多少条(「你不在时」只列最近几条,多了也只是「还有 N 条」)。
  static const _limit = 50;

  CollectionReference<Map<String, dynamic>> _inbox(String userId) =>
      _firestore.collection('users').doc(userId).collection('inbox');

  @override
  Stream<List<InboxItem>> watch({required String userId}) {
    return _inbox(userId)
        .orderBy('createdAt', descending: true)
        .limit(_limit)
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              ?InboxItem.fromMap(doc.id, doc.data()),
          ],
        );
  }

  @override
  Future<void> send({required String toUid, required InboxItem item}) {
    return _inbox(toUid).doc(item.id).set({
      ...item.toCreateMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> delete({
    required String userId,
    required Iterable<String> itemIds,
  }) async {
    final ids = itemIds.toSet();
    if (ids.isEmpty) {
      return;
    }
    final batch = _firestore.batch();
    for (final id in ids) {
      batch.delete(_inbox(userId).doc(id));
    }
    await batch.commit();
  }
}
