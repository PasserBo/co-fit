import 'package:cofit/features/block/domain/block_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('withoutBlocked', () {
    test('名单为空时原样返回', () {
      final items = ['a', 'b'];
      expect(
        identical(withoutBlocked(items, const {}, (id) => id), items),
        isTrue,
      );
    });

    test('去掉名单里的人,顺序不变', () {
      expect(withoutBlocked(['a', 'b', 'c', 'd'], {'b', 'd'}, (id) => id), [
        'a',
        'c',
      ]);
    });

    test('同一个人有多项(多端在线)时全部去掉', () {
      final members = [
        (clientId: 'phone', userId: 'lin'),
        (clientId: 'pad', userId: 'lin'),
        (clientId: 'phone2', userId: 'zhou'),
      ];
      expect(
        withoutBlocked(members, {
          'lin',
        }, (m) => m.userId).map((m) => m.clientId),
        ['phone2'],
      );
    });

    test('按房主过滤房间', () {
      final rooms = [
        (roomId: 'r1', ownerId: 'chen'),
        (roomId: 'r2', ownerId: 'lin'),
      ];
      expect(
        withoutBlocked(rooms, {'chen'}, (r) => r.ownerId).map((r) => r.roomId),
        ['r2'],
      );
    });
  });

  group('splitBlocked', () {
    test('拆成看得到的与已屏蔽的,各自保持顺序', () {
      final split = splitBlocked(['owner', 'a', 'b', 'c'], {'a', 'c'});
      expect(split.visible, ['owner', 'b']);
      expect(split.blocked, ['a', 'c']);
    });

    test('名单为空时全部看得到', () {
      final split = splitBlocked(['a', 'b'], const {});
      expect(split.visible, ['a', 'b']);
      expect(split.blocked, isEmpty);
    });

    test('自己永远看得到', () {
      final split = splitBlocked(['me', 'a'], {'me', 'a'}, selfUserId: 'me');
      expect(split.visible, ['me']);
      expect(split.blocked, ['a']);
    });
  });

  group('visibleToViewer', () {
    test('名单还没读到(null)时只留自己', () {
      expect(
        visibleToViewer(['me', 'a', 'b'], null, (id) => id, selfUserId: 'me'),
        ['me'],
      );
    });

    test('名单读到之后去掉被屏蔽的人', () {
      expect(
        visibleToViewer(['me', 'a', 'b'], {'a'}, (id) => id, selfUserId: 'me'),
        ['me', 'b'],
      );
    });

    test('空名单:全部看得到', () {
      expect(
        visibleToViewer(['me', 'a'], const {}, (id) => id, selfUserId: 'me'),
        ['me', 'a'],
      );
    });
  });
}
