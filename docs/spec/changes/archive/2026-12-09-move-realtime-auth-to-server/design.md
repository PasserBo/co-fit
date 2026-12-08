# Design: move-realtime-auth-to-server

> 2026-12-08 · T3 · **用户已确认**(§9 两条照建议)。没有 delta(用户看不到变化),所以这份文档就是 M2 / M3 的依据。

## 0. 结论速览

| 问题 | 选择 | 理由(细节见对应小节) |
|---|---|---|
| 服务端发什么 | **服务端向 Ably 换好凭证,只把凭证字符串交给 App** | App 用的 `ably_flutter` 1.2.43 在 iOS 上把「凭证对象」的到期时间解错了;「签名请求」要在桥接层来回换算时间,签名可能对不上。纯字符串两条坑都绕开(§2.3) |
| 接口形式 | Firebase **callable** 函数 `issueRealtimeToken`,App 用 `cloud_functions` 调 | 登录态校验由 Firebase 做;以后要加 App Check 只是一个开关。`cloud_functions` 6.5.1 与现在的 `firebase_core` 4.15.2 能一起解析(已 dry-run) |
| 身份 | 服务端只认登录的 uid,clientId 固定为 `cofit-<uid>`,App 传什么都不看 | 和现在所有构建用的格式一样(`.env` 没设前缀,一直是默认 `cofit`),新旧版本能在同一房间里互相看到 |
| 权限、有效期 | 与 T2 收紧后的 key 相同:`room:*` 上 publish / subscribe / presence;**1 小时** | 不扩大现在的能力;按房间成员身份限制在 Out of scope |
| 续期 | 交给 Ably SDK:到期前或被拒时它自己再来要,App 每次都去服务端领新的,**不做本地缓存** | 没有缓存就没有设备时钟不准导致反复交旧凭证的问题;领取次数大约一小时一次 |
| 领不到 | 和断网一样:连接转为「正在连接」,**连不上超过 15 秒转「离线」**,SDK 按自己的节奏重试 | 提案要求;不新增界面。15 秒是 T8 发现后加的(§3.4),原来要等 SDK 判定挂起,1–1.5 分钟 |
| 读侧核对身份 | **一起做**:房间里的人和事件,只认 clientId 与内容里的 userId 一致的 | 不核对的话,凭证绑了账号,显示出来的身份仍可伪造(§4)。**2026-12-08 定:和 T6 一起做** |
| 作废旧 key | **提前到上架前**:用最低版本挡住旧构建后就作废 | 旧 key 只在 TestFlight 包里;只要首个公开版本已经用短期凭证,公开安装包里就从来没有能用的 key(§6)。**2026-12-08 定:提前** |

## 1. 现状

- 只有 `lib/firestore/ably_service.dart` 连实时服务:`ClientOptions(key: ABLY_API_KEY, clientId: 'cofit-<uid>', autoConnect: false)`。key 从 `--dart-define`(`.env`)编进安装包。
- `AblyRuntimeNotifier.initializeForUser` 在登录后的启动流程第 1 步调用,只是 `connect()`,不等连上。房间列表(Firestore)与连接同时进行。
- 没有 key 时进入 `AblyRuntimePhase.unconfigured`,房间页显示「不可用」。
- 连接状态折成四档给房间页(`room_connection_status_provider.dart`):connecting / disconnected → 正在连接;suspended → 离线;failed / closed → 不可用。
- 读侧:在线名单的 userId 优先取 presence 数据里的 `userId`,没有才退回 clientId;房间事件只看消息内容里的 `userId`,不看 clientId。
- T2 之后,装在包里的 key 权限是 `{"room:*": ["presence","publish","subscribe"]}`。

## 2. 签发接口

### 2.1 契约

- 名称 `issueRealtimeToken`,Firebase Functions v2 **callable**(`onCall`),区域跟随全局 `us-central1`;`timeoutSeconds: 10`;引用密钥 `ABLY_SERVER_KEY`。
- 谁能调:**只有登录用户**。`request.auth` 为空 → `HttpsError('unauthenticated')`。不要求邮箱已验证(Apple / Google / 邮箱三种登录都不强制验证,保持一致)。
- 输入:无。App 传来的任何参数都忽略。
- 服务端向 Ably 请求凭证,参数固定:
  - `clientId: 'cofit-' + request.auth.uid`
  - `capability: {"room:*": ["publish", "subscribe", "presence"]}`
  - `ttl: 3600000`(1 小时)
