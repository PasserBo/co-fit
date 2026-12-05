import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import 'room_actions_sheet.dart';

enum RoomMemberAction { block, report, remove }

/// 成员表里点一位成员出来的操作面板(change add-block-user;stub 协议:无定稿
/// 设计,沿用房间菜单的行样式)。任何成员都有「屏蔽」「举报」;[canRemove]
/// (房主看别人)时多一行「移出房间」。纯展示,选择以 Navigator.pop 返回。
class RoomMemberActionsSheet extends StatelessWidget {
  const RoomMemberActionsSheet({
    required this.memberName,
    required this.canRemove,
    super.key,
  });

  final String memberName;
  final bool canRemove;

  static Future<RoomMemberAction?> show(
    BuildContext context, {
    required String memberName,
    required bool canRemove,
  }) {
    return showModalBottomSheet<RoomMemberAction>(
      context: context,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (_) =>
          RoomMemberActionsSheet(memberName: memberName, canRemove: canRemove),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final dangerBg = colors.statusDanger.withValues(
      alpha: CoFitOpacities.dangerFaint,
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(CoFitDimens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              memberName,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: CoFitFontWeights.heading,
              ),
            ),
            const SizedBox(height: CoFitDimens.spacingSm),
            RoomActionRow(
              icon: Icons.block_rounded,
              iconColor: colors.statusDanger,
              iconBg: dangerBg,
              title: l10n.blockActionBlock,
              titleColor: colors.statusDanger,
              subtitle: l10n.blockActionBlockSubtitle,
              onTap: () => Navigator.of(context).pop(RoomMemberAction.block),
            ),
            RoomActionRow(
              icon: Icons.flag_outlined,
              iconColor: colors.textSecondary,
              iconBg: colors.bgOverlay,
              title: l10n.blockActionReport,
              subtitle: l10n.blockActionReportSubtitle,
              showChevron: true,
              onTap: () => Navigator.of(context).pop(RoomMemberAction.report),
            ),
            if (canRemove)
              RoomActionRow(
                icon: Icons.person_remove_outlined,
                iconColor: colors.statusDanger,
                iconBg: dangerBg,
                title: l10n.blockActionRemove,
                titleColor: colors.statusDanger,
                subtitle: l10n.blockActionRemoveSubtitle,
                onTap: () => Navigator.of(context).pop(RoomMemberAction.remove),
              ),
          ],
        ),
      ),
    );
  }
}
