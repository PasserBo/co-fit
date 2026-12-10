import 'dart:async';

import 'package:ably_flutter/ably_flutter.dart' as ably;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/growth/provider/growth_providers.dart';
import '../features/room/domain/entity/room_event.dart';
import '../features/room/domain/entity/room_presence_member.dart';
import '../features/room/domain/entity/user_activity_status_entity.dart';
import '../features/room/data/room_realtime_repository.dart';
import '../features/room/provider/own_activity_status_provider.dart';
import '../features/room/provider/own_nickname_provider.dart';
import 'ably_service.dart';
import 'realtime_identity.dart';
import 'realtime_stall_watch.dart';
import 'realtime_token_source.dart';

enum AblyRuntimePhase { idle, active }

class AblyRuntimeState {
  const AblyRuntimeState({
    required this.runtimePhase,
    required this.connectionState,
    required this.channelStates,
    this.clientId,
    this.lastError,
    this.connectionStalled = false,
  });

  factory AblyRuntimeState.initial() {
    return const AblyRuntimeState(
      runtimePhase: AblyRuntimePhase.idle,
      connectionState: null,
      channelStates: <String, ably.ChannelState>{},
    );
  }

  final AblyRuntimePhase runtimePhase;
  final ably.ConnectionState? connectionState;
  final Map<String, ably.ChannelState> channelStates;
  final String? clientId;
  final String? lastError;

  /// 连不上已超过 [realtimeStallThreshold]:房间页按「离线」显示,
  /// 不等 SDK 自己慢慢判定挂起。连上时清除。
  final bool connectionStalled;

  AblyRuntimeState copyWith({
    AblyRuntimePhase? runtimePhase,
    ably.ConnectionState? connectionState,
    Map<String, ably.ChannelState>? channelStates,
    String? clientId,
    String? lastError,
    bool? connectionStalled,
    bool clearConnectionState = false,
    bool clearError = false,
  }) {
    return AblyRuntimeState(
      runtimePhase: runtimePhase ?? this.runtimePhase,
      connectionState: clearConnectionState
          ? null
          : (connectionState ?? this.connectionState),
      channelStates: channelStates ?? this.channelStates,
      clientId: clientId ?? this.clientId,
      lastError: clearError ? null : (lastError ?? this.lastError),
      connectionStalled: connectionStalled ?? this.connectionStalled,
    );
  }
}

class AblyRuntimeNotifier extends Notifier<AblyRuntimeState> {
  String? _boundUserId;
  AblyService? _ablyService;
  RoomRealtimeRepository? _repository;
  StreamSubscription<ably.ConnectionStateChange>? _connectionSubscription;
  RealtimeStallWatch? _stallWatch;
  final Map<String, StreamSubscription<ably.ChannelStateChange>>
  _channelSubscriptions = {};

  /// 自己在场(entered)的房间;重申 presence 只对它们做。
  final Set<String> _presenceRooms = {};

  @override
  AblyRuntimeState build() {
    ref.onDispose(_disposeInternals);
    return AblyRuntimeState.initial();
  }

  Future<void> initializeForUser(String userId) async {
    if (_boundUserId == userId && _repository != null) {
      return;
    }

    await _disposeInternals();

    // 凭证登录后向服务端领(change move-realtime-auth-to-server):
    // connect() 不等领到,SDK 会调 authCallback;领不到时连接转 disconnected →
    // suspended 并自行重试。房间页先显示「正在连接」,连不上超过 15 秒显示「离线」
    // (RealtimeStallWatch),和断网一样。
    final clientId = realtimeClientIdFor(userId);
    final authCallback = RealtimeAuthCallback(
      ref.read(realtimeTokenSourceProvider),
    );
    final service = AblyService(
      clientId: clientId,
      authCallback: authCallback.call,
    );
    _ablyService = service;
    _repository = RoomRealtimeRepository(service);
    _boundUserId = userId;

    state = state.copyWith(
      runtimePhase: AblyRuntimePhase.active,
      clientId: clientId,
      connectionState: ably.ConnectionState.connecting,
      channelStates: const {},
      connectionStalled: false,
      clearError: true,
    );

    _stallWatch = RealtimeStallWatch(
      onChanged: (stalled) {
        state = state.copyWith(connectionStalled: stalled);
      },
    )..observe(ably.ConnectionState.connecting);

    _connectionSubscription = service.watchConnectionState().listen((change) {
      state = state.copyWith(connectionState: change.current);
      _stallWatch?.observe(change.current);
    });

    await _repository!.connect();
  }