- 返回:`{ token: string, expiresAtMs: number, clientId: string }`。App 只用 `token`;另外两个给日志和测试看。
- 失败:向 Ably 请求失败 → `HttpsError('unavailable')`。日志只写错误码,**不写凭证、不写 key**,uid 只在出错时写。

### 2.2 服务端实现

- `functions/src/realtime_token/`:`logic.ts` 放纯函数(由 uid 算出请求参数),`handler.ts` 调 Ably;`index.ts` 只做接线,和 `partner_start` 同样的分法。
- 用官方 `ably` npm 包(v2)的 `Rest.auth.requestToken`,不手写签名。Rest 实例在第一次调用时用密钥建好,之后复用。
- 新增密钥参数 `defineSecret('ABLY_SERVER_KEY')`,只绑定在这个函数上(`partnerStartPush` 拿不到它)。
- 本机测试用的 `functions/.secret.local` 要加进 `.gitignore`(现在没有这一条)。

### 2.3 为什么只交字符串(插件的坑)

查了 `ably_flutter` 1.2.43 的 iOS 桥接代码(`ios/Classes/codec/AblyFlutterReader.m`、`AblyFlutter.m`):

1. **凭证对象(TokenDetails)**:`expires` 读的是 `issued` 的值,而且把毫秒当秒用。SDK 会以为凭证要几万年后才过期。
2. **签名请求(TokenRequest)**:`ttl` 与 `timestamp` 在桥接时除以 1000 变成小数秒,SDK 再乘回去发给 Ably。签名算的是原值,浮点来回可能差 1 毫秒,签名对不上。
3. **字符串**:iOS SDK 原生支持(`NSString (ARTTokenDetailsCompatible)`),不经过上面两段换算。SDK 不知道到期时间,靠 Ably 来要(到期前服务端发 AUTH,或到期被拒后 SDK 自己再取),见 §3.2。

另外两处要守住的:

- **App 的回调不能返回 null**:桥接代码返回 null 时会先报错,然后又按成功再回调一次,同一个回调走两遍。失败时一律**抛异常**。
- **抛异常这条路没有实测过**:异常经 Flutter 变成 `FlutterError`(它不是 `NSError`)交给 SDK。读代码看,SDK 在有认证回调时只取 `code` 与 `description`,不会崩;但这只是读代码的结论,**T7 必须实测一次「领取失败」,确认 App 不崩、显示正在连接**。

## 3. 客户端

### 3.1 连接参数

- 加依赖 `cloud_functions`(锁 6.x,与 `firebase_core` 4.x 配套;它和其他 FlutterFire 插件一样走 SPM)。
- `AblyService` 改为 `ClientOptions(clientId: 'cofit-<uid>', authCallback: …, autoConnect: false)`,**不再有 `key`**。
  - clientId 仍要在 App 里填:连上之前就要进 presence(房间列表一出来就逐个 enter),SDK 那时还不知道凭证里的 clientId,没填会拒绝 enter。
  - 填的值与服务端算的必须一致;不一致时 SDK 连上后报「凭证不兼容」并进入不可用。两边都写死 `cofit-` 前缀,`ABLY_CLIENT_ID_PREFIX` 这个 dart-define 删掉。
- 认证回调:调 `issueRealtimeToken`,返回 `token` 字符串;出错就抛异常(§2.3)。同一时刻只发一个请求(SDK 本来也只会同时要一次,包一层防并发即可)。
- 取凭证的部分做成接口 + 实现(`RealtimeTokenSource` / Firebase 实现),单测里换成假的。放在 `lib/firestore/`,和 Ably 那几个文件在一起(历史位置,不迁移)。
- `initializeForUser` 删掉「没有 key → unconfigured」这条。`AblyRuntimePhase.unconfigured` 与房间页对应分支一起删,相关测试同步。
- 不做提前预取:`initializeForUser` 本来就在启动流程第 1 步、与读房间列表同时进行,第一次领取已经和 Firestore 读取重叠了。

### 3.2 续期与失败时的状态

| 情况 | SDK 的行为 | 房间页 |
|---|---|---|
| 首次连接 | 调回调 → 领到 → 连上 | 正在连接 → 正常 |
| 快到期(连着) | Ably 发 AUTH,SDK 调回调换新凭证,连接不断 | 无变化 |
| 已过期(例如在后台超过 1 小时后回前台) | 用旧凭证重连被拒(40142)→ 调回调 → 用新凭证再连 | 短暂「正在连接」 |
| 领取失败(无网 / 函数出错 / 已退出登录) | 转为 disconnected,约 15 秒重试;第一次失败 60 秒后的下一次失败转 suspended,之后约 30 秒重试 | 正在连接 → **15 秒后**离线(和断网一样,§3.4) |
| clientId 不一致 / 服务端返回 403 | failed | 不可用(不该出现;出现就是 bug) |

