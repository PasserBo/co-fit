import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/core/widget/cofit_confirm_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app({Locale? system, bool delegates = true}) {
  return MaterialApp(
    theme: CoFitTheme.dark,
    localizationsDelegates: delegates
        ? AppLocalizations.localizationsDelegates
        : null,
    supportedLocales: delegates ? AppLocale.supported : const [Locale('en')],
    localeListResolutionCallback: delegates
        ? (_, _) => AppLocale.resolve(system == null ? null : [system])
        : null,
    home: const Scaffold(
      body: CoFitConfirmSheet(title: 't', message: 'm', confirmLabel: 'ok'),
    ),
  );
}

void main() {
  testWidgets('界面文案跟随系统语言', (tester) async {
    final expected = <Locale, String>{
      const Locale('en', 'US'): 'Cancel',
      const Locale('ja', 'JP'): 'キャンセル',
      const Locale('zh', 'CN'): '取消',
      const Locale('ko', 'KR'): 'Cancel',
    };
    for (final entry in expected.entries) {
      await tester.pumpWidget(_app(system: entry.key));
      await tester.pumpAndSettle();
      expect(find.text(entry.value), findsOneWidget, reason: '${entry.key}');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('繁体中文用自己的文案表', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocale.supported,
        locale: AppLocale.zhHant,
        home: Builder(builder: (context) => Text(context.l10n.commonSave)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('儲存'), findsOneWidget);
  });

  testWidgets('没有挂多语言代理的树(组件测试 / 预览工具)显示简体中文,不崩', (tester) async {
    await tester.pumpWidget(_app(delegates: false));
    await tester.pumpAndSettle();
    expect(find.text('取消'), findsOneWidget);
  });
}
