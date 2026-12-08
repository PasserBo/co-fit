# Tasks: move-realtime-auth-to-server

## Now
2026-12-09:**T9 完成,全部任务做完**。用户:Remote Config `min_supported_build` 设为 `13` 并确认旧构建打开只能去更新;Ably 控制台已作废 T2 那把 key;本机 `.env` 的 `ABLY_API_KEY` 已清空。agent 核对:Remote Config 模板里 `min_supported_build` 默认值为 `"13"`;`.env` 里该项的值长度为 0。下一步:可以归档这个 change。
2026-12-09:**T9 第 1 步完成——(13) 已推给外部组「Invited Testers」并通过 Beta 审核(当场 `IN_BETA_TESTING`)**,用户决定不等本地化。外部组之前实际是 build 7。下一步(你):Remote Config 把 `min_supported_build` 设成 `13` 并发布,确认 (12) 或更早的包打开只能去更新;然后 Ably 控制台作废 T2 那把 key,本机 `.env` 删掉 `ABLY_API_KEY`;做完告诉 agent 更新文档。
2026-12-08:**T8 用户用 (13) 真机测完,回复「没问题」**。M2 全部完成。下一步 T9(你):要等外部组换上带短期凭证的构建——外部组本地化完成前不推,所以 T9 跟着 L2 走;顺序见 design §6(外部组新构建 → `min_supported_build` → 作废旧 key、删 `.env` 的 `ABLY_API_KEY` → 提交审核)。
2026-12-08:**1.0.0 (13) 已上 TestFlight 内部组**(`f5d922f`),含 T8a(连不上满 15 秒显示离线)。下一步用 (13) 做 T8:飞行模式约 15 秒显示「网络已断开」、关掉后自己连上;放置一小时后仍连着。之后 T9 作废旧 key。
2026-12-08(T8 发现):**飞行模式下「正在连接」要 1–1.5 分钟才变「离线」**(SDK 的挂起判定慢,见 design §3.4);关飞行模式能自己连上。用户选「改成 15 秒」:加了 `RealtimeStallWatch`,连不上满 15 秒就显示离线,连上即清除,进后台停表。全量 957 个测试通过,analyze 无问题。**未提交、未进包**;下一个 TestFlight 包里再验一次飞行模式。T8 其余项照旧。
2026-12-08:**1.0.0 (12) 已上 TestFlight 内部组**(`7c8d0eb`),是第一个领短期凭证、不带 key 的包。用户要求直接发包。
2026-12-08:**T7 用户自测,回复「没问题」**。没有单独验过的两项留给 T8:领不到凭证时不崩(例如飞行模式下冷启动,应显示正在连接 → 离线,恢复网络后自己连上)、放置超过 1 小时后连接仍正常(续期)。下一步 T8 真机双设备走查(用 (12)),之后 M3 / T9 作废旧 key。
2026-12-08(实现):**T6 完成,未提交**——App 不再带 Ably key,登录后经 `issueRealtimeToken` 领凭证;读侧按连接身份核对在线成员与房间事件;`build_ipa.sh` / `launch.json` / README / CLAUDE.md 不再要 `.env`。全量 944 个测试通过,Release 构建里搜不到旧 key。**下一步 T7 模拟器双账号走查**:要两个已登录的账号(用户在模拟器上登录);续期那项要先加「debug 接本机 Functions 模拟器 + 短有效期」的开关(T7 里做)。
2026-12-08(实现):T4 完成。**T5 完成(单测 + 真服务冒烟 7 项全过),未提交、未部署**:`functions/src/realtime_token/`(签发逻辑 + callable `issueRealtimeToken`)、`functions/test/realtime_token.test.ts`、真服务冒烟脚本 `functions/scripts/smoke_realtime_token.js`。已推 main(`b2753fe` 设计、`2afdf6f` 函数),**已上线**:第一次 CI 部署(run 47888424266)因 CI 账号不能给函数运行账号授权读密钥而失败(403,准备阶段,线上未动);用户在 console 调整权限后重跑成功(CLI 日志:给 `154412755372-compute@` 授了 `ABLY_SERVER_KEY` 的 Secret Accessor,`issueRealtimeToken` 新建、`partnerStartPush` 照常更新)。未登录直接调返回 401 UNAUTHENTICATED。下一步 agent 做 T6。
2026-12-08:**T3 用户确认,两条都照建议**——读侧按 clientId 核对身份并进 T6;作废旧 key 提前到首次提交审核前(M3 已改写)。下一步:用户做 T4(design.md §5);agent 的 T5 / T6 代码可以先写、先在本机测,**T4 完成前不推送 `functions/`**(CI 部署会因缺密钥失败)。⚠️ 提前作废的前提是 T6 赶在首次提交审核前进包,赶不上就退回原计划(见 T9)。
2026-12-08:T3 design 写完,交用户过目([design.md](design.md))。要点:服务端用一把只给服务端的 key 向 Ably 换凭证,只把字符串交给 App(`ably_flutter` 1.2.43 在 iOS 上解错凭证对象的到期时间、签名请求有浮点换算,都绕开);callable `issueRealtimeToken`,clientId 固定 `cofit-<uid>`,权限同 T2,1 小时;续期交给 SDK、App 不缓存;领不到 = 断网。**要用户定两件**:§4 读侧按 clientId 核对身份(建议和 T6 一起做);§6 作废旧 key 提前到上架前(建议,前提是 T6 赶在首次提交审核前进包)。用户过目后:T4(你,步骤见 design §5)→ T5 → T6。
2026-12-07:T2 完成——现有 key 已收紧为 `room:*` + publish / subscribe / presence,App 里实测正常(见 T2 evidence)。Functions 的 CI 部署也已修好(`add-partner-start-push` T19 B,run 47671894814 success),M2 不再被卡。**下一步 agent 写 T3 design**(签发接口契约、续期、旧凭证作废)。⚠️ T4 把 Ably 服务端 key 存成 Functions 的密钥时,CI 服务账号大概还要补 Secret Manager 的角色(权限设置会话的提醒)。
2026-12-05:T1 完成(清单写在 T1 下面)。