  Future<void> subscribeRoom({
    required String roomId,
    required String userId,
  }) async {
    await initializeForUser(userId);
    if (_repository == null) {
      return;
    }

    await _ensureRoomChannelWatched(roomId);
    _presenceRooms.add(roomId);
    // 运动中途进入新房间时带上 activity(enter 整包写 data,不带会显示 idle)。
    await _repository!.subscribeRoom(
      roomId: roomId,
      userId: userId,
      nickname: ref.read(ownNicknameProvider),
      activity: _currentActivityMap(),
    );
    // 进房那一包不带形象(身体色、成长阶段);不是默认形象时补一包完整的。
    if (ref.read(ownAvatarLookProvider).toMap().isNotEmpty) {
      try {
        await _repository!.updatePresenceData(
          roomId: roomId,
          data: _presenceData(userId, DateTime.now()),
        );
      } catch (_) {
        // 失败不挡进房;之后的重申会补上。
      }
    }
  }

  /// 在线状态的整包内容(presence update 是整包替换,每次都要带全):
  /// 我是谁、昵称、此刻的运动状态(重申到 [now])、小人的样子。
  Map<String, dynamic> _presenceData(String userId, DateTime now) {
    final status = ref.read(ownActivityStatusProvider);
    final refreshed = reassertActivityStatusAt(
      status ?? UserActivityStatusEntity.idle(),
      now,
    );
    final nickname = ref.read(ownNicknameProvider);
    final avatar = ref.read(ownAvatarLookProvider).toMap();
    return <String, dynamic>{
      'userId': userId,
      'nickname': ?nickname,
      'activity': userActivityStatusEntityToMap(refreshed),
      if (avatar.isNotEmpty) 'avatar': avatar,
    };
  }

  /// 当前自己的 activity 快照(重申到 now);idle 时返回 null。
  Map<String, dynamic>? _currentActivityMap() {
    final status = ref.read(ownActivityStatusProvider);
    if (status == null) {
      return null;
    }
    final refreshed = reassertActivityStatusAt(status, DateTime.now());
    if (refreshed.activityState == UserActivityState.idle) {
      return null;
    }
    return userActivityStatusEntityToMap(refreshed);
  }

  /// 退出 / 被移出 / 房间解散后调用。之后不再对该房间重申 presence——
  /// Ably 的 presence.update 对不在场的客户端等同 enter,不移除的话
  /// 每次出牌 / 回前台都会让人重新「出现」在已离开的房间里。
  Future<void> leaveRoom({required String roomId}) async {
    _presenceRooms.remove(roomId);
    await _channelSubscriptions.remove(roomId)?.cancel();
    state = state.copyWith(
      channelStates: {...state.channelStates}..remove(roomId),
    );
    if (_repository == null) {
      return;
    }
    await _repository!.leaveRoom(roomId: roomId);
  }

  Future<void> publishRoomEvent({required RoomEvent event}) async {
    if (_repository == null) {
      return;
    }
    await _ensureRoomChannelWatched(event.roomId);
    await _repository!.publishEvent(event: event);
  }

  Future<void> updatePresenceData({
    required String roomId,
    required Map<String, dynamic> data,
  }) async {
    if (_repository == null) {
      return;
    }
    await _ensureRoomChannelWatched(roomId);
    await _repository!.updatePresenceData(roomId: roomId, data: data);
  }

  Stream<List<RoomPresenceMember>> watchPresence({required String roomId}) {
    if (_repository == null) {
      return const Stream.empty();
    }
    return _repository!.watchPresence(roomId: roomId);
  }

