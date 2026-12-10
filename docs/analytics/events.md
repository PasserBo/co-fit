# CoFit 使用数据事件表(Firebase Analytics)

> 事件、参数与屏幕 ID 的唯一登记处。**新增或修改任何事件,先改这里,再改代码**(`lib/core/analytics/analytics_events.dart`)。
> 相关 change:[add-usage-analytics](../spec/changes/add-usage-analytics/proposal.md)、[add-launch-analytics](../spec/changes/add-launch-analytics/proposal.md)(上线漏斗)

## 规则

- **命名**:小写 + 下划线,`<对象>_<动作>`(`card_started`、`push_opened`)。事件名 ≤ 40 字符,参数名 ≤ 40 字符,字符串参数值 ≤ 100 字符(GA4 限制)。
- **只加不改**:事件名、参数名、参数取值一旦上线就不再改名(改名会把历史数据切成两段)。不再使用的事件标「停用」并写日期,不删行。
- **布尔一律用 1 / 0**(GA4 参数不支持布尔)。
- **不上报**:用户 id、昵称、邮箱、房间名、卡片名、memo 内容等任何可识别个人或用户内容的值。房间 id 也不上报。
- **保留的名字**不能用:`first_open`、`session_start`、`screen_view`、`app_*`、`firebase_*`、`ga_*` 等 Firebase 自动事件 / 前缀。
- 新事件要在 GA4 里当作「自定义维度」使用的参数,上线后到 Firebase console → Analytics → 自定义定义 里登记(见下方各表「需登记维度」列);操作步骤与已建好的探索见 [ga4_setup.md](ga4_setup.md)。
- **怎么验**:TestFlight 包与开发构建(Xcode / 模拟器)自动打开调试模式,事件出现在 Firebase console → Analytics → DebugView(左上角选自己的设备;手机上立刻上传,DebugView 里约 2 分钟后显示;TestFlight 装好新版本后先完全关掉再打开一次,第一次启动可能不算);App Store 包不开,事件攒批上传(最多约一小时),看 GA4 实时报告或第二天的报表。开关在 `ios/Runner/AppDelegate.swift` 的 `AnalyticsDebugMode`(1.0.0 (15) 起;模拟器、Xcode 装的包、TestFlight 包开,App Store 包关)。调试模式的事件照常进报表,除非在 GA4 开了「开发者流量」数据过滤。

## 事件

### 通知询问与权限(add-partner-start-push)

| 事件 | 什么时候发 | 参数 | 代码位置 | 加入版本 |
|---|---|---|---|---|
| `push_offer_shown` | App 内通知提示出现(加入 / 新建房间后,或老用户打开 App) | `trigger` | `notification/presentation/push_lifecycle_binder.dart` | 1.0.0 (7) |
| `push_offer_result` | 用户在 App 内提示里做出选择 | `trigger`、`accepted` | 同上 | 1.0.0 (7) |
| `push_permission_result` | 系统通知权限请求有了结果 | `source`、`result` | 同上(source=offer);`auth/presentation/view/my_page_view.dart`(source=settings) | 1.0.0 (7) |
| `push_opened` | 点开「伙伴开始运动」的推送(冷启动或从后台) | `entered_room` | `push_lifecycle_binder.dart` | 1.0.0 (7) |
| `push_setting_changed` | 「我的 → 通知」里切换总开关 | `enabled` | `my_page_view.dart` | 1.0.0 (7) |
| `room_push_muted` | 房间菜单里静音 / 取消静音 | `muted` | `room/presentation/view/room_main_view.dart` | 1.0.0 (7) |

### 运动

| 事件 | 什么时候发 | 参数 | 代码位置 | 加入版本 |
|---|---|---|---|---|
| `card_started` | 在房间里开始一张卡(不含登录前的演示房间) | `duration_sec` | `action/provider/own_action_session_notifier.dart` `play` | 1.0.0 (7) |
| `card_completed` | 一张卡倒计时结束(不含被结束后补记的) | `duration_sec` | 同上 `complete` | 1.0.0 (7) |

### 屏蔽(add-block-user)

