# Design: add-block-user(第一档)

> 2026-12-05 · 行为见 [specs/room-safety/spec.md](specs/room-safety/spec.md);为什么这样选见 [proposal.md](proposal.md)。只覆盖第一档;第二档的技术要点在 §10 留了记号。
> 同日已按本文实现;和最初写法不同的地方已在各节改成实际做法(§2 举报原因的标记、§3 文件清单与写入方式、§8 脚本)。

## 1. 一句话

屏蔽 = 一份只属于本人的名单 + 在「房间里有谁」的源头过滤一次 + 服务端发推送时按名单跳过。不改任何别人的数据,不改房间的权限规则,不改实时通道。

## 2. 数据

新子集合 `users/{uid}/blocks/{blockedUid}`,文档 id = 被屏蔽者的 uid。

| 字段 | 类型 | 说明 |
|---|---|---|
| `blockedUid` | string | 必须等于文档 id |
| `createdAt` | timestamp | 服务端时间 |
| `roomId` | string,可选 | 在哪个房间里屏蔽的(从举报面板或成员表进来时有);给开发者看记录时用 |

**不存昵称**。名单页按 uid 现读对方的资料(资料对登录用户可读);读不到 = 已注销。原因:对方删号后,他的昵称不该留在别人的名单里。留下的只有一个不再对应任何账号的 uid。

不做上限(规则里做不了计数;名单是本人私有的,滥用空间小)。

### 权限规则(要用户确认的 diff)

加在 `notification_state` 那一段之后:

```
// 屏蔽名单(change add-block-user):仅本人读写,不可改;文档 id = 被屏蔽者 uid。
// 服务端(Admin SDK)发推送时读;开发者在后台可查。在账号删除清理列表里。
match /users/{userId}/blocks/{blockedUid} {
  allow read, delete: if isSignedIn() && request.auth.uid == userId;
  allow create: if isSignedIn() &&
    request.auth.uid == userId &&
    blockedUid != userId &&
    request.resource.data.keys().hasAll(['blockedUid', 'createdAt']) &&
    request.resource.data.keys().hasOnly(['blockedUid', 'createdAt', 'roomId']) &&
    request.resource.data.blockedUid == blockedUid &&
    request.resource.data.createdAt == request.time &&
    (!request.resource.data.keys().hasAny(['roomId']) ||
      isNonEmptyString(request.resource.data.roomId));
  allow update: if false;
}
```

`rooms`、`reports` 两段都不动。「同时举报」复用现有举报:`roomId` 用当前房间,`reason` 以固定标记 `[block]` 开头,后面拼上用户补的那一句(没写就只有标记)——现有规则要求 `reason` 非空,所以标记不能省;它是给开发者看的记号,不是界面文案。

部署走 CI(push main 且 `firestore.rules` 有改动),**先把 diff 给用户确认**。

## 3. 客户端结构

新 feature `lib/features/block/`,按项目的分层:

```
domain/entity/blocked_user.dart          BlockedUser { userId, createdAt?, roomId? }(freezed)
domain/block_repository.dart             watchBlocked(uid) / block(...) / unblock(...)
domain/block_filter.dart                 纯函数:withoutBlocked / splitBlocked / visibleToViewer
data/firebase_block_repository.dart
data/in_memory_block_repository.dart     测试用
usecase/block_user_usecase.dart          屏蔽(可带:同时举报、同时移出)
usecase/unblock_user_usecase.dart
provider/block_providers.dart            blockedUserIdsProvider 等
presentation/view/block_confirm_sheet_view.dart
presentation/view/blocked_users_page_view.dart
presentation/widget/block_option_switch.dart   确认面板与举报面板共用的开关行
```

成员操作面板是房间的组件:`lib/features/room/presentation/widget/room_member_actions_sheet.dart`。

要点:

- **`blockedUserIdsProvider`**:当前登录用户的名单,`AsyncValue<Set<String>>`,来源是子集合的 `snapshots()`。跟着登录用户走,退出登录即失效(换账号不会带着上一个人的名单)。
- **写入不死等服务端**。离线时写入的 Future 要到恢复网络才完成;界面靠 `snapshots()` 的本地回显立刻更新。usecase 用 `settleWrite` 最多等 3 秒:在线时规则拒绝等错误会在这之前回来并抛出;超时视为已排队(成功),之后才到的错误被吞掉。举报、移出这两步用同一个办法。
- **重复屏蔽**:规则不允许改已有文档,所以实现先看本地缓存里有没有这条,有就不写。
- **缓存帧可以用**。`CLAUDE.md` 里「缓存帧不能用来判定被移出」那条约束针对的是做清理动作;这里只是隐藏,用缓存帧反而是对的(离线也要生效)。
- **第一帧之前不显示别人**。名单还没读到第一帧时(`AsyncLoading`),房间场景和成员表只显示自己,避免被屏蔽的人在启动瞬间闪一下。本地缓存的第一帧很快,实际上看不出延迟;读取报错时按空名单处理并继续显示(不能因为名单读不到就让房间空着)。
- **`BlockUserUsecase` 的顺序**:先写屏蔽 → 再(可选)提交举报 → 再(可选)移出成员。后两步失败不回滚屏蔽,把失败告诉界面。移出沿用 `RemoveRoomMemberUsecase`。

