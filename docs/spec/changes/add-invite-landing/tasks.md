# Tasks: add-invite-landing

## Now
2026-12-09:**外部组已是 1.0.0 (13)**(通过 Beta 审核),落地页「下载 App」进来的人拿到的是有网页链接、粘贴邀请的版本。
2026-12-08:**1.0.0 (12) 已上 TestFlight 内部组**(`7c8d0eb`),含 T5、T6、T7。T6 剩的登录后邀请预览截图、T8 的手机 Safari / iMessage 预览卡、T11 真机走查都可以用这个包做。外部组仍是 build 4。
2026-12-08(实现):**T6 代码完成**——`Runner.entitlements` 加 `applinks:cofit-lmdyd.web.app`;`Info.plist` 加 `FlutterDeepLinkingEnabled = false`(不加时 App 收到邀请后又被 Flutter 扔回 Safari);`AppDelegate.swift` 的 `LaunchLinkForwarder` 补上冷启动(UIScene 下 `app_links` 6 收不到拉起 App 的链接,**旧的 `cofit://` 冷启动也一直是丢的**,一起修好)。模拟器 debug 日志验证四种路径都送到了;描述文件已用 API key 刷新,Release 真机构建签名带上了关联域名。**剩**:登录状态下的邀请预览截图(模拟器未登录;用户登录后补,或并进 T11 真机)。下一步:T9 / T10 可后做,L3 T5(邀请两条统计)可以开始。
2026-12-07(实现):**T7 完成**(粘贴邀请:起名后问一次 + 「我的房间」手动加入认邀请链接,四语,widget test;`b83f9de`)。**T8 落地页本机就绪**(`hosting/public/r.html`、`index.html`、`assets/`、`firebase.json` 的 rewrite 与缓存头;模拟器 + 浏览器窗格截图),用户同日看过截图同意发布,**已上线**(`89ebfae`,Deploy Hosting run 47846956347 success)。T8 剩手机 Safari 截图与 iMessage 预览卡(可并进 T11 真机)。下一步 agent:T6 关联域名接入 App。⚠️ TestFlight 公开链接进的是外部组,外部组还停在 build 4(没有粘贴邀请),外部组更新前「先装再粘贴」这条路对新人不通。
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
  - 2026-12-08 代码完成:
    - `ios/Runner/Runner.entitlements`:`com.apple.developer.associated-domains = [applinks:cofit-lmdyd.web.app]`。
    - `ios/Runner/Info.plist`:`FlutterDeepLinkingEnabled = false`。先不加跑了一次:网页链接进了 App,日志随即 `Failed to handle route information in Flutter.`,Flutter 把链接扔回系统,Safari 同时打开同一个地址。加了之后只走 `app_links`。
    - `ios/Runner/AppDelegate.swift`:`LaunchLinkForwarder`(场景生命周期代理,willConnect 时把拉起 App 的网页地址 / URL 交给 `AppLinks.shared.handleLink`)。原因:App 用 UIScene,`app_links` 6.4.1 只听 AppDelegate 回调,Flutter 的兜底转成 `didFinishLaunchingWithOptions` 它不处理;`app_links` 7 支持 UIScene 但要 Flutter 3.44。修之前冷启动的网页链接与 `cofit://` 都收不到。
    - `invite/data/app_links_deep_link_source.dart`:debug 构建收到链接时打印 `[invite] link <scheme>://<host><path> → room <id> / ignored`(不带校验串)。
    - 模拟器(iPhone 16e,iOS 18.4,debug,未登录)`xcrun simctl openurl` + 系统日志:网页链接冷启动 / 运行中、`cofit://` 冷启动 / 运行中,四种都打印出 `room <id>`(冷启动两种修之前都没有);网页链接直接进 App,不再出现 Safari。
    - 签名:本机缓存的两个描述文件都没有关联域名;按发布记忆用 API key 跑 `xcodebuild … -allowProvisioningUpdates … build`(Release、generic iOS)BUILD SUCCEEDED,新的开发描述文件 `associated-domains = *`,签出的 App entitlements 带 `applinks:cofit-lmdyd.web.app`。上传时的发布签名走 `upload_testflight.sh` 的云签名(同一把 key,会自动生成)。
    - `flutter analyze` 无告警,全量 923 个通过。**未做**:登录后的邀请预览截图(verify 原文要求)
