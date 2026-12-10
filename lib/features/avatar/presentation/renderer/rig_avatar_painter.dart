import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/cofit_colors.dart';
import 'avatar_renderer.dart';
import 'rig/bone.dart';
import 'rig/motion_clip.dart';
import 'rig/pose_sampler.dart';
import 'rig/rig.dart';

/// 把 clip 在 t 时刻的 Pose 画成豆豆(docs/avatar_bean_spec.md)。
///
/// 帧同步规范(README)在此落实:
/// 1. 每个小人只有一个时钟([animation]);所有骨骼由 [PoseSampler] 从同一个 t 派生;
/// 2. 镜像肢体在 clip 的 mirrors 里数学取反;
/// 3. 相位偏移 (value + phaseSeed) % 1,与启动时刻无关;
/// 4. 逐帧重绘走 CustomPainter.repaint,不经过 setState。
/// [fixedT] 用于工作台/golden 定帧,给了就不读时钟。
class RigAvatarPainter extends CustomPainter {
  RigAvatarPainter({
    required this.clip,
    required this.appearance,
    this.phaseSeed = 0,
    Animation<double>? animation,
    double? fixedT,
  }) : _animation = animation,
       _fixedT = fixedT,
       assert(animation != null || fixedT != null),
       super(repaint: animation);

  final MotionClip clip;
  final AvatarAppearance appearance;
  final double phaseSeed;
  final Animation<double>? _animation;
  final double? _fixedT;

  double get _t {
    final raw = _fixedT ?? _animation!.value;
    return phaseSeed == 0 ? raw : (raw + phaseSeed) % 1;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = _t;
    final rig = Rig.of(clip.facing);
    final pose = PoseSampler.sample(clip, rig, t);
    canvas.scale(size.height / Rig.viewHeight);

    _paintAura(canvas, rig, clip.auraRx);
    _paintGrowthRing(canvas, rig, clip.auraRx);
    for (final burst in clip.bursts) {
      final progress = burst.progressAt(t);
      if (progress != null) {
        _paintBurstRing(canvas, progress);
      }
    }

    _paintProps(canvas, pose, PropLayer.behind);

    for (final bone in rig.drawOrder) {
      final def = rig.bones[bone]!;
      canvas.save();
      canvas.transform(pose.world[bone]!.storage);
      switch (bone) {
        case Bone.spine:
          _paintEgg(canvas);
          _paintBadge(canvas, rig);
        case Bone.head:
          _paintFace(canvas, rig);
        default:
          final far = rig.facing == Facing.side && bone.isRightSide;
          _paintCapsules(canvas, def.capsules, far: far);
      }
      canvas.restore();
    }

    _paintProps(canvas, pose, PropLayer.front);
  }

  // ===== 道具 =====

  /// 道具色:外观没指定就用主体色调淡(比小人暗一档);整体透明度照样乘上去。
  Color get _propColor {
    final base =
        appearance.prop ??
        appearance.body.withValues(
          alpha: appearance.body.a * CoFitOpacities.silhouetteNear,
        );
    return clip.opacity < 1
        ? base.withValues(alpha: base.a * clip.opacity)
        : base;
  }

