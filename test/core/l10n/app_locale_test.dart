import 'dart:ui';

import 'package:cofit/core/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';

Locale _l(String language, {String? script, String? country}) =>
    Locale.fromSubtags(
      languageCode: language,
      scriptCode: script,
      countryCode: country,
    );

void main() {
  group('AppLocale.resolve', () {
    test('支持的语言各自落到自己', () {
      expect(AppLocale.resolve([_l('en', country: 'US')]), AppLocale.en);
      expect(AppLocale.resolve([_l('ja', country: 'JP')]), AppLocale.ja);
      expect(
        AppLocale.resolve([_l('zh', script: 'Hans', country: 'CN')]),
        AppLocale.zhHans,
      );
      expect(
        AppLocale.resolve([_l('zh', script: 'Hant', country: 'TW')]),
        AppLocale.zhHant,
      );
    });

    test('繁体脚本优先于地区:zh-Hant-CN 是繁体,zh-Hans-HK 是简体', () {
      expect(
        AppLocale.resolve([_l('zh', script: 'Hant', country: 'CN')]),
        AppLocale.zhHant,
      );
      expect(
        AppLocale.resolve([_l('zh', script: 'Hans', country: 'HK')]),
        AppLocale.zhHans,
      );
    });

    test('没有脚本信息的中文按地区:台湾 / 香港 / 澳门是繁体,其余是简体', () {
      expect(AppLocale.resolve([_l('zh', country: 'TW')]), AppLocale.zhHant);
      expect(AppLocale.resolve([_l('zh', country: 'HK')]), AppLocale.zhHant);
      expect(AppLocale.resolve([_l('zh', country: 'MO')]), AppLocale.zhHant);
      expect(AppLocale.resolve([_l('zh', country: 'SG')]), AppLocale.zhHans);
      expect(AppLocale.resolve([_l('zh')]), AppLocale.zhHans);
    });

    test('不支持的语言显示英文', () {
      expect(AppLocale.resolve([_l('ko', country: 'KR')]), AppLocale.en);
      expect(AppLocale.resolve([_l('fr')]), AppLocale.en);
    });

    test('按偏好顺序取第一种支持的语言', () {
      expect(AppLocale.resolve([_l('ko'), _l('ja'), _l('en')]), AppLocale.ja);
    });

    test('拿不到系统语言时显示英文', () {
      expect(AppLocale.resolve(null), AppLocale.en);
      expect(AppLocale.resolve(const []), AppLocale.en);
    });
  });

  group('AppLocale.tag', () {
    test('数据里的语言键只有四种', () {
      expect(AppLocale.tag(_l('en', country: 'GB')), 'en');
      expect(AppLocale.tag(_l('ja', country: 'JP')), 'ja');
      expect(AppLocale.tag(_l('zh', script: 'Hans')), 'zh-Hans');
      expect(AppLocale.tag(_l('zh', country: 'TW')), 'zh-Hant');
      expect(AppLocale.tag(_l('ko')), 'en');
    });
  });

  test('支持的语言清单与生成的文案表一致', () {
    expect(
      AppLocalizations.supportedLocales.toSet(),
      AppLocale.supported.toSet(),
    );
    for (final locale in AppLocale.supported) {
      expect(AppLocalizations.delegate.isSupported(locale), isTrue);
    }
  });
}
