import 'dart:async';

import '../domain/block_repository.dart';

/// 屏蔽之后顺带做的事;屏蔽本身成功后它们各自可能失败。
enum BlockFollowUp { report, removal }

/// 提交一条针对 [targetUserId] 的举报(实现:room 的举报用例)。
typedef SubmitBlockReport =
    Future<void> Function({
      required String reporterId,
      required String roomId,
      required String targetUserId,
      required String reason,
    });

/// 房主把 [memberUserId] 移出 [roomId](实现:room 的移出成员用例)。
typedef RemoveBlockedMember =
    Future<void> Function({
      required String roomId,
      required String ownerId,
      required String memberUserId,
    });

/// 屏蔽一个人(change add-block-user)。
///
/// 顺序:屏蔽 → 可选的举报 → 可选的移出。屏蔽失败则整体失败、后两步不做;
/// 后两步失败**不回滚屏蔽**,在返回值里说明哪一步没成。
///
/// 写入不死等服务端:离线时写入排着队、本地已经生效,[ackTimeout] 内没有
/// 回音就当作已排队(成功)。在线时规则拒绝等错误会在这之前回来。
class BlockUserUsecase {
  BlockUserUsecase(
    this._repository, {
    required SubmitBlockReport submitReport,
    required RemoveBlockedMember removeMember,
    this.ackTimeout = const Duration(seconds: 3),
  }) : _submitReport = submitReport,
       _removeMember = removeMember;

  /// 举报原因的固定前缀:给开发者看的标记,不是界面文案。
  static const reportReasonTag = '[block]';

  final BlockRepository _repository;
  final SubmitBlockReport _submitReport;
  final RemoveBlockedMember _removeMember;
  final Duration ackTimeout;

  /// 返回没有成功的后续步骤(空 = 全部成功)。
  Future<Set<BlockFollowUp>> execute({
    required String userId,
    required String blockedUserId,
    String? roomId,
    bool alsoReport = false,
    String? reportNote,
    bool alsoRemoveFromRoom = false,
  }) async {
    final self = userId.trim();
    final target = blockedUserId.trim();
    if (self.isEmpty || target.isEmpty) {
      throw ArgumentError('userId and blockedUserId must not be empty.');
    }
    if (self == target) {
      throw ArgumentError.value(
        blockedUserId,
        'blockedUserId',
        'Cannot block yourself.',
      );
    }
    final room = roomId?.trim();
    final hasRoom = room != null && room.isNotEmpty;

    await settleWrite(
      _repository.block(
        userId: self,
        blockedUserId: target,
        roomId: hasRoom ? room : null,
      ),
      ackTimeout,
    );

    final failed = <BlockFollowUp>{};
    if (alsoReport) {
      // 举报必须挂在一个房间上(规则要求);没有房间上下文就报不了。
      if (!hasRoom) {
        failed.add(BlockFollowUp.report);
      } else {
        try {
          final note = reportNote?.trim() ?? '';
          await settleWrite(
            _submitReport(
              reporterId: self,
              roomId: room,
              targetUserId: target,
              reason: note.isEmpty ? reportReasonTag : '$reportReasonTag $note',
            ),
            ackTimeout,
          );
        } catch (_) {
          failed.add(BlockFollowUp.report);
        }
      }
    }
    if (alsoRemoveFromRoom) {
      if (!hasRoom) {
        failed.add(BlockFollowUp.removal);
      } else {
        try {
          await settleWrite(
            _removeMember(roomId: room, ownerId: self, memberUserId: target),
            ackTimeout,
          );
        } catch (_) {
          failed.add(BlockFollowUp.removal);
        }
      }
    }
    return failed;
  }
}

/// 等 [write] 的结果,但最多等 [ackTimeout]:超时视为「已排队」。
/// 超时之后才到的错误被吞掉(不会变成未处理的异步错误)。
Future<void> settleWrite(Future<void> write, Duration ackTimeout) async {
  final outcome = await write
      .then<Object?>((_) => null, onError: (Object error) => error)
      .timeout(ackTimeout, onTimeout: () => null);
  if (outcome != null) {
    // ignore: only_throw_errors
    throw outcome;
  }
}
