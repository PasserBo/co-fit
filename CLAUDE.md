# CoFit — Claude Code 项目指南

CoFit 是「虚拟健身房」社交健身 App(Flutter + Firebase + Ably):好友以虚拟小人形式出现在共享房间,实时显示运动状态,通过「打出动作卡牌」开始运动。

## 常用命令

```bash
fvm flutter pub get
fvm flutter run
fvm flutter test
fvm dart run build_runner build --delete-conflicting-outputs   # freezed 代码生成(不要加 --build-filter:它会删掉过滤范围之外的生成文件)
fvm flutter analyze
```

## 仓库/基建事实(SSOT)

与本节冲突的记忆/猜测一律以本节为准;发现事实变化时**先更新本节**再动手。

### 工具链

- **Flutter 走 fvm**(`.fvmrc` 锁 3.41.8):一律用 `fvm flutter` / `fvm dart`,不要裸调。
- **firebase CLI 只装在 nodenv 的 Node 20.12.0 里**,当前 shell 版本没有该命令。调用方式:
  `NODENV_VERSION=20.12.0 firebase <cmd> --project cofit-lmdyd`(无 active project,必须显式 `--project`;兜底绝对路径 `$(nodenv root)/versions/20.12.0/bin/firebase`)。
- **CocoaPods 需要 UTF-8 locale**,否则报 `Unicode Normalization not appropriate for ASCII-8BIT`:
  `cd ios && LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 pod install`。
- **本机网络 HTTPS 有中间证书**:Node 脚本访问外网报 `self-signed certificate in certificate chain` 时加 `node --use-system-ca`(Node 22.17 支持);firebase CLI 的「Unable to fetch the CLI MOTD」警告也是它,无害。

### Git / CI

- 远端:`git@github.com-personal:PasserBo/co-fit.git`(SSH alias `github.com-personal`),主分支 `main`,git user `PasserBo`。
- ⚠️ **用于提交的 build(TestFlight / App Store)必须从 `main` 打包**:先把要发的分支合进 `main` 并 push,再在 `main` 上、工作区干净、与 `origin/main` 一致的状态下运行 `scripts/build_ipa.sh`(脚本会检查,不满足直接退出)。2026-11-21 定:1.0.0 (4) 是从未合并的分支 `claude/community-basics-ab39ed` 打的包,导致线上版本有「发现公开房间」而 `main` 没有。
- **firestore.rules 的部署走 CI,不要本地 `firebase deploy`**:
  [.github/workflows/deploy-rules.yml](.github/workflows/deploy-rules.yml) 在 push 到 `main` 且 `firestore.rules` 有改动时,用 service account 自动部署到 `cofit-lmdyd`。改完 rules → commit + push → `gh run list --workflow=deploy-rules.yml` 确认 success 即可。
- 部署 rules 前把 diff 贴给用户确认(历史约定)。
- **`gh` 的当前账号是工作账号 `ichiyoukyo`**,对本仓库只有读权限;重跑 workflow 等要仓库管理权限的操作,单条命令前加 `GH_TOKEN="$(gh auth token --user PasserBo)"`,**不要 `gh auth switch`**(会改掉用户全局的当前账号)。

### Firebase / 平台

