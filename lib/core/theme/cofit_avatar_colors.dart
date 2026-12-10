import 'package:flutter/painting.dart';

import 'cofit_colors.dart';

/// 小人的身体色(token 组 `avatar.body.*`,change add-character-growth)。
/// 数据里存键,界面按键取色;键只加不改,不认识的键 = 默认白。
/// 不提供 lime 系:lime 是「运动中」的描边色,也是自己小人的描边色。
abstract final class CoFitAvatarColors {
  static const white = 'white';
  static const coral = 'coral';
  static const sun = 'sun';
  static const sky = 'sky';
  static const mint = 'mint';
  static const lilac = 'lilac';

  /// 默认身体色的键。
  static const defaultKey = white;

  static const _colors = <String, Color>{
    white: CoFitPalette.gray50,
    coral: CoFitPalette.coral300,
    sun: CoFitPalette.amber300,
    sky: CoFitPalette.blue300,
    mint: CoFitPalette.mint300,
    lilac: CoFitPalette.lilac300,
  };

  /// 外观面板里排的顺序。
  static const keys = [white, coral, sun, sky, mint, lilac];

  /// [key] 对应的颜色;null 或不认识的键 → 默认白。
  static Color of(String? key) => _colors[key] ?? _colors[defaultKey]!;

  /// 把数据里的键规整成认识的键(不认识 → 默认)。
  static String normalize(String? key) =>
      _colors.containsKey(key) ? key! : defaultKey;
}