| 事件 | 什么时候发 | 参数 | 代码位置 | 加入版本 |
|---|---|---|---|---|
| `user_blocked` | 屏蔽一个人成功(不带对方或房间的任何标识) | `source`、`also_reported`、`also_removed`、`target_is_owner` | `block/presentation/view/block_confirm_sheet_view.dart`(source=members_sheet);`room/presentation/view/report_sheet_view.dart`(source=report_sheet) | 1.0.0 (8)(预计) |
| `user_unblocked` | 解除屏蔽成功 | `source` | `block/presentation/view/blocked_users_page_view.dart` | 1.0.0 (8)(预计) |

### 牌组(redesign-deck-flows + add-official-decks)

> 2026-12-06 用户过目后全部接上(必要 + 可选)。「必要」= 回答提案里「怎么知道有效」的四个问题;「可选」= 看动线哪一步卡住。
> 记录集中在 `action/presentation/deck_flows.dart`(`DeckFlows.log`);`source` 由调用处传入。

| 事件 | 优先 | 什么时候发 | 参数 | 代码位置(计划) | 加入版本 |
|---|---|---|---|---|---|
| `deck_set_as_hand` | 必要 | 用户主动换了手牌并成功(「用这副」「设为手牌」、房间弹层里点一副)。复制后副本接替、删除后顺移这类**自动**换手牌不算 | `deck_kind`、`official_deck_id`、`source` | `action/presentation/deck_flows.dart` `use`(调用方传 source) | 1.0.0 (9)(预计) |
| `deck_created` | 必要 | 我的牌组多了一副(新建、复制、卡片详情里「新建一副并加入」都算;兜底牌组不算) | `start`、`source`、`official_deck_id`、`my_deck_count` | `deck_flows.dart` `copy` / `_createDeck` | 同上 |
| `deck_builder_opened` | 必要 | 进入组牌页 | `source` | `deck_flows.dart` `openBuilder` | 同上 |
| `deck_builder_closed` | 必要 | 离开组牌页(点「完成」或返回都算),一次组牌只发一条汇总,不按每次点击发 | `added_count`、`removed_count`、`moved_count`、`undo_count`、`card_count` | `action/presentation/view/deck_builder_page_view.dart` `dispose` | 同上 |
| `card_started`(加参数) | 必要 | 已有事件,**只加一个参数**:开始时手牌是官方牌组还是我的 | 加 `hand_kind` | `own_action_session_notifier.dart` `play` | 同上(参数) |
| `deck_card_toggled` | 可选 | 卡片详情里勾 / 取消勾一副我的牌组,或从手牌打开时「从这副牌组拿掉」(组牌页里的改动不发这条,算在 `deck_builder_closed` 里) | `source`、`added` | `action/presentation/view/card_detail_sheet_view.dart` | 同上 |
| `deck_switcher_opened` | 可选 | 房间里点牌组名打开换牌组弹层 | (无) | `room/presentation/view/room_main_view.dart` | 同上 |
| `deck_deleted` | 可选 | 删掉一副我的牌组 | `was_hand`、`my_deck_count` | `deck_flows.dart` `delete` | 同上 |
| `card_detail_opened` | 可选 | 打开卡片详情(看长按手牌有没有人发现) | `source` | `action/presentation/view/card_detail_sheet_view.dart` `show`(调用处传 source) | 同上 |
| `library_source_filtered` | 可选 | 牌库卡牌段切换来源筛选(选的就是当前项不发;组牌页里的筛选不发) | `filter` | `action/presentation/view/card_library_page.dart` | 同上 |

### 上线漏斗(add-launch-analytics)— 已确认(2026-12-07),除邀请两条外已接上

> 2026-12-07 草案(T1),**同日用户按默认确认**(5 个口径问题都取默认)。**事件名、参数名、取值上线后不能改**。同日接上代码(T2–T4、T6、T7),「代码位置」已按代码回填;邀请两条 `invite_shared`、`invite_link_opened` 2026-12-09 接上(T5),位置也已回填。
> 「有没有别人」的口径(T2):只看自己所在的房间;同时在几个房间时取人最多的那个;自己不算,被自己屏蔽的人也不算(和房间里看到的一致)。「在线」= 在房间的在线名单里;「在运动」= 在线且正在做一张卡。

