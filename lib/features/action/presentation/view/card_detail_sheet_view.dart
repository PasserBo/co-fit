import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../mastery/presentation/view/card_mastery_section_view.dart';
import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/cofit_confirm_sheet.dart';
import '../../domain/deck_card_edit.dart';
import '../../domain/deck_ref.dart';
import '../../domain/entity/action_deck.dart';
import '../../domain/entity/action_source.dart';
import '../../domain/entity/action_template_card.dart';
import '../../domain/entity/official_deck.dart';
import '../../domain/playable_deck.dart';
import '../../provider/action_deck_repository_provider.dart';
import '../../provider/action_decks_provider.dart';
import '../../provider/custom_card_providers.dart';
import '../action_template_usecase_provider.dart';
import '../card_prescription_text.dart';
import '../deck_flows.dart';
import '../deck_texts.dart';
import '../../../avatar/presentation/motion_names.dart';
import '../../../avatar/presentation/widget/motion_preview_figure.dart';
import '../widget/action_type_style.dart';
import '../widget/card_face_preview.dart';
import '../widget/scene_tag_label.dart';
import 'custom_card_form_sheet_view.dart';

/// 卡片详情 sheet(#16b;redesign-deck-flows §4.3):大卡预览 +
/// 「在我的哪些牌组里」(点一下加进 / 拿出,最后一行新建一副并加入)+
/// 「收录在官方牌组」(点名字进牌组详情)+ 从手牌打开时的「从这副牌组拿掉」+
/// 自建卡的编辑 / 删除。
class CardDetailSheetView extends ConsumerStatefulWidget {
  const CardDetailSheetView({
    required this.card,
    this.fromHand = false,
    super.key,
  });

  final ActionTemplateCard card;

  /// 从房间手牌里长按打开:手牌是我的牌组时多一个「从这副牌组拿掉」。
  final bool fromHand;

  /// [from] 是从哪儿打开的(埋点 `source`:牌库 / 牌组详情 / 组牌页 / 手牌)。
  static Future<void> show(
    BuildContext context, {
    required ActionTemplateCard card,
    required String from,
    bool fromHand = false,
  }) {
    DeckFlows.log(context, AnalyticsEvents.cardDetailOpened, {
      AnalyticsEvents.pSource: from,
    });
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
      builder: (_) => CardDetailSheetView(card: card, fromHand: fromHand),
    );
  }

  @override
  ConsumerState<CardDetailSheetView> createState() =>
      _CardDetailSheetViewState();
}

class _CardDetailSheetViewState extends ConsumerState<CardDetailSheetView> {
  /// 勾选后还没从服务端刷新回来的牌组卡(deckId → cardIds),界面先按它显示。
  final Map<String, List<String>> _optimistic = {};

  ActionTemplateCard get card => widget.card;

  List<ActionDeck> _decksContaining(List<ActionDeck> decks) {
    return [
      for (final deck in decks)
        if (deck.cardIds.contains(card.id)) deck,
    ];
  }

  ActionDeck _withOptimistic(ActionDeck deck) {
    final cardIds = _optimistic[deck.id];
    return cardIds == null ? deck : deck.copyWith(cardIds: cardIds);
  }

  Future<void> _toggle(ActionDeck deck, String deckName) async {
    final current = _withOptimistic(deck);
    final adding = !current.cardIds.contains(card.id);
    setState(() {
      _optimistic[deck.id] = cardIdsWithToggled(current.cardIds, card.id);
    });
    final ok = await DeckFlows.toggleCard(context, current, card.id);
    if (!mounted) {
      return;
    }
    if (!ok) {
      setState(() => _optimistic.remove(deck.id));
      return;
    }
    DeckFlows.log(context, AnalyticsEvents.deckCardToggled, {
      AnalyticsEvents.pSource: AnalyticsEvents.sourceCardDetail,
      AnalyticsEvents.pAdded: AnalyticsEvents.flag(adding),
    });
    final l10n = context.l10n;
    DeckFlows.toast(
      context,
      adding
          ? l10n.actionCardAddedToDeck(deckName)
          : l10n.actionCardRemovedFromDeck(deckName),
    );
  }

  /// 「从这副牌组拿掉」正在保存:连点只算一次。
  bool _removing = false;

