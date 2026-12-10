import 'dart:async';

import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../l10n/generated/app_localizations.dart';

bool _dateDataReady = false;

/// `DateFormat` 带语言时要先有各语言的日期数据。正式 App 里多语言代理会加载;
/// 没挂代理的树(单个组件的测试)里没有,所以这里兜底加载一次(同步生效)。
void _ensureDateData() {
  if (_dateDataReady) {
    return;
  }
  _dateDataReady = true;
  unawaited(initializeDateFormatting());
}

/// 按当前界面语言的习惯写日期和时间。新的写法加在这里,不要在各处手拼「X月X日」。
extension AppLocalizationsDates on AppLocalizations {
  /// 按 [build] 用当前语言格式化(本地时间)。其他写法都走它。
  String formatDate(DateTime time, DateFormat Function(String locale) build) {
    _ensureDateData();
    return build(localeName).format(time.toLocal());
  }

  /// 月日 + 时分:`11月25日 14:05` / `Nov 25 14:05` / `11月25日 14:05`。
  String monthDayTime(DateTime time) =>
      formatDate(time, (locale) => DateFormat.MMMd(locale).add_Hm());

  /// 月日:`11月25日` / `Nov 25`。
  String monthDay(DateTime time) => formatDate(time, DateFormat.MMMd);

  /// 时分(24 小时制):`14:05`。
  String hourMinute(DateTime time) => formatDate(time, DateFormat.Hm);

  /// 年月(日历的标题):`2026年12月` / `December 2026`。
  String yearMonth(DateTime time) => formatDate(time, DateFormat.yMMMM);

  /// 一周七天的最短写法(日历的表头),从星期 [firstWeekday] 开始
  /// (`DateTime.monday` = 1 … `DateTime.sunday` = 7):`一 二 三 …` / `M T W …`。
  List<String> narrowWeekdays({int firstWeekday = DateTime.monday}) {
    _ensureDateData();
    // intl 的表从星期日开始。
    final names = DateFormat.E(localeName).dateSymbols.STANDALONENARROWWEEKDAYS;
    return [for (var i = 0; i < 7; i++) names[(firstWeekday % 7 + i) % 7]];
  }
}
