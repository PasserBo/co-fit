import 'package:cofit/core/theme/cofit_colors.dart';
import 'package:cofit/features/action/domain/entity/action_source.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/domain/entity/card_scene_tag.dart';
import 'package:cofit/features/action/presentation/widget/action_card.dart';
import 'package:cofit/features/action/presentation/widget/action_suit_mark.dart';
import 'package:cofit/features/avatar/presentation/widget/motion_pose_figure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ActionTemplateCard _card({
  ActionSource source = ActionSource.official,
  int durationSec = 600,
  String? motionId,
  List<CardSceneTag> tags = const [],
  Map<String, dynamic> intensityBaseline = const {},
}) {
  return ActionTemplateCard(
    id: 'tpl_squat',
    name: '深蹲',
    type: ActionType.strength,
    rawType: 'strength_basic',
    source: source,
    ablyActionId: 'squat',
    defaultDurationSec: durationSec,
    motionId: motionId,
    tags: tags,
    intensityBaseline: intensityBaseline,
  );
}

Future<void> _pump(WidgetTester tester, Widget child) {
  // 不用 CoFitTheme.dark:widget test 只验证结构与 token,不依赖字体资源加载,
  // 组件本身只依赖 CoFitColors extension。
  return tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(brightness: Brightness.dark)
          .copyWith(extensions: [CoFitColors.dark]),
      home: Scaffold(
        body: Center(child: SizedBox(width: 140, child: child)),
      ),
    ),
  );
}

void main() {
  testWidgets('卡面:花色、时长、定格小人、名称;官方卡不标来源', (tester) async {
    await _pump(tester, ActionCard(card: _card(motionId: 'squat')));

    expect(find.text('深蹲'), findsOneWidget);
    // 小卡只画花色,不写类型名(英文、日文放不下);类型名留给读屏
    expect(find.text('力量'), findsNothing);
    expect(find.byType(ActionSuitMark), findsOneWidget);
    expect(find.bySemanticsLabel('力量'), findsOneWidget);
    expect(find.text('10 min'), findsOneWidget);
    expect(find.text('官方'), findsNothing);
    final pose = tester.widget<MotionPoseFigure>(find.byType(MotionPoseFigure));
    expect(pose.motionId, 'squat');
    expect(pose.type, ActionType.strength);
    expect(find.byIcon(Icons.check), findsNothing);
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('不满一分钟和 90 秒按秒写,不四舍五入成分钟', (tester) async {
    await _pump(tester, ActionCard(card: _card(durationSec: 45)));
    expect(find.text('45 s'), findsOneWidget);

    await _pump(tester, ActionCard(card: _card(durationSec: 90)));
    expect(find.text('90 s'), findsOneWidget);

    await _pump(tester, ActionCard(card: _card(durationSec: 180)));
    expect(find.text('3 min'), findsOneWidget);
  });

  testWidgets('底行写卡上的量;场景图标最多 3 个,按词表顺序', (tester) async {
    await _pump(
      tester,
      ActionCard(
        card: _card(
          tags: const [
            CardSceneTag.quiet,
            CardSceneTag.desk,
            CardSceneTag.noSweat,
            CardSceneTag.walk,
          ],
          intensityBaseline: const {
            'label': '轻松',
            'amounts': [
              {'kind': 'reps', 'value': 12, 'unit': '个'},
            ],
          },
        ),
      ),
    );

    expect(find.text('12 个'), findsOneWidget);
    expect(find.byKey(const ValueKey('card_scene_quiet')), findsOneWidget);
    expect(find.byKey(const ValueKey('card_scene_desk')), findsOneWidget);
    expect(find.byKey(const ValueKey('card_scene_no_sweat')), findsOneWidget);
    expect(find.byKey(const ValueKey('card_scene_walk')), findsNothing);
  });

  testWidgets('没有标签的卡不显示场景图标', (tester) async {
    await _pump(tester, ActionCard(card: _card()));
    for (final tag in CardSceneTag.values) {
      expect(find.byKey(ValueKey('card_scene_${tag.key}')), findsNothing);
    }
  });

  testWidgets('好友分享的卡在底行标明来源', (tester) async {
    await _pump(
        tester, ActionCard(card: _card(source: ActionSource.friendShared)));

    expect(find.text('好友'), findsOneWidget);
  });

  testWidgets('自建卡在底行标明;给了分享回调才显示分享入口', (tester) async {
    await _pump(tester, ActionCard(card: _card(source: ActionSource.custom)));
    expect(find.text('自建'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_outward), findsNothing);

    var shared = false;
    await _pump(
      tester,
      ActionCard(
        card: _card(source: ActionSource.custom),
        onShare: () => shared = true,
      ),
    );

    expect(find.text('自建'), findsOneWidget);
    expect(find.text('官方'), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_outward));
    expect(shared, isTrue);
  });

  testWidgets('selected state shows check badge', (tester) async {
    await _pump(tester, ActionCard(card: _card(), selected: true));

    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('editing state shows remove badge and fires onRemove',
      (tester) async {
    var removed = false;
    await _pump(
      tester,
      ActionCard(card: _card(), editing: true, onRemove: () => removed = true),
    );

    expect(find.byIcon(Icons.close), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close), warnIfMissed: false);
    expect(removed, isTrue);
  });

  testWidgets('card tap fires onTap', (tester) async {
    var tapped = false;
    await _pump(tester, ActionCard(card: _card(), onTap: () => tapped = true));

    await tester.tap(find.text('深蹲'));
    expect(tapped, isTrue);
  });
}
