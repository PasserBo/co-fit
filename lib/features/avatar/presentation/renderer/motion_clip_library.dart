import '../../../action/domain/entity/action_type.dart';
import '../../domain/entity/avatar_motion.dart';
import 'clips/core_states.dart';
import 'clips/exercise_clips.dart';
import 'clips/gear_clips.dart';
import 'clips/mat_clips.dart';
import 'clips/prop_clips.dart';
import 'clips/snack_clips.dart';
import 'rig/motion_clip.dart';

/// 动画指令 → clip 的查找表。P2 起 `AvatarMotion.motionId` 优先,
/// 未命中回类型原型;再未命中回 strength 原型(与 `ActionType.fallback` 一致)。
abstract final class MotionClipLibrary {
  static const Map<ActionType, MotionClip> prototypes = {
    ActionType.strength: CoreStateClips.squat,
    ActionType.cardio: CoreStateClips.run,
    ActionType.core: CoreStateClips.plank,
    ActionType.flexibility: CoreStateClips.stretch,
  };

  static const List<MotionClip> all = [
    CoreStateClips.idle,
    CoreStateClips.windup,
    CoreStateClips.squat,
    CoreStateClips.run,
    CoreStateClips.plank,
    CoreStateClips.stretch,
    CoreStateClips.paused,
    CoreStateClips.finish,
    CoreStateClips.idleStand,
    CoreStateClips.board,
    CoreStateClips.leave,
    ...ExerciseClips.all,
    ...PropClips.all,
    ...SnackClips.all,
    ...MatClips.all,
    ...GearClips.all,
  ];

  /// 可被卡片选用的动作(排除 idle/windup/paused/finish/上台下台 这类状态 clip)。
  static List<MotionClip> get exercises => all
      .where(
        (c) =>
            c != CoreStateClips.idle &&
            c != CoreStateClips.windup &&
            c != CoreStateClips.paused &&
            c != CoreStateClips.finish &&
            c != CoreStateClips.idleStand &&
            c != CoreStateClips.board &&
            c != CoreStateClips.leave,
      )
      .toList(growable: false);

  /// 动作所属类型(原型 = 该类型;其余按 id 表),给选择器分组用。
  static const Map<String, ActionType> typeOf = {
    'squat': ActionType.strength,
    'lunge': ActionType.strength,
    'pushup': ActionType.strength,
    'sit_to_stand': ActionType.strength,
    'desk_pushup': ActionType.strength,
    'wall_sit': ActionType.strength,
    'calf_raise': ActionType.strength,
    'glute_bridge': ActionType.strength,
    'biceps_curl': ActionType.strength,
    'shoulder_press': ActionType.strength,
    'run_in_place': ActionType.cardio,
    'jumping_jack': ActionType.cardio,
    'high_knees': ActionType.cardio,
    'step_jack': ActionType.cardio,
    'fast_march': ActionType.cardio,
    'walk': ActionType.cardio,
    'skater': ActionType.cardio,
    'burpee': ActionType.cardio,
    'mountain_climber': ActionType.cardio,
    'jump_rope': ActionType.cardio,
    'plank': ActionType.core,
    'crunch': ActionType.core,
    'leg_raise': ActionType.core,
    'standing_cross_crunch': ActionType.core,
    'side_plank': ActionType.core,
    'bicycle_crunch': ActionType.core,
    'russian_twist': ActionType.core,
    'dead_bug': ActionType.core,
    'bird_dog': ActionType.core,
    'side_stretch': ActionType.flexibility,
    'cat_cow': ActionType.flexibility,
    'forward_fold': ActionType.flexibility,
    'shoulder_squeeze': ActionType.flexibility,
    'seated_twist': ActionType.flexibility,
    'neck_stretch': ActionType.flexibility,
    'breathing': ActionType.flexibility,
    'downward_dog': ActionType.flexibility,
    'child_pose': ActionType.flexibility,
    'hip_stretch': ActionType.flexibility,
  };

  static MotionClip? byId(String? id) {
    if (id == null) {
      return null;
    }
    for (final clip in all) {
      if (clip.id == id) {
        return clip;
      }
    }
    return null;
  }

  static MotionClip resolve(AvatarMotion motion) {
    return switch (motion.state) {
      AvatarMotionState.idle =>
        motion.grounded ? CoreStateClips.idleStand : CoreStateClips.idle,
      AvatarMotionState.board => CoreStateClips.board,
      AvatarMotionState.leave => CoreStateClips.leave,
      AvatarMotionState.windup => CoreStateClips.windup,
      AvatarMotionState.paused => CoreStateClips.paused,
      AvatarMotionState.finish => CoreStateClips.finish,
      AvatarMotionState.habit =>
        byId(motion.motionId) ??
            (motion.grounded ? CoreStateClips.idleStand : CoreStateClips.idle),
      AvatarMotionState.exercise =>
        byId(motion.motionId) ??
            prototypes[motion.actionType ?? ActionType.fallback]!,
    };
  }
}
