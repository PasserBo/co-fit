import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../home_sheet/presentation/widget/home_sheet_panel.dart';
import '../../../room/provider/member_nickname_provider.dart';
import '../../domain/inbox_rules.dart';
import '../../provider/inbox_providers.dart';
import '../inbox_texts.dart';
import '../widget/away_inbox_summary.dart';

/// 「你不在时」模块(今日面板,排在「刚才这张」后面):朋友在我不看 App 时给我加的油、跟我一起做的卡。
/// 没有记录时不出现;点「知道了」把现在显示的都删掉。
class AwayInboxModuleView extends ConsumerWidget {
  const AwayInboxModuleView({super.key});

  /// 埋点里条数的封顶(只关心是一两条还是很多)。
  static const _countCap = 9;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 保持清理过期记录的监听活着。
    ref.watch(inboxControllerProvider);
    final items = ref.watch(awayInboxProvider);
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    final shown = items.take(inboxVisibleLines).toList(growable: false);
    final l10n = context.l10n;

    return HomeSheetModuleFrame(
      key: const ValueKey('home_sheet_away_inbox'),
      child: AwayInboxSummary(
        lines: [
          for (final item in shown)
            inboxLineText(
              l10n,
              item,
              ref.watch(memberNicknameProvider(item.fromUid)).value,
            ),
        ],
        moreCount: items.length - shown.length,
        onDismiss: () {
          unawaited(
            ref
                .read(analyticsTrackerProvider)
                .log(AnalyticsEvents.awayInboxDismissed, {
                  AnalyticsEvents.pCount: items.length > _countCap
                      ? _countCap
                      : items.length,
                }),
          );
          unawaited(ref.read(inboxControllerProvider.notifier).dismissAll());
        },
      ),
    );
  }
}
