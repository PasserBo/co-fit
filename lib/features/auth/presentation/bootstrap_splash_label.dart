import '../../../core/l10n/l10n.dart';
import 'user_bootstrap_provider.dart';

/// splash 上的阶段文案(阶段本身只是状态,文字在这里按语言取)。
String bootstrapSplashLabel(AppLocalizations l10n, UserBootstrapPhase phase) {
  return switch (phase) {
    UserBootstrapPhase.idle ||
    UserBootstrapPhase.connecting => l10n.authBootstrapConnecting,
    UserBootstrapPhase.loadingRooms => l10n.authBootstrapLoadingRooms,
    UserBootstrapPhase.loadingCards => l10n.authBootstrapLoadingCards,
    UserBootstrapPhase.restoringSession => l10n.authBootstrapRestoringSession,
    UserBootstrapPhase.ready => l10n.authBootstrapReady,
    UserBootstrapPhase.failed => l10n.authBootstrapFailed,
  };
}
