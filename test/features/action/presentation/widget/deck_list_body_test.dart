import 'package:cofit/core/theme/cofit_colors.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/presentation/widget/deck_list_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

const _mine = DeckListEntry(
  ref: 'd1',
  name: '晨间唤醒',
  cardCount: 3,
  traits: '约 13 分钟',
  accentType: ActionType.core,
);

const _official = DeckListEntry(
  ref: 'official:move',
  name: '随手动一动',
  cardCount: 5,
  traits: '安静 · 约 4 分钟',
  accentType: ActionType.flexibility,
);

void main() {
  testWidgets('我的牌组在上、官方牌组在下,各有标题', (tester) async {
    await _pump(
      tester,
      const DeckListBody(mine: [_mine], official: [_official]),
    );

    expect(find.text('我的牌组'), findsOneWidget);
    expect(find.text('官方牌组'), findsOneWidget);
    final mineY = tester.getTopLeft(find.text('晨间唤醒')).dy;
    final officialY = tester.getTopLeft(find.text('随手动一动')).dy;
    expect(mineY, lessThan(officialY));
    expect(find.text('3 张 · 约 13 分钟'), findsOneWidget);
  });

  testWidgets('我的牌组为空时给出起点说明,新建仍在', (tester) async {
    var created = 0;
    await _pump(
      tester,
      DeckListBody(
        mine: const [],
        official: const [_official],
        onCreateDeck: () => created++,
      ),
    );

    expect(find.byKey(const ValueKey('deck_mine_empty')), findsOneWidget);
    await tester.tap(find.text('新建牌组'));
    expect(created, 1);
  });

  testWidgets('正在用的那一副带「使用中」,官方牌组也可以', (tester) async {
    await _pump(
      tester,
      const DeckListBody(
        mine: [_mine],
        official: [_official],
        activeRef: 'official:move',
      ),
    );

    expect(find.text('使用中'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('deck_row_official:move')),
        matching: find.text('使用中'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('空组显示引导文字', (tester) async {
    await _pump(
      tester,
      const DeckListBody(
        mine: [DeckListEntry(ref: 'd3', name: '拉伸放松', cardCount: 0)],
      ),
    );

    expect(find.text('空组 · 去加第一张卡 ›'), findsOneWidget);
  });

  testWidgets('点行回传引用(我的与官方)', (tester) async {
    final tapped = <String>[];
    await _pump(
      tester,
      DeckListBody(
        mine: const [_mine],
        official: const [_official],
        onDeckTap: tapped.add,
      ),
    );

    await tester.tap(find.text('晨间唤醒'));
    await tester.tap(find.text('随手动一动'));
    expect(tapped, ['d1', 'official:move']);
  });

  testWidgets('只有我的牌组有 ⋯ 菜单:设为手牌 / 重命名 / 删除', (tester) async {
    final actions = <(String, DeckMenuAction)>[];
    await _pump(
      tester,
      DeckListBody(
        mine: const [_mine],
        official: const [_official],
        onMyDeckMenuAction: (ref, action) => actions.add((ref, action)),
      ),
    );

    expect(find.byIcon(Icons.more_horiz_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pumpAndSettle();
    expect(find.text('设为手牌'), findsOneWidget);
    expect(find.text('重命名'), findsOneWidget);
    await tester.tap(find.text('删除牌组'));
    await tester.pumpAndSettle();
    expect(actions, [('d1', DeckMenuAction.delete)]);
  });

  testWidgets('showCreate = false 时不显示新建', (tester) async {
    await _pump(tester, const DeckListBody(mine: [_mine], showCreate: false));

    expect(find.text('新建牌组'), findsNothing);
  });
}
