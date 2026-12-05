import '../../action/domain/entity/action_type.dart';
import 'renderer/motion_clip_library.dart';
import 'renderer/rig/motion_clip.dart';

/// 卡面上的定格姿势:取动作循环里最能代表这个动作的一刻。
///
/// 大多数动作的「顶点」在循环正中(蹲到最低、举到最高),所以默认取 0.5;
/// 顶点不在正中的动作在 [motionPoseTimes] 里单独写。时刻是内容,换一帧只改这里。
const double defaultMotionPoseTime = 0.5;

const Map<String, double> motionPoseTimes = {
  // 大腿抬到水平的一刻在循环开头
  'high_knees': 0,
  // 半起身:椅子露出最多,看得出是从椅子上站起来
  'sit_to_stand': 0.3,
  // 肘已弯、胸口还没压到桌沿
  'desk_pushup': 0.25,
  // 转到一侧的最远处
  'seated_twist': 0.25,
  // 一只脚点到侧面、双臂举过头
  'step_jack': 0.25,
  // 一侧膝盖抬到最高
  'fast_march': 0.25,
  // 近侧腿迈在前面
  'walk': 0,
  // 手肘与对侧膝盖相碰
  'standing_cross_crunch': 0.25,
  // 俯撑的一刻(站立的帧和别的动作分不开)
  'burpee': 0.3,
  // 跳到一侧落地、另一条腿交叉在后
  'skater': 0.25,
  // 头倾到一侧停住
  'neck_stretch': 0.3,
  // 吸满气、双臂打开
  'breathing': 0.47,
  // 一条腿收到肚子下、另一条向后伸直
  'mountain_climber': 0,
  // 斜撑、上方手臂举直
  'side_plank': 0,
  // 一侧的手过头、对侧腿伸直
  'dead_bug': 0.25,
  // 一侧的手向前伸平、对侧腿向后伸
  'bird_dog': 0.25,
  // 两条腿都伸直的倒 V
  'downward_dog': 0,
  // 屈肘、前臂朝上的「W」形(伸直的一刻和别的举手动作分不开)
  'shoulder_press': 0.25,
};

/// 动作 [clipId] 的定格时刻(0–1)。
double motionPoseTime(String clipId) =>
    motionPoseTimes[clipId] ?? defaultMotionPoseTime;

/// 卡面定格用哪个动作:卡上指定的动作;没指定或不认识 → 该类型的原型动作
/// (与小人运动时的兜底规则一致)。
MotionClip motionPoseClip({required ActionType type, String? motionId}) {
  final clip = MotionClipLibrary.byId(motionId);
  if (clip != null && MotionClipLibrary.exercises.contains(clip)) {
    return clip;
  }
  return MotionClipLibrary.prototypes[type]!;
}
