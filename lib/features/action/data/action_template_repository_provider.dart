import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n_provider.dart';
import 'action_template_repository.dart';
import 'firebase_action_template_repository.dart';

/// 官方卡的名字按界面语言取(语言键见 [appLanguageTagProvider])。
final firebaseActionTemplateRepositoryProvider =
    Provider<FirebaseActionTemplateRepository>((ref) {
      final languageTag = ref.watch(appLanguageTagProvider);
      return FirebaseActionTemplateRepository(languageTag: () => languageTag);
    });

final actionTemplateRepositoryProvider = Provider<ActionTemplateRepository>((
  ref,
) {
  return ref.watch(firebaseActionTemplateRepositoryProvider);
});
