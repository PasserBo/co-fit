// 登录页底部的同意文案:一整句里嵌两个可点的链接,链接位置由各语言的译文
// 用 <terms>…</terms> / <privacy>…</privacy> 标出来。这里把关「每种语言的译文
// 都留着两个标记」以及「点哪段文字开哪份文档」。
import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/core/legal/legal_links.dart';
import 'package:cofit/core/theme/cofit_colors.dart';
import 'package:cofit/features/auth/presentation/widget/legal_consent_footer.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<Uri>> _pump(WidgetTester tester, Locale locale) async {
  final opened = <Uri>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        brightness: Brightness.dark,
      ).copyWith(extensions: [CoFitColors.dark]),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supported,
      locale: locale,
      home: Scaffold(
        body: LegalConsentFooter(
          onOpen: (uri) async {
            opened.add(uri);
            return true;
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return opened;
}

/// 页脚那段文字里所有带点击的片段:文字 → 点击回调。
Map<String, VoidCallback> _links(WidgetTester tester) {
  final links = <String, VoidCallback>{};
  final root = tester
      .widget<RichText>(
        find.descendant(
          of: find.byType(LegalConsentFooter),
          matching: find.byType(RichText),
        ),
      )
      .text;
  root.visitChildren((span) {
    if (span is TextSpan && span.recognizer is TapGestureRecognizer) {
      links[span.text!] = (span.recognizer! as TapGestureRecognizer).onTap!;
    }
    return true;
  });
  return links;
}

void main() {
  test('parseLegalConsent 切出普通文字与带标记的链接', () {
    expect(parseLegalConsent('a <terms>T</terms> b <privacy>P</privacy>.'), [
      (text: 'a ', tag: null),
      (text: 'T', tag: 'terms'),
      (text: ' b ', tag: null),
      (text: 'P', tag: 'privacy'),
      (text: '.', tag: null),
    ]);
    // 链接顺序可以反过来(语序不同的语言)。
    expect(parseLegalConsent('<privacy>P</privacy>と<terms>T</terms>'), [
      (text: 'P', tag: 'privacy'),
      (text: 'と', tag: null),
      (text: 'T', tag: 'terms'),
    ]);
    expect(parseLegalConsent('no links'), [(text: 'no links', tag: null)]);
  });

  test('每种语言的同意文案都正好有两个链接,没有残留的标记', () {
    for (final locale in AppLocale.supported) {
      final message = lookupAppLocalizations(locale).authLegalConsent;
      final segments = parseLegalConsent(message);
      final tags = [
        for (final segment in segments)
          if (segment.tag != null) segment.tag,
      ];
      expect(tags.toSet(), {
        legalConsentTermsTag,
        legalConsentPrivacyTag,
      }, reason: '$locale: $message');
      expect(tags, hasLength(2), reason: '$locale: $message');
      for (final segment in segments) {
        expect(segment.text, isNotEmpty, reason: '$locale: $message');
        expect(segment.text, isNot(contains('<')), reason: '$locale: $message');
        expect(segment.text, isNot(contains('>')), reason: '$locale: $message');
      }
    }
  });

  testWidgets('简体中文:整句与原文一致,两段链接各开各的文档', (tester) async {
    final opened = await _pump(tester, AppLocale.zhHans);

    expect(find.text('登录即表示同意《用户协议》与《隐私政策》'), findsOneWidget);
    final links = _links(tester);
    expect(links.keys, ['《用户协议》', '《隐私政策》']);

    links['《用户协议》']!();
    links['《隐私政策》']!();
    // 简体中文打开中文原文。
    expect(opened, [LegalLinks.termsOfService, LegalLinks.privacyPolicy]);
  });

  testWidgets('日文 / 英文:语序不同,链接仍然对得上', (tester) async {
    final expected = <Locale, ({String sentence, String terms, String privacy})>{
      AppLocale.ja: (
        sentence: 'ログインすると、利用規約とプライバシーポリシーに同意したことになります。',
        terms: '利用規約',
        privacy: 'プライバシーポリシー',
      ),
      AppLocale.en: (
        sentence:
            'By signing in, you agree to the Terms of Use and Privacy Policy.',
        terms: 'Terms of Use',
        privacy: 'Privacy Policy',
      ),
    };
    for (final entry in expected.entries) {
      final opened = await _pump(tester, entry.key);

      expect(
        find.text(entry.value.sentence, findRichText: true),
        findsOneWidget,
        reason: '${entry.key}',
      );
      final links = _links(tester);
      links[entry.value.terms]!();
      links[entry.value.privacy]!();
      // 日文、英文打开各自语言的译本。
      final tag = AppLocale.tag(entry.key);
      expect(opened, [
        LegalLinks.termsOfServiceFor(tag),
        LegalLinks.privacyPolicyFor(tag),
      ], reason: '${entry.key}');
      expect(opened.first.path, endsWith('-$tag/'), reason: '${entry.key}');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
