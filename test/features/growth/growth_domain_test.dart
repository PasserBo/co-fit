import 'package:cofit/core/theme/cofit_avatar_colors.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/avatar/domain/entity/avatar_look.dart';
import 'package:cofit/features/growth/domain/faction.dart';
import 'package:cofit/features/growth/domain/growth_config.dart';
import 'package:cofit/features/room/domain/entity/room_presence_member.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GrowthConfig.parse', () {
    test('空、坏 JSON、不是对象 → 默认值', () {
      expect(GrowthConfig.parse(null), GrowthConfig.defaults);
      expect(GrowthConfig.parse('  '), GrowthConfig.defaults);
      expect(GrowthConfig.parse('{oops'), GrowthConfig.defaults);
      expect(GrowthConfig.parse('[0, 4]'), GrowthConfig.defaults);
    });

    test('门槛不从 0 开始、不是严格递增、不是整数 → 整份默认值', () {
      expect(
        GrowthConfig.parse('{"thresholds": [1, 4, 30]}'),
        GrowthConfig.defaults,
      );
      expect(
        GrowthConfig.parse('{"thresholds": [0, 30, 30]}'),
        GrowthConfig.defaults,
      );
      expect(
        GrowthConfig.parse('{"thresholds": [0, 4.5]}'),
        GrowthConfig.defaults,
      );
      expect(GrowthConfig.parse('{"thresholds": []}'), GrowthConfig.defaults);
    });

    test('合法的配置;只有 starEvery 不合法时只回退它', () {
      final config = GrowthConfig.parse(
        '{"thresholds": [0, 2, 10], "starEvery": 0}',
      );
      expect(config.thresholds, [0, 2, 10]);
      expect(config.starEvery, GrowthConfig.defaults.starEvery);
      expect(
        GrowthConfig.parse('{"thresholds": [0, 2], "starEvery": 50}').starEvery,
        50,
      );
    });
  });

  group('growthProgressOf', () {
    const config = GrowthConfig.defaults; // 0 / 4 / 30 / 120 / 360,每 150 一颗星

    test('还没有成长点:第 1 阶段,从 0 开始', () {
      final progress = growthProgressOf(0, config);
      expect(progress.stage, 1);
      expect(progress.stageCount, 5);
      expect(progress.stars, 0);
      expect(progress.toGo, 4);
      expect(progress.fraction, 0);
      expect(progress.atTopStage, isFalse);
    });

    test('正好到门槛就进入下一阶段', () {
      expect(growthProgressOf(3, config).stage, 1);
      expect(growthProgressOf(4, config).stage, 2);
      expect(growthProgressOf(29, config).stage, 2);
      expect(growthProgressOf(30, config).stage, 3);
      expect(growthProgressOf(120, config).stage, 4);
      expect(growthProgressOf(360, config).stage, 5);
    });

    test('阶段内的进度与还差多少', () {
      final progress = growthProgressOf(17, config); // 第 2 阶段:4 → 30
      expect(progress.segmentStart, 4);
      expect(progress.segmentEnd, 30);
      expect(progress.toGo, 13);
      expect(progress.fraction, closeTo(0.5, 1e-9));
    });

    test('到顶之后每 150 点一颗星,没有上限', () {
      final top = growthProgressOf(360, config);
      expect(top.atTopStage, isTrue);
      expect(top.stars, 0);
      expect(top.toGo, 150);

      final one = growthProgressOf(510, config);
      expect(one.stage, 5);
      expect(one.stars, 1);
      expect(one.segmentStart, 510);
      expect(one.toGo, 150);

      final many = growthProgressOf(360 + 150 * 7 + 30, config);
      expect(many.stars, 7);
      expect(many.toGo, 120);
      expect(many.fraction, closeTo(0.2, 1e-9));
    });

    test('负数按 0 算;只有一个阶段的配置直接攒星', () {
      expect(growthProgressOf(-5, config).points, 0);
      final single = growthProgressOf(
        25,
        const GrowthConfig(thresholds: [0], starEvery: 10),
      );
      expect(single.stage, 1);
      expect(single.atTopStage, isTrue);
      expect(single.stars, 2);
    });
  });

  group('派别', () {
    test('做得太少:不给', () {
      expect(factionOf(const {}), isNull);
      expect(factionOf(const {'strength': 4}), isNull);
    });

    test('某一类明显最多:这一类的派别', () {
      expect(
        factionOf(const {'strength': 12, 'cardio': 5, 'core': 3}),
        const TypeFaction(ActionType.strength),
      );
      expect(
        factionOf(const {'flexibility': 5}),
        const TypeFaction(ActionType.flexibility),
      );
    });

    test('各类差不多、或并列第一:均衡', () {
      expect(
        factionOf(const {
          'strength': 3,
          'cardio': 3,
          'core': 3,
          'flexibility': 3,
        }),
        const BalancedFaction(),
      );
      expect(
        factionOf(const {'strength': 5, 'cardio': 5}),
        const BalancedFaction(),
      );
    });

    test('类型原文按运动类型归并(中文也认)', () {
      expect(
        factionOf(const {'力量': 4, 'strength': 4, 'cardio': 2}),
        const TypeFaction(ActionType.strength),
      );
      expect(
        topTypeOf(const {'cardio': 2, '有氧': 3, 'core': 4}),
        ActionType.cardio,
      );
      expect(topTypeOf(const {}), isNull);
    });
  });

  group('AvatarLook', () {
    test('默认形象写出去是空的;有内容的只写有内容的字段', () {
      expect(AvatarLook.none.toMap(), isEmpty);
      expect(
        const AvatarLook(
          bodyColor: 'sky',
          stage: 3,
          stars: 2,
          badge: 'cardio',
        ).toMap(),
        {'bodyColor': 'sky', 'stage': 3, 'stars': 2, 'badge': 'cardio'},
      );
      expect(const AvatarLook(stage: 2).toMap(), {'stage': 2});
    });

    test('读回来;不是 map、字段坏了 → 默认值;离谱的数被夹住', () {
      expect(AvatarLook.fromMap(null), AvatarLook.none);
      expect(AvatarLook.fromMap('x'), AvatarLook.none);
      expect(
        AvatarLook.fromMap({'bodyColor': 'mint', 'stage': 4, 'stars': 1}),
        const AvatarLook(bodyColor: 'mint', stage: 4, stars: 1),
      );
      final wild = AvatarLook.fromMap({
        'bodyColor': 12,
        'stage': -3,
        'stars': 1e12,
        'badge': ' ',
      });
      expect(wild.bodyColor, isNull);
      expect(wild.stage, 1);
      expect(wild.stars, AvatarLook.maxStars);
      expect(wild.badge, isNull);
    });

    test('在线名单里带着形象:解析进成员;旧版本不发 = 默认形象', () {
      final member = RoomPresenceMember.fromMap({
        'clientId': 'cofit-zhou',
        'userId': 'zhou',
        'data': {
          'nickname': '小周',
          'activity': {'activityState': 'idle'},
          'avatar': {'bodyColor': 'coral', 'stage': 2},
        },
      });
      expect(member.look, const AvatarLook(bodyColor: 'coral', stage: 2));

      final legacy = RoomPresenceMember.fromMap({
        'clientId': 'cofit-lin',
        'userId': 'lin',
        'data': {
          'activity': {'activityState': 'idle'},
        },
      });
      expect(legacy.look, AvatarLook.none);
    });
  });

  test('身体色:不认识的键是默认白;没有 lime', () {
    expect(CoFitAvatarColors.of('nope'), CoFitAvatarColors.of('white'));
    expect(CoFitAvatarColors.of(null), CoFitAvatarColors.of('white'));
    expect(CoFitAvatarColors.normalize('sky'), 'sky');
    expect(CoFitAvatarColors.normalize('lime'), 'white');
    expect(CoFitAvatarColors.keys, hasLength(6));
    expect({
      for (final key in CoFitAvatarColors.keys) CoFitAvatarColors.of(key),
    }, hasLength(6));
  });
}
