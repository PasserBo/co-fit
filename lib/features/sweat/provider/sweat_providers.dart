import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/flags/feature_flags_provider.dart';
import '../../auth/provider/auth_state_provider.dart';
import '../../workout_stats/provider/workout_stats_providers.dart';
import '../data/firebase_sweat_repository.dart';
import '../domain/gift.dart';
import '../domain/sweat_repository.dart';
import '../domain/sweat_wallet.dart';

final sweatRepositoryProvider = Provider<SweatRepository>((ref) {
  return FirebaseSweatRepository();
});

/// 汗滴钱包;未登录时是空钱包。
final sweatWalletProvider = StreamProvider<SweatWallet>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) {
    return Stream.value(SweatWallet.empty);
  }
  return ref.watch(sweatRepositoryProvider).watchWallet(userId: userId);
});

/// 汗滴余额。汇总或钱包还没读到(读取中 / 失败)时为 null——这时不显示数字,
/// 也不让花。读到了但还没有汇总(一张卡都没做过)= 0。
final sweatBalanceProvider = Provider<int?>((ref) {
  final summary = ref.watch(workoutSummaryProvider);
  final wallet = ref.watch(sweatWalletProvider);
  if (!summary.hasValue || !wallet.hasValue) {
    return null;
  }
  return sweatBalanceOf(
    earned: summary.value?.sweatEarned ?? 0,
    wallet: wallet.value ?? SweatWallet.empty,
  );
});

/// 小礼物的内容配置:远程值解析后的结果,读不到时是内置默认值。
final giftConfigProvider = Provider<GiftConfig>((ref) {
  return GiftConfig.parse(ref.watch(featureFlagsValueProvider).giftConfig);
});
