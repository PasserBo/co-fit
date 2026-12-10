# Design: add-sweat-drops(种子版本)

总设计:[docs/growth_card_economy_design.md](../../../growth_card_economy_design.md) §6。

## 1. 余额由三个数组成

`余额 = sweatEarned + bonus − spent`(不小于 0;服务端 `sweatBalanceOf` 与客户端 `sweatBalanceOf` 是同一条算式)。

| 数 | 在哪 | 谁写 | 重建汇总时 |
|---|---|---|---|
| `sweatEarned` 做卡挣的 | `users/{uid}/stats/summary` | `workoutSummary` | 从全部运动记录重算;只增不减(取旧值与重算结果的较大者) |
| `bonus` 房间奖励 | `users/{uid}/stats/wallet` | 点灯(`room_week/handler.ts`) | 不动 |
| `spent` 花掉的 | `users/{uid}/stats/wallet` | `sendGift` | 不动 |

分开放是因为汇总会重建(形状版本升级、周起始日变了):花掉的与房间给的不能从运动记录推出来,不能跟着被清掉。

汇总的 `SCHEMA_VERSION` 由 1 升到 2:每个用户更新后的第一张卡会触发一次重建,以前的卡按同样的规则补算成 `sweatEarned`(这就是老用户的回填)。

## 2. 做卡挣多少(`sweatOfCard`)

当天已经做过 n 张时再做一张:n ≥ `dailyRewardCap` → 0;n < `sweatFirstCount` → `sweatFirst`,否则 `sweatRest`;一起做再加 `sweatTogether`。参数在 `workout_summary_config`(服务端模板)里,默认 15 / 3 / 5 / 5。

## 3. 流水 `users/{uid}/sweat_ledger/{id}`

只记**不是做卡挣的**那些(做卡的部分本来就能从运动记录看出来):

- `week_{roomId}_{weekStart}_s{段}`:`{amount, reason: 'room_week_segment', roomId, weekStart, segment, createdAt}`
- `gift_{对方 uid}_{送的人当地日期}`:`{amount: -价钱, reason: 'gift', roomId, toUid, giftKey, createdAt}`

文档 id 就是幂等键。只有服务端写;本人可读、可删。在账号删除清理列表里。

## 4. 送小礼物:callable `sendGift`(`functions/src/gift/`)

入参 `{roomId, toUid, giftKey}`,只认登录的 uid。一个事务里:

1. 两个人都在这个房间的 `members` 里、对方账号还在;否则 `failed-precondition`。
2. 我屏蔽了对方 → `failed-precondition`。
3. 对方屏蔽了我 → 直接返回当前余额,什么都不写。
4. 对方收件箱 `users/{对方}/inbox/gift_{我}_{我当地的日期}` 或我的流水已存在 → `already-exists`。
5. 余额不够 → `resource-exhausted`。
6. 写:对方收件箱 `{type: 'gift', fromUid, roomId, giftKey, createdAt, expiresAt}`、我的流水、`wallet.spent` increment。

返回 `{balance}`。客户端把错误码翻成 `GiftFailure`(`FirebaseSweatRepository.failureOfCode`)。

收件箱的 `gift` 只有服务端能写:`firestore.rules` 里客户端可创建的种类仍然只有 `cheer` / `follow`。

配置:服务端模板字符串参数 `gift_config` `{"price":30,"gifts":["water","towel","flower","snack"],"ttlHours":24}`。客户端模板里有同名参数(只用 `price`、`gifts` 来画面板);⚠️ 实际扣多少以服务端为准,改价钱要两边一起改。

## 5. 客户端(`lib/features/sweat/`)

- `sweatBalanceProvider`:汇总与钱包都读到了才有数,否则 null(不显示、不让花)。
- 小人页多一行「汗滴」,点开 `SweatSheet`。
- `FriendActionsSheet` 多一排小礼物;朋友没在做卡时面板里只有这一排。
- 「你不在时」认识 `gift`(`InboxItem.giftKey`、`giftInboxLine`)。礼物的样子这一版是表情字符(`giftGlyph`)。

## 6. 没做的

- 今日目标达成 +10(目标只存本机)。
- 衣橱、卡背、心愿单。
- 小礼物摆在台子边、24 小时后消失:`expiresAt` 写了但客户端还没用,礼物那一句和别的记录一样,点「知道了」或 7 天后消失。
- 流水的界面(数据有,没有页面)。
