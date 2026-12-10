import 'dart:convert';

/// 成长阶段的内容配置(design.md §2):每个阶段从多少成长点开始、到顶之后每多少点一颗星。
/// 可远程调整(参数 `growth_stages`);读不到或不合法时整份用 [defaults]。
class GrowthConfig {
  const GrowthConfig({
    this.thresholds = const [0, 4, 30, 120, 360],
    this.starEvery = 150,
  });

  static const defaults = GrowthConfig();

  /// 第 i 个阶段(从 0 数)的起点成长点;第一个必须是 0,严格递增。
  final List<int> thresholds;

  /// 到了最后一个阶段之后,每攒这么多点得一颗星。
  final int starEvery;

  int get stageCount => thresholds.length;

  /// 空串、非法 JSON、不是对象、门槛不合法(为空 / 不从 0 开始 / 不是严格递增)
  /// → 整份默认值;只有 `starEvery` 不合法 → 只有它用默认值。永不抛出。
  static GrowthConfig parse(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return defaults;
    }
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return defaults;
    }
    if (decoded is! Map) {
      return defaults;
    }
    final rawThresholds = decoded['thresholds'];
    if (rawThresholds is! List || rawThresholds.isEmpty) {
      return defaults;
    }
    final thresholds = <int>[];
    for (final value in rawThresholds) {
      if (value is! int ||
          (thresholds.isEmpty ? value != 0 : value <= thresholds.last)) {
        return defaults;
      }
      thresholds.add(value);
    }
    final star = decoded['starEvery'];
    return GrowthConfig(
      thresholds: List.unmodifiable(thresholds),
      starEvery: star is int && star >= 1 ? star : defaults.starEvery,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GrowthConfig &&
      other.starEvery == starEvery &&
      other.thresholds.length == thresholds.length &&
      Iterable<int>.generate(
        thresholds.length,
      ).every((i) => other.thresholds[i] == thresholds[i]);

  @override
  int get hashCode => Object.hash(starEvery, Object.hashAll(thresholds));
}

/// 成长到了哪里(纯函数的结果)。
class GrowthProgress {
  const GrowthProgress({
    required this.points,
    required this.stage,
    required this.stageCount,
    required this.stars,
    required this.segmentStart,
    required this.segmentEnd,
  });

  /// 成长点。
  final int points;

  /// 第几阶段,从 1 起。
  final int stage;

  /// 一共几个阶段。
  final int stageCount;

  /// 到顶之后攒的星数。
  final int stars;

  /// 现在这一段(到下一阶段,或到下一颗星)的起点与终点成长点。
  final int segmentStart;
  final int segmentEnd;

  /// 已经在最后一个阶段(之后是攒星)。
  bool get atTopStage => stage >= stageCount;

  /// 到下一阶段(或下一颗星)还差多少点。
  int get toGo => segmentEnd - points;

  /// 这一段走了多少(0–1)。
  double get fraction {
    final span = segmentEnd - segmentStart;
    return span <= 0 ? 0 : ((points - segmentStart) / span).clamp(0.0, 1.0);
  }

  @override
  bool operator ==(Object other) =>
      other is GrowthProgress &&
      other.points == points &&
      other.stage == stage &&
      other.stageCount == stageCount &&
      other.stars == stars &&
      other.segmentStart == segmentStart &&
      other.segmentEnd == segmentEnd;

  @override
  int get hashCode =>
      Object.hash(points, stage, stageCount, stars, segmentStart, segmentEnd);

  @override
  String toString() =>
      'GrowthProgress(points: $points, stage: $stage/$stageCount, '
      'stars: $stars, segment: $segmentStart–$segmentEnd)';
}

/// 成长点 → 阶段、星、到下一步的进度(spec character-growth: 成长阶段)。
GrowthProgress growthProgressOf(int points, GrowthConfig config) {
  final safePoints = points < 0 ? 0 : points;
  final thresholds = config.thresholds;
  var index = 0;
  for (var i = 0; i < thresholds.length; i++) {
    if (safePoints >= thresholds[i]) {
      index = i;
    }
  }
  final last = thresholds.length - 1;
  if (index < last) {
    return GrowthProgress(
      points: safePoints,
      stage: index + 1,
      stageCount: thresholds.length,
      stars: 0,
      segmentStart: thresholds[index],
      segmentEnd: thresholds[index + 1],
    );
  }
  final beyond = safePoints - thresholds[last];
  final stars = beyond ~/ config.starEvery;
  final start = thresholds[last] + stars * config.starEvery;
  return GrowthProgress(
    points: safePoints,
    stage: last + 1,
    stageCount: thresholds.length,
    stars: stars,
    segmentStart: start,
    segmentEnd: start + config.starEvery,
  );
}
