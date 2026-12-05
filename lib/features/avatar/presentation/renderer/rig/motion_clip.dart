import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'bone.dart';
import 'bone_transform.dart';
import 'track.dart';

/// 与骨骼无关的程序绘制效果。
@immutable
sealed class ClipEffect {
  const ClipEffect();

  /// 地面光圈半宽(站姿 17,卧姿 26)。
  const factory ClipEffect.aura({double rx}) = AuraEffect;

  /// burst 环:从 [start] 起以 [speed] 倍速播 0.5→2 放大淡出。
  const factory ClipEffect.burst({double start, double speed}) = BurstEffect;
}

class AuraEffect extends ClipEffect {
  const AuraEffect({this.rx = 17});

  final double rx;
}

class BurstEffect extends ClipEffect {
  const BurstEffect({this.start = 0, this.speed = 1});

  final double start;
  final double speed;

  /// 该效果在 t 时刻的进度(0–1),不在播放区间返回 null。
  double? progressAt(double t) {
    final p = (t - start) * speed;
    if (p <= 0 || p >= 1) {
      return null;
    }
    return p;
  }
}

/// 整体舞台变换(卧姿用):绕 [pivot] 旋转 [rotDeg] 再平移,作用在 root 之外。
@immutable
class StageTransform {
  const StageTransform({
    required this.pivot,
    this.rotDeg = 0,
    this.translate = Offset.zero,
  });

  final Offset pivot;
  final double rotDeg;
  final Offset translate;
}

/// 道具 = 一组圆角矩形(本地坐标,原点由道具自己约定)。几何是内容,
/// 和骨骼的 rest 胶囊同性质;新增道具只加数据,painter 不用改。
@immutable
class Prop {
  const Prop({required this.id, required this.parts, this.cornerRadius});

  final String id;

  /// 本地坐标下的各个部件;一次性合成一个形状填色(重叠处不会叠深)。
  final List<Rect> parts;

  /// 圆角;null = 短边的一半(与四肢胶囊同款)。
  final double? cornerRadius;

  /// 简笔的「一笔」有多粗(四肢胶囊的一半左右)。
  static const double bar = 3.5;

  /// 侧面椅子的椅面高:小人坐下时大腿下沿正好落在这个高度。
  static const double chairSeatHeight = 7;

  /// 侧面椅子的进深(椅背前沿 → 椅面前沿)。
  static const double chairSeatDepth = 21;

  /// 正面椅子的椅面高:正面看椅面在膝盖的高度(大腿朝着镜头,看不到)。
  static const double chairFrontSeatHeight = 9.5;

  /// 桌面高。
  static const double deskHeight = 24;

  /// 侧面椅子:原点 = 椅背前沿的落地点,椅面向 +x 伸出。
  /// 椅背连后腿一笔、椅面一笔、前腿一笔。
  static const chair = Prop(
    id: 'chair',
    parts: [
      Rect.fromLTRB(-bar, -38, 0, 0),
      Rect.fromLTRB(
        -bar,
        -chairSeatHeight,
        chairSeatDepth,
        bar - chairSeatHeight,
      ),
      Rect.fromLTRB(chairSeatDepth - bar, -chairSeatHeight, chairSeatDepth, 0),
    ],
  );

  /// 正面椅子:原点 = 椅面中点的落地点。两根立柱(后腿连椅背)、椅面、
  /// 椅背横档(坐着人时横档在身后,只露出两头)。
  static const chairFront = Prop(
    id: 'chair_front',
    parts: [
      Rect.fromLTRB(-27, -44, bar - 27, 0),
      Rect.fromLTRB(27 - bar, -44, 27, 0),
      Rect.fromLTRB(-27, -chairFrontSeatHeight, 27, bar - chairFrontSeatHeight),
      Rect.fromLTRB(-27, -44, 27, bar - 44),
    ],
  );

  /// 侧面桌子:原点 = 桌沿的落地点,台面向 +x 伸出,一条桌腿。
  static const desk = Prop(
    id: 'desk',
    parts: [
      Rect.fromLTRB(0, -deskHeight, 25, bar - deskHeight),
      Rect.fromLTRB(17, -deskHeight, 17 + bar, 0),
    ],
  );

  /// 侧面墙:原点 = 墙面(朝 +x 的那一面)的落地点,向上一整面。
  static const wall = Prop(
    id: 'wall',
    parts: [Rect.fromLTRB(-6, -86, 0, 0)],
    cornerRadius: 1,
  );
}

/// 道具画在小人身后还是身前。
enum PropLayer { behind, front }

/// 道具的摆放。[anchor] 为 null = 立在场地上:[offset] 是道具原点在视框里的位置,
/// 不随小人动,也不受 [StageTransform] 影响。[anchor] 非 null = 跟着那根骨骼动
/// (手持道具用,例如哑铃挂在前臂):[offset] 是骨骼 rest 坐标里的位置。
@immutable
class PropPlacement {
  const PropPlacement(
    this.prop, {
    this.offset = Offset.zero,
    this.rotDeg = 0,
    this.anchor,
    this.layer = PropLayer.behind,
  });

  final Prop prop;
  final Offset offset;
  final double rotDeg;
  final Bone? anchor;
  final PropLayer layer;
}

/// 一个动作 = 视角 + 周期 + 每根骨骼的轨道 + 镜像规则 + 效果(spec §5)。
/// 纯数据,不依赖 Flutter 渲染;周期是内容不是 token(实施计划 1.5)。
@immutable
class MotionClip {
  const MotionClip({
    required this.id,
    required this.facing,
    required this.period,
    this.loop = true,
    this.basePose = const {},
    this.tracks = const {},
    this.mirrors = const [],
    this.effects = const [ClipEffect.aura()],
    this.stage,
    this.opacity = 1,
    this.props = const [],
  });

  final String id;
  final Facing facing;
  final Duration period;

  /// false = ×1 过渡(windup / finish),播完回调编排器。
  final bool loop;

  /// 静态姿势(先摆好再叠轨道)。
  final Map<Bone, BoneTransform> basePose;
  final Map<Bone, Track> tracks;
  final List<Mirror> mirrors;
  final List<ClipEffect> effects;
  final StageTransform? stage;

  /// 整体透明度(暂停 .75)。
  final double opacity;

  /// 场地道具(椅子 / 桌子 / 墙);默认没有。
  final List<PropPlacement> props;

  double get auraRx {
    for (final effect in effects) {
      if (effect is AuraEffect) {
        return effect.rx;
      }
    }
    return 0;
  }

  Iterable<BurstEffect> get bursts => effects.whereType<BurstEffect>();
}
