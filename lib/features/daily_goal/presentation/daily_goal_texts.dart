import '../../../core/l10n/l10n.dart';
import '../domain/daily_progress_metric.dart';
import '../domain/entity/daily_progress.dart';

/// 今日进度的显示文字:按「单位的键」取当前语言的说法。
/// 规则层只给数字和键(见 [DailyProgressUnits]);不认识的键只显示数字。

/// 「1 / 2 张」。
String dailyProgressValueText(AppLocalizations l10n, DailyProgress progress) {
  return switch (progress.unit) {
    DailyProgressUnits.cards => l10n.dailyGoalValueCards(
      progress.current,
      progress.target,
    ),
    DailyProgressUnits.minutes => l10n.dailyGoalValueMinutes(
      progress.current,
      progress.target,
    ),
    _ => '${progress.current} / ${progress.target}',
  };
}

/// 进度下面的默认提示:「今日目标已达成」/「还差 1 张」。
String dailyProgressHintText(AppLocalizations l10n, DailyProgress progress) {
  if (progress.reached) {
    return l10n.dailyGoalReached;
  }
  return switch (progress.unit) {
    DailyProgressUnits.cards => l10n.dailyGoalRemainingCards(
      progress.remaining,
    ),
    DailyProgressUnits.minutes => l10n.dailyGoalRemainingMinutes(
      progress.remaining,
    ),
    _ => '${progress.remaining}',
  };
}

/// 目标选择里的一个选项:「2 张」。
String dailyTargetChoiceText(AppLocalizations l10n, String unit, int value) {
  return switch (unit) {
    DailyProgressUnits.cards => l10n.dailyGoalChoiceCards(value),
    DailyProgressUnits.minutes => l10n.dailyGoalChoiceMinutes(value),
    _ => '$value',
  };
}
