import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/provider/auth_state_provider.dart';
import '../../block/provider/block_providers.dart';
import '../data/firebase_inbox_repository.dart';
import '../domain/entity/inbox_item.dart';
import '../domain/inbox_repository.dart';
import '../domain/inbox_rules.dart';

final inboxRepositoryProvider = Provider<InboxRepository>((ref) {
  return FirebaseInboxRepository();
});

/// 现在几点(测试里覆盖)。
final inboxClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});

/// 留给我的全部记录(没过滤);未登录为空。
final inboxItemsProvider = StreamProvider<List<InboxItem>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) {
    return Stream.value(const []);
  }
  return ref.watch(inboxRepositoryProvider).watch(userId: userId);
});

/// 「你不在时」该显示的记录:去掉被我屏蔽的人的、过期的。新的在前。
/// 读取中、读取失败、屏蔽名单还没读到时为空。
final awayInboxProvider = Provider<List<InboxItem>>((ref) {
  return partitionInbox(
    items: ref.watch(inboxItemsProvider).value ?? const [],
    blockedIds: ref.watch(blockedUserIdsProvider),
    now: ref.watch(inboxClockProvider)(),
  ).visible;
});

/// 对「你不在时」的操作:看过了就删;过期的顺手删。
class InboxController extends Notifier<void> {
  @override
  void build() {
    // 过期的记录不再显示,也不必留着:读到就删(失败无所谓,下次再删)。
    ref.listen<AsyncValue<List<InboxItem>>>(inboxItemsProvider, (_, next) {
      final items = next.value;
      if (items == null || items.isEmpty) {
        return;
      }
      final expired = partitionInbox(
        items: items,
        blockedIds: const {},
        now: ref.read(inboxClockProvider)(),
      ).expired;
      if (expired.isNotEmpty) {
        unawaited(_delete([for (final item in expired) item.id]));
      }
    }, fireImmediately: true);
  }

  /// 「知道了」:删掉现在显示的全部。
  Future<void> dismissAll() {
    return _delete([for (final item in ref.read(awayInboxProvider)) item.id]);
  }

  /// 当场看到了(表情冒出来了 / 看到了跟做的提示):这一条不必再出现。
  /// 记录可能还没写到、或根本没写成:删一个不存在的文档没有副作用。
  Future<void> markSeen({
    required String type,
    required String fromUid,
    required String sessionId,
  }) {
    return _delete([
      InboxItem.idOf(type: type, fromUid: fromUid, sessionId: sessionId),
    ]);
  }

  Future<void> _delete(List<String> ids) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null || ids.isEmpty) {
      return;
    }
    try {
      await ref
          .read(inboxRepositoryProvider)
          .delete(userId: userId, itemIds: ids);
    } catch (error) {
      debugPrint('inbox delete failed: $error');
    }
  }
}

final inboxControllerProvider = NotifierProvider<InboxController, void>(
  InboxController.new,
);
