# Tasks: add-cheer

## Now
2026-12-10:agent 任务(T1、T3–T10)全部完成,代码在分支 `claude/growth-loop` 上(`9f3ad25`),**没合进 main**;规则已于 2026-12-10 从分支手动部署上线。
下一步在用户:真机双账号走一遍(T12);之后合进 main 并推送(T11)。
没验证的:实时链路(发加油 → 对方与第三人看到、对方在后台时留到「你不在时」)只有单测,没有用两个账号跑过;房间主页面里的接线(`_onFriendTap` / `_sendCheer` / `_onFollowedBy`)没有自动化测试;界面只做过离屏渲染。

## M1 · 数据与规则
- [x] T1 `firestore.rules`:`users/{uid}/inbox` 一段(design.md §4)— owner: agent · verify: `functions/test/rules.emu.test.ts` 新增用例 · done 2026-12-10
  - evidence: `functions/test/rules.emu.test.ts`「inbox」8 项(同房间可留、一张卡一条不能改、id 规则、不能冒充 / 给自己、不同房间、被屏蔽、只放行 cheer / follow、本人可读可删别人不可读),模拟器 71 项全过
- [x] T2 用户确认 T1 的 diff — owner: me · after: T1 · verify: 用户回复 · done 2026-12-10
  - evidence: 规则改动在对话里贴过;用户选择「只部署规则和函数」
- [x] T3 账号删除清理列表加 `inbox` — owner: agent · verify: rules 测试的清理用例 · done 2026-12-10
  - evidence: `FirebaseUserDataEraser._subcollections` 加 `inbox`;rules 测试的清理用例含它

## M2 · 加油
- [x] T4 `lib/features/cheer/`:表情清单、`SendCheerUsecase`(实时消息 + inbox)、`LiveCheersNotifier`(过屏蔽过滤、到时消失、当场看到则删记录)— owner: agent · verify: 单测 · done 2026-12-10
  - evidence: `test/features/cheer/cheer_test.dart` 20 项(表情、消息解析、发送用例、显示 / 到时消失 / 替换 / 屏蔽 / 太旧 / 前台才删记录)
- [x] T5 `RoomScene` 好友小人可点;`FriendActionsSheet`;小人头顶冒表情(`AvatarBubble`)— owner: agent · after: T4 · verify: widget test + 离屏渲染 · done 2026-12-10
  - evidence: `test/features/room/presentation/widget/friend_interactions_test.dart`(面板 5 项、RoomScene 点朋友 / 头顶表情 / 同拍 4 项);离屏渲染看过面板与头顶表情
- [x] T6 埋点 `cheer_sent` 登记并接上 — owner: agent · verify: 单测 · done 2026-12-10
  - evidence: `AnalyticsEvents.cheerSent` + `pEmoji`,登记在 docs/analytics/events.md「房间互动」;在 `_sendCheer` 发出后记(房间主页面没有自动化测试,这一处靠读代码)

## M3 · 你不在时
- [x] T7 `lib/features/inbox/`:entity、repository、provider(过滤屏蔽与过期)— owner: agent · verify: 单测 · done 2026-12-10
  - evidence: `test/features/inbox/inbox_test.dart` 14 项(entity、分拣规则、provider:过滤 / 清理过期 / 知道了 / 当场看到 / 删不掉不抛 / 未登录)
- [x] T8 今日面板模块 `away_inbox`(默认排在「刚才这张」后面)+「知道了」+ 埋点 `away_inbox_dismissed` — owner: agent · after: T7 · verify: widget test · done 2026-12-10
  - evidence: `test/features/inbox/away_inbox_view_test.dart` 11 项(不出现、两种句子、读不到名字、只列 3 条、屏蔽、知道了 + 埋点、条数封顶、默认顺序)
- [x] T9 文案四语(`@_CHEER`、`@_INBOX`)— owner: agent · done 2026-12-10
  - evidence: 四个 arb 的 `@_CHEER`(14 键,含跟做的 4 条)、`@_INBOX`(7 键),`arb_consistency_test` 通过
- [x] T10 全量 analyze + test — owner: agent · after: T1–T9 · done 2026-12-10
  - evidence: 2026-12-10:`fvm flutter analyze` No issues;`fvm flutter test` 1085 项通过;`functions` 单测 81 项、模拟器 71 项通过

## M4 · 上线(me)
- [ ] T11 推送 main 后确认 `deploy-rules.yml` success — owner: me · after: T2, T10
  - 2026-12-10:规则已经**从分支手动部署**上线(`inbox` 一段在内,见 add-workout-streak tasks 的部署记录),不是 CI;分支合进 main 并推送后这一条才算完成
- [ ] T12 真机双账号:A 做卡 → B 点 A 的小人加油 → A、B 与第三人都看到表情;A 切后台时被加油 → 回来看到「你不在时」;「知道了」后消失;屏蔽后不出现 — owner: me · after: T11 · verify: 用户确认
