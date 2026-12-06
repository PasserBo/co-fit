# Tasks: add-launch-analytics

## Now
2026-12-05:提案已确认,未开始。T1(登记事件)可以马上做。
T5 里「App 被邀请链接打开」要等 `add-invite-landing` 的 T5 / T6;其余不依赖别的 change。
本 change 会改 `lib/features/room/`、`lib/features/invite/`、`lib/features/welcome_tour/`:和 `add-invite-landing` 改同一批文件时串行做;这些目录的文案 `add-i18n` 已于 2026-12-06 先抽完——改动时新增的文字直接进文案表(`context.l10n`),不要再写中文字面量。

## M1 · 登记与规则
- [ ] T1 在 `docs/analytics/events.md` 登记新事件与参数:`tour_started`、`tour_card_played`、`sign_up_completed`、`onboarding_completed`、`room_created`、`room_joined`(`source` = invite / discover / id)、`invite_shared`、`invite_link_opened`;`card_completed` 加 `others_active`(0 / 1 / 2 三档,2 表示 2 人及以上)与 `others_exercising`(1 / 0)— owner: agent · verify: 用户过目事件表(事件名上线后不能改)
- [ ] T2 「完成时房间里有没有别人」的计算:纯函数,输入完成那一刻各房间的在线与运动状态,输出分档;自己不算;同时在多个房间时取人最多的那个 — owner: agent · after: T1 · verify: 单测(只有自己、1 人、3 人、多个房间、对方离线)

## M2 · 接入
- [ ] T3 演示房间与注册:`tour_started`、`tour_card_played`、`sign_up_completed`(带登录方式)、`onboarding_completed` — owner: agent · after: T1 · verify: 用假的统计入口做 widget / 单测,断言事件与参数
- [ ] T4 房间:`room_created`、`room_joined`(三种来源)— owner: agent · after: T1 · verify: 同上
- [ ] T5 邀请:`invite_shared`(建房后的分享、房间菜单里的分享)、`invite_link_opened`(新旧两种链接)— owner: agent · after: T1,`add-invite-landing` T5 · verify: 同上
- [ ] T6 `card_completed` 带上 T2 的分档 — owner: agent · after: T2 · verify: 单测
- [ ] T7 今日面板:展开 / 收起、模块点击、从推荐出牌(原 `add-usage-analytics` T8)— owner: agent · after: T1 · verify: 单测

## M3 · 后台与验收
- [ ] T8 复核隐私三处是否需要改(预期不需要:类别仍是「产品交互」、不关联身份)— owner: agent · verify: 把结论写在本任务下
- [ ] T9 真机或 TestFlight 包上走一遍:演示房间 → 注册 → 建房 → 分享 → 另一台点链接进房 → 两人各完成一张卡;Firebase console → Analytics → DebugView 里看到全部事件 — owner: me · after: T3–T7 · verify: 截图或口头确认
- [ ] T10 Firebase console → Analytics → 自定义定义:把 `source`、`others_active`、`others_exercising` 登记为自定义维度(不登记的话报表里筛不了)— owner: me · after: T9 · verify: 用户确认
- [ ] T11 在 GA4「探索」里建三条漏斗并存好:① `tour_started` → `sign_up_completed` → `onboarding_completed` → `room_joined` 或 `room_created` → `card_completed`;② `invite_shared` → `invite_link_opened` → `room_joined`(source = invite);③ `card_completed` 中 `others_active` ≥ 1 的用户占周活跃用户的比例 — owner: me(agent 可以写操作步骤)· after: T10 · verify: 用户确认能看到数
