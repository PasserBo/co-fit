import 'package:cofit/core/analytics/analytics_provider.dart';
import 'package:cofit/core/flags/feature_flags.dart';
import 'package:cofit/core/flags/feature_flags_provider.dart';
import 'package:cofit/core/theme/cofit_avatar_colors.dart';
import 'package:cofit/core/theme/cofit_colors.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/presentation/action_template_usecase_provider.dart';
import 'package:cofit/features/action/provider/action_session_history_providers.dart';
import 'package:cofit/features/auth/presentation/widget/my_page_body.dart';
import 'package:cofit/features/auth/provider/auth_state_provider.dart';
import 'package:cofit/features/avatar/domain/entity/avatar_look.dart';
import 'package:cofit/features/avatar/domain/entity/avatar_motion.dart';
import 'package:cofit/features/avatar/presentation/renderer/avatar_renderer.dart';
import 'package:cofit/features/avatar/presentation/renderer/motion_clip_library.dart';
import 'package:cofit/features/avatar/presentation/renderer/rig_avatar_painter.dart';
import 'package:cofit/features/daily_goal/data/in_memory_daily_goal_repository.dart';
import 'package:cofit/features/daily_goal/provider/daily_goal_providers.dart';
import 'package:cofit/features/growth/domain/faction.dart';
import 'package:cofit/features/growth/domain/growth_config.dart';
import 'package:cofit/features/growth/presentation/view/character_page_view.dart';
import 'package:cofit/features/growth/presentation/widget/body_color_sheet.dart';
import 'package:cofit/features/growth/presentation/widget/character_hero.dart';
import 'package:cofit/features/growth/provider/growth_providers.dart';
import 'package:cofit/features/profile/domain/entity/user_profile_entity.dart';
import 'package:cofit/features/profile/provider/user_profile_provider.dart';
import 'package:cofit/features/profile/provider/user_profile_repository_provider.dart';
import 'package:cofit/features/profile/usecase/update_profile_usecase.dart';
import 'package:cofit/features/room/domain/entity/user_activity_status_entity.dart';
import 'package:cofit/features/room/presentation/widget/avatar_bubble.dart';
import 'package:cofit/features/workout_stats/domain/entity/card_stat.dart';
import 'package:cofit/features/workout_stats/domain/entity/workout_summary.dart';
import 'package:cofit/features/workout_stats/provider/workout_stats_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/analytics/recording_analytics_tracker.dart';

/// 不画东西,只记下房间层交给渲染器的外观。
class _CapturingRenderer extends AvatarRenderer {
  AvatarAppearance? appearance;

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
    this.appearance = appearance;
    return SizedBox(key: key, width: height * 0.8, height: height);
  }
}

class _FakeUpdateProfile implements UpdateProfileUsecase {
  final saved = <UserProfileEntity>[];
  Object? throwOnSave;

  @override
  Future<void> execute(UserProfileEntity profile) async {
    if (throwOnSave != null) {
      throw throwOnSave!;
    }
    saved.add(profile);
  }
}

/// 可在测试里改的资料(像 Firestore:保存后监听收到新值)。
class _Profile extends Notifier<UserProfileEntity?> {
  _Profile(this._initial);
  final UserProfileEntity? _initial;

  @override
  UserProfileEntity? build() => _initial;

  void set(UserProfileEntity? next) => state = next;
}

ActionTemplateCard _card(String id) => ActionTemplateCard(
  id: id,
  name: id,
  type: ActionType.strength,
  rawType: 'strength',
  ablyActionId: id,
  defaultDurationSec: 60,
);

Future<void> _pumpPlain(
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
        child: Scaffold(body: child),
      ),
    ),
  );
}

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(ValueKey(key))).data!;

