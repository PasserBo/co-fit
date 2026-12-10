import 'package:cofit/features/action/domain/action_session_history_repository.dart';
import 'package:cofit/features/action/domain/entity/action_session_record.dart';
import 'package:cofit/features/action/domain/entity/action_source.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/domain/entity/template_card_session.dart';
import 'package:cofit/features/action/usecase/record_completed_session_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeHistoryRepository implements ActionSessionHistoryRepository {
  final List<ActionSessionRecord> recorded = [];
  Object? throwOnRecord;

  @override
  Future<void> recordSession(ActionSessionRecord record) async {
    if (throwOnRecord != null) {
      throw throwOnRecord!;
    }
    recorded.add(record);
  }

  @override
  Future<List<ActionSessionRecord>> fetchRecentSessions({
    required String userId,
    int limit = 100,
  }) async {
    return recorded;
  }
}

void main() {
  final startedAt = DateTime(2026, 8, 10, 9, 30);
  final completedAt = DateTime(2026, 8, 10, 9, 31);

  final session = TemplateCardSession(
    templateId: 'template-1',
    sessionId: 'session-1',
    roomId: 'room-1',
    userId: 'user-1',
    status: TemplateCardSessionStatus.completed,
    startedAt: startedAt,
  );

  const card = ActionTemplateCard(
    id: 'template-1',
    name: '深蹲',
    type: ActionType.strength,
    rawType: 'strength',
    source: ActionSource.official,
    ablyActionId: 'squat',
    defaultDurationSec: 60,
    intensityBaseline: {},
  );

  test('maps session + card into a completed record', () async {
    final repository = _FakeHistoryRepository();
    final usecase = RecordCompletedSessionUsecase(
      repository,
      now: () => completedAt,
    );

    final record = await usecase.execute(session: session, card: card);

    expect(repository.recorded, hasLength(1));
    expect(record.sessionId, 'session-1');
    expect(record.roomId, 'room-1');
    expect(record.userId, 'user-1');
    expect(record.templateId, 'template-1');
    expect(record.templateName, '深蹲');
    expect(record.actionKey, 'strength');
    expect(record.durationSec, 60);
    expect(record.startedAt, startedAt);
    expect(record.completedAt, completedAt);
    expect(record.status, ActionSessionRecordStatus.completed);
  });

  test('带上设备时差;「房间里有没有别人在做」「跟着谁做」原样写进记录', () async {
    final repository = _FakeHistoryRepository();
    final usecase = RecordCompletedSessionUsecase(
      repository,
      now: () => completedAt,
    );

    final plain = await usecase.execute(session: session, card: card);
    expect(plain.utcOffsetMinutes, completedAt.timeZoneOffset.inMinutes);
    expect(plain.othersExercising, isNull);
    expect(plain.followedUid, isNull);
    expect(plain.toMap().containsKey('othersExercising'), isFalse);
    expect(plain.toMap().containsKey('followedUid'), isFalse);
    expect(
      plain.toMap()['utcOffsetMinutes'],
      completedAt.timeZoneOffset.inMinutes,
    );

    final together = await usecase.execute(
      session: session,
      card: card,
      othersExercising: true,
      followedUid: 'friend-1',
    );
    expect(together.toMap()['othersExercising'], isTrue);
    expect(together.toMap()['followedUid'], 'friend-1');
    expect(
      ActionSessionRecord.fromMap(together.toMap()).othersExercising,
      isTrue,
    );
    expect(
      ActionSessionRecord.fromMap(together.toMap()).followedUid,
      'friend-1',
    );
  });

  test('completedAt 不晚于 startedAt + 时长(App 在后台挂起,回到前台才完成)', () async {
    final repository = _FakeHistoryRepository();
    // 9:30 开始的 60 秒卡,第二天早上才回到前台
    final usecase = RecordCompletedSessionUsecase(
      repository,
      now: () => DateTime(2026, 8, 11, 8),
    );

    final record = await usecase.execute(session: session, card: card);

    expect(record.completedAt, startedAt.add(const Duration(seconds: 60)));
  });

  test('提前结束:completedAt 用当前时间', () async {
    final repository = _FakeHistoryRepository();
    final early = startedAt.add(const Duration(seconds: 20));
    final usecase = RecordCompletedSessionUsecase(repository, now: () => early);

    final record = await usecase.execute(session: session, card: card);

    expect(record.completedAt, early);
  });

  test(
    'propagates repository failure (caller decides fire-and-forget)',
    () async {
      final repository = _FakeHistoryRepository()
        ..throwOnRecord = StateError('firestore down');
      final usecase = RecordCompletedSessionUsecase(
        repository,
        now: () => completedAt,
      );

      await expectLater(
        usecase.execute(session: session, card: card),
        throwsStateError,
      );
    },
  );
}
