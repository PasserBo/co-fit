/// 自建卡表单里可选的强度档位——**存进卡片的值**,不是显示文字。
///
/// 卡片的 `intensityBaseline.label` 与运动记录的 `intensityLabel` 里存的就是这些
/// 字符串(官方卡数据也是),不迁移、不跟界面语言变;小人的快慢
/// (`AvatarTempo.fromIntensityLabel`)也靠它们判断。
/// 显示时按界面语言换成文案:见 `cardIntensityName`(presentation)。
abstract final class CardIntensity {
  static const easy = '轻松';
  static const moderate = '中等';
  static const challenging = '挑战';

  /// 表单里的顺序。
  static const all = [easy, moderate, challenging];
}
