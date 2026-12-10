# Tasks: add-usage-analytics

## Now
2026-12-10:T6 完成(随 add-launch-analytics T9 一起确认)。还剩用户:T5(ASC 的 App 隐私表)、T7(GA4 漏斗)。
2026-12-05(对账):M1 的代码已提交并上线——`129e05e`(2026-11-26)接入 Firebase Analytics 与 8 个事件(推送相关 6 个 + 出牌 / 完成),隐私政策、PrivacyInfo、上架文档的 App Privacy 表同步;随 1.0.0 (7) 上 TestFlight。agent 任务 T1–T4、T9 完成。
还剩 me:T5(App Store Connect 的 App 隐私表——提交审核前必须改,否则和 PrivacyInfo、隐私政策对不上)、T6(在 Firebase 后台看到事件)、T7(GA4 漏斗,T6 之后)。还剩 agent:T8(今日面板事件)没有写;`add-launch-analytics` 的提案(2026-12-05,尚未提交)写了把它并入那边的 T7,但本 change 的 proposal Decisions 里没有这条记录,所以这里没有标掉。
没确认的:隐私政策的文字原先写「等用户确认后提交」,现在已随 `129e05e` 提交并发布,没有找到用户确认的记录;proposal 里「不上报用户 id、不收集广告标识符」一条仍标着用户未确认。

## M1 · 接入与推送事件
- [x] T1 加 `firebase_analytics`;`lib/core/analytics/`(tracker 接口、Firebase 实现、no-op、事件名表)— owner: agent · done 2026-11-26
  - evidence: analyze 无问题;单测环境自动 no-op,全量测试通过
- [x] T2 事件:`push_offer_shown` / `push_offer_result` / `push_permission_result` / `push_opened` / `push_setting_changed` / `room_push_muted` / `card_started` / `card_completed` — owner: agent · done 2026-11-26
- [x] T3 Info.plist 关掉 ad storage / ad user data / ad personalization / IDFV / 屏幕自动上报;不调用 setUserId — owner: agent · done 2026-11-26
- [x] T4 `PrivacyInfo.xcprivacy` 加 产品交互 / 设备 ID(不关联、分析);隐私政策 §1 §2 §4 §5;`docs/release` 的 App Privacy 表 — owner: agent · done 2026-11-26
- [ ] T5 App Store Connect → App 隐私:按 `docs/release/app_store_connect_testflight.md` §5.1 新增「使用数据 → 产品交互」「标识符 → 设备 ID」(都不关联身份、不追踪、用途:分析)— owner: me · verify: 用户确认
  - 对账 2026-12-05: 网页上的表有没有改,未能确认(没有查 App Store Connect)。仓库这一侧已就绪:`docs/release/app_store_connect_testflight.md` §5.1 有「使用数据 → 产品交互」「标识符 → 设备 ID」两行;`ios/Runner/PrivacyInfo.xcprivacy` 有 ProductInteraction / DeviceID(用途 Analytics)
- [x] T6 Firebase console → Analytics → DebugView 或 Realtime 里看到事件(真机或 TestFlight 包)— owner: me · verify: 截图 / 口头确认 · done 2026-12-10(用户确认:GA4 实时报告里有数据;TestFlight (15) 上 DebugView 里看到全部上线漏斗事件,见 add-launch-analytics T9)
  - 对账 2026-12-05: 没有找到截图或确认的记录。1.0.0 (7) 的 TestFlight 包已带这 8 个事件(`docs/analytics/events.md`「加入版本」一列),可以直接用它看
- [ ] T7 GA4 里建一个漏斗:`push_opened` → 30 分钟内 `card_started` — owner: me · after: T6
  - 2026-12-10:步骤见 [docs/analytics/ga4_setup.md](../../../analytics/ga4_setup.md)「④ 推送带动出牌」,和 `add-launch-analytics` T11 一起建
- [x] T9 事件表 `docs/analytics/events.md`(事件、参数、屏幕 ID、常用分析)— owner: agent · done 2026-11-26

## M2 · 今日面板
- [x] ~~T8 面板展开 / 收起、模块点击、从推荐出牌 — owner: agent~~ dropped: 2026-12-05 移到 `add-launch-analytics` 的 T7 做(见 proposal Decisions)
  - 对账 2026-12-05: 没有实现——`AnalyticsEvents` 里只有 M1 的 8 个事件,`lib/features/home_sheet/` 与房间页的面板逻辑没有上报这些事件,`docs/analytics/events.md` 也没有登记。`add-launch-analytics`(2026-12-05 的提案,未提交)的 Decisions 写了把本任务并入它的 T7;本 change 的 proposal 没有对应记录,所以保留为未完成,没有标 dropped
