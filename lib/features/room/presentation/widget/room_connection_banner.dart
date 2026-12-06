import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../provider/room_connection_status_provider.dart';

/// 房间页连接状态提示条(纯展示):live 时不渲染;
/// connecting = 中性「连接中」,offline = amber「离线」,unavailable = danger。
/// 悬浮在顶栏下方,不挤压场景布局。
class RoomConnectionBanner extends StatelessWidget {
  const RoomConnectionBanner({required this.status, super.key});

  final RoomConnectionStatus status;

  static String? labelOf(RoomConnectionStatus status, AppLocalizations l10n) {
    switch (status) {
      case RoomConnectionStatus.live:
        return null;
      case RoomConnectionStatus.connecting:
        return l10n.roomConnecting;
      case RoomConnectionStatus.offline:
        return l10n.roomConnectionOffline;
      case RoomConnectionStatus.unavailable:
        return l10n.roomConnectionUnavailable;
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = labelOf(status, context.l10n);
    if (label == null) {
      return const SizedBox.shrink();
    }
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    final (Color accent, IconData icon) = switch (status) {
      RoomConnectionStatus.connecting => (
        colors.textSecondary,
        Icons.sync_rounded,
      ),
      RoomConnectionStatus.offline => (
        colors.statusPaused,
        Icons.wifi_off_rounded,
      ),
      RoomConnectionStatus.unavailable => (
        colors.statusDanger,
        Icons.cloud_off_rounded,
      ),
      RoomConnectionStatus.live => (colors.textSecondary, Icons.check),
    };

    return AnimatedSwitcher(
      duration: CoFitMotion.dockExpand,
      child: Container(
        key: ValueKey(status),
        padding: const EdgeInsets.symmetric(
          horizontal: CoFitDimens.spacingMd,
          vertical: CoFitDimens.spacingSm,
        ),
        decoration: BoxDecoration(
          color: colors.bgSurface,
          borderRadius: BorderRadius.circular(CoFitDimens.radiusLg),
          border: Border.all(
            color: accent.withValues(alpha: CoFitOpacities.border),
            width: CoFitDimens.borderWidthHairline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: CoFitDimens.spacingSm,
          children: [
            Icon(icon, size: CoFitDimens.sizeCardIcon, color: accent),
            Flexible(
              child: Text(
                label,
                style: textTheme.labelSmall?.copyWith(color: accent),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
