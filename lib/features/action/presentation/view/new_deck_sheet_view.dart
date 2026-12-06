import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/deck_traits.dart';
import '../../domain/entity/action_template_card.dart';
import '../../domain/entity/official_deck.dart';
import '../../provider/action_deck_repository_provider.dart';
import '../../provider/action_decks_provider.dart';
import '../action_template_usecase_provider.dart';
import '../deck_texts.dart';

/// 新建牌组的起点(redesign-deck-flows)。
sealed class NewDeckStart {
  const NewDeckStart();
}

/// 复制一副官方牌组。
class NewDeckFromOfficial extends NewDeckStart {
  const NewDeckFromOfficial(this.deck);

  final OfficialDeck deck;
}

/// 一张卡都没有的空白牌组。
class NewDeckBlank extends NewDeckStart {
  const NewDeckBlank();
}

/// 复制当前手牌那一副。
class NewDeckCopyHand extends NewDeckStart {
  const NewDeckCopyHand();
}

/// 「新建牌组」先选起点:从官方牌组 / 空白 / 复制当前手牌。
/// 选「从官方牌组」后在同一个弹层里列出官方牌组。关掉 = 不新建(返回 null)。
class NewDeckSheetView extends ConsumerStatefulWidget {
  const NewDeckSheetView({super.key});

  static Future<NewDeckStart?> show(BuildContext context) {
    return showModalBottomSheet<NewDeckStart>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (_) => const NewDeckSheetView(),
    );
  }

  @override
  ConsumerState<NewDeckSheetView> createState() => _NewDeckSheetViewState();
}

class _NewDeckSheetViewState extends ConsumerState<NewDeckSheetView> {
  bool _pickingOfficial = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(CoFitDimens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (_pickingOfficial)
                  SizedBox(
                    width: CoFitDimens.sizeMinTapTarget,
                    height: CoFitDimens.sizeMinTapTarget,
                    child: IconButton(
                      key: const ValueKey('new_deck_back'),
                      onPressed: () => setState(() => _pickingOfficial = false),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                  ),
                Expanded(
                  child: Text(
                    _pickingOfficial
                        ? l10n.actionDeckStartPickOfficial
                        : l10n.actionDeckStartTitle,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: CoFitFontWeights.heading,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: CoFitDimens.spacingMd),
            Flexible(
              child: _pickingOfficial
                  ? _buildOfficialList(context)
                  : _buildStarts(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStarts(BuildContext context) {
    final l10n = context.l10n;
    final hand = ref.watch(activePlayableDeckProvider);
    final handName = hand == null
        ? null
        : playableDeckNameText(
            l10n,
            hand,
            ref.watch(myDeckDisplayNamesProvider),
          );

    return ListView(
      shrinkWrap: true,
      children: [
        _StartRow(
          key: const ValueKey('new_deck_official'),
          icon: Icons.auto_awesome_rounded,
          title: l10n.actionDeckStartOfficial,
          subtitle: l10n.actionDeckStartOfficialHint,
          trailing: Icons.chevron_right_rounded,
          onTap: () => setState(() => _pickingOfficial = true),
        ),
        const SizedBox(height: CoFitDimens.spacingSm),
        _StartRow(
          key: const ValueKey('new_deck_blank'),
          icon: Icons.add_rounded,
          title: l10n.actionDeckStartBlank,
          subtitle: l10n.actionDeckStartBlankHint,
          onTap: () => Navigator.of(context).pop(const NewDeckBlank()),
        ),
        const SizedBox(height: CoFitDimens.spacingSm),
        _StartRow(
          key: const ValueKey('new_deck_copy_hand'),
          icon: Icons.content_copy_rounded,
          title: l10n.actionDeckStartCopyHand,
          subtitle: handName,
          onTap: hand == null
              ? null
              : () => Navigator.of(context).pop(const NewDeckCopyHand()),
        ),
      ],
    );
  }

  Widget _buildOfficialList(BuildContext context) {
    final l10n = context.l10n;
    final decks =
        ref.watch(officialDecksProvider).value ?? const <OfficialDeck>[];
    final cards =
        ref.watch(templateCardsProvider).value ?? const <ActionTemplateCard>[];
    final cardsById = {for (final card in cards) card.id: card};

    return ListView.separated(
      shrinkWrap: true,
      itemCount: decks.length,
      separatorBuilder: (_, _) => const SizedBox(height: CoFitDimens.spacingSm),
      itemBuilder: (context, index) {
        final deck = decks[index];
        final traits = deckTraitsOf(cardsOfDeck(deck.cardIds, cardsById));
        return _StartRow(
          key: ValueKey('new_deck_official_${deck.id}'),
          icon: Icons.style_rounded,
          title: deck.name,
          subtitle: [
            l10n.actionDeckCardCount(traits.cardCount),
            if (traits.cardCount > 0) deckTraitsText(l10n, traits),
          ].join(l10n.actionDeckTraitSeparator),
          onTap: traits.cardCount == 0
              ? null
              : () => Navigator.of(context).pop(NewDeckFromOfficial(deck)),
        );
      },
    );
  }
}

class _StartRow extends StatelessWidget {
  const _StartRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final IconData? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final enabled = onTap != null;

    return Opacity(
      opacity: enabled ? 1 : CoFitOpacities.disabledOn,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: CoFitDimens.sizeMinTapTarget,
          ),
          padding: const EdgeInsets.all(CoFitDimens.spacingMd),
          decoration: BoxDecoration(
            color: colors.bgDeep,
            borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
            border: Border.all(
              color: colors.borderSubtle,
              width: CoFitDimens.borderWidthHairline,
            ),
          ),
          child: Row(
            spacing: CoFitDimens.spacingMd,
            children: [
              Icon(
                icon,
                size: CoFitDimens.sizeCardIcon,
                color: colors.primaryMain,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: CoFitFontWeights.heading,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(
                        subtitle!,
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.textTertiary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              if (trailing != null) Icon(trailing, color: colors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}
