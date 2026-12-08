import 'dart:async';

import '../../../core/analytics/analytics_events.dart';
import '../../../core/analytics/analytics_tracker.dart';
import '../domain/invite_sharer.dart';

/// 分享邀请,面板关上后记 `invite_shared`(change add-launch-analytics T5)。
///
/// 调用方先取好 [sharer] 与 [analytics]:建房成功后弹邀请卡时建房页已经关掉,
/// 那时不能再用它的 ref。系统不告诉结果、或分享本身出错时不记。
Future<void> shareInviteAndLog({
  required InviteSharer sharer,
  required AnalyticsTracker analytics,
  required String text,
  required String source,
}) async {
  final bool? completed;
  try {
    completed = await sharer.share(text);
  } catch (_) {
    return;
  }
  if (completed == null) {
    return;
  }
  unawaited(
    analytics.log(AnalyticsEvents.inviteShared, {
      AnalyticsEvents.pSource: source,
      AnalyticsEvents.pCompleted: AnalyticsEvents.flag(completed),
    }),
  );
}
