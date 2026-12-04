import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/features/auth/presentation/bootstrap_splash_label.dart';
import 'package:cofit/features/auth/presentation/user_bootstrap_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only ready/failed are settled (gate may open on them)', () {
    for (final phase in UserBootstrapPhase.values) {
      expect(
        phase.isSettled,
        phase == UserBootstrapPhase.ready || phase == UserBootstrapPhase.failed,
        reason: '$phase',
      );
    }
  });

  test('every phase has a splash label in every language', () {
    for (final locale in AppLocale.supported) {
      final l10n = lookupAppLocalizations(locale);
      for (final phase in UserBootstrapPhase.values) {
        expect(
          bootstrapSplashLabel(l10n, phase),
          isNotEmpty,
          reason: '$locale $phase',
        );
      }
    }
    expect(
      bootstrapSplashLabel(
        lookupAppLocalizations(AppLocale.zhHans),
        UserBootstrapPhase.loadingRooms,
      ),
      '正在加载房间…',
    );
  });

  test('initial state keeps the gate closed; copyWith can open it', () {
    final initial = UserBootstrapState.initial();
    expect(initial.isGateOpen, isFalse);
    expect(initial.phase, UserBootstrapPhase.idle);

    final ready = initial.copyWith(
      phase: UserBootstrapPhase.ready,
      isGateOpen: true,
    );
    expect(ready.isGateOpen, isTrue);
    expect(ready.phase.isSettled, isTrue);
  });
}
