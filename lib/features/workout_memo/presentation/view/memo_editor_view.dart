import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/widget/cofit_confirm_sheet.dart';
import '../../../action/domain/entity/action_session_record.dart';
import '../../provider/workout_memo_providers.dart';
import '../widget/memo_editor.dart';

/// 一条运动记录的 memo 编辑器(接好数据的版本):每个操作立即保存;
/// 保存失败时界面回到之前的值并提示。
///
/// 写一句的输入框开着时本组件可能已经被移走(今日面板的 memo 模块到期消失),
/// 所以保存一律经 container / 事先拿好的 messenger,不在 await 之后用 ref / context。
class MemoEditorView extends ConsumerWidget {
  const MemoEditorView({required this.record, super.key});

  final ActionSessionRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(workoutMemoConfigProvider);
    final memo = ref.watch(workoutMemoMapProvider)[record.sessionId];
    final container = ProviderScope.containerOf(context, listen: false);
    final l10n = context.l10n;
    final saveFailedText = l10n.memoSaveFailed;

    // 每次操作都按最新保存的 memo 合并(不用 build 时的快照,连点不会丢步)
    Future<void> change(
      ScaffoldMessengerState? messenger, {
      String? Function(String? old)? feel,
      String? Function(String? old)? note,
    }) async {
      final latest = container.read(workoutMemoMapProvider)[record.sessionId];
      try {
        await container
            .read(workoutMemosProvider.notifier)
            .put(
              record,
              feel: feel == null ? latest?.feel : feel(latest?.feel),
              note: note == null ? latest?.note : note(latest?.note),
            );
      } catch (_) {
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(saveFailedText)));
      }
    }

    return MemoEditor(
      config: config,
      feel: memo?.feel,
      note: memo?.note,
      onFeelChanged: (feel) =>
          change(ScaffoldMessenger.maybeOf(context), feel: (_) => feel),
      onEditNote: () async {
        final messenger = ScaffoldMessenger.maybeOf(context);
        final typed = await showCoFitTextInputSheet(
          context,
          title: l10n.memoNoteTitle,
          label: l10n.memoNoteLabel,
          initialValue: memo?.note ?? '',
          maxLength: config.noteMaxLength,
          validator: (value) =>
              value.length > config.noteMaxLength ? l10n.memoNoteTooLong : null,
        );
        if (typed != null) {
          await change(messenger, note: (_) => typed);
        }
      },
    );
  }
}
