import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/flags/feature_flags_provider.dart';
import '../../../core/theme/cofit_avatar_colors.dart';
import '../../avatar/domain/entity/avatar_look.dart';
import '../../profile/provider/user_profile_provider.dart';
import '../../workout_stats/provider/workout_stats_providers.dart';
import '../domain/faction.dart';
import '../domain/growth_config.dart';

/// 成长阶段的内容配置:远程值解析后的结果,读不到时是内置默认值。
final growthConfigProvider = Provider<GrowthConfig>((ref) {
  return GrowthConfig.parse(ref.watch(featureFlagsValueProvider).growthStages);
});

/// 自己的小人长到了哪里。成长点来自服务端写的个人运动汇总;
/// 还没有汇总(从没完成过卡)时是 0 点、第 1 阶段。
final growthProgressProvider = Provider<GrowthProgress>((ref) {
  return growthProgressOf(
    ref.watch(workoutSummaryProvider).value?.growthPoints ?? 0,
    ref.watch(growthConfigProvider),
  );
});

/// 自己的派别;做得太少时为 null。
final factionProvider = Provider<Faction?>((ref) {
  return factionOf(
    ref.watch(workoutSummaryProvider).value?.typeCounts ?? const {},
  );
});

/// 自己选的身体色(键);没选过、资料还没读到、不认识的键 → 默认白。
final ownBodyColorProvider = Provider<String>((ref) {
  final raw = ref.watch(userProfileProvider).value?.avatarConfig['bodyColor'];
  return CoFitAvatarColors.normalize(raw is String ? raw : null);
});

/// 胸前徽记从第几阶段起才有(design.md §7)。
const growthBadgeFromStage = 3;

/// 自己的小人现在的样子:身体色 + 阶段 + 星 + 徽记(最常做的类型)。
/// 房间页用它画自己的小人;实时连接把它随在线状态发给房间里的人。
final ownAvatarLookProvider = Provider<AvatarLook>((ref) {
  final progress = ref.watch(growthProgressProvider);
  final bodyColor = ref.watch(ownBodyColorProvider);
  final badge = progress.stage >= growthBadgeFromStage
      ? topTypeOf(
          ref.watch(workoutSummaryProvider).value?.typeCounts ?? const {},
        )
      : null;
  return AvatarLook(
    bodyColor: bodyColor == CoFitAvatarColors.defaultKey ? null : bodyColor,
    stage: progress.stage,
    stars: progress.stars,
    badge: badge?.name,
  );
});
