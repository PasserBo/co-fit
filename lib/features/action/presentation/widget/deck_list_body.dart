import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/dashed_border.dart';
import '../../domain/entity/action_type.dart';
import 'action_type_style.dart';

/// 牌组行 ⋯ 菜单动作(#15a popover;只有我的牌组有)。
enum DeckMenuAction { setActive, rename, delete }

/// 牌组段的一行(纯数据,由页面按牌组与卡算好)。
class DeckListEntry {
  const DeckListEntry({
    required this.ref,
    required this.name,
    required this.cardCount,
    this.traits = '',
    this.accentType,
  });

  /// 我的牌组 id,或 `official:<id>`(点行、菜单回调都回传它)。
  final String ref;
  final String name;

  /// 能关联到的卡的张数。
  final int cardCount;

  /// 性格一行(共有场景 · 约几分钟);空串 = 不显示。
  final String traits;

  /// 叠牌缩略的牌面颜色(第一张卡的类型);null = 空组。
  final ActionType? accentType;
}

/// 牌库「牌组」段(redesign-deck-flows):上面是我的牌组(⋯ 菜单、新建),
/// 我的牌组为空时给出起点说明;下面是官方牌组(只读,点进详情)。
/// 正在用的那一副(我的或官方)带「使用中」。
/// 纯展示:点行、菜单、新建全部经回调交给外部。
class DeckListBody extends StatelessWidget {
  const DeckListBody({
    required this.mine,
    this.official = const <DeckListEntry>[],
    this.activeRef,
    this.onDeckTap,
    this.onMyDeckMenuAction,
    this.onCreateDeck,
    this.showCreate = true,
    this.padding = const EdgeInsets.all(CoFitDimens.spacingLg),
    super.key,
  });

  final List<DeckListEntry> mine;
  final List<DeckListEntry> official;
  final String? activeRef;
  final ValueChanged<String>? onDeckTap;
  final void Function(String ref, DeckMenuAction action)? onMyDeckMenuAction;
  final VoidCallback? onCreateDeck;

  /// false = 不显示「新建牌组」(房间的「全部牌组」只用来选)。
  final bool showCreate;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    Widget row(DeckListEntry entry, {required bool isOfficial}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: CoFitDimens.spacingSm),
        child: _DeckRow(
          key: ValueKey('deck_row_${entry.ref}'),
          entry: entry,
          isActive: entry.ref == activeRef,
          onTap: onDeckTap == null ? null : () => onDeckTap!(entry.ref),
          onMenuAction: isOfficial || onMyDeckMenuAction == null
              ? null
              : (action) => onMyDeckMenuAction!(entry.ref, action),
          showMenu: !isOfficial && onMyDeckMenuAction != null,
        ),
      );
    }

    return ListView(
      padding: padding,
      children: [
        _SectionTitle(l10n.actionDeckSectionMine),
        if (mine.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: CoFitDimens.spacingMd),
            child: Text(
              l10n.actionDeckMineEmptyHint,
              key: const ValueKey('deck_mine_empty'),
              style: textTheme.bodySmall?.copyWith(color: colors.textTertiary),
            ),
          ),
        for (final entry in mine) row(entry, isOfficial: false),
        if (showCreate) _CreateDeckRow(onTap: onCreateDeck),
        if (official.isNotEmpty) ...[
          const SizedBox(height: CoFitDimens.spacingXl),
          _SectionTitle(l10n.actionDeckSectionOfficial),
          for (final entry in official) row(entry, isOfficial: true),
        ],
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: CoFitDimens.spacingSm),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(color: colors.textSecondary),
      ),
    );
  }
}

class _DeckRow extends StatelessWidget {
  const _DeckRow({
    required this.entry,
    required this.isActive,
    required this.showMenu,
    this.onTap,
    this.onMenuAction,
    super.key,
  });

  final DeckListEntry entry;
  final bool isActive;
  final bool showMenu;
  final VoidCallback? onTap;
  final ValueChanged<DeckMenuAction>? onMenuAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final isEmptyDeck = entry.cardCount == 0;
    final meta = isEmptyDeck
        ? l10n.actionDeckRowEmpty
        : [
            l10n.actionDeckCardCount(entry.cardCount),
            if (entry.traits.isNotEmpty) entry.traits,
          ].join(l10n.actionDeckTraitSeparator);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: CoFitDimens.spacingMd,
          vertical: CoFitDimens.spacingMd,
        ),
        decoration: BoxDecoration(
          color: colors.bgSurface,
          borderRadius: BorderRadius.circular(CoFitDimens.radiusLg),
          border: Border.all(
            color: isActive ? colors.primaryBorder : colors.borderSubtle,
            width: CoFitDimens.borderWidthHairline,
          ),
        ),
        child: Row(
          spacing: CoFitDimens.spacingMd,
          children: [
            _DeckStack(
              accent: entry.accentType?.mainOf(colors) ?? colors.statusIdle,
              isEmpty: isEmptyDeck,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          entry.name,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: CoFitFontWeights.heading,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isActive) ...[
                        const SizedBox(width: CoFitDimens.spacingSm),
                        const _ActiveBadge(),
                      ],
                    ],
                  ),
                  const SizedBox(height: CoFitDimens.spacingXs / 2),
                  Text(
                    meta,
                    style: textTheme.bodySmall?.copyWith(
                      color: isEmptyDeck
                          ? colors.statusPaused
                          : colors.textTertiary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (showMenu)
              _DeckMenuButton(onMenuAction: onMenuAction)
            else
              SizedBox(
                width: CoFitDimens.sizeMinTapTarget,
                height: CoFitDimens.sizeMinTapTarget,
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: colors.textTertiary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ActiveBadge extends StatelessWidget {
  const _ActiveBadge();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CoFitDimens.spacingXs,
        vertical: CoFitDimens.spacingXs / 2,
      ),
      decoration: BoxDecoration(
        color: colors.primarySubtle,
        borderRadius: BorderRadius.circular(CoFitDimens.radiusSm),
        border: Border.all(
          color: colors.primaryBorder,
          width: CoFitDimens.borderWidthHairline,
        ),
      ),
      child: Text(
        context.l10n.actionDeckActiveBadge,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colors.primaryMain,
          fontWeight: CoFitFontWeights.label,
        ),
      ),
    );
  }
}

