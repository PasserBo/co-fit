import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/entity/room_info_entity.dart';
import '../join_room_provider.dart';
import '../../../notification/provider/push_offer_request_provider.dart';

/// 公开房间预览(沿用 #20a 邀请预览的文字语言):房名 / 简介 / 成员数 +「加入」。
/// 加入成功 pop(true),由调用方负责进房导航;失败内联显示,可重试或关闭。
class PublicRoomPreviewSheetView extends ConsumerStatefulWidget {
  const PublicRoomPreviewSheetView({
    required this.room,
    required this.userId,
    super.key,
  });

  final RoomInfoEntity room;
  final String userId;

  static Future<bool?> show(
    BuildContext context, {
    required RoomInfoEntity room,
    required String userId,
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
      builder: (_) => PublicRoomPreviewSheetView(room: room, userId: userId),
    );
  }

  @override
  ConsumerState<PublicRoomPreviewSheetView> createState() =>
      _PublicRoomPreviewSheetViewState();
}

class _PublicRoomPreviewSheetViewState
    extends ConsumerState<PublicRoomPreviewSheetView> {
  bool _isJoining = false;
  String? _errorMessage;

  Future<void> _join() async {
    if (_isJoining) {
      return;
    }
    setState(() {
      _isJoining = true;
      _errorMessage = null;
    });
    try {
      await ref
          .read(joinRoomUsecaseProvider)
          .execute(roomId: widget.room.roomId, userId: widget.userId);
      // 已加入的房间在「发现」里直接进房、不打开本预览,所以这里都是新加入
      unawaited(
        ref.read(analyticsTrackerProvider).log(AnalyticsEvents.roomJoined, {
          AnalyticsEvents.pSource: AnalyticsEvents.sourceDiscover,
        }),
      );
      // 加入后询问通知(spec: 首次请求通知权限)
      ref
          .read(pushOfferRequestProvider.notifier)
          .requestAfterJoin(widget.room.name);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isJoining = false;
          _errorMessage = context.l10n.roomJoinFailedNetwork;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final room = widget.room;
    final description = room.description.trim();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(CoFitDimens.spacingXl),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.roomPublicBadge,
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.primaryMain,
                  fontWeight: CoFitFontWeights.label,
                  letterSpacing: CoFitTypography.letterSpacingWide,
                ),
              ),
              const SizedBox(height: CoFitDimens.spacingSm),
              Text(
                room.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: CoFitFontWeights.heading,
                ),
              ),
              const SizedBox(height: CoFitDimens.spacingXs),
              Text(
                context.l10n.roomMemberCount(room.memberIds.length),
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.textTertiary,
                ),
              ),
              if (description.isNotEmpty) ...[
                const SizedBox(height: CoFitDimens.spacingLg),
                Container(
                  padding: const EdgeInsets.all(CoFitDimens.spacingMd),
                  decoration: BoxDecoration(
                    color: colors.bgDeep,
                    borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
                    border: Border.all(
                      color: colors.borderSubtle,
                      width: CoFitDimens.borderWidthHairline,
                    ),
                  ),
                  child: Text(
                    description,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: CoFitDimens.spacingXl),
              SizedBox(
                height: CoFitDimens.sizeMinTapTarget,
                child: FilledButton(
                  key: const Key('public-room-join'),
                  onPressed: _isJoining ? null : _join,
                  child: _isJoining
                      ? SizedBox(
                          width: CoFitDimens.spacingLg,
                          height: CoFitDimens.spacingLg,
                          child: CircularProgressIndicator(
                            strokeWidth: CoFitDimens.borderWidthFocus,
                            color: colors.primaryOn,
                          ),
                        )
                      : Text(context.l10n.roomJoinAndEnter),
                ),
              ),
              const SizedBox(height: CoFitDimens.spacingXs),
              SizedBox(
                height: CoFitDimens.sizeMinTapTarget,
                child: TextButton(
                  onPressed: _isJoining
                      ? null
                      : () => Navigator.of(context).pop(false),
                  child: Text(
                    context.l10n.roomPreviewDismiss,
                    style: TextStyle(color: colors.textTertiary),
                  ),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: CoFitDimens.spacingSm),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.statusDanger,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
