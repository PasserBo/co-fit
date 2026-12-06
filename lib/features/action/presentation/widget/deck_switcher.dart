import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';

/// 收起态牌组 chip(#6b 左下):当前牌组名 + ▾ 圆钮,点击开/收下拉。
class DeckChip extends StatelessWidget {
  const DeckChip({
    required this.deckName,
    required this.open,
    required this.onTap,
    super.key,
  });

  final String deckName;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: CoFitDimens.spacingSm,
        children: [
          Text(
            deckName,
            style: textTheme.labelLarge?.copyWith(color: colors.primaryMain),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          AnimatedRotation(
            duration: kThemeAnimationDuration,
            turns: open ? 0.5 : 0,
            child: Container(
              width: CoFitDimens.sizeDockItem,
              height: CoFitDimens.sizeDockItem,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primarySubtle,
                border: Border.all(
                  color: colors.primaryBorder,
                  width: CoFitDimens.borderWidthHairline,
                ),
              ),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: CoFitDimens.sizeCardIcon,
                color: colors.primaryMain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 换牌组弹层里的一副牌组(纯数据,由房间页算好)。
class DeckSwitcherEntry {
  const DeckSwitcherEntry({
    required this.ref,
    required this.name,
    required this.cardCount,
    this.isOfficial = false,
  });

  /// 我的牌组 id,或 `official:<id>`。
  final String ref;
  final String name;
  final int cardCount;

  /// 官方牌组不能直接改:「编辑」写成「复制并编辑」。
  final bool isOfficial;
}

/// 房间的换牌组弹层(redesign-deck-flows §4.6):
/// 正在用的那副(带「编辑」——官方牌组是「复制并编辑」——和「详情」)+ 最近用过(最多 3 副,我的和官方混排)
/// + 「全部牌组」。悬浮在场景之上,不挤压布局(由外部用 Stack/Positioned 放置)。
class DeckPopover extends StatelessWidget {
  const DeckPopover({
    required this.current,
    required this.recent,
    required this.onSelect,
    required this.onEditCurrent,
    required this.onDetailCurrent,
    required this.onSeeAll,
    super.key,
  });

  /// null = 手牌还没读到。
  final DeckSwitcherEntry? current;

  /// 最近用过(不含正在用的),最近的在前,最多 3 副。
  final List<DeckSwitcherEntry> recent;
  final ValueChanged<String> onSelect;
  final VoidCallback onEditCurrent;
  final VoidCallback onDetailCurrent;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final current = this.current;

    Widget label(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(
        CoFitDimens.spacingMd,
        CoFitDimens.spacingSm,
        CoFitDimens.spacingMd,
        0,
      ),
      child: Text(
        text,
        style: textTheme.labelSmall?.copyWith(color: colors.textTertiary),
      ),
    );

    return Container(
      width: CoFitDimens.sizePopoverWidth,
      padding: const EdgeInsets.all(CoFitDimens.spacingXs),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusLg),
        border: Border.all(
          color: colors.borderStrong,
          width: CoFitDimens.borderWidthHairline,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (current != null) ...[
            label(l10n.roomDeckInUseLabel),
            Container(
              margin: const EdgeInsets.only(top: CoFitDimens.spacingXs),
              padding: const EdgeInsets.fromLTRB(
                CoFitDimens.spacingMd,
                CoFitDimens.spacingSm,
                CoFitDimens.spacingXs,
                0,
              ),
              decoration: BoxDecoration(
                color: colors.primarySubtle,
                borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    current.name,
                    key: const ValueKey('deck_popover_current'),
                    style: textTheme.labelLarge?.copyWith(
                      color: colors.primaryMain,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Wrap(
                    children: [
                      _SmallAction(
                        key: const ValueKey('deck_popover_edit'),
                        text: current.isOfficial
                            ? l10n.actionDeckCopyAndEdit
                            : l10n.roomDeckEdit,
                        onTap: onEditCurrent,
                      ),
                      _SmallAction(
                        key: const ValueKey('deck_popover_detail'),
                        text: l10n.roomDeckDetail,
                        onTap: onDetailCurrent,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          if (recent.isNotEmpty) ...[
            label(l10n.roomDeckRecentLabel),
            for (final deck in recent)
              _DeckRow(
                key: ValueKey('deck_popover_recent_${deck.ref}'),
                deck: deck,
                onTap: () => onSelect(deck.ref),
              ),
          ],
          GestureDetector(
            key: const ValueKey('deck_popover_all'),
            onTap: onSeeAll,
            behavior: HitTestBehavior.opaque,
            child: Container(
              margin: const EdgeInsets.only(top: CoFitDimens.spacingXs),
              constraints: const BoxConstraints(
                minHeight: CoFitDimens.sizeMinTapTarget,
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: colors.borderStrong,
                    width: CoFitDimens.borderWidthHairline,
                  ),
                ),
              ),
              child: Text(
                l10n.actionDeckSwitcherSeeAll,
                textAlign: TextAlign.center,
                style: textTheme.labelMedium?.copyWith(
                  color: colors.textTertiary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallAction extends StatelessWidget {
  const _SmallAction({required this.text, required this.onTap, super.key});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: colors.primaryMain,
        minimumSize: const Size(
          CoFitDimens.sizeMinTapTarget,
          CoFitDimens.sizeMinTapTarget,
        ),
        padding: const EdgeInsets.symmetric(horizontal: CoFitDimens.spacingSm),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(text),
    );
  }
}

class _DeckRow extends StatelessWidget {
  const _DeckRow({required this.deck, required this.onTap, super.key});

  final DeckSwitcherEntry deck;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: CoFitDimens.sizeMinTapTarget,
        ),
        padding: const EdgeInsets.symmetric(horizontal: CoFitDimens.spacingMd),
        child: Row(
          children: [
            Expanded(
              child: Text(
                deck.name,
                style: textTheme.labelLarge?.copyWith(
                  color: colors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              context.l10n.actionDeckCardCount(deck.cardCount),
              style: textTheme.labelSmall?.copyWith(color: colors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}
