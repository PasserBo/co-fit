import 'dart:math' as math;
import 'dart:ui';

import '../rig/bone.dart';
import '../rig/bone_transform.dart';
import '../rig/motion_clip.dart';
import '../rig/track.dart';

/// 用到场地道具(椅子 / 桌子 / 墙)的动作。角度顺时针为正,四肢 rest 向下。
///
/// 道具不会动,所以「碰到道具的那一端」必须钉住:脚踩在原地、手扶在桌沿。
/// 这类轨道用 [Track.sampled] 按几何关系现算(下面的 `_…` 函数),不靠关键帧去凑。
abstract final class PropClips {
  /// 脚底所在的高度(站立时脚垫下沿;道具也立在这条线上)。
  static const double _floorY = 89;

  /// 大腿长(髋 → 膝)。小腿保持竖直时,膝盖就在脚的正上方不动。
  static const double _thigh = 8.5;

  /// 上臂长(肩 → 肘)与前臂长(肘 → 手掌圆头的圆心)。
  static const double _upperArm = 11;
  static const double _forearm = 7.25;

  /// 手掌圆头的半径(前臂胶囊宽的一半)。
  static const double _palm = 2.75;

  static double _rad(double deg) => deg * math.pi / 180;
  static double _deg(double rad) => rad * 180 / math.pi;

  // ===== 手够到一个定点 =====

  /// 肩在 ([shoulderX], 39)、手掌圆心要落在 ([handX], [handY]) 时,
  /// 上臂的角度与前臂相对上臂的角度(都在身体自己的坐标里)。
  /// [elbow] = 1:前臂相对上臂逆时针折(侧面 = 肘朝后下方;正面 = 画面左侧手臂肘朝下);
  /// −1 相反(正面画面右侧的手臂)。够不到时伸直指向目标。
  static (double, double) _reach({
    required double shoulderX,
    required double handX,
    required double handY,
    double elbow = 1,
  }) {
    final vx = handX - shoulderX;
    final vy = handY - 39;
    final reach = math
        .sqrt(vx * vx + vy * vy)
        .clamp(_upperArm - _forearm + 0.01, _upperArm + _forearm - 0.01);
    final aim = math.atan2(-vx, vy);
    final atShoulder = math.acos(
      (_upperArm * _upperArm + reach * reach - _forearm * _forearm) /
          (2 * _upperArm * reach),
    );
    final atElbow = math.acos(
      (_upperArm * _upperArm + _forearm * _forearm - reach * reach) /
          (2 * _upperArm * _forearm),
    );
    return (_deg(aim + elbow * atShoulder), -elbow * (180 - _deg(atElbow)));
  }

  // ===== 坐下 / 靠墙:膝盖不动,髋绕膝盖转 =====

  /// 大腿从竖直转到 [thighDeg](负 = 膝盖朝前)时,髋相对站立位置的位移:
  /// 小腿保持竖直、脚不动,所以髋向后、向下走一段圆弧。
  static BoneTransform _hipFor(double thighDeg) {
    final a = _rad(thighDeg);
    return BoneTransform(
      dx: _thigh * math.sin(a),
      dy: _thigh * (1 - math.cos(a)),
    );
  }

  // ===== 坐站起立 =====

  /// 坐站的进度:0 = 站直,1 = 坐实。节奏与深蹲相同(一去一回)。
  static double _sit(double t) => SwingTrack.wave(t);

  static double _sitThighDeg(double t) => -90 * _sit(t);

  static BoneTransform _sitPelvis(double t) => _hipFor(_sitThighDeg(t));

  static BoneTransform _sitThighTrack(double t) =>
      BoneTransform(rotDeg: _sitThighDeg(t));

  /// 小腿反向转回去,始终竖直。
  static BoneTransform _sitShin(double t) =>
      BoneTransform(rotDeg: -_sitThighDeg(t));

  /// 上身:起身 / 落座的半途前倾最多,坐实后坐直、后背靠上椅背。
  static BoneTransform _sitSpine(double t) =>
      BoneTransform(rotDeg: 16 * math.sin(math.pi * _sit(t)));

