import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n.dart';

/// 没有 `BuildContext` 的地方(provider 接线、首次播种默认内容)取文案用。
///
/// 语言取的是**读取那一刻**的系统语言,之后不会跟着变——只用于一次性的事
/// (例如给新用户播种默认牌组的名字)。界面上的文字一律用 `context.l10n`。
final appLocalizationsProvider = Provider<AppLocalizations>((ref) {
  return lookupAppLocalizations(
    AppLocale.resolve(PlatformDispatcher.instance.locales),
  );
});

/// 没有 `BuildContext` 的地方取「数据里用的语言键」(`en` / `ja` / `zh-Hans` / `zh-Hant`,
/// 见 [AppLocale.tag])——例如读官方卡时选哪种语言的名字。
///
/// 和 [appLocalizationsProvider] 一样,取的是**读取那一刻**的系统语言。
final appLanguageTagProvider = Provider<String>((ref) {
  return AppLocale.currentTag();
});
