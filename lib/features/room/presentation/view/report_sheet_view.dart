import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../block/domain/block_filter.dart';
import '../../../block/presentation/widget/block_option_switch.dart';
import '../../../block/provider/block_providers.dart';
import '../../domain/entity/room_presence_member.dart';
import '../../provider/member_nickname_provider.dart';
import '../../provider/room_info_provider.dart';
import '../../usecase/submit_report_usecase.dart';
import '../join_room_provider.dart';
import '../room_browser_provider.dart';
import '../widget/room_scene.dart';
import 'room_members_sheet_view.dart';

/// 举报 sheet(stub 协议:无定稿设计,功能优先;UGC 合规必需)。
/// 举报对象:房间本身,或房间内某位成员(不含自己);原因必填 ≤ 500 字。
/// 提交后落 `reports` 集合,客户端不可读;处理走 Firebase console。
/// 举报对象是成员时可以勾「同时屏蔽」(默认不勾,change add-block-user);
/// 已被自己屏蔽的成员不在候选里。
class ReportSheetView extends ConsumerStatefulWidget {
  const ReportSheetView({
    required this.roomId,
    required this.roomName,
    required this.reporterId,
    this.initialTargetUserId,
    super.key,
  });

  final String roomId;
  final String roomName;
  final String reporterId;

  /// 打开时预选的举报对象(从成员表里点某位成员的「举报」进来);null = 房间本身。
  final String? initialTargetUserId;

  /// 返回 true 表示已提交。
  static Future<bool?> show(
    BuildContext context, {
    required String roomId,
    required String roomName,
    required String reporterId,
    String? initialTargetUserId,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (_) => ReportSheetView(
        roomId: roomId,
        roomName: roomName,
        reporterId: reporterId,
        initialTargetUserId: initialTargetUserId,
      ),
    );
  }

  @override
  ConsumerState<ReportSheetView> createState() => _ReportSheetViewState();
}

class _ReportSheetViewState extends ConsumerState<ReportSheetView> {
  final _reasonController = TextEditingController();

  /// null = 举报房间本身。
  late String? _targetUserId = widget.initialTargetUserId;

