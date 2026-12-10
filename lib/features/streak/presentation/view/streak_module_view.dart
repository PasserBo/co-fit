import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../action/presentation/view/workout_history_page_view.dart';
import '../../../home_sheet/domain/entity/home_sheet_layout.dart';
import '../../../home_sheet/presentation/module/home_sheet_module.dart';
import '../../../home_sheet/presentation/widget/home_sheet_panel.dart';
import '../../domain/streak_status.dart';
import '../../provider/streak_providers.dart';
import '../widget/streak_summary.dart';

/// 「连胜」模块(今日面板):连续几周、本周动了几天。点它进运动历史(日历在那里)。
/// 汇总由服务端在完成一张卡后几秒内更新;本周刚算数的那一次强调一下。
class StreakModuleView extends ConsumerStatefulWidget {
  const StreakModuleView({super.key});

  @override
  ConsumerState<StreakModuleView> createState() => _StreakModuleViewState();
}

class _StreakModuleViewState extends ConsumerState<StreakModuleView> {
  int _pulseTick = 0;

  void _onStatusChanged(StreakStatus? previous, StreakStatus? next) {
    if (previous == null || next == null || !mounted) {
      return;
    }
    final justQualified =
        next.count > previous.count ||
        (!previous.periodQualified && next.periodQualified);
    if (!justQualified) {
      return;
    }
    setState(() => _pulseTick++);
    unawaited(HapticFeedback.mediumImpact());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<StreakStatus?>(streakStatusProvider, _onStatusChanged);
    final status = ref.watch(streakStatusProvider);
    if (status == null) {
      return const SizedBox.shrink();
    }
    return HomeSheetModuleFrame(
      key: const ValueKey('home_sheet_streak'),
      onTap: () {
        logHomeModuleTapped(ref, HomeSheetModuleIds.streak);
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const WorkoutHistoryPageView(),
          ),
        );
      },
      child: StreakSummary(
        status: status,
        pulseTick: MediaQuery.disableAnimationsOf(context) ? 0 : _pulseTick,
      ),
    );
  }
}
