import 'package:ably_flutter/ably_flutter.dart' as ably;
import 'package:cofit/features/room/provider/room_connection_status_provider.dart';
import 'package:cofit/firestore/ably_state_machine.dart';
import 'package:flutter_test/flutter_test.dart';

AblyRuntimeState _state({
  AblyRuntimePhase phase = AblyRuntimePhase.active,
  ably.ConnectionState? connection,
  ably.ChannelState? channel,
  bool stalled = false,
}) {
  return AblyRuntimeState(
    runtimePhase: phase,
    connectionState: connection,
    channelStates: channel == null ? const {} : {'r1': channel},
    connectionStalled: stalled,
  );
}

void main() {
  test('idle (not yet initialized) → connecting', () {
    expect(
      roomConnectionStatusOf(_state(phase: AblyRuntimePhase.idle), 'r1'),
      RoomConnectionStatus.connecting,
    );
  });

  test('connected + attached → live', () {
    expect(
      roomConnectionStatusOf(
        _state(
          connection: ably.ConnectionState.connected,
          channel: ably.ChannelState.attached,
        ),
        'r1',
      ),
      RoomConnectionStatus.live,
    );
  });

  test('connected but channel not attached yet → connecting', () {
    expect(
      roomConnectionStatusOf(
        _state(connection: ably.ConnectionState.connected),
        'r1',
      ),
      RoomConnectionStatus.connecting,
    );
  });

  test('disconnected (transient) → connecting; suspended → offline', () {
    expect(
      roomConnectionStatusOf(
        _state(connection: ably.ConnectionState.disconnected),
        'r1',
      ),
      RoomConnectionStatus.connecting,
    );
    expect(
      roomConnectionStatusOf(
        _state(connection: ably.ConnectionState.suspended),
        'r1',
      ),
      RoomConnectionStatus.offline,
    );
  });

  test('连不上超过 15 秒(stalled):connecting / disconnected → offline', () {
    for (final connection in [
      ably.ConnectionState.initialized,
      ably.ConnectionState.connecting,
      ably.ConnectionState.disconnected,
      null,
    ]) {
      expect(
        roomConnectionStatusOf(
          _state(connection: connection, stalled: true),
          'r1',
        ),
        RoomConnectionStatus.offline,
        reason: '$connection',
      );
    }
  });

  test('stalled 不盖过 failed / closed(仍是 unavailable)', () {
    for (final connection in [
      ably.ConnectionState.failed,
      ably.ConnectionState.closed,
      ably.ConnectionState.closing,
    ]) {
      expect(
        roomConnectionStatusOf(
          _state(connection: connection, stalled: true),
          'r1',
        ),
        RoomConnectionStatus.unavailable,
        reason: '$connection',
      );
    }
  });

  test('failed connection or failed channel → unavailable', () {
    expect(
      roomConnectionStatusOf(
        _state(connection: ably.ConnectionState.failed),
        'r1',
      ),
      RoomConnectionStatus.unavailable,
    );
    expect(
      roomConnectionStatusOf(
        _state(
          connection: ably.ConnectionState.connected,
          channel: ably.ChannelState.failed,
        ),
        'r1',
      ),
      RoomConnectionStatus.unavailable,
    );
  });
}
