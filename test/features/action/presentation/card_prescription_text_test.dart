import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/features/action/domain/entity/action_session_record.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/domain/entity/card_amount.dart';
import 'package:cofit/features/action/domain/entity/card_intensity.dart';
import 'package:cofit/features/action/presentation/card_prescription_text.dart';
import 'package:cofit/features/action/presentation/widget/action_type_style.dart';
import 'package:flutter_test/flutter_test.dart';

/// 量、强度、类型名的显示文字:数据里只有键与存着的字符串,写法按界面语言取。
void main() {
  final en = lookupAppLocalizations(AppLocale.en);
  final ja = lookupAppLocalizations(AppLocale.ja);
  final zh = lookupAppLocalizations(AppLocale.zhHans);
  final hant = lookupAppLocalizations(AppLocale.zhHant);

  final reps = CardAmount.of(CardAmountKind.reps, 15);
  final weight = CardAmount.of(CardAmountKind.weight, 5);
  final distance = CardAmount.of(CardAmountKind.distance, 200);

  test('次数 15:四种语言各自的写法', () {
    expect(cardAmountText(en, reps), '15 reps');
    expect(cardAmountText(ja, reps), '15回');
    expect(cardAmountText(zh, reps), '15 个');
    expect(cardAmountText(hant, reps), '15 次');
  });

  test('重量 5 kg:四种语言各自的写法', () {
    expect(cardAmountText(en, weight), '5 kg');
    expect(cardAmountText(ja, weight), '5kg');
    expect(cardAmountText(zh, weight), '5 kg');
    expect(cardAmountText(hant, weight), '5 kg');
  });

  test('距离 200 m:四种语言各自的写法', () {
    expect(cardAmountText(en, distance), '200 m');
    expect(cardAmountText(ja, distance), '200m');
    expect(cardAmountText(zh, distance), '200 m');
    expect(cardAmountText(hant, distance), '200 m');
  });

  test('类型名:四种语言各自的写法', () {
    expect(ActionType.strength.labelOf(en), 'Strength');
    expect(ActionType.strength.labelOf(ja), '筋力');
    expect(ActionType.strength.labelOf(zh), '力量');
    expect(ActionType.strength.labelOf(hant), '肌力');
    expect(ActionType.flexibility.labelOf(en), 'Flexibility');
    expect(ActionType.flexibility.labelOf(zh), '柔韧');
    // 牌库分区标题:力量 / 有氧有自己的写法,其余用类型名
    expect(ActionType.strength.sectionTitleOf(zh), '力量训练');
    expect(ActionType.cardio.sectionTitleOf(zh), '有氧训练');
    expect(ActionType.core.sectionTitleOf(zh), '核心');
    expect(ActionType.cardio.sectionTitleOf(en), 'Cardio');
  });

  test('数值:整数不带小数点;英文的 1 次是单数', () {
    expect(
      cardAmountText(zh, CardAmount.of(CardAmountKind.weight, 2.5)),
      '2.5 kg',
    );
    expect(
      cardAmountText(zh, CardAmount.of(CardAmountKind.distance, 400.0)),
      '400 m',
    );
    expect(cardAmountText(en, CardAmount.of(CardAmountKind.reps, 1)), '1 rep');
    expect(
      cardAmountText(en, CardAmount.of(CardAmountKind.reps, 1.0)),
      '1 rep',
    );
    expect(cardAmountText(en, CardAmount.of(CardAmountKind.reps, 2)), '2 reps');
  });

  test('几项连在一起;没有返回空串', () {
    expect(
      cardAmountsText(zh, [
        CardAmount.of(CardAmountKind.reps, 12),
        CardAmount.of(CardAmountKind.weight, 5),
      ]),
      '12 个 · 5 kg',
    );
    expect(
      cardAmountsText(en, [
        CardAmount.of(CardAmountKind.reps, 12),
        CardAmount.of(CardAmountKind.weight, 5),
      ]),
      '12 reps · 5 kg',
    );
    expect(cardAmountsText(en, const []), '');
  });

  test('认不出的种类、存了别的单位:显示存的原文,不替用户换单位', () {
    const laps = CardAmount(kind: 'laps', value: 3, unit: '圈');
    const pounds = CardAmount(kind: 'weight', value: 10, unit: 'lb');
    const bare = CardAmount(kind: 'reps', value: 8, unit: '');
    for (final l10n in [en, ja, zh, hant]) {
      expect(cardAmountText(l10n, laps), '3 圈');
      expect(cardAmountText(l10n, pounds), '10 lb');
      expect(cardAmountText(l10n, bare), '8');
    }
    expect(cardAmountKindName(en, 'laps'), 'laps');
    expect(cardAmountKindName(en, 'reps'), 'Reps');
    expect(cardAmountKindName(zh, 'distance'), '距离');
  });

  test('强度:认得出的三档按语言,其他显示原文;存的值不变', () {
    expect(cardIntensityName(en, CardIntensity.easy), 'Easy');
    expect(cardIntensityName(ja, CardIntensity.moderate), 'ふつう');
    expect(cardIntensityName(hant, CardIntensity.challenging), '挑戰');
    for (final stored in CardIntensity.all) {
      expect(cardIntensityName(zh, stored), stored);
    }
    expect(cardIntensityName(en, '慢慢来'), '慢慢来');
    expect(CardIntensity.all, ['轻松', '中等', '挑战']);
  });

  test('输入框上的字带单位', () {
    expect(cardAmountInputLabel(zh, CardAmountKind.reps), '次数(个)');
    expect(cardAmountInputLabel(zh, CardAmountKind.weight), '重量(kg)');
    expect(cardAmountInputLabel(en, CardAmountKind.reps), 'Reps');
    expect(cardAmountInputLabel(en, CardAmountKind.distance), 'Distance (m)');
  });

  test('运动记录当时的强度与量', () {
    final at = DateTime(2026, 11, 25, 12);
    final record = ActionSessionRecord(
      sessionId: 's1',
      roomId: 'room',
      userId: 'me',
      templateId: 'curl',
      templateName: '哑铃弯举',
      actionKey: 'strength',
      durationSec: 60,
      startedAt: at,
      completedAt: at,
      intensityLabel: '中等',
      amounts: [reps, weight],
    );
    expect(sessionPrescriptionText(zh, record), '中等 · 15 个 · 5 kg');
    expect(sessionPrescriptionText(en, record), 'Moderate · 15 reps · 5 kg');
    expect(sessionPrescriptionText(ja, record), 'ふつう · 15回 · 5kg');
    expect(
      sessionPrescriptionText(
        en,
        record.copyWith(intensityLabel: null, amounts: const []),
      ),
      '',
    );
  });
}
