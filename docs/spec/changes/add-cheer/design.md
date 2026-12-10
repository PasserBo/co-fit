# Design: add-cheer(含「你不在时」v0)

`add-follow-card` 与本 change 共用两样东西:点朋友小人出来的面板、留给对方的记录(`inbox`)。这两样的设计都写在这里。

## 1. 数据流

```
点正在运动的朋友的小人 → FriendActionsSheet(表情一排 + 「跟 TA 做」)
  选一个表情 → SendCheerUsecase
    ├─ 房间实时消息:type = cheer(所有在线成员立刻看到)        ← 失败 = 没发出去,提示
    └─ Firestore: users/{对方}/inbox/cheer_{我}_{对方这张卡的 sessionId}   ← 失败只记日志
对方 / 其他人:
  roomBrowserProvider 收到 cheer 事件 → LiveCheersNotifier(过屏蔽过滤)
    → 小人头顶冒表情(CoFitMotion.cheerPop 后消失)
    → 目标是自己且 App 在前台:轻触感 + 删除那条 inbox 记录(当场看到了)
对方不在前台:
  inbox 记录留着 → 回到 App → 今日面板模块 away_inbox「你不在时」→「知道了」→ 删除
```

## 2. 房间实时消息 `cheer`

沿用 `RoomEvent`(房间频道上的同一种消息),`type = 'cheer'`:

| 字段 | 值 |
|---|---|
| `userId` | 发出的人(读侧照旧只认与连接身份一致的) |
| `payload.sessionId` | 被加油的人这张卡的 sessionId |
| `payload.actionKey` | `'cheer'`;`durationSec` / `remainingSec` = 0 |
| `payload` 其余 | `targetUserId`、`emoji`(表情的**键**) |

- `RoomActivitySnapshot.apply` 对非动作类型原样返回,所以旧版本收到 `cheer` 没有任何反应,也不会报错。
- 被加油的人的运动状态广播到他所有的房间,但 `cheer` 只发在点的人看着的那个房间;被加油的人的客户端订阅了自己所有房间,所以不管他看着哪个房间都能在自己的小人上显示。

## 3. 表情是内容

`CheerEmojis`(`lib/features/cheer/domain/cheer_emoji.dart`):键只加不改,起步 `clap` 👏 / `fire` 🔥 / `muscle` 💪 / `heart` ❤️ / `star` 🌟。数据里存键;不认识的键显示成 `clap`。面板里排哪几个、什么顺序由这份清单决定。

## 4. 留给对方的记录(`users/{uid}/inbox/{itemId}`)

| 字段 | 含义 |
|---|---|
| `type` | `cheer` / `follow`(以后 `gift` 等由服务端写) |
| `fromUid` | 谁做的 |
| `roomId` | 在哪个房间(两人都必须是成员) |
| `sessionId` | `cheer`:被加油的人那张卡的 sessionId;`follow`:跟做的人自己这张卡的 sessionId |
| `emoji` | 可选,`cheer` 的表情键 |
| `cardName` | 可选,那张卡的名字(发出的人看到的写法) |
| `createdAt` | 服务端时间 |

- 文档 id 必须是 `{type}_{fromUid}_{sessionId}`:同一张卡一个人只能留一条(加油的冷却就靠它),不能改。
- **不存昵称**:显示时现读对方资料(与屏蔽名单页同一做法);对方已注销读不到时显示「有人」。

规则(`firestore.rules`):

```
match /users/{userId}/inbox/{itemId}
  read, delete: 本人
  update: 拒绝
  create: 登录、不是给自己、fromUid == 自己、type ∈ [cheer, follow]、
          itemId == type + '_' + 自己 + '_' + sessionId、createdAt == request.time、
          rooms/{roomId}.members 里同时有自己和对方、
          对方没有屏蔽自己(users/{userId}/blocks/{自己} 不存在)
```

每次创建多 2 次文档读取(房间、屏蔽)。`inbox` 加进账号删除清理列表。

为什么不走云函数(总设计 §7.1 写的是服务端写):加油与跟做通知不转移任何价值;客户端直接写没有冷启动等待、离线能排队。风险是同房间的人可以伪造 sessionId 多留几条——对方可以屏蔽、举报,记录 7 天后不再显示。以后带价值的种类(小礼物)只由服务端写,客户端规则不放行那些 type。

## 5. 「你不在时」模块(今日面板 `away_inbox`,默认排在「刚才这张」后面、今日进度前面)

- `lib/features/inbox/`:`InboxItem` entity、repository(`watch` / `send` / `delete`)、provider。
- 显示的条目 = inbox 里的记录 − 被我屏蔽的人的 − 超过 7 天的(超过 7 天的顺手删掉)。屏蔽名单还没读到(`blockedUserIdsProvider == null`)时什么都不显示。
- 最多列 3 条(新的在上),其余合成「还有 N 条」;「知道了」删除当前显示的全部。
- 模块状态:有条目 = content,否则 empty。
- 当场看到 = App 生命周期是 resumed 时显示了表情 / 跟做提示 → 直接删那条记录(id 可由事件算出)。

## 6. 点朋友的小人

- `RoomScene` 的好友小人加 `onFriendTap`;只有对方正在做卡(active)时房间页才打开面板。
- `FriendActionsSheet`(纯展示,`room/presentation/widget/`):名字 + 卡名;表情一排(`cheered == true` 时置灰并写「已经加过油」);`followLabel != null` 时有跟做按钮。选择以 `Navigator.pop` 返回。
- 「加过没有」记在本机内存(`sentCheersProvider`:对方 uid + sessionId);重启 App 后再点会被规则拒绝(记录已存在),这时实时消息已经发出、表情会再冒一次——可以接受。

## 7. 埋点(先登记到 docs/analytics/events.md)

- `cheer_sent`:参数 `emoji`(表情键)。
- `away_inbox_dismissed`:参数 `count`(点「知道了」时有几条,封顶 9)。

## 8. 风险

- 实时消息发出、记录没写成(离线):对方不在前台就看不到这次加油。可以接受。
- 表情只在收到事件的那几秒显示,晚进房的人看不到。
