// Firestore 文档: users/{uid}/card_stats/{templateId}(每张卡做过几次,只有服务端写)。

/// 用户和一张卡的关系:做过几次、第一次与最近一次、一起做过几次。
class CardStat {
  const CardStat({
    required this.templateId,
    this.total = 0,
    this.counted = 0,
    this.together = 0,
    this.firstAt,
    this.lastAt,
  });

  final String templateId;

  /// 完成的次数,全部。
  final int total;

  /// 计入奖励的次数(每天前 N 张):熟练度按它算。
  final int counted;

  /// 和朋友一起做的次数。
  final int together;
  final DateTime? firstAt;
  final DateTime? lastAt;

  /// 文档不存在 → null;字段缺失或类型不对按 0 / 空处理。永不抛出。
  static CardStat? fromMap(String templateId, Map<String, dynamic>? source) {
    if (source == null) {
      return null;
    }
    return CardStat(
      templateId: templateId,
      total: _count(source['total']),
      counted: _count(source['counted']),
      together: _count(source['together']),
      firstAt: _time(source['firstAt']),
      lastAt: _time(source['lastAt']),
    );
  }

  static int _count(Object? value) =>
      value is num && value >= 0 ? value.toInt() : 0;

  static DateTime? _time(Object? value) {
    if (value is DateTime) {
      return value;
    }
    if (value == null || value is String || value is num || value is bool) {
      return null;
    }
    try {
      final date = (value as dynamic).toDate();
      return date is DateTime ? date : null;
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is CardStat &&
      other.templateId == templateId &&
      other.total == total &&
      other.counted == counted &&
      other.together == together &&
      other.firstAt == firstAt &&
      other.lastAt == lastAt;

  @override
  int get hashCode =>
      Object.hash(templateId, total, counted, together, firstAt, lastAt);
}
