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