  /// 「同时屏蔽」:只在举报对象是成员时有意义。
  bool _alsoBlock = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      setState(() => _errorMessage = context.l10n.roomReportReasonRequired);
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final target = _targetUserId;
    final alsoBlock = _alsoBlock && target != null;
    try {
      // 先屏蔽再举报:屏蔽可以重复做(已在名单里时不变),所以举报失败后重试
      // 不会留下半截状态。
      if (alsoBlock) {
        try {
          await ref
              .read(blockUserUsecaseProvider)
              .execute(
                userId: widget.reporterId,
                blockedUserId: target,
                roomId: widget.roomId,
              );
        } catch (_) {
          if (mounted) {
            setState(() {
              _isSubmitting = false;
              _errorMessage = context.l10n.blockFailed;
            });
          }
          return;
        }
        ref.read(analyticsTrackerProvider).log(AnalyticsEvents.userBlocked, {
          AnalyticsEvents.pSource: AnalyticsEvents.sourceReportSheet,
          AnalyticsEvents.pAlsoReported: AnalyticsEvents.flag(true),
          AnalyticsEvents.pAlsoRemoved: AnalyticsEvents.flag(false),
          AnalyticsEvents.pTargetIsOwner: AnalyticsEvents.flag(
            ref.read(roomInfoProvider(widget.roomId)).value?.ownerId == target,
          ),
        });
      }
      await ref
          .read(submitReportUsecaseProvider)
          .execute(
            reporterId: widget.reporterId,
            roomId: widget.roomId,
            targetUserId: target,
            reason: reason,
          );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (error) {
      debugPrint('submit report failed: $error');
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = context.l10n.roomReportFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final roomInfo = ref.watch(roomInfoProvider(widget.roomId)).value;
    final presence = ref.watch(roomPresenceByIdProvider(widget.roomId));
    final presenceByUid = {for (final m in presence) m.userId: m};
    // 已经屏蔽的人看不到,也不出现在候选里;刚勾了「同时屏蔽」并提交中的
    // 对象(名单已含他)仍保留,免得选中的那一项中途消失。
    final blockedIds = ref.watch(blockedUserIdsProvider) ?? const <String>{};
    final candidates = withoutBlocked(
      roomMemberIdsOf(roomInfo, presence),
      {...blockedIds}..remove(_targetUserId),
      (uid) => uid,
    ).where((uid) => uid != widget.reporterId).toList(growable: false);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: CoFitDimens.spacingXl,
          right: CoFitDimens.spacingXl,
          top: CoFitDimens.spacingXl,
          bottom:
              CoFitDimens.spacingXl + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.roomReportTitle,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: CoFitFontWeights.heading,
              ),
            ),
            const SizedBox(height: CoFitDimens.spacingXs),
            Text(
              context.l10n.roomReportFrom(widget.roomName),
              textAlign: TextAlign.center,
              style: textTheme.labelSmall?.copyWith(color: colors.textTertiary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: CoFitDimens.spacingLg),
            Text(
              context.l10n.roomReportTarget,
              style: textTheme.labelSmall?.copyWith(color: colors.textDisabled),
            ),
            const SizedBox(height: CoFitDimens.spacingSm),
            Wrap(
              spacing: CoFitDimens.spacingSm,
              runSpacing: CoFitDimens.spacingSm,
              children: [
                ChoiceChip(
                  label: Text(context.l10n.roomReportTargetRoom),
                  selected: _targetUserId == null,
                  onSelected: _isSubmitting
                      ? null
                      : (_) => setState(() => _targetUserId = null),
                ),
                for (final uid in candidates)
                  _MemberChip(
                    uid: uid,
                    presenceMember: presenceByUid[uid],
                    selected: _targetUserId == uid,
                    onSelected: _isSubmitting
                        ? null
                        : () => setState(() => _targetUserId = uid),
                  ),
              ],
            ),
            const SizedBox(height: CoFitDimens.spacingLg),
            TextField(
              controller: _reasonController,
              enabled: !_isSubmitting,
              maxLength: SubmitReportUsecase.reasonMaxLength,
              maxLines: 4,
              minLines: 3,
              decoration: InputDecoration(
                labelText: context.l10n.roomReportReasonLabel,
                hintText: context.l10n.roomReportReasonHint,
                alignLabelWithHint: true,
              ),
            ),
            if (_targetUserId != null)
              BlockOptionSwitch(
                key: const ValueKey('report-also-block'),
                label: context.l10n.blockReportAlsoBlock,
                value: _alsoBlock,
                onChanged: _isSubmitting
                    ? null
                    : (value) => setState(() => _alsoBlock = value),
              ),
            const SizedBox(height: CoFitDimens.spacingMd),
            SizedBox(
              height: CoFitDimens.sizeMinTapTarget,
              child: FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? SizedBox(
                        width: CoFitDimens.spacingLg,
                        height: CoFitDimens.spacingLg,
                        child: CircularProgressIndicator(
                          strokeWidth: CoFitDimens.borderWidthFocus,
                          color: colors.primaryOn,
                        ),
                      )
                    : Text(context.l10n.roomReportSubmit),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: CoFitDimens.spacingMd),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.statusDanger),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MemberChip extends ConsumerWidget {
  const _MemberChip({
    required this.uid,
    required this.presenceMember,
    required this.selected,
    required this.onSelected,
  });

  final String uid;
  final RoomPresenceMember? presenceMember;
  final bool selected;
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presenceName = presenceMember?.nickname?.trim();
    final name = (presenceName != null && presenceName.isNotEmpty)
        ? presenceName
        : (ref.watch(memberNicknameProvider(uid)).value ??
              RoomScene.displayName(
                RoomPresenceMember(clientId: uid, userId: uid),
              ));
    return ChoiceChip(
      label: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      selected: selected,
      onSelected: onSelected == null ? null : (_) => onSelected!(),
    );
  }
}
