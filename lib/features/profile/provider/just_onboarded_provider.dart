import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 「刚起完名」标记(change add-invite-landing design.md §6):值是刚起完名的账号。
///
/// 起名页提交时记下,进入主界面后由邀请入口取走一次,用来决定要不要问
/// 「有邀请链接吗?」。只活在这次运行里、不存储:起名后 App 被结束再打开就不再问,
/// 这种用户还可以在「我的房间」的手动加入入口粘贴邀请。
class JustOnboardedNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  /// 起名提交时调用。要在写入资料**之前**调:本地写入会立刻流出新资料,
  /// 主界面可能在写入的 await 返回之前就已经出现。
  void mark(String userId) {
    state = userId;
  }

  /// 起名保存失败时撤回。
  void unmark(String userId) {
    if (state == userId) {
      state = null;
    }
  }

  /// 是不是这个账号刚起完名(不取走)。
  bool isMarked(String userId) => state == userId;

  /// 取走标记:每个账号只问一次。
  void consume(String userId) {
    unmark(userId);
  }
}

final justOnboardedProvider = NotifierProvider<JustOnboardedNotifier, String?>(
  JustOnboardedNotifier.new,
);