## M1 · 收紧现有凭证(上线前必须)
- [x] T1 查清 App 实际用到的频道名与能力,写成 T2 的操作清单;确认 App 没有用到被去掉的能力(如历史消息)— owner: agent · verify: 把清单写在本任务下 · done 2026-12-05
  - evidence: 只有 `lib/firestore/ably_service.dart` 调用实时服务。频道名只有一种:`room:<房间 id>:events`(第 190 行)。用到的操作:发消息(`publish`)、收消息(`subscribe`)、上下线与读在线名单(`presence.enter / update / leave / get / subscribe`)。没有用到历史消息、统计、频道元数据、推送
  - **T2 的操作清单**:资源(Resource)填 `room:*`;能力(Capabilities)只勾 **Publish、Subscribe、Presence** 三项;其余(History、Stats、Channel metadata、Push subscribe、Push admin、Privileged headers 等)全部去掉。不要勾「所有频道」
- [x] T2 Ably 控制台 → 本 App → API Keys → 现在 `.env` 里那把 key → 编辑权限:资源限定为房间频道的命名空间(具体填什么见 T1 的清单),能力只留 subscribe、publish、presence;去掉 history、statistics、channel-metadata、push-admin 等其余全部 — owner: me · after: T1 · verify: 改完后用现有的 TestFlight 包进房间、出一张卡、另一台能看到(功能不受影响) · done 2026-12-07
  - evidence(权限设置会话): 改之前,用 `.env` 的 key 申请一个不指定权限的临时 token(会继承 key 的全部权限),读出来是 `{"[*]*": ["history","presence","publish","subscribe"]}`(所有频道含 `[meta]`;本来就没有 stats / channel-metadata / push)。用户在控制台改完后再读一次,是 `{"room:*": ["presence","publish","subscribe"]}`。本机 REST 探测:发消息到 `room:capcheck:events` → 201(说明 `room:*` 能匹配 `room:<id>:events` 这种两段冒号的频道名);发到非 `room:` 频道 → 401 / 40160;读 `room:capcheck:events` 的历史 → 401 / 40160。用户把 App 划掉重开后进有人的房间,回复「正常」(看得到别人、能出牌)。在线名单与订阅只在 App 里验证过,命令测不了

## M2 · 短期凭证
- [x] T3 design.md:签发接口的契约(谁能调、返回什么、有效期、绑定的身份)、续期与失败时客户端的状态、旧凭证的作废步骤 — owner: agent · verify: 用户过目 · done 2026-12-08(用户确认,§9 两条照建议)
  - 2026-12-08 写完 [design.md](design.md),用户同日确认。依据:读了 `ably_flutter` 1.2.43 的 iOS 桥接(`AblyFlutterReader.m` 的 TokenDetails / TokenRequest 解码、`AblyFlutter.m` 的认证回调)与 Pods 里 ably-cocoa 1.2.53 的 `ARTAuth.m` / `ARTRealtime.m` / `ARTRealtimePresence.m`(RTP8c:不知道 clientId 时拒绝 enter);`fvm flutter pub add cloud_functions --dry-run` 解析出 6.5.1,与 `firebase_core` 4.15.2 兼容
