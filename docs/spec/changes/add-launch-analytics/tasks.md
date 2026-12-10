# Tasks: add-launch-analytics

## Now
2026-12-10:**T10 / T11 的操作步骤写好了**([docs/analytics/ga4_setup.md](../../../analytics/ga4_setup.md));`completed` 改为需登记维度。下一步用户:按文档登记 16 个维度 → TestFlight 再走一遍 → 第二天建好的探索里看到数。
2026-12-10:**T9 完成**——用户在 TestFlight (15) 上走完整条上线漏斗,DebugView 里事件都看到了。下一步用户:T10 在 Firebase console 登记自定义维度,之后 T11 在 GA4「探索」建三条漏斗(agent 可以写操作步骤)。
2026-12-09:**1.0.0 (15) 已上 TestFlight 内部组**(`5b89f01`),含 TestFlight 自动开调试模式(`f4212c7`)。下一步用户:装 (15),在 DebugView(左上角选自己的设备)走一遍 T9,顺便确认 TestFlight 真机上确实进了 DebugView;之后 T10 / T11。
2026-12-10:**TestFlight 真机进 DebugView 确认可用**(过程与结论见 T9 下):装好新版本后完全关掉再开一次;DebugView 显示约有 2 分钟延迟。下一步用户:继续在 DebugView 里走完 T9 的整条漏斗,之后 T10 / T11。
2026-12-09:T9 卡住的原因查清——TestFlight 包进不了 DebugView(见 T9 下)。用户确认 GA4 有数据、实时报告能看到但慢,要进 DebugView → **TestFlight 与开发构建改为自动打开调试模式**(`AppDelegate.swift` 的 `AnalyticsDebugMode`,App Store 包不开)。
2026-12-09:**1.0.0 (14) 已上 TestFlight 内部组**(`7d63544`),含 T5。下一步用户:用 (14) 在 DebugView 走一遍全部上线漏斗(T9),之后 T10 / T11。
2026-12-09(实现):**T5 完成,agent 的任务全部做完**——邀请两条事件接上(详见 T5 下),全量 969 个测试通过,未提交、未进包。下一步在用户:下一个 TestFlight 包(14)里用 DebugView 走一遍全部上线漏斗(T9,含分享和点开邀请),之后 T10 登记维度(多了 `link_kind`、`signed_in`)、T11 建漏斗。
2026-12-07(实现):T2–T4、T6、T7、T8 完成,已推送 main,**2026-12-07 打进 1.0.0 (11) 上传 TestFlight**。T3 / T4 由两个子代理并行做,T2 / T6 / T7 在主会话做;相关测试与全量测试见各任务下。**下一步**:T5 等 `add-invite-landing` 的 T5 / T6;用户侧 T9(真机 / TestFlight 上 DebugView 走一遍)可以用 1.0.0 (11) 做(邀请两条要等 T5)。
2026-12-07:T1 已登记,**用户同日按默认确认**;下一步 T2–T4、T6、T7(T5 等 `add-invite-landing`)。原记录:T1 已登记,等用户过目事件表([docs/analytics/events.md](../../../analytics/events.md)「上线漏斗」一节与参数表里标「待过目」的行)。事件名上线后不能改,过目前不写代码。
过目后可以接着做 T2、T3、T4、T6、T7;T5 里「App 被邀请链接打开」要等 `add-invite-landing` 的 T5 / T6(`link_kind` 的取值也等它的 T3 定下链接格式)。
本 change 会改 `lib/features/room/`、`lib/features/invite/`、`lib/features/welcome_tour/`:和 `add-invite-landing` 改同一批文件时串行做;这些目录的文案 `add-i18n` 已于 2026-12-06 先抽完——改动时新增的文字直接进文案表(`context.l10n`),不要再写中文字面量。
**等用户回答**(登记里先按默认写了):① 北极星按「在线」算(`others_active` ≥ 1),`others_exercising` 作更严格的口径;② `invite_shared` 在分享面板关上时都发,用 `completed` 区分选没选分享对象;③ 今日面板只记用户自己的展开 / 收起,自动的不记;④ 被自己屏蔽的人不算「别人」;⑤ 演示房间要不要再记「跳过 / 看完」(默认不记,不在提案范围)。

