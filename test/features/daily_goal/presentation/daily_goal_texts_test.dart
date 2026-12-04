import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/features/daily_goal/domain/daily_progress_metric.dart';
import 'package:cofit/features/daily_goal/domain/entity/daily_progress.dart';
import 'package:cofit/features/daily_goal/presentation/daily_goal_texts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = lookupAppLocalizations(AppLocale.en);
  final ja = lookupAppLocalizations(AppLocale.ja);
  final zh = lookupAppLocalizations(AppLocale.zhHans);
  final tw = lookupAppLocalizations(AppLocale.zhHant);

  DailyProgress cards(int current, int target) => DailyProgress(
    current: current,
    target: target,
    unit: DailyProgressUnits.cards,
  );
  DailyProgress minutes(int current, int target) => DailyProgress(
    current: current,
    target: target,
    unit: DailyProgressUnits.minutes,
  );

  test('进度的数字:四种语言,张数与分钟', () {
    expect(dailyProgressValueText(zh, cards(1, 2)), '1 / 2 张');
    expect(dailyProgressValueText(tw, cards(1, 2)), '1 / 2 張');
    expect(dailyProgressValueText(en, cards(1, 2)), '1 / 2 cards');
    expect(dailyProgressValueText(ja, cards(1, 2)), '1 / 2 枚');
    expect(dailyProgressValueText(zh, minutes(3, 10)), '3 / 10 分钟');
    expect(dailyProgressValueText(en, minutes(3, 10)), '3 / 10 min');
  });

  test('还差多少:英文区分单复数', () {
    expect(dailyProgressHintText(zh, cards(1, 2)), '还差 1 张');
    expect(dailyProgressHintText(en, cards(1, 2)), '1 more card to go');
    expect(dailyProgressHintText(en, cards(0, 2)), '2 more cards to go');
    expect(dailyProgressHintText(ja, cards(0, 2)), 'あと2枚');
    expect(dailyProgressHintText(en, minutes(9, 10)), '1 more minute to go');
  });

  test('达成后的提示', () {
    expect(dailyProgressHintText(zh, cards(2, 2)), '今日目标已达成');
    expect(dailyProgressHintText(en, cards(3, 2)), "Today's goal reached");
  });

  test('目标选项', () {
    expect(dailyTargetChoiceText(zh, DailyProgressUnits.cards, 2), '2 张');
    expect(dailyTargetChoiceText(en, DailyProgressUnits.cards, 1), '1 card');
    expect(dailyTargetChoiceText(en, DailyProgressUnits.cards, 5), '5 cards');
    expect(dailyTargetChoiceText(ja, DailyProgressUnits.minutes, 5), '5分');
  });

  test('不认识的单位只显示数字,不崩', () {
    const odd = DailyProgress(current: 1, target: 3, unit: 'steps');
    expect(dailyProgressValueText(en, odd), '1 / 3');
    expect(dailyProgressHintText(en, odd), '2');
    expect(dailyTargetChoiceText(en, 'steps', 3), '3');
  });
}