- [x] T4 Ably 控制台新建一把只给服务端用的 key(权限同 T2;Revocable tokens 不勾),CI 服务账号加 Secret Manager Viewer(完整步骤见 design.md §5),存成 Functions 的密钥:`NODENV_VERSION=20.12.0 firebase functions:secrets:set ABLY_SERVER_KEY --project cofit-lmdyd`(按提示粘贴,不要写进任何文件)— owner: me · after: T3 · verify: 命令成功;告诉 agent 一声 · done 2026-12-08
  - 2026-12-08:服务端 key 已建(权限同 T2,Revocable tokens 不勾);`firebase functions:secrets:set ABLY_SERVER_KEY` 由用户在本机运行,`functions:secrets:get` 显示 Version 1 ENABLED。CI 服务账号 `firebase-adminsdk-fbsvc@cofit-lmdyd.iam.gserviceaccount.com` 加 Secret Manager Viewer:用户在 console 加好并确认(本机 gcloud 登录已过期,未能用命令核对;T5 第一次 CI 部署时会验证)
- [x] T5 服务端签发接口 `issueRealtimeToken`(callable):只有登录用户能调,凭证绑定该用户、权限同 T2、有效期一小时;只返回凭证字符串(契约见 design.md §2);`functions/.secret.local` 加进 `.gitignore` — owner: agent · after: T3;代码可先写,推送等 T4 · verify: `cd functions && npm test`(未登录被拒、身份绑定正确、权限范围、失败时日志里没有凭证)+ 本机用服务端 key 做一次真 Ably 冒烟(design §7) · done 2026-12-08
  - 2026-12-08 代码完成:`src/realtime_token/logic.ts`(clientId `cofit-<uid>`、权限 `room:*` 三项、1 小时)、`handler.ts`(未登录 → unauthenticated;App 传的参数不看;实时服务失败 / 空凭证 / 身份对不上 → unavailable;日志只写错误码;`ably` 只在第一次签发时加载,不拖慢 partnerStartPush 冷启动)、`index.ts` 接线(`defineSecret('ABLY_SERVER_KEY')` 只绑在这个函数上)。依赖加 `ably` ^2.30.0。`.gitignore` 加 `functions/.secret.local`。
    - `npm run build` 通过;`npx jest` 40 个通过(新增 11 个:身份绑定、权限、有效期、未登录、忽略输入、失败日志不含报错原文、身份对不上不交凭证)。编译后的 `lib/index.js` 导出 `partnerStartPush, issueRealtimeToken`;用假 key 走真实网络,实时服务返回 40400(说明动态加载 `ably` 与请求路径通)。
    - ⚠️ 本机网络 HTTPS 有中间证书,Node 直接访问外网报 `self-signed certificate in certificate chain`;加 `--use-system-ca` 即可(Node 22.17 支持)。
    - 冒烟脚本(只打印检查结果,不打印 key 与凭证;空 key、假 key 都试过会正确失败):`cd functions && npm run build && ABLY_SERVER_KEY="$(NODENV_VERSION=20.12.0 firebase functions:secrets:access ABLY_SERVER_KEY --project cofit-lmdyd 2>/dev/null)" node --use-system-ca scripts/smoke_realtime_token.js`。
    - 2026-12-08 用户本机运行,**7 项全部通过**:签发、身份 `cofit-smoke-<时间戳>`、有效期 60 分钟、房间频道发消息成功、读历史被拒(40160)、非 `room:` 频道被拒(40160)、进 presence 并读到自己。另有两条 Ably 警告 40171(脚本直接拿凭证字符串、没有续期手段)是脚本本身的预期,App 里有认证回调不会出现。
    - 2026-12-08 部署:CI run 47888424266 第 2 次成功(第 1 次 403 见 Now);线上 `curl -X POST …/issueRealtimeToken -d '{"data":{}}'` → 401 `UNAUTHENTICATED`("Sign in to connect.")
