import 'dart:math' as math;

import 'package:flutter/animation.dart';

import '../rig/bone.dart';
import '../rig/bone_transform.dart';
import '../rig/motion_clip.dart';
import '../rig/track.dart';

/// 6 张官方卡的专属动作:柔韧 3 个(下犬式 / 婴儿式 / 髋部拉伸)+ 器械 3 个
/// (哑铃弯举 / 肩上推举 / 跳绳)。clip 的 id 与官方卡 id 一致。
/// 角度顺时针为正,四肢 rest 向下;侧面 L = 近侧、朝右。
///
/// 豆豆的蛋体(长 61)远大于腿(18.5)和手臂(21),人体比例的姿势摆不出来,
/// 所以这里的俯身 / 跪姿不走「整体转 90°」的舞台变换,而是:腿按真实的着地方式
/// 摆好,蛋体用 spine 的位移 + 旋转放到「看起来接在腿上」的位置——蛋体的下表面
/// 压在髋上,接缝藏在蛋体后面(侧面的腿先画)。下犬式 / 婴儿式的手臂同理:
/// 肩的枢轴沿蛋体挪到头那一端(uarm 的 dx / dy),手才伸得到头的前面;
/// 四肢本来就是悬浮分段,只要露出来的那一截位置对,看不出接点挪过。
///
/// 器械动作暂时没有手持道具,手的位置按「握着东西」摆;道具以后挂在前臂末端
/// (`Socket.handL` / `Socket.handR`),朝向见各 clip 的注释。
abstract final class GearClips {
  static const _zero = BoneTransform.identity;

  // ===== 柔韧 =====

