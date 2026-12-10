import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../block/provider/block_providers.dart';
import '../../../invite/presentation/share_invite.dart';
import '../../../invite/provider/invite_usecase_providers.dart';
import '../../../room/provider/room_info_provider.dart';
import '../../domain/entity/room_week.dart';
import '../../domain/room_week_view.dart';
import '../../provider/room_week_providers.dart';
import '../widget/week_garland.dart';
import '../widget/week_sticker.dart';

/// 本周灯串的说明面板(change add-room-weekly-goal;无定稿设计,种子版本):
/// 这一周亮到哪了、每一段要几盏、上周的明信片、房间攒下的贴纸。
class RoomWeekSheetView extends ConsumerWidget {
  const RoomWeekSheetView({
    required this.roomId,
    required this.roomName,
    super.key,
  });

  final String roomId;
  final String roomName;

  static Future<void> show(
    BuildContext context, {
    required String roomId,
    required String roomName,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (_) => RoomWeekSheetView(roomId: roomId, roomName: roomName),
    );
  }

  Future<void> _share(
    BuildContext context,
    WidgetRef ref,
    RoomWeek week,
  ) async {
    final room = ref.read(roomInfoProvider(roomId)).value;
    if (room == null) {
      return;
    }
    final link = ref.read(buildInviteLinkUsecaseProvider).execute(room: room);
    await shareInviteAndLog(
      sharer: ref.read(inviteSharerProvider),
      analytics: ref.read(analyticsTrackerProvider),
      text: context.l10n.weekPostcardShareText(
        roomName,
        week.bulbCount,
        '$link',
      ),
      source: AnalyticsEvents.sourceWeekPostcard,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final weeks = ref.watch(roomWeeksProvider(roomId)) ?? RoomWeeks.empty;
    final blocked = ref.watch(blockedUserIdsProvider);
    Set<String> hidden(RoomWeek? week) =>
        blocked ?? {...?week?.bulbs.map((bulb) => bulb.userId)};

    final current = weeks.current;
    final view = garlandOf(current, blockedIds: hidden(current));
    final count = current?.bulbCount ?? 0;
    final last = weeks.last;
    final goldWeeks = weeks.album.isEmpty ? 0 : weeks.album.first.goldWeeks;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(CoFitDimens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.weekSheetTitle,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: CoFitFontWeights.heading,
              ),
            ),
            const SizedBox(height: CoFitDimens.spacingMd),
            WeekGarland(view: view, semanticLabel: l10n.weekSheetTitle),
            const SizedBox(height: CoFitDimens.spacingSm),
            Text(
              count == 0
                  ? l10n.weekSheetEmpty
                  : view.allLit
                  ? l10n.weekSheetAllLit(count)
                  : l10n.weekSheetProgress(count, view.remaining),
              key: const ValueKey('week_sheet_progress'),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: CoFitDimens.spacingSm),
            Text(
              l10n.weekSheetHow,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
            ),
            if (current != null)
              for (var i = 0; i < current.segmentCount; i++)
                _SegmentRow(
                  key: ValueKey('week_sheet_segment_$i'),
                  title: l10n.weekSegment(i + 1, current.targets[i]),
                  reward: current.rewards[i] > 0
                      ? l10n.weekSegmentReward(current.rewards[i])
                      : null,
                  lit: i < current.litSegments,
                ),
            if (last != null && last.litSegments > 0) ...[
              const SizedBox(height: CoFitDimens.spacingLg),
              _Postcard(
                week: last,
                view: postcardGarlandOf(last, blockedIds: hidden(last)),
                onShare: () => _share(context, ref, last),
              ),
            ],
            if (weeks.album.isNotEmpty) ...[
              const SizedBox(height: CoFitDimens.spacingLg),
              Text(
                l10n.weekAlbumTitle,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.textTertiary,
                ),
              ),
              const SizedBox(height: CoFitDimens.spacingSm),
              Wrap(
                spacing: CoFitDimens.spacingSm,
                runSpacing: CoFitDimens.spacingSm,
                children: [
                  for (final week in weeks.album)
                    WeekSticker(
                      key: ValueKey(
                        'week_sticker_${week.weekStart.toIso8601String()}',
                      ),
                      label: l10n.monthDay(week.weekStart),
                      gold: week.allLit,
                      semanticLabel: week.allLit
                          ? l10n.weekStickerGoldLabel(
                              l10n.monthDay(week.weekStart),
                            )
                          : l10n.weekStickerLabel(
                              l10n.monthDay(week.weekStart),
                            ),
                    ),
                ],
              ),
            ],
            if (goldWeeks > 0) ...[
              const SizedBox(height: CoFitDimens.spacingMd),
              Text(
                l10n.weekGoldWeeks(goldWeeks),
                key: const ValueKey('week_sheet_gold_weeks'),
                style: textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SegmentRow extends StatelessWidget {
  const _SegmentRow({
    required this.title,
    required this.reward,
    required this.lit,
    super.key,
  });

  final String title;
  final String? reward;
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: CoFitDimens.spacingMd),
      child: Row(
        children: [
          Icon(
            lit
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: CoFitDimens.sizeCheckBadge,
            color: lit ? colors.statusPaused : colors.textTertiary,
          ),
          const SizedBox(width: CoFitDimens.spacingSm),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium,
            ),
          ),
          if (reward != null)
            Text(
              reward!,
              style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
            ),
        ],
      ),
    );
  }
}

/// 上周的明信片:那一周的贴纸、那一串亮着的灯、一句回顾、分享。
class _Postcard extends StatelessWidget {
  const _Postcard({
    required this.week,
    required this.view,
    required this.onShare,
  });

  final RoomWeek week;
  final GarlandView view;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final range =
        '${l10n.monthDay(week.weekStart)} – ${l10n.monthDay(week.weekEnd)}';
    return Container(
      key: const ValueKey('week_postcard'),
      padding: const EdgeInsets.all(CoFitDimens.spacingMd),
      decoration: BoxDecoration(
        color: colors.bgOverlay,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
        border: Border.all(
          color: colors.borderSubtle,
          width: CoFitDimens.borderWidthHairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              WeekSticker(
                label: l10n.monthDay(week.weekStart),
                gold: week.allLit,
                semanticLabel: week.allLit
                    ? l10n.weekStickerGoldLabel(l10n.monthDay(week.weekStart))
                    : l10n.weekStickerLabel(l10n.monthDay(week.weekStart)),
              ),
              const SizedBox(width: CoFitDimens.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.weekPostcardTitle,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: CoFitFontWeights.heading,
                      ),
                    ),
                    Text(
                      range,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: CoFitDimens.spacingSm),
          ExcludeSemantics(
            child: WeekGarland(view: view, semanticLabel: ''),
          ),
          Text(
            l10n.weekPostcardLine(week.bulbCount, week.litSegments),
            key: const ValueKey('week_postcard_line'),
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: CoFitDimens.spacingSm),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              key: const ValueKey('week_postcard_share'),
              onPressed: onShare,
              icon: const Icon(Icons.ios_share_rounded),
              label: Text(l10n.weekPostcardShare),
            ),
          ),
        ],
      ),
    );
  }
}
