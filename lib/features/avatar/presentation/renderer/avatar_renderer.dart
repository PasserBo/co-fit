import 'package:flutter/widgets.dart';

import '../../domain/entity/avatar_motion.dart';

/// 形体(头顶 → 脚底)占视框高的比例(豆豆:y7→y89 = 82/100,spec §0)。
/// token `sizeFigure*` 定义形体高;调用方用 [avatarViewboxHeight] 换算。
const double avatarFigureFraction = 0.82;

double avatarViewboxHeight(double figureHeight) =>
    figureHeight / avatarFigureFraction;

/// 脚底在视框内的纵向位置比例(豆豆:y89 / 100,spec §0)。
/// 需要按脚底对齐小人的调用方(今日面板的台子)用它换算。
const double avatarFeetFraction = 0.89;

/// 胸前徽记的形状(与卡面的类型花色同一套:菱形 / 三角 / 圆 / 叶形)。
enum AvatarBadgeShape { diamond, triangle, circle, leaf }

/// 成长留在小人身上的记号(change add-character-growth,种子版本,design.md §7):
/// 都画在脚下与胸前,不动头顶、不改体形。
@immutable
class AvatarGrowthMarks {
  const AvatarGrowthMarks({
    this.outerRing = false,
    this.patterned = false,
    this.bold = false,
    this.stars = 0,
    this.badge,
    this.badgeColor,
  });

  static const none = AvatarGrowthMarks();

  /// 最多画几颗星(更多的只在小人页用数字写)。
  static const maxStars = 5;

  /// 光圈外多一道环。
  final bool outerRing;

  /// 外环带纹样(虚线)。
  final bool patterned;

  /// 外环加粗加亮。
  final bool bold;

  /// 环的前沿画几颗星(超过 [maxStars] 只画 [maxStars] 颗)。
  final int stars;

  /// 胸前徽记;null = 没有。颜色 [badgeColor],没给就用墨色。
  final AvatarBadgeShape? badge;
  final Color? badgeColor;

  @override
  bool operator ==(Object other) =>
      other is AvatarGrowthMarks &&
      other.outerRing == outerRing &&
      other.patterned == patterned &&
      other.bold == bold &&
      other.stars == stars &&
      other.badge == badge &&
      other.badgeColor == badgeColor;

  @override
  int get hashCode =>
      Object.hash(outerRing, patterned, bold, stars, badge, badgeColor);
}

/// 小人外观(由主题层解析后注入,渲染实现不读主题):
/// - 自己:body = gray-50 白,headRing = lime@90 常亮(#6b 定稿,豆豆上为蛋体描边);
/// - 好友:body = 状态色 hue,无描边(#6b 定稿;P3 改为自定义身体色);
/// - ink:深色「墨」= 两点眼与四肢分段缝(背景色),null 则不画眼、不留缝;
/// - 远侧肢体 = body @80%(#14a 派生规则)由实现层推导;
/// - prop:场地道具(椅子 / 桌子 / 墙)的颜色,null 则由实现层从 body 推导。
@immutable
class AvatarAppearance {
  const AvatarAppearance({
    required this.body,
    required this.aura,
    required this.auraOpacity,
    this.headRing,
    this.ink,
    this.prop,
    this.growth = AvatarGrowthMarks.none,
  });

  final Color body;
  final Color aura;
  final double auraOpacity;
  final Color? headRing;
  final Color? ink;
  final Color? prop;

  /// 成长的记号(外环、纹样、星、胸前徽记)。
  final AvatarGrowthMarks growth;

  @override
  bool operator ==(Object other) =>
      other is AvatarAppearance &&
      other.body == body &&
      other.aura == aura &&
      other.auraOpacity == auraOpacity &&
      other.headRing == headRing &&
      other.ink == ink &&
      other.prop == prop &&
      other.growth == growth;

  @override
  int get hashCode =>
      Object.hash(body, aura, auraOpacity, headRing, ink, prop, growth);
}

/// 动画实现的模块化边界(用户要求 1):场景层只依赖本接口 +
/// [AvatarMotion]/[AvatarAppearance] 两个值对象。将来把 Flutter 原生实现
/// 换成 Rive/Lottie 时,只需提供新的 AvatarRenderer 实现并替换 provider 绑定。
abstract class AvatarRenderer {
  const AvatarRenderer();

  /// 构建一个持续播放 [motion] 的小人。
  /// - [height]:小人总高(含地面光圈),宽度由实现按形体比例决定;
  /// - [phaseSeed]:0–1 相位偏移(hash(userId) 派生),避免全房间齐步走;
  /// - [onOneShotComplete]:windup/finish 等 ×1 动画播完的回调(驱动编排器);
  /// - [clockSynced]:循环动画的进度按系统时钟对齐,而不是从进入循环那一刻起算。
  ///   两个小人 [phaseSeed] 相同且都对齐时钟 → 严格同拍(跟一张,add-follow-card)。
  Widget build({
    required AvatarMotion motion,
    required AvatarAppearance appearance,
    required double height,
    double phaseSeed = 0,
    bool clockSynced = false,
    VoidCallback? onOneShotComplete,
    Key? key,
  });
}