  Future<void> _removeFromHand(ActionDeck deck, String deckName) async {
    if (_removing) {
      return;
    }
    _removing = true;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final bool ok;
    try {
      ok = await DeckFlows.saveCards(
        context,
        deck,
        cardIdsWithout(deck.cardIds, card.id),
      );
    } finally {
      _removing = false;
    }
    if (ok) {
      unawaited(
        container
            .read(analyticsTrackerProvider)
            .log(AnalyticsEvents.deckCardToggled, {
              AnalyticsEvents.pSource: AnalyticsEvents.sourceHand,
              AnalyticsEvents.pAdded: 0,
            }),
      );
      // 保存期间用户可能已经把面板划掉了:只关自己,不能关到下面的页面。
      if (mounted) {
        Navigator.of(context).pop();
      }
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.actionCardRemovedFromDeck(deckName))),
        );
    }
  }

  Future<void> _edit() async {
    final saved = await CustomCardFormSheetView.show(context, editing: card);
    if (saved == true && mounted) {
      // 详情里的旧数据已过期,直接收起。
      Navigator.of(context).pop();
    }
  }

  Future<void> _delete() async {
    final decks = ref.read(actionDecksProvider).value ?? const <ActionDeck>[];
    final affected = _decksContaining(decks);
    final l10n = context.l10n;
    final myNames = ref.read(myDeckDisplayNamesProvider);

    final confirmed = await showCoFitConfirmSheet(
      context,
      title: l10n.actionCardDeleteTitle(card.name),
      message: affected.isEmpty
          ? l10n.actionCardDeleteMessageNoDecks
          : l10n.actionCardDeleteMessageInDecks(
              affected.length,
              affected
                  .map(
                    (d) => playableDeckNameText(
                      l10n,
                      PlayableDeck.mine(d),
                      myNames,
                    ),
                  )
                  .join(l10n.actionNameListSeparator),
            ),
      confirmLabel: l10n.commonDelete,
      danger: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed != true || !mounted) {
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
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.actionCardDeleted(card.name))),
          );
      }
    } catch (error) {
      debugPrint('card_detail_sheet_view.dart: $error');
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.actionCardDeleteFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final decks = ref.watch(actionDecksProvider).value ?? const <ActionDeck>[];
    final officialDecks =
        ref.watch(officialDecksProvider).value ?? const <OfficialDeck>[];
    final myNames = ref.watch(myDeckDisplayNamesProvider);
    final hand = widget.fromHand ? ref.watch(activePlayableDeckProvider) : null;
    final handMine = hand?.mine;
    final isCustom = card.source == ActionSource.custom;
    final inOfficial = [
      for (final deck in officialDecks)
        if (deck.cardIds.contains(card.id)) deck,
    ];
    String nameOfMine(ActionDeck deck) =>
        playableDeckNameText(l10n, PlayableDeck.mine(deck), myNames);

    return SafeArea(
      child: SingleChildScrollView(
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
            // 我和这张卡:档位、做过几次、到下一档还差几次(add-card-mastery)。
            Padding(
              padding: const EdgeInsets.only(top: CoFitDimens.spacingMd),
              child: CardMasterySectionView(cardId: card.id),
            ),
            if (handMine != null && handMine.cardIds.contains(card.id)) ...[
              const SizedBox(height: CoFitDimens.spacingLg),
              SizedBox(
                height: CoFitDimens.sizeMinTapTarget,
                child: OutlinedButton.icon(
                  key: const ValueKey('card_detail_remove_from_hand'),
                  onPressed: () =>
                      _removeFromHand(handMine, nameOfMine(handMine)),
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  label: Text(l10n.actionCardRemoveFromHand),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.textPrimary,
                    side: BorderSide(
                      color: colors.borderStrong,
                      width: CoFitDimens.borderWidthHairline,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: CoFitDimens.spacingLg),
            _SectionTitle(l10n.actionCardInMyDecksTitle),
            for (final deck in decks)
              _DeckCheckRow(
                key: ValueKey('card_detail_deck_${deck.id}'),
                name: nameOfMine(deck),
                checked: _withOptimistic(deck).cardIds.contains(card.id),
                onTap: () => _toggle(deck, nameOfMine(deck)),
              ),
            _DeckCheckRow(
              key: const ValueKey('card_detail_new_deck'),
              name: l10n.actionCardNewDeckWithCard,
              leading: Icons.add_rounded,
              onTap: () => DeckFlows.createWithCard(context, card.id),
            ),
            if (inOfficial.isNotEmpty) ...[
              const SizedBox(height: CoFitDimens.spacingMd),
              _SectionTitle(l10n.actionCardInOfficialDecks),
              Wrap(
                spacing: CoFitDimens.spacingSm,
                children: [
                  for (final deck in inOfficial)
                    TextButton(
                      key: ValueKey('card_detail_official_${deck.id}'),
                      onPressed: () => DeckFlows.openDetail(
                        context,
                        officialDeckRef(deck.id),
                      ),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          CoFitDimens.sizeMinTapTarget,
                          CoFitDimens.sizeMinTapTarget,
                        ),
                      ),
                      child: Text(deck.name),
                    ),
                ],
              ),
            ],
            if (isCustom) ...[
              const SizedBox(height: CoFitDimens.spacingLg),
              SizedBox(
                height: CoFitDimens.sizeMinTapTarget,
                child: OutlinedButton(
                  onPressed: _edit,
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
                  onPressed: _delete,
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: CoFitDimens.spacingXs),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(color: colors.textSecondary),
      ),
    );
  }
}

/// 「在我的哪些牌组里」的一行:名字 + 勾;或「新建一副并加入」([leading] 图标)。
class _DeckCheckRow extends StatelessWidget {
  const _DeckCheckRow({
    required this.name,
    required this.onTap,
    this.checked = false,
    this.leading,
    super.key,
  });

  final String name;
  final bool checked;
  final IconData? leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      checked: leading == null ? checked : null,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: CoFitDimens.sizeMinTapTarget,
          ),
          child: Row(
            spacing: CoFitDimens.spacingMd,
            children: [
              Icon(
                leading ??
                    (checked
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded),
                color: leading != null || checked
                    ? colors.primaryMain
                    : colors.textTertiary,
              ),
              Expanded(
                child: Text(
                  name,
                  style: textTheme.labelLarge?.copyWith(
                    color: leading != null
                        ? colors.primaryMain
                        : colors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
