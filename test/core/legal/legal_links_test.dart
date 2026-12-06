import 'package:cofit/core/legal/legal_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('按界面语言选法律文档,中文用原文,不认识的语言用英文', () {
    const base = 'https://passerbo.github.io/co-fit/';
    expect(
      '${LegalLinks.privacyPolicyFor('en')}',
      '${base}docs-legal-privacy-en/',
    );
    expect(
      '${LegalLinks.privacyPolicyFor('ja')}',
      '${base}docs-legal-privacy-ja/',
    );
    expect(LegalLinks.privacyPolicyFor('zh-Hans'), LegalLinks.privacyPolicy);
    expect(LegalLinks.privacyPolicyFor('zh-Hant'), LegalLinks.privacyPolicy);
    expect(
      '${LegalLinks.privacyPolicyFor('ko')}',
      '${base}docs-legal-privacy-en/',
    );
    expect(
      '${LegalLinks.termsOfServiceFor('ja')}',
      '${base}docs-legal-terms-ja/',
    );
    expect(LegalLinks.termsOfServiceFor('zh-Hans'), LegalLinks.termsOfService);
  });
}
