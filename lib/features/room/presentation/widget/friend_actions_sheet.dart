import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';

/// 在朋友面板里选了什么。
sealed class FriendAction {
  const FriendAction();
}

/// 加油:选了哪个表情(表情的键)。
class FriendCheerAction extends FriendAction {
  const FriendCheerAction(this.emojiKey);
  final String emojiKey;
}

/// 跟 TA 做这张卡。
class FriendFollowAction extends FriendAction {
  const FriendFollowAction();
}

/// 面板里的一个表情:键、画出来的字符、读屏时怎么念。
typedef FriendCheerOption = ({String key, String glyph, String label});

/// 点正在运动的朋友的小人出来的面板(change add-cheer / add-follow-card;
/// 无定稿设计,沿用房间菜单的底部弹层样式)。纯展示,选择以 Navigator.pop 返回。
///
/// - 一排表情 = 加油;[cheered] 时这张卡已经加过油,表情置灰不能点;
/// - [followCardName] 不为 null 时有「跟 TA 做」这张卡的按钮。
class FriendActionsSheet extends StatelessWidget {
  const FriendActionsSheet({
    required this.name,
    required this.cardName,
    required this.emojis,
    this.cheered = false,
    this.followCardName,
    super.key,
  });

  final String name;

  /// 朋友正在做的卡。
  final String cardName;
  final List<FriendCheerOption> emojis;
  final bool cheered;
  final String? followCardName;

  static Future<FriendAction?> show(
    BuildContext context, {
    required String name,
    required String cardName,
    required List<FriendCheerOption> emojis,
    bool cheered = false,
    String? followCardName,
  }) {
    return showModalBottomSheet<FriendAction>(
      context: context,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (_) => FriendActionsSheet(
        name: name,
        cardName: cardName,
        emojis: emojis,
        cheered: cheered,
        followCardName: followCardName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final follow = followCardName;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(CoFitDimens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: CoFitFontWeights.heading,
              ),
            ),
            if (cardName.isNotEmpty) ...[
              const SizedBox(height: CoFitDimens.spacingXs),
              Text(
                l10n.cheerSheetDoing(cardName),
                key: const ValueKey('friend_sheet_card'),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: CoFitDimens.spacingLg),
            Text(
              cheered ? l10n.cheerAlreadySent : l10n.cheerRowLabel,
              key: const ValueKey('friend_sheet_cheer_label'),
              style: textTheme.labelSmall?.copyWith(color: colors.textTertiary),
            ),
            const SizedBox(height: CoFitDimens.spacingSm),
            Opacity(
              opacity: cheered ? CoFitOpacities.disabledFill : 1,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final emoji in emojis)
                    _EmojiButton(
                      option: emoji,
                      onTap: cheered
                          ? null
                          : () => Navigator.of(
                              context,
                            ).pop(FriendCheerAction(emoji.key)),
                    ),
                ],
              ),
            ),
            if (follow != null) ...[
              const SizedBox(height: CoFitDimens.spacingLg),
              FilledButton(
                key: const ValueKey('friend_sheet_follow'),
                onPressed: () =>
                    Navigator.of(context).pop(const FriendFollowAction()),
                child: Text(
                  l10n.followAction(follow),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmojiButton extends StatelessWidget {
  const _EmojiButton({required this.option, required this.onTap});

  final FriendCheerOption option;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: option.label,
      child: GestureDetector(
        key: ValueKey('friend_sheet_emoji_${option.key}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: CoFitDimens.sizeMinTapTarget,
          height: CoFitDimens.sizeMinTapTarget,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.bgOverlay,
            border: Border.all(
              color: colors.borderSubtle,
              width: CoFitDimens.borderWidthHairline,
            ),
          ),
          child: ExcludeSemantics(
            // 大字号下表情缩小,不撑破圆形按钮。
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                option.glyph,
                style: const TextStyle(fontSize: CoFitDimens.sizeCheerGlyph),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