| 事件 | 什么时候发 | 参数 | 代码位置 | 任务 | 加入版本 |
|---|---|---|---|---|---|
| `tour_started` | 登录前的演示房间出现(还没看过演示的人第一次打开 App;看完或跳过之前 App 被结束,下次打开再发一次) | (无) | `welcome_tour/presentation/view/welcome_tour_view.dart` `initState` | T3 | 1.0.0 (11)(预计) |
| `tour_card_played` | 在演示房间里打出**第一张**卡(同一次演示里再打不发) | (无) | 同上 `_playCard`(第一张) | T3 | 1.0.0 (11)(预计) |
| `sign_up_completed` | 新账号建好:邮箱注册成功,或用 Apple / Google 登录时这是一个新账号(老账号登录不发) | `method` | `auth/presentation/view/login_page_view.dart`:`_signInWithApple` / `_signInWithGoogle`(登录结果的 `isNewUser` 为真才发)、`_submitEmailForm`(注册成功) | T3 | 1.0.0 (11)(预计) |
| `onboarding_completed` | 新账号起好名字、进入 App | (无) | `profile/presentation/view/onboarding_page_view.dart` `_submit`(保存成功后) | T3 | 1.0.0 (11)(预计) |
| `room_created` | 新建房间成功 | `visibility` | `room/presentation/create_room_provider.dart` `CreateRoomNotifier.submit`(按建好的房间取值) | T4 | 1.0.0 (11)(预计) |
| `room_joined` | 加入一个原来不在的房间成功(本来就在房间里、点邀请直接进去的不发) | `source` | `invite/presentation/view/invite_preview_sheet_view.dart` `_join`(invite,本来就在房间里不发)、`room/presentation/view/public_room_preview_sheet_view.dart` `_join`(discover)、`room/presentation/view/my_rooms_page_view.dart` `_ManualJoinSheetState._join`(id,输入的是已在的房间不发) | T4 | 1.0.0 (11)(预计) |
| `invite_shared` | 分享邀请的系统面板关上(选了分享对象或取消都发,用 `completed` 区分;系统不告诉结果、分享出错时不发) | `source`、`completed` | 记录在 `invite/presentation/share_invite.dart` `shareInviteAndLog`;调用处 `room/presentation/view/room_create_page_view.dart`(room_created,建房后的邀请卡)、`room/presentation/view/room_main_view.dart` `_shareInvite`(room_menu)、`room_week/presentation/view/room_week_sheet_view.dart` `_share`(week_postcard,上周明信片上的分享) | T5 | 1.0.0 (14)(预计) |
| `invite_link_opened` | App 被邀请链接打开(冷启动或从后台都算;登录前点开、登录后才看到邀请的,也在点开那一刻发;在 App 里粘贴的邀请不发) | `link_kind`、`signed_in` | `invite/provider/pending_invite_provider.dart` `_logOpened`(收到链接处;冷启动时等登录态出来再判断 `signed_in`) | T5 | 1.0.0 (14)(预计) |
| `card_completed`(加参数) | 已有事件,加两个参数:完成那一刻房间里有没有别人 | 加 `others_active`、`others_exercising` | `action/provider/own_action_session_notifier.dart` `complete`;分档:`room/domain/room_company.dart` `roomCompanyOf`(纯函数),读当前房间状态在 `room/provider/room_company_provider.dart`。算不出来时不带这两个参数 | T2 / T6 | 1.0.0 (11)(预计,参数) |
| `home_sheet_toggled` | 用户自己展开 / 收起今日面板(点自己的小人、点把手、拖动);自动展开 / 收起(完成一张卡后、冷启动)不发 | `expanded`、`gesture` | `home_sheet/presentation/stage/home_stage_controller.dart` `toggle` / `dragEnd` 回调 `onUserToggle`(状态真的变了才调),`room/presentation/view/room_main_view.dart` `_logStageToggle` 发出 | T7 | 1.0.0 (11)(预计) |
| `home_module_tapped` | 点今日面板里的一个模块本身(模块里的按钮、输入框不算) | `module` | `home_sheet/presentation/module/home_sheet_module.dart` `logHomeModuleTapped`,由 `recommendation_module_view.dart`、`daily_goal/presentation/view/daily_progress_module_view.dart` 的 `onTap` 调用(「刚才这张」模块本身不可点,不发) | T7 | 1.0.0 (11)(预计) |
| `card_started`(加参数) | 已有事件,再加一个参数:这张卡是不是点了今日推荐之后打出的 | 加 `from_recommendation` | `own_action_session_notifier.dart` `play`;判断在 `room_main_view.dart`:推荐让手牌停在那张卡上(`_focusFanOnCard`),接下来打出的正是它 → 1;打出任意一张或点空白收起手牌后清掉 | T7 | 1.0.0 (11)(预计,参数) |

