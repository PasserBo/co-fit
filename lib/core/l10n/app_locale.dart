import 'dart:ui';

/// App 支持的语言与回退规则(change add-i18n)。
///
/// 界面语言跟随系统语言;不在清单里的语言显示英文。
/// 「是哪种语言」在两处用到,两处都以这里为准:
/// - 界面文案:`MaterialApp.localeListResolutionCallback` → [resolve]
/// - 数据里的语言键(官方卡的多语言名字、设备登记的语言、远程配置里的文案):[tag]
abstract final class AppLocale {
  static const en = Locale('en');
  static const ja = Locale('ja');

  /// 简体中文。文案表文件是 `app_zh.arb`(工具要求带脚本的 `zh_Hant` 有一个 `zh` 兜底)。
  static const zhHans = Locale('zh');
  static const zhHant = Locale.fromSubtags(
    languageCode: 'zh',
    scriptCode: 'Hant',
  );

  /// 系统语言不在清单里时用的语言。
  static const fallback = en;

  /// 顺序即 `MaterialApp.supportedLocales` 的顺序。
  static const supported = <Locale>[en, ja, zhHans, zhHant];

  /// 没有脚本信息的中文按地区判断:这些地区用繁体。
  static const _hantRegions = {'TW', 'HK', 'MO'};

  /// 按用户的语言偏好顺序,取第一种支持的语言;一种都不支持 → [fallback]。
  static Locale resolve(List<Locale>? preferred) {
    for (final locale in preferred ?? const <Locale>[]) {
      final match = _match(locale);
      if (match != null) {
        return match;
      }
    }
    return fallback;
  }

  /// 数据里用的语言键:`en` / `ja` / `zh-Hans` / `zh-Hant`。
  ///
  /// 上线后**只加不改**:服务端按它选推送文案,官方卡数据按它存名字。
  static String tag(Locale locale) {
    final resolved = _match(locale) ?? fallback;
    if (resolved == zhHans) {
      return 'zh-Hans';
    }
    if (resolved == zhHant) {
      return 'zh-Hant';
    }
    return resolved.languageCode;
  }

  /// 设备此刻的语言键(系统语言偏好按 [resolve] 落到支持的语言后的 [tag])。
  /// 没有 `BuildContext` 的地方用:设备登记、读官方卡时选名字。
  static String currentTag() =>
      tag(resolve(PlatformDispatcher.instance.locales));

  static Locale? _match(Locale locale) {
    switch (locale.languageCode) {
      case 'en':
        return en;
      case 'ja':
        return ja;
      case 'zh':
        if (locale.scriptCode == 'Hant') {
          return zhHant;
        }
        if (locale.scriptCode == 'Hans') {
          return zhHans;
        }
        return _hantRegions.contains(locale.countryCode) ? zhHant : zhHans;
    }
    return null;
  }
}
