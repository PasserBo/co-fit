/// 事件名与参数(GA4:小写下划线,事件名 ≤ 40 字符,参数值为字符串或数字)。
/// 只加不改:改名会断开历史数据。
/// ⚠️ 唯一登记处是 docs/analytics/events.md:新增 / 修改事件先改那里,再改这里。
abstract final class AnalyticsEvents {
  // ── 通知询问与权限(add-partner-start-push)──────────────────────
  /// App 内通知提示出现。参数 [pTrigger]。
  static const pushOfferShown = 'push_offer_shown';

  /// App 内通知提示的选择。参数 [pTrigger]、[pAccepted]。
  static const pushOfferResult = 'push_offer_result';

  /// 系统通知权限请求的结果。参数 [pSource]、[pResult]。
  static const pushPermissionResult = 'push_permission_result';

  /// 点开伙伴开始运动的推送。参数 [pEntered](是否切进了房间)。
  static const pushOpened = 'push_opened';

  /// 「我的」里的推送总开关。参数 [pEnabled]。
  static const pushSettingChanged = 'push_setting_changed';

  /// 房间菜单的静音 / 取消静音。参数 [pMuted]。
  static const roomPushMuted = 'room_push_muted';

  // ── 运动 ──────────────────────────────────────────────────────
  /// 开始一张卡。参数 [pDurationSec]。
  static const cardStarted = 'card_started';

  /// 一张卡做完。参数 [pDurationSec]。
  static const cardCompleted = 'card_completed';

  // ── 房间互动(add-cheer)──────────────────────────────────────────
  /// 给正在运动的朋友加油(发出去了才记)。参数 [pEmoji]。
  static const cheerSent = 'cheer_sent';

  /// 在「你不在时」点了「知道了」。参数 [pCount]。
  static const awayInboxDismissed = 'away_inbox_dismissed';

  // ── 屏蔽(add-block-user)────────────────────────────────────────
  /// 屏蔽成功。参数 [pSource]、[pAlsoReported]、[pAlsoRemoved]、[pTargetIsOwner]。
  static const userBlocked = 'user_blocked';

  /// 解除屏蔽成功。参数 [pSource]。
  static const userUnblocked = 'user_unblocked';

  // ── 牌组(redesign-deck-flows)────────────────────────────────────
  /// 用户主动换手牌成功(自动接替 / 顺移不算)。
  /// 参数 [pDeckKind]、[pOfficialDeckId](有才带)、[pSource]。
  static const deckSetAsHand = 'deck_set_as_hand';

  /// 我的牌组多了一副(兜底牌组不算)。
  /// 参数 [pStart]、[pSource]、[pOfficialDeckId](有才带)、[pMyDeckCount]。
  static const deckCreated = 'deck_created';

  /// 进入组牌页。参数 [pSource]。
  static const deckBuilderOpened = 'deck_builder_opened';

  /// 离开组牌页(一次组牌一条汇总)。参数 [pAddedCount]、[pRemovedCount]、
  /// [pMovedCount]、[pUndoCount]、[pCardCount]。
  static const deckBuilderClosed = 'deck_builder_closed';

  /// 卡片详情里勾 / 取消勾一副牌组,或从手牌拿掉。参数 [pSource]、[pAdded]。
  static const deckCardToggled = 'deck_card_toggled';

  /// 房间里打开换牌组弹层。无参数。
  static const deckSwitcherOpened = 'deck_switcher_opened';

  /// 删掉一副我的牌组。参数 [pWasHand]、[pMyDeckCount]。
  static const deckDeleted = 'deck_deleted';

  /// 打开卡片详情。参数 [pSource]。
  static const cardDetailOpened = 'card_detail_opened';

  /// 牌库卡牌段切换来源筛选。参数 [pFilter]。
  static const librarySourceFiltered = 'library_source_filtered';

  // ── 上线漏斗(add-launch-analytics)──────────────────────────────
  /// 登录前的演示房间出现。无参数。
  static const tourStarted = 'tour_started';

