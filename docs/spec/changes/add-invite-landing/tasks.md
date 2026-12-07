# Tasks: add-invite-landing

## Now
2026-12-07(实现):**T4、T5 完成**——邀请改为网页链接(T5);关联文件已由 CI 发布到 `cofit-lmdyd.web.app`,Apple CDN 当天已取到(T4,`d8b82ff`)。⚠️ **含 T5 的版本不能在 T8 落地页上线之前发 TestFlight**:T5 起分享的是网页链接,落地页没上线时没装 App 的人点开是 404,装了 App 的人在 T6 之前也会先到网页。下一步 agent:T7 粘贴邀请、T8 落地页(首次发布前给用户看)、T6 关联域名接入 App(Apple CDN 已有文件,可以开始)。
2026-12-07:权限 T1b(托管部署)、T2(Associated Domains)已由用户在权限设置会话里做完。
2026-12-07:**T3 写完,用户同日按默认确认**——delta [specs/invite/spec.md](specs/invite/spec.md)(`invite` 第一次立规格,13 条要求,含现有的分享 / 预览 / 失效提示)与 [design.md](design.md)(链接格式与生成 / 识别分离、关联文件、托管与 CI、落地页、粘贴入口、不登录的房间信息接口、换域名步骤、统计接入点)。`check-delta` 只剩「房间 ID」被当成机制词的提示(界面上就叫「房间 ID」,保留)。
要用户定的三件见 design.md §13(上架前「去 App Store」指向哪、链接预览的语言、LINE 里自动转系统浏览器)。用户确认后:T5、T7 不依赖别人可以先做;T4 等 T1b(权限在另一个会话里处理),T6 等 T2 且 T4 部署满一天。
`lib/features/room/`、`lib/features/invite/` 的文案已由 `add-i18n` 于 2026-12-06 先抽完(用户要求本地化先做完):本 change 新增的文字直接进文案表(`@_ROOM` / `@_INVITE` 分区),不要再写中文字面量。

## M1 · 域名与托管
- [x] ~~T1 买域名,并在 Firebase console → Hosting 里把它接到项目 `cofit-lmdyd`~~ dropped: 2026-12-05 用户决定首发不买域名,用自带托管地址;以后换域名见 M5
- [x] T1b 给 CI 用的服务账号加上托管的部署权限(Google Cloud console → IAM → 现在部署规则用的那个服务账号 → 加角色「Firebase Hosting Admin」);首次发布落地页前 agent 会把页面内容给你看 — owner: me · verify: T4 的工作流 success · done 2026-12-07
  - evidence(权限设置会话): CI 服务账号 `firebase-adminsdk-fbsvc@cofit-lmdyd.iam.gserviceaccount.com` 已有 Firebase Hosting Admin,`gcloud projects get-iam-policy` 核对过;项目已有默认站点 `cofit-lmdyd.web.app`,T4 直接用
- [x] T2 Apple Developer → Identifiers → `com.passerbo.cofitapp` 勾上 Associated Domains(自动签名会重新生成描述文件)— owner: me · verify: Xcode 里 Signing & Capabilities 不报错 · done 2026-12-07
  - evidence(权限设置会话): 用 App Store Connect API 核对 App ID 能力,改前没有、改后多了 `ASSOCIATED_DOMAINS`,原有能力都在。⚠️ 下一次打包需要刷新描述文件(T6 加 entitlements 时一并确认)
- [x] T3 写 delta 与 design.md;用户确认 — owner: agent · verify: `spec_tool.py check-delta` 通过 + 用户说可以 · done 2026-12-07(用户按默认确认)
  - 2026-12-07: delta 与 design 已写,等用户确认。`check-delta` 通过(只有「房间 ID」的机制词提示,是界面用语)
- [x] T4 Hosting 配置 + 关联域名文件(`/.well-known/apple-app-site-association`,只匹配 `/r/*`)+ CI 部署工作流,发布到 `cofit-lmdyd.web.app` — owner: agent · after: T1b, T3 · verify: `curl` 该地址返回 JSON 且 `content-type` 为 `application/json`;工作流 success · done 2026-12-07
  - 2026-12-07 代码就绪(未推送):`hosting/public/.well-known/apple-app-site-association`、`firebase.json` 的 hosting 段(`ignore` 只写 `firebase.json` 与 `node_modules`,关联文件的 `Content-Type: application/json`;落地页的 `/r/**` rewrite 等 T8 加)、`.github/workflows/deploy-hosting.yml`(部署前检查 App ID,部署后 curl 验证 200 + application/json、不跟重定向)。本机 `firebase emulators:exec --only hosting` 验证:关联文件 200 + `application/json`,根路径 404(T8 之前没有页面)
  - 2026-12-07 已推送(`d8b82ff`),`deploy-hosting.yml` run 47835610896 success(含部署后的 200 + application/json 检查)。线上 `curl -sI https://cofit-lmdyd.web.app/.well-known/apple-app-site-association` → 200、`content-type: application/json`、无重定向;Apple CDN 副本 `app-site-association.cdn-apple.com/a/v1/cofit-lmdyd.web.app` 当天就已是新文件

