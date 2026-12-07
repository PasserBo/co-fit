import 'package:flutter_test/flutter_test.dart';
import 'package:cofit/core/flags/feature_flags.dart';
import 'package:cofit/core/flags/feature_flags_repository.dart';
import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/action/domain/entity/template_card_session.dart';
import 'package:cofit/features/action/provider/own_action_session_notifier.dart';
import 'package:flutter/material.dart';

/// 可以在测试里改内容的远程设置(模拟开发者在 console 里改了参数)。
class MutableFeatureFlagsRepository implements FeatureFlagsRepository {
  MutableFeatureFlagsRepository(this.flags);

  FeatureFlags flags;
  int loads = 0;

  @override
  Future<FeatureFlags> load() async {
    loads++;
    return flags;
  }
}

/// 自己的运动会话:测试里直接设成「正在运动」或清空。
class FakeOwnActionSession extends OwnActionSessionNotifier {
  FakeOwnActionSession([this._initial]);

  final TemplateCardSession? _initial;

  @override
  TemplateCardSession? build() => _initial;

  void set(TemplateCardSession? session) => state = session;
}

TemplateCardSession runningSession() => TemplateCardSession(
  templateId: 't1',
  sessionId: 's1',
  roomId: 'r1',
  userId: 'u1',
  status: TemplateCardSessionStatus.started,
  startedAt: DateTime(2026, 12, 7, 9),
);

MaterialApp testApp({
  required Widget home,
  TransitionBuilder? builder,
  Locale locale = const Locale('zh'),
}) {
  return MaterialApp(
    theme: CoFitTheme.dark,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocale.supported,
    locale: locale,
    builder: builder,
    home: home,
  );
}

/// 小人待机动画一直在循环,不能 pumpAndSettle。
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