  /// 坐站起立(侧面):脚不动,臀部向后坐到椅面上再站起;双臂前伸找平衡。
  static const sitToStand = MotionClip(
    id: 'sit_to_stand',
    facing: Facing.side,
    period: Duration(milliseconds: 1300),
    basePose: {Bone.root: BoneTransform(dx: 5)},
    tracks: {
      Bone.pelvis: Track.sampled(_sitPelvis),
      Bone.thighL: Track.sampled(_sitThighTrack),
      Bone.thighR: Track.sampled(_sitThighTrack),
      Bone.shinL: Track.sampled(_sitShin),
      Bone.shinR: Track.sampled(_sitShin),
      Bone.spine: Track.sampled(_sitSpine),
      Bone.uarmL: Track.swing(0, -80),
      Bone.uarmR: Track.swing(0, -80),
      Bone.farmL: Track.swing(0, -8),
      Bone.farmR: Track.swing(0, -8),
    },
    props: [PropPlacement(Prop.chair, offset: Offset(16.5, _floorY))],
  );

  // ===== 靠墙静蹲 =====

  /// 大腿水平附近的微颤(髋下沉 1 出头)。
  static double _wallThighDeg(double t) => -90 - 8 * SwingTrack.wave(t);

  static BoneTransform _wallPelvis(double t) => _hipFor(_wallThighDeg(t));

  static BoneTransform _wallThigh(double t) =>
      BoneTransform(rotDeg: _wallThighDeg(t));

  static BoneTransform _wallShin(double t) =>
      BoneTransform(rotDeg: -_wallThighDeg(t));

  /// 靠墙静蹲(侧面):背贴墙,大腿水平、小腿竖直,身下没有椅子;轻微发颤。
  static const wallSit = MotionClip(
    id: 'wall_sit',
    facing: Facing.side,
    period: Duration(milliseconds: 900),
    basePose: {
      Bone.root: BoneTransform(dx: 10.5),
      Bone.uarmL: BoneTransform(rotDeg: -30),
      Bone.farmL: BoneTransform(rotDeg: -50),
      Bone.uarmR: BoneTransform(rotDeg: -30),
      Bone.farmR: BoneTransform(rotDeg: -50),
    },
    tracks: {
      Bone.pelvis: Track.sampled(_wallPelvis),
      Bone.thighL: Track.sampled(_wallThigh),
      Bone.thighR: Track.sampled(_wallThigh),
      Bone.shinL: Track.sampled(_wallShin),
      Bone.shinR: Track.sampled(_wallShin),
      Bone.uarmL: Track.swing(0, -6),
      Bone.uarmR: Track.swing(0, -6),
      // 只向上舒展(不收窄),后背始终贴着墙。
      Bone.spine: Track.keys([
        Keyframe(0, BoneTransform.identity),
        Keyframe(0.5, BoneTransform(scaleY: 1.025)),
        Keyframe(1, BoneTransform.identity),
      ]),
    },
    props: [PropPlacement(Prop.wall, offset: Offset(22, _floorY))],
  );

  // ===== 桌边俯卧撑 =====

  /// 身体与竖直方向的夹角:撑直 40°,屈肘到最低 50°。
  static double _leanDeg(double t) => 40 + 10 * SwingTrack.wave(t);

  /// 脚尖钉住的位置(脚垫前端圆头的圆心 x)。
  static const double _toeX = 12;

  /// 桌沿的 x。
  static const double _deskX = 55;

  /// 手掌圆头的圆心:压在台面上、离桌沿进去一点。
  static const Offset _deskHand = Offset(
    _deskX + 2.5,
    _floorY - Prop.deskHeight - _palm,
  );

  /// 整个人绕脚尖前倾:脚尖圆头始终贴地、不前后滑。
  /// root 枢轴 (40, 88);脚尖圆头圆心相对枢轴 (5.5, −0.5),半径 1.5。
  static BoneTransform _leanRoot(double t) {
    final deg = _leanDeg(t);
    final a = _rad(deg);
    final s = math.sin(a);
    final c = math.cos(a);
    return BoneTransform(
      dx: _toeX - 40 - (5.5 * c + 0.5 * s),
      dy: _floorY - 88 - 1.5 - (5.5 * s - 0.5 * c),
      rotDeg: deg,
    );
  }

  /// 双臂:肩随身体走,手钉在桌沿;肘朝脚的方向弯。
  static (double, double) _deskArm(double t) {
    final root = _leanRoot(t);
    final a = _rad(root.rotDeg);
    // 把手的位置换算到身体自己的坐标里(撤掉 root 的平移与旋转)。
    final wx = _deskHand.dx - 40 - root.dx;
    final wy = _deskHand.dy - 88 - root.dy;
    return _reach(
      shoulderX: 46,
      handX: 40 + wx * math.cos(a) + wy * math.sin(a),
      handY: 88 - wx * math.sin(a) + wy * math.cos(a),
    );
  }

