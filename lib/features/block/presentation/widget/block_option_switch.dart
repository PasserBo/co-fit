import 'package:flutter/material.dart';

import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';

/// 屏蔽确认面板 / 举报面板里的一个可选项:文字 + 开关,整行可点。纯展示。
class BlockOptionSwitch extends StatelessWidget {
  const BlockOptionSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;

  /// null = 不可操作(提交中)。
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return MergeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: CoFitDimens.sizeMinTapTarget,
          ),
          child: Row(
            spacing: CoFitDimens.spacingMd,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                activeTrackColor: colors.primaryMain,
                activeThumbColor: colors.primaryOn,
                inactiveTrackColor: colors.bgOverlay,
                inactiveThumbColor: colors.textTertiary,
                trackOutlineColor: WidgetStatePropertyAll(colors.borderSubtle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