  /// 在演示房间里打出第一张卡(同一次演示里再打不发)。无参数。
  static const tourCardPlayed = 'tour_card_played';

  /// 新账号建好(老账号登录不发)。参数 [pMethod]。
  static const signUpCompleted = 'sign_up_completed';

  /// 新账号起好名字、进入 App。无参数。
  static const onboardingCompleted = 'onboarding_completed';

  /// 新建房间成功。参数 [pVisibility]。
  static const roomCreated = 'room_created';

  /// 加入一个原来不在的房间成功。参数 [pSource]:
  /// [sourceInvite] / [sourceDiscover] / [sourceId]。
  static const roomJoined = 'room_joined';

  /// 用户自己展开 / 收起今日面板(自动的不发)。参数 [pExpanded]、[pGesture]。
  static const homeSheetToggled = 'home_sheet_toggled';

  /// 点今日面板里的一个模块本身。参数 [pModule]。
  static const homeModuleTapped = 'home_module_tapped';

  /// 分享邀请的系统面板关上(选了分享对象或取消都发)。参数 [pSource]
  /// ([sourceRoomCreated] / [sourceRoomMenu])、[pCompleted]。
  static const inviteShared = 'invite_shared';

  /// App 被邀请链接打开(冷启动或从后台都算;在 App 里粘贴的不算)。
  /// 参数 [pLinkKind]、[pSignedIn]。
  static const inviteLinkOpened = 'invite_link_opened';

  // ── 参数 ──────────────────────────────────────────────────────
  /// 询问出现的时机:[triggerJoin] / [triggerCreate] / [triggerExisting]。
  static const pTrigger = 'trigger';
  static const triggerJoin = 'join';
  static const triggerCreate = 'create';
  static const triggerExisting = 'existing_member';

  /// 1 = 是,0 = 否(GA4 参数不支持布尔)。
  static const pAccepted = 'accepted';
  static const pEnabled = 'enabled';
  static const pMuted = 'muted';
  static const pEntered = 'entered_room';

  /// 系统权限请求来自哪里:[sourceOffer] / [sourceSettings]。
  static const pSource = 'source';
  static const sourceOffer = 'offer';
  static const sourceSettings = 'settings';

  /// 权限结果:[resultGranted] / [resultDenied]。
  static const pResult = 'result';
  static const resultGranted = 'granted';
  static const resultDenied = 'denied';

  static const pDurationSec = 'duration_sec';

  /// 屏蔽 / 解除是从哪里做的([pSource] 的取值):成员表、举报面板、已屏蔽名单。
  static const sourceMembersSheet = 'members_sheet';
  static const sourceReportSheet = 'report_sheet';
  static const sourceBlockedList = 'blocked_list';

  /// 屏蔽时是否同时举报 / 同时移出房间 / 对方是不是这个房间的房主(1 / 0)。
  static const pAlsoReported = 'also_reported';
  static const pAlsoRemoved = 'also_removed';
  static const pTargetIsOwner = 'target_is_owner';

  /// 牌组是官方的还是用户自己的:[kindOfficial] / [kindMine]。
  /// [pHandKind] 是 `card_started` 开始时的手牌,取值相同。
  static const pDeckKind = 'deck_kind';
  static const pHandKind = 'hand_kind';
  static const kindOfficial = 'official';
  static const kindMine = 'mine';

  /// 官方牌组 id(`firestore/deck_templates.json` 里的,是内容 id 不是用户内容)。
  static const pOfficialDeckId = 'official_deck_id';

  /// 新牌组从什么开始。
  static const pStart = 'start';
  static const startOfficial = 'official';
  static const startBlank = 'blank';
  static const startHand = 'hand';
  static const startSingleCard = 'single_card';

  static const pMyDeckCount = 'my_deck_count';
  static const pCardCount = 'card_count';
  static const pAddedCount = 'added_count';
  static const pRemovedCount = 'removed_count';
  static const pMovedCount = 'moved_count';
  static const pUndoCount = 'undo_count';