  static BoneTransform _deskUpperArm(double t) =>
      BoneTransform(rotDeg: _deskArm(t).$1);

  static BoneTransform _deskForearm(double t) =>
      BoneTransform(rotDeg: _deskArm(t).$2);

  /// 桌边俯卧撑(侧面):脚尖着地、身体斜撑约 45°,双手扶桌沿,屈肘把胸口送向桌沿再推起。
  static const deskPushup = MotionClip(
    id: 'desk_pushup',
    facing: Facing.side,
    period: Duration(milliseconds: 1200),
    basePose: {Bone.head: BoneTransform(rotDeg: -10)},
    tracks: {
      Bone.root: Track.sampled(_leanRoot),
      Bone.uarmL: Track.sampled(_deskUpperArm),
      Bone.uarmR: Track.sampled(_deskUpperArm),
      Bone.farmL: Track.sampled(_deskForearm),
      Bone.farmR: Track.sampled(_deskForearm),
    },
    effects: [ClipEffect.aura(rx: 26)],
    props: [PropPlacement(Prop.desk, offset: Offset(_deskX, _floorY))],
  );

  // ===== 坐姿转体 =====

  /// 转体进度:−1 = 转到画面左边,+1 = 转到画面右边,首尾都是正对前方。
  static double _twist(double t) => math.sin(2 * math.pi * t);

  /// 脸(眼睛)滑向转过去的那一边。
  static BoneTransform _twistHead(double t) =>
      BoneTransform(dx: 10 * _twist(t));

  /// 双手合在胸前,随转体左右摆;[side] = −1 画面左侧的手臂,+1 右侧。
  /// 转向哪边,对侧的肩就跟着送过来(那条手臂横过胸前),同侧的肩只收一点(手臂折起来)。
  static (BoneTransform, BoneTransform) _twistArm(double t, double side) {
    final s = _twist(t);
    // 这条手臂是不是「送过来」的那条:画面左侧的手臂在转向右边时送过来。
    final across = -side * s;
    final shoulderDx = -side * 6 + (across > 0 ? 17 * s : 2 * s);
    final shoulderX = 40 + side * 24.75 + shoulderDx;
    final (upper, fore) = _reach(
      shoulderX: shoulderX,
      handX: 40 + 16 * s + side * _palm,
      handY: 47,
      elbow: -side,
    );
    return (
      BoneTransform(dx: shoulderDx, rotDeg: upper),
      BoneTransform(rotDeg: fore),
    );
  }

  static BoneTransform _twistUpperL(double t) => _twistArm(t, -1).$1;
  static BoneTransform _twistForeL(double t) => _twistArm(t, -1).$2;
  static BoneTransform _twistUpperR(double t) => _twistArm(t, 1).$1;
  static BoneTransform _twistForeR(double t) => _twistArm(t, 1).$2;

  /// 正面坐姿里大腿朝着镜头,压短成这个比例;小腿用倒数还原成原长。
  static const double _seatedThigh = 0.3;

  /// 坐姿转体(正面):坐在椅子上,双手合在胸前,肩臂与脸一起向左右转。
  static const seatedTwist = MotionClip(
    id: 'seated_twist',
    facing: Facing.front,
    period: Duration(milliseconds: 2400),
    basePose: {
      Bone.pelvis: BoneTransform(dy: _thigh * (1 - _seatedThigh)),
      Bone.thighL: BoneTransform(scaleY: _seatedThigh),
      Bone.thighR: BoneTransform(scaleY: _seatedThigh),
      Bone.shinL: BoneTransform(scaleY: 1 / _seatedThigh),
      Bone.shinR: BoneTransform(scaleY: 1 / _seatedThigh),
    },
    tracks: {
      Bone.head: Track.sampled(_twistHead),
      Bone.uarmL: Track.sampled(_twistUpperL),
      Bone.farmL: Track.sampled(_twistForeL),
      Bone.uarmR: Track.sampled(_twistUpperR),
      Bone.farmR: Track.sampled(_twistForeR),
    },
    props: [PropPlacement(Prop.chairFront, offset: Offset(40, _floorY))],
  );

  static const all = [sitToStand, deskPushup, seatedTwist, wallSit];
}
