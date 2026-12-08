import 'dart:async';

import 'package:ably_flutter/ably_flutter.dart' as ably;

/// 连不上多久就当作「离线」(房间页显示「网络已断开,恢复后自动重连」)。
///
/// 实时服务 SDK 自己的「挂起」要第一次失败后过 60 秒、再等下一次重试失败才判定,
/// 飞行模式下要 1–1.5 分钟房间页才显示离线(change move-realtime-auth-to-server
/// T8 发现)。正常网络下首次连接几秒就好;切 Wi-Fi 这类短暂断线通常 15 秒内恢复,
/// 不会误报成离线。
const Duration realtimeStallThreshold = Duration(seconds: 15);

/// 盯着实时连接状态:从离开「已连接」起超过 [threshold] 仍没连上 → stalled;
/// 连上的那一刻清除。
///
/// - 计时从第一次离开「已连接」开始;之后连接中 / 断开 / 挂起之间来回切换不重新计时。
/// - stalled 之后保持到连上为止,不会随 SDK 每次重试在「离线」「正在连接」之间闪。
/// - App 进后台时停表([pause]),回前台清零重计([resume]):后台挂起期间到点的
///   计时器会在回前台的一瞬间触发,不停表的话每次回前台都可能闪一下「离线」。
class RealtimeStallWatch {
  RealtimeStallWatch({
    required this.onChanged,
    this.threshold = realtimeStallThreshold,
  });

  /// stalled 变化时调用(只在真的变化时)。
  final void Function(bool stalled) onChanged;
  final Duration threshold;

  Timer? _timer;
  bool _stalled = false;
  bool _paused = false;
  ably.ConnectionState? _last;

  bool get stalled => _stalled;

  void observe(ably.ConnectionState? connectionState) {
    _last = connectionState;
    if (connectionState == ably.ConnectionState.connected) {
      _cancelTimer();
      _set(false);
      return;
    }
    _startTimerIfNeeded();
  }

  /// App 进后台:停表,stalled 保持原样(后台看不到界面)。
  void pause() {
    _paused = true;
    _cancelTimer();
  }

  /// App 回前台:之前停过表才处理——清掉 stalled,没连上就从头计时
  /// (回前台会重新发起连接,这次尝试先按「正在连接」显示)。
  void resume() {
    if (!_paused) {
      return;
    }
    _paused = false;
    _set(false);
    final last = _last;
    if (last != null && last != ably.ConnectionState.connected) {
      _startTimerIfNeeded();
    }
  }

  void dispose() {
    _cancelTimer();
  }

  void _startTimerIfNeeded() {
    if (_paused || _stalled || _timer != null) {
      return;
    }
    _timer = Timer(threshold, () {
      _timer = null;
      _set(true);
    });
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _set(bool value) {
    if (_stalled == value) {
      return;
    }
    _stalled = value;
    onChanged(value);
  }
}
