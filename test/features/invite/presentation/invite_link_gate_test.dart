import 'package:cofit/core/analytics/analytics_provider.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/auth/presentation/user_bootstrap_provider.dart';
import 'package:cofit/features/invite/domain/entity/invite_link_entity.dart';
import 'package:cofit/features/invite/presentation/invite_link_gate.dart';
import 'package:cofit/features/invite/presentation/view/invite_preview_sheet_view.dart';
import 'package:cofit/features/invite/presentation/widget/invite_paste_sheet.dart';
import 'package:cofit/features/invite/provider/pending_invite_provider.dart';
import 'package:cofit/features/profile/provider/just_onboarded_provider.dart';
import 'package:cofit/features/room/data/firebase_room_repository.dart';
import 'package:cofit/features/room/data/room_repository_provider.dart';
import 'package:cofit/features/room/domain/entity/room_info_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/analytics/recording_analytics_tracker.dart';
import '../fake_deep_link_source.dart';

/// 起名后问一次「有邀请链接吗?」(add-invite-landing T7,
/// spec「起名后可以粘贴邀请」):什么时候问、什么时候不问,粘贴后弹出邀请预览。
const _userId = 'u1';
const _link = 'https://cofit-lmdyd.web.app/r/room-123?h=abc123def456';
const _invite = InviteLinkEntity(roomId: 'room-123', hash: 'abc123def456');

