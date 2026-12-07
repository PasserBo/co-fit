import 'package:cofit/core/flags/feature_flags.dart';
import 'package:cofit/core/flags/feature_flags_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults keep Google login off', () {
    expect(FeatureFlags.defaults.authGoogleEnabled, isFalse);
    expect(
      FeatureFlags.defaultsMap()[FeatureFlags.keyAuthGoogleEnabled],
      false,
    );
  });

  test('fromReader maps remote keys', () {
    final flags = FeatureFlags.fromReader(
      (key) => key == FeatureFlags.keyAuthGoogleEnabled,
    );
    expect(flags.authGoogleEnabled, isTrue);
  });

  test('home sheet layout: 默认空串;有字符串读取器时取远程值', () {
    expect(FeatureFlags.defaults.homeSheetLayout, '');
    expect(FeatureFlags.defaultsMap()[FeatureFlags.keyHomeSheetLayout], '');
    expect(FeatureFlags.fromReader((_) => false).homeSheetLayout, '');
    final flags = FeatureFlags.fromReader(
      (_) => false,
      readString: (key) =>
          key == FeatureFlags.keyHomeSheetLayout ? '{"modules":[]}' : '',
    );
    expect(flags.homeSheetLayout, '{"modules":[]}');
  });

  test('版本线与公告(add-launch-safety-net):默认空串 = 不限制、无公告;按键读远程值', () {
    expect(FeatureFlags.defaults.minSupportedBuild, '');
    expect(FeatureFlags.defaults.recommendedBuild, '');
    expect(FeatureFlags.defaults.appNotice, '');
    final map = FeatureFlags.defaultsMap();
    expect(map[FeatureFlags.keyMinSupportedBuild], '');
    expect(map[FeatureFlags.keyRecommendedBuild], '');
    expect(map[FeatureFlags.keyAppNotice], '');
    expect(FeatureFlags.keyMinSupportedBuild, 'min_supported_build');
    expect(FeatureFlags.keyRecommendedBuild, 'recommended_build');
    expect(FeatureFlags.keyAppNotice, 'app_notice');

    const remote = {
      FeatureFlags.keyMinSupportedBuild: '12',
      FeatureFlags.keyRecommendedBuild: '14',
      FeatureFlags.keyAppNotice: '{"id":"a"}',
    };
    final flags = FeatureFlags.fromReader(
      (_) => false,
      readString: (key) => remote[key] ?? '',
    );
    expect(flags.minSupportedBuild, '12');
    expect(flags.recommendedBuild, '14');
    expect(flags.appNotice, '{"id":"a"}');
  });

  test('邀请链接域名(add-invite-landing):默认空串;按键读远程值', () {
    expect(FeatureFlags.defaults.inviteLinkHost, '');
    expect(FeatureFlags.defaultsMap()[FeatureFlags.keyInviteLinkHost], '');
    expect(FeatureFlags.keyInviteLinkHost, 'invite_link_host');
    final flags = FeatureFlags.fromReader(
      (_) => false,
      readString: (key) =>
          key == FeatureFlags.keyInviteLinkHost ? 'cofit.example' : '',
    );
    expect(flags.inviteLinkHost, 'cofit.example');
    expect(flags, isNot(FeatureFlags.defaults));
  });

  test('值相等:内容一样的两份设置相等', () {
    expect(
      const FeatureFlags(minSupportedBuild: '3'),
      const FeatureFlags(minSupportedBuild: '3'),
    );
    expect(
      const FeatureFlags(minSupportedBuild: '3'),
      isNot(const FeatureFlags(minSupportedBuild: '4')),
    );
  });

  test('in-memory repository returns what it was given', () async {
    final repo = InMemoryFeatureFlagsRepository(
      const FeatureFlags(authGoogleEnabled: true),
    );
    expect((await repo.load()).authGoogleEnabled, isTrue);
  });
}
