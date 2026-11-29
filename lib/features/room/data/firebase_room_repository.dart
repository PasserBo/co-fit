import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entity/room_info_entity.dart';

class FirebaseRoomRepository {
  FirebaseRoomRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<RoomInfoEntity> createRoom({required RoomInfoEntity room}) async {
    await _firestore
        .collection('rooms')
        .doc(room.roomId)
        .set(_toCreateMap(room));
    return room;
  }

  Future<RoomInfoEntity> createRoomWithMembership({
    required RoomInfoEntity room,
  }) async {
    final trimmedRoomId = room.roomId.trim();
    final trimmedOwnerId = room.ownerId.trim();
    if (trimmedRoomId.isEmpty || trimmedOwnerId.isEmpty) {
      throw ArgumentError('roomId and ownerId must not be empty.');
    }

    final roomRef = _firestore.collection('rooms').doc(trimmedRoomId);
    final membershipRef = _firestore
        .collection('users')
        .doc(trimmedOwnerId)
        .collection('memberships')
        .doc(trimmedRoomId);

    final batch = _firestore.batch();
    batch.set(roomRef, {
      ..._toCreateMap(room),
      'members': {
        trimmedOwnerId: {
          'userId': trimmedOwnerId,
          'role': 'owner',
          'joinedAt': FieldValue.serverTimestamp(),
        },
      },
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(membershipRef, {
      'roomId': trimmedRoomId,
      'userId': trimmedOwnerId,
      'role': 'owner',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    return room;
  }

  Future<List<String>> fetchJoinedRoomIds({required String userId}) async {
    final membershipsSnapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('memberships')
        .get();

    final roomIds = membershipsSnapshot.docs
        .map((doc) => doc.id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList(growable: false);

    return roomIds;
  }

  /// 按 id 读取房间信息;不存在的房间返回 null(成员可能持有已删除房间的 membership)。
  /// [serverOnly] 为 true 时只认服务端(离线直接抛错),用于「是否被移出 /
  /// 已解散」这类不能靠缓存判断的场合。
  Future<RoomInfoEntity?> fetchRoomInfo({
    required String roomId,
    bool serverOnly = false,
  }) async {
    final trimmed = roomId.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final snapshot = await _firestore
        .collection('rooms')
        .doc(trimmed)
        .get(serverOnly ? const GetOptions(source: Source.server) : null);
    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      return null;
    }
    return RoomInfoEntity.fromMap({...data, 'roomId': trimmed});
  }

  /// 取公开房间(冷启动期一次取回,排序与搜索在客户端做;只用 visibility 单字段
  /// 等值过滤,走自动单字段索引,不需要复合索引)。
  ///
  /// 优先读服务端;失败(离线)时退回本地缓存,缓存也为空才抛出原错误,
  /// 以便 UI 区分「确实没有公开房间」与「加载失败」。
  Future<List<RoomInfoEntity>> fetchPublicRooms({required int limit}) async {
    final query = _firestore
        .collection('rooms')
        .where('visibility', isEqualTo: RoomVisibility.public)
        .limit(limit);
    QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await query.get(const GetOptions(source: Source.server));
    } catch (_) {
      final cached = await query.get(const GetOptions(source: Source.cache));
      if (cached.docs.isEmpty) {
        rethrow;
      }
      snapshot = cached;
    }
    return [
      for (final doc in snapshot.docs)
        RoomInfoEntity.fromMap({
          ...doc.data(),
          'roomId': doc.id,
        }).copyWith(fromCache: snapshot.metadata.isFromCache),
    ];
  }

  /// 实时订阅房间文档:成员被移出 / 房间被解散 / 改名都即时下发
  /// (rules 对登录用户放开 read,被移出者仍能收到最后一次变更)。
  /// 房间不存在或被删除时流出 null(**仅服务端确认**的快照会流出 null)。
  ///
  /// Firestore 的 snapshots() 第一帧常来自本地缓存:
  /// - 缓存里有旧文档 → 照常流出,但 `fromCache = true`(只做展示);
  /// - 缓存里没有该文档 → 跳过,等服务端帧,否则会被误读成「已解散」。
  Stream<RoomInfoEntity?> watchRoomInfo({required String roomId}) {
    final trimmed = roomId.trim();
    if (trimmed.isEmpty) {
      return Stream.value(null);
    }
    return _firestore
        .collection('rooms')
        .doc(trimmed)
        .snapshots(includeMetadataChanges: true)
        .where((snapshot) => !snapshot.metadata.isFromCache || snapshot.exists)
        .map((snapshot) {
          final data = snapshot.data();
          if (!snapshot.exists || data == null) {
            return null;
          }
          return RoomInfoEntity.fromMap({
            ...data,
            'roomId': trimmed,
          }).copyWith(fromCache: snapshot.metadata.isFromCache);
        });
  }

  Future<void> joinRoom({
    required String roomId,
    required String userId,
  }) async {
    final trimmedRoomId = roomId.trim();
    final trimmedUserId = userId.trim();
    if (trimmedRoomId.isEmpty || trimmedUserId.isEmpty) {
      throw ArgumentError('roomId and userId must not be empty.');
    }

    final roomRef = _firestore.collection('rooms').doc(trimmedRoomId);
    final membershipRef = _firestore
        .collection('users')
        .doc(trimmedUserId)
        .collection('memberships')
        .doc(trimmedRoomId);

    await _firestore.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomRef);
      if (!roomSnapshot.exists) {
        throw StateError('Room does not exist: $trimmedRoomId');
      }

      final roomData = roomSnapshot.data();
      if (roomData == null) {
        throw StateError('Room data is missing: $trimmedRoomId');
      }

      final roomOwnerId = (roomData['ownerId'] ?? '').toString().trim();
      final membershipSnapshot = await transaction.get(membershipRef);

      if (roomOwnerId == trimmedUserId) {
        // Owner membership is created during room creation. Joining again is a no-op.
        return;
      }

      transaction.update(roomRef, {
        'members.$trimmedUserId': {
          'userId': trimmedUserId,
          'role': 'member',
          'joinedAt': FieldValue.serverTimestamp(),
        },
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!membershipSnapshot.exists) {
        transaction.set(membershipRef, {
          'roomId': trimmedRoomId,
          'userId': trimmedUserId,
          'role': 'member',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return;
      }

      final membershipData = membershipSnapshot.data();
      if (membershipData == null) {
        throw StateError('Membership data is missing for room: $trimmedRoomId');
      }

      final existingRole = (membershipData['role'] ?? '').toString().trim();
      if (existingRole != 'member') {
        throw StateError(
          'Membership role mismatch. Expected member, got: $existingRole',
        );
      }

      transaction.update(membershipRef, {
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// 退出房间:移除 rooms.members 里自己的条目 + 删除自己的 membership。
  /// 房主不允许退出(防房间失主,rules 同步禁止);
  /// 房间已被删除时仍清理残留 membership。
  Future<void> leaveRoom({
    required String roomId,
    required String userId,
  }) async {
    final trimmedRoomId = roomId.trim();
    final trimmedUserId = userId.trim();
    if (trimmedRoomId.isEmpty || trimmedUserId.isEmpty) {
      throw ArgumentError('roomId and userId must not be empty.');
    }

    final roomRef = _firestore.collection('rooms').doc(trimmedRoomId);
    final membershipRef = _firestore
        .collection('users')
        .doc(trimmedUserId)
        .collection('memberships')
        .doc(trimmedRoomId);

    await _firestore.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomRef);
      if (roomSnapshot.exists) {
        final roomData = roomSnapshot.data() ?? const <String, dynamic>{};
        final ownerId = (roomData['ownerId'] ?? '').toString().trim();
        if (ownerId == trimmedUserId) {
          throw StateError('Room owner cannot leave the room: $trimmedRoomId');
        }
        // 已被房主移出时 members 里没有自己,rules 第三分支会拒绝该 update,
        // 此时只清理残留 membership。
        final members = roomData['members'];
        final stillMember =
            members is Map && members.containsKey(trimmedUserId);
        if (stillMember) {
          transaction.update(roomRef, {
            'members.$trimmedUserId': FieldValue.delete(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }
      transaction.delete(membershipRef);
    });
  }

  /// 房主移出成员:删除 rooms.members 里该成员的条目(rules owner 编辑分支)。
  /// 被移出者的 membership 无法由房主删除(rules 限本人),
  /// 靠被移出者侧懒清理:fetchRoomInfo 的 memberIds 不含自己 → leaveRoom。
  Future<void> removeMember({
    required String roomId,
    required String ownerId,
    required String memberUserId,
  }) async {
    final trimmedRoomId = roomId.trim();
    final trimmedOwnerId = ownerId.trim();
    final trimmedMemberId = memberUserId.trim();
    if (trimmedRoomId.isEmpty ||
        trimmedOwnerId.isEmpty ||
        trimmedMemberId.isEmpty) {
      throw ArgumentError(
        'roomId, ownerId and memberUserId must not be empty.',
      );
    }
    if (trimmedMemberId == trimmedOwnerId) {
      throw StateError('Room owner cannot be removed: $trimmedRoomId');
    }
    await _firestore.collection('rooms').doc(trimmedRoomId).update({
      'members.$trimmedMemberId': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// 房主更新房间信息(name/description/visibility;rules owner 全量编辑分支)。
  Future<void> updateRoomInfo({
    required String roomId,
    required String name,
    required String description,
    required String visibility,
  }) async {
    final trimmedRoomId = roomId.trim();
    if (trimmedRoomId.isEmpty) {
      throw ArgumentError('roomId must not be empty.');
    }
    await _firestore.collection('rooms').doc(trimmedRoomId).update({
      'name': name,
      'description': description,
      'visibility': visibility,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// 房主解散房间:删除 rooms/{id} + 自己的 membership。
  /// 其他成员的 membership 无法由房主删除(rules 限本人),
  /// 靠成员侧懒清理:fetchRoomInfo 返回 null / leaveRoom 容忍房间不存在。
  Future<void> dissolveRoom({
    required String roomId,
    required String ownerId,
  }) async {
    final trimmedRoomId = roomId.trim();
    final trimmedOwnerId = ownerId.trim();
    if (trimmedRoomId.isEmpty || trimmedOwnerId.isEmpty) {
      throw ArgumentError('roomId and ownerId must not be empty.');
    }

    final roomRef = _firestore.collection('rooms').doc(trimmedRoomId);
    final membershipRef = _firestore
        .collection('users')
        .doc(trimmedOwnerId)
        .collection('memberships')
        .doc(trimmedRoomId);

    final batch = _firestore.batch();
    batch.delete(roomRef);
    batch.delete(membershipRef);
    await batch.commit();
  }

  Map<String, dynamic> _toCreateMap(RoomInfoEntity room) {
    return {
      ...room.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
