import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/flags/feature_flags_provider.dart';
import '../../workout_stats/domain/entity/card_stat.dart';
import '../../workout_stats/provider/workout_stats_providers.dart';
import '../domain/mastery.dart';

/// 熟练度档位的内容配置:远程值解析后的结果,读不到时是内置默认值。
final masteryConfigProvider = Provider<MasteryConfig>((ref) {
  return MasteryConfig.parse(ref.watch(featureFlagsValueProvider).masteryTiers);
});

/// 每张做过的卡的熟练度:卡 id → 档位。没做过的卡不在表里;
/// 每张卡的次数还没读到(读取中 / 失败)时为 null。
final masteryByCardProvider = Provider<Map<String, MasteryStatus>?>((ref) {
  final stats = ref.watch(cardStatsStreamProvider).value;
  if (stats == null) {
    return null;
  }
  final config = ref.watch(masteryConfigProvider);
  return {
    for (final stat in stats.values)
      if (stat.counted > 0) stat.templateId: masteryOf(stat.counted, config),
  };
});

/// 一张卡的次数记录;没做过、或还没读到 → null。
final cardStatProvider = Provider.family<CardStat?, String>((ref, cardId) {
  return ref.watch(cardStatsStreamProvider).value?[cardId];
});
