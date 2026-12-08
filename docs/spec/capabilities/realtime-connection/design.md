# Design: realtime-connection

> 房间里「谁在线、谁在运动、谁出了牌」走 Ably 实时连接。本文讲现在怎么搭。来源:change `move-realtime-auth-to-server`(已归档,main @ 3246290,2026-12-09;来龙去脉与测试记录见 [archive](../../changes/archive/2026-12-09-move-realtime-auth-to-server/design.md))。还没有行为规格(spec.md)。

## 1. 凭证:登录后向服务端领,App 里没有 key

| 项 | 现在 |
|---|---|
| 签发 | Firebase callable **`issueRealtimeToken`**(`functions/src/realtime_token/`,us-central1,`timeoutSeconds: 10`)。只认登录 uid,App 传的参数一律忽略;未登录 → `unauthenticated`,向 Ably 要不到 → `unavailable`(日志只写错误码,不写凭证 / key) |
| 身份 | clientId 固定 **`cofit-<uid>`**。服务端(`logic.ts`)与 App(`lib/firestore/realtime_identity.dart`)两边写死同一规则,**改一边必须改另一边** |
| 权限、有效期 | `room:*` 上 publish / subscribe / presence;1 小时。凭证权限 = 申请的与服务端 key 权限的交集,key 少勾一项,凭证就静默少一项 |
| 返回 | `{token, expiresAtMs, clientId}`,App 只用 `token` 字符串 |
| 服务端 key | Functions 密钥 `ABLY_SERVER_KEY`(Secret Manager,只绑这个函数,不进任何文件)。Ably 控制台里没开 Revocable tokens |
| 冒烟 | `functions/scripts/smoke_realtime_token.js`(真 Ably,用法见文件头;只打印 PASS / FAIL) |

⚠️ 新增 Functions 密钥时,第一次 CI 部署要让函数运行账号 `154412755372-compute@` 能读该密钥,CI 账号缺权限会 403。

## 2. App 侧

- `AblyService`(`lib/firestore/ably_service.dart`):`ClientOptions(clientId: 'cofit-<uid>', authCallback: …, autoConnect: false)`,**没有 key**。clientId 必须在 App 里填:连上之前就要进 presence,SDK 那时还不知道凭证里的 clientId,没填会拒绝 enter。
- `RealtimeAuthCallback`(`lib/firestore/realtime_token_source.dart`):每次都去服务端领新的,**不缓存**;同一时刻只发一个请求;失败**抛异常、绝不返回 null**。debug 构建打印 `[realtime] token in …ms`。
- 续期交给 SDK:快到期时 Ably 发 AUTH、被拒(40142)时 SDK 自己再调回调。
- `AblyRuntimeNotifier.initializeForUser`(`lib/firestore/ably_state_machine.dart`)在登录后启动流程第 1 步调用,只 `connect()` 不等连上。

### 2.1 `ably_flutter` 1.2.43 iOS 桥接的坑(升级插件时重测)

1. 凭证对象(TokenDetails):`expires` 读成 `issued`,还把毫秒当秒 → 所以只交字符串。
2. 签名请求(TokenRequest):`ttl` / `timestamp` 在桥接里变小数秒再乘回,签名可能对不上 → 不用。
3. 回调返回 null:先报错、再按成功回调一次 → 一律抛异常。
4. 抛出的 Dart 异常到 iOS 是 `FlutterError`,SDK 只取 `code` / `description`,不崩(T8 飞行模式下领不到凭证,真机没崩)。

升级 `ably_flutter` 后要重测:领取失败不崩、放置一小时以上仍连着。

## 3. 读侧只认身份一致的成员与事件

内容里的 `userId` 是发送方自己填的,所以读的一方核对 `clientId == 'cofit-' + userId`(`realtime_identity.dart` 的 `verifiedRealtimeUserId`,`ably_service.dart` 的 `verifiedPresenceMember` / `verifiedRoomEventPayload`):

- 内容里的 userId 与连接身份对不上 → 丢掉(防冒充别人上线 / 出牌);
- 内容没写 userId → 用连接身份补上;
- 连接身份不是 `cofit-` 开头 → 丢掉。

## 4. 房间页的连接提示

`roomConnectionStatusOf`(`lib/features/room/provider/room_connection_status_provider.dart`)把连接态 + 频道态折成四档:

| 档 | 条件 |
|---|---|
| live(不显示提示) | 已连接且房间频道已 attach |
| 正在连接 | 首次连接 / 短暂断线 / 频道 attach 中,且没超过 15 秒 |
| 离线「网络已断开,恢复后自动重连」 | 连不上满 **15 秒**(`AblyRuntimeState.connectionStalled`),或 SDK 已挂起(suspended) |
| 不可用 | 连接 failed / closed,或频道 failed |

15 秒由 `RealtimeStallWatch`(`lib/firestore/realtime_stall_watch.dart`)判定:从离开「已连接」起计时,中间状态来回切不重计,离线后不随 SDK 重试闪回「正在连接」,连上即清除;App 进后台停表、回前台清零重计。不等 SDK 自己判定挂起,是因为那要第一次失败后满 60 秒再加一次重试(`connectionStateTtl`,Flutter 插件改不了),飞行模式下要 1–1.5 分钟。已知不准:网络好但服务端一直出错,也显示「网络已断开」。

## 5. 运维事实

- 装在旧包(build 12 及更早)里的长期 key **2026-12-09 已在 Ably 作废**;Remote Config `min_supported_build` = `13`,**不能再调低**,否则旧包能打开却连不上实时服务。
- 封一个人:停用他的 Firebase 账号即可,领不到新凭证,最多 1 小时后断开。要按人立刻踢出,再在服务端 key 上开 Revocable tokens(只对之后签发的凭证有效)。
- 函数冷启动可能让第一次连上慢 1–3 秒;T8 真机没觉得慢(没量具体数字)。以后要更快:`minInstances: 1`,或把这个函数放东京 `asia-northeast1`(它不读 Firestore)。
- 有人注册很多账号刷凭证:以后接 App Check,callable 加 `enforceAppCheck` 即可。
