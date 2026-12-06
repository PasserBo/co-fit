import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/cofit_confirm_sheet.dart';
import '../../../action/domain/entity/action_session_record.dart';
import '../../../action/domain/official_card_name.dart';
import '../../../action/presentation/action_template_usecase_provider.dart';
import '../../../action/presentation/card_prescription_text.dart';
import '../../provider/workout_memo_providers.dart';
import 'memo_editor_view.dart';

/// 一条运动记录的详情面板:看完整 memo,改感受 / 文字,删除 memo。
/// 运动记录本身不能在这里删除。
Future<void> showWorkoutMemoSheet(
  BuildContext context, {
  required ActionSessionRecord record,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => WorkoutMemoSheetView(record: record),
  );
}

class WorkoutMemoSheetView extends ConsumerWidget {
  const WorkoutMemoSheetView({required this.record, super.key});

  final ActionSessionRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final memo = ref.watch(workoutMemoMapProvider)[record.sessionId];
    final l10n = context.l10n;
    final minutes = (record.durationSec / Duration.secondsPerMinute)
        .round()
        .clamp(1, 999);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          CoFitDimens.spacingXl,
          CoFitDimens.spacingSm,
          CoFitDimens.spacingXl,
          CoFitDimens.spacingXl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              sessionCardName(
                cards: ref.watch(templateCardsProvider).value ?? const [],
                record: record,
              ),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: CoFitFontWeights.heading,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: CoFitDimens.spacingXs),
            Text(
              [
                l10n.monthDayTime(record.completedAt),
                l10n.commonDurationMinutes(minutes),
                if (sessionPrescriptionText(l10n, record).isNotEmpty)
                  sessionPrescriptionText(l10n, record),
              ].join(' · '),
              style: textTheme.bodySmall?.copyWith(color: colors.textTertiary),
            ),
            const SizedBox(height: CoFitDimens.spacingLg),
            MemoEditorView(record: record),
            if (memo?.note != null) ...[
              const SizedBox(height: CoFitDimens.spacingSm),
              // 完整文字(编辑器里只露出一行)
              Text(
                memo!.note!,
                key: const ValueKey('memo_sheet_full_note'),
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
            if (memo != null) ...[
              const SizedBox(height: CoFitDimens.spacingLg),
              TextButton(
                key: const ValueKey('memo_sheet_delete'),
                onPressed: () async {
                  final confirmed = await showCoFitConfirmSheet(
                    context,
                    title: l10n.memoDeleteTitle,
                    message: l10n.memoDeleteMessage,
                    confirmLabel: l10n.commonDelete,
                    danger: true,
                  );
                  if (confirmed != true || !context.mounted) {
                    return;
                  }
                  final messenger = ScaffoldMessenger.maybeOf(context);
                  try {
                    await ref
                        .read(workoutMemosProvider.notifier)
                        .remove(record);
                  } catch (_) {
                    messenger?.showSnackBar(
                      SnackBar(content: Text(l10n.memoDeleteFailed)),
                    );
                  }
                },
                style: TextButton.styleFrom(
                  foregroundColor: colors.statusDanger,
                ),
                child: Text(l10n.memoDeleteAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
