import '../domain/block_repository.dart';
import 'block_user_usecase.dart' show settleWrite;

/// 解除屏蔽。只改名单;之前「同时移出」的人不会被加回房间。
class UnblockUserUsecase {
  UnblockUserUsecase(
    this._repository, {
    this.ackTimeout = const Duration(seconds: 3),
  });

  final BlockRepository _repository;
  final Duration ackTimeout;

  Future<void> execute({
    required String userId,
    required String blockedUserId,
  }) {
    final self = userId.trim();
    final target = blockedUserId.trim();
    if (self.isEmpty || target.isEmpty) {
      throw ArgumentError('userId and blockedUserId must not be empty.');
    }
    return settleWrite(
      _repository.unblock(userId: self, blockedUserId: target),
      ackTimeout,
    );
  }
}
