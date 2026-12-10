import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../action/domain/entity/action_type.dart';
import '../../../action/presentation/widget/action_type_style.dart';
import '../../../avatar/domain/entity/avatar_look.dart';
import '../../../avatar/domain/entity/avatar_motion.dart';
import '../../../avatar/presentation/avatar_look_appearance.dart';
import '../../../avatar/presentation/motion/avatar_motion_sequencer.dart';
import '../../../avatar/presentation/renderer/avatar_renderer.dart';
import '../../../avatar/presentation/renderer/motion_clip_library.dart';
import '../../domain/entity/user_activity_status_entity.dart';

/// 小人头顶冒出来的一个表情(加油,change add-cheer)。[token] 变了就重新播一次。
@immutable
class AvatarReaction {
  const AvatarReaction({required this.glyph, required this.token});

  final String glyph;
  final Object token;
}

/// 单个漂浮小人气泡(#6b + #14a 动作集):
/// 业务状态(idle/active/paused)经 [AvatarMotionSequencer] 编排为
/// 起手/loop/完成 的视觉序列,交给注入的 [AvatarRenderer] 播放。
///
/// 配色(2026-12-10 起:add-character-growth 的种子版本,按 avatar_bean_spec §4;
/// 取代 #6b 的「好友整个小人 = 状态色」):
/// - 身体 = 这个人自己选的身体色([look],没选过是白);
/// - 运动状态用沿身体的描边表示:自己 lime@90 常亮;好友 运动中 lime / 暂停 amber /
///   挂机 无描边,并且整体 `avatarInactive` 透明度;
/// - 光圈:运动中 = 类型色 @28%,暂停 = amber @25%,待机 = 自己 lime / 好友 身体色 @18%;
/// - 成长的记号(外环、纹样、星、胸前徽记)来自 [look] 的阶段;
/// - 习惯动作:[look] 带着一个认识的动作时,待机中每隔一阵做一小会儿(不算运动中:
///   没有状态描边,好友仍是变淡的);「减少动态效果」时不做;
/// - 升阶:[look] 的升阶记号换了新值(而且是刚才的)→ 头顶庆祝一下;
/// - 离线([offline]):沿用 #20c 非活跃形态——灰身、无光圈、无记号,整体
///   `avatarInactive` 透明度,状态行「离线」。
class AvatarBubble extends StatefulWidget {
  const AvatarBubble({
    required this.name,
    required this.state,
    required this.renderer,
    this.actionType,
    this.motionId,
    this.tempo = AvatarTempo.standard,
    this.chipText,
    this.isSelf = false,
    this.offline = false,
    this.grounded = false,
    this.groundedReaction = true,
    this.labelOpacity = 1,
    this.phaseSeed = 0,
    this.clockSynced = false,
    this.reaction,
    this.look = AvatarLook.none,
    super.key,
  });

  final String name;
  final UserActivityState state;
  final AvatarRenderer renderer;

  /// 运动中的动作类型(决定 loop 原型与光圈类型色)。
  final ActionType? actionType;

  /// 具体动作 clip id(P2);null/未知 → 类型原型。
  final String? motionId;
  final AvatarTempo tempo;

  /// 动作说明(如「深蹲 10min」),null 时按状态显示占位文案。
  final String? chipText;
  final bool isSelf;

  /// 房间成员但当前不在线(无 presence):变暗待机形态。
  final bool offline;

  /// 站在今日面板上沿(台上):待机改为站立,不上下浮动。
  final bool grounded;

  /// [grounded] 变化时是否播蓄力-腾空-落地的 ×1 反应(只在待机时生效)。
  final bool groundedReaction;

  /// 名字行与状态行的透明度(台上时由外部淡出)。
  final double labelOpacity;

  /// 0–1 相位偏移(由 userId hash 派生),避免全房间齐步走。
  final double phaseSeed;

  /// 循环动作按系统时钟对齐:和另一个 [phaseSeed] 相同的小人同拍(跟一张)。
  final bool clockSynced;

  /// 头顶正在冒的表情(有人给 TA 加油);null = 没有。
  final AvatarReaction? reaction;

  /// 这个人的小人的样子:身体色、成长阶段、星、徽记。
  final AvatarLook look;

  @override
  State<AvatarBubble> createState() => _AvatarBubbleState();
}

class _AvatarBubbleState extends State<AvatarBubble> {
  late final AvatarMotionSequencer _sequencer = AvatarMotionSequencer()
    ..onLogicalState(
      widget.state,
      actionType: widget.actionType,
      motionId: widget.motionId,
      tempo: widget.tempo,
    )
    ..onGrounded(widget.grounded, react: false);

