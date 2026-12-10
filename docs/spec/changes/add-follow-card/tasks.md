# Tasks: add-follow-card

## Now
2026-12-10:agent 任务(T1–T9)全部完成,代码在分支 `claude/growth-loop` 上(`9f3ad25`),**没合进 main**;它用到的规则已于 2026-12-10 从分支手动部署上线。
下一步在用户:真机双账号走一遍(T10)。
没验证的:两台设备上倒计时是否对齐、两个小人是否同拍、被跟的人看到提示——都没有实机跑过;房间主页面里的接线没有自动化测试。

## M1 · 跟做
- [x] T1 运动状态与房间事件带 `followedUid`(`UserActivityStatusEntity`、`ActionSession`、`action_started`、presence)— owner: agent · verify: 单测 · done 2026-12-10
  - evidence: `friend_interactions_test.dart`「运动状态里的『跟着谁』」3 项(开始事件、在线名单状态、序列化)
- [x] T2 `follow_card.dart`:能不能跟、要打出的卡 — owner: agent · verify: 单测 · done 2026-12-10
  - evidence: `test/features/action/domain/follow_card_test.dart` 9 项
- [x] T3 `OwnActionSessionNotifier.play(followedUid:)`、快照与补记带 `followedUid`、完成时写进记录、给对方留 inbox 记录 — owner: agent · after: T1, T2 · verify: notifier / usecase 单测 · done 2026-12-10
  - evidence: `own_action_session_notifier_test.dart`「跟着朋友做」9 项(直接用这张卡、事件与状态带 followedUid、给对方留言、留言失败不影响、开始失败、埋点、做完写进记录、快照与补记、冷启动恢复)
- [x] T4 朋友面板里的「跟 TA 做」+ 房间页接线 + 失败提示 — owner: agent · after: T3, add-cheer T5 · verify: widget test · done 2026-12-10
  - evidence: 面板按钮:`friend_interactions_test.dart`「可以跟做」;房间页 `_followFriend`(按此刻状态重算、连接没通或对方已做完 → 提示没有开始)没有自动化测试
- [x] T5 同拍:相位种子用被跟的人 + 循环按时钟对齐 — owner: agent · after: T1 · verify: renderer 单测 · done 2026-12-10
  - evidence: `friend_interactions_test.dart`「跟做:跟的人用被跟的人的相位…」「按时钟对齐的循环进度」;离屏渲染里两个小人姿势一致
- [x] T6 被跟的人的提示(前台 SnackBar,并删掉 inbox 记录)— owner: agent · after: T3 · verify: 单测 · done 2026-12-10
  - evidence: `followersOfSelfProvider` 2 项;房间页 `_onFollowedBy`(前台才提示并删记录)没有自动化测试
- [x] T7 埋点:`card_started` 加参数 `followed`,登记到 events.md — owner: agent · done 2026-12-10
  - evidence: `AnalyticsEvents.pFollowed`,登记在 events.md;notifier 测试断言 followed = 1 / 0
- [x] T8 文案四语 — owner: agent · done 2026-12-10
  - evidence: `followAction` / `followStarted` / `followStartFailed` / `followNotice` 四语(在 `@_CHEER` 分区)
- [x] T9 全量 analyze + test — owner: agent · after: T1–T8 · done 2026-12-10
  - evidence: 同 add-cheer T10

## M2 · 上线(me)
- [ ] T10 真机双账号:A 做卡 → B 跟做 → 倒计时对齐、两个小人同拍、A 看到提示;A 提前结束不影响 B;B 的记录计入今日进度;A 在后台时 → 回来在「你不在时」看到 — owner: me · after: T9, add-cheer T11 · verify: 用户确认
