import 'package:flutter/animation.dart';

import '../rig/bone.dart';
import '../rig/bone_transform.dart';
import '../rig/motion_clip.dart';
import '../rig/track.dart';

/// 垫上动作(官方卡 id 同名):臀桥 / 登山跑 / 侧平板 / 空中单车 / 俄罗斯转体 /
/// 死虫式 / 鸟狗式。角度顺时针为正,四肢 rest 向下;侧面 L = 近侧。
///
/// 豆豆的蛋体厚 40、腿长 18.5:躺 / 撑的姿势里按 rest 的关节位置,手脚够不到地。
/// 所以这里每个动作都自带舞台(把该着地的部位对到地面 y≈89),必要时在 basePose
/// 里把髋 / 肩的挂点沿蛋体下缘挪几格(`dx` / `dy`),同一个 clip 内挂点不动。
abstract final class MatClips {
  static const _zero = BoneTransform.identity;

  // ===== 臀桥 =====

  /// 仰卧舞台:头朝左、面朝上,背贴地(y≈89)。
  static const _supine = StageTransform(
    pivot: Offset(40, 50),
    rotDeg: -90,
    translate: Offset(0, 19),
  );

  /// 臀桥的髋挂点:挪到蛋体的后下角(屁股),脚才踩得到地。
  static const _bridgeHipDx = -14.0;
  static const _bridgeHipDy = -7.0;

  /// 远侧腿:抵掉 rig 里远侧髋的 −1.5(躺下后会变成低 1.5、陷进地面),
  /// 再顺着身体往脚的方向错开 2.5,两只脚都看得见。
  static const _bridgeFarHipDx = -12.5;
  static const _bridgeFarHipDy = -4.5;