  Timer? _habitTimer;
  Timer? _celebrationTimer;

  /// 正在头顶庆祝的升阶;有人加油时让给加油的表情。
  AvatarReaction? _celebration;

  @override
  void initState() {
    super.initState();
    _scheduleHabit();
  }

  @override
  void dispose() {
    _habitTimer?.cancel();
    _celebrationTimer?.cancel();
    super.dispose();
  }

  /// 这个小人现在会做的习惯动作;离线、没有、不认识的动作 → null。
  String? _habitOf(AvatarBubble bubble) {
    final id = bubble.look.habit;
    if (bubble.offline || id == null || MotionClipLibrary.byId(id) == null) {
      return null;
    }
    return id;
  }

  /// 约好下一次习惯动作:最短间隔 + 按 [AvatarBubble.phaseSeed] 错开的一段,
  /// 所以一个房间里的小人不会同时做。
  void _scheduleHabit() {
    _habitTimer?.cancel();
    _habitTimer = null;
    if (_habitOf(widget) == null) {
      return;
    }
    final wait =
        CoFitMotion.habitInterval +
        CoFitMotion.habitIntervalSpread * widget.phaseSeed.clamp(0.0, 1.0);
    _habitTimer = Timer(wait, () {
      if (!mounted) {
        return;
      }
      final id = _habitOf(widget);
      // 不在待机时这一次就跳过,等下一次。
      if (id != null &&
          !MediaQuery.disableAnimationsOf(context) &&
          _sequencer.playHabit(id)) {
        setState(() {});
      }
      _scheduleHabit();
    });
  }

  /// 升阶记号换了新值、而且是刚才的 → 庆祝一下。离线变在线时带来的旧记号不算。
  void _celebrateIfLeveledUp(AvatarBubble oldWidget) {
    final at = widget.look.levelUpAt;
    if (at == null ||
        at == oldWidget.look.levelUpAt ||
        widget.offline ||
        oldWidget.offline) {
      return;
    }
    final age = DateTime.now().millisecondsSinceEpoch - at;
    if (age.abs() > CoFitMotion.levelUpFreshness.inMilliseconds) {
      return;
    }
    _celebrationTimer?.cancel();
    _celebration = AvatarReaction(glyph: levelUpGlyph, token: 'level_up_$at');
    _celebrationTimer = Timer(CoFitMotion.cheerPop, () {
      if (mounted) {
        setState(() => _celebration = null);
      }
    });
    setState(() {});
  }