### 房间互动(add-cheer / add-follow-card)— 2026-12-10 登记,用户未逐条确认

> 2026-12-10 随「加油」「跟一张」「你不在时」一起登记并接上代码。**事件名、参数名、取值上线后不能改**;还没发版,用户要改名现在还来得及。

| 事件 | 什么时候发 | 参数 | 代码位置 | 加入版本 |
|---|---|---|---|---|
| `cheer_sent` | 给正在运动的朋友加油,房间消息发出去之后(没发出去不发) | `emoji` | `room/presentation/view/room_main_view.dart` `_sendCheer` | 未发版 |
| `gift_sent` | 给房间里的朋友送出一件小礼物成功(没成功不发;不带对方或房间的任何标识) | `gift_key` | `room/presentation/view/room_main_view.dart` `_sendGift` | 未发版 |
| `away_inbox_dismissed` | 在今日面板的「你不在时」点了「知道了」 | `count` | `inbox/presentation/view/away_inbox_module_view.dart` | 未发版 |
| `card_started`(加参数) | 已有事件,再加一个参数:这张卡是不是跟着朋友做的 | 加 `followed` | `action/provider/own_action_session_notifier.dart` `play` | 未发版 |
| `home_module_tapped`(加取值) | 已有事件,`module` 多两个取值 | `module` = `streak`(点了进运动历史);`away_inbox` 这个模块本身不可点,不会出现 | `streak/presentation/view/streak_module_view.dart` | 未发版 |

## 参数

