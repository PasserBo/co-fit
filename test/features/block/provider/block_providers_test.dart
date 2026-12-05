import 'package:cofit/features/block/data/in_memory_block_repository.dart';
import 'package:cofit/features/block/provider/block_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemoryBlockRepository repository;
  String? userId;

  ProviderContainer container() {
    final container = ProviderContainer(
      overrides: [
        blockRepositoryProvider.overrideWithValue(repository),
        blockUserIdProvider.overrideWith((ref) => userId),
      ],
    );
    addTearDown(container.dispose);
    // 保持订阅,像界面那样一直看着
    container.listen(blockedUserIdsProvider, (_, _) {});
    return container;
  }

  setUp(() {
    repository = InMemoryBlockRepository();
    userId = 'zhou';
  });

  test('第一帧之前是 null(调用方据此先不显示别人)', () {
    expect(container().read(blockedUserIdsProvider), isNull);
  });

  test('读到之后是名单里的人;屏蔽与解除立刻反映', () async {
    await repository.block(userId: 'zhou', blockedUserId: 'lin');
    final c = container();
    await c.read(blockedUsersProvider.future);
    expect(c.read(blockedUserIdsProvider), {'lin'});

    await repository.block(userId: 'zhou', blockedUserId: 'chen');
    await Future<void>.delayed(Duration.zero);
    expect(c.read(blockedUserIdsProvider), {'lin', 'chen'});

    await repository.unblock(userId: 'zhou', blockedUserId: 'lin');
    await Future<void>.delayed(Duration.zero);
    expect(c.read(blockedUserIdsProvider), {'chen'});
  });

  test('离线屏蔽(服务端未确认)也立刻反映', () async {
    final c = container();
    await c.read(blockedUsersProvider.future);
    repository.hangWrites = true;
    repository.block(userId: 'zhou', blockedUserId: 'lin').ignore();
    await Future<void>.delayed(Duration.zero);
    expect(c.read(blockedUserIdsProvider), {'lin'});
  });

  test('未登录是空名单', () async {
    userId = null;
    final c = container();
    await c.read(blockedUsersProvider.future);
    expect(c.read(blockedUserIdsProvider), isEmpty);
  });

  test('名单属于各自的账号', () async {
    await repository.block(userId: 'zhou', blockedUserId: 'lin');
    userId = 'wang';
    final c = container();
    await c.read(blockedUsersProvider.future);
    expect(c.read(blockedUserIdsProvider), isEmpty);
  });

  test('读取出错按空名单处理(房间不能一直空着)', () async {
    repository.failReads = true;
    final c = ProviderContainer(
      overrides: [
        blockRepositoryProvider.overrideWithValue(repository),
        blockUserIdProvider.overrideWith((ref) => userId),
      ],
      retry: (_, _) => null,
    );
    addTearDown(c.dispose);
    c.listen(blockedUserIdsProvider, (_, _) {});
    await expectLater(c.read(blockedUsersProvider.future), throwsStateError);
    expect(c.read(blockedUserIdsProvider), isEmpty);
  });
}
