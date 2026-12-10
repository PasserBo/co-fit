// 第二期补上的三件事里的两件(change add-character-growth T9 / T10):
// 习惯动作(待机时偶尔做一下最常做的动作)、升阶时别人也看得到的庆祝。
import 'dart:async';

import 'package:cofit/core/theme/cofit_colors.dart';
import 'package:cofit/core/theme/cofit_dimens.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/avatar/domain/entity/avatar_look.dart';
import 'package:cofit/features/avatar/domain/entity/avatar_motion.dart';
import 'package:cofit/features/avatar/presentation/avatar_look_appearance.dart';
import 'package:cofit/features/avatar/presentation/motion/avatar_motion_sequencer.dart';
import 'package:cofit/features/avatar/presentation/renderer/avatar_renderer.dart';
import 'package:cofit/features/avatar/presentation/renderer/motion_clip_library.dart';
import 'package:cofit/features/avatar/presentation/renderer/vector_avatar_renderer.dart';
import 'package:cofit/features/growth/domain/growth_config.dart';
import 'package:cofit/features/growth/domain/habit.dart';
import 'package:cofit/features/growth/provider/growth_providers.dart';
import 'package:cofit/features/room/domain/entity/user_activity_status_entity.dart';
import 'package:cofit/features/room/presentation/widget/avatar_bubble.dart';
import 'package:cofit/features/workout_stats/domain/entity/card_stat.dart';
import 'package:cofit/features/workout_stats/domain/entity/workout_summary.dart';
import 'package:cofit/features/workout_stats/provider/workout_stats_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 不画东西,只记下房间层交给渲染器的动作,并能替渲染器说「这一遍播完了」。
class _Renderer extends AvatarRenderer {
  AvatarMotion? motion;
  VoidCallback? onOneShotComplete;

  @override
  Widget build({
    required AvatarMotion motion,
    required AvatarAppearance appearance,
    required double height,
    double phaseSeed = 0,
    bool clockSynced = false,
    VoidCallback? onOneShotComplete,
    Key? key,
  }) {
    this.motion = motion;
    this.onOneShotComplete = onOneShotComplete;
    return SizedBox(key: key, width: height * 0.8, height: height);
  }
}

Future<void> _pumpBubble(
  WidgetTester tester,
  _Renderer renderer, {
  AvatarLook look = AvatarLook.none,
  UserActivityState state = UserActivityState.idle,
  bool offline = false,
  bool isSelf = false,
  bool reduceMotion = false,
  AvatarReaction? reaction,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: CoFitTheme.dark,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Scaffold(
          body: Center(
            child: AvatarBubble(
              name: 'x',
              state: state,
              renderer: renderer,
              offline: offline,
              isSelf: isSelf,
              look: look,
              reaction: reaction,
            ),
          ),
        ),
      ),
    ),
  );
}

int _nowMs() => DateTime.now().millisecondsSinceEpoch;

