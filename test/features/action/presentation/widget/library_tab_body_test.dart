import 'package:cofit/core/theme/cofit_colors.dart';
import 'package:cofit/features/action/domain/entity/action_source.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/domain/entity/card_scene_tag.dart';
import 'package:cofit/features/action/presentation/widget/library_tab_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ActionTemplateCard _card(
  String id,
  ActionType type, {
  ActionSource source = ActionSource.official,
  List<CardSceneTag> tags = const [],
}) =>
    ActionTemplateCard(
      id: id,
      name: id,
      type: type,
      rawType: type.name,
      source: source,
      ablyActionId: id,
      defaultDurationSec: 600,
      tags: tags,
    );

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(brightness: Brightness.dark)
          .copyWith(extensions: [CoFitColors.dark]),
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('groups cards into type sections and skips empty types',
      (tester) async {
    await _pump(
      tester,
      LibraryTabBody(
        cards: [
          _card('深蹲', ActionType.strength),
          _card('硬拉', ActionType.strength),
          _card('开合跳', ActionType.cardio),
        ],
      ),
    );

    expect(find.text('力量训练'), findsOneWidget);
    expect(find.text('有氧训练'), findsOneWidget);
    expect(find.text('核心'), findsNothing);
    expect(find.text('柔韧'), findsNothing);
    expect(find.text('创建卡片'), findsOneWidget);
  });

  testWidgets('fires onCardTap and onCreateCard', (tester) async {
    ActionTemplateCard? tapped;
    var created = false;
    await _pump(
      tester,
      LibraryTabBody(
        cards: [_card('深蹲', ActionType.strength)],
        onCardTap: (card) => tapped = card,
        onCreateCard: () => created = true,
      ),
    );

    await tester.tap(find.text('深蹲'));
    expect(tapped?.id, '深蹲');

    await tester.tap(find.text('创建卡片'));
    expect(created, isTrue);
  });

  group('场景筛选', () {
    final cards = [
      _card('深蹲', ActionType.strength,
          tags: [CardSceneTag.quiet, CardSceneTag.desk]),
      _card('开合跳', ActionType.cardio),
      _card('猫牛式', ActionType.flexibility,
          tags: [CardSceneTag.quiet, CardSceneTag.bed]),
      _card('我的卡', ActionType.core, source: ActionSource.custom),
    ];

    testWidgets('筛选条只列卡里出现过的标签;没给回调就不显示', (tester) async {
      await _pump(tester, LibraryTabBody(cards: cards));
      expect(find.text('安静'), findsNothing);

      await _pump(tester, LibraryTabBody(cards: cards, onToggleScene: (_) {}));
      expect(find.text('安静'), findsOneWidget);
      expect(find.text('工位'), findsOneWidget);
      expect(find.text('床上 / 沙发'), findsOneWidget);
      // 没有任何卡带「走动」「不出汗」
      expect(find.text('走动'), findsNothing);
      expect(find.text('不出汗'), findsNothing);
    });

    testWidgets('没有带标签的卡时不显示筛选条', (tester) async {
      await _pump(
        tester,
        LibraryTabBody(
          cards: [_card('开合跳', ActionType.cardio)],
          onToggleScene: (_) {},
        ),
      );
      expect(find.text('安静'), findsNothing);
    });

    testWidgets('点标签通知外部;选中后只显示同时带有这些标签的卡', (tester) async {
      CardSceneTag? toggled;
      await _pump(
        tester,
        LibraryTabBody(
          cards: cards,
          selectedScenes: const {CardSceneTag.quiet},
          onToggleScene: (tag) => toggled = tag,
        ),
      );

      // 安静:深蹲、猫牛式;开合跳和没有标签的自建卡不显示
      expect(find.text('深蹲'), findsOneWidget);
      expect(find.text('猫牛式'), findsOneWidget);
      expect(find.text('开合跳'), findsNothing);
      expect(find.text('我的卡'), findsNothing);
      expect(find.text('有氧训练'), findsNothing);

      await tester.tap(find.text('工位'));
      expect(toggled, CardSceneTag.desk);

      await _pump(
        tester,
        LibraryTabBody(
          cards: cards,
          selectedScenes: const {CardSceneTag.quiet, CardSceneTag.desk},
          onToggleScene: (_) {},
        ),
      );
      expect(find.text('深蹲'), findsOneWidget);
      expect(find.text('猫牛式'), findsNothing);
      // 选中后筛选条仍列出全部标签,可以取消
      expect(find.text('床上 / 沙发'), findsOneWidget);
    });

    testWidgets('没有卡同时符合时说明原因,并能一键清除', (tester) async {
      var cleared = false;
      await _pump(
        tester,
        LibraryTabBody(
          cards: cards,
          selectedScenes: const {CardSceneTag.desk, CardSceneTag.bed},
          onToggleScene: (_) {},
          onClearScenes: () => cleared = true,
        ),
      );

      expect(find.text('没有同时符合这些条件的卡'), findsOneWidget);
      expect(find.text('创建卡片'), findsOneWidget);
      await tester.tap(find.text('清除筛选'));
      expect(cleared, isTrue);
    });
  });
}
