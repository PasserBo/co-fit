import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/auth/provider/auth_state_provider.dart';
import 'package:cofit/features/mastery/domain/mastery.dart';
import 'package:cofit/features/mastery/presentation/widget/card_mastery_section.dart';
import 'package:cofit/features/mastery/presentation/widget/mastery_dots.dart';
import 'package:cofit/features/mastery/provider/mastery_providers.dart';
import 'package:cofit/features/workout_stats/domain/entity/card_stat.dart';
import 'package:cofit/features/workout_stats/provider/workout_stats_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: CoFitTheme.dark,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  );
}

int _lit(WidgetTester tester) => tester
    .widgetList(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('mastery_dot_on_'),
      ),
    )
    .length;

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(ValueKey(key))).data!;

void main() {
  const config = MasteryConfig.defaults; // 3 / 10 / 25 / 60

  group('MasteryConfig.parse', () {
    test('空、坏数据、不递增 → 默认值', () {
      expect(MasteryConfig.parse(''), config);
      expect(MasteryConfig.parse('nope'), config);
      expect(MasteryConfig.parse('{"thresholds": []}'), config);
      expect(MasteryConfig.parse('{"thresholds": [3, 3]}'), config);
      expect(MasteryConfig.parse('{"thresholds": [0, 5]}'), config);
    });

    test('合法的配置', () {
      final parsed = MasteryConfig.parse('{"thresholds": [2, 5]}');
      expect(parsed.thresholds, [2, 5]);
      expect(parsed.tierCount, 3);
    });
  });

  group('masteryOf', () {
    test('没做过 / 刚开始:第 0 档', () {
      final fresh = masteryOf(0, config);
      expect(fresh.tier, 0);
      expect(fresh.nextAt, 3);
      expect(fresh.toGo, 3);
      expect(masteryOf(2, config).tier, 0);
    });

    test('正好到门槛就升档', () {
      expect(masteryOf(3, config).tier, 1);
      expect(masteryOf(9, config).tier, 1);
      expect(masteryOf(10, config).tier, 2);
      expect(masteryOf(25, config).tier, 3);
      expect(masteryOf(60, config).tier, 4);
    });

    test('档内的进度与还差几次', () {
      final status = masteryOf(23, config); // 拿手:10 → 25
      expect(status.tier, 2);
      expect(status.tierStart, 10);
      expect(status.nextAt, 25);
      expect(status.toGo, 2);
      expect(status.fraction, closeTo(13 / 15, 1e-9));
    });

    test('最高档:没有下一档,进度是满的', () {
      final top = masteryOf(200, config);
      expect(top.isTopTier, isTrue);
      expect(top.toGo, 0);
      expect(top.fraction, 1);
    });

    test('进度点:按档内进度点亮,不会因为浮点误差少一个;最高档全亮', () {
      expect(masteryLitDots(masteryOf(0, config)), 0);
      expect(masteryLitDots(masteryOf(1, config)), 1);
      expect(masteryLitDots(masteryOf(2, config)), 2);
      expect(masteryLitDots(masteryOf(3, config)), 0); // 刚到顺手,下一档从头开始
      expect(masteryLitDots(masteryOf(9, config)), 2);
      expect(masteryLitDots(masteryOf(60, config)), masteryDotCount);
    });
  });

  group('CardStat 与 provider', () {
    test('文档不存在 → null;坏字段按 0', () {
      expect(CardStat.fromMap('squat', null), isNull);
      final stat = CardStat.fromMap('squat', {
        'total': 5,
        'counted': 'x',
        'together': -1,
      })!;
      expect(stat.total, 5);
      expect(stat.counted, 0);
      expect(stat.together, 0);
      expect(stat.firstAt, isNull);
    });

    test('做过的卡 → 档位;只算计入的次数;还没读到时为 null', () async {
      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('me'),
          cardStatsStreamProvider.overrideWith(
            (ref) => Stream.value(const {
              'squat': CardStat(templateId: 'squat', total: 14, counted: 11),
              'plank': CardStat(templateId: 'plank', total: 2, counted: 2),
              // 做过但都在每天上限之外:不计
              'extra': CardStat(templateId: 'extra', total: 3),
            }),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(masteryByCardProvider, (_, _) {});
      expect(container.read(masteryByCardProvider), isNull);
      await pumpEventQueue();

      final mastery = container.read(masteryByCardProvider)!;
      expect(mastery.keys, unorderedEquals(['squat', 'plank']));
      expect(mastery['squat']!.tier, 2);
      expect(mastery['plank']!.tier, 0);
      expect(container.read(cardStatProvider('squat'))!.total, 14);
      expect(container.read(cardStatProvider('nope')), isNull);
    });
  });

  group('MasteryDots(牌库卡片下方)', () {
    testWidgets('档位名 + 进度点', (tester) async {
      await _pump(tester, MasteryDots(status: masteryOf(9, config)));
      expect(_text(tester, 'mastery_tier_name'), '顺手');
      expect(_lit(tester), 2);
      // 不显示次数
      expect(find.textContaining('9'), findsNothing);
    });

    testWidgets('最高档全亮;窄宽度 + 大字号不溢出', (tester) async {
      await _pump(
        tester,
        SizedBox(width: 112, child: MasteryDots(status: masteryOf(60, config))),
        textScale: 1.3,
      );
      expect(_text(tester, 'mastery_tier_name'), '闪光');
      expect(_lit(tester), masteryDotCount);
      expect(tester.takeException(), isNull);
    });
  });

  group('CardMasterySection(卡片详情里「我和这张卡」)', () {
    testWidgets('做过的卡:档位、次数、还差几次、第一次、一起做过', (tester) async {
      await _pump(
        tester,
        CardMasterySection(
          status: masteryOf(23, config),
          firstAt: DateTime(2026, 12, 2, 9),
          togetherCount: 5,
        ),
      );
      expect(find.text('我和这张卡'), findsOneWidget);
      expect(_text(tester, 'mastery_tier'), '拿手');
      expect(_text(tester, 'mastery_count'), '做过 23 次');
      expect(_text(tester, 'mastery_to_next'), '再 2 次到「招牌」');
      expect(_text(tester, 'mastery_first'), '第一次:12月2日');
      expect(_text(tester, 'mastery_together'), '一起做过 5 次');
    });

    testWidgets('没做过的卡', (tester) async {
      await _pump(tester, const CardMasterySection(status: null));
      expect(_text(tester, 'mastery_never'), '还没做过');
      expect(find.byKey(const ValueKey('mastery_tier')), findsNothing);
    });

    testWidgets('最高档不写下一档;没有一起做过就不写那一句', (tester) async {
      await _pump(tester, CardMasterySection(status: masteryOf(80, config)));
      expect(_text(tester, 'mastery_tier'), '闪光');
      expect(find.byKey(const ValueKey('mastery_to_next')), findsNothing);
      expect(find.byKey(const ValueKey('mastery_together')), findsNothing);
      expect(find.byKey(const ValueKey('mastery_first')), findsNothing);
    });

    testWidgets('小屏 + 大字号不溢出', (tester) async {
      await _pump(
        tester,
        CardMasterySection(
          status: masteryOf(23, config),
          firstAt: DateTime(2026, 12, 2),
          togetherCount: 12,
        ),
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
