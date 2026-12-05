import '../../../core/l10n/l10n.dart';
import '../domain/entity/workout_memo_config.dart';

/// 感受档位的显示文字。
///
/// 内置的三档(配置没有改过它们的文字时)按当前语言取文案;远程配置里
/// 写了别的文字或别的档位,就显示配置里的文字(配置可以按语言给,见
/// `WorkoutMemoConfig.parse`)。
String memoFeelLabel(AppLocalizations l10n, MemoFeel feel) {
  final isBuiltIn = WorkoutMemoConfig.defaults.feels.any(
    (f) => f.key == feel.key && f.label == feel.label,
  );
  if (!isBuiltIn) {
    return feel.label;
  }
  return switch (feel.key) {
    'easy' => l10n.memoFeelEasy,
    'ok' => l10n.memoFeelOk,
    'hard' => l10n.memoFeelHard,
    _ => feel.label,
  };
}

/// 档位 key 对应的展示文字(「🙂 刚好」);配置里已经没有的 key 显示 key 本身。
String memoFeelText(
  AppLocalizations l10n,
  WorkoutMemoConfig config,
  String key,
) {
  for (final feel in config.feels) {
    if (feel.key == key) {
      final label = memoFeelLabel(l10n, feel);
      return feel.emoji.isEmpty ? label : '${feel.emoji} $label';
    }
  }
  return key;
}