- [x] T6 客户端改为用签发接口取凭证并自动续(加 `cloud_functions` 6.x);取不到时进入现有的「未连接」状态;**读侧按 clientId 核对在线成员与房间事件**(design §4,2026-12-08 定);安装包与 `.env` 里不再需要长期凭证(`scripts/build_ipa.sh`、`.vscode/launch.json`、`CLAUDE.md` 的启动命令同步;删掉 `ABLY_CLIENT_ID_PREFIX`)— owner: agent · after: T5 · verify: 单测(回调失败抛异常不返回 null、clientId 格式、身份过滤);全量 `fvm flutter test`;Release 构建里搜不到旧 key 的密钥部分 · done 2026-12-08
  - 2026-12-08 代码完成(未提交):
    - 依赖加 `cloud_functions` ^6.5.1(SPM;Release 构建通过)。
    - `lib/firestore/realtime_token_source.dart`:`RealtimeTokenSource` / `FirebaseRealtimeTokenSource`(callable `issueRealtimeToken`,us-central1,15 秒超时,只取 `token`);`RealtimeAuthCallback`:每次都领新的、同一时刻只发一个请求、失败一律抛 `RealtimeTokenUnavailable`(不带原文)、绝不返回 null;debug 打印 `[realtime] token in …ms`。
    - `lib/firestore/realtime_identity.dart`:`cofit-<uid>` 规则(与服务端同)+ `verifiedRealtimeUserId`。`ably_service.dart`:`ClientOptions(clientId, authCallback)`,没有 key;在线成员与房间事件只认身份一致的(`verifiedPresenceMember` / `verifiedRoomEventPayload`),内容没写 userId 时用连接身份。
    - `ably_state_machine.dart`:删掉 `ABLY_API_KEY` / `ABLY_CLIENT_ID_PREFIX` 与 `unconfigured` 状态(`isConfigured` 字段一起删);房间页连接状态的对应分支与测试同步删。
    - `scripts/build_ipa.sh` 不再要求 / 读取 `.env`;`.vscode/launch.json` 去掉 `--dart-define-from-file=.env` 与「No Ably」配置;README、`app_store_connect_testflight.md`、CLAUDE.md 同步。
    - 验证:`flutter analyze` 无告警;新增 `test/firestore/realtime_token_source_test.dart`(8)与 `realtime_identity_test.dart`(14),全量 `fvm flutter test` 944 个通过。`fvm flutter build ios --release --no-codesign` 成功;在 `Runner.app` 里按 `.env` 旧 key 的密钥部分与 key 名搜索,**都是 0 个文件**(命令只输出个数),`App.framework` 里能搜到 `issueRealtimeToken`(说明搜索有效)。
- [x] T7 模拟器双账号走查:进房、互相看到、出牌同步、切后台回来、断网重连、退出登录换账号;**领取失败不崩**;接本机 Functions 模拟器把有效期调到 2 分钟看续期;记首次连上的耗时(design §7)— owner: agent · after: T6 · verify: 录屏或截图 + 日志 · done 2026-12-08(用户自测)
  - 2026-12-08 用户自测后回复「没问题」(以用户确认代替录屏 / 日志)。领取失败不崩、续期这两项没有单独验证,并进 T8。
- [x] T8 真机双设备走查(同 T7),尤其是冷启动后第一次连上要多久 — owner: me · after: T7,TestFlight 包 · verify: 用户确认;明显变慢或不稳就告诉 agent,再决定怎么办 · done 2026-12-08(用户确认)
  - 2026-12-08 用 (12) 发现:飞行模式下「离线」要 1–1.5 分钟才出现;关飞行模式能自动连上。→ T8a
  - 2026-12-08 用 (13) 测完,用户回复「没问题」(以用户确认代替录屏 / 日志)。
- [x] T8a 连不上满 15 秒就显示「离线」(design §3.4)— owner: agent · after: T8 发现 · verify: `test/firestore/realtime_stall_watch_test.dart` 11 项 + `room_connection_status_provider_test.dart` 新增 2 项;下一个 TestFlight 包里真机再看一次 · done 2026-12-08(单测;1.0.0 (13) 真机随 T8 确认)

## M3 · 作废旧凭证(首次提交审核前,2026-12-08 定)
- [x] T9 用短期凭证的构建进外部组后:Remote Config 的 `min_supported_build` 设成这个构建号(`add-launch-safety-net`);确认旧构建打开只能去更新;然后在 Ably 控制台作废(revoke)T2 那把 key,本机 `.env` 删掉 `ABLY_API_KEY`;**之后再提交审核**(步骤见 design.md §6)— owner: me · after: T8,外部组已是新构建 · verify: 新构建仍能连上;旧构建打开只能去更新;告诉 agent 更新文档 · done 2026-12-09
  - 2026-12-09 外部组已是 (13)(`scripts/testflight_external.rb 13 --submit`,状态 `IN_BETA_TESTING`)。
  - 2026-12-09 用户完成:`min_supported_build` = 13(旧构建打开只能去更新,用户确认;agent 用 `firebase remoteconfig:get` 核对值为 13);Ably 作废 T2 的 key(用户确认,agent 无法另行核对);`.env` 的 `ABLY_API_KEY` 值已清空(agent 核对)。
  - 退路:T6 赶不上首次提交审核的话,按原计划——新版本上架满两周、旧版本都被最低版本挡住后再作废