  Stream<RoomEvent> watchRoomEvents({required String roomId}) {
    if (_repository == null) {
      return const Stream.empty();
    }
    return _repository!.watchRoomEvents(roomId: roomId);
  }

  /// 进后台:停掉「连不上多久算离线」的计时(回前台再从头计)。
  void onAppPaused() {
    _stallWatch?.pause();
  }

  Future<void> onAppResumed() async {
    if (_repository == null) {
      return;
    }
    _stallWatch?.resume();
    final current = state.connectionState;
    if (current != ably.ConnectionState.connected &&
        current != ably.ConnectionState.connecting) {
      await _repository!.connect();
    }
    await _reassertPresence();
  }

  /// 把 ownActivityStatusProvider 当前值广播到**所有**已订阅房间
  /// (打牌 / 完成时调用:人在多个房间里,运动状态必须处处一致)。
  Future<void> reassertPresence() => _reassertPresence();

  /// 回前台后对所有已订阅房间重申 presence:
  /// - 运动中:activity 刷新 updatedAtEpochMs(接收端严格更新检查,旧时间戳会被丢弃);
  ///   已到点则重申 idle(本地计时器随后会补发 completed 事件)。
  /// - idle:重申 `{userId, activity: idle}`,清掉后台期间可能残留的旧 active 快照。
  Future<void> _reassertPresence() async {
    final repository = _repository;
    final userId = _boundUserId;
    if (repository == null || userId == null) {
      return;
    }
    final data = _presenceData(userId, DateTime.now());
    for (final roomId in _presenceRooms.toList()) {
      try {
        await repository.updatePresenceData(roomId: roomId, data: data);
      } catch (_) {
        // 单房间重申失败不阻塞其余房间;连接层错误由 connectionState 呈现。
      }
    }
  }

  /// 登出时调用:逐房间退出 presence 后释放连接,并复位状态。
  Future<void> shutdown() async {
    final repository = _repository;
    if (repository != null) {
      for (final roomId in _presenceRooms.toList()) {
        try {
          await repository.leaveRoom(roomId: roomId);
        } catch (_) {
          // 尽力而为:离线时 leave 失败靠 Ably presence 超时兜底。
        }
      }
    }
    await _disposeInternals();
    state = AblyRuntimeState.initial();
  }

  Future<void> _ensureRoomChannelWatched(String roomId) async {
    if (_ablyService == null || _channelSubscriptions.containsKey(roomId)) {
      return;
    }
    final initial = _ablyService!.getRoomChannelState(roomId);
    state = state.copyWith(
      channelStates: {...state.channelStates, roomId: initial},
    );

    final subscription = _ablyService!
        .watchRoomChannelState(roomId: roomId)
        .listen((channelState) {
          final nextStates = {
            ...state.channelStates,
            roomId: channelState.current,
          };
          state = state.copyWith(channelStates: nextStates);
        });
    _channelSubscriptions[roomId] = subscription;
  }

  Future<void> _disposeInternals() async {
    for (final sub in _channelSubscriptions.values) {
      await sub.cancel();
    }
    _channelSubscriptions.clear();
    _presenceRooms.clear();
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;
    _stallWatch?.dispose();
    _stallWatch = null;
    await _ablyService?.dispose();
    _ablyService = null;
    _repository = null;
    _boundUserId = null;
  }
}

final ablyRuntimeProvider =
    NotifierProvider<AblyRuntimeNotifier, AblyRuntimeState>(
      AblyRuntimeNotifier.new,
    );

class AblyLifecycleBinder extends ConsumerStatefulWidget {
  const AblyLifecycleBinder({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AblyLifecycleBinder> createState() =>
      _AblyLifecycleBinderState();
}

class _AblyLifecycleBinderState extends ConsumerState<AblyLifecycleBinder>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final notifier = ref.read(ablyRuntimeProvider.notifier);
    switch (state) {
      case AppLifecycleState.resumed:
        unawaited(notifier.onAppResumed());
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        notifier.onAppPaused();
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