void main() {
  final colors = CoFitColors.dark;

  group('小人气泡:身体色与运动状态(描边)', () {
    Future<AvatarAppearance> appearanceOf(
      WidgetTester tester, {
      required UserActivityState state,
      bool isSelf = false,
      bool offline = false,
      AvatarLook look = AvatarLook.none,
      ActionType? actionType,
    }) async {
      final renderer = _CapturingRenderer();
      await _pumpPlain(
        tester,
        AvatarBubble(
          name: 'x',
          state: state,
          renderer: renderer,
          isSelf: isSelf,
          offline: offline,
          look: look,
          actionType: actionType,
        ),
      );
      return renderer.appearance!;
    }

    double? dimOf(WidgetTester tester) {
      final opacities = tester
          .widgetList<Opacity>(
            find.ancestor(of: find.text('x'), matching: find.byType(Opacity)),
          )
          .toList();
      // 名字行自带一层(台上淡出用);再往外一层才是整个小人的变淡。
      return opacities.length < 2 ? null : opacities.last.opacity;
    }

    testWidgets('朋友在运动:身体是 TA 自己的颜色,有运动中的描边,不变淡', (tester) async {
      final appearance = await appearanceOf(
        tester,
        state: UserActivityState.active,
        look: const AvatarLook(bodyColor: 'coral'),
        actionType: ActionType.cardio,
      );
      // 起手动作播放中也算运动中
      expect(appearance.body, CoFitAvatarColors.of('coral'));
      expect(appearance.headRing, colors.statusActive);
      expect(appearance.aura, colors.typeCardio);
      expect(dimOf(tester), isNull);
    });

    testWidgets('朋友挂机:还是 TA 的颜色,没有描边,整体变淡', (tester) async {
      final appearance = await appearanceOf(
        tester,
        state: UserActivityState.idle,
        look: const AvatarLook(bodyColor: 'coral'),
      );
      expect(appearance.body, CoFitAvatarColors.of('coral'));
      expect(appearance.headRing, isNull);
      expect(appearance.aura, CoFitAvatarColors.of('coral'));
      expect(dimOf(tester), CoFitOpacities.avatarInactive);
    });

    testWidgets('朋友暂停:暂停色的描边', (tester) async {
      final appearance = await appearanceOf(
        tester,
        state: UserActivityState.paused,
        look: const AvatarLook(bodyColor: 'sky'),
      );
      expect(appearance.body, CoFitAvatarColors.of('sky'));
      expect(appearance.headRing, colors.statusPaused);
      expect(dimOf(tester), isNull);
    });

    testWidgets('没选过颜色的朋友是默认的白色', (tester) async {
      final appearance = await appearanceOf(
        tester,
        state: UserActivityState.idle,
      );
      expect(appearance.body, CoFitAvatarColors.of(CoFitAvatarColors.white));
    });

    testWidgets('自己:始终有描边,用自己的颜色,待机也不变淡', (tester) async {
      final appearance = await appearanceOf(
        tester,
        state: UserActivityState.idle,
        isSelf: true,
        look: const AvatarLook(bodyColor: 'mint'),
      );
      expect(appearance.body, CoFitAvatarColors.of('mint'));
      expect(
        appearance.headRing,
        colors.primaryMain.withValues(alpha: CoFitOpacities.strong),
      );
      expect(dimOf(tester), isNull);
    });

    testWidgets('离线:灰色、变淡,不显示 TA 的身体色和成长记号', (tester) async {
      final appearance = await appearanceOf(
        tester,
        state: UserActivityState.idle,
        offline: true,
        look: const AvatarLook(bodyColor: 'coral', stage: 4, stars: 2),
      );
      expect(appearance.body, colors.statusIdle);
      expect(appearance.growth, AvatarGrowthMarks.none);
      expect(dimOf(tester), CoFitOpacities.avatarInactive);
    });

    testWidgets('成长阶段 → 身上的记号', (tester) async {
      var marks = (await appearanceOf(
        tester,
        state: UserActivityState.idle,
      )).growth;
      expect(marks, AvatarGrowthMarks.none);

      marks = (await appearanceOf(
        tester,
        state: UserActivityState.idle,
        look: const AvatarLook(stage: 2),
      )).growth;
      expect(marks.outerRing, isTrue);
      expect(marks.patterned, isFalse);
      expect(marks.badge, isNull);

      marks = (await appearanceOf(
        tester,
        state: UserActivityState.idle,
        look: const AvatarLook(stage: 3, badge: 'cardio'),
      )).growth;
      expect(marks.badge, AvatarBadgeShape.triangle);
      expect(marks.badgeColor, colors.typeCardio);

      marks = (await appearanceOf(
        tester,
        state: UserActivityState.idle,
        look: const AvatarLook(stage: 5, stars: 3, badge: 'flexibility'),
      )).growth;
      expect(marks.patterned, isTrue);
      expect(marks.bold, isTrue);
      expect(marks.stars, 3);
      expect(marks.badge, AvatarBadgeShape.leaf);
    });
  });

  testWidgets('成长的记号画得出来(各阶段、很多颗星、四种徽记都不报错)', (tester) async {
    final clip = MotionClipLibrary.resolve(AvatarMotion.idle());
    await _pumpPlain(
      tester,
      Wrap(
        children: [
          for (final marks in [
            const AvatarGrowthMarks(outerRing: true),
            const AvatarGrowthMarks(outerRing: true, patterned: true),
            const AvatarGrowthMarks(
              outerRing: true,
              patterned: true,
              bold: true,
              stars: 40,
            ),
            for (final shape in AvatarBadgeShape.values)
              AvatarGrowthMarks(
                outerRing: true,
                badge: shape,
                badgeColor: colors.typeCore,
              ),
            // 没有颜色也没有墨色时不画徽记
            const AvatarGrowthMarks(badge: AvatarBadgeShape.circle),
          ])
            StaticAvatarFrame(
              clip: clip,
              appearance: AvatarAppearance(
                body: colors.textPrimary,
                aura: colors.primaryMain,
                auraOpacity: 0.2,
                growth: marks,
              ),
              height: 80,
              t: 0.3,
            ),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
  });

  group('BodyColorSheet', () {
    testWidgets('六个色块,现在的那个有勾;点一个返回它的键', (tester) async {
      String? picked;
      await _pumpPlain(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              picked = await BodyColorSheet.show(context, current: 'sky');
            },
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('身体颜色'), findsOneWidget);
      for (final key in CoFitAvatarColors.keys) {
        expect(find.byKey(ValueKey('body_color_$key')), findsOneWidget);
      }
      expect(
        find.byKey(const ValueKey('body_color_selected_sky')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('body_color_selected_coral')),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('body_color_coral')));
      await tester.pumpAndSettle();
      expect(picked, 'coral');
    });

    testWidgets('小屏 + 大字号不溢出', (tester) async {
      await _pumpPlain(
        tester,
        const BodyColorSheet(current: 'white'),
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('CharacterHero(纯展示)', () {
    testWidgets('阶段名、还差多少、派别', (tester) async {
      await _pumpPlain(
        tester,
        CharacterHero(
          figure: const SizedBox(height: 40),
          progress: growthProgressOf(18, GrowthConfig.defaults),
          faction: const TypeFaction(ActionType.strength),
        ),
      );
      expect(_text(tester, 'character_stage'), '阶段 2 · 热身');
      expect(_text(tester, 'character_to_go'), '再长 12 点到下一阶段');
      expect(_text(tester, 'character_faction'), '力量派');
      expect(find.byKey(const ValueKey('character_stars')), findsNothing);
    });

    testWidgets('到顶之后:星数与到下一颗星', (tester) async {
      await _pumpPlain(
        tester,
        CharacterHero(
          figure: const SizedBox(height: 40),
          progress: growthProgressOf(360 + 150 * 2 + 10, GrowthConfig.defaults),
        ),
      );
      expect(_text(tester, 'character_stage'), '阶段 5 · 元气');
      expect(_text(tester, 'character_stars'), '2 颗星');
      expect(_text(tester, 'character_to_go'), '再长 140 点得到下一颗星');
      expect(find.byKey(const ValueKey('character_faction')), findsNothing);
    });

    testWidgets('配置里的阶段比文案多:只写阶段几', (tester) async {
      const config = GrowthConfig(thresholds: [0, 1, 2, 3, 4, 5, 6]);
      await _pumpPlain(
        tester,
        CharacterHero(
          figure: const SizedBox(height: 40),
          progress: growthProgressOf(5, config),
        ),
      );
      expect(_text(tester, 'character_stage'), '阶段 6');
    });
  });

  group('自己的形象与小人页', () {
    late NotifierProvider<_Profile, UserProfileEntity?> profile;
    late _FakeUpdateProfile update;
    var settingsOpened = 0;

    Future<ProviderContainer> pumpPage(
      WidgetTester tester, {
      UserProfileEntity? initial = const UserProfileEntity(
        uid: 'me',
        nickname: '小周',
      ),
      WorkoutSummary? summary,
      Map<String, CardStat> stats = const {},
      List<ActionTemplateCard>? cards,
      Size size = const Size(390, 844),
      double textScale = 1,
    }) async {
      profile = NotifierProvider(() => _Profile(initial));
      update = _FakeUpdateProfile();
      settingsOpened = 0;
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            analyticsTrackerProvider.overrideWithValue(
              RecordingAnalyticsTracker(),
            ),
            featureFlagsProvider.overrideWith(
              (ref) async => FeatureFlags.defaults,
            ),
            currentUserIdProvider.overrideWithValue('me'),
            userProfileProvider.overrideWith(
              (ref) => Stream.value(ref.watch(profile)),
            ),
            updateProfileUsecaseProvider.overrideWithValue(update),
            workoutSummaryProvider.overrideWith((ref) => Stream.value(summary)),
            cardStatsStreamProvider.overrideWith((ref) => Stream.value(stats)),
            workoutMonthProvider.overrideWith(
              (ref, key) => const Stream.empty(),
            ),
            templateCardsProvider.overrideWith(
              (ref) async => cards ?? [_card('squat'), _card('plank')],
            ),
            recentSessionsProvider.overrideWith((ref) async => const []),
            dailyGoalUserIdProvider.overrideWithValue('me'),
            dailyGoalRepositoryProvider.overrideWithValue(
              InMemoryDailyGoalRepository(),
            ),
            dailyGoalClockProvider.overrideWithValue(
              () => DateTime(2026, 12, 9, 12),
            ),
          ],
          child: MaterialApp(
            theme: CoFitTheme.dark,
            home: MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: TextScaler.linear(textScale),
              ),
              child: CharacterPageView(
                fallbackName: '用户',
                onOpenSettings: () => settingsOpened++,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      return ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
    }

    /// 小人页上的小人一直在动,pumpAndSettle 等不到静止:推进固定的时间
    /// (够底部弹层开 / 关完)。
    Future<void> settle(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('还没有任何运动:第 1 阶段、从 0 开始;没有连胜一块', (tester) async {
      final container = await pumpPage(tester);

      expect(_text(tester, 'character_name'), '小周');
      expect(_text(tester, 'character_stage'), '阶段 1 · 新豆');
      expect(_text(tester, 'character_to_go'), '再长 4 点到下一阶段');
      expect(find.byKey(const ValueKey('character_streak')), findsNothing);
      expect(container.read(ownAvatarLookProvider), AvatarLook.none);
      expect(find.text('0 / 2'), findsOneWidget);
    });

    testWidgets('有汇总:阶段、派别、连胜、图鉴数;形象带阶段与徽记', (tester) async {
      final container = await pumpPage(
        tester,
        initial: const UserProfileEntity(
          uid: 'me',
          nickname: '小周',
          avatarConfig: {'presetId': 'default', 'bodyColor': 'sky'},
        ),
        summary: WorkoutSummary(
          totalCards: 40,
          growthPoints: 45,
          typeCounts: const {'strength': 30, 'cardio': 10},
          streak: WorkoutStreak(
            current: 4,
            longest: 6,
            target: 3,
            aliveThrough: DateTime(2026, 12, 13),
          ),
          period: WorkoutPeriod(
            start: DateTime(2026, 12, 7),
            end: DateTime(2026, 12, 13),
            days: 2,
            target: 3,
          ),
        ),
        stats: const {
          'squat': CardStat(templateId: 'squat', total: 30, counted: 28),
          // 已经不在可用卡里的卡不算进图鉴
          'gone': CardStat(templateId: 'gone', total: 3, counted: 3),
        },
      );

      expect(_text(tester, 'character_stage'), '阶段 3 · 上手');
      expect(_text(tester, 'character_faction'), '力量派');
      expect(_text(tester, 'streak_value'), '连续 4 周');
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('天蓝'), findsOneWidget);
      expect(
        container.read(ownAvatarLookProvider),
        const AvatarLook(bodyColor: 'sky', stage: 3, badge: 'strength'),
      );
    });

    testWidgets('资料里是不认识的颜色:当默认白', (tester) async {
      final container = await pumpPage(
        tester,
        initial: const UserProfileEntity(
          uid: 'me',
          nickname: '小周',
          avatarConfig: {'bodyColor': 'neon'},
        ),
      );
      expect(container.read(ownBodyColorProvider), 'white');
      expect(container.read(ownAvatarLookProvider).bodyColor, isNull);
    });

    testWidgets('外观里选一个颜色:保存进资料(保留原有的键)', (tester) async {
      await pumpPage(tester);

      await tester.tap(find.byKey(const ValueKey('character_appearance')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('body_color_coral')));
      await settle(tester);

      expect(update.saved.single.avatarConfig, {
        'presetId': 'default',
        'bodyColor': 'coral',
      });
      expect(update.saved.single.nickname, '小周');
    });

    testWidgets('选了和现在一样的颜色:不保存', (tester) async {
      await pumpPage(
        tester,
        initial: const UserProfileEntity(
          uid: 'me',
          nickname: '小周',
          avatarConfig: {'bodyColor': 'coral'},
        ),
      );
      expect(find.text('珊瑚'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('character_appearance')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('body_color_coral')));
      await settle(tester);
      expect(update.saved, isEmpty);
    });

    testWidgets('还没选过颜色:外观这一行自己提醒;选白色也算选过', (tester) async {
      final container = await pumpPage(tester);
      expect(container.read(hasChosenBodyColorProvider), isFalse);
      expect(find.text('选一个颜色'), findsOneWidget);
      expect(find.text('白'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('character_appearance')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('body_color_white')));
      await settle(tester);

      expect(update.saved.single.avatarConfig['bodyColor'], 'white');
      container.read(profile.notifier).set(update.saved.single);
      await settle(tester);
      expect(container.read(hasChosenBodyColorProvider), isTrue);
      expect(find.text('选一个颜色'), findsNothing);
      expect(find.text('白'), findsOneWidget);
    });

    testWidgets('习惯动作:阶段够了以后,做得最多的那张卡的动作', (tester) async {
      final container = await pumpPage(
        tester,
        summary: const WorkoutSummary(totalCards: 12, growthPoints: 12),
        stats: const {
          'squat': CardStat(templateId: 'squat', total: 9, counted: 9),
          'plank': CardStat(templateId: 'plank', total: 3, counted: 3),
        },
        cards: [
          _card('squat').copyWith(motionId: 'squat'),
          _card('plank').copyWith(motionId: 'plank'),
        ],
      );
      expect(container.read(ownAvatarLookProvider).habit, 'squat');
      expect(find.byKey(const ValueKey('character_habit')), findsOneWidget);
      expect(find.text('习惯动作'), findsOneWidget);
    });

    testWidgets('第 1 阶段没有习惯动作', (tester) async {
      final container = await pumpPage(
        tester,
        summary: const WorkoutSummary(totalCards: 2, growthPoints: 2),
        stats: const {
          'squat': CardStat(templateId: 'squat', total: 2, counted: 2),
        },
        cards: [_card('squat').copyWith(motionId: 'squat')],
      );
      expect(container.read(ownAvatarLookProvider).habit, isNull);
      expect(find.byKey(const ValueKey('character_habit')), findsNothing);
    });

    testWidgets('保存失败:提示,颜色不变', (tester) async {
      final container = await pumpPage(tester);
      update.throwOnSave = StateError('offline');

      await tester.tap(find.byKey(const ValueKey('character_appearance')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('body_color_coral')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('没有保存成功,请稍后再试'), findsOneWidget);
      expect(container.read(ownBodyColorProvider), 'white');
    });

    testWidgets('资料还没读到:用备用的名字;右上角进设置', (tester) async {
      await pumpPage(tester, initial: null);
      expect(_text(tester, 'character_name'), '用户');

      await tester.tap(find.byKey(const ValueKey('character_open_settings')));
      expect(settingsOpened, 1);
    });

    testWidgets('小屏 + 大字号不溢出', (tester) async {
      await pumpPage(
        tester,
        initial: const UserProfileEntity(
          uid: 'me',
          nickname: '一个二十个字那么长那么长那么长的昵称啊',
        ),
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('设置(原来的「我的」页内容)', () {
    Future<void> pumpBody(
      WidgetTester tester, {
      required bool asSettings,
      VoidCallback? onClose,
    }) {
      return _pumpPlain(
        tester,
        MyPageBody(
          asSettings: asSettings,
          onClose: onClose,
          displayName: 'xiaoman',
          handle: 'a1b2c3',
          roomCount: 3,
          deckCount: 2,
          cardCount: 8,
          sessionCount: 12,
          totalDurationMin: 40,
          onOpenHistory: () {},
          onSignOut: () {},
        ),
      );
    }

    testWidgets('作为设置:标题是设置,有关闭;没有统计格和「运动」分组', (tester) async {
      var closed = 0;
      await pumpBody(tester, asSettings: true, onClose: () => closed++);

      expect(find.text('设置'), findsOneWidget);
      expect(find.text('我的'), findsNothing);
      expect(find.text('牌组'), findsNothing);
      expect(find.text('卡牌'), findsNothing);
      expect(find.text('运动'), findsNothing);
      // 属于用户的内容还在
      expect(find.text('昵称'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('settings_close')));
      expect(closed, 1);
    });

    testWidgets('不作为设置时和原来一样', (tester) async {
      await pumpBody(tester, asSettings: false);

      expect(find.text('我的'), findsOneWidget);
      expect(find.text('牌组'), findsOneWidget);
      expect(find.text('运动'), findsOneWidget);
      expect(find.byKey(const ValueKey('settings_close')), findsNothing);
    });
  });
}
