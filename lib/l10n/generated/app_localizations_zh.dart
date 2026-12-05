// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get commonCancel => '取消';

  @override
  String get commonSave => '保存';

  @override
  String get commonDelete => '删除';

  @override
  String get commonDone => '完成';

  @override
  String get commonOk => '好的';

  @override
  String get commonRetry => '重试';

  @override
  String get commonEdit => '编辑';

  @override
  String get commonClose => '关闭';

  @override
  String commonDurationMinutes(int count) {
    return '$count min';
  }

  @override
  String get navRoom => '房间';

  @override
  String get navLibrary => '牌库';

  @override
  String get navMe => '我的';

  @override
  String get startupFailedTitle => '启动失败';

  @override
  String get motionSquat => '深蹲';

  @override
  String get motionLunge => '弓步蹲';

  @override
  String get motionPushup => '俯卧撑';

  @override
  String get motionRunInPlace => '原地跑';

  @override
  String get motionJumpingJack => '开合跳';

  @override
  String get motionHighKnees => '高抬腿';

  @override
  String get motionPlank => '平板支撑';

  @override
  String get motionCrunch => '卷腹';

  @override
  String get motionLegRaise => '仰卧举腿';

  @override
  String get motionSideStretch => '体侧伸展';

  @override
  String get motionCatCow => '猫牛式';

  @override
  String get motionForwardFold => '站立前屈';

  @override
  String get motionSitToStand => '坐站起立';

  @override
  String get motionDeskPushup => '桌边俯卧撑';

  @override
  String get motionWallSit => '靠墙静蹲';

  @override
  String get motionCalfRaise => '提踵';

  @override
  String get motionGluteBridge => '臀桥';

  @override
  String get motionBicepsCurl => '哑铃弯举';

  @override
  String get motionShoulderPress => '肩上推举';

  @override
  String get motionStepJack => '无跳开合';

  @override
  String get motionFastMarch => '快速踏步';

  @override
  String get motionWalk => '走路';

  @override
  String get motionSkater => '滑冰步';

  @override
  String get motionBurpee => '波比跳';

  @override
  String get motionMountainClimber => '登山跑';

  @override
  String get motionJumpRope => '跳绳';

  @override
  String get motionStandingCrossCrunch => '站立对侧卷腹';

  @override
  String get motionSidePlank => '侧平板';

  @override
  String get motionBicycleCrunch => '空中单车';

  @override
  String get motionRussianTwist => '俄罗斯转体';

  @override
  String get motionDeadBug => '死虫式';

  @override
  String get motionBirdDog => '鸟狗式';

  @override
  String get motionShoulderSqueeze => '扩胸夹背';

  @override
  String get motionSeatedTwist => '坐姿转体';

  @override
  String get motionNeckStretch => '肩颈拉伸';

  @override
  String get motionBreathing => '深呼吸放松';

  @override
  String get motionDownwardDog => '下犬式';

  @override
  String get motionChildPose => '婴儿式';

  @override
  String get motionHipStretch => '髋部拉伸';

  @override
  String get intensityEasy => '轻松';

  @override
  String get intensityModerate => '中等';

  @override
  String get intensityChallenging => '挑战';

  @override
  String get authBootstrapConnecting => '正在连接…';

  @override
  String get authBootstrapLoadingRooms => '正在加载房间…';

  @override
  String get authBootstrapLoadingCards => '正在整理卡牌…';

  @override
  String get authBootstrapRestoringSession => '正在恢复运动…';

  @override
  String get authBootstrapReady => '准备就绪';

  @override
  String get authBootstrapFailed => '连接遇到问题,先进入看看';

  @override
  String get authTagline => '和朋友在同一间虚拟健身房';

  @override
  String get authSignInWithApple => '通过 Apple 登录';

  @override
  String get authSignInWithGoogle => '通过 Google 登录';

  @override
  String get authOrDivider => '或';

  @override
  String get authUseEmail => '使用邮箱登录';

  @override
  String get authEmailLabel => '邮箱';

  @override
  String get authEmailRequired => '请输入邮箱。';

  @override
  String get authEmailInvalid => '请输入有效邮箱。';

  @override
  String get authPasswordLabel => '密码';

  @override
  String get authPasswordRequired => '请输入密码。';

  @override
  String authPasswordTooShort(int count) {
    return '密码至少 $count 位。';
  }

  @override
  String get authSignIn => '登录';

  @override
  String get authRegister => '注册';

  @override
  String get authSwitchToSignIn => '已有账号?登录';

  @override
  String get authSwitchToRegister => '没有账号?注册';

  @override
  String get authForgotPassword => '忘记密码';

  @override
  String get authAppleSignInFailed => 'Apple 登录失败,请重试。';

  @override
  String get authGoogleSignInFailed => 'Google 登录失败,请重试。';

  @override
  String get authEmailAuthFailed => '认证失败,请重试。';

  @override
  String get authUnknownError => '发生未知错误,请重试。';

  @override
  String get authResetNeedsEmail => '请先在邮箱栏填写有效邮箱,再点击「忘记密码」。';

  @override
  String authResetEmailSent(String email) {
    return '重置邮件已发送至 $email,请查收。';
  }

  @override
  String get authResetEmailFailed => '重置邮件发送失败,请重试。';

  @override
  String get authLegalConsent =>
      '登录即表示同意<terms>《用户协议》</terms>与<privacy>《隐私政策》</privacy>';

  @override
  String get authMeTitle => '我的';

  @override
  String get authMeStatRooms => '加入房间';

  @override
  String get authMeStatDecks => '牌组';

  @override
  String get authMeStatCards => '卡牌';

  @override
  String get authMeGroupWorkouts => '运动';

  @override
  String get authMeTotalDuration => '累计时长';

  @override
  String authMeTotalDurationValue(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get authMeSessionCount => '完成动作';

  @override
  String authMeSessionCountValue(int count) {
    return '$count 次';
  }

  @override
  String get authMeGroupRooms => '房间';

  @override
  String get authMeMyRooms => '我的房间';

  @override
  String authMeRoomCountValue(int count) {
    return '$count 间';
  }

  @override
  String get authMeDiscoverRooms => '发现公开房间';

  @override
  String get authMeCreateRoom => '新建房间';

  @override
  String get authMeGroupNotifications => '通知';

  @override
  String get authMePartnerStartPush => '伙伴开始运动时通知我';

  @override
  String get authMeSystemNotificationsOff => '系统通知已关闭';

  @override
  String get authMeOpenSettings => '去设置';

  @override
  String get authMeGroupAccount => '账号';

  @override
  String get authNicknameLabel => '昵称';

  @override
  String get authMeEmailNotLinked => '未绑定';

  @override
  String get authMeGroupAbout => '关于';

  @override
  String get authPrivacyPolicy => '隐私政策';

  @override
  String get authTermsOfUse => '用户协议';

  @override
  String get authSignOut => '退出登录';

  @override
  String get authDeleteAccount => '删除账号';

  @override
  String get authMeEditBuddy => '编辑形象';

  @override
  String get authAnonymousName => '匿名用户';

  @override
  String get authEditNicknameTitle => '编辑昵称';

  @override
  String get authNicknameSaveFailed => '昵称保存失败,请重试';

  @override
  String authOpenLinkFailed(String url) {
    return '无法打开:$url';
  }

  @override
  String get authSettingSaveFailed => '设置保存失败,请重试';

  @override
  String get authEnableNotificationsHint => '请在「设置 → CoFit → 通知」中允许通知';

  @override
  String get authDeleteAccountConfirmTitle => '删除账号?';

  @override
  String get authDeleteAccountConfirmMessage =>
      '将永久删除:你的资料与昵称、全部牌组与自建卡、运动历史记录,并退出所有房间(你创建的房间会被解散)。此操作不可撤销。';

  @override
  String get authDeleteAccountReauthRequired => '为安全起见,请先退出登录并重新登录后再删除账号';

  @override
  String get authDeleteAccountFailed => '删除失败,请检查网络后重试';

  @override
  String get profileOnboardingTitle => '你的小人已就位';

  @override
  String get profileOnboardingSubtitle => '起个名字,朋友在房间里认出你';

  @override
  String get profileNicknameLabel => '昵称';

  @override
  String get profileNicknameRequired => '请输入昵称。';

  @override
  String profileNicknameTooLong(int count) {
    return '昵称最多 $count 个字符。';
  }

  @override
  String get profileEnterApp => '进入 CoFit';

  @override
  String get profileSaveFailed => '保存失败,请重试。';

  @override
  String get tourTitle => '演示房间';

  @override
  String get tourSkip => '跳过';

  @override
  String get tourFocusTitle => '选择下一项';

  @override
  String get tourHintSelf => '这个发光的小人就是你';

  @override
  String get tourHintPlay => '点底部手牌,上滑中间那张开始运动';

  @override
  String get tourHintFriends => '好友会以小人形式出现在同一房间,实时看到彼此在练什么';

  @override
  String tourShortenedNote(int seconds) {
    return '演示已缩短到 $seconds 秒,正式房间按卡面时长计时';
  }

  @override
  String get tourFinishTitle => '这就是 CoFit 里的一次运动';

  @override
  String get tourFinishBody => '登录后建一间房,把好友叫进来,在同一个房间里一起练。';

  @override
  String get tourFinishCta => '登录,把好友叫进来';

  @override
  String tourSampleNickname(String label) {
    return '示例 $label';
  }

  @override
  String get tourSelfName => '你';

  @override
  String get tourSelfIdleChip => '挂机';

  @override
  String get actionTypeStrength => '力量';

  @override
  String get actionTypeCardio => '有氧';

  @override
  String get actionTypeCore => '核心';

  @override
  String get actionTypeFlexibility => '柔韧';

  @override
  String get actionLibrarySectionStrength => '力量训练';

  @override
  String get actionLibrarySectionCardio => '有氧训练';

  @override
  String get actionCardSourceOfficial => '官方';

  @override
  String get actionCardSourceCustom => '自建';

  @override
  String get actionCardSourceFriend => '好友';

  @override
  String get actionCardUnnamed => '未命名';

  @override
  String actionDurationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get actionAmountKindReps => '次数';

  @override
  String get actionAmountKindWeight => '重量';

  @override
  String get actionAmountKindDistance => '距离';

  @override
  String actionAmountReps(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value 个',
    );
    return '$_temp0';
  }

  @override
  String actionAmountWeight(String value) {
    return '$value kg';
  }

  @override
  String actionAmountDistance(String value) {
    return '$value m';
  }

  @override
  String get actionCardFormAmountInputReps => '次数(个)';

  @override
  String get actionCardFormAmountInputWeight => '重量(kg)';

  @override
  String get actionCardFormAmountInputDistance => '距离(m)';

  @override
  String actionCardFormAmountInputOther(String kind, String unit) {
    return '$kind($unit)';
  }

  @override
  String actionCardFormAmountChipSelected(String kind, String amount) {
    return '$kind $amount';
  }

  @override
  String get actionCardFormAmountConfirm => '确定';

  @override
  String get actionCardFormAmountInvalid => '请输入大于 0 的数字';

  @override
  String get actionCardNoDecksYet => '还没有牌组,先去「我的卡组」新建一组';

  @override
  String actionCardAddedToDeck(String deck) {
    return '已加入「$deck」';
  }

  @override
  String actionCardAddToDeckFailed(String error) {
    return '加入失败:$error';
  }

  @override
  String actionCardDeleteTitle(String name) {
    return '删除「$name」?';
  }

  @override
  String get actionCardDeleteMessageNoDecks => '该卡未加入任何牌组。此操作不可撤销。';

  @override
  String actionCardDeleteMessageInDecks(int count, String decks) {
    return '该卡将同时从 $count 个牌组($decks)中移除全部引用。此操作不可撤销。';
  }

  @override
  String get actionNameListSeparator => '、';

  @override
  String actionCardDeleted(String name) {
    return '已删除「$name」';
  }

  @override
  String actionCardDeleteFailed(String error) {
    return '删除失败:$error';
  }

  @override
  String actionCardMotionTypeDefault(String type) {
    return '$type原型';
  }

  @override
  String get actionCardNotInAnyDeck => '尚未加入任何牌组';

  @override
  String actionCardInDecks(int count, String decks) {
    return '已加入 $count 个牌组:$decks';
  }

  @override
  String get actionCardAddToDeck => '加入牌组';

  @override
  String get actionCardEdit => '编辑卡片';

  @override
  String get actionCardDelete => '删除该卡';

  @override
  String get actionCardPickDeckTitle => '加入哪个牌组?';

  @override
  String actionCardPickDeckAlreadyIn(int count) {
    return '已有 ×$count · 再加一张';
  }

  @override
  String actionDeckCardCount(int count) {
    return '$count 张';
  }

  @override
  String get actionCardCreate => '创建卡片';

  @override
  String get actionCardCreated => '已创建';

  @override
  String get actionLibraryTabCards => '牌库';

  @override
  String get actionLibraryTabDecks => '我的卡组';

  @override
  String get actionLibraryCreateCardHint => '按你的运动习惯自定义 · 可分享给好友';

  @override
  String get actionLibrarySeeAll => '全部 ›';

  @override
  String get actionDeckNew => '新建牌组';

  @override
  String get actionDeckCreateConfirm => '创建';

  @override
  String actionDeckCreateFailed(String error) {
    return '创建失败:$error';
  }

  @override
  String actionDeckSetActiveDone(String deck) {
    return '「$deck」已设为当前使用';
  }

  @override
  String get actionDeckRenameTitle => '重命名牌组';

  @override
  String actionDeckRenameFailed(String error) {
    return '重命名失败:$error';
  }

  @override
  String actionDeckDeleteTitle(String deck) {
    return '删除牌组「$deck」?';
  }

  @override
  String get actionDeckDeleteMessage => '此操作不可撤销。';

  @override
  String actionDeckDeleteMessageActiveNext(String next) {
    return '该组正在使用中,删除后当前使用将切换为「$next」。此操作不可撤销。';
  }

  @override
  String get actionDeckDeleteMessageActiveNone =>
      '该组正在使用中,删除后当前使用将切换为空。此操作不可撤销。';

  @override
  String actionDeckDeleted(String deck) {
    return '已删除「$deck」';
  }

  @override
  String actionDeckDeletedSwitched(String deck, String next) {
    return '已删除「$deck」· 当前使用切换为 $next';
  }

  @override
  String actionDeckDeleteFailed(String error) {
    return '删除失败:$error';
  }

  @override
  String actionCardFormMotionTypeDefault(String type) {
    return '按类型原型($type)';
  }

  @override
  String get actionCardFormSaveFailed => '保存失败,请重试。';

  @override
  String get actionCardFormName => '名称';

  @override
  String get actionCardFormNameHint => '如:壶铃摆荡';

  @override
  String get actionCardFormType => '类型';

  @override
  String get actionCardFormMotion => '动作';

  @override
  String get actionCardFormDuration => '时长';

  @override
  String actionCardFormPresetSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String actionCardFormPresetMinutes(int minutes) {
    return '${minutes}min';
  }

  @override
  String get actionCardFormDurationCustom => '自定义';

  @override
  String get actionCardFormDurationCustomLabel => '自定义时长(秒)';

  @override
  String get actionCardFormIntensity => '强度标签(可选)';

  @override
  String get actionCardFormAmounts => '做多少(可选,可多选)';

  @override
  String get actionCardFormSaveChanges => '保存修改';

  @override
  String get actionDeckAddCardsTitle => '加入卡片';

  @override
  String get actionDeckAddCardsHint => '同一张卡可多次加入';

  @override
  String get actionDeckAddCardsFilterAll => '全部';

  @override
  String get actionDeckAddCardsPick => '选择卡片';

  @override
  String actionDeckAddCardsConfirm(int count) {
    return '加入 $count 张';
  }

  @override
  String get actionDeckAddCardsEmpty => '该类型下暂无卡片';

  @override
  String actionDeckSaveFailed(String error) {
    return '保存失败:$error';
  }

  @override
  String get actionDeckActiveBadge => '使用中';

  @override
  String actionDeckDetailSummary(int count, int minutes) {
    return '$count 张 · 约 $minutes min · 长按拖动排序';
  }

  @override
  String get actionDeckCardDeleted => '已删除的卡片';

  @override
  String actionDeckCardOccurrence(int n) {
    return '第 $n 次';
  }

  @override
  String get actionDeckAddCard => '加卡';

  @override
  String get actionDeckListEmpty => '还没有牌组 — 新建一组,把常练的动作放在一起';

  @override
  String get actionDeckRowEmpty => '空组 · 去加第一张卡 ›';

  @override
  String actionDeckSummary(int count, int minutes) {
    return '$count 张 · 约 $minutes min';
  }

  @override
  String get actionDeckMenuSetActive => '设为当前使用';

  @override
  String get actionDeckMenuRename => '重命名';

  @override
  String get actionDeckMenuDelete => '删除牌组';

  @override
  String get actionDeckNameLabel => '牌组名';

  @override
  String actionDeckNameInvalid(int max) {
    return '名称需为 1–$max 字';
  }

  @override
  String get actionDeckSwitcherSeeAll => '查看全部牌组 →';

  @override
  String get actionMotionPickerTitle => '选择动作';

  @override
  String get actionMotionPickerHint => '小人在房间里会做这个动作;不选则按类型默认。';

  @override
  String get actionMotionPickerDefaultSection => '默认';

  @override
  String get actionMotionPickerTypeDefault => '按类型原型';

  @override
  String get actionFanEmpty => '当前牌组还没有卡';

  @override
  String actionFanSwipeHint(String card) {
    return '↑ 上滑打出 · $card';
  }

  @override
  String get actionHistoryTitle => '运动历史';

  @override
  String get actionHistoryCoachEntry => 'AI 教练';

  @override
  String get actionHistoryLoadFailed => '运动记录加载失败';

  @override
  String get actionHistoryEmptyTitle => '还没有运动记录';

  @override
  String get actionHistoryEmptyBody => '回到房间,打出你的第一张动作卡';

  @override
  String get actionHistoryGoToRoom => '去房间';

  @override
  String get actionHistoryToday => '今天';

  @override
  String get actionHistoryYesterday => '昨天';

  @override
  String get actionHistoryLimitNote => '仅显示最近 100 条';

  @override
  String get actionHistoryThisWeek => '本周';

  @override
  String actionHistoryWeekWorkouts(int count) {
    return '$count 次';
  }

  @override
  String get actionTagQuiet => '安静';

  @override
  String get actionTagDesk => '工位';

  @override
  String get actionTagNoSweat => '不出汗';

  @override
  String get actionTagBed => '床上 / 沙发';

  @override
  String get actionTagWalk => '走动';

  @override
  String get actionLibraryFilterEmpty => '没有同时符合这些条件的卡';

  @override
  String get actionLibraryFilterClear => '清除筛选';

  @override
  String get actionDeckSeedFallback => '我的牌组';

  @override
  String get homeSheetHandleLabel => '今日面板把手';

  @override
  String get homeSheetRecommendationTitle => '今日推荐';

  @override
  String homeSheetRecommendationMeta(String type, int minutes) {
    return '$type · $minutes 分钟';
  }

  @override
  String get dailyGoalProgressTitle => '今日进度';

  @override
  String dailyGoalValueCards(int current, int target) {
    return '$current / $target 张';
  }

  @override
  String dailyGoalValueMinutes(int current, int target) {
    return '$current / $target 分钟';
  }

  @override
  String dailyGoalRemainingCards(int count) {
    return '还差 $count 张';
  }

  @override
  String dailyGoalRemainingMinutes(int count) {
    return '还差 $count 分钟';
  }

  @override
  String get dailyGoalReached => '今日目标已达成';

  @override
  String get dailyGoalStartFromRecommendation => '从今日推荐开始';

  @override
  String get dailyGoalEditTargetTooltip => '调整今日目标';

  @override
  String get dailyGoalTargetTitle => '今日目标';

  @override
  String get dailyGoalTargetHint => '每天沿用,随时可以再改';

  @override
  String dailyGoalChoiceCards(int count) {
    return '$count 张';
  }

  @override
  String dailyGoalChoiceMinutes(int count) {
    return '$count 分钟';
  }

  @override
  String get memoFeelEasy => '轻松';

  @override
  String get memoFeelOk => '刚好';

  @override
  String get memoFeelHard => '吃力';

  @override
  String get memoJustNowLabel => '刚才';

  @override
  String get memoNotePlaceholder => '写一句…';

  @override
  String get memoNoteTitle => '写一句';

  @override
  String get memoNoteLabel => '这次感觉怎么样';

  @override
  String get memoNoteTooLong => '太长了';

  @override
  String get memoSaveFailed => '没有保存成功,请稍后再试';

  @override
  String get memoDeleteAction => '删除 memo';

  @override
  String get memoDeleteTitle => '删除这条 memo?';

  @override
  String get memoDeleteMessage => '运动记录会保留,只删除你记下的感受和文字。';

  @override
  String get memoDeleteFailed => '没有删除成功,请稍后再试';

  @override
  String get pushOfferTitle => '伙伴开始运动时通知你?';

  @override
  String pushOfferBodyNewRoomNamed(String room) {
    return '打开通知,伙伴加入「$room」后开始运动,你会第一时间知道。不会刷屏,随时可以在「我的」里关闭。';
  }

  @override
  String get pushOfferBodyNewRoom =>
      '打开通知,伙伴加入房间后开始运动,你会第一时间知道。不会刷屏,随时可以在「我的」里关闭。';

  @override
  String pushOfferBodyJoinedNamed(String room) {
    return '打开通知,「$room」里有人开始运动,你会第一时间知道,一起动起来。不会刷屏,随时可以在「我的」里关闭。';
  }

  @override
  String get pushOfferBodyJoined =>
      '打开通知,房间里有人开始运动,你会第一时间知道,一起动起来。不会刷屏,随时可以在「我的」里关闭。';

  @override
  String get pushOfferConfirm => '打开通知';

  @override
  String get pushOfferLater => '以后再说';

  @override
  String get blockActionBlock => '屏蔽';

  @override
  String get blockActionBlockSubtitle => '不再看到对方,也不收对方的通知';

  @override
  String get blockActionReport => '举报';

  @override
  String get blockActionReportSubtitle => '告诉我们发生了什么';

  @override
  String get blockActionRemove => '移出房间';

  @override
  String get blockActionRemoveSubtitle => '对方将离开本房间';

  @override
  String blockConfirmTitle(String name) {
    return '屏蔽「$name」?';
  }

  @override
  String get blockConfirmEffects => '你将不再看到对方的小人、昵称和运动状态,也不会收到对方的通知。对方不会被告知。';

  @override
  String get blockConfirmStillVisible => '对方仍可能在你们共同的房间里看到你;不想被看到可以退出房间。';

  @override
  String get blockConfirmOwnerHint => '这是对方的房间,你也可以退出这个房间。';

  @override
  String get blockConfirmAlsoReport => '同时举报';

  @override
  String get blockConfirmReportNoteHint => '发生了什么?(可不填)';

  @override
  String get blockConfirmAlsoRemove => '同时移出本房间';

  @override
  String blockDone(String name) {
    return '已屏蔽「$name」';
  }

  @override
  String get blockFailed => '屏蔽失败,请重试';

  @override
  String get blockRemovalFailed => '已屏蔽,但移出没有成功,可以在成员管理里再试';

  @override
  String get blockReportFailed => '已屏蔽,但举报没有提交成功,可以在房间菜单里再举报';

  @override
  String blockMembersHiddenRow(int count) {
    return '$count 位已屏蔽的用户';
  }

  @override
  String get blockListTitle => '已屏蔽的用户';

  @override
  String get blockListEmpty => '这里还没有人。在房间的成员表里可以屏蔽某位成员。';

  @override
  String get blockListUnblock => '解除屏蔽';

  @override
  String get blockListDeletedUser => '已注销的用户';

  @override
  String get blockListUnblockFailed => '解除失败,请重试';

  @override
  String get blockReportAlsoBlock => '同时屏蔽此人';

  @override
  String get blockReportReceived => '已收到举报,感谢反馈';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get commonCancel => '取消';

  @override
  String get commonSave => '儲存';

  @override
  String get commonDelete => '刪除';

  @override
  String get commonDone => '完成';

  @override
  String get commonOk => '好的';

  @override
  String get commonRetry => '重試';

  @override
  String get commonEdit => '編輯';

  @override
  String get commonClose => '關閉';

  @override
  String commonDurationMinutes(int count) {
    return '$count min';
  }

  @override
  String get navRoom => '房間';

  @override
  String get navLibrary => '牌庫';

  @override
  String get navMe => '我的';

  @override
  String get startupFailedTitle => '啟動失敗';

  @override
  String get motionSquat => '深蹲';

  @override
  String get motionLunge => '弓箭步';

  @override
  String get motionPushup => '伏地挺身';

  @override
  String get motionRunInPlace => '原地跑';

  @override
  String get motionJumpingJack => '開合跳';

  @override
  String get motionHighKnees => '抬腿跑';

  @override
  String get motionPlank => '棒式';

  @override
  String get motionCrunch => '捲腹';

  @override
  String get motionLegRaise => '仰臥抬腿';

  @override
  String get motionSideStretch => '體側伸展';

  @override
  String get motionCatCow => '貓牛式';

  @override
  String get motionForwardFold => '站立前彎';

  @override
  String get motionSitToStand => '坐站起立';

  @override
  String get motionDeskPushup => '桌邊伏地挺身';

  @override
  String get motionWallSit => '靠牆深蹲';

  @override
  String get motionCalfRaise => '提踵';

  @override
  String get motionGluteBridge => '臀橋';

  @override
  String get motionBicepsCurl => '啞鈴彎舉';

  @override
  String get motionShoulderPress => '肩推';

  @override
  String get motionStepJack => '無跳開合';

  @override
  String get motionFastMarch => '快速踏步';

  @override
  String get motionWalk => '走路';

  @override
  String get motionSkater => '滑冰跳';

  @override
  String get motionBurpee => '波比跳';

  @override
  String get motionMountainClimber => '登山者';

  @override
  String get motionJumpRope => '跳繩';

  @override
  String get motionStandingCrossCrunch => '站立對側捲腹';

  @override
  String get motionSidePlank => '側棒式';

  @override
  String get motionBicycleCrunch => '空中腳踏車';

  @override
  String get motionRussianTwist => '俄羅斯轉體';

  @override
  String get motionDeadBug => '死蟲式';

  @override
  String get motionBirdDog => '鳥狗式';

  @override
  String get motionShoulderSqueeze => '擴胸夾背';

  @override
  String get motionSeatedTwist => '坐姿轉體';

  @override
  String get motionNeckStretch => '肩頸伸展';

  @override
  String get motionBreathing => '深呼吸放鬆';

  @override
  String get motionDownwardDog => '下犬式';

  @override
  String get motionChildPose => '嬰兒式';

  @override
  String get motionHipStretch => '髖部伸展';

  @override
  String get intensityEasy => '輕鬆';

  @override
  String get intensityModerate => '中等';

  @override
  String get intensityChallenging => '挑戰';

  @override
  String get authBootstrapConnecting => '正在連線…';

  @override
  String get authBootstrapLoadingRooms => '正在載入房間…';

  @override
  String get authBootstrapLoadingCards => '正在整理卡牌…';

  @override
  String get authBootstrapRestoringSession => '正在恢復運動…';

  @override
  String get authBootstrapReady => '準備就緒';

  @override
  String get authBootstrapFailed => '連線遇到問題，先進去看看';

  @override
  String get authTagline => '和朋友在同一間虛擬健身房';

  @override
  String get authSignInWithApple => '使用 Apple 登入';

  @override
  String get authSignInWithGoogle => '使用 Google 登入';

  @override
  String get authOrDivider => '或';

  @override
  String get authUseEmail => '使用電子郵件登入';

  @override
  String get authEmailLabel => '電子郵件';

  @override
  String get authEmailRequired => '請輸入電子郵件。';

  @override
  String get authEmailInvalid => '請輸入有效的電子郵件。';

  @override
  String get authPasswordLabel => '密碼';

  @override
  String get authPasswordRequired => '請輸入密碼。';

  @override
  String authPasswordTooShort(int count) {
    return '密碼至少 $count 個字元。';
  }

  @override
  String get authSignIn => '登入';

  @override
  String get authRegister => '註冊';

  @override
  String get authSwitchToSignIn => '已有帳號？登入';

  @override
  String get authSwitchToRegister => '沒有帳號？註冊';

  @override
  String get authForgotPassword => '忘記密碼';

  @override
  String get authAppleSignInFailed => 'Apple 登入失敗，請再試一次。';

  @override
  String get authGoogleSignInFailed => 'Google 登入失敗，請再試一次。';

  @override
  String get authEmailAuthFailed => '驗證失敗，請再試一次。';

  @override
  String get authUnknownError => '發生未知錯誤，請再試一次。';

  @override
  String get authResetNeedsEmail => '請先在電子郵件欄填寫有效的電子郵件，再點「忘記密碼」。';

  @override
  String authResetEmailSent(String email) {
    return '重設密碼的郵件已寄到 $email,請查收。';
  }

  @override
  String get authResetEmailFailed => '重設密碼的郵件寄送失敗，請再試一次。';

  @override
  String get authLegalConsent =>
      '登入即表示同意<terms>《使用者條款》</terms>與<privacy>《隱私權政策》</privacy>';

  @override
  String get authMeTitle => '我的';

  @override
  String get authMeStatRooms => '加入房間';

  @override
  String get authMeStatDecks => '牌組';

  @override
  String get authMeStatCards => '卡牌';

  @override
  String get authMeGroupWorkouts => '運動';

  @override
  String get authMeTotalDuration => '累計時間';

  @override
  String authMeTotalDurationValue(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String get authMeSessionCount => '完成動作';

  @override
  String authMeSessionCountValue(int count) {
    return '$count 次';
  }

  @override
  String get authMeGroupRooms => '房間';

  @override
  String get authMeMyRooms => '我的房間';

  @override
  String authMeRoomCountValue(int count) {
    return '$count 間';
  }

  @override
  String get authMeDiscoverRooms => '探索公開房間';

  @override
  String get authMeCreateRoom => '建立房間';

  @override
  String get authMeGroupNotifications => '通知';

  @override
  String get authMePartnerStartPush => '夥伴開始運動時通知我';

  @override
  String get authMeSystemNotificationsOff => '系統通知已關閉';

  @override
  String get authMeOpenSettings => '前往設定';

  @override
  String get authMeGroupAccount => '帳號';

  @override
  String get authNicknameLabel => '暱稱';

  @override
  String get authMeEmailNotLinked => '未綁定';

  @override
  String get authMeGroupAbout => '關於';

  @override
  String get authPrivacyPolicy => '隱私權政策';

  @override
  String get authTermsOfUse => '使用者條款';

  @override
  String get authSignOut => '登出';

  @override
  String get authDeleteAccount => '刪除帳號';

  @override
  String get authMeEditBuddy => '編輯形象';

  @override
  String get authAnonymousName => '匿名使用者';

  @override
  String get authEditNicknameTitle => '編輯暱稱';

  @override
  String get authNicknameSaveFailed => '暱稱儲存失敗，請再試一次';

  @override
  String authOpenLinkFailed(String url) {
    return '無法開啟：$url';
  }

  @override
  String get authSettingSaveFailed => '設定儲存失敗，請再試一次';

  @override
  String get authEnableNotificationsHint => '請在「設定 → CoFit → 通知」中允許通知';

  @override
  String get authDeleteAccountConfirmTitle => '刪除帳號？';

  @override
  String get authDeleteAccountConfirmMessage =>
      '將永久刪除：你的個人資料與暱稱、全部牌組與自訂卡、運動紀錄，並退出所有房間（你建立的房間會被解散）。此操作無法復原。';

  @override
  String get authDeleteAccountReauthRequired => '為了安全，請先登出並重新登入後再刪除帳號';

  @override
  String get authDeleteAccountFailed => '刪除失敗，請檢查網路後再試一次';

  @override
  String get profileOnboardingTitle => '你的小人已就位';

  @override
  String get profileOnboardingSubtitle => '取個名字，讓朋友在房間裡認出你';

  @override
  String get profileNicknameLabel => '暱稱';

  @override
  String get profileNicknameRequired => '請輸入暱稱。';

  @override
  String profileNicknameTooLong(int count) {
    return '暱稱最多 $count 個字元。';
  }

  @override
  String get profileEnterApp => '進入 CoFit';

  @override
  String get profileSaveFailed => '儲存失敗，請再試一次。';

  @override
  String get tourTitle => '示範房間';

  @override
  String get tourSkip => '略過';

  @override
  String get tourFocusTitle => '選擇下一項';

  @override
  String get tourHintSelf => '這個發光的小人就是你';

  @override
  String get tourHintPlay => '點底部手牌，上滑中間那張開始運動';

  @override
  String get tourHintFriends => '好友會以小人的形式出現在同一個房間，即時看到彼此在練什麼';

  @override
  String tourShortenedNote(int seconds) {
    return '示範已縮短到 $seconds 秒，正式房間依卡面時間計時';
  }

  @override
  String get tourFinishTitle => '這就是 CoFit 裡的一次運動';

  @override
  String get tourFinishBody => '登入後建立一個房間，把好友找進來，在同一個房間裡一起練。';

  @override
  String get tourFinishCta => '登入，把好友找進來';

  @override
  String tourSampleNickname(String label) {
    return '範例 $label';
  }

  @override
  String get tourSelfName => '你';

  @override
  String get tourSelfIdleChip => '待機';

  @override
  String get actionTypeStrength => '肌力';

  @override
  String get actionTypeCardio => '有氧';

  @override
  String get actionTypeCore => '核心';

  @override
  String get actionTypeFlexibility => '柔軟';

  @override
  String get actionLibrarySectionStrength => '肌力訓練';

  @override
  String get actionLibrarySectionCardio => '有氧訓練';

  @override
  String get actionCardSourceOfficial => '官方';

  @override
  String get actionCardSourceCustom => '自訂';

  @override
  String get actionCardSourceFriend => '好友';

  @override
  String get actionCardUnnamed => '未命名';

  @override
  String actionDurationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get actionAmountKindReps => '次數';

  @override
  String get actionAmountKindWeight => '重量';

  @override
  String get actionAmountKindDistance => '距離';

  @override
  String actionAmountReps(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value 次',
    );
    return '$_temp0';
  }

  @override
  String actionAmountWeight(String value) {
    return '$value kg';
  }

  @override
  String actionAmountDistance(String value) {
    return '$value m';
  }

  @override
  String get actionCardFormAmountInputReps => '次數';

  @override
  String get actionCardFormAmountInputWeight => '重量（kg）';

  @override
  String get actionCardFormAmountInputDistance => '距離（m）';

  @override
  String actionCardFormAmountInputOther(String kind, String unit) {
    return '$kind($unit)';
  }

  @override
  String actionCardFormAmountChipSelected(String kind, String amount) {
    return '$kind $amount';
  }

  @override
  String get actionCardFormAmountConfirm => '確定';

  @override
  String get actionCardFormAmountInvalid => '請輸入大於 0 的數字';

  @override
  String get actionCardNoDecksYet => '還沒有牌組，先到「我的牌組」新增一組';

  @override
  String actionCardAddedToDeck(String deck) {
    return '已加入「$deck」';
  }

  @override
  String actionCardAddToDeckFailed(String error) {
    return '加入失敗：$error';
  }

  @override
  String actionCardDeleteTitle(String name) {
    return '刪除「$name」？';
  }

  @override
  String get actionCardDeleteMessageNoDecks => '這張卡沒有加入任何牌組。此操作無法復原。';

  @override
  String actionCardDeleteMessageInDecks(int count, String decks) {
    return '這張卡也會從 $count 個牌組（$decks）中全部移除。此操作無法復原。';
  }

  @override
  String get actionNameListSeparator => '、';

  @override
  String actionCardDeleted(String name) {
    return '已刪除「$name」';
  }

  @override
  String actionCardDeleteFailed(String error) {
    return '刪除失敗：$error';
  }

  @override
  String actionCardMotionTypeDefault(String type) {
    return '$type預設動作';
  }

  @override
  String get actionCardNotInAnyDeck => '尚未加入任何牌組';

  @override
  String actionCardInDecks(int count, String decks) {
    return '已加入 $count 個牌組：$decks';
  }

  @override
  String get actionCardAddToDeck => '加入牌組';

  @override
  String get actionCardEdit => '編輯卡片';

  @override
  String get actionCardDelete => '刪除這張卡';

  @override
  String get actionCardPickDeckTitle => '要加入哪個牌組？';

  @override
  String actionCardPickDeckAlreadyIn(int count) {
    return '已有 ×$count · 再加一張';
  }

  @override
  String actionDeckCardCount(int count) {
    return '$count 張';
  }

  @override
  String get actionCardCreate => '建立卡片';

  @override
  String get actionCardCreated => '已建立';

  @override
  String get actionLibraryTabCards => '牌庫';

  @override
  String get actionLibraryTabDecks => '我的牌組';

  @override
  String get actionLibraryCreateCardHint => '依你的運動習慣自訂 · 可分享給好友';

  @override
  String get actionLibrarySeeAll => '全部 ›';

  @override
  String get actionDeckNew => '新增牌組';

  @override
  String get actionDeckCreateConfirm => '建立';

  @override
  String actionDeckCreateFailed(String error) {
    return '建立失敗：$error';
  }

  @override
  String actionDeckSetActiveDone(String deck) {
    return '「$deck」已設為目前使用';
  }

  @override
  String get actionDeckRenameTitle => '重新命名牌組';

  @override
  String actionDeckRenameFailed(String error) {
    return '重新命名失敗：$error';
  }

  @override
  String actionDeckDeleteTitle(String deck) {
    return '刪除牌組「$deck」？';
  }

  @override
  String get actionDeckDeleteMessage => '此操作無法復原。';

  @override
  String actionDeckDeleteMessageActiveNext(String next) {
    return '這個牌組正在使用中，刪除後會改用「$next」。此操作無法復原。';
  }

  @override
  String get actionDeckDeleteMessageActiveNone =>
      '這個牌組正在使用中，刪除後將沒有使用中的牌組。此操作無法復原。';

  @override
  String actionDeckDeleted(String deck) {
    return '已刪除「$deck」';
  }

  @override
  String actionDeckDeletedSwitched(String deck, String next) {
    return '已刪除「$deck」· 目前改用 $next';
  }

  @override
  String actionDeckDeleteFailed(String error) {
    return '刪除失敗：$error';
  }

  @override
  String actionCardFormMotionTypeDefault(String type) {
    return '依類型預設（$type）';
  }

  @override
  String get actionCardFormSaveFailed => '儲存失敗，請再試一次。';

  @override
  String get actionCardFormName => '名稱';

  @override
  String get actionCardFormNameHint => '例如：壺鈴擺盪';

  @override
  String get actionCardFormType => '類型';

  @override
  String get actionCardFormMotion => '動作';

  @override
  String get actionCardFormDuration => '時間';

  @override
  String actionCardFormPresetSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String actionCardFormPresetMinutes(int minutes) {
    return '${minutes}min';
  }

  @override
  String get actionCardFormDurationCustom => '自訂';

  @override
  String get actionCardFormDurationCustomLabel => '自訂時間（秒）';

  @override
  String get actionCardFormIntensity => '強度標籤（選填）';

  @override
  String get actionCardFormAmounts => '做多少（選填，可複選）';

  @override
  String get actionCardFormSaveChanges => '儲存變更';

  @override
  String get actionDeckAddCardsTitle => '加入卡片';

  @override
  String get actionDeckAddCardsHint => '同一張卡可以加入多次';

  @override
  String get actionDeckAddCardsFilterAll => '全部';

  @override
  String get actionDeckAddCardsPick => '選擇卡片';

  @override
  String actionDeckAddCardsConfirm(int count) {
    return '加入 $count 張';
  }

  @override
  String get actionDeckAddCardsEmpty => '這個類型還沒有卡片';

  @override
  String actionDeckSaveFailed(String error) {
    return '儲存失敗：$error';
  }

  @override
  String get actionDeckActiveBadge => '使用中';

  @override
  String actionDeckDetailSummary(int count, int minutes) {
    return '$count 張 · 約 $minutes min · 長按拖曳排序';
  }

  @override
  String get actionDeckCardDeleted => '已刪除的卡片';

  @override
  String actionDeckCardOccurrence(int n) {
    return '第 $n 次';
  }

  @override
  String get actionDeckAddCard => '加卡';

  @override
  String get actionDeckListEmpty => '還沒有牌組 — 新增一組，把常練的動作放在一起';

  @override
  String get actionDeckRowEmpty => '空牌組 · 去加第一張卡 ›';

  @override
  String actionDeckSummary(int count, int minutes) {
    return '$count 張 · 約 $minutes min';
  }

  @override
  String get actionDeckMenuSetActive => '設為目前使用';

  @override
  String get actionDeckMenuRename => '重新命名';

  @override
  String get actionDeckMenuDelete => '刪除牌組';

  @override
  String get actionDeckNameLabel => '牌組名稱';

  @override
  String actionDeckNameInvalid(int max) {
    return '名稱須為 1–$max 個字';
  }

  @override
  String get actionDeckSwitcherSeeAll => '查看全部牌組 →';

  @override
  String get actionMotionPickerTitle => '選擇動作';

  @override
  String get actionMotionPickerHint => '小人在房間裡會做這個動作；不選就用該類型的預設動作。';

  @override
  String get actionMotionPickerDefaultSection => '預設';

  @override
  String get actionMotionPickerTypeDefault => '依類型預設';

  @override
  String get actionFanEmpty => '目前的牌組還沒有卡';

  @override
  String actionFanSwipeHint(String card) {
    return '↑ 上滑打出 · $card';
  }

  @override
  String get actionHistoryTitle => '運動紀錄';

  @override
  String get actionHistoryCoachEntry => 'AI 教練';

  @override
  String get actionHistoryLoadFailed => '運動紀錄載入失敗';

  @override
  String get actionHistoryEmptyTitle => '還沒有運動紀錄';

  @override
  String get actionHistoryEmptyBody => '回到房間，打出你的第一張動作卡';

  @override
  String get actionHistoryGoToRoom => '去房間';

  @override
  String get actionHistoryToday => '今天';

  @override
  String get actionHistoryYesterday => '昨天';

  @override
  String get actionHistoryLimitNote => '僅顯示最近 100 筆';

  @override
  String get actionHistoryThisWeek => '本週';

  @override
  String actionHistoryWeekWorkouts(int count) {
    return '$count 次';
  }

  @override
  String get actionTagQuiet => '安靜';

  @override
  String get actionTagDesk => '辦公桌旁';

  @override
  String get actionTagNoSweat => '不流汗';

  @override
  String get actionTagBed => '床上 / 沙發';

  @override
  String get actionTagWalk => '走動';

  @override
  String get actionLibraryFilterEmpty => '沒有同時符合這些條件的卡';

  @override
  String get actionLibraryFilterClear => '清除篩選';

  @override
  String get actionDeckSeedFallback => '我的牌組';

  @override
  String get homeSheetHandleLabel => '今日面板把手';

  @override
  String get homeSheetRecommendationTitle => '今日推薦';

  @override
  String homeSheetRecommendationMeta(String type, int minutes) {
    return '$type · $minutes 分鐘';
  }

  @override
  String get dailyGoalProgressTitle => '今日進度';

  @override
  String dailyGoalValueCards(int current, int target) {
    return '$current / $target 張';
  }

  @override
  String dailyGoalValueMinutes(int current, int target) {
    return '$current / $target 分鐘';
  }

  @override
  String dailyGoalRemainingCards(int count) {
    return '還差 $count 張';
  }

  @override
  String dailyGoalRemainingMinutes(int count) {
    return '還差 $count 分鐘';
  }

  @override
  String get dailyGoalReached => '今日目標已達成';

  @override
  String get dailyGoalStartFromRecommendation => '從今日推薦開始';

  @override
  String get dailyGoalEditTargetTooltip => '調整今日目標';

  @override
  String get dailyGoalTargetTitle => '今日目標';

  @override
  String get dailyGoalTargetHint => '每天沿用，隨時可以再改';

  @override
  String dailyGoalChoiceCards(int count) {
    return '$count 張';
  }

  @override
  String dailyGoalChoiceMinutes(int count) {
    return '$count 分鐘';
  }

  @override
  String get memoFeelEasy => '輕鬆';

  @override
  String get memoFeelOk => '剛好';

  @override
  String get memoFeelHard => '吃力';

  @override
  String get memoJustNowLabel => '剛才';

  @override
  String get memoNotePlaceholder => '寫一句…';

  @override
  String get memoNoteTitle => '寫一句';

  @override
  String get memoNoteLabel => '這次感覺怎麼樣';

  @override
  String get memoNoteTooLong => '太長了';

  @override
  String get memoSaveFailed => '沒有儲存成功，請稍後再試';

  @override
  String get memoDeleteAction => '刪除 memo';

  @override
  String get memoDeleteTitle => '刪除這則 memo?';

  @override
  String get memoDeleteMessage => '運動紀錄會保留，只刪除你記下的感受和文字。';

  @override
  String get memoDeleteFailed => '沒有刪除成功，請稍後再試';

  @override
  String get pushOfferTitle => '夥伴開始運動時通知你？';

  @override
  String pushOfferBodyNewRoomNamed(String room) {
    return '開啟通知，夥伴加入「$room」後開始運動，你會第一時間知道。不會洗版，隨時可以在「我的」裡關閉。';
  }

  @override
  String get pushOfferBodyNewRoom =>
      '開啟通知，夥伴加入房間後開始運動，你會第一時間知道。不會洗版，隨時可以在「我的」裡關閉。';

  @override
  String pushOfferBodyJoinedNamed(String room) {
    return '開啟通知，「$room」裡有人開始運動，你會第一時間知道，一起動起來。不會洗版，隨時可以在「我的」裡關閉。';
  }

  @override
  String get pushOfferBodyJoined =>
      '開啟通知，房間裡有人開始運動，你會第一時間知道，一起動起來。不會洗版，隨時可以在「我的」裡關閉。';

  @override
  String get pushOfferConfirm => '開啟通知';

  @override
  String get pushOfferLater => '以後再說';

  @override
  String get blockActionBlock => '封鎖';

  @override
  String get blockActionBlockSubtitle => '不再看到對方,也不會收到對方的通知';

  @override
  String get blockActionReport => '檢舉';

  @override
  String get blockActionReportSubtitle => '告訴我們發生了什麼事';

  @override
  String get blockActionRemove => '移出房間';

  @override
  String get blockActionRemoveSubtitle => '對方將離開本房間';

  @override
  String blockConfirmTitle(String name) {
    return '封鎖「$name」?';
  }

  @override
  String get blockConfirmEffects => '你將不再看到對方的小人、暱稱和運動狀態,也不會收到對方的通知。對方不會被告知。';

  @override
  String get blockConfirmStillVisible => '對方仍可能在你們共同的房間裡看到你;不想被看到可以退出房間。';

  @override
  String get blockConfirmOwnerHint => '這是對方的房間,你也可以退出這個房間。';

  @override
  String get blockConfirmAlsoReport => '同時檢舉';

  @override
  String get blockConfirmReportNoteHint => '發生了什麼事?(可不填)';

  @override
  String get blockConfirmAlsoRemove => '同時移出本房間';

  @override
  String blockDone(String name) {
    return '已封鎖「$name」';
  }

  @override
  String get blockFailed => '封鎖失敗,請再試一次';

  @override
  String get blockRemovalFailed => '已封鎖,但移出沒有成功,可以在成員管理裡再試';

  @override
  String get blockReportFailed => '已封鎖,但檢舉沒有送出,可以在房間選單裡再檢舉';

  @override
  String blockMembersHiddenRow(int count) {
    return '$count 位已封鎖的使用者';
  }

  @override
  String get blockListTitle => '已封鎖的使用者';

  @override
  String get blockListEmpty => '這裡還沒有人。在房間的成員列表裡可以封鎖某位成員。';

  @override
  String get blockListUnblock => '解除封鎖';

  @override
  String get blockListDeletedUser => '已刪除帳號的使用者';

  @override
  String get blockListUnblockFailed => '解除失敗,請再試一次';

  @override
  String get blockReportAlsoBlock => '同時封鎖此人';

  @override
  String get blockReportReceived => '已收到檢舉,感謝回饋';
}
