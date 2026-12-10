import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../block/provider/block_providers.dart';
import '../../domain/room_week_view.dart';
import '../../provider/room_week_providers.dart';
import '../widget/week_garland.dart';
import 'room_week_sheet_view.dart';

/// 房间顶部的本周灯串:读这个房间的这一周,点一下打开说明面板。
/// 还没读到时不占位置(读到了才出现,不闪一排空灯泡)。
class RoomWeekGarlandView extends ConsumerWidget {
  const RoomWeekGarlandView({
    required this.roomId,
    required this.roomName,
    super.key,
  });

  final String roomId;
  final String roomName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weeks = ref.watch(roomWeeksProvider(roomId));
    if (weeks == null) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final current = weeks.current;
    // 屏蔽名单还没读到时,先都不显示颜色(和房间页「只显示自己」同一个谨慎)。
    final blocked = ref.watch(blockedUserIdsProvider);
    final view = garlandOf(
      current,
      blockedIds: blocked ?? {...?current?.bulbs.map((bulb) => bulb.userId)},
    );
    final count = current?.bulbCount ?? 0;
    return WeekGarland(
      key: const ValueKey('room_week_garland'),
      view: view,
      semanticLabel: count == 0
          ? l10n.weekGarlandLabelEmpty
          : view.allLit
          ? l10n.weekGarlandLabelAllLit(count)
          : l10n.weekGarlandLabel(count, view.remaining),
      onTap: () =>
          RoomWeekSheetView.show(context, roomId: roomId, roomName: roomName),
    );
  }
}
