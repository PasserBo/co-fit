import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/flags/feature_flags_provider.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../action/provider/own_action_session_notifier.dart';
import '../../domain/app_update_status.dart';
import '../../provider/app_update_providers.dart';
import '../app_store_link.dart';
import '../widget/required_update_page.dart';

/// 版本低于最低支持版本时,用「请更新」页换掉整个 App(spec
/// `app-update-and-notice`:版本过旧时必须更新 / 运动进行中不被更新页打断)。
///
/// 放在 `MaterialApp.builder`:[child] 是 Navigator,换掉它就连登录前的演示房间、
/// 登录页和所有弹层一起挡住。自己正在运动时先不挡,这张卡结束(会话清空)后再挡;
/// 运动记录由会话自己写,不受影响。
///
/// 回到前台时重新拉一次远程设置——iOS 上 App 能在后台留很多天。
class AppUpdateGate extends ConsumerStatefulWidget {
  const AppUpdateGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppUpdateGate> createState() => _AppUpdateGateState();
}

class _AppUpdateGateState extends ConsumerState<AppUpdateGate> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshRemoteSettings);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// 拉取失败时 Remote Config 沿用上次的值(spec:之前拿到过的设置继续有效)。
  /// release 下它自己有 1 小时的拉取间隔,回前台频繁也不会多打请求。
  void _refreshRemoteSettings() {
    ref.invalidate(featureFlagsProvider);
  }

  Future<void> _openStore() async {
    final opened = await AppStoreLink.open();
    if (!opened && mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(context.l10n.appUpdateStoreOpenFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(appUpdateStatusProvider);
    final exercising = ref.watch(ownActionSessionProvider) != null;
    if (status == AppUpdateStatus.required && !exercising) {
      return RequiredUpdatePage(onUpdate: _openStore);
    }
    return widget.child;
  }
}
