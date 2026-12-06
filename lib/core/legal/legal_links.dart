import 'package:url_launcher/url_launcher.dart';

/// 法律文档地址(GitHub Pages 托管,源文件在 docs/legal/,由 GitSpec 工作流发布;
/// GitSpec 的 URL 规则:路径的 `/` 与 `_` 变成 `-`,去掉 `.md`,
/// 例如 `docs/legal/privacy-en.md` → `/co-fit/docs-legal-privacy-en`)。
///
/// 中文原文(`privacy.md` / `terms.md`)是正本;英文、日文是译本,文首写明以中文为准。
/// 繁体中文界面打开中文原文(没有繁中译本,change add-i18n T17)。
abstract class LegalLinks {
  static const _base = 'https://passerbo.github.io/co-fit/';

  /// 中文原文。App Store Connect 里填的隐私政策地址也是它。
  static final privacyPolicy = Uri.parse('${_base}docs-legal-privacy/');
  static final termsOfService = Uri.parse('${_base}docs-legal-terms/');

  /// 按界面语言键(`AppLocale.tag`:`en` / `ja` / `zh-Hans` / `zh-Hant`)选隐私政策。
  /// 不认识的语言键用英文版。
  static Uri privacyPolicyFor(String languageTag) =>
      _pick('privacy', languageTag);

  /// 按界面语言键选用户协议,规则同 [privacyPolicyFor]。
  static Uri termsOfServiceFor(String languageTag) =>
      _pick('terms', languageTag);

  static Uri _pick(String doc, String languageTag) {
    final suffix = switch (languageTag) {
      'zh-Hans' || 'zh-Hant' => '',
      'ja' => '-ja',
      _ => '-en',
    };
    return Uri.parse('${_base}docs-legal-$doc$suffix/');
  }

  /// 外开系统浏览器;返回 false 表示无法打开(调用方可 toast)。
  static Future<bool> open(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
