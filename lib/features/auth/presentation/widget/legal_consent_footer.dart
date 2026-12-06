import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/legal/legal_links.dart';
import '../../../../core/theme/cofit_colors.dart';

/// 文案 `authLegalConsent` 里包住《用户协议》/《隐私政策》链接文字的标记名。
const legalConsentTermsTag = 'terms';
const legalConsentPrivacyTag = 'privacy';

final _legalConsentTag = RegExp(r'<(\w+)>(.*?)</\1>');

/// 把整句同意文案切成片段:`<terms>…</terms>` / `<privacy>…</privacy>` 里的字是
/// 链接([tag] 非空),其余是普通文字。
///
/// 整句放在一条文案里、链接用标记圈出来,而不是「前半句 + 链接 + 连词 + 链接」
/// 拼接:各语言语序不同(日文的「同意」在句末),译者要能自己安排链接的位置。
List<({String text, String? tag})> parseLegalConsent(String message) {
  final segments = <({String text, String? tag})>[];
  var cursor = 0;
  for (final match in _legalConsentTag.allMatches(message)) {
    if (match.start > cursor) {
      segments.add((text: message.substring(cursor, match.start), tag: null));
    }
    segments.add((text: match.group(2)!, tag: match.group(1)));
    cursor = match.end;
  }
  if (cursor < message.length) {
    segments.add((text: message.substring(cursor), tag: null));
  }
  return segments;
}

/// 登录页底部「登录即表示同意」文案,两处可点链接外开浏览器。纯展示。
/// Stateful 只为持有并 dispose TapGestureRecognizer。
class LegalConsentFooter extends StatefulWidget {
  const LegalConsentFooter({super.key, this.onOpen});

  /// 测试注入;默认 [LegalLinks.open]。
  final Future<bool> Function(Uri uri)? onOpen;

  @override
  State<LegalConsentFooter> createState() => _LegalConsentFooterState();
}

class _LegalConsentFooterState extends State<LegalConsentFooter> {
  late final _termsTap = TapGestureRecognizer()
    ..onTap = () => (widget.onOpen ?? LegalLinks.open)(
      LegalLinks.termsOfServiceFor(_languageTag),
    );
  late final _privacyTap = TapGestureRecognizer()
    ..onTap = () => (widget.onOpen ?? LegalLinks.open)(
      LegalLinks.privacyPolicyFor(_languageTag),
    );

  /// 按界面语言打开对应语言的文档(change add-i18n,T15)。
  String get _languageTag => AppLocale.tag(Localizations.localeOf(context));

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final base = Theme.of(
      context,
    ).textTheme.labelSmall?.copyWith(color: colors.textDisabled);
    final link = base?.copyWith(
      color: colors.textSecondary,
      decoration: TextDecoration.underline,
      decorationColor: colors.textSecondary,
    );

    return Text.rich(
      TextSpan(
        style: base,
        children: [
          for (final segment in parseLegalConsent(
            context.l10n.authLegalConsent,
          ))
            switch (segment.tag) {
              legalConsentTermsTag => TextSpan(
                text: segment.text,
                style: link,
                recognizer: _termsTap,
              ),
              legalConsentPrivacyTag => TextSpan(
                text: segment.text,
                style: link,
                recognizer: _privacyTap,
              ),
              _ => TextSpan(text: segment.text),
            },
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
