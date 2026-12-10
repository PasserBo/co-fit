import 'dart:async';

import 'package:cofit/features/auth/provider/auth_state_provider.dart';
import 'package:cofit/features/block/provider/block_providers.dart';
import 'package:cofit/features/inbox/domain/entity/inbox_item.dart';
import 'package:cofit/features/inbox/domain/inbox_repository.dart';
import 'package:cofit/features/inbox/domain/inbox_rules.dart';
import 'package:cofit/features/inbox/provider/inbox_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 10, 12);

InboxItem _item(
  String from, {
  String type = InboxItemTypes.cheer,
  String session = 's1',
  Duration age = const Duration(minutes: 5),
  bool pending = false,
}) => InboxItem(
  id: InboxItem.idOf(type: type, fromUid: from, sessionId: session),
  type: type,
  fromUid: from,
  roomId: 'r1',
  sessionId: session,
  emoji: type == InboxItemTypes.cheer ? 'clap' : null,
  createdAt: pending ? null : _now.subtract(age),
);

class _Repo implements InboxRepository {
  final controller = StreamController<List<InboxItem>>.broadcast();
  final deleted = <String>[];
  Object? throwOnDelete;

  @override
  Stream<List<InboxItem>> watch({required String userId}) => controller.stream;

  @override
  Future<void> send({required String toUid, required InboxItem item}) async {}

  @override
  Future<void> delete({
    required String userId,
    required Iterable<String> itemIds,
  }) async {
    if (throwOnDelete != null) {
      throw throwOnDelete!;
    }
    deleted.addAll(itemIds);
  }
}

