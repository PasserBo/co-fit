/// 远程功能开关(Firebase Remote Config)。
/// 字段默认值 = 远端未配置时的行为;新开关先在这里加字段与默认值,
/// 再到 Firebase console 建同名参数。
class FeatureFlags {
  const FeatureFlags({
    this.authGoogleEnabled = false,
    this.betaAiCoachEnabled = false,
    this.homeSheetLayout = '',
    this.dailyGoalConfig = '',
    this.workoutMemoConfig = '',
    this.minSupportedBuild = '',
    this.recommendedBuild = '',
    this.appNotice = '',
    this.inviteLinkHost = '',
    this.growthStages = '',
    this.masteryTiers = '',
    this.giftConfig = '',
  });

  /// 登录页是否展示「通过 Google 登录」(2026-10-26 决议:默认关,
  /// Apple/Google uid 不互通问题解决前不开放)。参数名 `auth_google_enabled`。
  final bool authGoogleEnabled;

  /// 运动历史页是否展示 beta「AI 教练」入口(2026-11-18,change
  /// add-ai-coach-beta:默认关;debug 构建无视此开关始终展示)。
  /// 参数名 `beta_ai_coach_enabled`。
  final bool betaAiCoachEnabled;

  /// 今日面板的布局配置(JSON 字符串,change add-home-sheet,形状见其
  /// design.md §12)。空串 = 用 App 内置默认布局;解析与回退在
  /// `HomeSheetLayout.parse`。参数名 `home_sheet_layout`。
  final String homeSheetLayout;

  /// 今日进度的内容配置(JSON 字符串,change add-daily-card-goal,形状见其
  /// design.md §2:计量方式、默认目标、可选目标)。空串 = App 内置默认值;
  /// 解析与回退在 `DailyGoalConfig.parse`。参数名 `daily_goal_config`。
  final String dailyGoalConfig;

  /// 运动 memo 的内容配置(JSON 字符串,change add-workout-memo,形状见其
  /// design.md §3:感受档位、可补记时长、文字上限)。
  /// 空串 = App 内置默认值;解析与回退在 `WorkoutMemoConfig.parse`。
  /// 参数名 `workout_memo_config`。
  final String workoutMemoConfig;

  /// 最低支持版本(构建号,change add-launch-safety-net)。低于它的 App 打开后
  /// 只能去更新。空串 / 填错 = 不限制;判断在 `resolveAppUpdateStatus`。
  /// 参数名 `min_supported_build`(console 里用数字或字符串类型都行)。
  final String minSupportedBuild;

  /// 建议版本(构建号)。低于它时已登录用户进房间页提示一次更新,可以关掉。
  /// 空串 / 填错 = 不提示。参数名 `recommended_build`。
  final String recommendedBuild;

  /// 房间页顶部的公告(JSON 字符串,形状见 `AppNotice`)。空串 = 没有公告;
  /// 解析失败也当作没有。参数名 `app_notice`。
  final String appNotice;

  /// 分享邀请时网页链接用的域名(change add-invite-landing)。空串 / 本版本不认识的
  /// 域名 = 用内置默认 `cofit-lmdyd.web.app`;判断在 `InviteLinkHosts.shareHost`。
  /// 参数名 `invite_link_host`。换自有域名时才需要设(design.md §8)。
  final String inviteLinkHost;

  /// 成长阶段的内容配置(JSON 字符串,change add-character-growth,形状见其
  /// design.md §2:各阶段的成长点门槛、到顶后每多少点一颗星)。空串 = App 内置默认值;
  /// 解析与回退在 `GrowthConfig.parse`。参数名 `growth_stages`。
  final String growthStages;

  /// 卡牌熟练度档位的内容配置(JSON 字符串,change add-card-mastery:各档需要的次数)。
  /// 空串 = App 内置默认值;解析与回退在 `MasteryConfig.parse`。参数名 `mastery_tiers`。
  final String masteryTiers;

  /// 小礼物的内容配置(JSON 字符串,change add-sweat-drops:`price` 一件多少汗滴、
  /// `gifts` 能送哪几件)。空串 = App 内置默认值;解析与回退在 `GiftConfig.parse`。
  /// 参数名 `gift_config`。⚠️ 服务端模板里有同名参数,实际扣多少以服务端为准,两边要一起改。
  final String giftConfig;