  @override
  void didUpdateWidget(AvatarBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_habitOf(oldWidget) != _habitOf(widget)) {
      _scheduleHabit();
    }
    _celebrateIfLeveledUp(oldWidget);
    final logicalChanged = _sequencer.onLogicalState(
      widget.state,
      actionType: widget.actionType,
      motionId: widget.motionId,
      tempo: widget.tempo,
    );
    final groundedChanged = _sequencer.onGrounded(
      widget.grounded,
      react: widget.groundedReaction,
    );
    final changed = logicalChanged || groundedChanged;
    if (changed) {
      setState(() {});
    }
  }

  void _handleOneShotComplete() {
    if (mounted && _sequencer.onOneShotComplete()) {
      setState(() {});
    }
  }

  Color _statusColor(CoFitColors colors) => switch (widget.state) {
    UserActivityState.active => colors.statusActive,
    UserActivityState.paused => colors.statusPaused,
    UserActivityState.idle => colors.statusIdle,
  };

  String _fallbackChip(AppLocalizations l10n) => switch (widget.state) {
    UserActivityState.active => l10n.roomStateActive,
    UserActivityState.paused => l10n.roomStatePaused,
    UserActivityState.idle => l10n.roomStateIdle,
  };

  AvatarAppearance _resolveAppearance(CoFitColors colors) {
    if (widget.offline) {
      return AvatarAppearance(
        body: colors.statusIdle,
        aura: colors.statusIdle,
        auraOpacity: 0,
        ink: colors.bgApp,
      );
    }
    final body = bodyColorOfLook(widget.look);
    final typeColor = widget.actionType?.mainOf(colors);
    final motion = _sequencer.current;

    // 光圈与好友的状态描边都跟着正在播的动作走(完成动作播完之前仍算运动中)。
    final (
      Color aura,
      double auraOpacity,
      Color? friendOutline,
    ) = switch (motion.state) {
      AvatarMotionState.exercise ||
      AvatarMotionState.windup ||
      AvatarMotionState.finish => (
        typeColor ?? colors.primaryMain,
        CoFitOpacities.auraActive,
        colors.statusActive,
      ),
      AvatarMotionState.paused => (
        colors.statusPaused,
        CoFitOpacities.auraPaused,
        colors.statusPaused,
      ),
      AvatarMotionState.idle ||
      AvatarMotionState.habit ||
      AvatarMotionState.board ||
      AvatarMotionState.leave => (
        widget.isSelf ? colors.primaryMain : body,
        CoFitOpacities.glow,
        null,
      ),
    };

    return AvatarAppearance(
      body: body,
      aura: aura,
      auraOpacity: auraOpacity,
      headRing: widget.isSelf
          ? colors.primaryMain.withValues(alpha: CoFitOpacities.strong)
          : friendOutline,
      ink: colors.bgApp,
      growth: growthMarksOf(widget.look, colors),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final statusColor = _statusColor(colors);

    final figureHeight = widget.isSelf
        ? CoFitDimens.sizeFigureSelf
        : CoFitDimens.sizeFigureFriend;
    // token 定义的是形体高 → 换算出含光圈的视框高(豆豆 82/100)。
    final viewboxHeight = avatarViewboxHeight(figureHeight);

    final bubble = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            widget.renderer.build(
              motion: _sequencer.current,
              appearance: _resolveAppearance(colors),
              height: viewboxHeight,
              phaseSeed: widget.phaseSeed,
              clockSynced: widget.clockSynced,
              onOneShotComplete: _handleOneShotComplete,
            ),
            if (widget.reaction ?? _celebration case final reaction?)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                // 整个表情放在小人视框上沿之上。
                child: FractionalTranslation(
                  translation: const Offset(0, -1),
                  child: Center(
                    child: _ReactionPop(
                      key: ValueKey(reaction.token),
                      glyph: reaction.glyph,
                    ),
                  ),
                ),
              ),
          ],
        ),
        Opacity(
          opacity: widget.labelOpacity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: CoFitDimens.spacingXs),
              Text(
                widget.name,
                style: textTheme.labelSmall?.copyWith(
                  color: widget.isSelf
                      ? colors.primaryMain
                      : colors.textSecondary,
                  fontWeight: CoFitFontWeights.label,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                widget.offline
                    ? context.l10n.roomMemberOffline
                    : (widget.chipText ?? _fallbackChip(context.l10n)),
                style: textTheme.labelSmall?.copyWith(
                  color: widget.offline ? colors.textTertiary : statusColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
    // 离线的成员、在线但没在运动的好友(做习惯动作也算没在运动):整体变淡
    // (avatar_bean_spec §4)。
    final motionState = _sequencer.current.state;
    final dimmed =
        widget.offline ||
        (!widget.isSelf &&
            (motionState == AvatarMotionState.idle ||
                motionState == AvatarMotionState.habit));
    if (!dimmed) {
      return bubble;
    }
    return Opacity(opacity: CoFitOpacities.avatarInactive, child: bubble);
  }
}

/// 头顶的表情:冒出 → 停留 → 淡出,同时慢慢往上飘。「减少动态效果」时只淡入淡出。
class _ReactionPop extends StatelessWidget {
  const _ReactionPop({required this.glyph, super.key});

  final String glyph;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final text = ExcludeSemantics(
      child: Text(
        glyph,
        key: const ValueKey('avatar_reaction'),
        style: const TextStyle(fontSize: CoFitDimens.sizeCheerGlyph),
      ),
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: CoFitMotion.cheerPop,
      child: text,
      builder: (context, t, child) {
        final popIn = (t / CoFitDecor.cheerPopInFraction).clamp(0.0, 1.0);
        final fadeOut = t <= CoFitDecor.cheerFadeOutFrom
            ? 1.0
            : (1 - t) / (1 - CoFitDecor.cheerFadeOutFrom);
        final opacity = (popIn * fadeOut).clamp(0.0, 1.0);
        if (reduceMotion) {
          return Opacity(opacity: opacity, child: child);
        }
        final scale =
            CoFitDecor.cheerStartScale +
            (1 - CoFitDecor.cheerStartScale) *
                Curves.easeOutBack.transform(popIn);
        return Transform.translate(
          offset: Offset(
            0,
            -CoFitDimens.sizeCheerRise * Curves.easeOut.transform(t),
          ),
          child: Opacity(
            opacity: opacity,
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
    );
  }
}
