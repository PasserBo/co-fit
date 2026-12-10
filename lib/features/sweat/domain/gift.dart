import 'dart:convert';

/// 小礼物的键(数据里存键,画成什么在 presentation)。键只加不改;
/// 数据里不认识的键(新版本加的)按第一个显示。
abstract final class GiftKeys {
  static const water = 'water';
  static const towel = 'towel';
  static const flower = 'flower';
  static const snack = 'snack';

  /// 这个版本画得出来的。
  static const known = [water, towel, flower, snack];
}

/// 小礼物的内容配置(参数 `gift_config`):一件多少汗滴、能送哪几件。
/// 读不到或不合法时用 [defaults]。实际扣多少以服务端为准。
class GiftConfig {
  const GiftConfig({this.price = 30, this.gifts = GiftKeys.known});

  static const defaults = GiftConfig();

  final int price;

  /// 面板里排的就是这几件,按这个顺序;只留这个版本画得出来的。
  final List<String> gifts;

  /// 空串、非法 JSON、不是对象 → 默认值;单个字段不合法 → 只有它用默认值。永不抛出。
  static GiftConfig parse(String? raw) {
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
    final price = decoded['price'];
    final rawGifts = decoded['gifts'];
    final gifts = <String>[
      if (rawGifts is List)
        for (final gift in rawGifts)
          if (gift is String && GiftKeys.known.contains(gift)) gift,
    ];
    return GiftConfig(
      price: price is int && price >= 0 ? price : defaults.price,
      gifts: gifts.isEmpty ? defaults.gifts : List.unmodifiable(gifts),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GiftConfig &&
      other.price == price &&
      other.gifts.length == gifts.length &&
      Iterable<int>.generate(
        gifts.length,
      ).every((i) => other.gifts[i] == gifts[i]);

  @override
  int get hashCode => Object.hash(price, Object.hashAll(gifts));
}

/// 送小礼物没成功的原因(界面按它取文案)。
enum GiftFailure {
  /// 今天已经给这位朋友送过了。
  alreadySent,

  /// 汗滴不够。
  notEnough,

  /// 不在同一个房间了。
  notAllowed,

  /// 网络或服务端的问题。
  unavailable,
}

class GiftException implements Exception {
  const GiftException(this.failure);

  final GiftFailure failure;

  @override
  String toString() => 'GiftException(${failure.name})';
}
