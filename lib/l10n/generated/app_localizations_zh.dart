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
  String get authErrorInvalidEmail => '邮箱格式不正确';

  @override
  String get authErrorWrongCredentials => '邮箱或密码错误';

  @override
  String get authErrorEmailInUse => '该邮箱已注册,请直接登录';

  @override
  String get authErrorWeakPassword => '密码太弱,请至少使用 6 位';

  @override
  String get authErrorUserDisabled => '该账号已被停用';

  @override
  String get authErrorTooManyRequests => '尝试次数过多,请稍后再试';

  @override
  String get authErrorNetwork => '网络连接失败,请检查网络后重试';

  @override
  String get profileOnboardingTitle => '你的小人已就位';

  @override
  String get profileOnboardingSubtitle => '起个名字,朋友在房间里认出你';

  @override
  String get profileOnboardingColorLabel => '选个颜色,以后可以改';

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
  String actionCardAddedToDeck(String deck) {
    return '已加入「$deck」';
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
  String get actionCardDeleteFailed => '删除失败,请重试';

  @override
  String actionCardMotionTypeDefault(String type) {
    return '$type原型';
  }

  @override
  String get actionCardEdit => '编辑卡片';

  @override
  String get actionCardDelete => '删除该卡';

  @override
  String actionDeckCardCount(int count) {
    return '$count 张';
  }

  @override
  String get actionCardCreate => '创建卡片';

  @override
  String get actionCardCreated => '已创建';

  @override
  String get actionLibraryTabCards => '卡牌';

  @override
  String get actionLibraryTabDecks => '牌组';

  @override
  String get actionLibraryCreateCardHint => '按你的运动习惯自定义 · 可分享给好友';

  @override
  String get actionLibrarySeeAll => '全部 ›';

  @override
  String get actionDeckNew => '新建牌组';

  @override
  String get actionDeckCreateFailed => '创建失败,请重试';

  @override
  String actionDeckSetActiveDone(String deck) {
    return '已换上「$deck」';
  }

  @override
  String get actionDeckRenameTitle => '重命名牌组';

  @override
  String get actionDeckRenameFailed => '重命名失败,请重试';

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
  String actionDeckDeleted(String deck) {
    return '已删除「$deck」';
  }

  @override
  String actionDeckDeletedSwitched(String deck, String next) {
    return '已删除「$deck」· 当前使用切换为 $next';
  }

  @override
  String get actionDeckDeleteFailed => '删除失败,请重试';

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
  String get actionDeckSaveFailed => '保存失败,请重试';

  @override
  String get actionDeckActiveBadge => '使用中';

  @override
  String get actionDeckCardDeleted => '已删除的卡片';

  @override
  String get actionDeckRowEmpty => '空组 · 去加第一张卡 ›';

  @override
  String get actionDeckMenuSetActive => '设为手牌';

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
  String get actionCardsLoadFailed => '卡片加载失败,请检查网络后重试';

  @override
  String get actionDecksLoadFailed => '牌组加载失败,请检查网络后重试';

  @override
  String get actionDeckSectionMine => '我的牌组';

  @override
  String get actionDeckSectionOfficial => '官方牌组';

  @override
  String get actionDeckMineEmptyHint => '挑一副官方牌组改成自己的,或者从空白开始';

  @override
  String actionDeckTraitMinutes(int minutes) {
    return '约 $minutes 分钟';
  }

  @override
  String get actionDeckTraitSeparator => ' · ';

  @override
  String actionDeckCopyNumbered(String name, int number) {
    return '$name $number';
  }

  @override
  String actionDeckDefaultNumbered(int number) {
    return '我的牌组 $number';
  }

  @override
  String get actionLibrarySourceAll => '全部';

  @override
  String get actionLibrarySourceOfficial => '官方';

  @override
  String get actionLibrarySourceMine => '我做的';

  @override
  String get actionDeckUse => '用这副';

  @override
  String get actionDeckSetAsHand => '设为手牌';

  @override
  String get actionDeckBuild => '组牌';

  @override
  String actionDeckBasedOnOfficial(String deck) {
    return '基于官方「$deck」';
  }

  @override
  String get actionDeckCopiesOfThis => '基于这副的我的牌组';

  @override
  String get actionDeckDetailEmpty => '这副牌组还没有卡';

  @override
  String actionDeckDeleteMessageActiveOfficial(String next) {
    return '该组正在使用中,删除后手牌换成官方牌组「$next」。此操作不可撤销。';
  }

  @override
  String get actionDeckCopyAndEdit => '复制并编辑';

  @override
  String get actionDeckCopyFailed => '复制失败,请重试';

  @override
  String get actionDeckStartTitle => '从哪儿开始?';

  @override
  String get actionDeckStartOfficial => '从官方牌组';

  @override
  String get actionDeckStartOfficialHint => '选一副,复制后随意改';

  @override
  String get actionDeckStartBlank => '空白';

  @override
  String get actionDeckStartBlankHint => '从一张卡都没有开始';

  @override
  String get actionDeckStartCopyHand => '复制当前手牌';

  @override
  String get actionDeckStartPickOfficial => '选一副官方牌组';

  @override
  String get actionCardInMyDecksTitle => '在我的哪些牌组里';

  @override
  String get actionCardNewDeckWithCard => '新建一副并加入';

  @override
  String get actionCardInOfficialDecks => '收录在官方牌组';

  @override
  String get actionCardRemoveFromHand => '从这副牌组拿掉';

  @override
  String actionCardRemovedFromDeck(String deck) {
    return '已从「$deck」拿掉';
  }

  @override
  String get actionDeckBuilderEmpty => '点下面的卡加进这副牌组';

  @override
  String get actionDeckBuilderSlotsHint => '拖动排序 · 点一下拿掉';

  @override
  String get actionDeckBuilderLibraryHint => '点一下加进或拿掉 · 长按看详情';

  @override
  String actionDeckBuilderAdded(String card) {
    return '已加入「$card」';
  }

  @override
  String actionDeckBuilderRemoved(String card) {
    return '已拿掉「$card」';
  }

  @override
  String get actionDeckBuilderMoved => '已调整顺序';

  @override
  String get actionDeckBuilderUndo => '撤销';

  @override
  String get actionDeckTypeMix => '类型比例';

  @override
  String get roomDeckInUseLabel => '正在用';

  @override
  String get roomDeckRecentLabel => '最近用过';

  @override
  String get roomDeckEdit => '编辑';

  @override
  String get roomDeckDetail => '详情';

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
  String get streakLabel => '连胜';

  @override
  String streakCountWeeks(int count) {
    return '连续 $count 周';
  }

  @override
  String get streakStart => '开始连胜';

  @override
  String get streakRestart => '重新开始';

  @override
  String get streakWeekQualified => '本周已算数';

  @override
  String streakWeekDaysToGo(int count) {
    return '本周再动 $count 天就算数';
  }

  @override
  String streakLongestWeeks(int count) {
    return '最长连续 $count 周';
  }

  @override
  String streakWeekProgressSemantics(int days, int target) {
    return '本周 $target 天里已动 $days 天';
  }

  @override
  String get calendarPreviousMonth => '上个月';

  @override
  String get calendarNextMonth => '下个月';

  @override
  String calendarDayCards(String date, int count) {
    return '$date,$count 张';
  }

  @override
  String cheerSheetDoing(String card) {
    return '正在做「$card」';
  }

  @override
  String get cheerRowLabel => '给 TA 加油';

  @override
  String get cheerAlreadySent => '这张卡已经加过油了';

  @override
  String get cheerSendFailed => '没有发出去,请再试一次';

  @override
  String get cheerEmojiClap => '鼓掌';

  @override
  String get cheerEmojiFire => '火';

  @override
  String get cheerEmojiMuscle => '肌肉';

  @override
  String get cheerEmojiHeart => '爱心';

  @override
  String get cheerEmojiStar => '星星';

  @override
  String followAction(String card) {
    return '跟 TA 做「$card」';
  }

  @override
  String followStarted(String name) {
    return '和 $name 一起做';
  }

  @override
  String get followStartFailed => '没有开始,请再试一次';

  @override
  String followNotice(String name) {
    return '$name 跟你一起做';
  }

  @override
  String get inboxTitle => '你不在时';

  @override
  String inboxCheer(String name, String emoji) {
    return '$name 给你加油 $emoji';
  }

  @override
  String inboxFollowCard(String name, String card) {
    return '$name 跟你一起做了「$card」';
  }

  @override
  String inboxFollow(String name) {
    return '$name 跟你一起做了一张';
  }

  @override
  String inboxMore(int count) {
    return '还有 $count 条';
  }

  @override
  String get inboxDismiss => '知道了';

  @override
  String get inboxSomeone => '有人';

  @override
  String get growthStageName1 => '新豆';

  @override
  String get growthStageName2 => '热身';

  @override
  String get growthStageName3 => '上手';

  @override
  String get growthStageName4 => '常客';

  @override
  String get growthStageName5 => '元气';

  @override
  String growthStageLabel(int stage, String name) {
    return '阶段 $stage · $name';
  }

  @override
  String growthStageNumber(int stage) {
    return '阶段 $stage';
  }

  @override
  String growthToNextStage(int count) {
    return '再长 $count 点到下一阶段';
  }

  @override
  String growthToNextStar(int count) {
    return '再长 $count 点得到下一颗星';
  }

  @override
  String growthStars(int count) {
    return '$count 颗星';
  }

  @override
  String growthLevelUp(String label) {
    return '长大了:$label';
  }

  @override
  String get factionStrength => '力量派';

  @override
  String get factionCardio => '有氧派';

  @override
  String get factionCore => '核心派';

  @override
  String get factionFlexibility => '柔韧派';

  @override
  String get factionBalanced => '均衡派';

  @override
  String get bodyColorTitle => '身体颜色';

  @override
  String get bodyColorHint => '朋友在房间里看到的就是这个颜色';

  @override
  String get bodyColorSaveFailed => '没有保存成功,请稍后再试';

  @override
  String get bodyColorWhite => '白';

  @override
  String get bodyColorCoral => '珊瑚';

  @override
  String get bodyColorSun => '暖阳';

  @override
  String get bodyColorSky => '天蓝';

  @override
  String get bodyColorMint => '薄荷';

  @override
  String get bodyColorLilac => '丁香';

  @override
  String get characterAppearance => '外观';

  @override
  String get characterAppearanceUnset => '选一个颜色';

  @override
  String get characterHabit => '习惯动作';

  @override
  String get characterCollection => '图鉴';

  @override
  String characterCollectionValue(int done, int total) {
    return '$done / $total';
  }

  @override
  String get characterHistory => '运动记录';

  @override
  String get characterSettings => '设置';

  @override
  String get masteryTierNew => '新';

  @override
  String get masteryTierHandy => '顺手';

  @override
  String get masteryTierSkilled => '拿手';

  @override
  String get masteryTierSignature => '招牌';

  @override
  String get masteryTierShiny => '闪光';

  @override
  String get masterySectionTitle => '我和这张卡';

  @override
  String get masteryNeverDone => '还没做过';

  @override
  String masteryDoneCount(int count) {
    return '做过 $count 次';
  }

  @override
  String masteryToNext(int count, String tier) {
    return '再 $count 次到「$tier」';
  }

  @override
  String masteryFirstDone(String date) {
    return '第一次:$date';
  }

  @override
  String masteryTogether(int count) {
    return '一起做过 $count 次';
  }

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

  @override
  String get roomConnecting => '正在连接房间…';

  @override
  String get roomConnectionOffline => '网络已断开,恢复后自动重连';

  @override
  String get roomConnectionUnavailable => '实时服务暂不可用,看不到其他人的状态';

  @override
  String get roomSelfName => '你';

  @override
  String roomActivityChip(String name, int minutes) {
    return '$name ${minutes}min';
  }

  @override
  String get roomStateActive => '运动中';

  @override
  String get roomStatePaused => '暂停中';

  @override
  String get roomStateIdle => '挂机';

  @override
  String get roomMemberOffline => '离线';

  @override
  String get roomMemberOnline => '在线';

  @override
  String get roomHudTitle => '当前动作';

  @override
  String roomTopBarCounts(int memberCount, int activeCount) {
    return '$memberCount 人 · $activeCount 人运动中';
  }

  @override
  String get roomTopBarIndexLabel => '房间 ';

  @override
  String get roomOwnerBadge => '房主';

  @override
  String get roomActionEditInfo => '编辑房间信息';

  @override
  String get roomActionEditInfoSubtitle => '名称 · 描述 · 可见性';

  @override
  String get roomActionInvite => '邀请好友';

  @override
  String get roomActionInviteSubtitle => '分享房间链接';

  @override
  String get roomActionManageMembers => '成员管理';

  @override
  String get roomActionManageMembersSubtitle => '查看成员 · 移出成员';

  @override
  String get roomActionDissolve => '解散房间';

  @override
  String get roomActionDissolveSubtitle => '房主无法退出,只能解散 · 不可撤销';

  @override
  String get roomActionMembers => '房间成员';

  @override
  String get roomActionMembersSubtitle => '查看成员 · 在线状态';

  @override
  String get roomActionLeave => '退出房间';

  @override
  String get roomActionLeaveSubtitle => '退出后需重新受邀或输入房间 ID';

  @override
  String get roomActionMute => '静音通知';

  @override
  String get roomActionMuteSubtitle => '伙伴在这里开始运动时不通知我';

  @override
  String get roomActionUnmute => '取消静音';

  @override
  String get roomActionUnmuteSubtitle => '恢复伙伴开始运动的通知';

  @override
  String get roomActionReport => '举报';

  @override
  String get roomActionReportSubtitle => '举报房间内容或成员';

  @override
  String roomMemberCount(int count) {
    return '$count 名成员';
  }

  @override
  String get roomTileJoined => '已加入';

  @override
  String get roomTileView => '查看';

  @override
  String roomShareText(String roomName, String link) {
    return '来 CoFit 一起运动!加入我的房间「$roomName」:$link';
  }

  @override
  String roomCreatedReady(String roomName) {
    return '「$roomName」已就绪';
  }

  @override
  String get roomCreatedHint => '把链接发给朋友,他们一键即可加入';

  @override
  String get roomLinkCopy => '复制';

  @override
  String get roomLinkCopied => '已复制';

  @override
  String get roomCreatedShare => '分享给朋友';

  @override
  String get roomCreatedLater => '先进房间看看';

  @override
  String roomDissolveTitle(String roomName) {
    return '解散「$roomName」?';
  }

  @override
  String get roomDissolveBodyLead => '房间将被删除,全部成员失去访问。此操作';

  @override
  String get roomDissolveBodyEmphasis => '不可撤销';

  @override
  String get roomDissolveBodyTail => '。输入房间名以确认:';

  @override
  String get roomDissolveConfirm => '解散';

  @override
  String roomPlayed(String cardName) {
    return '已打出「$cardName」,开始运动!';
  }

  @override
  String get roomPlayFailed => '打出失败,请重试';

  @override
  String roomPushMuted(String roomName) {
    return '已静音「$roomName」的通知';
  }

  @override
  String roomPushUnmuted(String roomName) {
    return '已恢复「$roomName」的通知';
  }

  @override
  String get roomSettingSaveFailed => '设置保存失败,请重试';

  @override
  String roomDissolved(String roomName) {
    return '已解散「$roomName」';
  }

  @override
  String get roomDissolveFailed => '解散失败,请重试';

  @override
  String roomLeaveTitle(String roomName) {
    return '退出「$roomName」?';
  }

  @override
  String get roomLeaveMessage => '退出后需要重新受邀或输入房间 ID 才能回来。';

  @override
  String roomLeft(String roomName) {
    return '已退出「$roomName」';
  }

  @override
  String get roomLeaveFailed => '退出失败,请重试';

  @override
  String roomGoneDissolvedNamed(String roomName) {
    return '「$roomName」已解散';
  }

  @override
  String get roomGoneDissolved => '该房间已解散';

  @override
  String roomGoneRemovedNamed(String roomName) {
    return '你已被移出「$roomName」';
  }

  @override
  String get roomGoneRemoved => '你已被移出该房间';

  @override
  String get roomFanFocusTitle => '选择下一项';

  @override
  String get roomNoDeck => '未选择牌组';

  @override
  String get roomDeckSheetTitle => '选择牌组';

  @override
  String get roomEmptyTitle => '你的小人已就位';

  @override
  String get roomEmptyBody => '建一间房把链接发给朋友,或者加入一间公开房间,一起打出第一张卡';

  @override
  String get roomCreateAction => '新建房间';

  @override
  String get roomDiscoverAction => '发现公开房间';

  @override
  String get roomHaveInvite => '有邀请链接或房间 ID?';

  @override
  String roomRemoveMemberTitle(String name) {
    return '移出「$name」?';
  }

  @override
  String get roomRemoveMemberMessage => '对方将离开本房间;持有邀请链接或房间 ID 仍可重新加入。';

  @override
  String get roomRemoveMemberConfirm => '移出';

  @override
  String roomRemoveMemberFailed(String name) {
    return '移出「$name」失败,请重试';
  }

  @override
  String get roomMembersTitle => '成员';

  @override
  String roomMembersSummary(int count, int online) {
    return '$count 名成员 · $online 人在线';
  }

  @override
  String roomMemberSelf(String name) {
    return '$name(我)';
  }

  @override
  String get roomJoinFailedNetwork => '加入失败,请检查网络后重试';

  @override
  String get roomPublicBadge => '公开房间';

  @override
  String get roomJoinAndEnter => '加入并进入';

  @override
  String get roomPreviewDismiss => '再看看';

  @override
  String get roomReportTitle => '举报';

  @override
  String roomReportFrom(String roomName) {
    return '来自「$roomName」· 我们会尽快处理,举报内容不会告知对方';
  }

  @override
  String get roomReportTarget => '举报对象';

  @override
  String get roomReportTargetRoom => '房间内容';

  @override
  String get roomReportReasonLabel => '原因';

  @override
  String get roomReportReasonHint => '发生了什么?';

  @override
  String get roomReportReasonRequired => '请填写举报原因';

  @override
  String get roomReportSubmit => '提交举报';

  @override
  String get roomReportFailed => '提交失败,请重试';

  @override
  String get roomEditSaved => '已保存';

  @override
  String get roomEditSaveFailed => '保存失败,请重试。';

  @override
  String get roomNameLabel => '房间名(必填)';

  @override
  String get roomEditDescriptionLabel => '描述(可空)';

  @override
  String get roomVisibilityPublic => '公开';

  @override
  String get roomVisibilityUnlisted => '仅邀请';

  @override
  String get roomCreateIntro => '房间是你和朋友一起运动的地方。建好后你就是房主,可以随时修改这些信息。';

  @override
  String get roomCreateNameHint => '例如:早起拉伸小队';

  @override
  String get roomCreateDescriptionLabel => '简介(可选)';

  @override
  String get roomCreateDescriptionHint => '一起练什么、什么时候练';

  @override
  String get roomCreateVisibilityTitle => '谁能找到这个房间';

  @override
  String get roomCreatePublicSubtitle => '出现在「发现房间」里,任何人都能搜到并直接加入';

  @override
  String get roomCreateUnlistedSubtitle => '不出现在列表里,只有拿到邀请链接或房间 ID 的人能加入';

  @override
  String get roomCreateFailed => '创建失败,请重试';

  @override
  String get roomCreateSubmit => '创建并进入';

  @override
  String get roomJoinedToast => '已加入房间';

  @override
  String roomJoinedNamed(String roomName) {
    return '已加入「$roomName」';
  }

  @override
  String get roomMyRoomsTitle => '我的房间';

  @override
  String get roomNewShort => '新建';

  @override
  String get roomHaveIdLead => '有邀请链接或房间 ID? ';

  @override
  String get roomHaveIdAction => '粘贴或输入加入';

  @override
  String get roomTileDissolved => '房间已解散';

  @override
  String roomTileRemoved(String roomName) {
    return '已被移出「$roomName」';
  }

  @override
  String get roomTileTapToRemove => '点按移除';

  @override
  String roomTileActive(int active, int online) {
    return '$active 人正在运动 · $online 人在线';
  }

  @override
  String get roomTileNobodyOnline => '暂无人在线';

  @override
  String roomTileNobodyActive(int online) {
    return '暂无人运动 · $online 人在线';
  }

  @override
  String get roomTileCurrent => '当前';

  @override
  String get roomTileEnter => '进入';

  @override
  String get roomMyRoomsEmptyTitle => '还没有加入任何房间';

  @override
  String get roomMyRoomsEmptyBody => '新建一间,逛逛公开房间,或点开朋友发来的邀请链接';

  @override
  String get roomManualJoinButton => '用邀请链接或房间 ID 加入';

  @override
  String get roomManualJoinTitle => '粘贴邀请链接或输入房间 ID';

  @override
  String get roomIdLabel => '邀请链接或房间 ID';

  @override
  String get roomIdRequired => '请输入邀请链接或房间 ID';

  @override
  String get roomJoin => '加入';

  @override
  String get roomJoinFailed => '加入失败,请检查房间 ID 后重试';

  @override
  String get roomDiscoverTitle => '发现房间';

  @override
  String get roomDiscoverSearchHint => '搜索房间名或简介';

  @override
  String get roomDiscoverClear => '清空';

  @override
  String get roomDiscoverLoadFailed => '加载失败';

  @override
  String get roomDiscoverLoadFailedBody => '请检查网络后重试';

  @override
  String get roomDiscoverEmptyTitle => '暂时还没有公开房间';

  @override
  String get roomDiscoverEmptyBody => '新建一间公开房间,让大家来一起练';

  @override
  String get roomDiscoverNoMatchTitle => '没有找到匹配的房间';

  @override
  String get roomDiscoverNoMatchBody => '换个关键词,或者自己建一间';

  @override
  String weekGarlandLabel(int count, int remaining) {
    return '本周灯串:已点亮 $count 盏,到下一段还差 $remaining 盏';
  }

  @override
  String weekGarlandLabelAllLit(int count) {
    return '本周灯串:全部点亮了,一共 $count 盏';
  }

  @override
  String get weekGarlandLabelEmpty => '本周灯串:还没有人点灯';

  @override
  String get weekSheetTitle => '本周灯串';

  @override
  String get weekSheetEmpty => '这周还没有人点灯。完成一张卡,点亮第一盏。';

  @override
  String weekSheetProgress(int count, int remaining) {
    return '已点亮 $count 盏,到下一段还差 $remaining 盏';
  }

  @override
  String weekSheetAllLit(int count) {
    return '全部点亮了,这周一共 $count 盏';
  }

  @override
  String get weekSheetHow => '房间里每个人完成一张卡,就点亮一盏,颜色是 TA 的身体色。每周重新开始。';

  @override
  String weekSegment(int index, int target) {
    return '第 $index 段 · $target 盏';
  }

  @override
  String weekSegmentReward(int amount) {
    return '各 +$amount 汗滴';
  }

  @override
  String get weekPostcardTitle => '上周的明信片';

  @override
  String weekPostcardLine(int count, int segments) {
    return '一起点亮了 $count 盏,亮到第 $segments 段';
  }

  @override
  String get weekPostcardShare => '分享';

  @override
  String weekPostcardShareText(String room, int count, String link) {
    return '上周我们在 CoFit 的「$room」一起点亮了 $count 盏灯。来一起动一动:$link';
  }

  @override
  String get weekAlbumTitle => '贴纸';

  @override
  String weekStickerLabel(String date) {
    return '$date 那一周的贴纸';
  }

  @override
  String weekStickerGoldLabel(String date) {
    return '$date 那一周的金色贴纸';
  }

  @override
  String weekGoldWeeks(int count) {
    return '全部点亮过 $count 周';
  }

  @override
  String get sweatName => '汗滴';

  @override
  String get sweatSheetHow =>
      '完成卡片就有汗滴:每天前几张给得最多,和朋友一起做再多一点。房间的本周灯串每亮一段,点过灯的人也各有一份。';

  @override
  String get sweatSheetUse => '可以用它给房间里的朋友送一件小东西:点 TA 的小人。';

  @override
  String giftRowLabel(int price) {
    return '送个小东西 · $price 汗滴';
  }

  @override
  String giftBalance(int count) {
    return '你有 $count';
  }

  @override
  String get giftNotEnough => '汗滴还不够';

  @override
  String giftSent(String name, String gift) {
    return '给 $name 留了 $gift';
  }

  @override
  String get giftAlreadySent => '今天已经给 TA 送过了';

  @override
  String get giftSendFailed => '没送出去,稍后再试';

  @override
  String get giftWater => '一杯喝的';

  @override
  String get giftTowel => '毛巾';

  @override
  String get giftFlower => '小花';

  @override
  String get giftSnack => '饭团';

  @override
  String giftInboxLine(String name, String gift) {
    return '$name 给你留了 $gift';
  }

  @override
  String get inviteTitle => '收到房间邀请';

  @override
  String get inviteRoomNotFound => '房间不存在或已解散';

  @override
  String get inviteLinkInvalid => '邀请链接无效或已过期';

  @override
  String get inviteResolveFailed => '邀请解析失败,请检查网络后重试。';

  @override
  String get inviteJoinFailed => '加入失败,请重试';

  @override
  String get inviteGotIt => '知道了';

  @override
  String get inviteEnterRoom => '进入房间';

  @override
  String get inviteJoinRoom => '加入房间';

  @override
  String get inviteNotNow => '暂不';

  @override
  String get invitePasteTitle => '有邀请链接吗?';

  @override
  String get invitePasteBody => '朋友发来了邀请的话,粘贴到这里就行,整段文字也可以。';

  @override
  String get invitePasteFieldLabel => '邀请链接';

  @override
  String get invitePasteFromClipboard => '粘贴';

  @override
  String get invitePasteOpen => '打开邀请';

  @override
  String get invitePasteSkip => '跳过';

  @override
  String get invitePasteNotFound => '没有找到邀请链接。可以改一下再试,或者跳过。';

  @override
  String get invitePasteClipboardEmpty => '剪贴板里没有内容';

  @override
  String get appUpdateRequiredTitle => '请更新 CoFit';

  @override
  String get appUpdateRequiredBody =>
      '这个版本的 CoFit 已经不能继续使用了。请到 App Store 更新到最新版本。';

  @override
  String get appUpdateAction => '去更新';

  @override
  String get appUpdateRecommendedTitle => '有新版本了';

  @override
  String get appUpdateRecommendedBody => '最新版本的 CoFit 修复了一些问题,也有改进,建议更新。';

  @override
  String get appUpdateLater => '以后再说';

  @override
  String get appUpdateStoreOpenFailed =>
      '打不开 App Store,请在 App Store 里手动更新 CoFit。';

  @override
  String get appNoticeDetails => '查看详情';

  @override
  String get appNoticeOpenFailed => '打不开这个网页。';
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
  String get authErrorInvalidEmail => '電子郵件格式不正確';

  @override
  String get authErrorWrongCredentials => '電子郵件或密碼錯誤';

  @override
  String get authErrorEmailInUse => '這個電子郵件已註冊,請直接登入';

  @override
  String get authErrorWeakPassword => '密碼強度不足,請至少使用 6 個字元';

  @override
  String get authErrorUserDisabled => '這個帳號已被停用';

  @override
  String get authErrorTooManyRequests => '嘗試次數過多,請稍後再試';

  @override
  String get authErrorNetwork => '網路連線失敗,請檢查網路後再試一次';

  @override
  String get profileOnboardingTitle => '你的小人已就位';

  @override
  String get profileOnboardingSubtitle => '取個名字，讓朋友在房間裡認出你';

  @override
  String get profileOnboardingColorLabel => '選個顏色，之後可以改';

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
  String actionCardAddedToDeck(String deck) {
    return '已加入「$deck」';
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
  String get actionCardDeleteFailed => '刪除失敗,請再試一次';

  @override
  String actionCardMotionTypeDefault(String type) {
    return '$type預設動作';
  }

  @override
  String get actionCardEdit => '編輯卡片';

  @override
  String get actionCardDelete => '刪除這張卡';

  @override
  String actionDeckCardCount(int count) {
    return '$count 張';
  }

  @override
  String get actionCardCreate => '建立卡片';

  @override
  String get actionCardCreated => '已建立';

  @override
  String get actionLibraryTabCards => '卡牌';

  @override
  String get actionLibraryTabDecks => '牌組';

  @override
  String get actionLibraryCreateCardHint => '依你的運動習慣自訂 · 可分享給好友';

  @override
  String get actionLibrarySeeAll => '全部 ›';

  @override
  String get actionDeckNew => '新增牌組';

  @override
  String get actionDeckCreateFailed => '建立失敗,請再試一次';

  @override
  String actionDeckSetActiveDone(String deck) {
    return '已換上「$deck」';
  }

  @override
  String get actionDeckRenameTitle => '重新命名牌組';

  @override
  String get actionDeckRenameFailed => '重新命名失敗,請再試一次';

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
  String actionDeckDeleted(String deck) {
    return '已刪除「$deck」';
  }

  @override
  String actionDeckDeletedSwitched(String deck, String next) {
    return '已刪除「$deck」· 目前改用 $next';
  }

  @override
  String get actionDeckDeleteFailed => '刪除失敗,請再試一次';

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
  String get actionDeckSaveFailed => '儲存失敗,請再試一次';

  @override
  String get actionDeckActiveBadge => '使用中';

  @override
  String get actionDeckCardDeleted => '已刪除的卡片';

  @override
  String get actionDeckRowEmpty => '空牌組 · 去加第一張卡 ›';

  @override
  String get actionDeckMenuSetActive => '設為手牌';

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
  String get actionCardsLoadFailed => '卡片載入失敗,請檢查網路後再試一次';

  @override
  String get actionDecksLoadFailed => '牌組載入失敗,請檢查網路後再試一次';

  @override
  String get actionDeckSectionMine => '我的牌組';

  @override
  String get actionDeckSectionOfficial => '官方牌組';

  @override
  String get actionDeckMineEmptyHint => '挑一副官方牌組改成自己的,或者從空白開始';

  @override
  String actionDeckTraitMinutes(int minutes) {
    return '約 $minutes 分鐘';
  }

  @override
  String get actionDeckTraitSeparator => ' · ';

  @override
  String actionDeckCopyNumbered(String name, int number) {
    return '$name $number';
  }

  @override
  String actionDeckDefaultNumbered(int number) {
    return '我的牌組 $number';
  }

  @override
  String get actionLibrarySourceAll => '全部';

  @override
  String get actionLibrarySourceOfficial => '官方';

  @override
  String get actionLibrarySourceMine => '我做的';

  @override
  String get actionDeckUse => '用這副';

  @override
  String get actionDeckSetAsHand => '設為手牌';

  @override
  String get actionDeckBuild => '組牌';

  @override
  String actionDeckBasedOnOfficial(String deck) {
    return '基於官方「$deck」';
  }

  @override
  String get actionDeckCopiesOfThis => '基於這副的我的牌組';

  @override
  String get actionDeckDetailEmpty => '這副牌組還沒有卡';

  @override
  String actionDeckDeleteMessageActiveOfficial(String next) {
    return '這個牌組正在使用中,刪除後手牌會換成官方牌組「$next」。此操作無法復原。';
  }

  @override
  String get actionDeckCopyAndEdit => '複製並編輯';

  @override
  String get actionDeckCopyFailed => '複製失敗,請再試一次';

  @override
  String get actionDeckStartTitle => '從哪裡開始?';

  @override
  String get actionDeckStartOfficial => '從官方牌組';

  @override
  String get actionDeckStartOfficialHint => '選一副,複製後隨意改';

  @override
  String get actionDeckStartBlank => '空白';

  @override
  String get actionDeckStartBlankHint => '從一張卡都沒有開始';

  @override
  String get actionDeckStartCopyHand => '複製目前手牌';

  @override
  String get actionDeckStartPickOfficial => '選一副官方牌組';

  @override
  String get actionCardInMyDecksTitle => '在我的哪些牌組裡';

  @override
  String get actionCardNewDeckWithCard => '新建一副並加入';

  @override
  String get actionCardInOfficialDecks => '收錄在官方牌組';

  @override
  String get actionCardRemoveFromHand => '從這副牌組拿掉';

  @override
  String actionCardRemovedFromDeck(String deck) {
    return '已從「$deck」拿掉';
  }

  @override
  String get actionDeckBuilderEmpty => '點下面的卡加進這副牌組';

  @override
  String get actionDeckBuilderSlotsHint => '拖動排序 · 點一下拿掉';

  @override
  String get actionDeckBuilderLibraryHint => '點一下加進或拿掉 · 長按看詳情';

  @override
  String actionDeckBuilderAdded(String card) {
    return '已加入「$card」';
  }

  @override
  String actionDeckBuilderRemoved(String card) {
    return '已拿掉「$card」';
  }

  @override
  String get actionDeckBuilderMoved => '已調整順序';

  @override
  String get actionDeckBuilderUndo => '復原';

  @override
  String get actionDeckTypeMix => '類型比例';

  @override
  String get roomDeckInUseLabel => '正在用';

  @override
  String get roomDeckRecentLabel => '最近用過';

  @override
  String get roomDeckEdit => '編輯';

  @override
  String get roomDeckDetail => '詳情';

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
  String get streakLabel => '連勝';

  @override
  String streakCountWeeks(int count) {
    return '連續 $count 週';
  }

  @override
  String get streakStart => '開始連勝';

  @override
  String get streakRestart => '重新開始';

  @override
  String get streakWeekQualified => '本週已算數';

  @override
  String streakWeekDaysToGo(int count) {
    return '本週再動 $count 天就算數';
  }

  @override
  String streakLongestWeeks(int count) {
    return '最長連續 $count 週';
  }

  @override
  String streakWeekProgressSemantics(int days, int target) {
    return '本週 $target 天裡已動 $days 天';
  }

  @override
  String get calendarPreviousMonth => '上個月';

  @override
  String get calendarNextMonth => '下個月';

  @override
  String calendarDayCards(String date, int count) {
    return '$date,$count 張';
  }

  @override
  String cheerSheetDoing(String card) {
    return '正在做「$card」';
  }

  @override
  String get cheerRowLabel => '給 TA 加油';

  @override
  String get cheerAlreadySent => '這張卡已經加過油了';

  @override
  String get cheerSendFailed => '沒有發出去,請再試一次';

  @override
  String get cheerEmojiClap => '鼓掌';

  @override
  String get cheerEmojiFire => '火';

  @override
  String get cheerEmojiMuscle => '肌肉';

  @override
  String get cheerEmojiHeart => '愛心';

  @override
  String get cheerEmojiStar => '星星';

  @override
  String followAction(String card) {
    return '跟 TA 做「$card」';
  }

  @override
  String followStarted(String name) {
    return '和 $name 一起做';
  }

  @override
  String get followStartFailed => '沒有開始,請再試一次';

  @override
  String followNotice(String name) {
    return '$name 跟你一起做';
  }

  @override
  String get inboxTitle => '你不在時';

  @override
  String inboxCheer(String name, String emoji) {
    return '$name 給你加油 $emoji';
  }

  @override
  String inboxFollowCard(String name, String card) {
    return '$name 跟你一起做了「$card」';
  }

  @override
  String inboxFollow(String name) {
    return '$name 跟你一起做了一張';
  }

  @override
  String inboxMore(int count) {
    return '還有 $count 則';
  }

  @override
  String get inboxDismiss => '知道了';

  @override
  String get inboxSomeone => '有人';

  @override
  String get growthStageName1 => '新豆';

  @override
  String get growthStageName2 => '熱身';

  @override
  String get growthStageName3 => '上手';

  @override
  String get growthStageName4 => '常客';

  @override
  String get growthStageName5 => '元氣';

  @override
  String growthStageLabel(int stage, String name) {
    return '階段 $stage · $name';
  }

  @override
  String growthStageNumber(int stage) {
    return '階段 $stage';
  }

  @override
  String growthToNextStage(int count) {
    return '再長 $count 點到下一階段';
  }

  @override
  String growthToNextStar(int count) {
    return '再長 $count 點得到下一顆星';
  }

  @override
  String growthStars(int count) {
    return '$count 顆星';
  }

  @override
  String growthLevelUp(String label) {
    return '長大了:$label';
  }

  @override
  String get factionStrength => '力量派';

  @override
  String get factionCardio => '有氧派';

  @override
  String get factionCore => '核心派';

  @override
  String get factionFlexibility => '柔韌派';

  @override
  String get factionBalanced => '均衡派';

  @override
  String get bodyColorTitle => '身體顏色';

  @override
  String get bodyColorHint => '朋友在房間裡看到的就是這個顏色';

  @override
  String get bodyColorSaveFailed => '沒有儲存成功,請稍後再試';

  @override
  String get bodyColorWhite => '白';

  @override
  String get bodyColorCoral => '珊瑚';

  @override
  String get bodyColorSun => '暖陽';

  @override
  String get bodyColorSky => '天藍';

  @override
  String get bodyColorMint => '薄荷';

  @override
  String get bodyColorLilac => '丁香';

  @override
  String get characterAppearance => '外觀';

  @override
  String get characterAppearanceUnset => '選一個顏色';

  @override
  String get characterHabit => '習慣動作';

  @override
  String get characterCollection => '圖鑑';

  @override
  String characterCollectionValue(int done, int total) {
    return '$done / $total';
  }

  @override
  String get characterHistory => '運動紀錄';

  @override
  String get characterSettings => '設定';

  @override
  String get masteryTierNew => '新';

  @override
  String get masteryTierHandy => '順手';

  @override
  String get masteryTierSkilled => '拿手';

  @override
  String get masteryTierSignature => '招牌';

  @override
  String get masteryTierShiny => '閃光';

  @override
  String get masterySectionTitle => '我和這張卡';

  @override
  String get masteryNeverDone => '還沒做過';

  @override
  String masteryDoneCount(int count) {
    return '做過 $count 次';
  }

  @override
  String masteryToNext(int count, String tier) {
    return '再 $count 次到「$tier」';
  }

  @override
  String masteryFirstDone(String date) {
    return '第一次:$date';
  }

  @override
  String masteryTogether(int count) {
    return '一起做過 $count 次';
  }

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

  @override
  String get roomConnecting => '正在連線到房間…';

  @override
  String get roomConnectionOffline => '網路已中斷,恢復後會自動重新連線';

  @override
  String get roomConnectionUnavailable => '即時服務暫時無法使用,看不到其他人的狀態';

  @override
  String get roomSelfName => '你';

  @override
  String roomActivityChip(String name, int minutes) {
    return '$name ${minutes}min';
  }

  @override
  String get roomStateActive => '運動中';

  @override
  String get roomStatePaused => '暫停中';

  @override
  String get roomStateIdle => '待機';

  @override
  String get roomMemberOffline => '離線';

  @override
  String get roomMemberOnline => '在線';

  @override
  String get roomHudTitle => '目前動作';

  @override
  String roomTopBarCounts(int memberCount, int activeCount) {
    return '$memberCount 人 · $activeCount 人運動中';
  }

  @override
  String get roomTopBarIndexLabel => '房間 ';

  @override
  String get roomOwnerBadge => '房主';

  @override
  String get roomActionEditInfo => '編輯房間資訊';

  @override
  String get roomActionEditInfoSubtitle => '名稱 · 描述 · 可見範圍';

  @override
  String get roomActionInvite => '邀請好友';

  @override
  String get roomActionInviteSubtitle => '分享房間連結';

  @override
  String get roomActionManageMembers => '成員管理';

  @override
  String get roomActionManageMembersSubtitle => '查看成員 · 移出成員';

  @override
  String get roomActionDissolve => '解散房間';

  @override
  String get roomActionDissolveSubtitle => '房主無法退出,只能解散 · 無法復原';

  @override
  String get roomActionMembers => '房間成員';

  @override
  String get roomActionMembersSubtitle => '查看成員 · 線上狀態';

  @override
  String get roomActionLeave => '退出房間';

  @override
  String get roomActionLeaveSubtitle => '退出後需要重新受邀或輸入房間 ID';

  @override
  String get roomActionMute => '靜音通知';

  @override
  String get roomActionMuteSubtitle => '夥伴在這裡開始運動時不通知我';

  @override
  String get roomActionUnmute => '取消靜音';

  @override
  String get roomActionUnmuteSubtitle => '恢復夥伴開始運動的通知';

  @override
  String get roomActionReport => '檢舉';

  @override
  String get roomActionReportSubtitle => '檢舉房間內容或成員';

  @override
  String roomMemberCount(int count) {
    return '$count 名成員';
  }

  @override
  String get roomTileJoined => '已加入';

  @override
  String get roomTileView => '查看';

  @override
  String roomShareText(String roomName, String link) {
    return '來 CoFit 一起運動!加入我的房間「$roomName」:$link';
  }

  @override
  String roomCreatedReady(String roomName) {
    return '「$roomName」已準備好';
  }

  @override
  String get roomCreatedHint => '把連結傳給朋友,他們一鍵就能加入';

  @override
  String get roomLinkCopy => '複製';

  @override
  String get roomLinkCopied => '已複製';

  @override
  String get roomCreatedShare => '分享給朋友';

  @override
  String get roomCreatedLater => '先進房間看看';

  @override
  String roomDissolveTitle(String roomName) {
    return '解散「$roomName」?';
  }

  @override
  String get roomDissolveBodyLead => '房間將被刪除,所有成員都無法再進入。此操作';

  @override
  String get roomDissolveBodyEmphasis => '無法復原';

  @override
  String get roomDissolveBodyTail => '。請輸入房間名稱以確認:';

  @override
  String get roomDissolveConfirm => '解散';

  @override
  String roomPlayed(String cardName) {
    return '已打出「$cardName」,開始運動!';
  }

  @override
  String get roomPlayFailed => '打出失敗,請再試一次';

  @override
  String roomPushMuted(String roomName) {
    return '已將「$roomName」的通知靜音';
  }

  @override
  String roomPushUnmuted(String roomName) {
    return '已恢復「$roomName」的通知';
  }

  @override
  String get roomSettingSaveFailed => '設定儲存失敗,請再試一次';

  @override
  String roomDissolved(String roomName) {
    return '已解散「$roomName」';
  }

  @override
  String get roomDissolveFailed => '解散失敗,請再試一次';

  @override
  String roomLeaveTitle(String roomName) {
    return '退出「$roomName」?';
  }

  @override
  String get roomLeaveMessage => '退出後需要重新受邀或輸入房間 ID 才能回來。';

  @override
  String roomLeft(String roomName) {
    return '已退出「$roomName」';
  }

  @override
  String get roomLeaveFailed => '退出失敗,請再試一次';

  @override
  String roomGoneDissolvedNamed(String roomName) {
    return '「$roomName」已解散';
  }

  @override
  String get roomGoneDissolved => '該房間已解散';

  @override
  String roomGoneRemovedNamed(String roomName) {
    return '你已被移出「$roomName」';
  }

  @override
  String get roomGoneRemoved => '你已被移出該房間';

  @override
  String get roomFanFocusTitle => '選擇下一項';

  @override
  String get roomNoDeck => '未選擇牌組';

  @override
  String get roomDeckSheetTitle => '選擇牌組';

  @override
  String get roomEmptyTitle => '你的小人已就位';

  @override
  String get roomEmptyBody => '建立一間房間把連結傳給朋友,或加入一間公開房間,一起打出第一張卡';

  @override
  String get roomCreateAction => '建立房間';

  @override
  String get roomDiscoverAction => '探索公開房間';

  @override
  String get roomHaveInvite => '有邀請連結或房間 ID?';

  @override
  String roomRemoveMemberTitle(String name) {
    return '移出「$name」?';
  }

  @override
  String get roomRemoveMemberMessage => '對方將離開這個房間;持有邀請連結或房間 ID 仍可重新加入。';

  @override
  String get roomRemoveMemberConfirm => '移出';

  @override
  String roomRemoveMemberFailed(String name) {
    return '移出「$name」失敗,請再試一次';
  }

  @override
  String get roomMembersTitle => '成員';

  @override
  String roomMembersSummary(int count, int online) {
    return '$count 名成員 · $online 人在線';
  }

  @override
  String roomMemberSelf(String name) {
    return '$name(我)';
  }

  @override
  String get roomJoinFailedNetwork => '加入失敗,請檢查網路後再試一次';

  @override
  String get roomPublicBadge => '公開房間';

  @override
  String get roomJoinAndEnter => '加入並進入';

  @override
  String get roomPreviewDismiss => '再看看';

  @override
  String get roomReportTitle => '檢舉';

  @override
  String roomReportFrom(String roomName) {
    return '來自「$roomName」· 我們會盡快處理,檢舉內容不會告知對方';
  }

  @override
  String get roomReportTarget => '檢舉對象';

  @override
  String get roomReportTargetRoom => '房間內容';

  @override
  String get roomReportReasonLabel => '原因';

  @override
  String get roomReportReasonHint => '發生了什麼事?';

  @override
  String get roomReportReasonRequired => '請填寫檢舉原因';

  @override
  String get roomReportSubmit => '送出檢舉';

  @override
  String get roomReportFailed => '送出失敗,請再試一次';

  @override
  String get roomEditSaved => '已儲存';

  @override
  String get roomEditSaveFailed => '儲存失敗,請再試一次。';

  @override
  String get roomNameLabel => '房間名稱(必填)';

  @override
  String get roomEditDescriptionLabel => '描述(可留空)';

  @override
  String get roomVisibilityPublic => '公開';

  @override
  String get roomVisibilityUnlisted => '僅限邀請';

  @override
  String get roomCreateIntro => '房間是你和朋友一起運動的地方。建立後你就是房主,可以隨時修改這些資訊。';

  @override
  String get roomCreateNameHint => '例如:早起伸展小隊';

  @override
  String get roomCreateDescriptionLabel => '簡介(選填)';

  @override
  String get roomCreateDescriptionHint => '一起練什麼、什麼時候練';

  @override
  String get roomCreateVisibilityTitle => '誰能找到這個房間';

  @override
  String get roomCreatePublicSubtitle => '會出現在「探索房間」裡,任何人都能搜尋到並直接加入';

  @override
  String get roomCreateUnlistedSubtitle => '不會出現在列表中,只有拿到邀請連結或房間 ID 的人能加入';

  @override
  String get roomCreateFailed => '建立失敗,請再試一次';

  @override
  String get roomCreateSubmit => '建立並進入';

  @override
  String get roomJoinedToast => '已加入房間';

  @override
  String roomJoinedNamed(String roomName) {
    return '已加入「$roomName」';
  }

  @override
  String get roomMyRoomsTitle => '我的房間';

  @override
  String get roomNewShort => '新增';

  @override
  String get roomHaveIdLead => '有邀請連結或房間 ID? ';

  @override
  String get roomHaveIdAction => '貼上或輸入加入';

  @override
  String get roomTileDissolved => '房間已解散';

  @override
  String roomTileRemoved(String roomName) {
    return '已被移出「$roomName」';
  }

  @override
  String get roomTileTapToRemove => '點一下移除';

  @override
  String roomTileActive(int active, int online) {
    return '$active 人正在運動 · $online 人在線';
  }

  @override
  String get roomTileNobodyOnline => '目前沒有人在線';

  @override
  String roomTileNobodyActive(int online) {
    return '目前沒有人在運動 · $online 人在線';
  }

  @override
  String get roomTileCurrent => '目前';

  @override
  String get roomTileEnter => '進入';

  @override
  String get roomMyRoomsEmptyTitle => '還沒有加入任何房間';

  @override
  String get roomMyRoomsEmptyBody => '建立一間、逛逛公開房間,或點開朋友傳來的邀請連結';

  @override
  String get roomManualJoinButton => '用邀請連結或房間 ID 加入';

  @override
  String get roomManualJoinTitle => '貼上邀請連結或輸入房間 ID';

  @override
  String get roomIdLabel => '邀請連結或房間 ID';

  @override
  String get roomIdRequired => '請輸入邀請連結或房間 ID';

  @override
  String get roomJoin => '加入';

  @override
  String get roomJoinFailed => '加入失敗,請確認房間 ID 後再試一次';

  @override
  String get roomDiscoverTitle => '探索房間';

  @override
  String get roomDiscoverSearchHint => '搜尋房間名稱或簡介';

  @override
  String get roomDiscoverClear => '清除';

  @override
  String get roomDiscoverLoadFailed => '載入失敗';

  @override
  String get roomDiscoverLoadFailedBody => '請檢查網路後再試一次';

  @override
  String get roomDiscoverEmptyTitle => '目前還沒有公開房間';

  @override
  String get roomDiscoverEmptyBody => '建立一間公開房間,讓大家一起來練';

  @override
  String get roomDiscoverNoMatchTitle => '找不到符合的房間';

  @override
  String get roomDiscoverNoMatchBody => '換個關鍵字,或自己建立一間';

  @override
  String weekGarlandLabel(int count, int remaining) {
    return '本週燈串:已點亮 $count 盞,到下一段還差 $remaining 盞';
  }

  @override
  String weekGarlandLabelAllLit(int count) {
    return '本週燈串:全部點亮了,一共 $count 盞';
  }

  @override
  String get weekGarlandLabelEmpty => '本週燈串:還沒有人點燈';

  @override
  String get weekSheetTitle => '本週燈串';

  @override
  String get weekSheetEmpty => '這週還沒有人點燈。完成一張卡,點亮第一盞。';

  @override
  String weekSheetProgress(int count, int remaining) {
    return '已點亮 $count 盞,到下一段還差 $remaining 盞';
  }

  @override
  String weekSheetAllLit(int count) {
    return '全部點亮了,這週一共 $count 盞';
  }

  @override
  String get weekSheetHow => '房間裡每個人完成一張卡,就點亮一盞,顏色是 TA 的身體色。每週重新開始。';

  @override
  String weekSegment(int index, int target) {
    return '第 $index 段 · $target 盞';
  }

  @override
  String weekSegmentReward(int amount) {
    return '各 +$amount 汗滴';
  }

  @override
  String get weekPostcardTitle => '上週的明信片';

  @override
  String weekPostcardLine(int count, int segments) {
    return '一起點亮了 $count 盞,亮到第 $segments 段';
  }

  @override
  String get weekPostcardShare => '分享';

  @override
  String weekPostcardShareText(String room, int count, String link) {
    return '上週我們在 CoFit 的「$room」一起點亮了 $count 盞燈。來一起動一動:$link';
  }

  @override
  String get weekAlbumTitle => '貼紙';

  @override
  String weekStickerLabel(String date) {
    return '$date 那一週的貼紙';
  }

  @override
  String weekStickerGoldLabel(String date) {
    return '$date 那一週的金色貼紙';
  }

  @override
  String weekGoldWeeks(int count) {
    return '全部點亮過 $count 週';
  }

  @override
  String get sweatName => '汗滴';

  @override
  String get sweatSheetHow =>
      '完成卡片就有汗滴:每天前幾張給得最多,和朋友一起做再多一點。房間的本週燈串每亮一段,點過燈的人也各有一份。';

  @override
  String get sweatSheetUse => '可以用它給房間裡的朋友送一件小東西:點 TA 的小人。';

  @override
  String giftRowLabel(int price) {
    return '送個小東西 · $price 汗滴';
  }

  @override
  String giftBalance(int count) {
    return '你有 $count';
  }

  @override
  String get giftNotEnough => '汗滴還不夠';

  @override
  String giftSent(String name, String gift) {
    return '給 $name 留了 $gift';
  }

  @override
  String get giftAlreadySent => '今天已經給 TA 送過了';

  @override
  String get giftSendFailed => '沒送出去,稍後再試';

  @override
  String get giftWater => '一杯喝的';

  @override
  String get giftTowel => '毛巾';

  @override
  String get giftFlower => '小花';

  @override
  String get giftSnack => '飯糰';

  @override
  String giftInboxLine(String name, String gift) {
    return '$name 給你留了 $gift';
  }

  @override
  String get inviteTitle => '收到房間邀請';

  @override
  String get inviteRoomNotFound => '房間不存在或已解散';

  @override
  String get inviteLinkInvalid => '邀請連結無效或已過期';

  @override
  String get inviteResolveFailed => '無法讀取邀請,請檢查網路後再試一次。';

  @override
  String get inviteJoinFailed => '加入失敗,請再試一次';

  @override
  String get inviteGotIt => '知道了';

  @override
  String get inviteEnterRoom => '進入房間';

  @override
  String get inviteJoinRoom => '加入房間';

  @override
  String get inviteNotNow => '暫不';

  @override
  String get invitePasteTitle => '有邀請連結嗎?';

  @override
  String get invitePasteBody => '朋友傳來了邀請的話,貼到這裡就行,整段文字也可以。';

  @override
  String get invitePasteFieldLabel => '邀請連結';

  @override
  String get invitePasteFromClipboard => '貼上';

  @override
  String get invitePasteOpen => '打開邀請';

  @override
  String get invitePasteSkip => '跳過';

  @override
  String get invitePasteNotFound => '沒有找到邀請連結。可以改一下再試,或者跳過。';

  @override
  String get invitePasteClipboardEmpty => '剪貼簿裡沒有內容';

  @override
  String get appUpdateRequiredTitle => '請更新 CoFit';

  @override
  String get appUpdateRequiredBody =>
      '這個版本的 CoFit 已經無法繼續使用。請到 App Store 更新到最新版本。';

  @override
  String get appUpdateAction => '去更新';

  @override
  String get appUpdateRecommendedTitle => '有新版本了';

  @override
  String get appUpdateRecommendedBody => '最新版本的 CoFit 修正了一些問題,也有改進,建議更新。';

  @override
  String get appUpdateLater => '以後再說';

  @override
  String get appUpdateStoreOpenFailed =>
      '打不開 App Store,請在 App Store 裡手動更新 CoFit。';

  @override
  String get appNoticeDetails => '查看詳情';

  @override
  String get appNoticeOpenFailed => '打不開這個網頁。';
}
