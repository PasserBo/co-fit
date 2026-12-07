# Proposal: 上线漏斗的使用数据——人从哪来、卡在哪、有没有一起练

> State: in-progress · Updated: 2026-12-07

## Intent

现在的使用数据只有推送和出牌两组事件。上线后第一周要回答三个问题:新用户有多少走完了注册并进了房间;邀请发出去有多少变成了进房;完成一张卡的时候房间里有没有别人。这三件事现在都量不出来,也就无法判断该不该放大投入。第三个问题是北极星指标(每周共练人数)的数据来源。

怎么知道有效:上线当周能在统计后台里看到三条漏斗和共练占比,不需要再发版。

## Scope

In scope:
- 登录前演示房间:开始、在演示房间里出了牌。
- 注册完成、起名完成。
- 新建房间、加入房间(区分来自邀请 / 发现公开房间 / 输入房间号)。
- 分享邀请、App 被邀请链接打开。
- 完成一张卡时,记录同房间当时有没有别人在线或在运动(分 0 / 1 / 2 人及以上三档)。
- 今日面板的展开 / 收起与模块点击(从 `add-usage-analytics` 的 M2 并入)。
- 这些数据和现有的一样:不关联账号、不带房间与用户的任何标识、不用于广告。

Out of scope:
- 渠道归因的 SDK(App Store 推广链接的渠道参数在 App Store Connect 里看,不写代码)。
- 落地页网页上的访问统计。
- 屏幕浏览的自动上报。
- 留存本身(统计后台自带,不需要额外事件)。

## Capabilities
- `usage-analytics`(modified;若 `add-usage-analytics` 归档时尚未建主规格,则由它先建)

## Approach

沿用现有入口与规则:事件先登记到 `docs/analytics/events.md`,只加不改。「有没有别人」只上报分档,不上报房间。隐私三处(隐私政策、App 内隐私清单、App Store 隐私表)的类别不变——仍是「产品交互」,不关联身份——所以不需要再改;实现时复核一遍。

## Decisions
- 2026-12-05: 由市场定位与 Launch 计划(§3.4 G3、§5.1 P0-4、§6.6)立为提案 — 上线后第一周就要能看漏斗。
- 2026-12-05: 确认要做 — 用户对上线计划的回复里没有调整这一项。
- 2026-12-05: `add-usage-analytics` 的 M2(今日面板事件)并入本 change,原 change 在 M1 的用户任务完成后归档 — 一个 change 一个意图,M1 已随 1.0.0 (7) 上线。
- 2026-12-07: 事件表草案(T1)用户按默认确认 — 北极星先按「完成时有别人在线」算、`others_exercising` 作更严格的口径;分享面板关上就记、`completed` 区分;今日面板只记用户自己的展开 / 收起;被自己屏蔽的人不算「别人」;演示房间不另记跳过 / 看完。

## Open questions
- (无;2026-12-07 已确认,见 Decisions)

## Links
- 调研: [docs/research/market_positioning_and_launch_plan.md](../../../research/market_positioning_and_launch_plan.md)(§5.1 P0-4、§6.4、§6.6)
- 总计划: [docs/release/launch_plan.md](../../../release/launch_plan.md)(L3)
- 事件表: [docs/analytics/events.md](../../../analytics/events.md)
- 相关: `add-usage-analytics`(M1)、`add-invite-landing`(邀请事件依赖它的链接)
