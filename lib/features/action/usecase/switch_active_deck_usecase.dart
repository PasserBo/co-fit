import '../domain/action_deck_repository.dart';
import '../domain/recent_decks_repository.dart';

/// 换手牌:设为当前牌组(我的或官方,传引用),并记进本机的「最近用过」。
///
/// 最近用过只是方便,写失败不影响换手牌。
class SwitchActiveDeckUsecase {
  SwitchActiveDeckUsecase(
    this._repository,
    this._recent, {
    required this.userId,
  });

  final ActionDeckRepository _repository;
  final RecentDecksRepository _recent;

  /// null = 未登录(预览 / 测试),不记最近用过。
  final String? userId;

  Future<void> execute({
    required String ref,
    required String? previousRef,
  }) async {
    await _repository.setActiveDeckId(ref);
    final uid = userId;
    if (uid == null) {
      return;
    }
    try {
      var refs = await _recent.load(userId: uid);
      if (previousRef != null) {
        refs = recentDeckRefsAfterUse(refs, previousRef);
      }
      await _recent.save(userId: uid, refs: recentDeckRefsAfterUse(refs, ref));
    } catch (_) {
      // 本机记录失败不挡换牌组。
    }
  }
}