退出登录:`shutdown()` 关连接,和现在一样。没退出的旧凭证最多再活 1 小时,但它只在这台设备的内存里。

### 3.3 不变的东西

频道名 `room:<id>:events`、presence 数据格式、事件格式、`reassertPresence` 的行为都不变。不改 `firestore.rules`。

账号删除:uid 失效后领不到新凭证,最多 1 小时后自然断开。

### 3.4 连不上 15 秒就显示「离线」(2026-12-08,T8 发现后加)

- **现象**:飞行模式下,房间页「正在连接」要 1–1.5 分钟才变「离线」。原因是 SDK 的挂起判定:第一次失败后满 60 秒(`connectionStateTtl`,Flutter 插件改不了)、再等下一次重试(15 秒起,逐步拉长)也失败才转 suspended;每次尝试先领凭证,没网时最多再等 10 秒。旧版本同样要一分钟以上,这次只是又慢了一点。
- **做法**:`lib/firestore/realtime_stall_watch.dart` 的 `RealtimeStallWatch`——从离开「已连接」起满 15 秒仍没连上,`AblyRuntimeState.connectionStalled = true`,房间页按「离线」显示;连上那一刻清除。中间 connecting / disconnected / suspended 来回切不重新计时,离线后也不随 SDK 每次重试闪回「正在连接」。failed / closed 仍显示「不可用」。
- **前后台**:进后台停表、回前台清零重计(后台挂起期间到点的计时器会在回前台时立刻触发,不停表会闪一下「离线」)。回前台这一次重连先按「正在连接」显示。
- **已知不准**:网络是好的、但服务端出错一直连不上,也会显示「网络已断开」。用户接受。
- 单测:`test/firestore/realtime_stall_watch_test.dart`(模拟时间)、`room_connection_status_provider_test.dart`。

## 4. 读侧核对身份(和 T6 一起做,2026-12-08 定)

问题:凭证绑了账号,只能保证「谁连上来」;读的一方现在看的是**消息内容里写的** userId,内容是发送方自己填的。拿到凭证的人仍然可以在内容里写别人的 uid,冒充别人上线或出牌。

做法:读侧只认 `clientId == 'cofit-' + userId` 的在线成员和事件,对不上的丢掉。

- 在线名单:数据里有 `userId` 却和 clientId 对不上 → 不显示这个人;没有 `userId` → 用 clientId 去掉前缀得到 uid。
- 房间事件:`watchRoomEvents` 现在只取 `message.data`,要把 `message.clientId` 一起带出来比对。
- 对正常用户没有任何变化:所有构建(含 TestFlight 旧包)发出来的都对得上。
- 只有作废旧 key(§6)之后才真正有效:旧 key 能自己填 clientId,作废前仍能冒充。

工作量:`ably_service.dart` + `RoomPresenceMember.fromMap` / `RoomEvent` 的读取处 + 单测,和 T6 放在一起。

## 5. 密钥与部署

- **T4(你做)**:
  1. Ably 控制台新建一把**只给服务端**的 key,权限同 T2(资源 `room:*`,只勾 Publish / Subscribe / Presence)。**Revocable tokens 不勾**(2026-12-08 查 Ably 文档后改):它会让首次连接多一点延迟,开通时 Ably 还要问作废频率;我们的凭证只有 1 小时,要封一个人,停用他的 Firebase 账号即可(领不到新凭证,最多 1 小时后断开)。以后真要按人立刻踢出,可以事后在这把 key 上打开:只对打开之后签发的凭证有效,且凭证有效期不能超过 1 小时(我们正好 1 小时)。权限不能多勾:凭证的权限 = 申请的权限与 key 权限的交集,key 少勾一项,签出来的凭证就静默少一项。
  2. 存成 Functions 密钥:`NODENV_VERSION=20.12.0 firebase functions:secrets:set ABLY_SERVER_KEY --project cofit-lmdyd`(按提示粘贴,不进任何文件)。
  3. Google Cloud console → IAM → CI 部署用的服务账号,加角色 **Secret Manager Viewer**。部署时 CLI 要读这个密钥的配置;如果第一次 CI 部署还报 Secret Manager 权限不足,再换成 Secret Manager Admin(它要给函数的运行账号授权读这个密钥)。