| 参数 | 类型 | 取值 | 含义 | 需登记维度 |
|---|---|---|---|---|
| `trigger` | 字符串 | `join` / `create` / `existing_member` | 通知提示出现的时机:加入房间后 / 新建房间后 / 更新前就在有人房间里的用户打开 App | 是 |
| `accepted` | 数字 | 1 / 0 | 在提示里点了「打开通知」/「以后再说」(或关掉) | 是 |
| `source` | 字符串 | `offer` / `settings`;屏蔽相关:`members_sheet` / `report_sheet` / `blocked_list`;牌组相关:`library` / `deck_detail` / `room_recent` / `room_all_decks` / `room` / `new_deck_sheet` / `deck_detail_copy` / `card_detail` / `hand` / `builder`;**上线漏斗**:`invite` / `discover` / `id`(`room_joined`)、`room_created` / `room_menu`(`invite_shared`) | 系统权限请求来自 App 内提示 / 「我的」里的开关;屏蔽是从成员表 / 举报面板做的,解除是在已屏蔽名单里做的;牌组事件见下方「牌组的 source」;`room_joined`:从邀请(链接打开的预览)/ 「发现」里的公开房间 / 输入房间号加入;`invite_shared`:建房成功后的分享 / 房间菜单里的「邀请」。`add-invite-landing` 加了「粘贴邀请」之后,经粘贴加入先算 `invite`(要单独看再加 `invite_paste`,只加不改) | 是 |
| `result` | 字符串 | `granted` / `denied` | 系统权限结果(临时授权算 granted) | 是 |
| `entered_room` | 数字 | 1 / 0 | 点开推送后是否切进了那个房间(0 = 已不在该房间) | 否 |
| `enabled` | 数字 | 1 / 0 | 总开关打开 / 关闭 | 否 |
| `muted` | 数字 | 1 / 0 | 静音 / 取消静音 | 否 |
| `duration_sec` | 数字 | 卡片时长(秒) | 卡片的设定时长 | 否(数值指标) |
| `also_reported` | 数字 | 1 / 0 | 屏蔽时同时提交了举报(举报没提交成功记 0) | 否 |
| `also_removed` | 数字 | 1 / 0 | 房主屏蔽时同时把对方移出了房间(没移成功记 0) | 否 |
| `target_is_owner` | 数字 | 1 / 0 | 被屏蔽的人是当时那个房间的房主 | 否 |
| `deck_kind` | 字符串 | `official` / `mine` | 这副牌组是官方的还是用户自己的 | 是 |
| `official_deck_id` | 字符串 | `firestore/deck_templates.json` 里的 id(`anytime`、`desk_3min`…) | 官方牌组本身;或我的牌组是从哪副官方牌组复制来的(没有来源就不带这个参数)。这是我们写的内容 id,不是用户内容 | 是 |
| `start` | 字符串 | `official` / `blank` / `hand` / `single_card` | 新牌组从什么开始:一副官方牌组 / 空白 / 复制当时的手牌 / 卡片详情里带着这一张卡 | 是 |
| `my_deck_count` | 数字 | 0 起 | 这次操作之后用户自己有几副牌组 | 否(数值指标) |
| `card_count` | 数字 | 0 起 | 离开组牌页时这副牌组有几张卡 | 否(数值指标) |
| `added_count` / `removed_count` / `moved_count` / `undo_count` | 数字 | 0 起 | 这一次组牌里加了几次卡 / 拿掉几次 / 拖动排序几次 / 撤销几次 | 否(数值指标) |
| `hand_kind` | 字符串 | `official` / `mine` | 开始这张卡时,手牌是官方牌组还是用户自己的牌组(兜底牌组算 `mine`) | 是 |
| `added` | 数字 | 1 / 0 | 卡片详情里这一下是把卡加进牌组(1)还是拿出来(0) | 否 |
| `was_hand` | 数字 | 1 / 0 | 删掉的是不是正在用的那一副 | 否 |
| `filter` | 字符串 | `all` / `official` / `mine` | 牌库来源筛选切到了哪一项 | 否 |
| `method` | 字符串 | `apple` / `email` / `google` | 注册用的登录方式 | 是 |
| `visibility` | 字符串 | `public` / `unlisted` | 新房间是公开的(能在「发现」里搜到)还是只能凭邀请进 | 是 |
| `completed` | 数字 | 1 / 0 | 分享面板里选了分享对象(1)还是取消(0)。系统只告诉「选了哪个 App」,对方收没收到不知道 | 是(2026-12-10 改:邀请漏斗 ② 要按它筛) |
| `link_kind` | 字符串 | `scheme`(旧的 `cofit://room/…`,不再生成但永远认)/ `web`(网页链接 `https://<host>/r/…`,现在分享出去的都是它) | 打开 App 的是哪种邀请链接 | 是 |
| `signed_in` | 数字 | 1 / 0 | 点开链接时是否已经登录;0 = 新用户或已退出,登录后才看到邀请 | 是 |
| `others_active` | 数字 | 0 / 1 / 2 | 完成一张卡那一刻,同房间里**在线**的其他人数,2 表示 2 人及以上(口径见「上线漏斗」表上方) | 是 |
| `others_exercising` | 数字 | 1 / 0 | 完成那一刻,同房间里有没有其他人**也在做一张卡** | 是 |
| `expanded` | 数字 | 1 / 0 | 这一下之后今日面板是展开(1)还是收起(0) | 否 |
| `gesture` | 字符串 | `tap` / `drag` | 点(自己的小人或把手)还是拖动 | 否 |
| `module` | 字符串 | `daily_progress` / `last_session_memo` / `recommendation` / `streak`(2026-12-10 起,add-workout-streak) | 点的是哪个模块;和远程配置 `home_sheet_layout` 里的模块 id 一致(是我们定的内容 id) | 是 |
| `from_recommendation` | 数字 | 1 / 0 | 这张卡是点了今日推荐之后打出的 | 否 |
| `followed` | 数字 | 1 / 0 | 这张卡是跟着朋友做的(add-follow-card) | 否 |
| `emoji` | 字符串 | `clap` / `fire` / `muscle` / `heart` / `star` | 加油选的表情(表情的键,清单在 `cheer/domain/cheer_emoji.dart`,只加不改) | 否 |
| `gift_key` | 字符串 | `water` / `towel` / `flower` / `snack`(键只加不改) | 送出的是哪件小礼物 | 否 |
| `count` | 数字 | 1–9 | 点「知道了」时「你不在时」里有几条,9 表示 9 条及以上 | 否 |

