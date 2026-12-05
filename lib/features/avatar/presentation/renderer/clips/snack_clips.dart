import 'dart:math' as math;

import 'package:flutter/animation.dart';

import '../rig/bone.dart';
import '../rig/bone_transform.dart';
import '../rig/motion_clip.dart';
import '../rig/rig.dart';
import '../rig/track.dart';

/// 「运动零食」一批:不用道具、站着就能做的 9 个动作。clip 的 id 与官方卡 id 一致。
/// 角度顺时针为正,四肢 rest 向下;侧面时 L = 近侧、正数 = 向后摆。
/// 正面时一侧一侧交替的动作,L / R 各写一条轨道(相位差半个周期,不能用镜像)。
abstract final class SnackClips {
  static const _zero = BoneTransform.identity;

  // ===== 有氧 =====

  /// 无跳开合(正面):左右脚交替向侧点地,另一只脚始终留在原位,身体不离地;
  /// 手臂照常上举过头(一个周期举两次)。
  static const stepJack = MotionClip(
    id: 'step_jack',
    facing: Facing.front,
    period: Duration(milliseconds: 1400),
    tracks: {
      Bone.uarmL: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 12)),
        Keyframe(0.25, BoneTransform(rotDeg: 160)),
        Keyframe(0.5, BoneTransform(rotDeg: 12)),
        Keyframe(0.75, BoneTransform(rotDeg: 160)),
        Keyframe(1, BoneTransform(rotDeg: 12)),
      ]),
      Bone.farmL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.25, BoneTransform(rotDeg: -12)),
        Keyframe(0.5, _zero),
        Keyframe(0.75, BoneTransform(rotDeg: -12)),
        Keyframe(1, _zero),
      ]),
      // 出脚的腿:大腿外展 32,小腿只回一部分——脚内侧点地(脚尖点地的样子)。
      Bone.thighL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.25, BoneTransform(rotDeg: 32)),
        Keyframe(0.5, _zero),
        Keyframe(1, _zero),
      ]),
      Bone.shinL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.25, BoneTransform(rotDeg: -12)),
        Keyframe(0.5, _zero),
        Keyframe(1, _zero),
      ]),
      Bone.thighR: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.5, _zero),
        Keyframe(0.75, BoneTransform(rotDeg: -32)),
        Keyframe(1, _zero),
      ]),
      Bone.shinR: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.5, _zero),
        Keyframe(0.75, BoneTransform(rotDeg: 12)),
        Keyframe(1, _zero),
      ]),
      // 上身略向出脚一侧送,举手时拉长一点。
      Bone.spine: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.25, BoneTransform(rotDeg: -3, scaleX: 0.99, scaleY: 1.02)),
        Keyframe(0.5, _zero),
        Keyframe(0.75, BoneTransform(rotDeg: 3, scaleX: 0.99, scaleY: 1.02)),
        Keyframe(1, _zero),
      ]),
    },
    mirrors: [
      Mirror(Bone.uarmR, from: Bone.uarmL),
      Mirror(Bone.farmR, from: Bone.farmL),
    ],
  );

  /// 快速踏步(侧面):膝盖交替抬高,落下的那只脚踩实之后另一只才抬——没有腾空,
  /// 身体不上下跳;屈肘大幅摆臂,与抬起的腿反向。
  static const fastMarch = MotionClip(
    id: 'fast_march',
    facing: Facing.side,
    period: Duration(milliseconds: 800),
    basePose: {Bone.spine: BoneTransform(rotDeg: 3)},
    tracks: {
      Bone.thighL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.25, BoneTransform(rotDeg: -78)),
        Keyframe(0.5, _zero),
        Keyframe(1, _zero),
      ]),
      Bone.shinL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.25, BoneTransform(rotDeg: 85)),
        Keyframe(0.5, _zero),
        Keyframe(1, _zero),
      ]),
      Bone.thighR: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.5, _zero),
        Keyframe(0.75, BoneTransform(rotDeg: -78)),
        Keyframe(1, _zero),
      ]),
      Bone.shinR: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.5, _zero),
        Keyframe(0.75, BoneTransform(rotDeg: 85)),
        Keyframe(1, _zero),
      ]),
      Bone.uarmL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.25, BoneTransform(rotDeg: 55)),
        Keyframe(0.5, _zero),
        Keyframe(0.75, BoneTransform(rotDeg: -55)),
        Keyframe(1, _zero),
      ]),
      Bone.farmL: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: -75)),
        Keyframe(0.25, BoneTransform(rotDeg: -55)),
        Keyframe(0.5, BoneTransform(rotDeg: -75)),
        Keyframe(0.75, BoneTransform(rotDeg: -95)),
        Keyframe(1, BoneTransform(rotDeg: -75)),
      ]),
      Bone.farmR: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: -75)),
        Keyframe(0.25, BoneTransform(rotDeg: -95)),
        Keyframe(0.5, BoneTransform(rotDeg: -75)),
        Keyframe(0.75, BoneTransform(rotDeg: -55)),
        Keyframe(1, BoneTransform(rotDeg: -75)),
      ]),
    },
    mirrors: [Mirror(Bone.uarmR, from: Bone.uarmL)],
  );

  /// 走路(侧面):原地走的循环。支撑腿伸直向后扫(脚跟先着地、脚尖最后离地),
  /// 摆动腿略屈膝向前迈——膝盖不抬高;手臂放松小幅前后摆,与同侧腿反向。慢。
  /// 始终有一只脚着地:root 的高度由两只脚里较低的那只决定。
  ///
  /// 骨架的脚与小腿是一体的(脚踝不能勾脚尖),两处要迁就它:
  /// - 步幅前小后大(前 16 / 后 32):这样双脚同时着地的那一刻,前脚跟与后脚尖一样高;
  /// - 摆动腿经过身体下方时髋略上提(大腿 dy),否则屈膝会让脚尖蹭进地面。
  static const walk = MotionClip(
    id: 'walk',
    facing: Facing.side,
    period: Duration(milliseconds: 1300),
    basePose: {
      Bone.spine: BoneTransform(rotDeg: 4),
      Bone.farmL: BoneTransform(rotDeg: -14),
      Bone.farmR: BoneTransform(rotDeg: -14),
    },
    tracks: {
      Bone.root: Track.sampled(_walkRoot),
      Bone.thighL: _walkThighL,
      Bone.shinL: _walkShinL,
      Bone.thighR: _walkThighR,
      Bone.shinR: _walkShinR,
      Bone.uarmL: Track.swing(22, -22),
    },
    mirrors: [Mirror(Bone.uarmR, from: Bone.uarmL)],
  );

  // 近侧腿:0–0.5 支撑(匀速向后扫),0.5–1 摆动(屈膝向前);远侧腿错开半个周期。
  static const _walkThighL = Track.keys([
    Keyframe(0, BoneTransform(rotDeg: -16), curve: Curves.linear),
    Keyframe(0.5, BoneTransform(rotDeg: 32), curve: Curves.easeIn),
    Keyframe(0.75, _walkSwingMid, curve: Curves.easeOut),
    Keyframe(1, BoneTransform(rotDeg: -16)),
  ]);
  static const _walkShinL = Track.keys([
    Keyframe(0, _zero),
    Keyframe(0.5, _zero, curve: Curves.easeOut),
    Keyframe(0.7, BoneTransform(rotDeg: 42)),
    Keyframe(1, _zero),
  ]);
  static const _walkThighR = Track.keys([
    Keyframe(0, BoneTransform(rotDeg: 32), curve: Curves.easeIn),
    Keyframe(0.25, _walkSwingMid, curve: Curves.easeOut),
    Keyframe(0.5, BoneTransform(rotDeg: -16), curve: Curves.linear),
    Keyframe(1, BoneTransform(rotDeg: 32)),
  ]);
  static const _walkShinR = Track.keys([
    Keyframe(0, _zero, curve: Curves.easeOut),
    Keyframe(0.2, BoneTransform(rotDeg: 42)),
    Keyframe(0.5, _zero),
    Keyframe(1, _zero),
  ]);

  /// 摆动腿过中点:髋上提 2。
  static const _walkSwingMid = BoneTransform(rotDeg: 8, dy: -2);

  static BoneTransform _walkRoot(double t) {
    final nearThigh = _walkThighL.sample(t);
    final farThigh = _walkThighR.sample(t);
    final near =
        _footDrop(nearThigh.rotDeg, _walkShinL.sample(t).rotDeg) + nearThigh.dy;
    final far =
        _footDrop(farThigh.rotDeg, _walkShinR.sample(t).rotDeg) + farThigh.dy;
    return BoneTransform(dy: -math.max(near, far));
  }

  /// 滑冰步(正面):左右侧向跨跳。落地一侧的腿撑住,另一条腿从后面交叉过去、
  /// 脚离地;上身向落地一侧倾并压低,对侧手摆到身前。0 / 0.5 是腾空过中线。
  static const skater = MotionClip(
    id: 'skater',
    facing: Facing.front,
    period: Duration(milliseconds: 1300),
    tracks: {
      Bone.root: Track.keys([
        Keyframe(0, BoneTransform(dy: -5), curve: Curves.easeIn),
        Keyframe(0.17, _skaterLandRight),
        Keyframe(0.33, _skaterLandRight, curve: Curves.easeOut),
        Keyframe(0.5, BoneTransform(dy: -5), curve: Curves.easeIn),
        Keyframe(0.67, _skaterLandLeft),
        Keyframe(0.83, _skaterLandLeft, curve: Curves.easeOut),
        Keyframe(1, BoneTransform(dy: -5)),
      ]),
      Bone.spine: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.17, BoneTransform(rotDeg: 5, scaleX: 1.04, scaleY: 0.95)),
        Keyframe(0.33, BoneTransform(rotDeg: 5, scaleX: 1.04, scaleY: 0.95)),
        Keyframe(0.5, _zero),
        Keyframe(0.67, BoneTransform(rotDeg: -5, scaleX: 1.04, scaleY: 0.95)),
        Keyframe(0.83, BoneTransform(rotDeg: -5, scaleX: 1.04, scaleY: 0.95)),
        Keyframe(1, _zero),
      ]),
      // 右腿:右落地时撑地(脚掌放平),左落地时从后面交叉到左边。
      Bone.thighR: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: -8)),
        Keyframe(0.17, BoneTransform(rotDeg: -24)),
        Keyframe(0.33, BoneTransform(rotDeg: -24)),
        Keyframe(0.5, BoneTransform(rotDeg: -8)),
        Keyframe(0.67, BoneTransform(rotDeg: 45)),
        Keyframe(0.83, BoneTransform(rotDeg: 45)),
        Keyframe(1, BoneTransform(rotDeg: -8)),
      ]),
      Bone.shinR: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 8)),
        Keyframe(0.17, BoneTransform(rotDeg: 18)),
        Keyframe(0.33, BoneTransform(rotDeg: 18)),
        Keyframe(0.5, BoneTransform(rotDeg: 8)),
        Keyframe(0.67, BoneTransform(rotDeg: 40)),
        Keyframe(0.83, BoneTransform(rotDeg: 40)),
        Keyframe(1, BoneTransform(rotDeg: 8)),
      ]),
      Bone.thighL: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 8)),
        Keyframe(0.17, BoneTransform(rotDeg: -45)),
        Keyframe(0.33, BoneTransform(rotDeg: -45)),
        Keyframe(0.5, BoneTransform(rotDeg: 8)),
        Keyframe(0.67, BoneTransform(rotDeg: 24)),
        Keyframe(0.83, BoneTransform(rotDeg: 24)),
        Keyframe(1, BoneTransform(rotDeg: 8)),
      ]),
      Bone.shinL: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: -8)),
        Keyframe(0.17, BoneTransform(rotDeg: -40)),
        Keyframe(0.33, BoneTransform(rotDeg: -40)),
        Keyframe(0.5, BoneTransform(rotDeg: -8)),
        Keyframe(0.67, BoneTransform(rotDeg: -18)),
        Keyframe(0.83, BoneTransform(rotDeg: -18)),
        Keyframe(1, BoneTransform(rotDeg: -8)),
      ]),
      // 手:落地一侧的手向外后摆,对侧手摆到身前。
      Bone.uarmL: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 20)),
        Keyframe(0.17, BoneTransform(rotDeg: -50)),
        Keyframe(0.33, BoneTransform(rotDeg: -50)),
        Keyframe(0.5, BoneTransform(rotDeg: 20)),
        Keyframe(0.67, BoneTransform(rotDeg: 32)),
        Keyframe(0.83, BoneTransform(rotDeg: 32)),
        Keyframe(1, BoneTransform(rotDeg: 20)),
      ]),
      Bone.farmL: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: -10)),
        Keyframe(0.17, BoneTransform(rotDeg: -30)),
        Keyframe(0.33, BoneTransform(rotDeg: -30)),
        Keyframe(0.5, BoneTransform(rotDeg: -10)),
        Keyframe(0.67, BoneTransform(rotDeg: -28)),
        Keyframe(0.83, BoneTransform(rotDeg: -28)),
        Keyframe(1, BoneTransform(rotDeg: -10)),
      ]),
      Bone.uarmR: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: -20)),
        Keyframe(0.17, BoneTransform(rotDeg: -32)),
        Keyframe(0.33, BoneTransform(rotDeg: -32)),
        Keyframe(0.5, BoneTransform(rotDeg: -20)),
        Keyframe(0.67, BoneTransform(rotDeg: 50)),
        Keyframe(0.83, BoneTransform(rotDeg: 50)),
        Keyframe(1, BoneTransform(rotDeg: -20)),
      ]),
      Bone.farmR: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 10)),
        Keyframe(0.17, BoneTransform(rotDeg: 28)),
        Keyframe(0.33, BoneTransform(rotDeg: 28)),
        Keyframe(0.5, BoneTransform(rotDeg: 10)),
        Keyframe(0.67, BoneTransform(rotDeg: 30)),
        Keyframe(0.83, BoneTransform(rotDeg: 30)),
        Keyframe(1, BoneTransform(rotDeg: 10)),
      ]),
    },
  );

  /// 落地:身体移到落地脚上方并向那一侧倾;dy 让撑地的脚正好踩在地面上。
  static const _skaterLandRight = BoneTransform(dx: 6, dy: -0.4, rotDeg: 6);
  static const _skaterLandLeft = BoneTransform(dx: -6, dy: -0.4, rotDeg: -6);

  /// 波比跳(侧面):站 → 蹲下手撑地 → 腿向后蹬成俯撑 → 收回 → 向上跳、双臂过头 → 落地。
  /// 站姿与俯撑的切换用 root 的旋转 + 位移完成(StageTransform 是整段常量,用不上)。
  /// 蹲下与俯撑时上身在世界里的朝向几乎相同(root 66.7 ≈ spine 64),
  /// 所以蹬腿 / 收腿时上身和手基本不动,只有腿在换位置。
  static const burpee = MotionClip(
    id: 'burpee',
    facing: Facing.side,
    period: Duration(milliseconds: 2400),
    tracks: {
      Bone.root: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.12, _zero, curve: Curves.easeIn),
        Keyframe(0.18, _burpeeKickRoot, curve: Curves.easeOut),
        Keyframe(0.24, _burpeePlankRoot),
        Keyframe(0.4, _burpeePlankRoot, curve: Curves.easeIn),
        Keyframe(0.45, _burpeeKickRoot, curve: Curves.easeOut),
        Keyframe(0.5, _zero),
        Keyframe(0.58, _zero, curve: Curves.easeOut),
        Keyframe(0.73, BoneTransform(dy: -12), curve: Curves.easeIn),
        Keyframe(0.88, _zero),
        Keyframe(1, _zero),
      ]),
      Bone.pelvis: Track.sampled(_burpeePelvis),
      Bone.thighL: _burpeeThigh,
      Bone.shinL: _burpeeShin,
      Bone.spine: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.12, BoneTransform(rotDeg: 64), curve: Curves.easeIn),
        Keyframe(0.18, BoneTransform(rotDeg: 48), curve: Curves.easeOut),
        Keyframe(0.24, _zero),
        Keyframe(0.4, _zero, curve: Curves.easeIn),
        Keyframe(0.45, BoneTransform(rotDeg: 48), curve: Curves.easeOut),
        Keyframe(0.5, BoneTransform(rotDeg: 64)),
        Keyframe(0.58, BoneTransform(rotDeg: 6)),
        Keyframe(0.73, BoneTransform(rotDeg: -3, scaleX: 0.96, scaleY: 1.05)),
        Keyframe(0.88, BoneTransform(rotDeg: 4)),
        Keyframe(0.93, BoneTransform(rotDeg: 14)),
        Keyframe(1, _zero),
      ]),
      Bone.head: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.12, BoneTransform(rotDeg: -20)),
        Keyframe(0.24, BoneTransform(rotDeg: -14)),
        Keyframe(0.4, BoneTransform(rotDeg: -14)),
        Keyframe(0.5, BoneTransform(rotDeg: -20)),
        Keyframe(0.58, _zero),
        Keyframe(0.73, BoneTransform(rotDeg: -8)),
        Keyframe(0.88, _zero),
        Keyframe(1, _zero),
      ]),
      Bone.uarmL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.12, BoneTransform(rotDeg: -49), curve: Curves.easeIn),
        Keyframe(0.18, BoneTransform(rotDeg: -81), curve: Curves.easeOut),
        Keyframe(0.24, BoneTransform(rotDeg: -76.7)),
        Keyframe(0.4, BoneTransform(rotDeg: -76.7), curve: Curves.easeIn),
        Keyframe(0.45, BoneTransform(rotDeg: -81), curve: Curves.easeOut),
        Keyframe(0.5, BoneTransform(rotDeg: -49)),
        Keyframe(0.58, BoneTransform(rotDeg: -110)),
        Keyframe(0.73, BoneTransform(rotDeg: -172)),
        Keyframe(0.88, BoneTransform(rotDeg: -60)),
        Keyframe(1, _zero),
      ]),
      Bone.farmL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.58, _zero),
        Keyframe(0.73, BoneTransform(rotDeg: -8)),
        Keyframe(0.88, BoneTransform(rotDeg: -30)),
        Keyframe(1, _zero),
      ]),
    },
    mirrors: [
      Mirror(Bone.thighR, from: Bone.thighL, negateRot: false),
      Mirror(Bone.shinR, from: Bone.shinL, negateRot: false),
      Mirror(Bone.uarmR, from: Bone.uarmL, negateRot: false),
      Mirror(Bone.farmR, from: Bone.farmL, negateRot: false),
    ],
  );

  /// 俯撑:整体绕脚底转 66.7°(头高脚低的斜板),平移到手与脚尖都着地。
  static const _burpeePlankRoot = BoneTransform(
    rotDeg: 66.7,
    dx: -36.5,
    dy: -5.3,
  );

  /// 蹬腿 / 收腿的中点:腿还收着、脚离地,臀部抬高,手留在原地。
  static const _burpeeKickRoot = BoneTransform(rotDeg: 33, dx: -18, dy: -6.8);

  static const _burpeeThigh = Track.keys([
    Keyframe(0, _zero),
    Keyframe(0.12, BoneTransform(rotDeg: -85), curve: Curves.easeIn),
    Keyframe(0.18, BoneTransform(rotDeg: -75), curve: Curves.easeOut),
    Keyframe(0.24, _zero),
    Keyframe(0.4, _zero, curve: Curves.easeIn),
    Keyframe(0.45, BoneTransform(rotDeg: -75), curve: Curves.easeOut),
    Keyframe(0.5, BoneTransform(rotDeg: -85)),
    Keyframe(0.58, _zero),
    Keyframe(0.73, BoneTransform(rotDeg: 8)),
    Keyframe(0.88, _zero),
    Keyframe(0.93, BoneTransform(rotDeg: -35)),
    Keyframe(1, _zero),
  ]);
  static const _burpeeShin = Track.keys([
    Keyframe(0, _zero),
    Keyframe(0.12, BoneTransform(rotDeg: 85), curve: Curves.easeIn),
    Keyframe(0.18, BoneTransform(rotDeg: 95), curve: Curves.easeOut),
    Keyframe(0.24, _zero),
    Keyframe(0.4, _zero, curve: Curves.easeIn),
    Keyframe(0.45, BoneTransform(rotDeg: 95), curve: Curves.easeOut),
    Keyframe(0.5, BoneTransform(rotDeg: 85)),
    Keyframe(0.58, _zero),
    Keyframe(0.73, BoneTransform(rotDeg: 14)),
    Keyframe(0.88, _zero),
    Keyframe(0.93, BoneTransform(rotDeg: 38)),
    Keyframe(1, _zero),
  ]);

  /// 腿弯多少,骨盆就向后向下让多少:脚踝正下方那一点留在原处(站、蹲、落地缓冲时脚不滑)。
  /// 腾空那一段(0.58–0.88)不让,腿自然拖在身后。
  static BoneTransform _burpeePelvis(double t) {
    if (t > 0.58 && t < 0.88) {
      return BoneTransform.identity;
    }
    final rest = _padPoint(0, 0, 0);
    final now = _padPoint(
      _burpeeThigh.sample(t).rotDeg,
      _burpeeShin.sample(t).rotDeg,
      0,
    );
    return BoneTransform(dx: rest.x - now.x, dy: rest.y - now.y);
  }

  // ===== 力量 =====

  /// 提踵(侧面):脚尖不动、脚跟抬起,身体随之升高并前移到脚尖上方,顶点停 20%。
  /// 骨架的脚与小腿是一体的,所以用小腿后倾表现踮脚,root 的位移把前脚掌钉在原地。
  static const calfRaise = MotionClip(
    id: 'calf_raise',
    facing: Facing.side,
    period: Duration(milliseconds: 1500),
    tracks: {
      Bone.root: Track.sampled(_calfRaiseRoot),
      Bone.thighL: Track.hold(0, _calfThighDeg),
      Bone.shinL: Track.hold(0, _calfShinDeg),
      // 上身向上拔一点、略后仰保持平衡。
      Bone.spine: Track.keys([
        Keyframe(0, _zero),
        Keyframe(
          0.4,
          BoneTransform(rotDeg: -4, dy: -1.5, scaleX: 0.98, scaleY: 1.03),
        ),
        Keyframe(
          0.6,
          BoneTransform(rotDeg: -4, dy: -1.5, scaleX: 0.98, scaleY: 1.03),
        ),
        Keyframe(1, _zero),
      ]),
      Bone.uarmL: Track.hold(0, -8),
    },
    mirrors: [
      Mirror(Bone.thighR, from: Bone.thighL, negateRot: false),
      Mirror(Bone.shinR, from: Bone.shinL, negateRot: false),
      Mirror(Bone.uarmR, from: Bone.uarmL, negateRot: false),
    ],
  );

  static const double _calfThighDeg = 13;
  static const double _calfShinDeg = 15;

  /// 让前脚掌(脚垫前端的圆心)在整个周期里停在原处。
  static BoneTransform _calfRaiseRoot(double t) {
    final wave = HoldTrack.wave(t);
    final rest = _padPoint(0, 0, _ballX);
    final now = _padPoint(_calfThighDeg * wave, _calfShinDeg * wave, _ballX);
    return BoneTransform(dx: rest.x - now.x, dy: rest.y - now.y);
  }

  /// 扩胸夹背(正面):双手从胸前屈肘向两侧、向后拉开成「W」,肩胛夹紧、挺胸,
  /// 顶点停 20% 再放松。全程保持屈肘(前臂先折向肩,再立起来)。
  /// 试过侧面:肩在蛋体中线前方,手肘向后拉时整条手臂都落在蛋体轮廓里,46px 下看不出动作。
  static const shoulderSqueeze = MotionClip(
    id: 'shoulder_squeeze',
    facing: Facing.front,
    period: Duration(milliseconds: 2000),
    tracks: {
      Bone.uarmL: Track.hold(-25, 80),
      Bone.farmL: Track.hold(-85, -262),
      Bone.spine: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.4, BoneTransform(scaleX: 1.04, scaleY: 1.02)),
        Keyframe(0.6, BoneTransform(scaleX: 1.04, scaleY: 1.02)),
        Keyframe(1, _zero),
      ]),
      Bone.head: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.4, BoneTransform(dy: -1.5)),
        Keyframe(0.6, BoneTransform(dy: -1.5)),
        Keyframe(1, _zero),
      ]),
    },
    mirrors: [
      Mirror(Bone.uarmR, from: Bone.uarmL),
      Mirror(Bone.farmR, from: Bone.farmL),
    ],
  );

  // ===== 核心 =====

  /// 站立对侧卷腹(正面):双手在耳侧,一侧膝盖抬向身前中线,对侧手肘向它压下去,
  /// 上身向抬膝一侧收;左右交替。
  static const standingCrossCrunch = MotionClip(
    id: 'standing_cross_crunch',
    facing: Facing.front,
    period: Duration(milliseconds: 1600),
    tracks: {
      Bone.uarmL: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 125)),
        Keyframe(0.25, BoneTransform(rotDeg: -60)),
        Keyframe(0.5, BoneTransform(rotDeg: 125)),
        Keyframe(1, BoneTransform(rotDeg: 125)),
      ]),
      Bone.farmL: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 110)),
        Keyframe(0.25, BoneTransform(rotDeg: 235)),
        Keyframe(0.5, BoneTransform(rotDeg: 110)),
        Keyframe(1, BoneTransform(rotDeg: 110)),
      ]),
      Bone.uarmR: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: -125)),
        Keyframe(0.5, BoneTransform(rotDeg: -125)),
        Keyframe(0.75, BoneTransform(rotDeg: 60)),
        Keyframe(1, BoneTransform(rotDeg: -125)),
      ]),
      Bone.farmR: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: -110)),
        Keyframe(0.5, BoneTransform(rotDeg: -110)),
        Keyframe(0.75, BoneTransform(rotDeg: -235)),
        Keyframe(1, BoneTransform(rotDeg: -110)),
      ]),
      Bone.thighR: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.25, BoneTransform(rotDeg: 85)),
        Keyframe(0.5, _zero),
        Keyframe(1, _zero),
      ]),
      Bone.shinR: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.25, BoneTransform(rotDeg: -75)),
        Keyframe(0.5, _zero),
        Keyframe(1, _zero),
      ]),
      Bone.thighL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.5, _zero),
        Keyframe(0.75, BoneTransform(rotDeg: -85)),
        Keyframe(1, _zero),
      ]),
      Bone.shinL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.5, _zero),
        Keyframe(0.75, BoneTransform(rotDeg: 75)),
        Keyframe(1, _zero),
      ]),
      Bone.spine: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.25, BoneTransform(rotDeg: 9, scaleX: 1.03, scaleY: 0.96)),
        Keyframe(0.5, _zero),
        Keyframe(0.75, BoneTransform(rotDeg: -9, scaleX: 1.03, scaleY: 0.96)),
        Keyframe(1, _zero),
      ]),
    },
  );

  // ===== 柔韧 =====

  /// 肩颈拉伸(正面):头向一侧倾、同侧手扶头、另一侧肩下沉,停住;回正后换另一侧。慢。
  static const neckStretch = MotionClip(
    id: 'neck_stretch',
    facing: Facing.front,
    period: Duration(milliseconds: 5200),
    tracks: {
      Bone.head: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.04, _zero),
        Keyframe(0.18, BoneTransform(rotDeg: 20, dx: 2)),
        Keyframe(0.4, BoneTransform(rotDeg: 20, dx: 2)),
        Keyframe(0.5, _zero),
        Keyframe(0.54, _zero),
        Keyframe(0.68, BoneTransform(rotDeg: -20, dx: -2)),
        Keyframe(0.9, BoneTransform(rotDeg: -20, dx: -2)),
        Keyframe(1, _zero),
      ]),
      Bone.spine: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.04, _zero),
        Keyframe(0.18, BoneTransform(rotDeg: 9)),
        Keyframe(0.4, BoneTransform(rotDeg: 9)),
        Keyframe(0.5, _zero),
        Keyframe(0.54, _zero),
        Keyframe(0.68, BoneTransform(rotDeg: -9)),
        Keyframe(0.9, BoneTransform(rotDeg: -9)),
        Keyframe(1, _zero),
      ]),
      // 右手:向右倾时举过头扶住;向左倾时向下沉。
      Bone.uarmR: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.04, _zero),
        Keyframe(0.18, BoneTransform(rotDeg: -170)),
        Keyframe(0.4, BoneTransform(rotDeg: -170)),
        Keyframe(0.5, _zero),
        Keyframe(0.54, _zero),
        Keyframe(0.68, BoneTransform(rotDeg: -14, dy: 2)),
        Keyframe(0.9, BoneTransform(rotDeg: -14, dy: 2)),
        Keyframe(1, _zero),
      ]),
      Bone.farmR: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.04, _zero),
        Keyframe(0.18, BoneTransform(rotDeg: -70)),
        Keyframe(0.4, BoneTransform(rotDeg: -70)),
        Keyframe(0.5, _zero),
        Keyframe(1, _zero),
      ]),
      Bone.uarmL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.04, _zero),
        Keyframe(0.18, BoneTransform(rotDeg: 14, dy: 2)),
        Keyframe(0.4, BoneTransform(rotDeg: 14, dy: 2)),
        Keyframe(0.5, _zero),
        Keyframe(0.54, _zero),
        Keyframe(0.68, BoneTransform(rotDeg: 170)),
        Keyframe(0.9, BoneTransform(rotDeg: 170)),
        Keyframe(1, _zero),
      ]),
      Bone.farmL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.54, _zero),
        Keyframe(0.68, BoneTransform(rotDeg: 70)),
        Keyframe(0.9, BoneTransform(rotDeg: 70)),
        Keyframe(1, _zero),
      ]),
    },
  );

  /// 深呼吸放松(正面):吸气时身体慢慢鼓起、上提,双臂向两侧打开,顶点屏住一下;
  /// 呼气回落并略微下沉。脚不离地(待机是整体上下浮动,这里只有上身在动)。
  static const breathing = MotionClip(
    id: 'breathing',
    facing: Facing.front,
    period: Duration(milliseconds: 4200),
    tracks: {
      Bone.spine: Track.keys([
        Keyframe(0, BoneTransform(scaleX: 1.01, scaleY: 0.985)),
        Keyframe(0.42, BoneTransform(scaleX: 1.05, scaleY: 1.06)),
        Keyframe(0.52, BoneTransform(scaleX: 1.05, scaleY: 1.06)),
        Keyframe(1, BoneTransform(scaleX: 1.01, scaleY: 0.985)),
      ]),
      Bone.head: Track.keys([
        Keyframe(0, BoneTransform(dy: 1)),
        Keyframe(0.42, BoneTransform(dy: -2)),
        Keyframe(0.52, BoneTransform(dy: -2)),
        Keyframe(1, BoneTransform(dy: 1)),
      ]),
      Bone.uarmL: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 4)),
        Keyframe(0.42, BoneTransform(rotDeg: 55)),
        Keyframe(0.52, BoneTransform(rotDeg: 55)),
        Keyframe(1, BoneTransform(rotDeg: 4)),
      ]),
      Bone.farmL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.42, BoneTransform(rotDeg: 12)),
        Keyframe(0.52, BoneTransform(rotDeg: 12)),
        Keyframe(1, _zero),
      ]),
    },
    mirrors: [
      Mirror(Bone.uarmR, from: Bone.uarmL),
      Mirror(Bone.farmR, from: Bone.farmL),
    ],
  );

  // ===== 侧面腿的几何(尺寸从骨架读,不另抄一份数) =====

  /// 脚垫前端圆心(前脚掌)相对膝盖的横向位置。
  static double get _ballX {
    final shin = Rig.side.bones[Bone.shinL]!;
    return shin.capsules.last.right -
        shin.capsules.last.height / 2 -
        shin.pivot.dx;
  }

  /// 脚垫后端圆心(脚跟)相对膝盖的横向位置。
  static double get _heelX {
    final shin = Rig.side.bones[Bone.shinL]!;
    return shin.capsules.last.left +
        shin.capsules.last.height / 2 -
        shin.pivot.dx;
  }

  /// 给定大腿 / 小腿角度,脚垫中线上横向 [padX] 处的点相对髋的位置。
  static ({double x, double y}) _padPoint(
    double thighDeg,
    double shinDeg,
    double padX,
  ) {
    final bones = Rig.side.bones;
    final knee = bones[Bone.shinL]!.pivot;
    final thighLength = knee.dy - bones[Bone.thighL]!.pivot.dy;
    final padY = bones[Bone.shinL]!.capsules.last.center.dy - knee.dy;
    final thigh = _rad(thighDeg);
    final shin = _rad(thighDeg + shinDeg);
    return (
      x:
          -thighLength * math.sin(thigh) +
          padX * math.cos(shin) -
          padY * math.sin(shin),
      y:
          thighLength * math.cos(thigh) +
          padX * math.sin(shin) +
          padY * math.cos(shin),
    );
  }

  /// 一条腿的脚垫最低点比站直时低多少(负数 = 离地)。
  static double _footDrop(double thighDeg, double shinDeg) {
    final heel = _padPoint(thighDeg, shinDeg, _heelX).y;
    final ball = _padPoint(thighDeg, shinDeg, _ballX).y;
    return math.max(heel, ball) - _padPoint(0, 0, 0).y;
  }

  static double _rad(double deg) => deg * math.pi / 180;

  static const all = [
    stepJack,
    fastMarch,
    walk,
    standingCrossCrunch,
    shoulderSqueeze,
    calfRaise,
    burpee,
    skater,
    neckStretch,
    breathing,
  ];
}
