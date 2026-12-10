/// 小人现在的样子里「属于这个人」的部分(change add-character-growth):
/// 身体颜色、成长阶段、星、胸前徽记。自己的由资料与个人运动汇总算出,
/// 朋友的随在线状态同步过来(`data.avatar`)。全部可缺:旧版本不发 = 默认形象。
class AvatarLook {
  const AvatarLook({
    this.bodyColor,
    this.stage = 1,
    this.stars = 0,
    this.badge,
  });

  /// 默认形象:白色、第 1 阶段、没有星和徽记。
  static const none = AvatarLook();

  /// 身体颜色的键(见 `CoFitAvatarColors`);null 或不认识的键 = 默认白。
  final String? bodyColor;

  /// 成长阶段,从 1 起。
  final int stage;

  /// 到顶之后攒的星数。
  final int stars;

  /// 胸前徽记:最常做的运动类型(运动记录里的类型原文);没有为 null。
  final String? badge;

  AvatarLook copyWith({
    String? bodyColor,
    int? stage,
    int? stars,
    String? badge,
  }) {
    return AvatarLook(
      bodyColor: bodyColor ?? this.bodyColor,
      stage: stage ?? this.stage,
      stars: stars ?? this.stars,
      badge: badge ?? this.badge,
    );
  }

  /// 发给房间里的人的写法;默认值不写(省流量,也让旧形象保持空 map)。
  Map<String, dynamic> toMap() => {
    if (bodyColor != null && bodyColor!.isNotEmpty) 'bodyColor': bodyColor,
    if (stage > 1) 'stage': stage,
    if (stars > 0) 'stars': stars,
    if (badge != null && badge!.isNotEmpty) 'badge': badge,
  };

  /// 不是 map、字段缺失或类型不对 → 那一项用默认值。永不抛出。
  /// 数字做了上限:别人发来的数再离谱也不会把界面画坏。
  static AvatarLook fromMap(Object? source) {
    if (source is! Map) {
      return none;
    }
    return AvatarLook(
      bodyColor: _text(source['bodyColor']),
      stage: _int(source['stage'], min: 1, max: maxStage, fallback: 1),
      stars: _int(source['stars'], min: 0, max: maxStars, fallback: 0),
      badge: _text(source['badge']),
    );
  }

  /// 接受的阶段 / 星数上限(只为防坏数据,不是产品规则)。
  static const maxStage = 99;
  static const maxStars = 9999;

  static String? _text(Object? value) {
    final text = value is String ? value.trim() : null;
    return text == null || text.isEmpty || text.length > 32 ? null : text;
  }

  static int _int(
    Object? value, {
    required int min,
    required int max,
    required int fallback,
  }) {
    if (value is! num) {
      return fallback;
    }
    final n = value.toInt();
    return n < min ? min : (n > max ? max : n);
  }

  @override
  bool operator ==(Object other) =>
      other is AvatarLook &&
      other.bodyColor == bodyColor &&
      other.stage == stage &&
      other.stars == stars &&
      other.badge == badge;

  @override
  int get hashCode => Object.hash(bodyColor, stage, stars, badge);

  @override
  String toString() =>
      'AvatarLook(bodyColor: $bodyColor, stage: $stage, stars: $stars, '
      'badge: $badge)';
}
