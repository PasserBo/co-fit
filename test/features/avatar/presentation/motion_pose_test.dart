import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/avatar/presentation/motion_names.dart';
import 'package:cofit/features/avatar/presentation/motion_pose.dart';
import 'package:cofit/features/avatar/presentation/renderer/clips/core_states.dart';
import 'package:cofit/features/avatar/presentation/renderer/motion_clip_library.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('单独指定定格时刻的都是认识的运动动作,时刻在 0–1 之间', () {
    final exercises = MotionClipLibrary.exercises.map((c) => c.id).toSet();
    for (final entry in motionPoseTimes.entries) {
      expect(exercises, contains(entry.key));
      expect(entry.value, inInclusiveRange(0, 1), reason: entry.key);
    }
  });

  test('没有单独指定的动作取循环正中', () {
    expect(motionPoseTime('squat'), defaultMotionPoseTime);
    expect(motionPoseTime('high_knees'), 0);
  });

  test('卡上指定了认识的动作就用它;没指定 / 不认识 / 不是运动动作 → 类型原型', () {
    expect(
      motionPoseClip(type: ActionType.cardio, motionId: 'lunge').id,
      'lunge',
    );
    for (final motionId in [null, 'no_such_motion', CoreStateClips.idle.id]) {
      for (final type in ActionType.values) {
        expect(
          motionPoseClip(type: type, motionId: motionId),
          MotionClipLibrary.prototypes[type],
          reason: '$type / $motionId',
        );
      }
    }
  });

  test('每个可选的运动动作都分了类型、四种语言都有名字', () {
    for (final clip in MotionClipLibrary.exercises) {
      expect(MotionClipLibrary.typeOf, contains(clip.id), reason: clip.id);
      for (final locale in AppLocale.supported) {
        final name = motionDisplayName(lookupAppLocalizations(locale), clip.id);
        expect(name, isNotNull, reason: '${clip.id} 在 $locale 没有名字');
        expect(name!.trim(), isNotEmpty, reason: '${clip.id} 在 $locale');
      }
    }
  });
}