## M1 · 登记与规则
- [x] T1 在 `docs/analytics/events.md` 登记新事件与参数:`tour_started`、`tour_card_played`、`sign_up_completed`、`onboarding_completed`、`room_created`、`room_joined`(`source` = invite / discover / id)、`invite_shared`、`invite_link_opened`;`card_completed` 加 `others_active`(0 / 1 / 2 三档,2 表示 2 人及以上)与 `others_exercising`(1 / 0)— owner: agent · verify: 用户过目事件表(事件名上线后不能改) · done 2026-12-07(用户按默认确认)
  - 2026-12-07: 已登记到 `docs/analytics/events.md`「上线漏斗(add-launch-analytics)」:任务里的 8 个事件 + `card_completed` 的两个参数,另按 T7 补了今日面板的 `home_sheet_toggled`(`expanded`、`gesture`)、`home_module_tapped`(`module`)与 `card_started` 的 `from_recommendation`;`sign_up_completed` 带 `method`、`room_created` 带 `visibility`、`invite_shared` 带 `source` 与 `completed`、`invite_link_opened` 带 `link_kind` 与 `signed_in`。常用分析写了三条漏斗,并注明邀请漏斗是不同的人、只能比次数。**等用户过目**,未写代码
- [x] T2 「完成时房间里有没有别人」的计算:纯函数,输入完成那一刻各房间的在线与运动状态,输出分档;自己不算;同时在多个房间时取人最多的那个 — owner: agent · after: T1 · verify: 单测(只有自己、1 人、3 人、多个房间、对方离线) · done 2026-12-07
  - `room/domain/room_company.dart` `roomCompanyOf`;人数一样时取有人在运动的那个;同一人多端在线算一个人;屏蔽名单还没读到时谁都不算(和房间页一致)。读当前房间状态:`room/provider/room_company_provider.dart`(运动状态和房间页同一取法:事件流里的会话优先,按完成时刻判断有没有到点)。测试:`test/features/room/domain/room_company_test.dart`(10 个)、`test/features/room/provider/room_company_provider_test.dart`(3 个)

## M2 · 接入
- [x] T3 演示房间与注册:`tour_started`、`tour_card_played`、`sign_up_completed`(带登录方式)、`onboarding_completed` — owner: agent · after: T1 · verify: 用假的统计入口做 widget / 单测,断言事件与参数 · done 2026-12-07
  - 位置见 events.md。Apple / Google 看登录结果的 `isNewUser`(auth 的 usecase 本来就返回登录结果,没改接口;Apple 凭证代码没动);邮箱注册成功即发。统计入口在 await 之前取(登录成功后本页可能已被换掉)。测试:`welcome_tour_view_test.dart` 组「使用统计」(4 个)、`test/features/auth/presentation/view/login_page_sign_up_analytics_test.dart`(8 个:三种方式的新账号 / 老账号 / 失败)、`test/features/profile/presentation/view/onboarding_page_view_test.dart`(2 个)
- [x] T4 房间:`room_created`、`room_joined`(三种来源)— owner: agent · after: T1 · verify: 同上 · done 2026-12-07
  - 位置见 events.md。「原来就在」:邀请预览用已有的 `alreadyJoined`;输入房间号先看已加入房间列表;「发现」只对没加入的房间打开预览。已知小出入:加入写成功后刷新房间列表失败时页面报加入失败,用户重试会再发一条 `room_joined`(少见)。测试:`test/features/room/presentation/room_create_join_analytics_test.dart`(8 个)、`test/features/invite/presentation/invite_preview_sheet_analytics_test.dart`(3 个)
