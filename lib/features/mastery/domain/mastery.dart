import 'dart:convert';

/// 卡牌熟练度档位的内容配置(change add-card-mastery):到每一档需要完成多少次。
/// 第 0 档(「新」)不需要次数;`thresholds[i]` 是到第 i+1 档的次数,必须严格递增。
/// 可远程调整(参数 `mastery_tiers`);读不到或不合法时整份用 [defaults]。
class MasteryConfig {
  const MasteryConfig({this.thresholds = const [3, 10, 25, 60]});

  static const defaults = MasteryConfig();

  final List<int> thresholds;

  /// 一共几档(含第 0 档)。
  int get tierCount => thresholds.length + 1;

  /// 空串、非法 JSON、不是对象、门槛为空 / 不是从正数开始严格递增 → 默认值。永不抛出。
  static MasteryConfig parse(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return defaults;
    }
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return defaults;
    }
    final list = decoded is Map ? decoded['thresholds'] : null;
    if (list is! List || list.isEmpty) {
      return defaults;
    }
    final thresholds = <int>[];
    for (final value in list) {
      if (value is! int ||
          value <= (thresholds.isEmpty ? 0 : thresholds.last)) {
        return defaults;
      }
      thresholds.add(value);
    }
    return MasteryConfig(thresholds: List.unmodifiable(thresholds));
  }

  @override
  bool operator ==(Object other) =>
      other is MasteryConfig &&
      other.thresholds.length == thresholds.length &&
      Iterable<int>.generate(
        thresholds.length,
      ).every((i) => other.thresholds[i] == thresholds[i]);

  @override
  int get hashCode => Object.hashAll(thresholds);
}

/// 一张卡现在的熟练度(纯函数的结果)。
class MasteryStatus {
  const MasteryStatus({
    required this.count,
    required this.tier,
    required this.tierCount,
    required this.tierStart,
    required this.nextAt,
  });

  /// 计入的完成次数。
  final int count;

  /// 第几档,从 0 起(0 = 新)。
  final int tier;

  /// 一共几档。
  final int tierCount;

  /// 这一档从多少次开始。
  final int tierStart;

  /// 到下一档需要的次数;已经是最高档为 null。
  final int? nextAt;

  bool get isTopTier => nextAt == null;

  /// 到下一档还差几次;最高档为 0。
  int get toGo => nextAt == null ? 0 : nextAt! - count;

  /// 这一档里走了多少(0–1);最高档为 1。
  double get fraction {
    final next = nextAt;
    if (next == null) {
      return 1;
    }
    final span = next - tierStart;
    return span <= 0 ? 0 : ((count - tierStart) / span).clamp(0.0, 1.0);
  }

  @override
  bool operator ==(Object other) =>
      other is MasteryStatus &&
      other.count == count &&
      other.tier == tier &&
      other.tierCount == tierCount &&
      other.tierStart == tierStart &&
      other.nextAt == nextAt;

  @override
  int get hashCode => Object.hash(count, tier, tierCount, tierStart, nextAt);

  @override
  String toString() =>
      'MasteryStatus(count: $count, tier: $tier/$tierCount, next: $nextAt)';
}

/// 完成次数 → 档位与到下一档的进度(spec card-mastery: 按次数分档)。
MasteryStatus masteryOf(int count, MasteryConfig config) {
  final safe = count < 0 ? 0 : count;
  var tier = 0;
  for (var i = 0; i < config.thresholds.length; i++) {
    if (safe >= config.thresholds[i]) {
      tier = i + 1;
    }
  }
  return MasteryStatus(
    count: safe,
    tier: tier,
    tierCount: config.tierCount,
    tierStart: tier == 0 ? 0 : config.thresholds[tier - 1],
    nextAt: tier < config.thresholds.length ? config.thresholds[tier] : null,
  );
}

/// 牌库卡片下方画几个进度点。
const masteryDotCount = 3;

/// [status] 该点亮几个进度点(0–[masteryDotCount]);最高档全亮。
int masteryLitDots(MasteryStatus status) {
  if (status.isTopTier) {
    return masteryDotCount;
  }
  // 加一个很小的数:2/3 × 3 这类结果不会因为浮点误差少算一个。
  return (status.fraction * masteryDotCount + 1e-9).floor();
}