void main() {
  group('habitMotionOf', () {
    const motions = {'a': 'squat', 'b': 'plank', 'c': null};

    test('阶段不够:没有', () {
      expect(
        habitMotionOf(
          stage: 1,
          stats: const {'a': CardStat(templateId: 'a', total: 9)},
          motionIdByCard: motions,
        ),
        isNull,
      );
    });

    test('做得最多的那张卡的动作;没有动作的卡、不认识的卡不算', () {
      expect(
        habitMotionOf(
          stage: 2,
          stats: const {
            'a': CardStat(templateId: 'a', total: 3),
            'b': CardStat(templateId: 'b', total: 5),
            'c': CardStat(templateId: 'c', total: 50),
            'gone': CardStat(templateId: 'gone', total: 99),
          },
          motionIdByCard: motions,
        ),
        'plank',
      );
    });

    test('次数一样:取最近做过的;再一样结果也稳定', () {
      expect(
        habitMotionOf(
          stage: 3,
          stats: {
            'a': CardStat(
              templateId: 'a',
              total: 4,
              lastAt: DateTime(2026, 12, 10),
            ),
            'b': CardStat(
              templateId: 'b',
              total: 4,
              lastAt: DateTime(2026, 12, 9),
            ),
          },
          motionIdByCard: motions,
        ),
        'squat',
      );
      expect(
        habitMotionOf(
          stage: 3,
          stats: const {
            'b': CardStat(templateId: 'b', total: 4),
            'a': CardStat(templateId: 'a', total: 4),
          },
          motionIdByCard: motions,
        ),
        'squat',
      );
    });

    test('什么都没做过:没有', () {
      expect(
        habitMotionOf(stage: 5, stats: const {}, motionIdByCard: motions),
        isNull,
      );
    });
  });

  group('AvatarLook:习惯动作与升阶记号', () {
    test('写出 / 读回;坏数据当没有', () {
      const look = AvatarLook(stage: 2, habit: 'squat', levelUpAt: 1234);
      expect(look.toMap(), {'stage': 2, 'habit': 'squat', 'levelUpAt': 1234});
      expect(AvatarLook.fromMap(look.toMap()), look);
      final bad = AvatarLook.fromMap({'habit': 7, 'levelUpAt': 'soon'});
      expect(bad.habit, isNull);
      expect(bad.levelUpAt, isNull);
      expect(AvatarLook.none.toMap(), isEmpty);
    });
  });

  group('编排:习惯动作', () {
    test('待机时开始,播完回待机', () {
      final seq = AvatarMotionSequencer();
      expect(seq.playHabit('squat'), isTrue);
      expect(seq.current.state, AvatarMotionState.habit);
      expect(seq.current.motionId, 'squat');
      expect(seq.onOneShotComplete(), isTrue);
      expect(seq.current, AvatarMotion.idle());
    });

    test('运动中、暂停时不做', () {
      final seq = AvatarMotionSequencer()
        ..onLogicalState(UserActivityState.active)
        ..onOneShotComplete();
      expect(seq.current.state, AvatarMotionState.exercise);
      expect(seq.playHabit('squat'), isFalse);
      seq.onLogicalState(UserActivityState.paused);
      expect(seq.playHabit('squat'), isFalse);
    });

    test('做到一半开始运动:立刻让路,先起手', () {
      final seq = AvatarMotionSequencer()..playHabit('squat');
      expect(
        seq.onLogicalState(UserActivityState.active, motionId: 'plank'),
        isTrue,
      );
      expect(seq.current.state, AvatarMotionState.windup);
    });

    test('做到一半上台:直接站好', () {
      final seq = AvatarMotionSequencer()..playHabit('squat');
      expect(seq.onGrounded(true), isTrue);
      expect(seq.current.state, AvatarMotionState.idle);
      expect(seq.current.grounded, isTrue);
    });

    test('台上的习惯动作带着「在台上」;不认识的动作退回待机的样子', () {
      final seq = AvatarMotionSequencer()
        ..onGrounded(true, react: false)
        ..playHabit('nope');
      expect(seq.current.grounded, isTrue);
      expect(
        MotionClipLibrary.resolve(seq.current).id,
        MotionClipLibrary.resolve(
          const AvatarMotion(state: AvatarMotionState.idle, grounded: true),
        ).id,
      );
      expect(
        MotionClipLibrary.resolve(
          const AvatarMotion(state: AvatarMotionState.habit, motionId: 'squat'),
        ).id,
        'squat',
      );
    });

    test('播几遍:凑到规定的时长,至少一遍、不超过上限', () {
      expect(habitLoopsOf(CoFitMotion.habitPlay), 1);
      expect(habitLoopsOf(CoFitMotion.habitPlay * 10), 1);
      expect(habitLoopsOf(CoFitMotion.habitPlay ~/ 2), 2);
      expect(
        habitLoopsOf(const Duration(milliseconds: 10)),
        CoFitDecor.habitMaxLoops,
      );
      expect(habitLoopsOf(Duration.zero), 1);
    });
  });

  testWidgets('渲染:习惯动作播够遍数就结束(用的是循环动作,但不一直循环)', (tester) async {
    final clip = MotionClipLibrary.byId('squat')!;
    final loops = habitLoopsOf(clip.period);
    var completed = 0;
    await tester.pumpWidget(
      Center(
        child: VectorAvatarFigure(
          motion: const AvatarMotion(
            state: AvatarMotionState.habit,
            motionId: 'squat',
          ),
          appearance: const AvatarAppearance(
            body: Color(0xFFFFFFFF),
            aura: Color(0xFFFFFFFF),
            auraOpacity: 0,
            ink: Color(0xFF000000),
          ),
          height: 100,
          onOneShotComplete: () => completed++,
        ),
      ),
    );
    // 第一帧才开始计时,每重播一遍也要多一帧:按帧推进,数一数播了多久。
    await tester.pump();
    const frame = Duration(milliseconds: 50);
    var elapsed = Duration.zero;
    while (completed == 0 && elapsed < clip.period * (loops + 2)) {
      await tester.pump(frame);
      elapsed += frame;
    }
    expect(completed, 1);
    expect(elapsed, greaterThanOrEqualTo(clip.period * loops));
    expect(elapsed, lessThan(clip.period * loops + frame * (loops + 2)));
    await tester.pump(clip.period * 2);
    expect(completed, 1);
  });

  group('小人气泡:习惯动作', () {
    const look = AvatarLook(stage: 2, habit: 'squat');

    testWidgets('待机一阵之后做一下,做完回待机,之后还会再做', (tester) async {
      final renderer = _Renderer();
      await _pumpBubble(tester, renderer, look: look);
      expect(renderer.motion!.state, AvatarMotionState.idle);

      await tester.pump(CoFitMotion.habitInterval);
      await tester.pump();
      expect(renderer.motion!.state, AvatarMotionState.habit);
      expect(renderer.motion!.motionId, 'squat');

      renderer.onOneShotComplete!();
      await tester.pump();
      expect(renderer.motion!.state, AvatarMotionState.idle);

      await tester.pump(CoFitMotion.habitInterval);
      await tester.pump();
      expect(renderer.motion!.state, AvatarMotionState.habit);
    });

    testWidgets('做习惯动作的朋友仍是变淡的(不算运动中)', (tester) async {
      final renderer = _Renderer();
      await _pumpBubble(tester, renderer, look: look);
      await tester.pump(CoFitMotion.habitInterval);
      await tester.pump();
      expect(renderer.motion!.state, AvatarMotionState.habit);
      final opacities = tester.widgetList<Opacity>(
        find.ancestor(of: find.text('x'), matching: find.byType(Opacity)),
      );
      expect(opacities.last.opacity, CoFitOpacities.avatarInactive);
    });

    testWidgets('正在运动时到点:这一次跳过', (tester) async {
      final renderer = _Renderer();
      await _pumpBubble(
        tester,
        renderer,
        look: look,
        state: UserActivityState.active,
      );
      await tester.pump(CoFitMotion.habitInterval);
      await tester.pump();
      expect(renderer.motion!.state, isNot(AvatarMotionState.habit));
    });

    testWidgets('没有习惯动作、不认识的动作、离线、减少动态效果:都不做', (tester) async {
      Future<void> expectNone({
        AvatarLook look = look,
        bool offline = false,
        bool reduceMotion = false,
      }) async {
        final renderer = _Renderer();
        await _pumpBubble(
          tester,
          renderer,
          look: look,
          offline: offline,
          reduceMotion: reduceMotion,
        );
        await tester.pump(
          CoFitMotion.habitInterval + CoFitMotion.habitIntervalSpread,
        );
        await tester.pump();
        expect(renderer.motion!.state, AvatarMotionState.idle);
        await tester.pumpWidget(const SizedBox());
      }

      await expectNone(look: const AvatarLook(stage: 3));
      await expectNone(look: const AvatarLook(stage: 3, habit: 'nope'));
      await expectNone(offline: true);
      await expectNone(reduceMotion: true);
    });

    testWidgets('后来才有了习惯动作(对方的形象晚到):从那时起开始', (tester) async {
      final renderer = _Renderer();
      await _pumpBubble(tester, renderer);
      await tester.pump(CoFitMotion.habitInterval);
      await _pumpBubble(tester, renderer, look: look);
      await tester.pump(CoFitMotion.habitInterval);
      await tester.pump();
      expect(renderer.motion!.state, AvatarMotionState.habit);
    });
  });

  group('小人气泡:升阶的庆祝', () {
    testWidgets('升阶记号换了新值:头顶庆祝一下,过一会儿消失', (tester) async {
      final renderer = _Renderer();
      await _pumpBubble(tester, renderer, look: const AvatarLook(stage: 1));
      expect(find.text(levelUpGlyph), findsNothing);

      await _pumpBubble(
        tester,
        renderer,
        look: AvatarLook(stage: 2, levelUpAt: _nowMs()),
      );
      await tester.pump();
      expect(find.text(levelUpGlyph), findsOneWidget);

      await tester.pump(CoFitMotion.cheerPop);
      await tester.pump();
      expect(find.text(levelUpGlyph), findsNothing);
    });

    testWidgets('一出现就带着记号(我后进房间):不庆祝', (tester) async {
      final renderer = _Renderer();
      await _pumpBubble(
        tester,
        renderer,
        look: AvatarLook(stage: 2, levelUpAt: _nowMs()),
      );
      await tester.pump();
      expect(find.text(levelUpGlyph), findsNothing);
    });

    testWidgets('离线变在线时带来的记号、很久以前的记号:不庆祝', (tester) async {
      final renderer = _Renderer();
      await _pumpBubble(tester, renderer, offline: true);
      await _pumpBubble(
        tester,
        renderer,
        look: AvatarLook(stage: 2, levelUpAt: _nowMs()),
      );
      await tester.pump();
      expect(find.text(levelUpGlyph), findsNothing);

      final old = _nowMs() - const Duration(minutes: 30).inMilliseconds;
      await _pumpBubble(
        tester,
        renderer,
        look: AvatarLook(stage: 3, levelUpAt: old),
      );
      await tester.pump();
      expect(find.text(levelUpGlyph), findsNothing);
    });

    testWidgets('同时有人加油:先显示加油的表情', (tester) async {
      final renderer = _Renderer();
      await _pumpBubble(tester, renderer);
      await _pumpBubble(
        tester,
        renderer,
        look: AvatarLook(stage: 2, levelUpAt: _nowMs()),
        reaction: const AvatarReaction(glyph: '👏', token: 'c1'),
      );
      await tester.pump();
      expect(find.text('👏'), findsOneWidget);
      expect(find.text(levelUpGlyph), findsNothing);
      await tester.pump(CoFitMotion.cheerPop);
    });

    testWidgets('自己的小人也一样', (tester) async {
      final renderer = _Renderer();
      await _pumpBubble(tester, renderer, isSelf: true);
      await _pumpBubble(
        tester,
        renderer,
        isSelf: true,
        look: AvatarLook(stage: 2, levelUpAt: _nowMs()),
      );
      await tester.pump();
      expect(find.text(levelUpGlyph), findsOneWidget);
      await tester.pump(CoFitMotion.cheerPop);
    });
  });

  group('自己的升阶记号', () {
    late StreamController<WorkoutSummary?> summaries;
    late ProviderContainer container;
    var now = DateTime(2026, 12, 11, 9);

    setUp(() {
      summaries = StreamController<WorkoutSummary?>();
      now = DateTime(2026, 12, 11, 9);
      container = ProviderContainer(
        overrides: [
          workoutSummaryProvider.overrideWith((ref) => summaries.stream),
          growthConfigProvider.overrideWithValue(GrowthConfig.parse('')),
          growthClockProvider.overrideWithValue(() => now),
        ],
      );
      container.listen(ownLevelUpProvider, (_, _) {});
      addTearDown(container.dispose);
      addTearDown(summaries.close);
    });

    Future<void> emit(int points) async {
      summaries.add(WorkoutSummary(growthPoints: points));
      await Future<void>.delayed(Duration.zero);
    }

    test('汇总第一次读到不算;同一阶段里长一点不算', () async {
      await emit(40);
      expect(container.read(ownLevelUpProvider), isNull);
      await emit(41);
      expect(container.read(ownLevelUpProvider), isNull);
    });

    test('进入新阶段:记下时刻', () async {
      await emit(3);
      await emit(4);
      expect(container.read(ownLevelUpProvider), now.millisecondsSinceEpoch);
    });

    test('到顶之后多一颗星也算', () async {
      await emit(360);
      expect(container.read(ownLevelUpProvider), isNull);
      now = DateTime(2026, 12, 11, 10);
      await emit(510);
      expect(container.read(ownLevelUpProvider), now.millisecondsSinceEpoch);
    });
  });
}
