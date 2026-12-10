import '../../../core/l10n/l10n.dart';
import '../domain/gift.dart';

/// 小礼物画成什么(种子版本:表情字符)。不认识的键按第一个画。
String giftGlyph(String? key) => switch (key) {
  GiftKeys.towel => '🧣',
  GiftKeys.flower => '🌼',
  GiftKeys.snack => '🍙',
  _ => '🥤',
};

/// 小礼物的名字(读屏用)。
String giftLabel(AppLocalizations l10n, String? key) => switch (key) {
  GiftKeys.towel => l10n.giftTowel,
  GiftKeys.flower => l10n.giftFlower,
  GiftKeys.snack => l10n.giftSnack,
  _ => l10n.giftWater,
};

/// 送小礼物没成功时的一句话。
String giftFailureText(AppLocalizations l10n, GiftFailure failure) =>
    switch (failure) {
      GiftFailure.alreadySent => l10n.giftAlreadySent,
      GiftFailure.notEnough => l10n.giftNotEnough,
      GiftFailure.notAllowed || GiftFailure.unavailable => l10n.giftSendFailed,
    };
