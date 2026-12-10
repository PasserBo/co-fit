import 'entity/inbox_item.dart';

/// 朋友留给我的小事(`users/{uid}/inbox`)。
/// 实现在 data/firebase_inbox_repository.dart。
abstract class InboxRepository {
  /// 留给我的记录,新的在前。
  Stream<List<InboxItem>> watch({required String userId});

  /// 给 [toUid] 留一条。同一张卡已经留过(记录已存在)时服务端会拒绝,抛出。
  Future<void> send({required String toUid, required InboxItem item});

  /// 删掉自己名下的记录(看过了 / 过期了)。
  Future<void> delete({
    required String userId,
    required Iterable<String> itemIds,
  });
}
