import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetbook/widgetbook.dart';

import '../core/l10n/l10n.dart';
import '../core/navigation/app_shell.dart';
import '../core/navigation/app_shell_index_provider.dart';
import '../core/theme/cofit_colors.dart';
import '../core/theme/cofit_dimens.dart';
import '../core/theme/cofit_theme.dart';
import '../core/widget/brand_splash.dart';
import '../core/widget/cofit_confirm_sheet.dart';
import '../core/widget/floating_dock.dart';
import '../features/action/domain/entity/action_source.dart';
import '../features/action/domain/entity/action_template_card.dart';
import '../features/action/domain/entity/action_type.dart';
import '../features/action/domain/entity/card_scene_tag.dart';
import '../features/action/presentation/action_template_usecase_provider.dart';
import '../features/action/presentation/view/card_library_page.dart';
import '../features/action/presentation/widget/action_card.dart';
import '../features/action/presentation/widget/action_type_style.dart';
import '../features/action/presentation/widget/card_fan.dart';
import '../features/action/presentation/widget/deck_list_body.dart';
import '../features/action/presentation/widget/deck_switcher.dart';
import '../features/action/presentation/widget/library_tab_body.dart';
import '../features/action/domain/entity/action_session_record.dart';
import '../features/action/presentation/widget/card_face_preview.dart';
import '../features/action/presentation/widget/workout_history_body.dart';
import '../features/auth/presentation/widget/auth_provider_button.dart';
import '../features/auth/presentation/widget/login_brand_block.dart';
import '../features/auth/presentation/widget/my_page_body.dart';
import '../features/avatar/domain/entity/avatar_motion.dart';
import '../features/avatar/presentation/renderer/avatar_renderer.dart';
import '../features/avatar/presentation/renderer/motion_clip_library.dart';
import '../features/avatar/presentation/renderer/rig/motion_clip.dart';
import '../features/avatar/presentation/renderer/rig_avatar_painter.dart';
import '../features/avatar/presentation/renderer/vector_avatar_renderer.dart';
import '../features/room/domain/entity/room_presence_member.dart';
import '../features/room/domain/entity/room_info_entity.dart';
import '../features/room/presentation/room_browser_provider.dart';
import '../features/room/presentation/view/report_sheet_view.dart';
import '../features/room/presentation/view/room_members_sheet_view.dart';
import '../features/room/presentation/widget/room_actions_sheet.dart';
import '../features/room/presentation/widget/room_connection_banner.dart';
import '../features/room/provider/room_connection_status_provider.dart';
import '../features/room/provider/member_nickname_provider.dart';
import '../features/room/provider/room_info_provider.dart';
import '../features/room/domain/entity/user_activity_status_entity.dart';
import '../features/room/presentation/widget/room_scene.dart';
import '../features/room/presentation/widget/room_top_bar.dart';

/// CoFit 组件画廊(Widgetbook)。
/// 独立入口,不初始化 Firebase/Ably:
///   flutter run -t lib/widgetbook/main.dart
/// 新增纯展示组件时,在这里注册对应 use-case(ui-implementation skill 第 7 步)。
void main() => runApp(const CoFitWidgetbook());

/// 画廊内示例卡片的预览宽度(仅供 Widgetbook 摆放,组件本身宽度由父级决定)。
const _previewCardWidth = 140.0;

class CoFitWidgetbook extends StatelessWidget {
  const CoFitWidgetbook({super.key});

