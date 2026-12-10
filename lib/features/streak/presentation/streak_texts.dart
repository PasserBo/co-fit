import '../../../core/l10n/l10n.dart';
import '../domain/streak_status.dart';

/// 连胜的主文字:连续几周 / 开始连胜 / 重新开始(断了不显示 0)。
String streakValueText(AppLocalizations l10n, StreakStatus status) {
  if (status.count > 0) {
    return l10n.streakCountWeeks(status.count);
  }
  return status.broken ? l10n.streakRestart : l10n.streakStart;
}

/// 主文字下面的一句:本周已算数 / 本周还差几天。
/// [longestWhenIdle]:断了、而且这周还没出过牌时,改说最长连胜(今日面板用;
/// 运动历史页另有地方写最长连胜,传 false)。
String streakHintText(
  AppLocalizations l10n,
  StreakStatus status, {
  bool longestWhenIdle = true,
}) {
  if (status.periodQualified) {
    return l10n.streakWeekQualified;
  }
  if (longestWhenIdle && status.broken && status.periodDays == 0) {
    return l10n.streakLongestWeeks(status.longest);
  }
  return l10n.streakWeekDaysToGo(status.daysToGo);
}