  void _paintProps(Canvas canvas, Pose pose, PropLayer layer) {
    if (clip.props.isEmpty) {
      return;
    }
    final paint = Paint()..color = _propColor;
    for (final placement in clip.props) {
      if (placement.layer != layer) {
        continue;
      }
      // 所有部件并进一个 path 再填:半透明的部件重叠处不会叠深。
      final path = Path();
      for (final rect in placement.prop.parts) {
        final radius = placement.prop.cornerRadius ?? rect.shortestSide / 2;
        path.addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
      }
      canvas.save();
      final anchor = placement.anchor;
      if (anchor != null) {
        canvas.transform(pose.world[anchor]!.storage);
      }
      canvas.translate(placement.offset.dx, placement.offset.dy);
      if (placement.rotDeg != 0) {
        canvas.rotate(placement.rotDeg * math.pi / 180);
      }
      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  // ===== 部件 =====

  Paint _bodyPaint({bool far = false}) {
    var alpha = clip.opacity;
    if (far) {
      alpha *= CoFitOpacities.farLimb;
    }
    return Paint()
      ..color = alpha < 1
          ? appearance.body.withValues(alpha: alpha)
          : appearance.body;
  }

  Paint? _gapPaint() {
    final ink = appearance.ink;
    if (ink == null) {
      return null;
    }
    return Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = Rig.limbGapStroke
      ..color = ink;
  }

  void _paintCapsules(Canvas canvas, List<Rect> capsules, {required bool far}) {
    final body = _bodyPaint(far: far);
    final gap = _gapPaint();
    for (final rect in capsules) {
      final rrect = RRect.fromRectAndRadius(
        rect,
        Radius.circular(rect.shortestSide / 2),
      );
      if (gap != null) {
        canvas.drawRRect(rrect, gap);
      }
      canvas.drawRRect(rrect, body);
    }
  }

  void _paintEgg(Canvas canvas) {
    canvas.drawPath(Rig.eggPath, _bodyPaint());
    final ring = appearance.headRing;
    if (ring != null) {
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = Rig.outlineStroke
        ..color = clip.opacity < 1
            ? ring.withValues(alpha: clip.opacity)
            : ring;
      canvas.drawPath(Rig.eggPath, ringPaint);
    }
  }

  void _paintFace(Canvas canvas, Rig rig) {
    final ink = appearance.ink;
    if (ink == null) {
      return;
    }
    final paint = Paint()
      ..color = clip.opacity < 1 ? ink.withValues(alpha: clip.opacity) : ink;
    for (final eye in rig.eyes) {
      canvas.drawCircle(eye, Rig.eyeRadius, paint);
    }
  }

  // ===== 效果(不随骨骼) =====

  void _paintAura(Canvas canvas, Rig rig, double rx) {
    if (rx <= 0) {
      return;
    }
    final paint = Paint()
      ..color = appearance.aura.withValues(alpha: appearance.auraOpacity);
    final center = rig.sockets[Socket.ground]!;
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 2, height: 9),
      paint,
    );
  }

  // ===== 成长的记号(种子版本,add-character-growth design.md §7) =====

  /// 外环比光圈大出多少(视框单位)、细环与加粗环的线宽、虚线的实段与空段。
  static const _ringGrow = 5.0;
  static const _ringStroke = 1.0;
  static const _ringStrokeBold = 1.6;
  static const _ringDash = 3.2;
  static const _ringGap = 2.2;
  static const _ringOpacity = 0.6;
  static const _ringOpacityBold = 0.95;

  /// 星的半径、相邻两颗星在环上隔开的角度。
  static const _starRadius = 2.2;
  static const _starSpread = 0.42;

  /// 胸前徽记的半径。
  static const _badgeRadius = 4.0;

