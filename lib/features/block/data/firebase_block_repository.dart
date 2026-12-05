import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/block_repository.dart';
import '../domain/entity/blocked_user.dart';

/// 屏蔽名单:`users/{uid}/blocks/{blockedUid}`,文档 id = 被屏蔽者的 uid。
/// rules:仅本人读、建、删,不可改;`createdAt` 必须是服务端时间。
class FirebaseBlockRepository implements BlockRepository {
  FirebaseBlockRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _ref(String userId) =>
      _firestore.collection('users').doc(userId).collection('blocks');

  @override
  Stream<List<BlockedUser>> watchBlocked({required String userId}) {
    // 缓存帧与本地未确认的写入都照常推送:屏蔽只是隐藏,离线也要立刻生效。
    return _ref(userId).snapshots().map((snapshot) {
      return [
        for (final doc in snapshot.docs)
          BlockedUser(
            userId: doc.id,
            createdAt: switch (doc.data()['createdAt']) {
              final Timestamp at => at.toDate(),
              _ => null,
            },
            roomId: switch (doc.data()['roomId']) {
              final String roomId when roomId.trim().isNotEmpty => roomId,
              _ => null,
            },
          ),
      ];
    });
  }

  @override
  Future<void> block({
    required String userId,
    required String blockedUserId,
    String? roomId,
  }) {
    // rules 不允许 update:已在名单里时 set 会被拒,所以只在不存在时建。
    // 用事务会在离线时直接失败,这里改用「先看本地快照」:名单已由
    // watchBlocked 订阅着,本地缓存里一定有最新状态。
    final doc = _ref(userId).doc(blockedUserId);
    return doc
        .get(const GetOptions(source: Source.cache))
        .then(
          (snapshot) =>
              snapshot.exists ? null : _create(doc, blockedUserId, roomId),
          onError: (Object _) => _create(doc, blockedUserId, roomId),
        );
  }

  Future<void> _create(
    DocumentReference<Map<String, dynamic>> doc,
    String blockedUserId,
    String? roomId,
  ) {
    final trimmedRoomId = roomId?.trim();
    return doc.set({
      'blockedUid': blockedUserId,
      'createdAt': FieldValue.serverTimestamp(),
      if (trimmedRoomId != null && trimmedRoomId.isNotEmpty)
        'roomId': trimmedRoomId,
    });
  }

  @override
  Future<void> unblock({
    required String userId,
    required String blockedUserId,
  }) {
    return _ref(userId).doc(blockedUserId).delete();
  }
}
