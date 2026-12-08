import 'package:ably_flutter/ably_flutter.dart' as ably;
import 'package:cofit/firestore/realtime_stall_watch.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

/// 连不上超过 15 秒就按「离线」显示(change move-realtime-auth-to-server T8 发现)。
void main() {
  const connecting = ably.ConnectionState.connecting;
  const disconnected = ably.ConnectionState.disconnected;
  const suspended = ably.ConnectionState.suspended;
  const connected = ably.ConnectionState.connected;
  const justUnder = Duration(seconds: 14, milliseconds: 999);
  const tick = Duration(milliseconds: 1);

  late List<bool> changes;
  late RealtimeStallWatch watch;

  setUp(() {
    changes = [];
    watch = RealtimeStallWatch(onChanged: changes.add);
  });

  test('门槛是 15 秒', () {
    expect(realtimeStallThreshold, const Duration(seconds: 15));
  });

  test('一直连不上:满 15 秒才算离线', () {
    fakeAsync((async) {
      watch.observe(connecting);
      async.elapse(justUnder);
      expect(watch.stalled, isFalse);
      async.elapse(tick);
      expect(watch.stalled, isTrue);
      expect(changes, [true]);
      watch.dispose();
    });
  });

  test('15 秒内连上:不算离线', () {
    fakeAsync((async) {
      watch.observe(connecting);
      async.elapse(const Duration(seconds: 3));
      watch.observe(connected);
      async.elapse(const Duration(minutes: 2));
      expect(watch.stalled, isFalse);
      expect(changes, isEmpty);
      watch.dispose();
    });
  });

  test('连接中 / 断开之间来回切换不重新计时', () {
    fakeAsync((async) {
      watch.observe(connecting);
      async.elapse(const Duration(seconds: 10));
      watch.observe(disconnected);
      async.elapse(const Duration(seconds: 4));
      watch.observe(connecting);
      async.elapse(const Duration(seconds: 1));
      expect(watch.stalled, isTrue);
      watch.dispose();
    });
  });

  test('离线后 SDK 反复重试:保持离线,不来回闪', () {
    fakeAsync((async) {
      watch.observe(connecting);
      async.elapse(const Duration(seconds: 15));
      for (var i = 0; i < 3; i++) {
        watch.observe(suspended);
        async.elapse(const Duration(seconds: 30));
        watch.observe(connecting);
        async.elapse(const Duration(seconds: 10));
      }
      expect(watch.stalled, isTrue);
      expect(changes, [true]);
      watch.dispose();
    });
  });

  test('离线后连上:立刻清除;之后再断开重新从 0 计时', () {
    fakeAsync((async) {
      watch.observe(connecting);
      async.elapse(const Duration(seconds: 15));
      watch.observe(connected);
      expect(watch.stalled, isFalse);
      expect(changes, [true, false]);

      watch.observe(disconnected);
      async.elapse(justUnder);
      expect(watch.stalled, isFalse);
      async.elapse(tick);
      expect(watch.stalled, isTrue);
      expect(changes, [true, false, true]);
      watch.dispose();
    });
  });

  group('前后台', () {
    test('后台期间不计时;回前台从 0 计', () {
      fakeAsync((async) {
        watch.observe(connecting);
        async.elapse(const Duration(seconds: 10));
        watch.pause();
        async.elapse(const Duration(minutes: 5));
        expect(watch.stalled, isFalse);

        watch.resume();
        async.elapse(justUnder);
        expect(watch.stalled, isFalse);
        async.elapse(tick);
        expect(watch.stalled, isTrue);
        watch.dispose();
      });
    });

    test('离线时进后台、回前台:先清掉离线,重新连这一次按正在连接显示', () {
      fakeAsync((async) {
        watch.observe(disconnected);
        async.elapse(const Duration(seconds: 15));
        watch.pause();
        expect(watch.stalled, isTrue);

        watch.resume();
        expect(watch.stalled, isFalse);
        async.elapse(const Duration(seconds: 15));
        expect(watch.stalled, isTrue);
        expect(changes, [true, false, true]);
        watch.dispose();
      });
    });

    test('回前台时已连上:不计时', () {
      fakeAsync((async) {
        watch.observe(connected);
        watch.pause();
        watch.resume();
        async.elapse(const Duration(minutes: 1));
        expect(watch.stalled, isFalse);
        expect(changes, isEmpty);
        watch.dispose();
      });
    });

    test('没进过后台的 resume(只是短暂失焦)不影响正在走的表', () {
      fakeAsync((async) {
        watch.observe(connecting);
        async.elapse(const Duration(seconds: 10));
        watch.resume();
        async.elapse(const Duration(seconds: 5));
        expect(watch.stalled, isTrue);
        watch.dispose();
      });
    });
  });

  test('dispose 之后不再回调', () {
    fakeAsync((async) {
      watch.observe(connecting);
      watch.dispose();
      async.elapse(const Duration(minutes: 1));
      expect(changes, isEmpty);
      expect(async.pendingTimers, isEmpty);
    });
  });
}