- [x] T5 邀请:`invite_shared`(建房后的分享、房间菜单里的分享)、`invite_link_opened`(新旧两种链接)— owner: agent · after: T1,`add-invite-landing` T5 · verify: 同上 · done 2026-12-09
  - `invite_shared`:分享面板换成可替换的 `InviteSharer`(`invite/domain/invite_sharer.dart`,实现 `invite/data/share_plus_invite_sharer.dart`),记录集中在 `invite/presentation/share_invite.dart`;建房后的邀请卡改由调用方传 `onShare`。系统不告诉结果(`unavailable`)或分享出错时不记。
  - `invite_link_opened`:链接流带上写法(`InviteLinkFormat.kindOf`);冷启动时链接可能比登录态先到,等登录态第一个值再判断 `signed_in`(等的期间保持监听,Riverpod 3 会暂停没人听的 provider)。粘贴的邀请不记。
  - 测试:`test/features/invite/invite_analytics_test.dart` 12 个(打开链接 6、写法 1、分享 5);`fvm flutter analyze` 无问题,全量 969 个通过。已推 main(`5e03b19`),打进 1.0.0 (14)。
- [x] T6 `card_completed` 带上 T2 的分档 — owner: agent · after: T2 · verify: 单测 · done 2026-12-07
  - 算不出来时不带这两个参数,完成照常记下。测试:`own_action_session_notifier_test.dart` 组「card_completed 带上房间里有没有别人」(3 个)
- [x] T7 今日面板:展开 / 收起、模块点击、从推荐出牌(原 `add-usage-analytics` T8)— owner: agent · after: T1 · verify: 单测 · done 2026-12-07
  - 展开 / 收起:台子控制器在点 / 拖动松手且状态真的变了时回调,拖一小段弹回、自动展开收起都不发(`home_stage_test.dart` 组「用户自己展开 / 收起才回调」4 个)。模块点击:今日推荐、今日进度(点了有反应时)发;「刚才这张」本身不可点(`home_sheet_module_test.dart`、`daily_progress_module_test.dart` 各加断言)。从推荐出牌:`play` 的参数(`own_action_session_notifier_test.dart` 2 个);「推荐停在的卡 → 接下来打出的是它」的判断在房间页,没有 widget 测试,T9 真机走一遍时顺带看 DebugView

## M3 · 后台与验收
- [x] T8 复核隐私三处是否需要改(预期不需要:类别仍是「产品交互」、不关联身份)— owner: agent · verify: 把结论写在本任务下 · done 2026-12-07
  - 结论:**不用改**。新参数都是我们定的取值或封顶的人数(登录方式、公开与否、0 / 1 / 2、模块 id、点 / 拖),不含任何人的 id、昵称、房间 id 或用户内容;「房间里有几个人」只到 2 人封顶,认不出是谁。隐私政策的「使用数据统计」一条写的是「例如…」,注册、建房、加入房间都属于「功能的使用情况」;PrivacyInfo 与 ASC 仍是「产品交互」、不关联身份、用于分析。
