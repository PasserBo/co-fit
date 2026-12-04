import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';
import 'app_locale.dart';

export '../../l10n/generated/app_localizations.dart';
export 'app_locale.dart';
export 'l10n_dates.dart';

/// 没有挂多语言代理的树(单个组件的测试、组件预览工具)用的文案:简体中文。
/// 正式 App 的两个 `MaterialApp` 都挂了代理,走不到这里。
final AppLocalizations _withoutDelegate = lookupAppLocalizations(
  AppLocale.zhHans,
);

extension AppLocalizationsContext on BuildContext {
  /// 界面文案的唯一入口:`context.l10n.commonCancel`。
  AppLocalizations get l10n => AppLocalizations.of(this) ?? _withoutDelegate;
}
