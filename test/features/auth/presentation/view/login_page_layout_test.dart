import 'package:cofit/core/flags/feature_flags.dart';
import 'package:cofit/core/flags/feature_flags_provider.dart';
import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/auth/presentation/view/login_page_view.dart';
import 'package:cofit/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 登录页在小屏 / 大屏 + 系统字体 1.3 倍下不溢出;点输入框以外收起键盘。
/// 1.0.0 (9) 真机反馈:日文下「注册 / 忘记密码」那一行右侧溢出 111px。

const _small = Size(320, 568);
const _standard = Size(390, 844);
const _large = Size(430, 932);
const _textScale = 1.3;

Future<void> _loadAppFont() async {
  final loader = FontLoader('SpaceGrotesk');
  for (final weight in ['Regular', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/SpaceGrotesk-$weight.ttf'));
  }
  await loader.load();
}

Future<AppLocalizations> _pump(
  WidgetTester tester, {
  required Size size,
  required Locale locale,
  double textScale = _textScale,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        featureFlagsProvider.overrideWith((ref) async => FeatureFlags.defaults),
      ],
      child: MaterialApp(
        theme: CoFitTheme.dark,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const LoginPageView(),
      ),
    ),
  );
  await tester.pump();
  return lookupAppLocalizations(locale);
}

/// 展开邮箱表单(它在页面下方,小屏上要先滚到)。
Future<void> _openEmailForm(WidgetTester tester, AppLocalizations l10n) async {
  final useEmail = find.text(l10n.authUseEmail);
  await tester.ensureVisible(useEmail);
  await tester.pump();
  await tester.tap(useEmail);
  await tester.pump();
}

bool _emailFieldFocused(WidgetTester tester) => tester
    .widget<EditableText>(find.byType(EditableText).first)
    .focusNode
    .hasFocus;

void main() {
  setUpAll(_loadAppFont);

  for (final locale in const [Locale('ja'), Locale('en'), Locale('zh')]) {
    for (final size in const [_small, _standard, _large]) {
      final label =
          '${locale.languageCode} ${size.width.toInt()}×${size.height.toInt()}';

      testWidgets('$label 登录 / 注册两种状态都不溢出', (tester) async {
        final l10n = await _pump(tester, size: size, locale: locale);
        expect(tester.takeException(), isNull);

        await _openEmailForm(tester, l10n);
        expect(tester.takeException(), isNull);
        expect(find.text(l10n.authForgotPassword), findsOneWidget);
        expect(find.text(l10n.authSwitchToRegister), findsOneWidget);

        await tester.ensureVisible(find.text(l10n.authSwitchToRegister));
        await tester.pump();
        await tester.tap(find.text(l10n.authSwitchToRegister));
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text(l10n.authSwitchToSignIn), findsOneWidget);
      });
    }
  }

  testWidgets('日文、标准屏、正常字号(真机反馈的那种情况)不溢出', (tester) async {
    final l10n = await _pump(
      tester,
      size: _standard,
      locale: const Locale('ja'),
      textScale: 1,
    );
    await _openEmailForm(tester, l10n);
    expect(tester.takeException(), isNull);
  });

  testWidgets('点输入框以外的地方收起键盘', (tester) async {
    final l10n = await _pump(
      tester,
      size: _standard,
      locale: const Locale('ja'),
      textScale: 1,
    );
    await _openEmailForm(tester, l10n);

    await tester.tap(find.byType(TextFormField).first);
    await tester.pump();
    expect(_emailFieldFocused(tester), isTrue);

    await tester.tap(find.text('CoFit'));
    await tester.pump();
    expect(_emailFieldFocused(tester), isFalse);
  });

  testWidgets('邮箱框按「下一项」跳到密码框', (tester) async {
    final l10n = await _pump(
      tester,
      size: _standard,
      locale: const Locale('ja'),
      textScale: 1,
    );
    await _openEmailForm(tester, l10n);
    await tester.tap(find.byType(TextFormField).first);
    await tester.pump();

    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    final password = tester.widget<EditableText>(
      find.byType(EditableText).at(1),
    );
    expect(password.focusNode.hasFocus, isTrue);
  });
}