class _DeckMenuButton extends StatelessWidget {
  const _DeckMenuButton({this.onMenuAction});

  final ValueChanged<DeckMenuAction>? onMenuAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;

    return SizedBox(
      width: CoFitDimens.sizeMinTapTarget,
      height: CoFitDimens.sizeMinTapTarget,
      child: PopupMenuButton<DeckMenuAction>(
        enabled: onMenuAction != null,
        onSelected: onMenuAction,
        color: colors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
          side: BorderSide(
            color: colors.borderStrong,
            width: CoFitDimens.borderWidthHairline,
          ),
        ),
        icon: Icon(Icons.more_horiz_rounded, color: colors.textTertiary),
        itemBuilder: (context) => [
          PopupMenuItem(
            value: DeckMenuAction.setActive,
            child: Text(
              context.l10n.actionDeckMenuSetActive,
              style: TextStyle(color: colors.textPrimary),
            ),
          ),
          PopupMenuItem(
            value: DeckMenuAction.rename,
            child: Text(
              context.l10n.actionDeckMenuRename,
              style: TextStyle(color: colors.textPrimary),
            ),
          ),
          PopupMenuItem(
            value: DeckMenuAction.delete,
            child: Text(
              context.l10n.actionDeckMenuDelete,
              style: TextStyle(color: colors.statusDanger),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateDeckRow extends StatelessWidget {
  const _CreateDeckRow({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DashedBorder(
        color: colors.primaryBorder,
        radius: CoFitDimens.radiusLg,
        child: Container(
          padding: const EdgeInsets.all(CoFitDimens.spacingMd),
          decoration: BoxDecoration(
            color: colors.primaryMain.withValues(alpha: CoFitOpacities.faint),
            borderRadius: BorderRadius.circular(CoFitDimens.radiusLg),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: CoFitDimens.spacingSm,
            children: [
              Container(
                width: CoFitDimens.sizeCheckBadge,
                height: CoFitDimens.sizeCheckBadge,
                decoration: BoxDecoration(
                  color: colors.primaryMain,
                  borderRadius: BorderRadius.circular(CoFitDimens.radiusSm),
                ),
                child: Icon(
                  Icons.add,
                  size: CoFitDimens.sizeCardIcon,
                  color: colors.primaryOn,
                ),
              ),
              Text(
                context.l10n.actionDeckNew,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: CoFitFontWeights.heading,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 叠牌缩略:两张中性「牌背」+ 一张主色牌面;空组时牌面为虚线占位(#15a)。
class _DeckStack extends StatelessWidget {
  const _DeckStack({required this.accent, this.isEmpty = false});

  final Color accent;
  final bool isEmpty;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;

    const cardW = CoFitDimens.sizeDeckStackCardWidth;
    const cardH = CoFitDimens.sizeDeckStackCardHeight;
    const slackX = CoFitDimens.sizeDeckStackWidth - cardW;
    const slackY = CoFitDimens.sizeDeckStackHeight - cardH;

    Widget miniCard(Color color, double tiltDeg) {
      return Transform.rotate(
        angle: tiltDeg * math.pi / 180,
        child: Container(
          width: cardW,
          height: cardH,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(CoFitDimens.radiusXs),
          ),
        ),
      );
    }

    final frontCard = isEmpty
        ? DashedBorder(
            color: colors.borderStrong,
            radius: CoFitDimens.radiusXs,
            strokeWidth: CoFitDimens.borderWidthHairline,
            child: const SizedBox(width: cardW, height: cardH),
          )
        : miniCard(accent, 0);

    return SizedBox(
      width: CoFitDimens.sizeDeckStackWidth,
      height: CoFitDimens.sizeDeckStackHeight,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: slackY / 2,
            child: miniCard(
              colors.borderSubtle,
              CoFitDecor.deckStackTiltBackDeg,
            ),
          ),
          Positioned(
            left: slackX / 2,
            top: slackY / 4,
            child: miniCard(
              colors.borderStrong,
              CoFitDecor.deckStackTiltMidDeg,
            ),
          ),
          Positioned(left: slackX, top: 0, child: frontCard),
        ],
      ),
    );
  }
}
