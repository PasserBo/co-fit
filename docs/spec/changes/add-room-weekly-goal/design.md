# Design: add-room-weekly-goal(种子版本)

总设计:[docs/growth_card_economy_design.md](../../../growth_card_economy_design.md) §4.2、§4.3、§6.8。

## 1. 谁来算

灯串由 Cloud Functions 算,客户端只读。触发点是已有的 `workoutSummary`(`users/{uid}/sessions/{sessionId}` 创建):先折叠个人汇总,再调 `lightRoomBulbs`(`functions/src/room_week/handler.ts`)。汇总返回 `duplicate`(重试时汇总已经做过)也照样走一遍点灯——上一次可能只做完了汇总。

- 房间清单取 `users/{uid}/memberships`(按 id 排序,最多 `maxRooms` 个),每个房间一个事务。
- 事务里再确认一次:房间还在、这个人还在 `members` 里、成员数不超过 `maxMembers`。
- 一周按**房主**的时区切:读房主的 `stats/summary.utcOffsetMinutes`;房主没有汇总时用这条记录自己的时差。
- 去重:灯泡上记着运动记录 id(`s`),同一条记录在同一个房间只点一次。
- 身体色读 `users/{uid}.avatarConfig.bodyColor`,不认识的写成 `white`。

## 2. 文档 `rooms/{roomId}/weeks/{weekStart}`

文档 id = 这一周第一天的当地日期(`YYYY-MM-DD`)。只有服务端写,房间成员可读(规则见 `firestore.rules`)。

| 字段 | 内容 |
|---|---|
| `schemaVersion` | 1 |
| `weekStart` / `endsAtMs` / `utcOffsetMinutes` | 这一周的第一天、结束时刻(毫秒)、切周用的时差 |
| `bulbs` | `[{u, c, at, s}]`:谁、身体色键、完成时刻、运动记录 id;最多留最近 600 个 |
| `bulbCount` | 这周一共点亮几盏(可能比 `bulbs` 多) |
| `contributors` | uid → 这周点了几盏 |
| `dayCounts` | uid → 当地日期 → 那天点了几盏(每天上限用) |
| `lastWeekContributors` | 紧挨着的上一周点过灯的人(算活跃人数) |
| `activeMembers` / `targets` / `rewards` | 活跃人数、三段的目标、三段的汗滴(抄一份配置给客户端显示) |
| `litSegments` | 已经亮了几段,只增不减 |
| `goldWeeksBefore` / `goldWeeks` | 这一周之前 / 含这一周,房间累计三段全亮的周数 |

新的一周第一次有人点灯时,查一次最近的一周(`weekStart < 本周` 倒序取 1),带出 `lastWeekContributors`(只有它正好是上一周时)与累计的金色周数。

纯逻辑在 `functions/src/room_week/logic.ts`(`applyBulb`),不碰 Firestore。

## 3. 汗滴奖励

`applyBulb` 返回这一下该发的奖励:新点亮的段 × 这周所有点过灯的人;加上「这周第一次点灯的人 × 已经亮着的段」。同一个事务里:

- 流水 `users/{uid}/sweat_ledger/week_{roomId}_{weekStart}_s{段}`:已存在就不再发(幂等);
- 钱包 `users/{uid}/stats/wallet.bonus` 用 increment,一个人一次拿到几段合成一笔;
- 账号已删(`users/{uid}` 不存在)的人不发。

钱包与余额见 [add-sweat-drops/design.md](../add-sweat-drops/design.md)。

## 4. 配置(Remote Config 服务端模板,字符串参数 `room_week_config`)

```json
{"segments":[2,5,9],"rewards":[10,20,30],"minActive":2,"dailyBulbCap":12,"maxMembers":12,"maxRooms":10,"weekStartsOn":1}
```

空串 = 上面这份默认值。`segments` 与 `rewards` 必须等长、`segments` 严格递增,否则这两项整组用默认值。

## 5. 客户端(`lib/features/room_week/`)

- `RoomWeekRepository.watchRecentWeeks`:最近 12 周,倒序。读取失败(例如已经不是成员)当作没有。
- `splitRoomWeeks`(纯函数):按「现在」分出这一周(`endsAt` 还没到)、紧挨着的上一周、得过贴纸的周。`roomWeeksProvider` 在这一周结束的那一刻自己重算。
- `garlandOf`(纯函数):灯串只画正在凑的这一段(上一段的目标到下一段的目标);一段超过 16 盏时按比例缩到 16 个;全亮后画最后一段、整排亮着。被屏蔽的人的灯颜色为空;屏蔽名单还没读到时全部不显示颜色。
- `WeekGarland`(纯组件):一根垂下来的线 + 灯泡 + 右端表示段数的小点;多亮一盏时最新的那盏跳一下(关了动效就直接亮)。
- `RoomWeekGarlandView` 放在房间页顶栏下面那一列的最上面;点开 `RoomWeekSheetView`。
- 贴纸是一枚圆章(`WeekSticker`),上面是那一周第一天的日期;金色 = 三段全亮。没有设计稿。

## 6. 没做的

- 本周卡(房主选 3 张、算两盏)。
- 场地装饰的画面(方向改走 `adopt-3d-room`);现在只有「全部点亮过几周」这个数。
- 明信片上的成员合影、存成图片;周一提醒去看明信片。
- 两个人同时在动时灯泡之间的连线光;全员到齐的装饰。
- 公开大房间的「共练时刻的大灯」。
- ⚠️ 周文档里留着点灯人的 uid。账号删除时客户端删不到这些文档(只有服务端能写);要补一个服务端的清理。