## 4. 过滤落在哪里

`block_filter.dart` 提供三个纯函数,下面每一处调用它,不各写各的判断:`withoutBlocked`(去掉名单里的人,成员 / uid / 按房主的房间通用)、`splitBlocked`(成员表用:拆成看得到的与已屏蔽的)、`visibleToViewer`(名单还没读到时只留自己)。

| 位置 | 现在 | 改成 |
|---|---|---|
| `room_main_view.dart` `_mergedMembers` 的结果 | 在线成员(含自己) | 过滤掉名单里的人;`activeCount` 用过滤后的 |
| `room_main_view.dart` `_roster` 里的 `rosterIds` | `roomMemberIdsOf(roomInfo, online)` | 过滤后再交给 `withOfflineMembers`;顶栏 `memberCount` 随之正确 |
| `room_members_sheet_view.dart` | `ids` 全量;顶部「N 名成员 · M 人在线」 | `ids` 拆成可见与已屏蔽两部分;顶部两个数用可见的;末尾加折叠行 |
| `report_sheet_view.dart` 的 `candidates` | 除自己以外的成员 | 再去掉已屏蔽的(已经看不到的人不出现在候选里) |
| 发现页(`public_rooms_provider` / `room_discover_page_view.dart`) | `sortPublicRooms` 的结果 | 去掉 `ownerId` 在名单里的房间;搜索在这之后做 |
| `my_rooms_page_view.dart` | 每个房间一行「N 人正在运动 · M 人在线」 | 传给那一行的在线成员先过滤 |
| `add-launch-analytics` T2(完成时房间里有没有别人) | 尚未实现 | 输入用过滤后的名单(在那边的任务里注明) |

事件折叠(`RoomActivitySnapshot`)和在线状态的订阅都不动:被屏蔽者的事件照常进快照,但展示只遍历过滤后的成员,所以不会显示。小人的落点按过滤后列表里的顺序取,屏蔽的那一下其余小人会挪一次,之后稳定。

## 5. 界面

先走 `ui-implementation` skill;数值只用语义 token;文案进 `lib/l10n/` 的四个文案表(`add-i18n` 的框架已在)。

- **成员表的行**(`_MemberRow`):除自己以外的行可点,点开一个操作面板:「屏蔽」「举报」;房主看别人的行多一个「移出」。现在行尾的红色「移出」文字按钮并进这个面板——一行只有一个入口,不在行上堆按钮。
- **屏蔽确认面板**(新,`BlockConfirmSheetView`):`showCoFitConfirmSheet` 只有标题 + 正文 + 两个按钮,放不下选项,所以单做一个,版式沿用它。内容:标题(屏蔽谁)、后果说明、可选项「同时举报」(默认关;打开后出现一行可选的说明输入)、房主才有的「同时移出本房间」(默认开)、屏蔽房主时多一句提示、确认(危险色)/ 取消。
- **成员表末尾的折叠行**:「N 位已屏蔽的用户」,点了进名单页。
- **举报面板**:举报对象选的是成员时,原因输入框下面出现「同时屏蔽」开关(默认关)。
- **「我的」**:在「通知」附近加一行「已屏蔽的用户」,行尾显示人数(0 时不显示数字)。
- **已屏蔽名单页**:每行 = 小人头像(待机、变暗)+ 现在的昵称 + 「解除屏蔽」;空状态一句说明。解除不二次确认。
- 屏蔽成功的反馈 = 那个人从列表和场景里消失,加一条轻提示;不用弹窗。

不做:场景里的小人点击 / 长按(第二档)。

## 6. 服务端:推送过滤

`functions/src/partner_start/`:

- `handler.ts` `handlePartnerStart`:读一次发起人的名单(`users/{sender}/blocks`,只取文档 id),从 `recipients` 里去掉这些人(发起人屏蔽了接收者)。
- `handler.ts` `notifyRecipient`:最前面读 `users/{recipient}/blocks/{senderId}`,存在就返回 `skipped`(接收者屏蔽了发起人)。**必须在 `claimCooldown` 之前**,否则被屏蔽的人会占掉接收者的推送间隔。
- 纯逻辑进 `logic.ts`(从接收者表里排除一组 uid),配单测;模拟器测试补两条:接收者屏蔽了发起人 → 不发且不写冷却;发起人屏蔽了接收者 → 不发。
- 多出来的读取:每次开始运动 1 次集合读取 + 每个接收者 1 次单文档读取,量级和现有的设置读取相同。