## M2 · App 内的链接
- [x] T5 链接格式改为网页链接:生成用的域名只有一处、可由远程参数覆盖(默认自带托管地址);解析认一张域名清单 + 旧格式;分享文案带上新链接 — owner: agent · after: T3 · verify: 单测(新格式拼装 / 解析、旧格式仍可解析、缺字段返回空、清单外的域名不认、远程参数为空或乱填时退回默认域名) · done 2026-12-07
  - `invite/domain/invite_link_hosts.dart`(生成用的域名 + 识别清单,远程参数 `invite_link_host` 只在清单里才用);`invite_link_format.dart` 的 `build`(网页链接)/ `tryParse`(两种格式)/ `findInText`(候选只取 URL 允许的 ASCII 字符,所以链接前后紧挨着中日文也找得出;句末标点去掉);生成统一走 `BuildInviteLinkUsecase`(建房完成页原来直接拼链接,已改)。分享文案不用改(`{link}` 换成网页链接)。测试:`test/features/invite/domain/invite_link_format_test.dart`(21 个)、`test/features/invite/provider/build_invite_link_usecase_provider_test.dart`(3 个)、`feature_flags_test.dart` 加 1 个
- [ ] T6 App 加关联域名(`Runner.entitlements`),从网页链接冷启动 / 从后台进入都走到现有的邀请预览 — owner: agent · after: T2, T4, T5 · verify: 模拟器 `xcrun simctl openurl` 打开链接后出现邀请预览(截图)
- [ ] T7 粘贴邀请:起名后的一步(仅当用户没有任何房间)+ 加入房间入口的粘贴框;无效内容给出提示 — owner: agent · after: T5 · verify: widget test(有效链接进预览、无效内容提示、跳过);界面先走 `ui-implementation` skill
- [ ] T8 落地页(静态,通用文案):说明 + 「打开 App」+「去 App Store」+「复制邀请」;四语;社交预览图与标题 — owner: agent · after: T4 · verify: 手机 Safari 截图;把链接贴进 iMessage 能看到预览卡

## M3 · 落地页显示房间信息(取舍线上可后做)
- [ ] T9 不登录可访问的接口:凭房间与校验串返回房间名、成员人数;校验不对与房间不存在返回同一种结果;加访问频率限制 — owner: agent · after: T8 · verify: Functions 单测 + 模拟器测试
  - 2026-12-07 design §7:新集合 `invite_info_limits` 要改 `firestore.rules`(只服务端写,部署前贴 diff 给用户);它的 TTL 策略要用户在 Firebase console → Firestore → TTL 建一次(字段 `expiresAt`)
- [ ] T10 落地页接上 T9;取不到时退回通用文案 — owner: agent · after: T9 · verify: 截图(有信息 / 取不到两种)

## M4 · 验收
- [ ] T11 真机:从 iMessage、LINE、微信各点一次——装了 App 进预览并加入;删掉 App 后点到落地页 → 装回来 → 粘贴邀请进房 — owner: me · after: T6–T8 · verify: 用户确认;微信内置浏览器打不开 App 属于已知限制,落地页要有「在浏览器中打开」的提示
- [ ] T12 文档:`CLAUDE.md` 深链一节、`docs/flows_status.md` F3、`docs/release/app_store_connect_testflight.md` 的已知问题 — owner: agent · after: T11 · verify: 用户过目

## M5 · 换成自有域名(以后,不在首发)
- [ ] T13 买域名并在 Firebase console → Hosting 里接到项目(按页面提示加 DNS 记录,等证书签发)— owner: me · verify: 浏览器打开 `https://<域名>/` 不报证书错误;把域名告诉 agent
- [ ] T14 新域名加进 App 的识别清单与关联域名,发一个版本;两个域名下的链接都能进房间 — owner: agent · after: T13 · verify: 单测 + 模拟器两种链接各开一次
- [ ] T15 T14 的版本普及后,在 Remote Config 把生成用的域名切到自有域名 — owner: me · after: T14 · verify: 新分享出去的链接是新域名,旧链接仍可用