class _FakeRoomRepository implements FirebaseRoomRepository {
  @override
  Future<RoomInfoEntity?> fetchRoomInfo({
    required String roomId,
    bool serverOnly = false,
  }) async {
    return RoomInfoEntity(
      roomId: roomId,
      name: '早起组',
      description: '',
      visibility: RoomVisibility.unlisted,
      ownerId: 'owner',
      shareLinkHash: 'abc123def456',
      shareSalt: 's',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// 启动流程的结果由测试给出;[settle] 模拟「加入了哪些房间读完了」。
class _BootstrapNotifier extends UserBootstrapNotifier {
  _BootstrapNotifier(this._initial);

  final UserBootstrapState _initial;

  @override
  UserBootstrapState build() => _initial;

  void settle(List<String> joinedRoomIds) {
    state = UserBootstrapState(
      userId: _userId,
      joinedRoomIds: joinedRoomIds,
      phase: UserBootstrapPhase.ready,
      isGateOpen: true,
    );
  }
}

UserBootstrapState _settled([List<String> joinedRoomIds = const []]) =>
    UserBootstrapState(
      userId: _userId,
      joinedRoomIds: joinedRoomIds,
      phase: UserBootstrapPhase.ready,
      isGateOpen: true,
    );

void main() {
  late ProviderContainer container;

  ProviderContainer createContainer(UserBootstrapState bootstrap) {
    final c = ProviderContainer(
      overrides: [
        deepLinkSourceProvider.overrideWithValue(FakeDeepLinkSource()),
        firebaseRoomRepositoryProvider.overrideWithValue(_FakeRoomRepository()),
        analyticsTrackerProvider.overrideWithValue(RecordingAnalyticsTracker()),
        userBootstrapProvider.overrideWith(() => _BootstrapNotifier(bootstrap)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  // 邀请预览里有循环动画,不能用 pumpAndSettle。
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pumpGate(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: CoFitTheme.dark,
          home: const InviteLinkGate(
            userId: _userId,
            child: Scaffold(body: Text('主界面')),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  bool asked() => find.byType(InvitePasteSheet).evaluate().isNotEmpty;

  testWidgets('刚起完名、没有房间、没有等着的邀请:问一次', (tester) async {
    container = createContainer(_settled());
    container.read(justOnboardedProvider.notifier).mark(_userId);

    await pumpGate(tester);

    expect(asked(), isTrue);
    expect(find.text('有邀请链接吗?'), findsOneWidget);
    expect(container.read(justOnboardedProvider), isNull);
  });

  testWidgets('粘贴邀请:弹出那个房间的邀请预览', (tester) async {
    container = createContainer(_settled());
    container.read(justOnboardedProvider.notifier).mark(_userId);
    await pumpGate(tester);

    await tester.enterText(find.byType(TextField), '加入我的房间「早起组」:$_link');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, '打开邀请'));
    await settle(tester);

    expect(asked(), isFalse);
    expect(find.byType(InvitePreviewSheetView), findsOneWidget);
    expect(find.text('早起组'), findsOneWidget);
    expect(container.read(pendingInviteProvider), isNull);
  });

  testWidgets('跳过:进入主界面,之后不再问', (tester) async {
    final bootstrap = _BootstrapNotifier(_settled());
    container = ProviderContainer(
      overrides: [
        deepLinkSourceProvider.overrideWithValue(FakeDeepLinkSource()),
        firebaseRoomRepositoryProvider.overrideWithValue(_FakeRoomRepository()),
        userBootstrapProvider.overrideWith(() => bootstrap),
      ],
    );
    addTearDown(container.dispose);
    container.read(justOnboardedProvider.notifier).mark(_userId);
    await pumpGate(tester);

    await tester.tap(find.text('跳过'));
    await tester.pumpAndSettle();
    expect(asked(), isFalse);
    expect(find.text('主界面'), findsOneWidget);

    // 房间列表再读一遍也不会再问
    bootstrap.settle(const []);
    await tester.pumpAndSettle();
    expect(asked(), isFalse);
  });

  testWidgets('点邀请链接打开 App 的:直接弹邀请预览,不问', (tester) async {
    container = createContainer(_settled());
    container.read(justOnboardedProvider.notifier).mark(_userId);
    container.read(pendingInviteProvider.notifier).open(_invite);

    await pumpGate(tester);

    expect(find.byType(InvitePreviewSheetView), findsOneWidget);
    expect(asked(), isFalse);
    expect(container.read(justOnboardedProvider), isNull);

    // 关掉预览后也不再问
    await tester.tap(find.text('暂不'));
    await settle(tester);
    expect(asked(), isFalse);
  });

  testWidgets('起名前已经是某个房间的成员:不问', (tester) async {
    container = createContainer(_settled(['r1']));
    container.read(justOnboardedProvider.notifier).mark(_userId);

    await pumpGate(tester);

    expect(asked(), isFalse);
    expect(container.read(justOnboardedProvider), isNull);
  });

  testWidgets('不是刚起完名(老用户打开 App):不问', (tester) async {
    container = createContainer(_settled());

    await pumpGate(tester);

    expect(asked(), isFalse);
  });

  testWidgets('刚起完名的是另一个账号:不问', (tester) async {
    container = createContainer(_settled());
    container.read(justOnboardedProvider.notifier).mark('someone-else');

    await pumpGate(tester);

    expect(asked(), isFalse);
  });

  testWidgets('加入了哪些房间还没读完:先不问,读完再决定', (tester) async {
    final bootstrap = _BootstrapNotifier(
      const UserBootstrapState(
        userId: _userId,
        phase: UserBootstrapPhase.loadingRooms,
        isGateOpen: true,
      ),
    );
    container = ProviderContainer(
      overrides: [
        deepLinkSourceProvider.overrideWithValue(FakeDeepLinkSource()),
        firebaseRoomRepositoryProvider.overrideWithValue(_FakeRoomRepository()),
        userBootstrapProvider.overrideWith(() => bootstrap),
      ],
    );
    addTearDown(container.dispose);
    container.read(justOnboardedProvider.notifier).mark(_userId);

    await pumpGate(tester);
    expect(asked(), isFalse);
    expect(container.read(justOnboardedProvider), _userId);

    bootstrap.settle(const []);
    await tester.pumpAndSettle();
    expect(asked(), isTrue);
  });
}
