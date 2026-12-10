import 'package:cofit/features/action/domain/entity/action_source.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/domain/follow_card.dart';
import 'package:cofit/features/room/domain/entity/user_activity_status_entity.dart';
import 'package:flutter_test/flutter_test.dart';

const _squat = ActionTemplateCard(
  id: 'squat',
  name: 'Squat',
  type: ActionType.strength,
  rawType: 'strength',
  ablyActionId: 'squat',
  defaultDurationSec: 60,
  motionId: 'squat',
);

UserActivityStatusEntity _status({
  UserActivityState state = UserActivityState.active,
  String? sessionId = 's1',
  String? templateId = 'squat',
  String? templateName = '深蹲',
  String? actionKey = 'strength',
  String? motionId = 'squat',
  int? remainingSec = 40,
}) => UserActivityStatusEntity(
  activityState: state,
  sessionId: sessionId,
  templateId: templateId,
  templateName: templateName,
  actionKey: actionKey,
  motionId: motionId,
  durationSec: 60,
  remainingSec: remainingSec,
);

void main() {
  ActionTemplateCard? offer(
    UserActivityStatusEntity status, {
    bool selfExercising = false,
    List<ActionTemplateCard> cards = const [_squat],
  }) => followCardOf(
    status: status,
    selfExercising: selfExercising,
    cards: cards,
  );

  group('能不能跟', () {
    test('对方正在做、剩余时间够、自己没在做:可以', () {
      expect(offer(_status()), isNotNull);
    });

    test('自己正在做卡:不能', () {
      expect(offer(_status(), selfExercising: true), isNull);
    });

    test('对方暂停 / 待机:不能', () {
      expect(offer(_status(state: UserActivityState.paused)), isNull);
      expect(offer(_status(state: UserActivityState.idle)), isNull);
    });

    test('剩余不到 10 秒:不能;正好 10 秒:可以', () {
      expect(offer(_status(remainingSec: 9)), isNull);
      expect(offer(_status(remainingSec: followMinRemainingSec)), isNotNull);
      expect(offer(_status(remainingSec: null)), isNull);
    });

    test('不知道是哪一次(没有 sessionId):不能', () {
      expect(offer(_status(sessionId: null)), isNull);
    });
  });

  group('要打出的卡', () {
    test('对方的卡在我的卡里:用我这张(我的语言),时长改成对方的剩余时间', () {
      final card = offer(_status())!;
      expect(card.id, 'squat');
      expect(card.name, 'Squat');
      expect(card.motionId, 'squat');
      expect(card.defaultDurationSec, 40);
      // 不改原来的卡
      expect(_squat.defaultDurationSec, 60);
    });

    test('对方的自建卡:用对方状态里的名字、类型、动作临时组一张', () {
      final card = offer(
        _status(
          templateId: 'lin-custom-1',
          templateName: '遛狗小跑',
          actionKey: 'cardio',
          motionId: 'jog',
          remainingSec: 25,
        ),
      )!;
      expect(card.id, 'lin-custom-1');
      expect(card.name, '遛狗小跑');
      expect(card.type, ActionType.cardio);
      expect(card.rawType, 'cardio');
      expect(card.motionId, 'jog');
      expect(card.defaultDurationSec, 25);
      expect(card.source, ActionSource.friendShared);
    });

    test('对方的状态里没有卡 id:用会话 id 起一个', () {
      final card = offer(_status(templateId: null, templateName: '神秘动作'))!;
      expect(card.id, 'follow-s1');
      expect(card.name, '神秘动作');
    });

    test('连名字和类型都没有:不给跟', () {
      expect(
        offer(_status(templateId: null, templateName: null, actionKey: null)),
        isNull,
      );
    });
  });
}