**牌组的 `source`**——同一个参数,各事件用到的取值:

| 事件 | 取值与含义 |
|---|---|
| `deck_set_as_hand` | `library`(牌库牌组段 ⋯ 菜单)/ `deck_detail`(牌组详情底部按钮)/ `room_recent`(房间弹层「最近用过」)/ `room_all_decks`(房间「全部牌组」) |
| `deck_created` | `new_deck_sheet`(牌库「新建牌组」选起点)/ `deck_detail`(官方牌组详情「复制并编辑」)/ `room`(房间弹层里正在用的官方牌组「复制并编辑」)/ `card_detail`(卡片详情「新建一副并加入」) |
| `deck_builder_opened` | `room`(房间弹层「编辑」,正在用官方牌组时是「复制并编辑」)/ `deck_detail`(我的牌组详情「组牌」)/ `deck_detail_copy`(官方牌组详情「复制并编辑」)/ `new_deck_sheet`(新建牌组选完起点) |
| `deck_card_toggled` | `card_detail` / `hand`(从手牌打开时「从这副牌组拿掉」) |
| `card_detail_opened` | `library` / `deck_detail` / `builder` / `hand` |

## 屏幕 ID

**目前不上报屏幕。** Firebase 的自动屏幕上报已关闭(`Info.plist` `FirebaseAutomaticScreenReportingEnabled = NO`):Flutter 在 iOS 上只有一个原生页面,自动上报只会得到无意义的 `FlutterViewController`。

以后要上报时,用 `screen_view` + 下面的 `screen_name`,并在这里登记:

| screen_name | 页面 | 代码 |
|---|---|---|
| (待定) | | |

命名规则:小写 + 下划线,按用户看到的页面命名(`room`、`card_library`、`my_page`、`workout_history`),弹层用 `<页面>__<弹层>`(`room__actions_sheet`)。

## 常用分析

