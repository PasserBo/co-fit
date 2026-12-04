// DRAFT MODEL: 卡片上「做多少」的一项(change add-card-prescription);
// 保存在卡片 intensityBaseline.amounts 与运动记录的 amounts 里。暂定结构,可调整。
import 'package:freezed_annotation/freezed_annotation.dart';

part 'card_amount.freezed.dart';

/// 量的种类:决定是哪一种量、写进数据时默认用什么单位。这份清单是内容,增减不影响
/// 已有数据(数据里存的是 key + 数值 + 单位,不认识的 key 照样能显示)。
///
/// 这里没有给人看的文字:种类叫什么、单位怎么写按界面语言取,
/// 见 `presentation/card_prescription_text.dart`。
class CardAmountKind {
  const CardAmountKind({required this.key, required this.storedUnit});

  final String key;

  /// 写进卡片 / 运动记录的单位字符串。**不是显示文字**:已有数据里存的就是这些值
  /// (次数存的是「个」),不迁移、不跟语言变。
  final String storedUnit;

  static const reps = CardAmountKind(key: 'reps', storedUnit: '个');
  static const weight = CardAmountKind(key: 'weight', storedUnit: 'kg');
  static const distance = CardAmountKind(key: 'distance', storedUnit: 'm');

  /// 表单里可选的种类,按显示顺序。没有「组数」:一张卡就是一组
  /// (2026-11-25 用户决议),想做几组就打几次。
  static const all = [reps, weight, distance];

  static CardAmountKind? byKey(String key) {
    for (final kind in all) {
      if (kind.key == key) {
        return kind;
      }
    }
    return null;
  }
}

/// 一项量:种类 + 数值 + 单位(如 reps 15 / weight 5 kg / distance 400 m)。
/// 全部可选,一张卡可以有几项。显示成文字见 `cardAmountText`(presentation)。
@freezed
abstract class CardAmount with _$CardAmount {
  const CardAmount._();

  const factory CardAmount({
    required String kind,
    required num value,
    required String unit,
  }) = _CardAmount;

  /// 用某个种类的默认单位。
  factory CardAmount.of(CardAmountKind kind, num value) =>
      CardAmount(kind: kind.key, value: value, unit: kind.storedUnit);

  /// 一张卡最多带几项(服务端规则里也是这个上限)。
  static const maxPerCard = 8;
  static const maxValue = 100000;

  /// 数值是否能用:有限、大于 0、不超过上限。
  /// (`num.tryParse('NaN')` 是 NaN,比较全是 false,必须单独排除,
  /// 否则存进本机快照时 jsonEncode 会抛错。)
  static bool isValidValue(num value) =>
      value.isFinite && value > 0 && value <= maxValue;

  /// 解析用户输入的数值;不合法返回 null。
  static num? tryParseValue(String text) {
    final parsed = num.tryParse(text.trim());
    return parsed != null && isValidValue(parsed) ? parsed : null;
  }

  Map<String, dynamic> toMap() => {'kind': kind, 'value': value, 'unit': unit};

  /// 从保存的列表里读;不合法的项被丢掉,同一种类只留第一项。永不抛出。
  static List<CardAmount> listFrom(Object? source) {
    if (source is! List) {
      return const [];
    }
    final seen = <String>{};
    final result = <CardAmount>[];
    for (final item in source) {
      if (item is! Map) {
        continue;
      }
      final kind = item['kind'];
      final value = item['value'];
      final unit = item['unit'];
      if (kind is! String ||
          kind.isEmpty ||
          value is! num ||
          !isValidValue(value) ||
          !seen.add(kind)) {
        continue;
      }
      result.add(
        CardAmount(
          kind: kind,
          value: value,
          unit: unit is String
              ? unit
              : (CardAmountKind.byKey(kind)?.storedUnit ?? ''),
        ),
      );
      if (result.length == maxPerCard) {
        break;
      }
    }
    return result;
  }

  /// 组装卡片的强度基线:强度标签与量都可选,都没有就是空表。
  static Map<String, dynamic> baseline({
    String? label,
    List<CardAmount> amounts = const [],
  }) => {
    if (label != null && label.isNotEmpty) 'label': label,
    if (amounts.isNotEmpty) 'amounts': [for (final a in amounts) a.toMap()],
  };
}
