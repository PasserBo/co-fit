import '../../../core/l10n/l10n.dart';
import '../domain/entity/action_session_record.dart';
import '../domain/entity/card_amount.dart';
import '../domain/entity/card_intensity.dart';

/// 卡上「做多少」与强度的显示文字(change add-i18n):数据里只有键 / 数值 / 存着的
/// 字符串,给人看的写法在这里按界面语言取。

/// 各段之间的分隔(「中等 · 15 个 · 5 kg」)。
const _separator = ' · ';

/// 卡面上的时长:不满一分钟、或不是整分钟的两分钟以内(90 秒)按秒写,
/// 其余按分钟写。运动零食的卡多是 30–90 秒,不能都四舍五入成「1 分钟」。
String cardDurationText(AppLocalizations l10n, int durationSec) {
  const minute = Duration.secondsPerMinute;
  final wholeMinutes = durationSec % minute == 0;
  if (durationSec < minute || (!wholeMinutes && durationSec < 2 * minute)) {
    return l10n.actionDurationSeconds(durationSec);
  }
  return l10n.commonDurationMinutes((durationSec / minute).round());
}

/// 数值:整数不带小数点(15、2.5)。
String _numberText(num value) => value == value.roundToDouble()
    ? value.round().toString()
    : value.toString();

/// 量的种类叫什么(次数 / 重量 / 距离)。不认识的种类返回它的 key。
String cardAmountKindName(AppLocalizations l10n, String kindKey) {
  final kind = CardAmountKind.byKey(kindKey);
  if (kind == CardAmountKind.reps) {
    return l10n.actionAmountKindReps;
  }
  if (kind == CardAmountKind.weight) {
    return l10n.actionAmountKindWeight;
  }
  if (kind == CardAmountKind.distance) {
    return l10n.actionAmountKindDistance;
  }
  return kindKey;
}

/// 输入某种量时输入框上的字(带单位:「重量(kg)」)。
String cardAmountInputLabel(AppLocalizations l10n, CardAmountKind kind) {
  if (kind == CardAmountKind.reps) {
    return l10n.actionCardFormAmountInputReps;
  }
  if (kind == CardAmountKind.weight) {
    return l10n.actionCardFormAmountInputWeight;
  }
  if (kind == CardAmountKind.distance) {
    return l10n.actionCardFormAmountInputDistance;
  }
  return l10n.actionCardFormAmountInputOther(kind.key, kind.storedUnit);
}

/// 一项量:「15 个」/「15 reps」/「5 kg」/「200 m」。
///
/// 认得出种类、存的单位也是这个种类写进数据的那个单位 → 按界面语言写;
/// 否则(以后新增的种类、存了别的单位)显示存的原文,不替用户换单位。
String cardAmountText(AppLocalizations l10n, CardAmount amount) {
  final number = _numberText(amount.value);
  final kind = CardAmountKind.byKey(amount.kind);
  if (kind != null && amount.unit == kind.storedUnit) {
    if (kind == CardAmountKind.reps) {
      return l10n.actionAmountReps(amount.value, number);
    }
    if (kind == CardAmountKind.weight) {
      return l10n.actionAmountWeight(number);
    }
    if (kind == CardAmountKind.distance) {
      return l10n.actionAmountDistance(number);
    }
  }
  return amount.unit.isEmpty ? number : '$number ${amount.unit}';
}

/// 几项量连在一起:「15 个 · 5 kg」;没有返回空串。
String cardAmountsText(AppLocalizations l10n, List<CardAmount> amounts) =>
    amounts.map((amount) => cardAmountText(l10n, amount)).join(_separator);

/// 存着的强度标签怎么显示:认得出的三档按界面语言,其他的显示原文。
String cardIntensityName(AppLocalizations l10n, String stored) {
  return switch (stored) {
    CardIntensity.easy => l10n.intensityEasy,
    CardIntensity.moderate => l10n.intensityModerate,
    CardIntensity.challenging => l10n.intensityChallenging,
    _ => stored,
  };
}

/// 一条运动记录当时的强度与量:「中等 · 15 个 · 5 kg」;都没有返回空串。
String sessionPrescriptionText(
  AppLocalizations l10n,
  ActionSessionRecord record,
) {
  final intensity = record.intensityLabel;
  return [
    if (intensity != null && intensity.isNotEmpty)
      cardIntensityName(l10n, intensity),
    for (final amount in record.amounts) cardAmountText(l10n, amount),
  ].join(_separator);
}