- **通知同意率**:`push_offer_result`(accepted=1)/ `push_offer_shown`,按 `trigger` 拆分。
- **系统授权率**:`push_permission_result`(result=granted)/ 全部,按 `source` 拆分。
- **推送带动出牌**:漏斗 `push_opened` → `card_started`,时间窗 30 分钟。
- **关掉通知的比例**:`push_setting_changed`(enabled=0)与 `room_push_muted`(muted=1)。
- **屏蔽用了多少**:`user_blocked` 的次数与人数;`also_reported`=1 的占比(是「不想看到」还是「有问题」);`user_unblocked` / `user_blocked`(误屏蔽或和好的比例)。
- **官方牌组用了多少(牌组,必要)**:`deck_set_as_hand` 按 `deck_kind` 与 `official_deck_id` 拆分;`card_started` 按 `hand_kind` 拆分(多少出牌发生在官方牌组上)。
- **从房间进组牌(牌组,必要)**:`deck_builder_opened`(source=room)的次数与人数。
- **每人自己组的牌组数(牌组,必要)**:每个用户最近一条 `deck_created` / `deck_deleted` 的 `my_deck_count`;`deck_created` 按 `start` 看大家从哪儿起步。
- **改过手牌之后出牌多不多(牌组,必要)**:漏斗 `deck_set_as_hand` → `card_started`,时间窗 1 天,与没换过手牌的用户比。
- **组牌页是不是在用(牌组)**:`deck_builder_closed` 里 `added_count + removed_count + moved_count` = 0 的占比(进去什么都没改);`undo_count` 高说明误触多。
- **新用户漏斗(上线漏斗 ①)**:`tour_started` → `sign_up_completed` → `onboarding_completed` → `room_joined` 或 `room_created` → `card_completed`(GA4「探索」里的漏斗,同一个人依次做)。没经过演示房间的人(重装后直接登录等)从 `sign_up_completed` 开始看。
- **邀请(上线漏斗 ②)**:`invite_shared`(completed=1)的次数 → `invite_link_opened` 的次数 → `room_joined`(source=invite)的次数。⚠️ 发邀请和点链接的是**不同的人**,GA4 的用户漏斗连不起来,只能比三个次数(按规则不带任何能把两个人连起来的标识)。`invite_link_opened` 里 `signed_in`=0 的比例 ≈ 邀请带来的新用户。
- **一起练(上线漏斗 ③,北极星)**:每周 `card_completed` 中 `others_active` ≥ 1 的用户数 ÷ 周活跃用户数;`others_exercising`=1 是更严格的口径。
- **今日面板**:`home_sheet_toggled` 按 `expanded` 与 `gesture` 拆分;`home_module_tapped` 按 `module`;`card_started` 里 `from_recommendation`=1 的占比(推荐有没有用)。
- **房间两步换牌组(牌组,可选)**:`deck_switcher_opened` → `deck_set_as_hand`(source=room_*)的转化。

## 变更记录

- 2026-11-26:建表;通知询问与权限 6 个事件、运动 2 个事件(add-usage-analytics M1,预计随 1.0.0 (7) 上线)。
- 2026-12-05:屏蔽 2 个事件、3 个新参数,`source` 多 3 个取值(add-block-user;**事件名还没给用户过目**,上线前可改,上线后不能改)。
- 2026-12-06:牌组事件草案(必要 4 个 + `card_started` 加 `hand_kind`,可选 5 个;编辑官方牌组不再确认,原来的 `deck_copy_prompt_result` 已从草案去掉)、10 个新参数,`source` 多一组牌组取值(redesign-deck-flows T14)。
- 2026-12-06:用户过目通过,全部接上代码(预计随 1.0.0 (9) 上线)。上线后到 console 登记「需登记维度」为「是」的新参数:`deck_kind`、`official_deck_id`、`start`、`hand_kind`。
- 2026-12-07:上线漏斗事件草案(add-launch-analytics T1):新事件 10 个(`tour_started`、`tour_card_played`、`sign_up_completed`、`onboarding_completed`、`room_created`、`room_joined`、`invite_shared`、`invite_link_opened`、`home_sheet_toggled`、`home_module_tapped`),`card_completed` 加 2 个参数、`card_started` 加 1 个参数;新参数 11 个,`source` 多 5 个取值。**待用户过目,未实装**。
- 2026-12-07:上线漏斗除邀请两条(`invite_shared`、`invite_link_opened`,等 `add-invite-landing`)外全部接上代码,代码位置已回填(add-launch-analytics T2–T4、T6、T7;预计随 1.0.0 (11) 上线)。上线后到 console 登记「需登记维度」为「是」的新参数:`method`、`visibility`、`others_active`、`others_exercising`、`module`(`source` 已登记过)。
- 2026-12-09:邀请两条(`invite_shared`、`invite_link_opened`)接上代码,代码位置已回填(add-launch-analytics T5;预计随 1.0.0 (14) 上线)。上线后到 console 再登记 `link_kind`、`signed_in` 两个维度(`completed` 不用登记)。
- 2026-12-10:`completed` 改为需登记维度(邀请漏斗 ② 要按 `completed` = 1 筛,不登记在探索里筛不了)。GA4 后台的登记与建探索步骤写在 [ga4_setup.md](ga4_setup.md)(add-launch-analytics T10 / T11)。