  @override
  Widget build(BuildContext context) {
    // 无头验收用:--dart-define=WB_PATH=room/<component>/<use-case> 直接打开某用例
    // (路径规则:名称小写、空格→'-';见 WidgetbookNode.path)。
    const initialPath = String.fromEnvironment('WB_PATH');
    return Widgetbook.material(
      initialRoute: initialPath.isEmpty ? '/' : '/?path=$initialPath',
      addons: [
        MaterialThemeAddon(
          themes: [WidgetbookTheme(name: 'CoFit Dark', data: CoFitTheme.dark)],
        ),
        TextScaleAddon(min: 1, max: 1.6, initialScale: 1),
        ViewportAddon([
          IosViewports.iPhoneSE,
          IosViewports.iPhone13,
          IosViewports.iPhone13ProMax,
        ]),
      ],
      directories: [
        WidgetbookFolder(
          name: 'core',
          children: [
            WidgetbookComponent(
              name: 'CoFitConfirmSheet',
              useCases: [
                WidgetbookUseCase(name: 'danger', builder: _confirmDanger),
                WidgetbookUseCase(name: 'normal', builder: _confirmNormal),
              ],
            ),
            WidgetbookComponent(
              name: 'BrandSplash',
              useCases: [
                WidgetbookUseCase(
                  name: 'default',
                  builder: (_) => const BrandSplash(),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'action',
          children: [
            WidgetbookComponent(
              name: 'ActionCard',
              useCases: [
                WidgetbookUseCase(name: 'Playground', builder: _playground),
                WidgetbookUseCase(name: '全部状态一览', builder: _allStates),
              ],
            ),
            WidgetbookComponent(
              name: 'LibraryTabBody',
              useCases: [
                WidgetbookUseCase(name: '牌库 tab', builder: _libraryTab),
                WidgetbookUseCase(name: '卡面预览(#16)', builder: _cardPreview),
                WidgetbookUseCase(name: '运动历史(#18a)', builder: _historyBody),
              ],
            ),
            WidgetbookComponent(
              name: 'DeckListBody',
              useCases: [
                WidgetbookUseCase(name: '我的牌组 tab', builder: _deckList),
              ],
            ),
            WidgetbookComponent(
              name: 'CardLibraryPage(完整页)',
              useCases: [
                WidgetbookUseCase(name: '默认', builder: _cardLibraryPage),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'room',
          children: [
            WidgetbookComponent(
              name: 'RoomScene',
              useCases: [WidgetbookUseCase(name: '6 人房间', builder: _roomScene)],
            ),
            WidgetbookComponent(
              name: 'CardFan',
              useCases: [
                WidgetbookUseCase(name: 'Playground', builder: _cardFan),
              ],
            ),
            WidgetbookComponent(
              name: 'RoomTopBar + DeckChip',
              useCases: [WidgetbookUseCase(name: '默认', builder: _roomChrome)],
            ),
            WidgetbookComponent(
              name: 'DeckPopover(换牌组弹层)',
              useCases: [
                WidgetbookUseCase(
                  name: '手牌是我的牌组',
                  builder: (context) => _deckPopover(official: false),
                ),
                WidgetbookUseCase(
                  name: '手牌是官方牌组(复制并编辑)',
                  builder: (context) => _deckPopover(official: true),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'RoomActionsSheet',
              useCases: [
                WidgetbookUseCase(name: '成员(退出)', builder: _roomActionsMember),
                WidgetbookUseCase(
                  name: '房主(编辑/邀请/成员/举报/解散)',
                  builder: _roomActionsOwner,
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'RoomMembersSheetView',
              useCases: [
                WidgetbookUseCase(name: 'owner', builder: _roomMembersOwner),
                WidgetbookUseCase(name: 'member', builder: _roomMembersMember),
              ],
            ),
            WidgetbookComponent(
              name: 'RoomConnectionBanner',
              useCases: [
                WidgetbookUseCase(name: 'all', builder: _connectionBanners),
              ],
            ),
            WidgetbookComponent(
              name: 'ReportSheetView',
              useCases: [
                WidgetbookUseCase(name: 'default', builder: _reportSheet),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'avatar',
          children: [
            WidgetbookComponent(
              name: 'AvatarMotion(豆豆 8 基础状态)',
              useCases: [
                WidgetbookUseCase(
                  name: 'Playground',
                  builder: _avatarPlayground,
                ),
                WidgetbookUseCase(name: '全状态一览', builder: _avatarGallery),
                WidgetbookUseCase(name: '动作工作台', builder: _avatarWorkbench),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'auth',
          children: [
            WidgetbookComponent(
              name: 'MyPageBody',
              useCases: [WidgetbookUseCase(name: '我的页(10a)', builder: _myPage)],
            ),
            WidgetbookComponent(
              name: 'AuthProviderButton',
              useCases: [
                WidgetbookUseCase(name: '默认/加载中', builder: _authProviderButton),
              ],
            ),
            WidgetbookComponent(
              name: 'LoginBrandBlock',
              useCases: [
                WidgetbookUseCase(name: '品牌区(#19a)', builder: _loginBrand),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'core',
          children: [
            WidgetbookComponent(
              name: 'FloatingDock',
              useCases: [WidgetbookUseCase(name: '点击展开/收起', builder: _dock)],
            ),
            WidgetbookComponent(
              name: 'AppShell',
              useCases: [WidgetbookUseCase(name: '导航壳演示', builder: _appShell)],
            ),
          ],
        ),
      ],
    );
  }
}

Widget _avatarPlayground(BuildContext context) {
  final state = context.knobs.object.dropdown(
    label: '动画状态',
    options: AvatarMotionState.values,
    labelBuilder: (s) => s.name,
    initialOption: AvatarMotionState.exercise,
  );
  final type = context.knobs.object.dropdown(
    label: '动作类型',
    options: ActionType.values,
    labelBuilder: (t) => t.labelOf(context.l10n),
  );
  final tempo = context.knobs.object.dropdown(
    label: '节奏',
    options: AvatarTempo.values,
    labelBuilder: (t) => t.name,
  );
  final isSelf = context.knobs.boolean(label: '自己(白身+lime 环)');

  return Scaffold(
    body: Center(
      child: Builder(
        builder: (context) {
          final colors = Theme.of(context).extension<CoFitColors>()!;
          return const VectorAvatarRenderer().build(
            motion: AvatarMotion(state: state, actionType: type, tempo: tempo),
            appearance: AvatarAppearance(
              body: isSelf ? colors.textPrimary : colors.statusActive,
              aura: type.mainOf(colors),
              auraOpacity: CoFitOpacities.auraActive,
              headRing: isSelf
                  ? colors.primaryMain.withValues(alpha: CoFitOpacities.strong)
                  : null,
              ink: colors.bgApp,
            ),
            height: 200,
          );
        },
      ),
    ),
  );
}

/// 动作工作台(实施计划 P1 第 4 步):选 clip、定帧滑杆、四档尺寸、
/// 两个相位(0 / 0.5)并排看交替,剪影模式做 46px 辨识测试。
Widget _avatarWorkbench(BuildContext context) {
  final clip = context.knobs.object.dropdown(
    label: 'clip',
    options: MotionClipLibrary.all,
    labelBuilder: (c) => c.id,
    initialOption: MotionClipLibrary.all[2],
  );
  final hold = context.knobs.boolean(label: '定帧(用下方 t)');
  final t = context.knobs.double.slider(
    label: 't',
    initialValue: 0.5,
    min: 0,
    max: 1,
  );
  final silhouette = context.knobs.boolean(label: '剪影(纯白、无眼、无缝)');
  const sizes = [
    CoFitDimens.sizeFigureFriend,
    CoFitDimens.sizeFigureSelf,
    CoFitDimens.sizeFigureHero,
    200.0,
  ];

  return Scaffold(
    body: Builder(
      builder: (context) {
        final colors = Theme.of(context).extension<CoFitColors>()!;
        final appearance = AvatarAppearance(
          body: colors.textPrimary,
          aura: colors.primaryMain,
          auraOpacity: silhouette ? 0 : CoFitOpacities.auraActive,
          headRing: silhouette
              ? null
              : colors.primaryMain.withValues(alpha: CoFitOpacities.strong),
          ink: silhouette ? null : colors.bgApp,
        );
        Widget figure(double figureHeight, double phaseSeed) {
          final height = avatarViewboxHeight(figureHeight);
          if (hold) {
            return StaticAvatarFrame(
              clip: clip,
              appearance: appearance,
              height: height,
              t: t,
              phaseSeed: phaseSeed,
            );
          }
          return VectorAvatarFigure(
            motion: _motionForClip(clip),
            appearance: appearance,
            height: height,
            phaseSeed: phaseSeed,
          );
        }

        return Center(
          child: Wrap(
            spacing: CoFitDimens.spacingLg,
            runSpacing: CoFitDimens.spacingLg,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              for (final size in sizes)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        figure(size, 0),
                        if (size == sizes.last) ...[
                          const SizedBox(width: CoFitDimens.spacingMd),
                          figure(size, 0.5),
                        ],
                      ],
                    ),
                    const SizedBox(height: CoFitDimens.spacingXs),
                    Text(
                      size == sizes.last
                          ? '200 · 相位 0 / 0.5'
                          : '${size.toInt()}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    ),
  );
}

/// 工作台用:clip → 能驱动 VectorAvatarFigure 的指令(P2 起改为 motionId)。
AvatarMotion _motionForClip(MotionClip clip) {
  for (final entry in MotionClipLibrary.prototypes.entries) {
    if (entry.value == clip) {
      return AvatarMotion(
        state: AvatarMotionState.exercise,
        actionType: entry.key,
      );
    }
  }
  return switch (clip.id) {
    'windup' => const AvatarMotion(state: AvatarMotionState.windup),
    'paused' => const AvatarMotion(state: AvatarMotionState.paused),
    'finish' => const AvatarMotion(state: AvatarMotionState.finish),
    _ => AvatarMotion.idle(),
  };
}

Widget _avatarGallery(BuildContext context) {
  final colors = Theme.of(context).extension<CoFitColors>()!;

  Widget cell(String caption, AvatarMotion motion, {Color? aura}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const VectorAvatarRenderer().build(
          motion: motion,
          appearance: AvatarAppearance(
            body: colors.textPrimary,
            aura: aura ?? colors.primaryMain,
            auraOpacity: CoFitOpacities.auraActive,
            headRing: colors.primaryMain.withValues(
              alpha: CoFitOpacities.strong,
            ),
          ),
          height: 120,
        ),
        const SizedBox(height: 8),
        Text(caption, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }

  return Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Wrap(
          spacing: 24,
          runSpacing: 24,
          alignment: WrapAlignment.center,
          children: [
            cell('待机', AvatarMotion.idle()),
            cell('起手 ×1', const AvatarMotion(state: AvatarMotionState.windup)),
            cell(
              '力量·蹲起',
              const AvatarMotion(
                state: AvatarMotionState.exercise,
                actionType: ActionType.strength,
              ),
              aura: colors.typeStrength,
            ),
            cell(
              '有氧·原地跑',
              const AvatarMotion(
                state: AvatarMotionState.exercise,
                actionType: ActionType.cardio,
              ),
              aura: colors.typeCardio,
            ),
            cell(
              '核心·支撑',
              const AvatarMotion(
                state: AvatarMotionState.exercise,
                actionType: ActionType.core,
              ),
              aura: colors.typeCore,
            ),
            cell(
              '柔韧·伸展',
              const AvatarMotion(
                state: AvatarMotionState.exercise,
                actionType: ActionType.flexibility,
              ),
              aura: colors.typeFlexibility,
            ),
            cell(
              '暂停',
              const AvatarMotion(state: AvatarMotionState.paused),
              aura: colors.statusPaused,
            ),
            cell('完成 ×1', const AvatarMotion(state: AvatarMotionState.finish)),
          ],
        ),
      ),
    ),
  );
}

Widget _myPage(BuildContext context) {
  return Scaffold(
    body: SafeArea(
      child: MyPageBody(
        displayName: 'xiaoman',
        handle: 'a1b2c3',
        email: 'xiaoman@example.com',
        roomCount: 3,
        deckCount: 3,
        cardCount: 8,
        onEditAvatar: () {},
        onSignOut: () {},
      ),
    ),
  );
}

Widget _loginBrand(BuildContext context) {
  return const Scaffold(body: Center(child: LoginBrandBlock()));
}

Widget _cardPreview(BuildContext context) {
  return Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: const [
          CardFacePreview(
            name: '壶铃摆荡',
            type: ActionType.strength,
            durationSec: 480,
            intensityLabel: '中等',
          ),
          CardFacePreview(
            name: '壶铃摆荡',
            type: ActionType.strength,
            durationSec: 480,
            intensityLabel: '中等',
            source: ActionSource.custom,
            large: true,
          ),
        ],
      ),
    ),
  );
}

Widget _historyBody(BuildContext context) {
  final now = DateTime.now();
  return Scaffold(
    body: SafeArea(
      child: WorkoutHistoryBody(
        now: now,
        records: [
          ActionSessionRecord(
            sessionId: 's1',
            roomId: 'r1',
            userId: 'u1',
            templateId: 't1',
            templateName: '开合跳',
            actionKey: 'cardio',
            durationSec: 300,
            startedAt: now.subtract(const Duration(minutes: 6)),
            completedAt: now.subtract(const Duration(minutes: 1)),
          ),
          ActionSessionRecord(
            sessionId: 's2',
            roomId: 'r1',
            userId: 'u1',
            templateId: 't2',
            templateName: '深蹲',
            actionKey: 'strength',
            durationSec: 600,
            startedAt: now.subtract(const Duration(days: 1, minutes: 12)),
            completedAt: now.subtract(const Duration(days: 1)),
          ),
        ],
      ),
    ),
  );
}

/// widgetbook 演示用:壳初始停在牌库 tab。
class _ShellIndexAtLibrary extends AppShellIndexNotifier {
  @override
  int build() => 1;
}

Widget _roomActionsMember(BuildContext context) {
  return const Scaffold(
    body: Center(child: RoomActionsSheet(roomName: '考研自习室', isOwner: false)),
  );
}

Widget _roomActionsOwner(BuildContext context) {
  return const Scaffold(
    body: Center(child: RoomActionsSheet(roomName: '考研自习室', isOwner: true)),
  );
}

// ---- 成员管理 / 举报 sheet:用 provider 覆盖喂假数据,不碰 Firebase ----

const _wbRoomId = 'wb-room';

final _wbRoom = RoomInfoEntity.fromMap({
  'roomId': _wbRoomId,
  'name': '晨练小队',
  'ownerId': 'owner',
  'members': {
    'owner': {'role': 'owner'},
    'alice': {'role': 'member'},
    'bob': {'role': 'member'},
    'carol': {'role': 'member'},
  },
});

const _wbPresence = [
  RoomPresenceMember(clientId: 'c1', userId: 'owner', nickname: '队长'),
  RoomPresenceMember(clientId: 'c2', userId: 'alice', nickname: '小爱'),
];

Widget _withRoomOverrides(Widget child) {
  return ProviderScope(
    overrides: [
      roomInfoProvider(_wbRoomId).overrideWith((ref) => Stream.value(_wbRoom)),
      roomPresenceByIdProvider(_wbRoomId).overrideWithValue(_wbPresence),
      memberNicknameProvider('bob').overrideWith((ref) => Stream.value('鲍勃')),
      memberNicknameProvider('carol').overrideWith((ref) => Stream.value(null)),
    ],
    child: Scaffold(
      body: Align(alignment: Alignment.bottomCenter, child: child),
    ),
  );
}

Widget _roomMembersOwner(BuildContext context) {
  return _withRoomOverrides(
    const RoomMembersSheetView(roomId: _wbRoomId, viewerId: 'owner'),
  );
}

Widget _roomMembersMember(BuildContext context) {
  return _withRoomOverrides(
    const RoomMembersSheetView(roomId: _wbRoomId, viewerId: 'alice'),
  );
}

Widget _reportSheet(BuildContext context) {
  return _withRoomOverrides(
    const ReportSheetView(
      roomId: _wbRoomId,
      roomName: '晨练小队',
      reporterId: 'alice',
    ),
  );
}

Widget _confirmDanger(BuildContext context) {
  return const Scaffold(
    body: Align(
      alignment: Alignment.bottomCenter,
      child: CoFitConfirmSheet(
        title: '退出「考研自习室」?',
        message: '退出后需要重新受邀或输入房间 ID 才能回来。',
        confirmLabel: '退出房间',
        danger: true,
        icon: Icons.logout_rounded,
      ),
    ),
  );
}

Widget _confirmNormal(BuildContext context) {
  return const Scaffold(
    body: Align(
      alignment: Alignment.bottomCenter,
      child: CoFitConfirmSheet(
        title: '设为当前牌组?',
        message: '房间里的扇形手牌会切换到这一组。',
        confirmLabel: '设为当前',
        icon: Icons.style_rounded,
      ),
    ),
  );
}

Widget _connectionBanners(BuildContext context) {
  return Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          for (final status in RoomConnectionStatus.values)
            RoomConnectionBanner(status: status),
        ],
      ),
    ),
  );
}

Widget _authProviderButton(BuildContext context) {
  return Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthProviderButton(
              apple: true,
              icon: const Icon(Icons.apple_rounded),
              label: '通过 Apple 登录',
              onPressed: () {},
            ),
            const SizedBox(height: 16),
            AuthProviderButton(
              icon: const Icon(Icons.g_mobiledata_rounded),
              label: '通过 Google 登录',
              onPressed: () {},
            ),
            const SizedBox(height: 16),
            const AuthProviderButton(
              icon: Icon(Icons.g_mobiledata_rounded),
              label: '通过 Google 登录',
              isLoading: true,
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _dock(BuildContext context) {
  return Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: FloatingDock(
        destinations: AppShell.destinationsOf(context),
        currentIndex: 1,
        onSelect: (_) {},
      ),
    ),
  );
}

Widget _appShell(BuildContext context) {
  Widget page(String label) => Scaffold(body: Center(child: Text(label)));
  return ProviderScope(
    overrides: [
      templateCardsProvider.overrideWith((ref) async => _sampleLibrary()),
      appShellIndexProvider.overrideWith(_ShellIndexAtLibrary.new),
    ],
    child: AppShell(
      pages: [
        page('房间(RoomMainView,需真实 presence)'),
        const CardLibraryPage(),
        page('我的(P5 重做)'),
      ],
    ),
  );
}

List<RoomPresenceMember> _sampleMembers() {
  RoomPresenceMember member(
    String id,
    UserActivityState state, {
    String? action,
    int? remaining,
  }) {
    return RoomPresenceMember(
      clientId: id,
      userId: id,
      activityStatus: UserActivityStatusEntity(
        activityState: state,
        templateName: action,
        remainingSec: remaining,
        durationSec: remaining == null ? null : remaining * 2,
      ),
    );
  }

  return [
    member('user_a', UserActivityState.active, action: '深蹲', remaining: 300),
    member('user_b', UserActivityState.active, action: '开合跳', remaining: 120),
    member('user_c', UserActivityState.paused, action: '平板支撑'),
    member('user_d', UserActivityState.idle),
    member('user_e', UserActivityState.active, action: '硬拉', remaining: 500),
    member('me', UserActivityState.active, action: '波比跳', remaining: 90),
  ];
}

Widget _roomScene(BuildContext context) {
  return Scaffold(
    body: SafeArea(
      child: RoomScene(
        members: _sampleMembers(),
        selfUserId: 'me',
        renderer: const VectorAvatarRenderer(),
      ),
    ),
  );
}

Widget _cardFan(BuildContext context) {
  final focused = context.knobs.boolean(label: '聚焦模式');
  final center = context.knobs.double
      .slider(label: '中心卡下标', initialValue: 2, min: 0, max: 4)
      .round();
  final cards = _sampleLibrary().take(5).toList();
  return Scaffold(
    body: Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: CardFan(
            cards: cards,
            focused: focused,
            centerIndex: center,
            onPlay: (_) {},
          ),
        ),
      ],
    ),
  );
}

Widget _roomChrome(BuildContext context) {
  return Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RoomTopBar(
              roomName: '考研自习室',
              memberCount: 6,
              activeCount: 4,
              roomIndex: 3,
              roomTotal: 3,
            ),
            const Spacer(),
            DeckChip(deckName: '考研自习室', open: false, onTap: () {}),
          ],
        ),
      ),
    ),
  );
}

Widget _deckPopover({required bool official}) {
  return Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(CoFitDimens.spacingLg),
      child: Align(
        alignment: Alignment.bottomLeft,
        child: DeckPopover(
          current: official
              ? const DeckSwitcherEntry(
                  ref: 'official:anytime',
                  name: '随手动一动',
                  cardCount: 5,
                  isOfficial: true,
                )
              : const DeckSwitcherEntry(
                  ref: 'deck_1',
                  name: '考研自习室',
                  cardCount: 5,
                ),
          recent: const [
            DeckSwitcherEntry(
              ref: 'official:desk_3min',
              name: '工位 3 分钟',
              cardCount: 4,
            ),
            DeckSwitcherEntry(ref: 'deck_2', name: '晨间唤醒', cardCount: 4),
          ],
          onSelect: (_) {},
          onEditCurrent: () {},
          onDetailCurrent: () {},
          onSeeAll: () {},
        ),
      ),
    ),
  );
}

List<ActionTemplateCard> _sampleLibrary() => [
  _sample(),
  _sample(
    type: ActionType.strength,
    source: ActionSource.custom,
    name: '壶铃摆荡',
    durationSec: 480,
  ),
  _sample(type: ActionType.strength, name: '硬拉', durationSec: 720),
  _sample(type: ActionType.cardio, durationSec: 300),
  _sample(
    type: ActionType.cardio,
    source: ActionSource.friendShared,
    name: '高抬腿',
    durationSec: 240,
  ),
  _sample(type: ActionType.core, durationSec: 180),
  _sample(type: ActionType.core, name: '卷腹', durationSec: 360),
  _sample(type: ActionType.flexibility, durationSec: 300),
];

Widget _libraryTab(BuildContext context) {
  return Scaffold(body: LibraryTabBody(cards: _sampleLibrary()));
}

Widget _deckList(BuildContext context) {
  return Scaffold(
    body: DeckListBody(
      mine: const [
        DeckListEntry(
          ref: 'deck_1',
          name: '考研自习室',
          cardCount: 5,
          traits: '约 4 分钟 · 安静',
          accentType: ActionType.strength,
        ),
        DeckListEntry(
          ref: 'deck_2',
          name: '晨间唤醒',
          cardCount: 4,
          traits: '约 3 分钟',
          accentType: ActionType.cardio,
        ),
      ],
      official: const [
        DeckListEntry(
          ref: 'official:move_a_little',
          name: '随手动一动',
          cardCount: 6,
          traits: '约 5 分钟 · 不出汗',
          accentType: ActionType.flexibility,
        ),
      ],
      activeRef: 'deck_1',
      onDeckTap: (_) {},
      onMyDeckMenuAction: (_, _) {},
      onCreateDeck: () {},
    ),
  );
}

Widget _cardLibraryPage(BuildContext context) {
  return ProviderScope(
    overrides: [
      templateCardsProvider.overrideWith((ref) async => _sampleLibrary()),
    ],
    child: const CardLibraryPage(),
  );
}

ActionTemplateCard _sample({
  ActionType type = ActionType.strength,
  ActionSource source = ActionSource.official,
  String? name,
  int durationSec = 600,
}) {
  const names = {
    ActionType.strength: '深蹲',
    ActionType.cardio: '开合跳',
    ActionType.core: '平板支撑',
    ActionType.flexibility: '肩颈拉伸',
  };
  // 卡面 v2:样例带上动作(卡面上的定格姿势)与场景标签。
  const motions = {
    ActionType.strength: 'squat',
    ActionType.cardio: 'jumping_jack',
    ActionType.core: 'plank',
    ActionType.flexibility: 'neck_stretch',
  };
  const tags = {
    ActionType.strength: [CardSceneTag.quiet, CardSceneTag.desk],
    ActionType.cardio: <CardSceneTag>[],
    ActionType.core: [CardSceneTag.quiet],
    ActionType.flexibility: [
      CardSceneTag.quiet,
      CardSceneTag.desk,
      CardSceneTag.noSweat,
      CardSceneTag.bed,
    ],
  };
  return ActionTemplateCard(
    id: 'preview_${type.name}_${name ?? names[type]!}',
    name: name ?? names[type]!,
    type: type,
    rawType: type.name,
    source: source,
    ablyActionId: 'preview',
    defaultDurationSec: durationSec,
    motionId: motions[type],
    tags: source == ActionSource.official ? tags[type]! : const [],
  );
}

Widget _playground(BuildContext context) {
  final type = context.knobs.object.dropdown(
    label: '类型',
    options: ActionType.values,
    labelBuilder: (t) => t.labelOf(context.l10n),
  );
  final source = context.knobs.object.dropdown(
    label: '来源',
    options: ActionSource.values,
    labelBuilder: (s) => s.name,
  );
  final selected = context.knobs.boolean(label: '已入组 selected');
  final editing = context.knobs.boolean(label: '编辑态 editing');
  final width = context.knobs.double.slider(
    label: '父级宽度(演示响应式)',
    initialValue: _previewCardWidth,
    min: 100,
    max: 260,
  );

  return Scaffold(
    body: Center(
      child: SizedBox(
        width: width,
        child: ActionCard(
          card: _sample(type: type, source: source),
          selected: selected,
          editing: editing,
          onTap: () {},
          onShare: () {},
          onRemove: () {},
        ),
      ),
    ),
  );
}

Widget _allStates(BuildContext context) {
  Widget item(String caption, Widget card) {
    return SizedBox(
      width: _previewCardWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          card,
          const SizedBox(height: 8),
          Text(caption, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }

  return Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Wrap(
          spacing: 20,
          runSpacing: 24,
          alignment: WrapAlignment.center,
          children: [
            item('官方 · 力量', ActionCard(card: _sample())),
            item(
              '自建 · 有氧(分享↗)',
              ActionCard(
                card: _sample(
                  type: ActionType.cardio,
                  source: ActionSource.custom,
                  durationSec: 480,
                ),
                onShare: () {},
              ),
            ),
            item(
              '好友分享 · 核心',
              ActionCard(
                card: _sample(
                  type: ActionType.core,
                  source: ActionSource.friendShared,
                ),
              ),
            ),
            item(
              '已入组 ✓ · 柔韧',
              ActionCard(
                card: _sample(type: ActionType.flexibility),
                selected: true,
              ),
            ),
            item(
              '编辑态(移除角标)',
              ActionCard(card: _sample(), editing: true, onRemove: () {}),
            ),
            item(
              '长名称截断',
              ActionCard(card: _sample(name: '超长名称的动作卡片应当省略号截断不换行')),
            ),
          ],
        ),
      ),
    ),
  );
}