  /// 1 = 加进牌组,0 = 拿出来。
  static const pAdded = 'added';

  /// 1 = 删掉的是正在用的那一副。
  static const pWasHand = 'was_hand';

  /// 来源筛选:`all` / `official` / `mine`(= `CardSourceFilter.name`)。
  static const pFilter = 'filter';

  /// 牌组事件的 [pSource] 取值(每个事件用哪些见 docs/analytics/events.md)。
  static const sourceLibrary = 'library';
  static const sourceDeckDetail = 'deck_detail';
  static const sourceDeckDetailCopy = 'deck_detail_copy';
  static const sourceRoom = 'room';
  static const sourceRoomRecent = 'room_recent';
  static const sourceRoomAllDecks = 'room_all_decks';
  static const sourceNewDeckSheet = 'new_deck_sheet';
  static const sourceCardDetail = 'card_detail';
  static const sourceHand = 'hand';
  static const sourceBuilder = 'builder';

  /// 注册用的登录方式([pMethod] 的取值)。
  static const pMethod = 'method';
  static const methodApple = 'apple';
  static const methodEmail = 'email';
  static const methodGoogle = 'google';

  /// 新房间公开(能在「发现」里搜到)还是只能凭邀请进。
  static const pVisibility = 'visibility';
  static const visibilityPublic = 'public';
  static const visibilityUnlisted = 'unlisted';

  /// `room_joined` 的 [pSource] 取值:邀请预览 / 「发现」里的公开房间 / 输入房间号。
  static const sourceInvite = 'invite';
  static const sourceDiscover = 'discover';
  static const sourceId = 'id';

  /// `card_completed`:完成那一刻同房间里在线的其他人数(0 / 1 / 2,2 = 2 人及以上)
  /// 与有没有其他人也在做一张卡(1 / 0)。
  static const pOthersActive = 'others_active';
  static const pOthersExercising = 'others_exercising';

  /// `home_sheet_toggled`:这一下之后面板是展开(1)还是收起(0);点还是拖。
  static const pExpanded = 'expanded';
  static const pGesture = 'gesture';
  static const gestureTap = 'tap';
  static const gestureDrag = 'drag';

  /// `home_module_tapped`:模块 id(和远程配置 `home_sheet_layout` 里的一致)。
  static const pModule = 'module';

  /// `card_started`:这张卡是点了今日推荐之后打出的(1 / 0)。
  static const pFromRecommendation = 'from_recommendation';

  /// `card_started`:这张卡是跟着朋友做的(1 / 0,add-follow-card)。
  static const pFollowed = 'followed';

  /// `cheer_sent`:选的表情(表情的键,见 `CheerEmojis`)。
  static const pEmoji = 'emoji';

  /// `away_inbox_dismissed`:点「知道了」时「你不在时」里有几条(封顶 9)。
  static const pCount = 'count';

  /// `invite_shared` 的 [pSource] 取值:建房成功后的邀请卡 / 房间右上菜单。
  static const sourceRoomCreated = 'room_created';
  static const sourceRoomMenu = 'room_menu';

  /// 送出一件小礼物成功(change add-sweat-drops)。参数 [pGiftKey]。
  static const giftSent = 'gift_sent';
  static const pGiftKey = 'gift_key';

  /// 上周明信片上的分享(change add-room-weekly-goal)。
  static const sourceWeekPostcard = 'week_postcard';

  /// `invite_shared`:分享面板里选了分享对象(1)还是取消(0)。
  static const pCompleted = 'completed';

  /// `invite_link_opened`:打开 App 的是哪种邀请链接。
  static const pLinkKind = 'link_kind';
  static const linkKindScheme = 'scheme';
  static const linkKindWeb = 'web';

  /// `invite_link_opened`:点开链接时是否已经登录(1 / 0)。
  static const pSignedIn = 'signed_in';

  static int flag(bool value) => value ? 1 : 0;
}