- [x] T7 粘贴邀请:起名后的一步(仅当用户没有任何房间)+ 加入房间入口的粘贴框;无效内容给出提示 — owner: agent · after: T5 · verify: widget test(有效链接进预览、无效内容提示、跳过);界面先走 `ui-implementation` skill · done 2026-12-07
  - 起名后的一问:「刚起完名」标记 `profile/provider/just_onboarded_provider.dart`(值 = 账号,起名页在**写入之前**记下、保存失败撤回);`InviteLinkGate` 进来时和启动流程读完房间列表时各看一次——标记是这个账号、没有等着弹的邀请、房间列表已读完且为空才问,问之前取走标记(每个账号只问一次)。弹层 `invite/presentation/widget/invite_paste_sheet.dart`:标题、说明、多行文本框(单行框会删掉粘贴进来的换行,链接和下一行的字会粘在一起)、「粘贴」、「打开邀请」、「跳过」。点「粘贴」才读剪贴板;读到的内容里认出邀请**直接关闭进预览**(少点一下),认不出就留在框里提示;剪贴板空时提示「剪贴板里没有内容」。主按钮叫「打开邀请」而不是 design.md 写的「进入」(下一步是邀请预览,不是直接进房)。认出的邀请经 `PendingInviteNotifier.open` 写进 pending,和点链接同一条路弹预览;邀请相关的弹层一次只开一个。
  - 「我的房间」手动加入:先 `findInText`,认出邀请就关掉输入框交给邀请预览,否则按房间 ID 加入(原逻辑不变)。输入框改多行;标题 / 标签 / 空输入提示 / 页尾那行改成「邀请链接或房间 ID」的意思(四语)。
  - 文案:`@_INVITE` 新增 8 个键(`invitePaste*`),`@_ROOM` 改 6 个键的值(`roomManualJoinButton`、`roomManualJoinTitle`、`roomIdLabel`、`roomIdRequired`、`roomHaveIdLead`、`roomHaveIdAction`),四语,已 `gen-l10n`。
  - 测试:`test/features/invite/presentation/widget/invite_paste_sheet_test.dart`(8 个:打开时不读剪贴板、整段文字认出、认不出提示且可改、点粘贴直达、粘贴内容认不出、剪贴板空、跳过、375×667 + 1.3 倍字不溢出)、`test/features/invite/presentation/invite_link_gate_test.dart`(8 个:问一次、粘贴后弹预览、跳过后不再问、点链接打开的不问、已有房间不问、老用户不问、别的账号不问、房间列表没读完先不问)、`onboarding_page_view_test.dart` 加标记断言、`room_create_join_analytics_test.dart` 加 1 个(手动加入粘贴邀请)。`flutter analyze` 无告警,全量 923 个通过。没有在真机 / 模拟器上走(要新注册账号,T11 真机时一起看)
- [ ] T8 落地页(静态,通用文案):说明 + 「打开 App」+「去 App Store」+「复制邀请」;四语;社交预览图与标题 — owner: agent · after: T4 · verify: 手机 Safari 截图;把链接贴进 iMessage 能看到预览卡
  - 2026-12-07 本机就绪(子代理起草,主会话审过):`r.html`(内联 CSS / JS,无第三方、无 cookie、无统计;四语按 `navigator.languages`;「下载 App」上架前指向 TestFlight 公开链接 + 测试版说明;「在 App 中打开」走 `cofit://`,只在 iPhone / iPad 显示;「复制邀请」失败时退回长按复制框;微信 / LINE / 非 iPhone 提示;LINE 自动加 `openExternalBrowser=1` 重开一次;`showRoom` 给 T10 留好,只用 `textContent`)、`index.html`(根路径简介)、`assets/og.png`(1200×630)、`assets/icon.png`。模拟器(端口 5002):`/r/<id>?h=` 与带 `/` 的都 200 + `max-age=300`,`/`、`/assets/*`、关联文件都对。页面逻辑用一次性的 node 脚本测过 20 项(语言、路径解析、LINE 改写、设备判断、复制成功 / 失败、`showRoom` 防注入、四语键齐全),脚本不进仓库。iPhone 宽度(390)截图:主界面、已复制、微信提示。用户 2026-12-07 看过截图同意发布。
  - 2026-12-07 已上线:`89ebfae` 推送后 `deploy-hosting.yml` run 47846956347 success(含部署后关联文件检查)。线上 `curl`:`/r/<id>?h=…` 与 `/r/<id>/?h=…` 200 + `text/html` + `max-age=300`;`/`、`/assets/og.png`、`/assets/icon.png` 200;关联文件仍 200 + `application/json`、无重定向、内容未变。**待**:手机 Safari 截图、iMessage 预览卡(verify,可并进 T11)。中文标点用的是全角,App 文案表多为半角,留给 N4 校对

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
