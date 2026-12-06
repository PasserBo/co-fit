import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/entity/action_deck.dart';
import '../../domain/entity/action_template_card.dart';
import '../../domain/entity/official_deck.dart';
import '../../domain/playable_deck.dart';
import '../../provider/action_deck_repository_provider.dart';
import '../../provider/action_decks_provider.dart';
import '../action_template_usecase_provider.dart';
import '../deck_list_entries.dart';
import '../widget/deck_list_body.dart';

/// 房间换牌组弹层的「全部牌组」:和牌库「牌组」段一样的两部分(我的 / 官方),
/// 选一副就返回它的引用;关掉返回 null。
class AllDecksSheetView extends ConsumerWidget {
  const AllDecksSheetView({super.key});

  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (_) => const AllDecksSheetView(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final decks = ref.watch(actionDecksProvider).value ?? const <ActionDeck>[];
    final officialDecks =
        ref.watch(officialDecksProvider).value ?? const <OfficialDeck>[];
    final myNames = ref.watch(myDeckDisplayNamesProvider);
    final cards =
        ref.watch(templateCardsProvider).value ?? const <ActionTemplateCard>[];
    final cardsById = {for (final card in cards) card.id: card};
    DeckListEntry entryOf(PlayableDeck deck) =>
        deckListEntryOf(l10n, deck, cardsById: cardsById, myNames: myNames);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight:
            MediaQuery.sizeOf(context).height *
            CoFitDecor.sheetMaxHeightFraction,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CoFitDimens.spacingLg,
              CoFitDimens.spacingLg,
              CoFitDimens.spacingLg,
              0,
            ),
            child: Text(
              l10n.roomDeckSheetTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Flexible(
            child: DeckListBody(
              mine: [
                for (final deck in decks) entryOf(PlayableDeck.mine(deck)),
              ],
              official: [
                for (final deck in officialDecks)
                  entryOf(PlayableDeck.official(deck)),
              ],
              activeRef: ref.watch(activeDeckRefProvider),
              onDeckTap: (deckRef) => Navigator.of(context).pop(deckRef),
              showCreate: false,
            ),
          ),
        ],
      ),
    );
  }
}
