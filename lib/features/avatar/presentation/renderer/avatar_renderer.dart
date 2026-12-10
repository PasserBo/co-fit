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
  });

  final Color body;
  final Color aura;
  final double auraOpacity;
  final Color? headRing;
  final Color? ink;
  final Color? prop;

  @override
  bool operator ==(Object other) =>
      other is AvatarAppearance &&
      other.body == body &&
      other.aura == aura &&
      other.auraOpacity == auraOpacity &&
      other.headRing == headRing &&
      other.ink == ink &&
      other.prop == prop;

  @override
  int get hashCode => Object.hash(body, aura, auraOpacity, headRing, ink, prop);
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