void main() {
  group('InboxItem', () {
    test('文档 id = 种类_谁_哪张卡', () {
      expect(
        InboxItem.idOf(type: 'cheer', fromUid: 'zhou', sessionId: 's1'),
        'cheer_zhou_s1',
      );
      final item = InboxItem.outgoing(
        type: InboxItemTypes.follow,
        fromUid: 'zhou',
        roomId: 'r1',
        sessionId: 's9',
        cardName: ' 深蹲 ',
      );
      expect(item.id, 'follow_zhou_s9');
      expect(item.toCreateMap(), {
        'type': 'follow',
        'fromUid': 'zhou',
        'roomId': 'r1',
        'sessionId': 's9',
        'cardName': '深蹲',
      });
    });

    test('可选的字段没有就不写', () {
      final map = InboxItem.outgoing(
        type: InboxItemTypes.cheer,
        fromUid: 'zhou',
        roomId: 'r1',
        sessionId: 's1',
        emoji: 'fire',
        cardName: '  ',
      ).toCreateMap();
      expect(map['emoji'], 'fire');
      expect(map.containsKey('cardName'), isFalse);
      expect(map.containsKey('createdAt'), isFalse);
    });

    test('读回来', () {
      final item = InboxItem.fromMap('cheer_zhou_s1', {
        'type': 'cheer',
        'fromUid': 'zhou',
        'roomId': 'r1',
        'sessionId': 's1',
        'emoji': 'clap',
        'createdAt': _now,
      })!;
      expect(item.id, 'cheer_zhou_s1');
      expect(item.emoji, 'clap');
      expect(item.createdAt, _now);
    });

    test('不认识的种类、缺必需字段 → 不显示;服务端时间还没回来 → 没有时间', () {
      expect(InboxItem.fromMap('x', null), isNull);
      expect(
        InboxItem.fromMap('x', {'type': 'trophy', 'fromUid': 'z'}),
        isNull,
      );
      expect(InboxItem.fromMap('x', {'type': 'cheer'}), isNull);
      expect(
        InboxItem.fromMap('x', {
          'type': 'cheer',
          'fromUid': 'z',
          'createdAt': null,
        })!.createdAt,
        isNull,
      );
    });
  });

  group('partitionInbox', () {
    test('被我屏蔽的人的不显示;过期的归到要删的', () {
      final result = partitionInbox(
        items: [
          _item('zhou'),
          _item('chen'),
          _item('old', age: const Duration(days: 8)),
        ],
        blockedIds: {'chen'},
        now: _now,
      );
      expect([for (final i in result.visible) i.fromUid], ['zhou']);
      expect([for (final i in result.expired) i.fromUid], ['old']);
    });

    test('屏蔽名单还没读到:什么都不显示,过期的照样归到要删的', () {
      final result = partitionInbox(
        items: [
          _item('zhou'),
          _item('old', age: const Duration(days: 30)),
        ],
        blockedIds: null,
        now: _now,
      );
      expect(result.visible, isEmpty);
      expect(result.expired, hasLength(1));
    });

    test('正好 7 天还显示;本机刚写还没有时间的按刚刚算', () {
      final result = partitionInbox(
        items: [
          _item('edge', age: inboxMaxAge),
          _item('fresh', pending: true),
        ],
        blockedIds: const {},
        now: _now,
      );
      expect(result.visible, hasLength(2));
      expect(result.expired, isEmpty);
    });

    test('被屏蔽的人的过期记录也归到要删的', () {
      final result = partitionInbox(
        items: [_item('chen', age: const Duration(days: 9))],
        blockedIds: {'chen'},
        now: _now,
      );
      expect(result.expired, hasLength(1));
    });
  });

  group('provider', () {
    late _Repo repo;
    late ProviderContainer container;
    Set<String>? blocked;

    ProviderContainer build({String? userId = 'me'}) {
      final c = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue(userId),
          inboxRepositoryProvider.overrideWithValue(repo),
          inboxClockProvider.overrideWithValue(() => _now),
          blockedUserIdsProvider.overrideWith((ref) => blocked),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    Future<void> emit(List<InboxItem> items) async {
      repo.controller.add(items);
      await pumpEventQueue();
    }

    setUp(() {
      repo = _Repo();
      blocked = const {};
      container = build();
      // 保持订阅
      container.listen(awayInboxProvider, (_, _) {});
      container.listen(inboxControllerProvider, (_, _) {});
    });

    test('显示的 = 留给我的 − 屏蔽的 − 过期的', () async {
      blocked = {'chen'};
      container = build();
      container.listen(awayInboxProvider, (_, _) {});
      await emit([
        _item('zhou'),
        _item('chen'),
        _item('old', age: const Duration(days: 8)),
      ]);

      expect(
        [for (final i in container.read(awayInboxProvider)) i.fromUid],
        ['zhou'],
      );
    });

    test('读到过期的记录:顺手删掉', () async {
      await emit([_item('zhou'), _item('old', age: const Duration(days: 8))]);
      expect(repo.deleted, ['cheer_old_s1']);
    });

    test('知道了:删掉现在显示的全部,不动被屏蔽的人的', () async {
      blocked = {'chen'};
      container = build();
      container.listen(awayInboxProvider, (_, _) {});
      await emit([
        _item('zhou'),
        _item('wang', type: InboxItemTypes.follow, session: 's7'),
        _item('chen'),
      ]);

      await container.read(inboxControllerProvider.notifier).dismissAll();
      expect(repo.deleted, ['cheer_zhou_s1', 'follow_wang_s7']);
    });

    test('当场看到了:按 种类 / 谁 / 哪张卡 删掉那一条', () async {
      await container
          .read(inboxControllerProvider.notifier)
          .markSeen(type: 'cheer', fromUid: 'zhou', sessionId: 's3');
      expect(repo.deleted, ['cheer_zhou_s3']);
    });

    test('删不掉(离线 / 被拒):不抛', () async {
      repo.throwOnDelete = StateError('offline');
      await emit([_item('zhou')]);
      await container.read(inboxControllerProvider.notifier).dismissAll();
    });

    test('未登录:没有记录,也不删任何东西', () async {
      container = build(userId: null);
      container.listen(awayInboxProvider, (_, _) {});
      await pumpEventQueue();
      expect(container.read(awayInboxProvider), isEmpty);
      await container
          .read(inboxControllerProvider.notifier)
          .markSeen(type: 'cheer', fromUid: 'zhou', sessionId: 's3');
      expect(repo.deleted, isEmpty);
    });
  });
}
