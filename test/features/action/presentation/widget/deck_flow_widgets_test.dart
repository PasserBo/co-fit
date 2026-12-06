import 'package:cofit/core/theme/cofit_colors.dart';
import 'package:cofit/features/action/domain/card_source_filter.dart';
import 'package:cofit/features/action/domain/entity/action_source.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/presentation/widget/card_fan.dart';
import 'package:cofit/features/action/presentation/widget/deck_switcher.dart';
import 'package:cofit/features/action/presentation/widget/library_tab_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// redesign-deck-flows 里改过的纯展示组件:房间换牌组弹层、牌库来源筛选、手牌长按。

ActionTemplateCard _card(
  String id, {
  ActionSource source = ActionSource.official,
}) => ActionTemplateCard(
  id: id,
  name: id,
  type: ActionType.strength,
  rawType: 'strength',
  source: source,
  ablyActionId: id,
  defaultDurationSec: 60,
);

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        brightness: Brightness.dark,
      ).copyWith(extensions: [CoFitColors.dark]),
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('DeckPopover', () {
    testWidgets('正在用的 + 最近用过 + 全部牌组,点哪副回传引用', (tester) async {
      final selected = <String>[];
      var edited = 0;
      var detailed = 0;
      var all = 0;
      await _pump(
        tester,
        DeckPopover(
          current: const DeckSwitcherEntry(ref: 'd1', name: '晚上', cardCount: 3),
          recent: const [
            DeckSwitcherEntry(
              ref: 'official:move',
              name: '随手动一动',
              cardCount: 5,
            ),
          ],
          onSelect: selected.add,
          onEditCurrent: () => edited++,
          onDetailCurrent: () => detailed++,
          onSeeAll: () => all++,
        ),
      );

      expect(find.text('正在用'), findsOneWidget);
      expect(find.text('最近用过'), findsOneWidget);
      expect(find.text('晚上'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('deck_popover_recent_official:move')),
      );
      await tester.tap(find.byKey(const ValueKey('deck_popover_edit')));
      await tester.tap(find.byKey(const ValueKey('deck_popover_detail')));
      await tester.tap(find.byKey(const ValueKey('deck_popover_all')));
      expect(selected, ['official:move']);
      expect((edited, detailed, all), (1, 1, 1));
    });

    testWidgets('没有最近用过时不显示那一段', (tester) async {
      await _pump(
        tester,
        DeckPopover(
          current: const DeckSwitcherEntry(ref: 'd1', name: '晚上', cardCount: 3),
          recent: const [],
          onSelect: (_) {},
          onEditCurrent: () {},
          onDetailCurrent: () {},
          onSeeAll: () {},
        ),
      );

      expect(find.text('最近用过'), findsNothing);
      expect(find.byKey(const ValueKey('deck_popover_all')), findsOneWidget);
    });
    testWidgets('正在用的是官方牌组时,「编辑」写成「复制并编辑」', (tester) async {
      await _pump(
        tester,
        DeckPopover(
          current: const DeckSwitcherEntry(
            ref: 'official:move',
            name: '随手动一动',
            cardCount: 5,
            isOfficial: true,
          ),
          recent: const [],
          onSelect: (_) {},
          onEditCurrent: () {},
          onDetailCurrent: () {},
          onSeeAll: () {},
        ),
      );

      expect(find.text('复制并编辑'), findsOneWidget);
      expect(find.text('编辑'), findsNothing);
    });
  });

  group('牌库来源筛选', () {
    final cards = [_card('官方卡'), _card('自建卡', source: ActionSource.custom)];

    testWidgets('只看我做的', (tester) async {
      await _pump(
        tester,
        LibraryTabBody(
          cards: cards,
          source: CardSourceFilter.mine,
          onSourceChanged: (_) {},
        ),
      );

      expect(find.text('自建卡'), findsOneWidget);
      expect(find.text('官方卡'), findsNothing);
    });

    testWidgets('点筛选项回传,没给回调就不显示筛选条', (tester) async {
      final changes = <CardSourceFilter>[];
      await _pump(
        tester,
        LibraryTabBody(cards: cards, onSourceChanged: changes.add),
      );
      await tester.tap(find.byKey(const ValueKey('library_source_official')));
      expect(changes, [CardSourceFilter.official]);

      await _pump(tester, LibraryTabBody(cards: cards));
      expect(
        find.byKey(const ValueKey('library_source_official')),
        findsNothing,
      );
    });
  });

  testWidgets('长按手牌里的卡回传这张卡', (tester) async {
    final pressed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          brightness: Brightness.dark,
        ).copyWith(extensions: [CoFitColors.dark]),
        home: Scaffold(
          body: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: CardFan(
                  cards: [_card('c0'), _card('c1'), _card('c2')],
                  focused: false,
                  centerIndex: 1,
                  onLongPressCard: (card) => pressed.add(card.id),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('c1'));
    await tester.pumpAndSettle();
    expect(pressed, ['c1']);
  });
}
