import '../../../core/l10n/l10n.dart';
import '../domain/cheer_emoji.dart';

/// 表情读屏时怎么念(按键取当前语言的说法;不认识的键念第一个)。
String cheerEmojiLabel(AppLocalizations l10n, String key) {
  return switch (CheerEmojis.of(key).key) {
    CheerEmojis.fire => l10n.cheerEmojiFire,
    CheerEmojis.muscle => l10n.cheerEmojiMuscle,
    CheerEmojis.heart => l10n.cheerEmojiHeart,
    CheerEmojis.star => l10n.cheerEmojiStar,
    _ => l10n.cheerEmojiClap,
  };
}
