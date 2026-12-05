import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../provider/block_providers.dart';
import '../../usecase/block_user_usecase.dart';
import '../widget/block_option_switch.dart';

/// 屏蔽确认面板(change add-block-user;stub 协议:无定稿设计,版式沿用
/// `CoFitConfirmSheet`,多了可选项所以单做)。
///
/// 照实说明后果;可选「同时举报」(默认关);房主屏蔽自己房间的成员时多一项
/// 「同时移出本房间」(默认开);屏蔽的是房主时多一句提示。
/// 确认后在这里执行屏蔽:成功就关闭并返回没做成的后续步骤;屏蔽本身失败
/// 留在面板上显示错误。取消返回 null。
class BlockConfirmSheetView extends ConsumerStatefulWidget {
  const BlockConfirmSheetView({
    required this.viewerId,
    required this.targetUserId,
    required this.targetName,
    required this.roomId,
    required this.viewerIsRoomOwner,
    required this.targetIsRoomOwner,
    super.key,
  });

  final String viewerId;
  final String targetUserId;
  final String targetName;
  final String roomId;
  final bool viewerIsRoomOwner;
  final bool targetIsRoomOwner;

  static Future<Set<BlockFollowUp>?> show(
    BuildContext context, {
    required String viewerId,
    required String targetUserId,
    required String targetName,
    required String roomId,
    required bool viewerIsRoomOwner,
    required bool targetIsRoomOwner,
  }) {
    return showModalBottomSheet<Set<BlockFollowUp>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (_) => BlockConfirmSheetView(
        viewerId: viewerId,
        targetUserId: targetUserId,
        targetName: targetName,
        roomId: roomId,
        viewerIsRoomOwner: viewerIsRoomOwner,
        targetIsRoomOwner: targetIsRoomOwner,
      ),
    );
  }

  @override
  ConsumerState<BlockConfirmSheetView> createState() =>
      _BlockConfirmSheetViewState();
}

class _BlockConfirmSheetViewState extends ConsumerState<BlockConfirmSheetView> {
  final _noteController = TextEditingController();
  bool _alsoReport = false;
  late bool _alsoRemove = widget.viewerIsRoomOwner;
  bool _isSubmitting = false;
  bool _failed = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _failed = false;
    });
    final alsoRemove = widget.viewerIsRoomOwner && _alsoRemove;
    try {
      final notDone = await ref
          .read(blockUserUsecaseProvider)
          .execute(
            userId: widget.viewerId,
            blockedUserId: widget.targetUserId,
            roomId: widget.roomId,
            alsoReport: _alsoReport,
            reportNote: _noteController.text,
            alsoRemoveFromRoom: alsoRemove,
          );
      ref.read(analyticsTrackerProvider).log(AnalyticsEvents.userBlocked, {
        AnalyticsEvents.pSource: AnalyticsEvents.sourceMembersSheet,
        AnalyticsEvents.pAlsoReported: AnalyticsEvents.flag(
          _alsoReport && !notDone.contains(BlockFollowUp.report),
        ),
        AnalyticsEvents.pAlsoRemoved: AnalyticsEvents.flag(
          alsoRemove && !notDone.contains(BlockFollowUp.removal),
        ),
        AnalyticsEvents.pTargetIsOwner: AnalyticsEvents.flag(
          widget.targetIsRoomOwner,
        ),
      });
      if (mounted) {
        Navigator.of(context).pop(notDone);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final bodyStyle = textTheme.bodySmall?.copyWith(
      color: colors.textSecondary,
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          CoFitDimens.spacingXl,
          CoFitDimens.spacingXl,
          CoFitDimens.spacingXl,
          CoFitDimens.spacingLg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: CoFitDimens.sizeMinTapTarget,
                height: CoFitDimens.sizeMinTapTarget,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.statusDanger.withValues(
                    alpha: CoFitOpacities.dangerFaint,
                  ),
                ),
                child: Icon(
                  Icons.block_rounded,
                  color: colors.statusDanger,
                  size: CoFitDimens.sizeCardIcon,
                ),
              ),
            ),
            const SizedBox(height: CoFitDimens.spacingMd),
            Text(
              l10n.blockConfirmTitle(widget.targetName),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: CoFitFontWeights.heading,
              ),
            ),
            const SizedBox(height: CoFitDimens.spacingSm),
            Text(l10n.blockConfirmEffects, style: bodyStyle),
            const SizedBox(height: CoFitDimens.spacingSm),
            Text(l10n.blockConfirmStillVisible, style: bodyStyle),
            if (widget.targetIsRoomOwner) ...[
              const SizedBox(height: CoFitDimens.spacingSm),
              Text(l10n.blockConfirmOwnerHint, style: bodyStyle),
            ],
            const SizedBox(height: CoFitDimens.spacingMd),
            if (widget.viewerIsRoomOwner)
              BlockOptionSwitch(
                key: const ValueKey('block-also-remove'),
                label: l10n.blockConfirmAlsoRemove,
                value: _alsoRemove,
                onChanged: _isSubmitting
                    ? null
                    : (value) => setState(() => _alsoRemove = value),
              ),
            BlockOptionSwitch(
              key: const ValueKey('block-also-report'),
              label: l10n.blockConfirmAlsoReport,
              value: _alsoReport,
              onChanged: _isSubmitting
                  ? null
                  : (value) => setState(() => _alsoReport = value),
            ),
            if (_alsoReport) ...[
              const SizedBox(height: CoFitDimens.spacingSm),
              TextField(
                controller: _noteController,
                enabled: !_isSubmitting,
                maxLength: reportNoteMaxLength,
                maxLines: 3,
                minLines: 1,
                decoration: InputDecoration(
                  hintText: l10n.blockConfirmReportNoteHint,
                ),
              ),
            ],
            if (_failed) ...[
              const SizedBox(height: CoFitDimens.spacingSm),
              Text(
                l10n.blockFailed,
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.statusDanger,
                ),
              ),
            ],
            const SizedBox(height: CoFitDimens.spacingLg),
            Row(
              spacing: CoFitDimens.spacingSm,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(l10n.commonCancel),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.statusDanger,
                      foregroundColor: colors.textPrimary,
                    ),
                    child: _isSubmitting
                        ? SizedBox(
                            width: CoFitDimens.spacingLg,
                            height: CoFitDimens.spacingLg,
                            child: CircularProgressIndicator(
                              strokeWidth: CoFitDimens.borderWidthFocus,
                              color: colors.textPrimary,
                            ),
                          )
                        : Text(l10n.blockActionBlock),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 「同时举报」的补充说明最多多少字(举报原因的上限减去固定前缀后仍有余量)。
const reportNoteMaxLength = 200;
