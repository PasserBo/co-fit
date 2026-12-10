import 'package:flutter/material.dart';

import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/entity/avatar_motion.dart';
import 'avatar_renderer.dart';
import 'motion_clip_library.dart';
import 'rig/motion_clip.dart';
import 'rig/rig.dart';
import 'rig_avatar_painter.dart';

/// 对齐循环动画用的时钟(测试里替换)。
@visibleForTesting
DateTime Function() avatarBeatClock = DateTime.now;

/// 周期为 [period] 的循环在 [now] 这一刻的进度(0–1):只和时钟有关,
/// 所以同一台设备上周期相同的循环严格同拍,不同设备之间只差时钟误差。
double clockPhaseOf(DateTime now, Duration period) {
  final periodUs = period.inMicroseconds;
  if (periodUs <= 0) {
    return 0;
  }
  return (now.microsecondsSinceEpoch % periodUs) / periodUs;
}

/// 习惯动作播几遍:凑到 [CoFitMotion.habitPlay] 左右,至少一遍、至多
/// [CoFitDecor.habitMaxLoops] 遍(慢动作一遍就够,快动作多做几下)。
int habitLoopsOf(Duration period) {
  final periodMs = period.inMilliseconds;
  if (periodMs <= 0) {
    return 1;
  }
  final loops = (CoFitMotion.habitPlay.inMilliseconds / periodMs).round();
  return loops.clamp(1, CoFitDecor.habitMaxLoops);
}

/// Flutter 原生实现:豆豆骨架(Rig)+ clip 数据(MotionClipLibrary)+ CustomPaint。
/// 一个小人一个 AnimationController;状态切换从 0 重启,×1 过渡播完回调编排器。
class VectorAvatarRenderer extends AvatarRenderer {
  const VectorAvatarRenderer();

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
    return VectorAvatarFigure(
      key: key,
      motion: motion,
      appearance: appearance,
      height: height,
      phaseSeed: phaseSeed,
      clockSynced: clockSynced,
      onOneShotComplete: onOneShotComplete,
    );
  }
}

class VectorAvatarFigure extends StatefulWidget {
  const VectorAvatarFigure({
    required this.motion,
    required this.appearance,
    required this.height,
    this.phaseSeed = 0,
    this.clockSynced = false,
    this.onOneShotComplete,
    super.key,
  });

  final AvatarMotion motion;
  final AvatarAppearance appearance;
  final double height;
  final double phaseSeed;

  /// 循环动画按系统时钟对齐(见 [AvatarRenderer.build])。
  final bool clockSynced;
  final VoidCallback? onOneShotComplete;

  /// 视框 80×100,宽高比固定。
  static const aspectRatio = Rig.viewWidth / Rig.viewHeight;

  @override
  State<VectorAvatarFigure> createState() => _VectorAvatarFigureState();
}

class _VectorAvatarFigureState extends State<VectorAvatarFigure>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late MotionClip _clip = MotionClipLibrary.resolve(widget.motion);

  /// 习惯动作还要再播几遍(它用的是循环动作,播够时长就结束)。
  int _habitLoopsLeft = 0;

  bool get _isHabit => widget.motion.state == AvatarMotionState.habit;

  /// 循环着播(待机、运动中、暂停);习惯动作虽然用循环动作,但只播几遍。
  bool get _loops => _clip.loop && !_isHabit;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status != AnimationStatus.completed || _loops) {
        return;
      }
      if (_isHabit && _habitLoopsLeft > 0) {
        _habitLoopsLeft -= 1;
        _controller.forward(from: 0);
        return;
      }
      widget.onOneShotComplete?.call();
    });
    _restart();
  }

  @override
  void didUpdateWidget(VectorAvatarFigure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.motion != widget.motion) {
      _clip = MotionClipLibrary.resolve(widget.motion);
      _restart();
    } else if (widget.clockSynced && !oldWidget.clockSynced && _loops) {
      // 中途开始对齐(有人开始跟着做):跳到时钟对应的进度继续循环。
      _restart();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _tempoMultiplier(AvatarTempo tempo) => switch (tempo) {
    AvatarTempo.slow => CoFitDecor.tempoSlow,
    AvatarTempo.standard => 1.0,
    AvatarTempo.fast => CoFitDecor.tempoFast,
  };

  Duration _durationFor(AvatarMotion motion, MotionClip clip) {
    if (motion.state == AvatarMotionState.exercise) {
      return clip.period * _tempoMultiplier(motion.tempo);
    }
    return clip.period;
  }

  void _restart() {
    _controller
      ..stop()
      ..duration = _durationFor(widget.motion, _clip)
      ..reset();
    _habitLoopsLeft = _isHabit ? habitLoopsOf(_clip.period) - 1 : 0;
    if (_loops) {
      if (widget.clockSynced) {
        _controller.value = clockPhaseOf(
          avatarBeatClock(),
          _controller.duration!,
        );
      }
      // repeat 从当前进度继续,所以上面的对齐会保持下去。
      _controller.repeat();
    } else {
      _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size(
          widget.height * VectorAvatarFigure.aspectRatio,
          widget.height,
        ),
        painter: RigAvatarPainter(
          clip: _clip,
          appearance: widget.appearance,
          animation: _controller,
          // 只有 loop 需要相位偏移;×1 过渡必须从头播
          phaseSeed: _loops ? widget.phaseSeed : 0,
        ),
      ),
    );
  }
}