  static const defaults = FeatureFlags();

  static const keyAuthGoogleEnabled = 'auth_google_enabled';
  static const keyBetaAiCoachEnabled = 'beta_ai_coach_enabled';
  static const keyHomeSheetLayout = 'home_sheet_layout';
  static const keyDailyGoalConfig = 'daily_goal_config';
  static const keyWorkoutMemoConfig = 'workout_memo_config';
  static const keyMinSupportedBuild = 'min_supported_build';
  static const keyRecommendedBuild = 'recommended_build';
  static const keyAppNotice = 'app_notice';
  static const keyInviteLinkHost = 'invite_link_host';
  static const keyGrowthStages = 'growth_stages';
  static const keyMasteryTiers = 'mastery_tiers';
  static const keyGiftConfig = 'gift_config';

  /// 与 Remote Config 的 `setDefaults` 形状一致。
  static Map<String, Object> defaultsMap() => {
    keyAuthGoogleEnabled: defaults.authGoogleEnabled,
    keyBetaAiCoachEnabled: defaults.betaAiCoachEnabled,
    keyHomeSheetLayout: defaults.homeSheetLayout,
    keyDailyGoalConfig: defaults.dailyGoalConfig,
    keyWorkoutMemoConfig: defaults.workoutMemoConfig,
    keyMinSupportedBuild: defaults.minSupportedBuild,
    keyRecommendedBuild: defaults.recommendedBuild,
    keyAppNotice: defaults.appNotice,
    keyInviteLinkHost: defaults.inviteLinkHost,
    keyGrowthStages: defaults.growthStages,
    keyMasteryTiers: defaults.masteryTiers,
    keyGiftConfig: defaults.giftConfig,
  };

  factory FeatureFlags.fromReader(
    bool Function(String key) readBool, {
    String Function(String key)? readString,
  }) {
    return FeatureFlags(
      authGoogleEnabled: readBool(keyAuthGoogleEnabled),
      betaAiCoachEnabled: readBool(keyBetaAiCoachEnabled),
      homeSheetLayout:
          readString?.call(keyHomeSheetLayout) ?? defaults.homeSheetLayout,
      dailyGoalConfig:
          readString?.call(keyDailyGoalConfig) ?? defaults.dailyGoalConfig,
      workoutMemoConfig:
          readString?.call(keyWorkoutMemoConfig) ?? defaults.workoutMemoConfig,
      minSupportedBuild:
          readString?.call(keyMinSupportedBuild) ?? defaults.minSupportedBuild,
      recommendedBuild:
          readString?.call(keyRecommendedBuild) ?? defaults.recommendedBuild,
      appNotice: readString?.call(keyAppNotice) ?? defaults.appNotice,
      inviteLinkHost:
          readString?.call(keyInviteLinkHost) ?? defaults.inviteLinkHost,
      growthStages: readString?.call(keyGrowthStages) ?? defaults.growthStages,
      masteryTiers: readString?.call(keyMasteryTiers) ?? defaults.masteryTiers,
      giftConfig: readString?.call(keyGiftConfig) ?? defaults.giftConfig,
    );
  }

  // 值相等:回到前台重新拉取时,内容没变就不让下游重算 / 重建。
  @override
  bool operator ==(Object other) =>
      other is FeatureFlags &&
      other.authGoogleEnabled == authGoogleEnabled &&
      other.betaAiCoachEnabled == betaAiCoachEnabled &&
      other.homeSheetLayout == homeSheetLayout &&
      other.dailyGoalConfig == dailyGoalConfig &&
      other.workoutMemoConfig == workoutMemoConfig &&
      other.minSupportedBuild == minSupportedBuild &&
      other.recommendedBuild == recommendedBuild &&
      other.appNotice == appNotice &&
      other.inviteLinkHost == inviteLinkHost &&
      other.growthStages == growthStages &&
      other.masteryTiers == masteryTiers &&
      other.giftConfig == giftConfig;

  @override
  int get hashCode => Object.hash(
    authGoogleEnabled,
    betaAiCoachEnabled,
    homeSheetLayout,
    dailyGoalConfig,
    workoutMemoConfig,
    minSupportedBuild,
    recommendedBuild,
    appNotice,
    inviteLinkHost,
    growthStages,
    masteryTiers,
    giftConfig,
  );
}
