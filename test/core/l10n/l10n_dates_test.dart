import 'package:cofit/core/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final time = DateTime(2026, 11, 25, 14, 5);

  test('月日时分按语言的习惯写;没有挂多语言代理也能用', () {
    expect(
      lookupAppLocalizations(AppLocale.zhHans).monthDayTime(time),
      '11月25日 14:05',
    );
    expect(
      lookupAppLocalizations(AppLocale.zhHant).monthDayTime(time),
      '11月25日 14:05',
    );
    expect(
      lookupAppLocalizations(AppLocale.ja).monthDayTime(time),
      '11月25日 14:05',
    );
    expect(
      lookupAppLocalizations(AppLocale.en).monthDayTime(time),
      'Nov 25 14:05',
    );
  });

  test('月日 / 时分', () {
    expect(lookupAppLocalizations(AppLocale.en).monthDay(time), 'Nov 25');
    expect(lookupAppLocalizations(AppLocale.ja).monthDay(time), '11月25日');
    expect(lookupAppLocalizations(AppLocale.en).hourMinute(time), '14:05');
  });
}
