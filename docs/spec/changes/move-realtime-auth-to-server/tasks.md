# Tasks: move-realtime-auth-to-server

## Now
2026-12-07:T2 完成——现有 key 已收紧为 `room:*` + publish / subscribe / presence,App 里实测正常(见 T2 evidence)。Functions 的 CI 部署也已修好(`add-partner-start-push` T19 B,run 47671894814 success),M2 不再被卡。**下一步 agent 写 T3 design**(签发接口契约、续期、旧凭证作废)。⚠️ T4 把 Ably 服务端 key 存成 Functions 的密钥时,CI 服务账号大概还要补 Secret Manager 的角色(权限设置会话的提醒)。
2026-12-05:T1 完成(清单写在 T1 下面)。

## M1 · 收紧现有凭证(上线前必须)
- [x] T1 查清 App 实际用到的频道名与能力,写成 T2 的操作清单;确认 App 没有用到被去掉的能力(如历史消息)— owner: agent · verify: 把清单写在本任务下 · done 2026-12-05
  - evidence: 只有 `lib/firestore/ably_service.dart` 调用实时服务。频道名只有一种:`room:<房间 id>:events`(第 190 行)。用到的操作:发消息(`publish`)、收消息(`subscribe`)、上下线与读在线名单(`presence.enter / update / leave / get / subscribe`)。没有用到历史消息、统计、频道元数据、推送
  - **T2 的操作清单**:资源(Resource)填 `room:*`;能力(Capabilities)只勾 **Publish、Subscribe、Presence** 三项;其余(History、Stats、Channel metadata、Push subscribe、Push admin、Privileged headers 等)全部去掉。不要勾「所有频道」
- [x] T2 Ably 控制台 → 本 App → API Keys → 现在 `.env` 里那把 key → 编辑权限:资源限定为房间频道的命名空间(具体填什么见 T1 的清单),能力只留 subscribe、publish、presence;去掉 history、statistics、channel-metadata、push-admin 等其余全部 — owner: me · after: T1 · verify: 改完后用现有的 TestFlight 包进房间、出一张卡、另一台能看到(功能不受影响) · done 2026-12-07
  - evidence(权限设置会话): 改之前,用 `.env` 的 key 申请一个不指定权限的临时 token(会继承 key 的全部权限),读出来是 `{"[*]*": ["history","presence","publish","subscribe"]}`(所有频道含 `[meta]`;本来就没有 stats / channel-metadata / push)。用户在控制台改完后再读一次,是 `{"room:*": ["presence","publish","subscribe"]}`。本机 REST 探测:发消息到 `room:capcheck:events` → 201(说明 `room:*` 能匹配 `room:<id>:events` 这种两段冒号的频道名);发到非 `room:` 频道 → 401 / 40160;读 `room:capcheck:events` 的历史 → 401 / 40160。用户把 App 划掉重开后进有人的房间,回复「正常」(看得到别人、能出牌)。在线名单与订阅只在 App 里验证过,命令测不了

## M2 · 短期凭证
- [ ] T3 design.md:签发接口的契约(谁能调、返回什么、有效期、绑定的身份)、续期与失败时客户端的状态、旧凭证的作废步骤 — owner: agent · verify: 用户过目
- [ ] T4 Ably 控制台新建一把只给服务端用的 key(权限同 T2),存成 Functions 的密钥:`NODENV_VERSION=20.12.0 firebase functions:secrets:set ABLY_SERVER_KEY --project cofit-lmdyd`(按提示粘贴,不要写进任何文件)— owner: me · after: T3 · verify: 命令成功;告诉 agent 一声
- [ ] T5 服务端签发接口:只有登录用户能调,凭证绑定该用户、权限同 T2、有效期一小时 — owner: agent · after: T3, T4 · verify: `cd functions && npm test`(未登录被拒、身份绑定正确、权限范围)+ 模拟器测试
- [ ] T6 客户端改为用签发接口取凭证并自动续;取不到时进入现有的「未连接」状态;安装包与 `.env` 里不再需要长期凭证(`scripts/build_ipa.sh`、`.vscode/launch.json`、`CLAUDE.md` 的启动命令同步)— owner: agent · after: T5 · verify: 单测(取凭证失败 → 未连接、续期);全量 `fvm flutter test`
- [ ] T7 模拟器双账号走查:进房、互相看到、出牌同步、切后台回来、断网重连、退出登录换账号 — owner: agent · after: T6 · verify: 录屏或截图
- [ ] T8 真机双设备走查(同 T7),尤其是冷启动后第一次连上要多久 — owner: me · after: T7,TestFlight 包 · verify: 用户确认;明显变慢或不稳就告诉 agent,再决定怎么办

## M3 · 作废旧凭证(上线后)
- [ ] T9 确认还在用旧凭证的版本都已过期或已被最低版本提示挡住(`add-launch-safety-net` T7),然后在 Ably 控制台作废 T2 那把 key — owner: me · after: T8,新版本上架满两周 · verify: 新版本仍能连上;告诉 agent 更新文档