- [x] T9 真机或 TestFlight 包上走一遍:演示房间 → 注册 → 建房 → 分享 → 另一台点链接进房 → 两人各完成一张卡;Firebase console → Analytics → DebugView 里看到全部事件 — owner: me · after: T3–T7 · verify: 截图或口头确认 · done 2026-12-10(用户口头确认:TestFlight (15),全部事件在 DebugView 看到)
  - ⚠️ 2026-12-09 用户用 (14) 分享邀请,DebugView 里什么都没有:**DebugView 只显示开了调试模式的设备**,调试模式原本靠启动参数 `-FIRDebugEnabled` 打开,TestFlight 安装的包带不了。事件本身照常上传(release 构建攒批,最多约一小时),GA4 实时报告里能看到(用户确认)。
  - 改法(2026-12-09,用户要进 DebugView):`AppDelegate.swift` 的 `AnalyticsDebugMode` 在 Firebase 初始化前写调试开关(UserDefaults `/google/measurement/debug_mode`),每次启动按安装来源重写——模拟器、带描述文件的包(Xcode 装到真机)、收据文件名是 `sandboxReceipt` 的包(TestFlight)开,其余(App Store)关。注意模拟器的收据文件名也是 `receipt`,只看收据会误判成 App Store;Runner target 的 Debug 配置没有 Swift 的 `DEBUG` 条件,不能用 `#if DEBUG`。**从 (15) 起 TestFlight 包装上就进 DebugView**;(14) 及更早的包仍然不进。
  - 验证:iPhone 17 模拟器(iOS 26.3)debug 构建,SDK 日志 `looked up value 1 for key /google/measurement/debug_mode`、`[I-ACS023073] Debug mode is enabled. Marking event as debug and real-time`(`tour_started`),随即上传成功(204)。第一版只看收据时同一台模拟器读到的是 0,已改。
  - 真机(2026-12-09 至 12-10,用户 iPhone 15 / iOS 26.5.2 上的 TestFlight (15),用数据线读 App 数据):① 开关写成了「开」,安装来源判断对。② 装好后的第一段使用、以及一次 43 分钟后的再打开(不一定是新进程),DebugView 里都没有。③ 反汇编 GoogleAppMeasurement 12.19.3:SDK 先判断「是不是 App Store 安装」(模拟器、收据名 `sandboxReceipt` 都不算;逻辑与开源 GoogleUtilities 的 `isFromAppStore` 相同),不是才读这个开关;开关的名字与存放位置和我们写的一致。④ 用 `devicectl` 带 `-FIRAnalyticsDebugEnabled` 启动 → 出现在 DebugView。⑤ 之后**不带参数**完全关掉再打开 → 事件也进 DebugView;手机上事件 1.3 秒内就上传完,**DebugView 里约 2 分钟后才一齐显示**(延迟在 Firebase 那边)。结论:可用;装好新版本后的第一次启动可能不算(firebase-ios-sdk#14182 有人报告真机要第二次启动才生效,② 也符合,但没单独确认),所以**装好后完全关掉再开一次**。
  - 调试模式的事件**照常进 GA4 报表与 BigQuery**,不会因此丢掉 TestFlight 测试者的数据(Firebase DebugView 文档:要排除得自己在 GA4 建「开发者流量」数据过滤并设为生效,默认没有)。以后要是开了这个过滤,TestFlight 上的所有事件都会被排除。
- [ ] T10 Firebase console → Analytics → 自定义定义:把 `method`、`visibility`、`others_active`、`others_exercising`、`module` 登记为自定义维度(`source` 之前登记过就不用再登;T5 接上后再加 `link_kind`、`signed_in`;2026-12-10 再加 `completed`,邀请漏斗要用;不登记的话报表里筛不了)— owner: me · after: T9 · verify: 用户确认
  - 2026-12-10:操作步骤写在 [docs/analytics/ga4_setup.md](../../../analytics/ga4_setup.md)「T10」,连同牌组(`redesign-deck-flows` T18)和通知的维度一共 16 个,一次登完
- [ ] T11 在 GA4「探索」里建三条漏斗并存好:① `tour_started` → `sign_up_completed` → `onboarding_completed` → `room_joined` 或 `room_created` → `card_completed`;② `invite_shared` → `invite_link_opened` → `room_joined`(source = invite);③ `card_completed` 中 `others_active` ≥ 1 的用户占周活跃用户的比例 — owner: me(agent 可以写操作步骤)· after: T10 · verify: 用户确认能看到数
  - 2026-12-10:操作步骤写在 [docs/analytics/ga4_setup.md](../../../analytics/ga4_setup.md)「T11」:① 漏斗探索;② 发邀请和点链接是不同的人,做成一张三个次数的表;③ 两个标签页手算比例;另附 `add-usage-analytics` T7 的推送漏斗(④)
