import 'package:cofit/core/analytics/analytics_tracker.dart';

/// 测试用:记下每一条事件,供断言「发了什么、带什么参数」。
/// 用法:`analyticsTrackerProvider.overrideWithValue(tracker)`。
class RecordingAnalyticsTracker implements AnalyticsTracker {
  final events = <({String name, Map<String, Object> params})>[];

  @override
  Future<void> log(String name, [Map<String, Object> params = const {}]) async {
    events.add((name: name, params: params));
  }

  /// 名字为 [name] 的事件,按发出顺序。
  List<Map<String, Object>> paramsOf(String name) => [
    for (final event in events)
      if (event.name == name) event.params,
  ];

  List<String> get names => [for (final event in events) event.name];
}
