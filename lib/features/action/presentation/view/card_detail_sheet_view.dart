import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/cofit_confirm_sheet.dart';
import '../../domain/entity/action_deck.dart';
import '../../domain/entity/action_source.dart';
import '../../domain/entity/action_template_card.dart';
import '../../provider/action_deck_repository_provider.dart';
import '../../provider/action_decks_provider.dart';
import '../../provider/custom_card_providers.dart';
import '../action_template_usecase_provider.dart';
import '../card_prescription_text.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../avatar/presentation/motion_names.dart';
import '../../../avatar/presentation/widget/motion_preview_figure.dart';
import '../widget/action_type_style.dart';
import '../widget/card_face_preview.dart';
import '../widget/scene_tag_label.dart';
import 'custom_card_form_sheet_view.dart';

/// 卡片详情 sheet(#16b):大卡预览 + 「已加入 N 个牌组」+
/// 加入牌组(主 CTA)/ 编辑 / 删除(后两项仅自建卡;官方卡无此区)。
class CardDetailSheetView extends ConsumerWidget {
  const CardDetailSheetView({required this.card, super.key});

  final ActionTemplateCard card;

  static Future<void> show(
    BuildContext context, {
    required ActionTemplateCard card,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (_) => CardDetailSheetView(card: card),
    );
  }

  List<ActionDeck> _decksContaining(List<ActionDeck> decks) {
    return [
      for (final deck in decks)
        if (deck.cardIds.contains(card.id)) deck,
    ];
  }