部署:`deploy-functions.yml` 的权限还没修好(`add-partner-start-push` T19 B);没修好就按 T24 的方式本机部署。客户端与服务端可以分开上线:服务端先上不影响旧版本(旧版本没有名单,过滤是空操作)。

## 7. 账号删除与隐私

- `FirebaseUserDataEraser._subcollections` 加 `'blocks'`(本人可 list、可 delete,规则已允许)。清理顺序的单测跟着加一项。
- 别人名单里指向已删除账号的条目不清理:只有一个不再对应任何账号的 uid,没有昵称。第二档若做服务端清理再处理。
- 隐私政策 §1 的数据表加一行(屏蔽名单:你屏蔽的账号的标识;用途:不向你显示对方、不发送通知;存放处)。
- App 隐私表与 `PrivacyInfo.xcprivacy`:屏蔽名单属于已申报的「用户内容 → 其他用户内容」,**不新增类别**;在 `app_store_connect_testflight.md` §5.1 那一行的「来源」里补上「屏蔽名单」即可。
- 使用条款 §3:加一句对不当内容与滥用用户零容忍;「尽快审查」改成「24 小时内」;处理手段里写上用户可以屏蔽。这是对外承诺,文字要用户确认。

## 8. 开发者看得到

拒审信的常见要求是屏蔽要让开发者知道、举报 24 小时内处理。第一档不做主动通知,做到「查得到 + 有人看」:

- 新脚本 `scripts/list_safety_records.js`(Node,用 `functions/` 里装好的管理端 SDK;凭证走应用默认凭证或 `keys/` 下的服务账号文件,都不进仓库):列出最近 N 天的举报,以及每个被屏蔽的账号被多少人屏蔽(对所有 `blocks` 子集合做一次不带条件的集合组查询),达到 `--min-blockers`(默认 2)的标出来。只读。已在本地模拟器上跑通;**线上是否需要先建集合组索引没有验证**——第一次线上运行若报缺索引,按错误信息里的链接建。
- 上线期间用户每天跑一次(`me`);发现问题账号在控制台停用。

## 9. 统计事件

先登记到 `docs/analytics/events.md` 再写代码;事件名上线后不能改,要用户过目(和 `add-launch-analytics` T1 一起看最省事)。不带任何用户或房间标识。

| 事件 | 什么时候发 | 参数 |
|---|---|---|
| `user_blocked` | 屏蔽成功 | `source`(`members_sheet` / `report_sheet`)、`also_reported`(1/0)、`also_removed`(1/0)、`target_is_owner`(1/0) |
| `user_unblocked` | 解除成功 | `source`(`blocked_list`) |

## 10. 已知限制与取舍

- **单向**。对方在共同房间里仍看得到屏蔽者;确认面板里照实说明。实时通道把状态发给房间里的所有连接,做不到「对某个人不发」。
- **被房主移出的人仍能凭链接回来**(现状,未变)。第二档在房间「加入」那段规则里加一条「房主的屏蔽名单里没有我」的检查——规则里用 `exists()` 读房主的 `blocks/{我的 uid}` 就能做,不需要服务端;但那是最敏感的一段规则,要完整回归。
- **删号重注册可以绕过屏蔽**。接受;严重的由开发者停用账号。
- **以后加「加油」这类互动**:接收端必须从第一天起按同一份名单过滤,届时重新评估是否要双向隐藏。
- **演示房间**(登录前)里的示例小人不是用户,没有成员表里的屏蔽入口;审核备注里要说明屏蔽在登录后的真实房间里。

## 11. 和其他上线项的交叉

| 对方 | 交叉点 | 怎么排 |
|---|---|---|
| `add-i18n` 第二批(房间文案,12/11–12/13) | 都改 `room_main_view.dart`、`room_members_sheet_view.dart`、`report_sheet_view.dart` | 本 change 的界面部分排在它前面合入;新文案直接进文案表 |
| `add-launch-analytics` | 事件表登记;T2 的输入 | 事件一起给用户过目;T2 注明用过滤后的名单 |
| `move-realtime-auth-to-server` | 都要部署服务端 | 共用同一条部署路径,谁先到谁先用 |
| 总计划 `launch_plan.md` | D5(做不做进首发)已定;日程里要加这一项 | 由维护总计划的会话更新 |
