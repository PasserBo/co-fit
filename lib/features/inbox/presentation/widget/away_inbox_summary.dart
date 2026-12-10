import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';

/// 「你不在时」的内容(纯展示):标题 + 最近几条(每条一句话)+「还有 N 条」+「知道了」。
class AwayInboxSummary extends StatelessWidget {
  const AwayInboxSummary({
    required this.lines,
    required this.moreCount,
    required this.onDismiss,
    super.key,
  });

  /// 要列出来的几句话,新的在前。
  final List<String> lines;

  /// 没列出来的还有几条;0 = 不写这一句。
  final int moreCount;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.inboxTitle,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.textTertiary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              for (var i = 0; i < lines.length; i++)
                Padding(
                  padding: const EdgeInsets.only(top: CoFitDimens.spacingXs),
                  child: Text(
                    lines[i],
                    key: ValueKey('away_inbox_line_$i'),
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              if (moreCount > 0)
                Padding(
                  padding: const EdgeInsets.only(top: CoFitDimens.spacingXs),
                  child: Text(
                    l10n.inboxMore(moreCount),
                    key: const ValueKey('away_inbox_more'),
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: CoFitDimens.spacingSm),
        TextButton(
          key: const ValueKey('away_inbox_dismiss'),
          onPressed: onDismiss,
          style: TextButton.styleFrom(
            foregroundColor: colors.primaryMain,
            minimumSize: const Size(
              CoFitDimens.sizeMinTapTarget,
              CoFitDimens.sizeMinTapTarget,
            ),
          ),
          child: Text(l10n.inboxDismiss),
        ),
      ],
    );
  }
}