  /// 臀桥(侧面):仰卧屈膝、脚踩地,骨盆带着蛋体绕上背抬起 18°,顶点停 20%。
  /// 小腿全程竖直(脚掌平踩不滑),抬起靠大腿从「膝盖朝上」转到「斜向下撑」;
  /// 手臂平放在地上不动(肩挂点挪到背侧,逐帧抵掉蛋体的转动),髋抬起后
  /// 腰下露出的空隙就是「桥」。三组关键帧(0° / 9° / 18°)都是解出来的落地姿势。
  static const gluteBridge = MotionClip(
    id: 'glute_bridge',
    facing: Facing.side,
    period: Duration(milliseconds: 2000),
    stage: _supine,
    tracks: {
      Bone.pelvis: Track.keys([
        Keyframe(0, BoneTransform(dx: 0.2, dy: 2.9), curve: Curves.easeIn),
        Keyframe(
          0.2,
          BoneTransform(dx: 5.7, dy: -0.2, rotDeg: -9),
          curve: Curves.easeOut,
        ),
        Keyframe(0.4, BoneTransform(dx: 12.1, dy: 0.5, rotDeg: -18)),
        Keyframe(
          0.6,
          BoneTransform(dx: 12.1, dy: 0.5, rotDeg: -18),
          curve: Curves.easeIn,
        ),
        Keyframe(
          0.8,
          BoneTransform(dx: 5.7, dy: -0.2, rotDeg: -9),
          curve: Curves.easeOut,
        ),
        Keyframe(1, BoneTransform(dx: 0.2, dy: 2.9)),
      ]),
      Bone.thighL: Track.keys([
        Keyframe(
          0,
          BoneTransform(dx: _bridgeHipDx, dy: _bridgeHipDy, rotDeg: -27),
          curve: Curves.easeIn,
        ),
        Keyframe(
          0.2,
          BoneTransform(dx: _bridgeHipDx, dy: _bridgeHipDy, rotDeg: 15),
          curve: Curves.easeOut,
        ),
        Keyframe(
          0.4,
          BoneTransform(dx: _bridgeHipDx, dy: _bridgeHipDy, rotDeg: 69),
        ),
        Keyframe(
          0.6,
          BoneTransform(dx: _bridgeHipDx, dy: _bridgeHipDy, rotDeg: 69),
          curve: Curves.easeIn,
        ),
        Keyframe(
          0.8,
          BoneTransform(dx: _bridgeHipDx, dy: _bridgeHipDy, rotDeg: 15),
          curve: Curves.easeOut,
        ),
        Keyframe(
          1,
          BoneTransform(dx: _bridgeHipDx, dy: _bridgeHipDy, rotDeg: -27),
        ),
      ]),
      Bone.thighR: Track.keys([
        Keyframe(
          0,
          BoneTransform(dx: _bridgeFarHipDx, dy: _bridgeFarHipDy, rotDeg: -27),
          curve: Curves.easeIn,
        ),
        Keyframe(
          0.2,
          BoneTransform(dx: _bridgeFarHipDx, dy: _bridgeFarHipDy, rotDeg: 15),
          curve: Curves.easeOut,
        ),
        Keyframe(
          0.4,
          BoneTransform(dx: _bridgeFarHipDx, dy: _bridgeFarHipDy, rotDeg: 69),
        ),
        Keyframe(
          0.6,
          BoneTransform(dx: _bridgeFarHipDx, dy: _bridgeFarHipDy, rotDeg: 69),
          curve: Curves.easeIn,
        ),
        Keyframe(
          0.8,
          BoneTransform(dx: _bridgeFarHipDx, dy: _bridgeFarHipDy, rotDeg: 15),
          curve: Curves.easeOut,
        ),
        Keyframe(
          1,
          BoneTransform(dx: _bridgeFarHipDx, dy: _bridgeFarHipDy, rotDeg: -27),
        ),
      ]),
      Bone.shinL: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 117), curve: Curves.easeIn),
        Keyframe(0.2, BoneTransform(rotDeg: 84), curve: Curves.easeOut),
        Keyframe(0.4, BoneTransform(rotDeg: 39)),
        Keyframe(0.6, BoneTransform(rotDeg: 39), curve: Curves.easeIn),
        Keyframe(0.8, BoneTransform(rotDeg: 84), curve: Curves.easeOut),
        Keyframe(1, BoneTransform(rotDeg: 117)),
      ]),
      Bone.uarmL: Track.keys([
        Keyframe(0, BoneTransform(dx: -23.4, dy: -2.9), curve: Curves.easeIn),
        Keyframe(
          0.2,
          BoneTransform(dx: -23.7, dy: -3, rotDeg: 9),
          curve: Curves.easeOut,
        ),
        Keyframe(0.4, BoneTransform(dx: -24, dy: -8, rotDeg: 18)),
        Keyframe(
          0.6,
          BoneTransform(dx: -24, dy: -8, rotDeg: 18),
          curve: Curves.easeIn,
        ),
        Keyframe(
          0.8,
          BoneTransform(dx: -23.7, dy: -3, rotDeg: 9),
          curve: Curves.easeOut,
        ),
        Keyframe(1, BoneTransform(dx: -23.4, dy: -2.9)),
      ]),
    },
    mirrors: [
      Mirror(Bone.shinR, from: Bone.shinL, negateRot: false),
      Mirror(Bone.uarmR, from: Bone.uarmL, negateRot: false),
    ],
    effects: [ClipEffect.aura(rx: 26)],
  );

  // ===== 登山跑 =====

  /// 登山跑(侧面):直臂俯撑(头高脚低 15°,肚子离地 10),双腿交替:一条向后
  /// 伸直脚尖点地,一条收到肚子下面;快。肩 / 髋挂点挪到蛋体下缘,收腿才看得见。
  static const mountainClimber = MotionClip(
    id: 'mountain_climber',
    facing: Facing.side,
    period: Duration(milliseconds: 600),
    stage: StageTransform(
      pivot: Offset(40, 50),
      rotDeg: 75,
      translate: Offset(-3, 10.5),
    ),
    basePose: {
      Bone.uarmL: BoneTransform(dx: 5, rotDeg: -75),
      Bone.uarmR: BoneTransform(dx: 5, rotDeg: -75),
      Bone.head: BoneTransform(rotDeg: -12),
    },
    tracks: {
      Bone.thighL: Track.keys([
        Keyframe(0, BoneTransform(dx: 8, rotDeg: -17), curve: Curves.easeIn),
        Keyframe(
          0.25,
          BoneTransform(dx: 8, rotDeg: -85),
          curve: Curves.easeOut,
        ),
        Keyframe(0.5, BoneTransform(dx: 8, rotDeg: -150), curve: Curves.easeIn),
        Keyframe(
          0.75,
          BoneTransform(dx: 8, rotDeg: -85),
          curve: Curves.easeOut,
        ),
        Keyframe(1, BoneTransform(dx: 8, rotDeg: -17)),
      ]),
      Bone.shinL: Track.keys([
        Keyframe(0, _zero, curve: Curves.easeIn),
        Keyframe(0.25, BoneTransform(rotDeg: 110), curve: Curves.easeOut),
        Keyframe(0.5, BoneTransform(rotDeg: 115), curve: Curves.easeIn),
        Keyframe(0.75, BoneTransform(rotDeg: 110), curve: Curves.easeOut),
        Keyframe(1, _zero),
      ]),
      Bone.thighR: Track.keys([
        Keyframe(0, BoneTransform(dx: 8, rotDeg: -150), curve: Curves.easeIn),
        Keyframe(
          0.25,
          BoneTransform(dx: 8, rotDeg: -85),
          curve: Curves.easeOut,
        ),
        Keyframe(0.5, BoneTransform(dx: 8, rotDeg: -17), curve: Curves.easeIn),
        Keyframe(
          0.75,
          BoneTransform(dx: 8, rotDeg: -85),
          curve: Curves.easeOut,
        ),
        Keyframe(1, BoneTransform(dx: 8, rotDeg: -150)),
      ]),
      Bone.shinR: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 115), curve: Curves.easeIn),
        Keyframe(0.25, BoneTransform(rotDeg: 110), curve: Curves.easeOut),
        Keyframe(0.5, _zero, curve: Curves.easeIn),
        Keyframe(0.75, BoneTransform(rotDeg: 110), curve: Curves.easeOut),
        Keyframe(1, BoneTransform(rotDeg: 115)),
      ]),
    },
    effects: [ClipEffect.aura(rx: 26)],
  );

  // ===== 侧平板 =====

  /// 侧平板(正面,身体朝观众):整体倾 50° 成一条斜线,下方前臂平放撑地、
  /// 上方手臂竖直举起,两腿并拢叠放、下面那只脚的外缘着地;
  /// 髋部轻微下沉再顶起(整体绕支撑肩转 4°,腿跟着转回去让脚不动)。
  static const sidePlank = MotionClip(
    id: 'side_plank',
    facing: Facing.front,
    period: Duration(milliseconds: 2400),
    stage: StageTransform(
      pivot: Offset(40, 88),
      rotDeg: 50,
      translate: Offset(-28, 0.1),
    ),
    basePose: {Bone.farmR: BoneTransform(rotDeg: 90)},
    tracks: {
      Bone.root: Track.keys([
        Keyframe(0, _zero),
        Keyframe(0.5, BoneTransform(dx: 3.5, dy: 1.6, rotDeg: -4)),
        Keyframe(1, _zero),
      ]),
      Bone.uarmR: Track.swing(-50, -46),
      Bone.uarmL: Track.swing(130, 134),
      Bone.thighL: Track.swing(30, 41.5),
      Bone.thighR: Track.swing(34, 45.5),
    },
    effects: [ClipEffect.aura(rx: 26)],
  );

  // ===== 空中单车 =====

  /// 空中单车(侧面):仰卧,上身卷起 16°、双手抱头(肩挂点挪到后脑一侧,手臂
  /// 不压脸),双腿交替蹬(一条收向胸口、一条伸直离地),对侧手肘迎向膝盖。
  /// 小腿的收 / 伸比大腿早四分之一拍,脚走的是圈不是直线。
  static const bicycleCrunch = MotionClip(
    id: 'bicycle_crunch',
    facing: Facing.side,
    period: Duration(milliseconds: 1200),
    stage: _supine,
    basePose: {
      Bone.pelvis: BoneTransform(dx: -5.5),
      Bone.spine: BoneTransform(rotDeg: 16),
      Bone.head: BoneTransform(rotDeg: 10),
      Bone.farmL: BoneTransform(rotDeg: -150),
      Bone.farmR: BoneTransform(rotDeg: -150),
    },
    tracks: {
      Bone.thighL: Track.keys([
        Keyframe(0, BoneTransform(dy: 2, rotDeg: -85)),
        Keyframe(0.25, BoneTransform(dy: 2, rotDeg: -48)),
        Keyframe(0.5, BoneTransform(dy: 2, rotDeg: -8)),
        Keyframe(0.75, BoneTransform(dy: 2, rotDeg: -48)),
        Keyframe(1, BoneTransform(dy: 2, rotDeg: -85)),
      ]),
      Bone.shinL: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 118)),
        Keyframe(0.25, BoneTransform(rotDeg: 60)),
        Keyframe(0.5, BoneTransform(rotDeg: 5)),
        Keyframe(0.75, BoneTransform(rotDeg: 100)),
        Keyframe(1, BoneTransform(rotDeg: 118)),
      ]),
      Bone.thighR: Track.keys([
        Keyframe(0, BoneTransform(dy: 2, rotDeg: -8)),
        Keyframe(0.25, BoneTransform(dy: 2, rotDeg: -48)),
        Keyframe(0.5, BoneTransform(dy: 2, rotDeg: -85)),
        Keyframe(0.75, BoneTransform(dy: 2, rotDeg: -48)),
        Keyframe(1, BoneTransform(dy: 2, rotDeg: -8)),
      ]),
      Bone.shinR: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 5)),
        Keyframe(0.25, BoneTransform(rotDeg: 100)),
        Keyframe(0.5, BoneTransform(rotDeg: 118)),
        Keyframe(0.75, BoneTransform(rotDeg: 60)),
        Keyframe(1, BoneTransform(rotDeg: 5)),
      ]),
      Bone.uarmL: Track.keys([
        Keyframe(0, BoneTransform(dx: -6, dy: -6, rotDeg: -180)),
        Keyframe(0.5, BoneTransform(dx: -6, dy: -6, rotDeg: -155)),
        Keyframe(1, BoneTransform(dx: -6, dy: -6, rotDeg: -180)),
      ]),
      Bone.uarmR: Track.keys([
        Keyframe(0, BoneTransform(dx: -6, dy: -6, rotDeg: -155)),
        Keyframe(0.5, BoneTransform(dx: -6, dy: -6, rotDeg: -180)),
        Keyframe(1, BoneTransform(dx: -6, dy: -6, rotDeg: -155)),
      ]),
    },
    effects: [ClipEffect.aura(rx: 26)],
  );

  // ===== 俄罗斯转体 =====

  /// 俄罗斯转体(侧面):V 字坐(上身后倾 38°、屈膝、脚离地),双手左右摆到身体两侧。
  /// 平面骨架转不了身,用三个线索表示:转向观众时近侧手垂到髋边、远侧肩转到身前;
  /// 转向里侧时近侧肩转到身前、手伸过去;脸(眼睛)跟着在蛋体上前后滑。
  static const russianTwist = MotionClip(
    id: 'russian_twist',
    facing: Facing.side,
    period: Duration(milliseconds: 1400),
    stage: StageTransform(
      pivot: Offset(40, 68),
      rotDeg: -38,
      translate: Offset(11, 16.2),
    ),
    basePose: {
      Bone.thighL: BoneTransform(rotDeg: -102),
      Bone.shinL: BoneTransform(rotDeg: 48),
      Bone.thighR: BoneTransform(rotDeg: -102),
      Bone.shinR: BoneTransform(rotDeg: 48),
    },
    tracks: {
      Bone.uarmL: Track.keys([
        Keyframe(0, BoneTransform(dx: -3, rotDeg: 50)),
        Keyframe(0.5, BoneTransform(dx: 11, rotDeg: -2)),
        Keyframe(1, BoneTransform(dx: -3, rotDeg: 50)),
      ]),
      Bone.farmL: Track.swing(-22, -30),
      Bone.uarmR: Track.keys([
        Keyframe(0, BoneTransform(dx: 14, rotDeg: -12)),
        Keyframe(0.5, BoneTransform(dx: -3, rotDeg: 50)),
        Keyframe(1, BoneTransform(dx: 14, rotDeg: -12)),
      ]),
      Bone.farmR: Track.swing(-30, -22),
      Bone.head: Track.keys([
        Keyframe(0, BoneTransform(dx: -6)),
        Keyframe(0.5, BoneTransform(dx: 8)),
        Keyframe(1, BoneTransform(dx: -6)),
      ]),
    },
  );

  // ===== 死虫式 =====

  /// 死虫式的肩挂点:挪到胸口上缘,竖直举起的手臂才露得出蛋体。
  static const _deadBugShoulderDx = 6.0;

  /// 死虫式(侧面):仰卧,双臂竖直向上、屈髋屈膝 90°;对侧的手过头、腿伸直放低,
  /// 停一下收回,换另一侧;慢。远侧手过头时被蛋体挡住(看不见是对的)。
  static const deadBug = MotionClip(
    id: 'dead_bug',
    facing: Facing.side,
    period: Duration(milliseconds: 3600),
    stage: _supine,
    tracks: {
      Bone.uarmL: Track.keys([
        Keyframe(0, BoneTransform(dx: _deadBugShoulderDx, rotDeg: -90)),
        Keyframe(0.2, BoneTransform(dx: _deadBugShoulderDx, rotDeg: -160)),
        Keyframe(0.3, BoneTransform(dx: _deadBugShoulderDx, rotDeg: -160)),
        Keyframe(0.5, BoneTransform(dx: _deadBugShoulderDx, rotDeg: -90)),
        Keyframe(1, BoneTransform(dx: _deadBugShoulderDx, rotDeg: -90)),
      ]),
      Bone.thighR: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: -90)),
        Keyframe(0.2, BoneTransform(rotDeg: -12)),
        Keyframe(0.3, BoneTransform(rotDeg: -12)),
        Keyframe(0.5, BoneTransform(rotDeg: -90)),
        Keyframe(1, BoneTransform(rotDeg: -90)),
      ]),
      Bone.shinR: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 90)),
        Keyframe(0.2, _zero),
        Keyframe(0.3, _zero),
        Keyframe(0.5, BoneTransform(rotDeg: 90)),
        Keyframe(1, BoneTransform(rotDeg: 90)),
      ]),
      Bone.uarmR: Track.keys([
        Keyframe(0, BoneTransform(dx: _deadBugShoulderDx, rotDeg: -90)),
        Keyframe(0.5, BoneTransform(dx: _deadBugShoulderDx, rotDeg: -90)),
        Keyframe(0.7, BoneTransform(dx: _deadBugShoulderDx, rotDeg: -160)),
        Keyframe(0.8, BoneTransform(dx: _deadBugShoulderDx, rotDeg: -160)),
        Keyframe(1, BoneTransform(dx: _deadBugShoulderDx, rotDeg: -90)),
      ]),
      Bone.thighL: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: -90)),
        Keyframe(0.5, BoneTransform(rotDeg: -90)),
        Keyframe(0.7, BoneTransform(rotDeg: -12)),
        Keyframe(0.8, BoneTransform(rotDeg: -12)),
        Keyframe(1, BoneTransform(rotDeg: -90)),
      ]),
      Bone.shinL: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 90)),
        Keyframe(0.5, BoneTransform(rotDeg: 90)),
        Keyframe(0.7, _zero),
        Keyframe(0.8, _zero),
        Keyframe(1, BoneTransform(rotDeg: 90)),
      ]),
    },
    effects: [ClipEffect.aura(rx: 26)],
  );

  // ===== 鸟狗式 =====

  /// 鸟狗式(侧面):四点跪撑(头高 18°,直臂、膝着地、脚尖点地);对侧的手向前
  /// 伸平、腿向后伸(略高于水平),停一下收回,换另一侧;慢。
  /// 肩 / 髋挂点挪到蛋体下缘:前伸的手臂从下巴下面露出来、不压脸,膝盖够得到地。
  static const birdDog = MotionClip(
    id: 'bird_dog',
    facing: Facing.side,
    period: Duration(milliseconds: 4000),
    stage: StageTransform(
      pivot: Offset(40, 50),
      rotDeg: 72,
      translate: Offset(-3, 9.6),
    ),
    basePose: {Bone.head: BoneTransform(rotDeg: -12)},
    tracks: {
      Bone.uarmL: Track.keys([
        Keyframe(0, BoneTransform(dx: 8, dy: -4, rotDeg: -72)),
        Keyframe(0.06, BoneTransform(dx: 8, dy: -4, rotDeg: -72)),
        Keyframe(0.2, BoneTransform(dx: 8, dy: -4, rotDeg: -162)),
        Keyframe(0.36, BoneTransform(dx: 8, dy: -4, rotDeg: -162)),
        Keyframe(0.5, BoneTransform(dx: 8, dy: -4, rotDeg: -72)),
        Keyframe(1, BoneTransform(dx: 8, dy: -4, rotDeg: -72)),
      ]),
      Bone.thighR: Track.keys([
        Keyframe(0, BoneTransform(dx: 13, dy: -1, rotDeg: -72)),
        Keyframe(0.06, BoneTransform(dx: 13, dy: -1, rotDeg: -72)),
        Keyframe(0.2, BoneTransform(dx: 13, dy: -1, rotDeg: 30)),
        Keyframe(0.36, BoneTransform(dx: 13, dy: -1, rotDeg: 30)),
        Keyframe(0.5, BoneTransform(dx: 13, dy: -1, rotDeg: -72)),
        Keyframe(1, BoneTransform(dx: 13, dy: -1, rotDeg: -72)),
      ]),
      Bone.shinR: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 115)),
        Keyframe(0.06, BoneTransform(rotDeg: 115)),
        Keyframe(0.2, _zero),
        Keyframe(0.36, _zero),
        Keyframe(0.5, BoneTransform(rotDeg: 115)),
        Keyframe(1, BoneTransform(rotDeg: 115)),
      ]),
      Bone.uarmR: Track.keys([
        Keyframe(0, BoneTransform(dx: 8, dy: -4, rotDeg: -72)),
        Keyframe(0.56, BoneTransform(dx: 8, dy: -4, rotDeg: -72)),
        Keyframe(0.7, BoneTransform(dx: 8, dy: -4, rotDeg: -162)),
        Keyframe(0.86, BoneTransform(dx: 8, dy: -4, rotDeg: -162)),
        Keyframe(1, BoneTransform(dx: 8, dy: -4, rotDeg: -72)),
      ]),
      Bone.thighL: Track.keys([
        Keyframe(0, BoneTransform(dx: 13, dy: -1, rotDeg: -72)),
        Keyframe(0.56, BoneTransform(dx: 13, dy: -1, rotDeg: -72)),
        Keyframe(0.7, BoneTransform(dx: 13, dy: -1, rotDeg: 30)),
        Keyframe(0.86, BoneTransform(dx: 13, dy: -1, rotDeg: 30)),
        Keyframe(1, BoneTransform(dx: 13, dy: -1, rotDeg: -72)),
      ]),
      Bone.shinL: Track.keys([
        Keyframe(0, BoneTransform(rotDeg: 115)),
        Keyframe(0.56, BoneTransform(rotDeg: 115)),
        Keyframe(0.7, _zero),
        Keyframe(0.86, _zero),
        Keyframe(1, BoneTransform(rotDeg: 115)),
      ]),
    },
    effects: [ClipEffect.aura(rx: 26)],
  );

  static const all = [
    gluteBridge,
    mountainClimber,
    sidePlank,
    bicycleCrunch,
    russianTwist,
    deadBug,
    birdDog,
  ];
}
