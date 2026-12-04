import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../theme/cofit_dimens.dart';
import '../widget/floating_dock.dart';
import 'app_shell_index_provider.dart';

/// 全局导航壳(P3):IndexedStack 承载各目的地 + 左上悬浮 dock(README §2)。
/// 无底部 nav;工具页下钻用 Navigator.push + 明确返回。
///
/// 槽位固定(肌肉记忆):房间 / 牌库 / 我的。
/// 浏览/加入房间是下钻工具页,从房间主界面右上「+」压栈进入(README §2)。
/// 当前 tab 由 [appShellIndexProvider] 承载(深链流程可外部驱动)。
class AppShell extends ConsumerWidget {
  const AppShell({required this.pages, super.key})
    : assert(pages.length == destinationCount);

  /// 槽位数;顺序固定为 房间 / 牌库 / 我的(见 [destinationsOf])。
  static const destinationCount = 3;

  /// dock 的三个目的地;标签按当前语言取。
  static List<DockDestination> destinationsOf(BuildContext context) {
    final l10n = context.l10n;
    return [
      DockDestination(icon: Icons.home_rounded, label: l10n.navRoom),
      DockDestination(icon: Icons.style_rounded, label: l10n.navLibrary),
      DockDestination(icon: Icons.person_rounded, label: l10n.navMe),
    ];
  }

  /// 与 [destinationsOf] 一一对应。
  final List<Widget> pages;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final safeTop = MediaQuery.paddingOf(context).top;
    final index = ref.watch(appShellIndexProvider).clamp(0, pages.length - 1);

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(index: index, children: pages),
          Positioned(
            top: safeTop + CoFitDimens.spacingSm,
            left: CoFitDimens.spacingLg,
            child: FloatingDock(
              destinations: AppShell.destinationsOf(context),
              currentIndex: index,
              onSelect: (next) =>
                  ref.read(appShellIndexProvider.notifier).set(next),
            ),
          ),
        ],
      ),
    );
  }
}