- Firebase 项目 `cofit-lmdyd`,**iOS-only**(无 `android/` 目录,`firebase_options.dart` 仅 iOS 配置)。
- Bundle id **`com.passerbo.cofitapp`**、团队 **`J95TRWHWYM`**(付费,证书 `Apple Development: Yiyang Xu`)。2026-09-16 从旧免费账号的 `com.passerbo.cofit` 迁移——显式 App ID 跨团队全局唯一,旧 id 无法在新团队注册。Firebase iOS app 已换新(`1:154412755372:ios:cfd018…`),旧 app 注册可由用户在 console 删除。
- **上架配置(2026-11-04)**:仅 iPhone(`TARGETED_DEVICE_FAMILY = 1`)+ 仅竖屏;`ITSAppUsesNonExemptEncryption=false`;App 级 `ios/Runner/PrivacyInfo.xcprivacy` 与 App Store Connect 的 App Privacy 表必须一致(改一处同步另一处)。打 TestFlight/App Store 包用 `scripts/build_ipa.sh`(内置 `--dart-define-from-file=.env`)。资料包与文案:[docs/release/app_store_connect_testflight.md](docs/release/app_store_connect_testflight.md)。
- **iOS 插件集成已切到 Swift Package Manager**(`enable-swift-package-manager: true`):8 个插件走 SPM,仅 `ably_flutter` / `sign_in_with_apple` / `Flutter` 走 CocoaPods。所以 `pod install` 显示「3 依赖 / 6 pod」是**正常的**,不是装残。`flutter clean` 后必须先 `flutter build ios --config-only` 再 `pod install`,否则插件列表为空。
- Auth 已启用 provider:**Apple + Google + Email/Password**(Apple 于 2026-09-17 真机验证通过)。
  - ⚠️ **Apple 凭证必须带 `accessToken: appleCredential.authorizationCode`**,只传 `idToken` + `rawNonce` 会报 `invalid-credential / Invalid OAuth response from apple.com`——该文案会把排查引向 Firebase/Apple provider 配置,**实为客户端漏传授权码**(flutterfire#18289 / #13235)。改 `signInWithApple` 时勿删。
  - Apple 侧已配:Services ID、Sign in with Apple 私钥(`.p8` 存本地 `keys/`,已 gitignore)、邮件转发源 `noreply@cofit-lmdyd.firebaseapp.com`。私钥同时是上架「账号删除需 token revocation」的前提。
  - ⚠️ **Apple 登录产生独立 Firebase uid**,与既有 Google/邮箱账号不互通;账号关联(linkWithCredential)待产品决议。
- Firestore 集合(rules 全部显式声明,末尾全局 deny):`rooms`(含 `members{uid}` map,owner 可移出成员)、`users/{uid}`(profile,可选键 `activeDeckId` = 我的牌组 id 或 `official:<官方牌组 id>`,规则在 `action/domain/deck_ref.dart`)、`users/{uid}/memberships`、`users/{uid}/decks`(可选键 `officialDeckId` / `nameEdited`:复制自哪副官方牌组、改没改过名)、`users/{uid}/cards`、`users/{uid}/sessions`(只追加打卡日志)、`users/{uid}/session_memos`(运动 memo,本人可建改删)、`card_templates`(只读;**SSOT 在 `firestore/card_templates.json`**,push main 由 `deploy-card-templates.yml` upsert,删多余文档需 workflow_dispatch 开 prune;场景标签 `tags` 只能取 JSON 顶层 `tagVocabulary` 的值,判定标准见 `docs/default_card_templates.md` §2b;**每张官方卡必须有 `motionId` 且 App 认识、类型相符**,单测会拦;还没有专属动作的新卡先写在 `firestore/card_template_drafts.json`,**部署不读**,转正步骤见同文档 §6)、`users/{uid}/blocks`(屏蔽名单,文档 id = 被屏蔽者 uid,本人可建可删不可改)、`reports`(举报,仅本人 create,客户端不可读)、`users/{uid}/stats` 与 `users/{uid}/card_stats`(个人运动汇总,**只有服务端写**,本人可读可删)、`users/{uid}/inbox`(朋友留给我的小事:加油 / 跟做,由做这件事的人创建、规则校验,本人可读可删不可改;`gift` 只由服务端写)、`users/{uid}/sweat_ledger`(汗滴流水,**只有服务端写**,本人可读可删)、`rooms/{roomId}/weeks`(房间的本周灯串,**只有服务端写**,房间成员可读)。
- ⚠️ **Firestore `snapshots()` 第一帧可能来自本地缓存**。`RoomInfoEntity.fromCache == true` 的帧只能展示,**不得**据此判定「被移出/已解散」并做清理(2026-10-26 曾因此把刚加入的用户自己踢出房间)。
- ⚠️ **Ably presence**:`watchPresence` 必须先 `subscribe()` 再 `get()`;presence update 是整包替换,永远带 `userId`;自己的运动状态经 `AblyRuntimeNotifier.reassertPresence()` 广播到**所有**已订阅房间,不要只写当前房间。
- **App 里没有 Ably key**(2026-12-08 起):登录后经 callable `issueRealtimeToken` 领短期凭证(见下面「实时连接短期凭证」)。装在旧包里的那把 key **已于 2026-12-09 在 Ably 作废**,Remote Config `min_supported_build` = `13`(更早的包连不上实时服务,**不能再调低**);仓库根 `.env` 里的 `ABLY_API_KEY` 已清空。**不要把任何 key 写进被提交的文件。**
- **功能开关走 Firebase Remote Config**(`lib/core/flags/`):`FeatureFlags` 的字段默认值 = 远端未配置时的行为;Google 登录由 `auth_google_enabled` 控制,**默认关**(2026-10-26 决议:代码保留不删)。要打开:console 新建同名布尔参数并发布。
- **AI 教练 Beta**(change `add-ai-coach-beta`,2026-11-18):运动历史页入口,`beta_ai_coach_enabled` 默认关,**2026-11-27 起暂时关闭:所有构建(含 debug)都只跟随这个远程开关**,本地要试用加 `--dart-define=AI_COACH_FORCE=true`(仅 debug 生效)。模型走 **Firebase AI Logic**(`firebase_ai` **锁 4.x**——5.x 需 firebase_core 5 / Flutter 3.44),App 内无模型密钥;UI 由 A2UI(`a2ui_flutter`/`a2ui_core`/`a2ui_agent` 0.x,版本同时写在 `CoachChatController.packageVersions`)渲染。会话日志 JSONL 存 `Documents/ai_coach_logs/`,汇总 `fvm dart run tool/summarize_ai_coach_log.dart <log>`。⚠️ 运动记录会发给 Google:**开放给外部测试者前必须先同步隐私政策 / PrivacyInfo / ASC App Privacy 并启用 App Check**(tasks M3)。
- **今日面板**(change `add-home-sheet`,2026-11-21,进行中):房间页下半部分的可收起面板,展开时自己的小人站在面板上沿;收起后点自己的小人重新展开。代码在 `lib/features/home_sheet/`(规则纯函数在 `domain/`、`usecase/`;`HomeStageController` 用一个展开程度驱动面板、手牌下沉、好友区域)。自己的小人不在 `RoomScene` 里,而在房间页的独立一层(`showSelf: false`),切换房间时不动。模块清单 / 顺序 / 自动展开规则走 Remote Config **字符串**参数 `home_sheet_layout`(JSON,形状见该 change 的 design.md §12;空串 = 内置默认,`modules: []` = 关闭面板)。debug 占位模块(慢放开关)已于 2026-11-27 上线前清理删除。
- **今日进度**(change `add-daily-card-goal`,2026-11-25,进行中):今日面板的 `daily_progress` 模块 + 运动历史页顶部。代码在 `lib/features/daily_goal/`:计量方式(`DailyProgressMetric`,内置 `cards` / `minutes`)、目标、进度计算、展示四者互不依赖。内容走 Remote Config **字符串**参数 `daily_goal_config`(JSON:`metric` / `defaultTarget` / `choices`,空串 = 内置默认 张数 / 2 / 1·2·3·5·8)。用户选的目标**只存本机**(按用户 + 计量方式分键),不写 Firestore。模块显示的进度与算出来的进度分开:等今日面板的庆祝节拍到了才滚到新值。
- **运动 memo**(change `add-workout-memo`,2026-11-25,进行中):做完一张卡后今日面板最上方的 `last_session_memo` 模块(感受一次点击 / 可选一句话,全部可跳过;**不问次数**——「量」属于卡片,见提案 `add-card-prescription`),运动历史行露出 memo 并可点开编辑。代码在 `lib/features/workout_memo/`。数据在 `users/{uid}/session_memos/{sessionId}`(文档 id = 运动记录 id)——**与 `sessions` 分开**:sessions 只追加不可改,memo 可改可删;全空的 memo 不保存(改为删除)。存的是感受档位的 **key**,文案 / 表情在配置里。内容走 Remote Config **字符串**参数 `workout_memo_config`(JSON,形状见该 change 的 design.md §3)。⚠️ 账号删除的清理列表(`FirebaseUserDataEraser._subcollections`)里有它;以后再加用户子集合必须同步加进去。
- **卡片自带「做多少」**(change `add-card-prescription`,2026-11-25,进行中):卡片的 `intensityBaseline` = `{label?, amounts?: [{kind, value, unit}]}`,强度标签与量都可选,一张卡可带几项(种类清单 `CardAmountKind.all`:次数 / 重量 / 距离,是内容;**没有组数**——一张卡就是一组)。完成时把当时的强度与量**抄一份**进运动记录(`intensityLabel`、`amounts`,可选键),本机快照 `PendingSessionSnapshot` 也带着,保证被结束后补记的记录不丢。⚠️ 用户决议:**「量」不在运动完成后填**,memo 不问次数。量只是参考,不影响倒计时。
- **伙伴开始运动推送**(change `add-partner-start-push`,2026-11-26,进行中):CoFit 第一次有服务端代码。开始一张卡时客户端写 `users/{uid}/workout_starts/{sessionId}`,**Cloud Functions**(`functions/`,TypeScript,Node 22,us-central1,与 Firestore nam5 同区)的 `partnerStartPush` 找出同房间成员、按接收者冷却 / 总开关 / 房间静音过滤后经 FCM 推送,处理完删除信号。新子集合 `devices`(文档 id = FCM token)、`settings/notifications`、`workout_starts`、`notification_state`(只服务端写)都在账号删除清理列表里。冷却、文案、**夜间时段**走 Remote Config **服务端模板**字符串参数 `partner_start_push_config`(空 = 内置默认:冷却 3 小时、接收者当地 23:00–8:00 不推送且不补发;设备登记带 `utcOffsetMinutes`,每次回前台更新)。Functions 部署走 CI `deploy-functions.yml`(push main 且 `functions/**` 改动);本地测试 `cd functions && npm test` / `npm run test:emu`(要 Java)。客户端代码在 `lib/features/notification/`。⚠️ `Runner.entitlements` 有 `aps-environment`:App ID 必须开着 Push Notifications,否则真机签名失败。需要 **Blaze 方案** 与上传到 Firebase 的 APNs key。
- **使用数据统计**(change `add-usage-analytics`,2026-11-26):**Firebase Analytics**,入口 `lib/core/analytics/`(`analyticsTrackerProvider`;Firebase 未初始化时自动 no-op)。事件名集中在 `AnalyticsEvents`,**只加不改**(改名会断开历史数据);**事件 / 参数 / 屏幕 ID 的唯一登记处是 [docs/analytics/events.md](docs/analytics/events.md),新增事件先登记再写代码**。屏幕自动上报已关(`FirebaseAutomaticScreenReportingEnabled = NO`)。TestFlight 包与开发构建自动开 Analytics 调试模式(`AppDelegate.swift` 的 `AnalyticsDebugMode`:模拟器、带描述文件、收据是 `sandboxReceipt` 的开,App Store 包不开),真机上装好新版本后完全关掉再开一次才进 DebugView(SDK 在真机上可能先于我们读开关),DebugView 显示约有 2 分钟延迟;调试模式的事件照常进报表。⚠️ **不上报用户 id、不收集广告标识符**(Info.plist 关了 ad storage / ad user data / ad personalization / IDFV),所以 PrivacyInfo 与 ASC 隐私表里「产品交互」「设备 ID」都是**不关联身份、用于分析**;要改这条必须三处(隐私政策 / PrivacyInfo / ASC)一起改。
- **屏蔽用户**(change `add-block-user`,2026-12-05,进行中):单向——屏蔽者看不到对方(小人、昵称、状态、人数都不算),双方不再收到关于对方的推送,对方无感且仍看得到屏蔽者。代码在 `lib/features/block/`;名单在 `users/{uid}/blocks/{blockedUid}`(**不存昵称**,名单页现读对方资料)。⚠️ 「房间里有谁」的每个出口都必须过 `block_filter.dart`(`visibleToViewer` / `withoutBlocked` / `splitBlocked`):房间页、成员表、举报候选、我的房间、发现页(按房主)已接;**以后新增任何显示其他成员的地方(含「加油」这类互动的接收端)都要接**。`blockedUserIdsProvider` 为 null = 名单还没读到,这时只显示自己(防止被屏蔽的人启动时闪一下)。写入不等服务端确认(`settleWrite`,离线也立刻生效)。服务端在 `functions/src/partner_start/` 两个方向过滤,且在占用推送间隔之前。`blocks` 在账号删除清理列表里。开发者查看举报与屏蔽:`node scripts/list_safety_records.js`(要管理端凭证)。
- **上线安全网**(change `add-launch-safety-net`,2026-12-07,进行中):代码在 `lib/features/app_update/`。Remote Config 三个**字符串**参数:`min_supported_build`(低于它的构建号打开后只能去更新,`AppUpdateGate` 在 `MaterialApp.builder` 里换掉整个 Navigator;自己正在运动时等这张卡结束再挡;回到前台会重新拉设置)、`recommended_build`(登录后在房间 tab 提示一次,按设备记已提示的构建号)、`app_notice`(JSON `{"id","text":{语言键:正文},"url"}`,房间页顶部公告条,关掉的 id 按设备记)。空串 / 填错 = 不限制、无公告;比较的是构建号(`CFBundleVersion`),不是 1.0.0 这种版本名。「去更新」打开 `https://apps.apple.com/app/id6830678977`。**崩溃上报**走 Firebase Crashlytics(`lib/core/crash/`):debug 构建不上报、**不设置用户标识**;PrivacyInfo 与 ASC 隐私表里是「崩溃数据」「其他诊断数据」,不关联身份、用于 App 功能——要改同样三处一起改。dSYM 由 `scripts/build_ipa.sh` 在归档后上传(找 Xcode 为本仓库解析的 firebase-ios-sdk 包里的 `upload-symbols`,找不到只警告)。
- **实时连接短期凭证**(change `move-realtime-auth-to-server`,2026-12-09 已归档;**现状设计见 [docs/spec/capabilities/realtime-connection/design.md](docs/spec/capabilities/realtime-connection/design.md)**):callable **`issueRealtimeToken`**(`functions/src/realtime_token/`)已上线——只认登录 uid,凭证身份固定 `cofit-<uid>`(**App 里 `AblyService` 填的 clientId 必须同规则**)、只能在 `room:*` 上收发与上下线、1 小时,只交凭证字符串(`ably_flutter` 1.2.43 在 iOS 上解错凭证对象的到期时间,见上面设计文档 §2.1,升级插件时要重测)。服务端 key 是 Functions 密钥 `ABLY_SERVER_KEY`(Secret Manager,不进任何文件);**App 侧(T6,2026-12-08)**:`AblyService` 只填 clientId + `authCallback`(`lib/firestore/realtime_token_source.dart`,每次都领新的、失败抛异常绝不返回 null);读侧只认连接身份与内容里 `userId` 一致的在线成员与房间事件(`lib/firestore/realtime_identity.dart`)。debug 构建打印 `[realtime] token in …ms`。真服务冒烟 `functions/scripts/smoke_realtime_token.js`(用法见文件头)。房间页连不上满 15 秒就显示离线(`realtime_stall_watch.dart`)。⚠️ 新增 Functions 密钥时,第一次 CI 部署要给运行账号 `154412755372-compute@` 授权读该密钥,CI 账号缺权限会 403(本次由用户在 console 调整后重跑通过)。
- **养成 / 卡牌 / 经济的总设计**:[docs/growth_card_economy_design.md](docs/growth_card_economy_design.md)(2026-12-10;一种货币「汗滴」+ 四条进度,数值都是内容)。用户 2026-12-10 决定按它一路做下去、不等首发;落地顺序在该文档 §8。⚠️ 文档里「首发前不加任何东西」这一句已被用户推翻。
  - ⚠️ 带 `retry: true` 的函数,本机部署必须加 `--force`,否则命令在最后一步报错退出、什么都不部署。
- **个人运动汇总 + 周连胜**(change `add-workout-streak`,2026-12-10,进行中):Cloud Functions `workoutSummary`(`functions/src/workout_summary/`)在每条运动记录写入时,一个事务里更新 `users/{uid}/stats/summary`(累计张数、每天前 12 张计入奖励、一起做的张数、**成长点**、四类张数、每周活跃天数、连胜)、`stats/month_YYYY-MM`(每天张数,日历用)、`card_stats/{templateId}`(每张卡的次数,以后熟练度用)。客户端**只读、不自己算连胜**:服务端把「连胜几周、到哪天还算数、本周几天 / 要几天」都写好,客户端只拿今天去比(`streak/domain/streak_status.dart`)——换规则只改服务端。按记录 id 去重(`recentSessionIds`);汇总不存在 / `schemaVersion` 旧 / 周起始日变了 → 从全部运动记录重建(也就是老用户的回填)。规则是内容:Remote Config **服务端模板**字符串参数 `workout_summary_config`(空 = 每周 3 天算数、周一开始、每天 12 张计入、一起做 +1)。运动记录多了三个可选键 `utcOffsetMinutes` / `othersExercising` / `followedUid`(服务端据此算当地日期与「一起做」)。客户端在 `lib/features/workout_stats/`(读汇总)与 `lib/features/streak/`(今日面板 `streak` 模块、运动历史页的连胜 + 运动日历)。⚠️ 以后成长、熟练度、汗滴都从这份汇总出,加字段时改 `logic.ts` 的 `applySession` 并把 `SCHEMA_VERSION` +1 触发重建,不要另起一套计数。
- **房间互动:加油 / 跟一张 / 你不在时**(changes `add-cheer`、`add-follow-card`,2026-12-10,进行中):点**正在做卡**的朋友的小人 → `FriendActionsSheet`(一排表情 = 加油;能跟做时有「跟 TA 做」)。**加油**走两条路:房间实时消息 `type = cheer`(非动作事件,`RoomActivitySnapshot` 原样忽略,旧版本收到没反应)+ 给对方留一条 `users/{对方}/inbox/cheer_{我}_{对方的 sessionId}`(文档 id 保证一张卡一次)。`LiveCheersNotifier`(`lib/features/cheer/`)把消息变成小人头顶的表情,过屏蔽过滤;被加油的是自己且 App 在前台 → 删掉那条 inbox 记录(当场看到了)。**跟一张**:`followCardOf`(`action/domain/follow_card.dart`)按对方的状态组出要打的卡(时长 = 对方的剩余时间,对方的自建卡临时组一张),`OwnActionSessionNotifier.play(followedUid:)`;运动状态 / 开始事件 / 本机快照 / 运动记录都带可选的 `followedUid`;同拍 = 跟的人用被跟的人的相位 + 循环按系统时钟对齐(`AvatarRenderer.build(clockSynced:)`)。**你不在时**(`lib/features/inbox/`,今日面板模块 `away_inbox`,排在「刚才这张」后面):inbox 里没被当场看到的记录,「知道了」即删,7 天过期顺手删。⚠️ inbox 记录由**客户端**写、规则校验(同房间、对方没屏蔽我、id 规则),只放行 `cheer` / `follow`;以后带价值的种类(小礼物)必须由服务端写。⚠️ 实时连接没通时 `publishRoomEvent` 不报错(消息直接被丢),所以发加油 / 跟做前先看 `roomConnectionStatusProvider`。`inbox`、`stats`、`card_stats` 都在账号删除清理列表里。只需要「我是谁」的 provider 读 `currentUserIdProvider`(`auth/provider/auth_state_provider.dart`),测试里只用覆盖它。
- **成长 1.0 / 小人页 / 卡牌熟练度(种子版本)**(changes `add-character-growth`、`add-character-page`、`add-card-mastery`,2026-12-10,进行中,2026-12-11 合进 main,无设计稿):
  - **成长阶段是客户端算的内容**:成长点来自服务端汇总的 `growthPoints`;门槛在 Remote Config **客户端**字符串参数 `growth_stages`(空 = `{"thresholds":[0,4,30,120,360],"starEvery":150}`),`growthProgressOf`(`lib/features/growth/domain/growth_config.dart`)。服务端不知道阶段。派别 `factionOf`(某一类 ≥ 40% 且最多,否则均衡;不到 5 张不给)。
  - **形象 `AvatarLook`**(`avatar/domain/entity/avatar_look.dart`:身体色键、阶段、星、徽记)。自己的 `ownAvatarLookProvider`(growth);随在线状态的可选键 `data.avatar` 发给房间里的人,`RoomPresenceMember.look` 解析(旧版本不发 = 默认形象)。`AblyRuntimeNotifier._presenceData` 是整包内容的唯一拼装处;形象变了房间页会 `reassertPresence()`。
  - **身体色**:存 `users/{uid}.avatarConfig.bodyColor`(规则没改,`avatarConfig` 本来就是任意 map)。键只加不改 `white` / `coral` / `sun` / `sky` / `mint` / `lilac`,色值在 theme 层 `CoFitAvatarColors`(token `avatar.body.*`);**不提供 lime 系**(lime 是运动中与自己小人的描边色)。
  - ⚠️ **运动状态改用描边表示(对 #6b 定稿的改动;用户 2026-12-11 真机试过后认可)**:朋友的身体 = TA 自己的身体色(没选过是白);运动中 lime 描边、暂停 amber 描边、挂机无描边且整体 0.70 透明;离线仍是灰色。只改了 `AvatarBubble._resolveAppearance`。
  - **阶段的种子视觉**画在 `RigAvatarPainter`(`AvatarAppearance.growth`:阶段 2 外环、3 胸前徽记 = 最常做的类型的花色、4 虚线环、5 加粗加亮、星 = 环前沿的小圆点);阶段 → 记号的映射在 `avatar/presentation/avatar_look_appearance.dart`,房间里的小人与小人页共用。不动头顶、不改体形。
  - **小人页**:导航第三个位置是 `CharacterTabView`(`auth/presentation/view/`)——平时是 `CharacterPageView`(growth),点齿轮在**同一个位置**换成设置(`MyPageView(asSettings: true)`,去掉统计格与「运动」分组)。⚠️ 设置**不是压栈的页面**:退出登录 / 删除账号时整个 App 被换成登录页,压在上面的页面不会跟着消失。导航标签仍是「我的」,小人在界面上还没有名字(待用户定)。
  - **卡牌熟练度**:读 `card_stats.counted`,档位门槛在 Remote Config 客户端字符串参数 `mastery_tiers`(空 = `{"thresholds":[3,10,25,60]}`),`masteryOf`(`lib/features/mastery/domain/mastery.dart`)。界面只有牌库卡片下方的档位名 + 三个进度点(`LibraryTabBody.cardFooter`)与卡片详情里的「我和这张卡」;**卡面的档位效果没做**。
  - **补上的三项**(2026-12-11,**2026-12-11 合进 main,在 1.0.0 (16) 里**,用户还没看过):`AvatarLook` 多两个可选键 `habit`(习惯动作的动作 id)与 `levelUpAt`(这次打开 App 以来最近一次升阶的时刻)。**习惯动作**:`habitMotionOf`(`growth/domain/habit.dart`,阶段 ≥ 2 时做得最多的那张卡的动作)→ `AvatarMotionState.habit`,`AvatarBubble` 约每 24–42 秒让待机的小人做 3–4 秒(`AvatarMotionSequencer.playHabit`;不算运动中,没有描边)。**升阶时别人也看得到**:不发新的房间消息——看的一方比较同一个小人前后两次的 `levelUpAt`,换了新值且是刚才的就在头顶冒 🎉(一出现就带着的、离线变在线带来的不算)。**首次选色**:新用户在起名字页直接选(`CompleteOnboardingUsecase.execute(bodyColor:)`,不选也写 `white`);老用户资料里没有 `bodyColor` 键 = 没选过,小人页「外观」一行自己提醒(不弹窗),这时选白色也保存。
  - 没做的:招牌动作(自选)、图鉴页面、习惯动作的缩小版画法。阶段名、档位名及各语言译名都是暂定。
- **本周灯串 + 汗滴(第三期的种子版本)**(changes `add-room-weekly-goal`、`add-sweat-drops`,2026-12-11,进行中,无设计稿):
  - **灯串由服务端算**:`workoutSummary` 折叠完个人汇总后调 `lightRoomBulbs`(`functions/src/room_week/`),在这个人加入的**每个**房间的 `rooms/{roomId}/weeks/{周一日期}` 里点一盏(每个房间一个事务;按运动记录 id 去重;一周按**房主**的时区切;成员超过 12 人的房间不点)。三段目标 = 2 / 5 / 9 × 本周活跃人数(这周或上周点过灯、还在房间里的人,最少 2)。规则是内容:服务端模板字符串参数 `room_week_config`。客户端在 `lib/features/room_week/`,只读;灯串画成什么样在纯函数 `garlandOf`,被屏蔽的人点的灯不显示颜色。
  - **汗滴余额 = `stats/summary.sweatEarned`(做卡挣的,可从运动记录重算)+ `stats/wallet.bonus`(房间奖励)− `stats/wallet.spent`(花掉的)**。⚠️ 钱包故意和汇总分开:汇总会重建,钱包不能跟着被清掉;以后新的来源 / 去处都记进钱包与流水 `users/{uid}/sweat_ledger`(文档 id 就是幂等键),不要写进汇总。汇总 `SCHEMA_VERSION` 已升到 2(老记录补算汗滴)。
  - **花汗滴只走服务端**:callable `sendGift`(`functions/src/gift/`)核对同房间 / 屏蔽 / 一天一位朋友一件 / 余额,一个事务里写对方的 `inbox`(`type: gift`)、流水、钱包。`firestore.rules` 里客户端能创建的 inbox 种类仍只有 `cheer` / `follow`。价钱与礼物清单在 `gift_config`——**服务端模板与客户端模板各有一个同名参数,改价钱要两边一起改**(实际扣多少以服务端为准)。
  - 界面:房间页顶栏下方的灯串(点开说明面板:分段、上周明信片、贴纸)、小人页「汗滴」一行、朋友面板里的一排小礼物(朋友没在做卡时也能点开,面板里只有这一排)。汗滴不上房间主界面。
  - 没做的:本周卡、场地装饰的画面(方向走 `adopt-3d-room`)、明信片合影与存图、衣橱、今日目标 +10、礼物摆在台子边。⚠️ 周文档里留着点灯人的 uid,账号删除时客户端删不到(只有服务端能写),要补服务端清理。名字「汗滴」及各语言译名暂定。
- **法律文档**在 `docs/legal/`,随 main 推送由 GitSpec 工作流发布到 GitHub Pages;App 内地址只在 `lib/core/legal/legal_links.dart`(GitSpec slug 规则 `docs/legal/privacy.md` → `/co-fit/docs-legal-privacy`,改文件名必须同步改这里)。
- 深链 / 邀请链接(change `add-invite-landing`,2026-12-07,进行中):分享出去的是**网页链接 `https://cofit-lmdyd.web.app/r/<roomId>?h=<shareLinkHash>`**;旧的自定义 scheme `cofit://room/<roomId>?h=…` 不再生成,但**永远可解析**(Info.plist 已注册 `cofit` 与 Google 回跳两条 scheme)。拼装 / 解析 / 从文字里找链接的唯一事实源 `lib/features/invite/domain/invite_link_format.dart`;域名在 `invite_link_hosts.dart`——生成用的域名可由 Remote Config 字符串参数 `invite_link_host` 覆盖,但只认本版本清单 `InviteLinkHosts.recognized` 里的(必须与 `Runner.entitlements` 的 applinks 一致),`cofit-lmdyd.web.app` 永远不移除。托管在 `hosting/public/`(关联文件 `.well-known/apple-app-site-association` 只匹配 `/r/*`),push main 且 `hosting/**` 或 `firebase.json` 有改动时由 `deploy-hosting.yml` 部署;`firebase.json` 的 hosting `ignore` **不能用默认值**(会漏掉 `.well-known/`)。iOS 侧 `Runner.entitlements` 有 `applinks:cofit-lmdyd.web.app`(App ID 已开 Associated Domains)。⚠️ `Info.plist` 的 `FlutterDeepLinkingEnabled = false` **不能删**:删了 Flutter 会把网页链接当路由处理、处理不了就扔回 Safari,App 和 Safari 同时打开。⚠️ 冷启动的链接靠 `AppDelegate.swift` 的 `LaunchLinkForwarder` 交给 `app_links`(UIScene 下 `app_links` 6 收不到拉起 App 的链接;升级到 `app_links` 7 / Flutter 3.44 后删掉它)。debug 构建在收到链接时打印 `[invite] link …`,模拟器上用 `xcrun simctl openurl` 验证。
- **账号删除**(Apple 上架强制):`profile/usecase/delete_account_usecase.dart`。⚠️ 顺序不可调换——Firestore 清理必须在注销 Auth 用户**之前**,uid 失效后 rules 会拒绝一切写入、数据永久残留(已有单测锁住顺序)。Apple 账号会重新授权取新鲜 authorizationCode 用于 `revokeTokenWithAuthorizationCode`;邮箱账号无法静默重认证 → 抛 `ReauthenticationRequiredException`,UI 引导重登。

## 架构(SSOT)

**[.cursor/rules/flutter_architecture.mdc](.cursor/rules/flutter_architecture.mdc) 是前端架构的唯一权威文档**,与任何文档冲突时以它为准。要点:

- Clean Architecture:`domain/`(entity + repository 接口)← `usecase/` ← `presentation/` 与 `infrastructure/`(repository 实现)。
- Riverpod provider 是 DI 接线,放 `provider/`,不算独立分层。
- 纯展示组件(不 `ref.watch`)放 `presentation/widget/`;页面级(读 provider)放 `presentation/view/`。
- entity 用 `@freezed`;repository 接口在 domain,实现在 infrastructure。
- 现状约定:repository 实现实际放各 feature 的 `data/`(历史沿用,不迁移);action 特性旧 usecase 在 `domain/` 下(遗留,不迁移),新 usecase 一律放 `usecase/`。

已实现 feature:`room`(房间 CRUD/建房页/公开房间发现与搜索/presence/事件折叠/成员管理/举报/实时感知被移出与解散)、`auth`(Apple+Google+邮箱登录、bootstrap)、`profile`(资料/onboarding/账号删除)、`invite`(邀请深链)、`action`(动作卡模板/自建卡/牌组云端化/打卡历史/会话被杀恢复)、`avatar`(豆豆骨架引擎:Rig/MotionClip/PoseSampler,动作是数据不是代码,见 `docs/avatar_bean_spec.md`)、`ai_coach`(beta:A2UI 生成式 UI + Firebase AI Logic)、`home_sheet`(今日面板:台子 / 模块注册表 / 今日推荐,进行中)、`daily_goal`(今日进度:每日清零的进度与目标,进行中)、`workout_memo`(运动 memo:感受 / 一句话,进行中)、`notification`(伙伴开始运动推送:设备登记 / 设置 / 开始信号 / 点开进房间,进行中)、`block`(屏蔽用户:名单 / 过滤规则 / 确认面板 / 已屏蔽名单页,进行中)、`app_update`(必须更新页 / 建议更新提示 / 房间页公告,进行中)、`workout_stats`(服务端写的个人运动汇总:只读,进行中)、`streak`(周连胜模块 + 运动日历,进行中)、`cheer`(给正在运动的朋友加油,进行中)、`inbox`(「你不在时」:朋友留给我的小事,进行中)、`growth`(成长阶段 / 身体色 / 小人页,种子版本)、`mastery`(卡牌熟练度,种子版本)、`room_week`(房间的本周灯串:只读,种子版本)、`sweat`(汗滴:余额 / 送小礼物,种子版本)。`social` 仍是空目录。

**架构总览(现状)与踩坑清单:[docs/project_overview.md](docs/project_overview.md);用户流程与页面完成度:[docs/flows_status.md](docs/flows_status.md)。** 产品提案 / 行为规格 / 任务看板走 `solo-spec` skill,根目录 [docs/spec/](docs/spec/SPEC_SYSTEM.md)(随 docs 一起发布到 GitHub Pages,**内容公开**);产品讨论出结论、开始/结束一个 change 时先更新那里。 跨 feature 纯 UI 组件放 `lib/core/widget/`(确认弹窗一律用 `showCoFitConfirmSheet`,不要再写原生 AlertDialog;AppBar 里的主按钮一律用 `AppBarFilledAction`,直接放 `FilledButton` 会撑坏工具栏导致返回键失灵)。

- `dart format` 只跑在自己改的文件上,整目录 format 会把大量未格式化的历史文件卷进 diff。
- **运动零食定位下的卡片与牌组**(2026-12-06,changes `add-card-tags` / `complete-motion-clips` / `redesign-card-face` / `add-official-decks`,进行中,进首发):定位收到「短时间、无器械的小运动」;**器械卡不下架,靠官方牌组主推**(用户决议)。
  - **场景标签**:`CardSceneTag`(`quiet` / `desk` / `no_sweat` / `bed` / `walk`,键只加不改;数据里不认识的键忽略)。牌库筛选是多选取交集(规则在 `action/domain/card_scene_filter.dart`),自建卡没有标签。
  - **卡面 v2「豆豆姿势卡」**:主视觉是小人定格在这张卡的动作上(`MotionPoseFigure`,纯组件、不读 provider;定格时刻在 `avatar/presentation/motion_pose.dart`,默认循环正中,例外写在表里)。零件在 `action/presentation/widget/card_face_parts.dart`;类型花色 `ActionSuitMark` 与场景图标是没有设计稿的种子版本。卡面上的时长一律用 `cardDurationText`(45 秒的卡不能写成 1 分钟)。卡背、翻牌动画没做。
  - **动作**:40 张官方卡都有专属动作(`clips/` 下按批次分文件,统一登记在 `MotionClipLibrary`;加动作要同时加 `typeOf`、`motionDisplayName` 与四语文案,`motion_pose_test.dart` 会拦)。场地道具(椅子 / 桌子 / 墙)是 `MotionClip.props` 里的数据;手持道具(哑铃 / 跳绳)还没有。
  - **官方牌组**:SSOT 在 `firestore/deck_templates.json`,**随 App 打包、不部署到 Firestore**。牌组名四语存在 JSON 里,不进文案表。改它跑 `node tool/seed_card_templates.mjs --validate-only`。
  - **牌组动线**(change `redesign-deck-flows` + `add-official-decks`,2026-12-06,进行中):官方牌组**不改就直接当手牌用、要改才复制**;新用户不再播种任何牌组,手牌直接是第一副 `seed: true` 的官方牌组(解析顺序见 `resolveActiveDeck`,只有官方牌组对不上线上卡时 `EnsureFallbackDeckUsecase` 才建兜底牌组)。没改过名的副本按系统语言显示官方名(`deckDisplayNames`)。牌库 / 详情 / 卡片详情 / 房间共用的动线在 `action/presentation/deck_flows.dart`;「最近用过」只存本机。
- **界面文案一律进文案表**(change `add-i18n`,2026-12-05,进行中):支持 英文 / 日文 / 简体中文 / 繁体中文,跟随系统语言,其余语言显示英文。文案在 `lib/l10n/app_{en,ja,zh,zh_Hant}.arb`(英文是模板;`app_zh.arb` = 简体),取用一律 `context.l10n.<键>`(`lib/core/l10n/l10n.dart`),**代码里不再写给人看的字面量**;语言清单、回退规则与数据里的语言键(`en` / `ja` / `zh-Hans` / `zh-Hant`,只加不改)在 `AppLocale`。改完 arb 跑 `fvm flutter gen-l10n`,生成的 `lib/l10n/generated/` 要提交。键名、占位符、并行抽取的规矩见 [docs/spec/changes/add-i18n/design.md](docs/spec/changes/add-i18n/design.md)。没有挂多语言代理的树(只包一层 `MaterialApp` 的 widget test、widgetbook)里 `context.l10n` 给的是简体中文,所以断言中文的旧测试不用改。文案表按 feature 分区(`"@_AUTH": {}` 这样的标记行),加键只加在自己的分区里;日期用 `l10n.monthDay(...)` 等(`lib/core/l10n/l10n_dates.dart`),不要直接 new `DateFormat`;没有 `context` 的一次性场合用 `appLocalizationsProvider`。domain / usecase 不产生给人看的句子,只给键,显示文字在 presentation 按键取(例:`daily_goal_texts.dart`、`card_prescription_text.dart`、`motion_names.dart`)。`room` / `invite` 已于 2026-12-06 抽完(之后改这两个目录同样走文案表);`ai_coach` 与 `widgetbook` 不抽。登录等失败提示不显示 Firebase / 异常的原始文字(`auth/presentation/auth_error_text.dart` 按错误码取文案)。法律文档有英文 / 日文译本(`docs/legal/*-en.md`、`*-ja.md`,以中文原文为准),`LegalLinks.privacyPolicyFor(tag)` 按界面语言选。

## UI 大改造(进行中)

设计定稿与交接说明在 [docs/README.md](docs/README.md),视觉参考在 [docs/design_reference.html](docs/design_reference.html)(定稿锚点:`#6b` 主界面、`#12b` 牌库、`#13a` token 表)。进度与数据缺口记录在 [docs/ui_overhaul/STATUS.md](docs/ui_overhaul/STATUS.md)。

**任何 UI 实现/改造任务,先调用 `ui-implementation` skill;涉及新增或修改设计数值(颜色/间距/圆角/字体等)时,调用 `design-tokens` skill。** 核心铁律(细节见 skill):

1. 组件只引用语义 token(`Theme.of(context).extension<CoFitColors>()!` 等),**禁止裸 hex、禁止 magic number**。
2. 新数值先进 [lib/core/theme/tokens/cofit.tokens.json](lib/core/theme/tokens/cofit.tokens.json)(W3C DTCG 格式),再同步到 Dart theme 文件。
3. 不照搬 HTML 参考稿的绝对尺寸——按响应式规则实现,兼容不同设备。
4. 做功能组件前先读该 feature 的 `domain/entity/` 与数据模型,按数据模型设计。
5. 设计与数据模型不匹配时,**停下来问用户**,不要擅自决定。
6. 设计中尚无对应功能的组件:按 stub 协议做简单组件 + 预估数据模型 + 简单跳转,并登记到 STATUS.md。