  /// 下犬式(侧面):蛋体头朝下斜 28°、屁股顶到最高,腿向后斜撑、脚尖着地,
  /// 手臂从头的前下方斜撑到地面(头悬空,不碰地),整体是倒 V。
  /// 静姿,两只脚跟交替踩(t 0.25 近侧腿屈膝抬脚跟,t 0.75 远侧腿)。
  static const downwardDog = MotionClip(
    id: 'downward_dog',
    facing: Facing.side,
    period: Duration(milliseconds: 2800),
    basePose: {
      Bone.root: BoneTransform(dx: -20.8),
      Bone.pelvis: BoneTransform(dy: 0.7),
      Bone.spine: BoneTransform(dx: -3, dy: -19.7, rotDeg: 118),
      Bone.uarmL: BoneTransform(dx: -1, dy: -22, rotDeg: -172.5),
      Bone.uarmR: BoneTransform(dx: -1, dy: -22, rotDeg: -172.5),
      Bone.thighL: BoneTransform(rotDeg: 42),
      Bone.thighR: BoneTransform(rotDeg: 42),
    },
    tracks: {
      // 脚尖不动:大腿前摆 35.5° + 屈膝 60°,脚跟抬起。
      Bone.thighL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.25, BoneTransform(rotDeg: -35.5)),
        Keyframe(0.5, _zero),
        Keyframe(1, _zero),
      ]),
      Bone.shinL: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.25, BoneTransform(rotDeg: 60)),
        Keyframe(0.5, _zero),
        Keyframe(1, _zero),
      ]),
      Bone.thighR: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.5, _zero),
        Keyframe(0.75, BoneTransform(rotDeg: -35.5)),
        Keyframe(1, _zero),
      ]),
      Bone.shinR: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.5, _zero),
        Keyframe(0.75, BoneTransform(rotDeg: 60)),
        Keyframe(1, _zero),
      ]),
    },
    effects: [ClipEffect.aura(rx: 26)],
  );

  /// 婴儿式(侧面):跪坐(膝盖与脚尖着地,小腿折在屁股下面),蛋体前俯、
  /// 额头贴地,双臂从额头下方沿地面向前伸。静姿 + 很慢的呼吸(背部微微鼓起)。
  static const childPose = MotionClip(
    id: 'child_pose',
    facing: Facing.side,
    period: Duration(milliseconds: 3200),
    basePose: {
      Bone.root: BoneTransform(dx: -28.5),
      Bone.pelvis: BoneTransform(dy: 8.5),
      Bone.spine: BoneTransform(dx: -1.5, dy: -11.5, rotDeg: 98),
      Bone.uarmL: BoneTransform(dx: 8, dy: -18, rotDeg: -182),
      Bone.uarmR: BoneTransform(dx: 8, dy: -18, rotDeg: -182),
      Bone.thighL: BoneTransform(rotDeg: -30),
      Bone.shinL: BoneTransform(rotDeg: 150),
      Bone.thighR: BoneTransform(rotDeg: -30),
      Bone.shinR: BoneTransform(rotDeg: 150),
    },
    tracks: {
      Bone.spine: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.5, BoneTransform(dy: -0.8, scaleX: 1.04)),
        Keyframe(1, _zero),
      ]),
    },
    effects: [ClipEffect.aura(rx: 26)],
  );

  /// 髋部拉伸 = 低弓步(侧面):前腿(近)屈膝、小腿竖直、脚掌踩地,后腿(远)
  /// 膝盖落地向后伸、脚尖点地;髋向前下沉 2(顶点停 20%),上身直立、
  /// 顶点后仰 9°,手垂向前膝。两只脚和后膝全程不动(角度按落点反算)。
  static const hipStretch = MotionClip(
    id: 'hip_stretch',
    facing: Facing.side,
    period: Duration(milliseconds: 3000),
    basePose: {
      Bone.root: BoneTransform(dx: 2),
      Bone.spine: BoneTransform(dy: -4),
      Bone.uarmL: BoneTransform(rotDeg: -12),
      Bone.farmL: BoneTransform(rotDeg: -6),
      Bone.uarmR: BoneTransform(rotDeg: -12),
      Bone.farmR: BoneTransform(rotDeg: -6),
    },
    tracks: {
      Bone.root: Track.keys([
        Keyframe(0, BoneTransform(dx: -0.8)),
        Keyframe(0.4, _zero, curve: Curves.linear),
        Keyframe(0.6, _zero),
        Keyframe(1, BoneTransform(dx: -0.8)),
      ]),
      Bone.pelvis: Track.keys([
        Keyframe(0, BoneTransform(dy: 11.5)),
        Keyframe(0.4, BoneTransform(dy: 13.5), curve: Curves.linear),
        Keyframe(0.6, BoneTransform(dy: 13.5)),
        Keyframe(1, BoneTransform(dy: 11.5)),
      ]),
      Bone.thighL: Track.hold(-110, -125.2),
      Bone.shinL: Track.hold(110, 125.2),
      Bone.thighR: Track.hold(61.9, 76.4),
      Bone.shinR: Track.hold(56.1, 41.6),
      Bone.spine: Track.hold(0, -9),
      Bone.head: Track.hold(0, -5),
    },
  );

  // ===== 器械 =====

  /// 哑铃弯举(正面):上臂贴身不动,前臂从下垂弯举到肩外侧,左右交替
  /// (一上一下的跷跷板节奏,任何时刻都有一只手在上面)。
  /// 道具:哑铃挂前臂末端,握杆垂直于前臂(沿前臂本地 x 轴),随前臂转。
  static const bicepsCurl = MotionClip(
    id: 'biceps_curl',
    facing: Facing.front,
    period: Duration(milliseconds: 1600),
    basePose: {
      Bone.uarmL: BoneTransform(rotDeg: 7),
      Bone.uarmR: BoneTransform(rotDeg: -7),
      Bone.thighL: BoneTransform(rotDeg: 6),
      Bone.shinL: BoneTransform(rotDeg: -6),
      Bone.thighR: BoneTransform(rotDeg: -6),
      Bone.shinR: BoneTransform(rotDeg: 6),
    },
    tracks: {
      Bone.farmL: Track.sampled(_curlLeft),
      Bone.farmR: Track.sampled(_curlRight),
      Bone.spine: Track.swing(1.5, -1.5),
    },
  );

  /// 肩上推举(正面):双手从肩两侧(屈肘、前臂竖直)沿一条略向内收的直线
  /// 推到头两侧伸直再落回;不跳、腿不动。手走直线靠两段臂的解析 IK
  /// (见 [_pressArm]),不是角度插值——插值的话手会向外画弧,像开合跳。
  /// 道具:哑铃挂前臂末端,握杆垂直于前臂(水平),随前臂转。
  static const shoulderPress = MotionClip(
    id: 'shoulder_press',
    facing: Facing.front,
    period: Duration(milliseconds: 1500),
    basePose: {
      Bone.thighL: BoneTransform(rotDeg: 8),
      Bone.shinL: BoneTransform(rotDeg: -8),
      Bone.thighR: BoneTransform(rotDeg: -8),
      Bone.shinR: BoneTransform(rotDeg: 8),
    },
    tracks: {
      Bone.uarmL: Track.sampled(_pressUpperArm),
      Bone.farmL: Track.sampled(_pressForearm),
      Bone.spine: Track.keys([
        Keyframe(0, BoneTransform.squash(0.985)),
        Keyframe(0.5, BoneTransform.squash(1.015)),
        Keyframe(1, BoneTransform.squash(0.985)),
      ]),
    },
    mirrors: [
      Mirror(Bone.uarmR, from: Bone.uarmL),
      Mirror(Bone.farmR, from: Bone.farmL),
    ],
  );

  /// 跳绳(正面):双脚并拢小幅连跳(离地 4、落地压扁一下),上臂贴身,
  /// 前臂在体侧张开并随每一跳小幅转动。
  /// 道具:手柄挂前臂末端、沿前臂方向朝外;绳子是两只手之间的一条弧线
  /// (不是刚体):t = 0 落地时绳在头顶,t = 0.5 腾空最高时绳从脚下过。
  static const jumpRope = MotionClip(
    id: 'jump_rope',
    facing: Facing.front,
    period: Duration(milliseconds: 460),
    basePose: {
      Bone.uarmL: BoneTransform(rotDeg: 8),
      Bone.uarmR: BoneTransform(rotDeg: -8),
    },
    tracks: {
      Bone.root: Track.sampled(_ropeHop),
      Bone.spine: Track.keys([
        Keyframe(0, BoneTransform.squash(0.96)),
        Keyframe(0.5, BoneTransform.squash(1.03)),
        Keyframe(1, BoneTransform.squash(0.96)),
      ]),
      Bone.farmL: Track.sampled(_ropeForearm),
    },
    mirrors: [Mirror(Bone.farmR, from: Bone.farmL)],
  );

  static const all = [
    downwardDog,
    childPose,
    hipStretch,
    bicepsCurl,
    shoulderPress,
    jumpRope,
  ];

  // ===== 哑铃弯举 =====

  /// 前臂 6° → 130°(朝外上方举到肩外侧,留一个看得见的夹角)。正面看弯举是
  /// 朝镜头来的,中段把前臂沿自身方向压短 30% 当作透视,免得中途像平举。
  static BoneTransform _curl(double t, double side) {
    final w = SwingTrack.wave(t);
    return BoneTransform(
      rotDeg: side * (6 + 124 * w),
      scaleY: 1 - 0.3 * math.sin(math.pi * w),
    );
  }

  static BoneTransform _curlLeft(double t) => _curl(t, 1);

  /// 右手晚半拍:左手到顶时右手在底。
  static BoneTransform _curlRight(double t) => _curl((t + 0.5) % 1, -1);

  // ===== 肩上推举:手走直线 =====

  /// 正面左肩枢轴、上臂长(肩 → 肘)、前臂长(肘 → 手端),取自 `Rig.front`。
  static const _shoulderX = 15.25;
  static const _shoulderY = 39.0;
  static const _upperArmLength = 11.0;
  static const _forearmLength = 10.0;

  /// 手的路线:从肩外侧 7、肩高(y 38)推到肩外侧 2.75、接近伸直(y 18.8)。
  static const _pressHandLowX = _shoulderX - 7;
  static const _pressHandHighX = _shoulderX - 2.75;
  static const _pressHandLow = 38.0;
  static const _pressHandHigh = 18.8;

  /// 两段臂 IK:返回(上臂角,前臂相对上臂的角),肘朝外下方。
  static (double, double) _pressArm(double t) {
    final w = SwingTrack.wave(t);
    final handX = _pressHandLowX + (_pressHandHighX - _pressHandLowX) * w;
    final handY = _pressHandLow + (_pressHandHigh - _pressHandLow) * w;
    final vx = handX - _shoulderX;
    final vy = handY - _shoulderY;
    final reach = math.sqrt(vx * vx + vy * vy);
    final cosAtShoulder =
        (_upperArmLength * _upperArmLength +
            reach * reach -
            _forearmLength * _forearmLength) /
        (2 * _upperArmLength * reach);
    final upperDir =
        math.atan2(vy, vx) - math.acos(cosAtShoulder.clamp(-1.0, 1.0));
    final elbowX = _shoulderX + _upperArmLength * math.cos(upperDir);
    final elbowY = _shoulderY + _upperArmLength * math.sin(upperDir);
    final foreDir = math.atan2(handY - elbowY, handX - elbowX);
    // 骨骼 rest 朝下(方向角 90°),顺时针为正:rot = 方向角 − 90°。
    final upperRot = _degrees(upperDir) - 90;
    final foreRot = _wrapDegrees(_degrees(foreDir) - 90 - upperRot);
    return (_wrapDegrees(upperRot), foreRot);
  }

  static BoneTransform _pressUpperArm(double t) =>
      BoneTransform(rotDeg: _pressArm(t).$1);

  static BoneTransform _pressForearm(double t) =>
      BoneTransform(rotDeg: _pressArm(t).$2);

  static double _degrees(double rad) => rad * 180 / math.pi;

  /// 归到 [0, 360):推举全程两个角都在 0–180 之间,不会跨 0 跳变。
  static double _wrapDegrees(double deg) => deg % 360;

  // ===== 跳绳 =====

  /// 一跳:前后各 15% 在地面(落地缓冲),中间 70% 腾空,最高 4。
  static BoneTransform _ropeHop(double t) {
    const ground = 0.15;
    if (t <= ground || t >= 1 - ground) {
      return BoneTransform.identity;
    }
    final air = (t - ground) / (1 - 2 * ground);
    return BoneTransform(dy: -4 * math.sin(math.pi * air));
  }

  /// 前臂张开 55° 为中心,每跳转一小圈(正面看是 ±10° 的上下摆):落地时手
  /// 抬到最高(绳在头顶),腾空最高时手压到最低(绳从脚下过)。
  static BoneTransform _ropeForearm(double t) =>
      BoneTransform(rotDeg: 55 + 10 * math.cos(2 * math.pi * t));
}
