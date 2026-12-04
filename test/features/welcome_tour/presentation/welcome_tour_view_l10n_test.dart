// 演示房间在登录前就出现,所以每种语言都要对:日文、英文下把演示从头走到尾
// (初始 → 第二条引导 → 打开手牌 → 运动中 → 收尾卡),屏幕上不能剩下中文。
import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/core/theme/cofit_colors.dart';
import 'package:cofit/features/room/presentation/widget/activity_hud.dart';
import 'package:cofit/features/welcome_tour/data/in_memory_welcome_tour_seen_repository.dart';
import 'package:cofit/features/welcome_tour/domain/entity/welcome_tour_demo.dart';
import 'package:cofit/features/welcome_tour/presentation/view/welcome_tour_view.dart';
import 'package:cofit/features/welcome_tour/presentation/welcome_tour_demo_content.dart';
import 'package:cofit/features/welcome_tour/presentation/widget/tour_finish_card.dart';
import 'package:cofit/features/welcome_tour/provider/welcome_tour_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 演示房间用到的别的目录的组件里,还没抽进文案表的字。
///
/// `ActivityHud`(`lib/features/room/`)的小标题要等 room 目录抽文案时才会变。
/// 那之后本文件的测试会在「还没抽的字应该还在」那一步失败——把这一条删掉即可。
const _notYetExtracted = {'当前动作'};

final _ideographs = RegExp(r'[㐀-鿿]');
final _ideographRuns = RegExp(r'[㐀-鿿]{2,}');

const _tick = Duration(seconds: 1);

class _FakeClock {
  DateTime current = DateTime(2026, 12, 5, 12);
  DateTime now() => current;
}

/// 在 [locale] 下把演示走一遍,返回每一步屏幕上出现过的全部文字。
Future<Set<String>> _walkThrough(WidgetTester tester, Locale locale) async {
  final clock = _FakeClock();
  final l10n = lookupAppLocalizations(locale);
  final cardName = welcomeTourCards(l10n).first.name;
  final seen = <String>{};

  // 小人有常驻动画,不能 pumpAndSettle;按固定时长推进假钟与帧。
  Future<void> advance(Duration d) async {
    clock.current = clock.current.add(d);
    await tester.pump(d);
  }

  void capture() {
    for (final richText in tester.widgetList<RichText>(find.byType(RichText))) {
      seen.add(richText.text.toPlainText());
    }
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        welcomeTourSeenRepositoryProvider.overrideWithValue(
          InMemoryWelcomeTourSeenRepository(),
        ),
      ],
      child: MaterialApp(
        theme: ThemeData(
          brightness: Brightness.dark,
        ).copyWith(extensions: [CoFitColors.dark]),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocale.supported,
        locale: locale,
        home: WelcomeTourView(now: clock.now),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();

  // 初始:自己 + 示例小人 + 手牌 + 第一条引导
  expect(find.text(l10n.tourHintSelf), findsOneWidget, reason: '$locale');
  capture();

  // 点场景:第二条引导
  await tester.tapAt(const Offset(40, 300));
  await advance(_tick);
  expect(find.text(l10n.tourHintPlay), findsOneWidget, reason: '$locale');
  capture();

  // 点手牌:聚焦(标题 + 上滑提示)
  await tester.tap(find.text(cardName), warnIfMissed: false);
  await advance(_tick);
  expect(find.text(l10n.tourFocusTitle), findsOneWidget, reason: '$locale');
  capture();

  // 打出第一张卡:HUD + 缩短说明 + 第三条引导
  await tester.tap(find.text(cardName), warnIfMissed: false);
  await advance(_tick);
  await tester.drag(
    find.text(cardName),
    const Offset(0, -120),
    warnIfMissed: false,
  );
  await advance(_tick);
  expect(find.byType(ActivityHud), findsOneWidget, reason: '$locale');
  expect(find.text(l10n.tourHintFriends), findsOneWidget, reason: '$locale');
  capture();

  // 倒计时结束:收尾卡
  await advance(
    const Duration(seconds: WelcomeTourDemo.sessionDurationSec + 1),
  );
  expect(find.byType(TourFinishCard), findsOneWidget, reason: '$locale');
  capture();

  // 卸掉页面,结束会话 ticker。
  await tester.pumpWidget(const SizedBox());
  return seen;
}

/// 去掉已知还没抽的字;它们应该确实还在(不在了说明已经抽完,该更新清单)。
Set<String> _withoutKnownGaps(Set<String> seen, Locale locale) {
  for (final gap in _notYetExtracted) {
    expect(
      seen,
      contains(gap),
      reason: '$locale: 「$gap」已经不是写死的中文了,请从 _notYetExtracted 里删掉',
    );
  }
  return seen.difference(_notYetExtracted);
}

void main() {
  testWidgets('英文下演示房间没有中日文字符', (tester) async {
    final seen = _withoutKnownGaps(
      await _walkThrough(tester, AppLocale.en),
      AppLocale.en,
    );

    expect(seen, isNotEmpty);
    expect(seen.where(_ideographs.hasMatch), isEmpty);
    expect(seen.where(RegExp(r'[぀-ヿ]').hasMatch), isEmpty);
  });

  testWidgets('日文下演示房间没有中文', (tester) async {
    final zh = await _walkThrough(tester, AppLocale.zhHans);
    final ja = _withoutKnownGaps(
      await _walkThrough(tester, AppLocale.ja),
      AppLocale.ja,
    );

    // 日文也用汉字,不能按字符判断。判断方式:日文界面上的任何一段文字,
    // 既不能和简体中文界面上带汉字的某段文字一模一样,
    // 也不能含有简体中文界面上出现过的连续汉字(两个字以上)。
    final zhTexts = zh.where(_ideographs.hasMatch).toSet();
    final zhRuns = {
      for (final text in zhTexts)
        for (final match in _ideographRuns.allMatches(text)) match.group(0)!,
    };
    expect(zhTexts, isNotEmpty);
    expect(zhRuns, isNotEmpty);

    expect(ja.intersection(zhTexts), isEmpty);
    expect({
      for (final text in ja)
        for (final run in zhRuns)
          if (text.contains(run)) '$text ← $run',
    }, isEmpty);
    // 确实是日文:有假名。
    expect(ja.where(RegExp(r'[぀-ヿ]').hasMatch), isNotEmpty);
  });
}