  void _paintGrowthRing(Canvas canvas, Rig rig, double rx) {
    final marks = appearance.growth;
    if (rx <= 0 || (!marks.outerRing && marks.stars <= 0)) {
      return;
    }
    final center = rig.sockets[Socket.ground]!;
    final rect = Rect.fromCenter(
      center: center,
      width: (rx + _ringGrow) * 2,
      height: 9 + _ringGrow * 0.9,
    );
    final fade = clip.opacity < 1 ? clip.opacity : 1.0;
    final base = appearance.aura;
    if (marks.outerRing) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = marks.bold ? _ringStrokeBold : _ringStroke
        ..color = base.withValues(
          alpha: (marks.bold ? _ringOpacityBold : _ringOpacity) * fade,
        );
      final ring = Path()..addOval(rect);
      if (!marks.patterned) {
        canvas.drawPath(ring, paint);
      } else {
        for (final metric in ring.computeMetrics()) {
          for (var at = 0.0; at < metric.length; at += _ringDash + _ringGap) {
            canvas.drawPath(metric.extractPath(at, at + _ringDash), paint);
          }
        }
      }
    }
    final stars = marks.stars > AvatarGrowthMarks.maxStars
        ? AvatarGrowthMarks.maxStars
        : marks.stars;
    if (stars > 0) {
      final paint = Paint()..color = base.withValues(alpha: fade);
      for (var i = 0; i < stars; i++) {
        // 沿环的前沿(朝向观众的下半边)对称排开。
        final angle = math.pi / 2 + (i - (stars - 1) / 2) * _starSpread;
        canvas.drawCircle(
          Offset(
            center.dx + rect.width / 2 * math.cos(angle),
            center.dy + rect.height / 2 * math.sin(angle),
          ),
          _starRadius,
          paint,
        );
      }
    }
  }

  /// 胸前徽记:画在脊柱(蛋体)的坐标系里,跟着身体一起动。
  void _paintBadge(Canvas canvas, Rig rig) {
    final shape = appearance.growth.badge;
    final color = appearance.growth.badgeColor ?? appearance.ink;
    if (shape == null || color == null) {
      return;
    }
    final c = rig.sockets[Socket.chest]!;
    const r = _badgeRadius;
    final paint = Paint()
      ..color = clip.opacity < 1
          ? color.withValues(alpha: color.a * clip.opacity)
          : color;
    switch (shape) {
      case AvatarBadgeShape.circle:
        canvas.drawCircle(c, r * 0.85, paint);
      case AvatarBadgeShape.diamond:
        canvas.drawPath(
          Path()
            ..moveTo(c.dx, c.dy - r)
            ..lineTo(c.dx + r, c.dy)
            ..lineTo(c.dx, c.dy + r)
            ..lineTo(c.dx - r, c.dy)
            ..close(),
          paint,
        );
      case AvatarBadgeShape.triangle:
        canvas.drawPath(
          Path()
            ..moveTo(c.dx, c.dy - r)
            ..lineTo(c.dx + r, c.dy + r * 0.8)
            ..lineTo(c.dx - r, c.dy + r * 0.8)
            ..close(),
          paint,
        );
      case AvatarBadgeShape.leaf:
        canvas.drawPath(
          Path()
            ..moveTo(c.dx - r, c.dy + r)
            ..quadraticBezierTo(c.dx - r, c.dy - r, c.dx + r, c.dy - r)
            ..quadraticBezierTo(c.dx + r, c.dy + r, c.dx - r, c.dy + r)
            ..close(),
          paint,
        );
    }
  }

  void _paintBurstRing(Canvas canvas, double progress) {
    const center = Offset(40, 88);
    final scale = 0.5 + 1.5 * Curves.easeOut.transform(progress);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = appearance.aura.withValues(alpha: 1 - progress);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 32, height: 10),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(RigAvatarPainter oldDelegate) =>
      oldDelegate.clip != clip ||
      oldDelegate.appearance != appearance ||
      oldDelegate.phaseSeed != phaseSeed ||
      oldDelegate._fixedT != _fixedT ||
      oldDelegate._animation != _animation;
}

/// 工作台/golden 用:定帧画一个 clip。
class StaticAvatarFrame extends StatelessWidget {
  const StaticAvatarFrame({
    required this.clip,
    required this.appearance,
    required this.height,
    required this.t,
    this.phaseSeed = 0,
    super.key,
  });

  final MotionClip clip;
  final AvatarAppearance appearance;
  final double height;
  final double t;
  final double phaseSeed;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(height * (Rig.viewWidth / Rig.viewHeight), height),
      painter: RigAvatarPainter(
        clip: clip,
        appearance: appearance,
        phaseSeed: phaseSeed,
        fixedT: t,
      ),
    );
  }
}
