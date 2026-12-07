import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_shell_index_provider.dart';
import '../../../../core/widget/cofit_confirm_sheet.dart';
import '../../../action/provider/own_action_session_notifier.dart';
import '../../domain/app_update_status.dart';
import '../../provider/app_update_providers.dart';
import '../app_store_link.dart';

/// 有建议版本时,在房间页提示一次更新(spec `app-update-and-notice`:
/// 有新版本时建议更新)。只包在登录后的导航壳外面,所以登录前不会出现。
///
/// 时机:在房间 tab、上面没有压着别的页面、自己没在运动。同一个建议版本在这台设备上
/// 只提示一次(弹出时就记下,不论用户选了哪个)。
class RecommendedUpdatePrompter extends ConsumerStatefulWidget {
  const RecommendedUpdatePrompter({required this.child, super.key});

  final Widget child;

  /// 房间 tab 在导航壳里的下标(见 `AppShell.destinationsOf`)。
  static const roomTabIndex = 0;

  @override
  ConsumerState<RecommendedUpdatePrompter> createState() =>
      _RecommendedUpdatePrompterState();
}

class _RecommendedUpdatePrompterState
    extends ConsumerState<RecommendedUpdatePrompter> {
  /// 本进程里已经处理过的建议版本(提示过,或查过本机记录不用提示)。
  int? _handledBuild;
  bool _busy = false;

  bool _canPromptNow() {
    final route = ModalRoute.of(context);
    return ref.read(appUpdateStatusProvider) == AppUpdateStatus.recommended &&
        ref.read(ownActionSessionProvider) == null &&
        ref.read(appShellIndexProvider) ==
            RecommendedUpdatePrompter.roomTabIndex &&
        (route?.isCurrent ?? true);
  }

  Future<void> _maybePrompt(int build) async {
    if (_busy || _handledBuild == build || !mounted || !_canPromptNow()) {
      return;
    }
    _busy = true;
    try {
      final prefs = ref.read(appUpdatePrefsRepositoryProvider);
      final last = await prefs.lastPromptedRecommendedBuild();
      if (!mounted) {
        return;
      }
      if (!shouldPromptRecommendedUpdate(
        recommendedBuild: build,
        lastPromptedBuild: last,
      )) {
        _handledBuild = build;
        return;
      }
      // 读本机记录的这段时间里可能开始运动 / 切走了:下次条件满足时再来。
      if (!_canPromptNow()) {
        return;
      }
      _handledBuild = build;
      await prefs.markRecommendedBuildPrompted(build);
      if (!mounted) {
        return;
      }
      final l10n = context.l10n;
      final update = await showCoFitConfirmSheet(
        context,
        title: l10n.appUpdateRecommendedTitle,
        message: l10n.appUpdateRecommendedBody,
        confirmLabel: l10n.appUpdateAction,
        cancelLabel: l10n.appUpdateLater,
        icon: Icons.system_update_rounded,
      );
      if (update == true) {
        final opened = await AppStoreLink.open();
        if (!opened && mounted) {
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            SnackBar(content: Text(context.l10n.appUpdateStoreOpenFailed)),
          );
        }
      }
    } catch (error) {
      debugPrint('app_update: recommended prompt failed $error');
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // watch 这些只为在条件变化时重新检查;判断本身在 _canPromptNow。
    final status = ref.watch(appUpdateStatusProvider);
    final recommended = ref.watch(recommendedBuildProvider);
    ref.watch(ownActionSessionProvider);
    ref.watch(appShellIndexProvider);
    ModalRoute.of(context);

    if (status == AppUpdateStatus.recommended &&
        recommended != null &&
        recommended != _handledBuild &&
        !_busy) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _maybePrompt(recommended);
      });
    }
    return widget.child;
  }
}