  Future<void> _addToDeck(BuildContext context, WidgetRef ref) async {
    final decks = ref.read(actionDecksProvider).value ?? const <ActionDeck>[];
    if (decks.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.actionCardNoDecksYet)),
        );
      return;
    }
    final deck = await showModalBottomSheet<ActionDeck>(
      context: context,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (_) => _DeckPickerSheet(decks: decks, cardId: card.id),
    );
    if (deck == null || !context.mounted) {
      return;
    }
    // 写入期间 sheet 可能被关掉:await 之后经 container 刷新,不再用 ref。
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await container
          .read(updateDeckUsecaseProvider)
          .execute(deck.copyWith(cardIds: [...deck.cardIds, card.id]));
      container.invalidate(actionDecksProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(context.l10n.actionCardAddedToDeck(deck.name)),
            ),
          );
      }
    } catch (error) {
      debugPrint('card_detail_sheet_view.dart: $error');
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(context.l10n.actionCardAddToDeckFailed)),
          );
      }
    }
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final saved = await CustomCardFormSheetView.show(context, editing: card);
    if (saved == true && context.mounted) {
      // 详情里的旧数据已过期,直接收起。
      Navigator.of(context).pop();
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final decks = ref.read(actionDecksProvider).value ?? const <ActionDeck>[];
    final affected = _decksContaining(decks);
    final l10n = context.l10n;

    final confirmed = await showCoFitConfirmSheet(
      context,
      title: l10n.actionCardDeleteTitle(card.name),
      message: affected.isEmpty
          ? l10n.actionCardDeleteMessageNoDecks
          : l10n.actionCardDeleteMessageInDecks(
              affected.length,
              affected.map((d) => d.name).join(l10n.actionNameListSeparator),
            ),
      confirmLabel: l10n.commonDelete,
      danger: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    // 删除期间 sheet 可能被关掉:await 之后经 container 刷新,不再用 ref
    // (否则卡已删掉,牌库却还显示它)。
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await container
          .read(deleteCustomCardUsecaseProvider)
          .execute(cardId: card.id);
      container
        ..invalidate(templateCardsProvider)
        ..invalidate(actionDecksProvider);
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.actionCardDeleted(card.name))),
          );
      }
    } catch (error) {
      debugPrint('card_detail_sheet_view.dart: $error');
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.actionCardDeleteFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final decks = ref.watch(actionDecksProvider).value ?? const <ActionDeck>[];
    final containing = _decksContaining(decks);
    final isCustom = card.source == ActionSource.custom;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(CoFitDimens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 大卡:小人在卡面里做这张卡的动作(打出后朋友看到的就是它)。
            Center(
              child: CardFacePreview(
                name: card.name,
                type: card.type,
                durationSec: card.defaultDurationSec,
                motionId: card.motionId,
                figure: MotionPreviewFigure(
                  type: card.type,
                  motionId: card.motionId,
                  figureHeight: CoFitDimens.sizeFigureHero,
                ),
                intensityLabel: card.intensityLabel.isEmpty
                    ? null
                    : card.intensityLabel,
                amountsText: cardAmountsText(l10n, card.amounts),
                source: card.source,
                large: true,
              ),
            ),
            const SizedBox(height: CoFitDimens.spacingSm),
            Text(
              motionDisplayName(l10n, card.motionId) ??
                  l10n.actionCardMotionTypeDefault(card.type.labelOf(l10n)),
              textAlign: TextAlign.center,
              style: textTheme.labelSmall?.copyWith(color: colors.textTertiary),
            ),
            if (card.tags.isNotEmpty) ...[
              const SizedBox(height: CoFitDimens.spacingMd),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: CoFitDimens.spacingSm,
                runSpacing: CoFitDimens.spacingSm,
                children: [
                  for (final tag in card.tags)
                    SceneTagLabel(
                      key: ValueKey('card_detail_scene_${tag.key}'),
                      tag: tag,
                    ),
                ],
              ),
            ],
            const SizedBox(height: CoFitDimens.spacingMd),
            Text(
              containing.isEmpty
                  ? l10n.actionCardNotInAnyDeck
                  : l10n.actionCardInDecks(
                      containing.length,
                      containing.map((d) => d.name).join(' · '),
                    ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(color: colors.textTertiary),
            ),
            const SizedBox(height: CoFitDimens.spacingLg),
            SizedBox(
              height: CoFitDimens.sizeMinTapTarget,
              child: FilledButton(
                onPressed: () => _addToDeck(context, ref),
                child: Text(l10n.actionCardAddToDeck),
              ),
            ),
            if (isCustom) ...[
              const SizedBox(height: CoFitDimens.spacingSm),
              SizedBox(
                height: CoFitDimens.sizeMinTapTarget,
                child: OutlinedButton(
                  onPressed: () => _edit(context, ref),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.textPrimary,
                    side: BorderSide(
                      color: colors.borderStrong,
                      width: CoFitDimens.borderWidthHairline,
                    ),
                  ),
                  child: Text(l10n.actionCardEdit),
                ),
              ),
              const SizedBox(height: CoFitDimens.spacingSm),
              SizedBox(
                height: CoFitDimens.sizeMinTapTarget,
                child: TextButton(
                  onPressed: () => _delete(context, ref),
                  style: TextButton.styleFrom(
                    backgroundColor: colors.statusDanger.withValues(
                      alpha: CoFitOpacities.dangerFaint,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(CoFitDimens.radiusMd),
                      side: BorderSide(
                        color: colors.statusDanger.withValues(
                          alpha: CoFitOpacities.dangerBorder,
                        ),
                        width: CoFitDimens.borderWidthHairline,
                      ),
                    ),
                  ),
                  child: Text(
                    l10n.actionCardDelete,
                    style: TextStyle(
                      color: colors.statusDanger,
                      fontWeight: CoFitFontWeights.label,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DeckPickerSheet extends StatelessWidget {
  const _DeckPickerSheet({required this.decks, required this.cardId});

  final List<ActionDeck> decks;
  final String cardId;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(CoFitDimens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.actionCardPickDeckTitle,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: CoFitFontWeights.heading,
              ),
            ),
            const SizedBox(height: CoFitDimens.spacingMd),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: decks.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: CoFitDimens.spacingSm),
                itemBuilder: (context, index) {
                  final deck = decks[index];
                  final alreadyCount = deck.cardIds
                      .where((id) => id == cardId)
                      .length;
                  return GestureDetector(
                    onTap: () => Navigator.of(context).pop(deck),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.all(CoFitDimens.spacingMd),
                      decoration: BoxDecoration(
                        color: colors.bgDeep,
                        borderRadius: BorderRadius.circular(
                          CoFitDimens.radiusMd,
                        ),
                        border: Border.all(
                          color: colors.borderSubtle,
                          width: CoFitDimens.borderWidthHairline,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              deck.name,
                              style: textTheme.labelLarge?.copyWith(
                                fontWeight: CoFitFontWeights.heading,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            alreadyCount > 0
                                ? l10n.actionCardPickDeckAlreadyIn(alreadyCount)
                                : l10n.actionDeckCardCount(deck.cardIds.length),
                            style: textTheme.labelSmall?.copyWith(
                              color: alreadyCount > 0
                                  ? colors.primaryMain
                                  : colors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
