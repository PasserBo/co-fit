/// 加油的一个表情:数据里存 [key],界面画 [glyph]。
class CheerEmoji {
  const CheerEmoji(this.key, this.glyph);

  final String key;
  final String glyph;
}

/// 加油可选的表情(是内容:换一批、调顺序改这里)。键只加不改;
/// 数据里不认识的键(新版本加的)显示成第一个。
abstract final class CheerEmojis {
  static const clap = 'clap';
  static const fire = 'fire';
  static const muscle = 'muscle';
  static const heart = 'heart';
  static const star = 'star';

  /// 面板里排的就是这几个,按这个顺序。
  static const all = [
    CheerEmoji(clap, '👏'),
    CheerEmoji(fire, '🔥'),
    CheerEmoji(muscle, '💪'),
    CheerEmoji(heart, '❤️'),
    CheerEmoji(star, '🌟'),
  ];

  static CheerEmoji of(String? key) {
    for (final emoji in all) {
      if (emoji.key == key) {
        return emoji;
      }
    }
    return all.first;
  }
}
