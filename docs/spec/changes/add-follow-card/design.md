# Design: add-follow-card

朋友面板(`FriendActionsSheet`)与留给对方的记录(`users/{uid}/inbox`,`type = follow`)见 [add-cheer/design.md](../add-cheer/design.md) §4、§6。这里只写跟做自己的部分。

## 1. 能不能跟(纯函数 `action/domain/follow_card.dart`)

`followOfferOf(friendStatus, selfIsExercising, cards)` → 能跟时返回要打出的卡,否则 null:

- 对方 `activityState == active`、有 `sessionId`、`remainingSec ≥ followMinRemainingSec`(10,内容常量);自己没有在做卡。
- 卡:对方的 `templateId` 在我现在可用的卡里(官方卡 / 我的自建卡)→ 用我这张(名字是我的语言);否则用对方状态里的 `templateName` / `actionKey` / `motionId` 临时组一张(id 沿用对方的 `templateId`,没有则 `follow-<对方 sessionId>`;来源标成官方以外的值,不进任何牌组)。
- 两种情况都把时长改成对方的剩余秒数。

## 2. 开始跟做

`OwnActionSessionNotifier.play(card, roomId, userId, followedUid: 对方)`:

- 有 `followedUid` 时不按 id 去查卡(临时卡查不到,时长也被改过),直接把这张卡设为选中的卡。
- `action_started` 的 `customData`、presence 的运动状态都多一个可选键 `followedUid`;`ActionSession`、`UserActivityStatusEntity` 相应多一个可选字段。旧版本忽略这个键。
- 本机快照 `PendingSessionSnapshot` 带 `followedUid`:被系统结束后补记的记录仍然写着跟的是谁。
- 完成时运动记录带 `followedUid`(规则已在 `add-workout-streak` 放行),服务端汇总据此算「一起做」。
- 开始成功后给对方留一条 `inbox` 记录(`follow_{我}_{我的 sessionId}`,`cardName` = 对方状态里的卡名);失败只记日志。
- 埋点 `card_started` 多一个参数 `followed`(1 / 0)。

## 3. 同拍

小人的循环动画原来各自从进入循环的那一刻起算,再加一个按 uid 算的固定相位(避免全房间齐步走)。跟做时:

- 相位种子:跟做的人用**被跟的人**的 uid 来算(`RoomScene.phaseSeedOf(status.followedUid ?? userId)`)。
- 按时钟对齐:参与跟做的两个人(跟做的人,以及正被别人跟的人)的循环进度从「系统时钟 mod 周期」开始,而不是从 0 开始。同一台设备上两个小人因此严格同拍;不同设备之间差的是时钟误差,看不出来。
- 只有参与跟做的小人这样做,其余小人的行为不变。

## 4. 被跟的人看到

房间页监听「谁的运动状态里 `followedUid == 我`」:新出现一个人时,App 在前台 → SnackBar「某某 跟你一起做」并删掉那条 inbox 记录;不在前台 → 不处理,记录留到「你不在时」。

## 5. 风险

- 对方的剩余时间来自本机折叠的状态,和对方真实的倒计时可能差一两秒;两人完成的时刻因此可能差一两秒。
- 跟做朋友的自建卡时,`card_stats` 里会多一条自己并不拥有的卡的次数;图鉴只数认识的卡,不受影响。