- 部署:push main 且 `functions/**` 有改动时由 `deploy-functions.yml` 部署,不用改工作流。
- **App 侧的发布顺序**:函数先上线、确认能领到,再发用短期凭证的 App 构建。反过来的话,新构建连不上。

## 6. 作废旧 key(提前到上架前,2026-12-08 定)

**2026-12-09 已完成**:外部组换上 (13) → `min_supported_build` = 13 → Ably 作废 T2 的 key → 本机 `.env` 清空。⚠️ 从此 build 12 及更早的包连不上实时服务,`min_supported_build` **不能再调低到 13 以下**。

原计划(T9):上架满两周、旧版本都过期或被挡住后作废。

改为**上架前**作废,前提是 T6 赶在首次提交审核之前进包:

1. 带短期凭证的构建先进内部组,再进外部组。
2. Remote Config 的 `min_supported_build` 设成这个构建号(`add-launch-safety-net`)。更旧的构建打开后只能去更新,不会再用到实时连接。
3. Ably 控制台作废(revoke)T2 那把 key;本机 `.env` 删掉 `ABLY_API_KEY`。
4. 提交审核。

好处:公开下载的安装包里从来没有能用的 key;作废后 §4 的身份核对立刻真正有效。

代价:还停在旧构建的测试者必须更新才能用房间。外部组现在停在 build 4,反正也要等本地化后整体更新。

如果 T6 赶不上首发提交,就回到原计划:公开的第一个版本仍带 key(已收紧),等新版本普及后再作废。

## 7. 测试与验证

- **T5 服务端**(`cd functions && npm test`):
  - 未登录被拒;
  - clientId = `cofit-<uid>`,不受输入影响;
  - capability 与 ttl 固定;
  - Ably 失败 → `unavailable`,日志里没有凭证。
  - Ably 客户端用假的。
  - 另做一次**真 Ably 冒烟**(本机,用服务端 key):领到的凭证发到 `room:capcheck:events` 成功;发到非 `room:` 频道、读历史都被拒;Ably 那边看到的 clientId 正确。命令留在 tasks 的 evidence 里,不提交 key。
- **T6 客户端**(`fvm flutter test` 全量):
  - 回调成功返回字符串;失败抛异常、绝不返回 null;
  - clientId 格式;
  - §4 的身份过滤(名单、事件各几条);
  - 房间页不再有 unconfigured 分支。
- **T6 安装包检查**:Release 构建后在 `App.framework` 里搜 T2 那把 key 的密钥部分,0 处(命令只打印次数,不打印 key)。
- **T7 模拟器**(双账号):
  - 进房、互相看到、出牌同步、切后台回来、断网重连、退出登录换账号;
  - **领取失败**:把函数调用临时指向一个不存在的区域,或断网冷启动 → 不崩、显示正在连接 → 约 15 秒后离线(§3.4),恢复后自己连上;
  - **续期**:debug 构建接本机 Functions 模拟器(`useFunctionsEmulator`,只在 debug、只在加了 dart-define 时生效),模拟器里 ttl 设 2 分钟,看日志里换凭证且连接不断;
  - **连接耗时**:记从 `connect()` 到 connected 的毫秒数,和改之前对比。
- **T8 真机**(你做):同 T7,重点看冷启动后第一次连上要多久。

## 8. 风险与退路

| 风险 | 退路 |
|---|---|
| 函数冷启动(1–3 秒)让第一次连上变慢 | 先量(T7 / T8)。慢的话两个选项由你定:`minInstances: 1`(每月几美元)或函数放东京 `asia-northeast1`(这个函数不读 Firestore,不受 nam5 限制) |
| 领取失败那条路在 iOS 上崩 | T7 实测。真崩的话改成在 Dart 侧自己重试几次,最后再抛;或者换 `authUrl`(SDK 自己发 HTTPS,不经过桥接) |
| 有人注册很多账号刷凭证 | 和现在「拿到 key 就能连」相比没有变坏。以后接 App Check(AI 教练开放前本来就要做),callable 加 `enforceAppCheck` 即可 |
| Ably 那边按请求次数计费 / 限流 | 正常每人每小时一次,量很小。T8 之后看一次 Ably 控制台的用量 |
| `ably_flutter` 升级后插件行为变了 | 升级时重跑 T7 的失败与续期两项 |

## 9. 决定

1. **§4 读侧核对身份**:和 T6 一起做(2026-12-08,用户照建议)。
2. **§6 作废旧 key**:提前到首次提交审核前(2026-12-08,用户照建议)。
3. 冷启动变慢时的退路(§8)**先不定**,等 T7 / T8 的数字出来再说。
