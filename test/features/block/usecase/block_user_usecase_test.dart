import 'dart:async';

import 'package:cofit/features/block/data/in_memory_block_repository.dart';
import 'package:cofit/features/block/usecase/block_user_usecase.dart';
import 'package:cofit/features/block/usecase/unblock_user_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemoryBlockRepository repository;
  late List<Map<String, String>> reports;
  late List<Map<String, String>> removals;
  var failReport = false;
  var failRemoval = false;

  BlockUserUsecase usecase({Duration ackTimeout = const Duration(seconds: 3)}) {
    return BlockUserUsecase(
      repository,
      ackTimeout: ackTimeout,
      submitReport:
          ({
            required reporterId,
            required roomId,
            required targetUserId,
            required reason,
          }) async {
            if (failReport) {
              throw StateError('report failed');
            }
            reports.add({
              'reporterId': reporterId,
              'roomId': roomId,
              'targetUserId': targetUserId,
              'reason': reason,
            });
          },
      removeMember:
          ({required roomId, required ownerId, required memberUserId}) async {
            if (failRemoval) {
              throw StateError('removal failed');
            }
            removals.add({
              'roomId': roomId,
              'ownerId': ownerId,
              'memberUserId': memberUserId,
            });
          },
    );
  }

  List<String> blockedOf(String userId) => [
    for (final user in repository.of(userId)) user.userId,
  ];

  setUp(() {
    repository = InMemoryBlockRepository();
    reports = [];
    removals = [];
    failReport = false;
    failRemoval = false;
  });

  test('只屏蔽:进名单,不举报、不移出', () async {
    final failed = await usecase().execute(
      userId: 'zhou',
      blockedUserId: 'lin',
      roomId: 'r1',
    );
    expect(failed, isEmpty);
    expect(blockedOf('zhou'), ['lin']);
    expect(repository.of('zhou').single.roomId, 'r1');
    expect(reports, isEmpty);
    expect(removals, isEmpty);
  });

  test('同时举报:没写说明时原因只有标记', () async {
    await usecase().execute(
      userId: 'zhou',
      blockedUserId: 'lin',
      roomId: 'r1',
      alsoReport: true,
    );
    expect(reports.single, {
      'reporterId': 'zhou',
      'roomId': 'r1',
      'targetUserId': 'lin',
      'reason': '[block]',
    });
  });

  test('同时举报:写了说明就拼在标记后面', () async {
    await usecase().execute(
      userId: 'zhou',
      blockedUserId: 'lin',
      roomId: 'r1',
      alsoReport: true,
      reportNote: '  昵称不当  ',
    );
    expect(reports.single['reason'], '[block] 昵称不当');
  });

  test('同时移出:以屏蔽者为房主移出对方', () async {
    final failed = await usecase().execute(
      userId: 'chen',
      blockedUserId: 'lin',
      roomId: 'r1',
      alsoRemoveFromRoom: true,
    );
    expect(failed, isEmpty);
    expect(removals.single, {
      'roomId': 'r1',
      'ownerId': 'chen',
      'memberUserId': 'lin',
    });
  });

  test('举报失败:屏蔽保留,返回哪一步没成,移出照做', () async {
    failReport = true;
    final failed = await usecase().execute(
      userId: 'chen',
      blockedUserId: 'lin',
      roomId: 'r1',
      alsoReport: true,
      alsoRemoveFromRoom: true,
    );
    expect(failed, {BlockFollowUp.report});
    expect(blockedOf('chen'), ['lin']);
    expect(removals, hasLength(1));
  });

  test('移出失败:屏蔽保留', () async {
    failRemoval = true;
    final failed = await usecase().execute(
      userId: 'chen',
      blockedUserId: 'lin',
      roomId: 'r1',
      alsoRemoveFromRoom: true,
    );
    expect(failed, {BlockFollowUp.removal});
    expect(blockedOf('chen'), ['lin']);
  });

  test('没有房间上下文时举报与移出都算没成,屏蔽照常', () async {
    final failed = await usecase().execute(
      userId: 'zhou',
      blockedUserId: 'lin',
      alsoReport: true,
      alsoRemoveFromRoom: true,
    );
    expect(failed, {BlockFollowUp.report, BlockFollowUp.removal});
    expect(blockedOf('zhou'), ['lin']);
    expect(reports, isEmpty);
    expect(removals, isEmpty);
  });

  test('屏蔽失败:整体失败,后续步骤不做', () async {
    repository.failWrites = true;
    await expectLater(
      usecase().execute(
        userId: 'zhou',
        blockedUserId: 'lin',
        roomId: 'r1',
        alsoReport: true,
        alsoRemoveFromRoom: true,
      ),
      throwsStateError,
    );
    expect(reports, isEmpty);
    expect(removals, isEmpty);
  });

  test('不能屏蔽自己,也不接受空的标识', () {
    expect(
      () => usecase().execute(userId: 'zhou', blockedUserId: ' zhou '),
      throwsArgumentError,
    );
    expect(
      () => usecase().execute(userId: 'zhou', blockedUserId: '  '),
      throwsArgumentError,
    );
    expect(blockedOf('zhou'), isEmpty);
  });

  test('重复屏蔽同一个人不出错,名单里只有一行', () async {
    await usecase().execute(userId: 'zhou', blockedUserId: 'lin');
    await usecase().execute(userId: 'zhou', blockedUserId: 'lin');
    expect(blockedOf('zhou'), ['lin']);
  });

  test('离线(服务端迟迟不确认):本地已生效,到时限就返回成功', () async {
    repository.hangWrites = true;
    final failed = await usecase(
      ackTimeout: const Duration(milliseconds: 20),
    ).execute(userId: 'zhou', blockedUserId: 'lin');
    expect(failed, isEmpty);
    expect(blockedOf('zhou'), ['lin']);
  });

  test('settleWrite:时限之后才到的错误不会冒出来', () async {
    final late = Completer<void>();
    await settleWrite(late.future, const Duration(milliseconds: 10));
    late.completeError(StateError('too late'));
    await Future<void>.delayed(const Duration(milliseconds: 10));
  });

  group('解除屏蔽', () {
    test('从名单里移除', () async {
      await usecase().execute(userId: 'zhou', blockedUserId: 'lin');
      await UnblockUserUsecase(
        repository,
      ).execute(userId: 'zhou', blockedUserId: 'lin');
      expect(blockedOf('zhou'), isEmpty);
    });

    test('解除后可以再次屏蔽', () async {
      await usecase().execute(userId: 'zhou', blockedUserId: 'lin');
      await UnblockUserUsecase(
        repository,
      ).execute(userId: 'zhou', blockedUserId: 'lin');
      await usecase().execute(userId: 'zhou', blockedUserId: 'lin');
      expect(blockedOf('zhou'), ['lin']);
    });

    test('写失败时抛出', () async {
      repository.failWrites = true;
      await expectLater(
        UnblockUserUsecase(
          repository,
        ).execute(userId: 'zhou', blockedUserId: 'lin'),
        throwsStateError,
      );
    });
  });
}
