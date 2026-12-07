# Design: add-invite-landing

> 2026-12-07 初稿(T3),等用户确认。行为以 [specs/invite/spec.md](specs/invite/spec.md) 为准;本文只写怎么做。

## 1. 一句话

邀请改成 `https://cofit-lmdyd.web.app/r/<roomId>?h=<hash>`。

- **装了 App**:这个地址关联到 App,点开直接进现有的邀请预览。
- **没装 App**:落在同一地址的静态落地页上，可以去下载、复制邀请。
- **装好之后**:把复制的邀请粘贴进 App 即可进房。
- **旧的 `cofit://` 链接**:永远可用。

「生成用哪个域名」和「认哪些域名」分开:

- 生成：只有一处，可以远程切换;
- 识别：认一张清单。

以后换自有域名时不用返工。

## 2. 链接格式(T5)

| | 格式 | 状态 |
|---|---|---|
| 网页链接(新) | `https://<host>/r/<roomId>?h=<shareLinkHash>` | 首发起分享出去的都是它 |
| App 专用链接(旧) | `cofit://room/<roomId>?h=<shareLinkHash>` | 不再生成;**永远可解析**,落地页的「在 App 中打开」也用它 |

- **为什么带 `/r/` 前缀**:关联文件只匹配 `/r/*`,根路径和以后别的页面不会被 App 抢走。
- **`h` 放在查询参数里**:与旧格式一致，校验逻辑不变。

### 生成

仍然只在 `InviteLinkFormat.build`(`lib/features/invite/domain/invite_link_format.dart`,唯一事实源)。

- 新增参数 `host`,由调用方从 `InviteLinkHosts.shareHost(flags)` 取：远程参数 `invite_link_host` 优先，空串时用默认值 `cofit-lmdyd.web.app`。
  - `invite_link_host` 是 Remote Config 字符串参数，作为 `FeatureFlags` 的新字段。
- **防呆**:远程值不在本版本的识别清单里，就忽略它，退回默认值。
  - 这样保证生成出来的链接一定是本版本关联过的域名。
  - 也保证老版本永远不会生成它不认识的域名。
- 分享文案 `roomShareText` 不变，只是 `{link}` 换成网页链接。调用点有两个:
  - `room_created_sheet.dart`(分享按钮与「复制」);
  - `room_main_view.dart` 的 `_shareInvite`。

### 识别

`InviteLinkHosts.recognized = {'cofit-lmdyd.web.app'}`。T14 时加入自有域名。`cofit-lmdyd.firebaseapp.com` 不加：我们不生成它，也不关联它。

`InviteLinkFormat.tryParse(Uri)` 认以下两种:

1. `cofit://room/<id>?h=…`(旧);
2. 以下条件全部满足的网页链接:
   - scheme 为 `https`,或者 `http`(粘贴进来的文字可能带);
   - host 在清单里，大小写不敏感;
   - 路径是 `/r/<id>`,末尾多一个 `/` 也认。

字段处理:

- `id` 与 `h` 去掉首尾空白，任何一个为空就返回 null;
- 其余查询参数忽略(例如推广用的 `ct=`);
- 清单外的域名一律不认。

### 从一段文字里找邀请

`InviteLinkFormat.findInText(String)` 是粘贴入口用的(见 §6)。

- 先用正则找候选:
  - `cofit://room/\S+`;
  - `(https?://)?<清单里的 host>/r/\S+`(没写 scheme 的补成 `https://`)。
- 把候选末尾的标点去掉:
  - 中文和日文标点，例如 `。,」』)!`;
  - ASCII 标点，例如 `.,)!?"'`。
- 逐个交给 `tryParse`,返回第一个有效的。

分享文字是「…加入我的房间「早起组」:https://…」,链接夹在中间也能找出来。

## 3. 关联域名(T4、T6)

### 关联文件

文件在 `hosting/public/.well-known/apple-app-site-association`,没有扩展名:

```json
{
  "applinks": {
    "details": [
      {
        "appIDs": ["J95TRWHWYM.com.passerbo.cofitapp"],
        "components": [{ "/": "/r/*", "comment": "room invites" }]
      }
    ]
  }
}
```

- 必须以 `Content-Type: application/json` 直接返回，不能经过重定向(§4 的 headers 配置)。
- 部署后用两条命令验证:
  - `curl -sI https://cofit-lmdyd.web.app/.well-known/apple-app-site-association`;
  - Apple 的 CDN 副本:`https://app-site-association.cdn-apple.com/a/v1/cofit-lmdyd.web.app`。
- ⚠️ Apple 的 CDN 会缓存这个文件(最长一天左右)。所以:
  - 首次部署要比用到它的 App 版本早至少一天;
  - 模拟器调试可以在 Debug 构建的 entitlements 里用 `applinks:cofit-lmdyd.web.app?mode=developer` 绕开 CDN,同时把设备设成开发者模式。

### App 侧

- `ios/Runner/Runner.entitlements` 加 `com.apple.developer.associated-domains = ["applinks:cofit-lmdyd.web.app"]`。
  - Debug / Profile / Release 三个配置共用这一个文件。
  - 前提是 App ID 已开 Associated Domains(T2,用户在做)。自动签名会重新生成描述文件。
- 深链入口仍是 `app_links`(`AppLinksDeepLinkSource`):
  - 它已经把 universal link 和自定义 scheme 统一成 `uriLinkStream`;
  - 解析换成新的 `tryParse` 即可。
  - 冷启动的处理和现在一样：只订阅流，不再叠加 `getInitialLink()`,否则同一个邀请会到两次。
- **`FlutterDeepLinkingEnabled = NO`(T6 已加,必须保留)**。不加时 Flutter 自己也处理网页链接:把 `/r/<id>` 当路由推给 `MaterialApp`,没有对应路由就**把链接扔回系统,结果 App 收到邀请的同时又跳去 Safari 打开同一个地址**(T6 在模拟器上复现,日志 `Failed to handle route information in Flutter.`)。加了之后链接只走 `app_links`,旧的 `cofit://` 已回归。
- **冷启动的链接要 App 自己转交(T6 发现,旧的 `cofit://` 也一样)**。App 用的是 UIScene 生命周期:被链接拉起时,链接只在 `scene(_:willConnectTo:options:)` 的 connectionOptions 里。`app_links` 6.4.1 只听 AppDelegate 的回调;Flutter 给没迁移到 UIScene 的插件的兜底会把它转成 `didFinishLaunchingWithOptions`,`app_links` 不处理这个,于是**冷启动的邀请一直是丢的**(App 运行中再点链接走 `continueUserActivity` / `openURLContexts`,Flutter 的兜底能转给 `app_links`,一直没问题)。
  - 修法:`ios/Runner/AppDelegate.swift` 的 `LaunchLinkForwarder`,作为场景生命周期代理注册到引擎上,在 willConnect 时把 userActivities 的网页地址和 URLContexts 的地址交给 `AppLinks.shared.handleLink`;返回 NO,不挡别的插件。
  - `app_links` 7 已支持 UIScene,但要 Flutter 3.44;升级后删掉 `LaunchLinkForwarder`。
- 模拟器验证(T6,未登录,看 debug 日志 `[invite] link …`,只在 debug 构建打印、不带校验串):网页链接 / `cofit://` × 冷启动 / 运行中,四种都送到了 `pendingInviteProvider`;网页链接直接进 App、不再跳 Safari。

## 4. 托管与部署(T4)

`firebase.json` 新增 `hosting` 段:

```json
"hosting": {
  "public": "hosting/public",
  "ignore": ["firebase.json", "**/node_modules/**"],
  "cleanUrls": true,
  "rewrites": [
    { "source": "/r/**", "destination": "/r.html" },
    { "source": "/api/invite-info", "function": { "functionId": "inviteRoomInfo", "region": "us-central1" } }
  ],
  "headers": [
    { "source": "/.well-known/apple-app-site-association",
      "headers": [{ "key": "Content-Type", "value": "application/json" }] },
    { "source": "/r/**",
      "headers": [{ "key": "Cache-Control", "value": "public, max-age=300" }] }
  ]
}
```

- ⚠️ **`ignore` 不能用默认值**。默认值含 `**/.*`,会把 `.well-known/` 整个目录漏掉，结果关联文件 404。
- 目录 `hosting/public/` 里放这些:
  - `index.html`:根路径，一页 CoFit 简介 + App Store;
  - `r.html`:落地页，见 §5;
  - `assets/`:预览图、图标;
  - `.well-known/apple-app-site-association`。
- 缓存头要按**请求的路径** `/r/**` 写:写 `/r.html` 只会加在 `cleanUrls` 的 301 上,`/r/<id>` 本身拿不到(T8 在模拟器里验证过)。
- 落地页的 rewrite 只认 `/r/**`。`/api/invite-info` 的 rewrite 等 T9 上线后再加；在那之前落地页直接走通用版。
- **CI**:新增 `.github/workflows/deploy-hosting.yml`。
  - 触发：push main,且 `hosting/**` 或 `firebase.json` 有改动;另加 `workflow_dispatch`。
  - 和 rules 部署共用同一个 secret `FIREBASE_SERVICE_ACCOUNT`。
  - 执行 `firebase deploy --only hosting --project cofit-lmdyd`。
  - 需要「Firebase Hosting Admin」角色(T1b,用户在另一个会话里加)。
  - `firebase.json` 的改动不会触发 rules / functions 的部署(那两个工作流按各自的路径触发)。
- **首次发布前**把落地页截图给用户看(T1b 的约定)。
- 托管地址与 GitHub Pages 的法律文档互不相干，法律文档留在原地址。

## 5. 落地页(T8、T10)

静态 HTML 加一小段内联 JS。

- **不用的东西**:不用框架、不引第三方脚本或字体、不设 cookie、不加统计。
- 页面从 `location.pathname` 取 `roomId`,从 `?h=` 取 `hash`。
- **语言**:按 `navigator.languages` 依次匹配，规则同 App 的 `AppLocale`:
  - `ja*` → 日文;
  - `zh-Hant`、`zh-TW`、`zh-HK`、`zh-MO` → 繁中;
  - 其余 `zh*` → 简中;
  - `en*` → 英文;
  - 都不匹配 → 英文。
  - 四语文案以 JS 对象写在页面里，由 agent 出初稿，并入上线计划 N4 的校对。
- **三个按钮**(行为见 spec):

| 按钮 | 做什么 |
|---|---|
| 去 App Store(上架前文案是「下载 App」) | 页面顶部的 `GET_APP_URL`:上架前是 TestFlight 公开链接,并显示「目前是测试版,通过 TestFlight 安装」(`IS_BETA`);上架后改成 `https://apps.apple.com/app/id6830678977`、`IS_BETA = false` |
| 在 App 中打开 | 跳 `cofit://room/<id>?h=<hash>`。用自定义 scheme 而不是同一个网页地址：同域内跳转不会触发 universal link;它对旧版本 App 也有效。没装 App 时 Safari 会报「地址无效」,所以它是次要按钮 |
| 复制邀请 | `navigator.clipboard.writeText(当前完整地址)`;不支持时退回「选中链接文字 + 提示长按复制」。复制后显示「已复制」与粘贴说明 |

- Safari 里另加 Smart App Banner:`<meta name="apple-itunes-app" content="app-id=6830678977">`。上架后才有用。`app-argument` 先不带(带上会把含 `h` 的地址交给 App,等 T6 接好关联域名后再看要不要)。
- 「在 App 中打开」只在 iPhone / iPad 上显示;链接缺房间或 `h` 时「在 App 中打开」与「复制邀请」都不显示,只剩下载。
- 页面加 `<meta name="referrer" content="no-referrer">`:点「下载 App」时不把含 `h` 的地址带给 TestFlight / App Store。
- **内置浏览器**,按 UA 判断:
  - `MicroMessenger`(微信):显示「点右上角 ⋯ → 在浏览器中打开」。
  - `Line/`:
    - 在地址后追加 `openExternalBrowser=1` 并重新载入。LINE 会改用系统 Safari 打开，而从别的 App 打开网页地址时会触发 universal link,装了 App 的人能直接进 App。
    - Safari 的 UA 里没有 `Line/`,所以不会循环。
    - T11 真机验证;不行就退回只显示提示。
- **不是 iPhone**(UA 不含 iPhone/iPad):显示「目前只有 iPhone 版」,复制邀请仍可用。
- **链接预览**(Open Graph):
  - 内容:`og:title` = 「CoFit」、`og:description` 用英文通用句、`og:image` 用 1200×630 的 `assets/og.png`。
  - 为什么不带房间信息：页面是静态的，抓取预览的爬虫不执行 JS,做不到按房间、按语言出预览。
  - 分享文字本身已经带房间名，而且是分享者那种语言。
- **房间信息(T10)**:
  - 页面载入后 `fetch('/api/invite-info?r=…&h=…')`,同源、不需要 CORS,2 秒超时。
  - 拿到 `room` 就显示房间名和人数。
  - 拿到 `null`、出错或超时，都保持通用文案。
  - 房间名用 `textContent` 写入，不当 HTML 解析(防注入)。

## 6. 粘贴邀请(T7)

### 起名后问一次

- 起名提交成功时，在内存里置一个「刚起完名」标记。onboarding 写 profile 成功后设置;它只活在这次运行里，不存储。
- AuthGate 放行进入 AppShell 后，三个条件都满足就弹出「有邀请链接吗?」:
  - 标记为真;
  - `userBootstrap.joinedRoomIds` 为空;
  - `pendingInviteProvider` 为 null。
- 弹出时清掉标记。所以只会出现一次，跳过后不再出现。
- 起名后 App 被杀掉再打开，就不会再问。可以接受：这种用户还可以在「我的房间」的手动加入入口里粘贴。
- 弹层的内容:
  - 标题;
  - 一个文本框;
  - 「粘贴」按钮;
  - 「进入」与「跳过」。
- **「粘贴」按钮**是用户点了才读剪贴板(`Clipboard.getData`)。iOS 会弹一次系统的「允许粘贴」确认，这是系统行为、可以接受。
  - 也可以直接长按文本框，用系统的粘贴：不会弹那个确认。
  - 不做启动时自动读剪贴板(spec「不主动读取剪贴板」)。
- 确认之后:
  - `findInText` 找到链接 → 关闭弹层，把链接写进 `pendingInviteProvider`,由现有的 `InviteLinkGate` 弹出邀请预览。和点链接走同一条路，预览、加入、失效提示都不用重写。
  - 没找到 → 弹层里提示「没有找到邀请链接」。
- 界面实现前先走 `ui-implementation` skill。文案进文案表的 `@_INVITE` 分区。

### 「我的房间」的手动加入入口

位置在 `my_rooms_page_view.dart` 的 `_ManualJoinSheet`。

- 输入内容先交给 `findInText`:
  - 找到链接 → 关闭输入框，写入 `pendingInviteProvider`,弹出邀请预览;
  - 找不到 → 按房间 ID 加入，和现在一样。
- 标题和提示改成「邀请链接或房间 ID」的意思。

## 7. 不登录可访问的房间信息接口(T9)

| | |
|---|---|
| 位置 | Cloud Functions v2 `onRequest`,`inviteRoomInfo`,us-central1(与现有函数、Firestore nam5 同区),`maxInstances: 3`;代码在 `functions/src/invite_info/` |
| 入口 | 托管的 rewrite `/api/invite-info`(与落地页同源,可被托管 CDN 缓存) |
| 请求 | `GET /api/invite-info?r=<roomId>&h=<hash>` |
| 有效时 | `200 {"room": {"name": "<房间名>", "memberCount": <成员数>}}`;成员数 = 房间文档 `members` map 的键数 |
| 其余一切 | `200 {"room": null}`:参数格式不对(`r` 不匹配 `^[A-Za-z0-9_-]{1,64}$`、`h` 不是 64 位小写十六进制)、房间不存在、`h` 不一致、超出频率限制、内部错误 |
| 缓存头 | 有效与无效**完全相同**:`Cache-Control: public, max-age=60, s-maxage=300` |

- **不透露房间是否存在**(spec 的要求),三件事保证:
  - 「房间不存在」与「`h` 不一致」返回同一个 body、同一组 header;
  - `h` 用常量时间比较;
  - 参数格式正确时总是读一次房间文档，不按是否存在走不同的路。
- **频率限制**:按客户端 IP 计数(取 `x-forwarded-for` 的第一段),每 10 分钟 60 次。
  - 计数文档 `invite_info_limits/{sha256(ip + 当天日期)}`:不存原始 IP,键每天自动轮换。
  - 文档带 `expiresAt`,用 Firestore TTL 策略清理。TTL 策略要在 console 里建一次，这是 me 的事，加进 T9。
  - 超限返回 `{"room": null}`,落地页退回通用版。
- **rules**:新集合 `invite_info_limits` 只有服务端写。按「rules 全部显式声明」的约定加 `allow read, write: if false`。部署前把 diff 贴给用户确认。
  - 它不是用户数据，不进账号删除的清理列表。
- **为什么房间名和人数可以给不登录的人看**:
  - 拿得到它们的人手里有正确的 `(roomId, h)`,也就是被邀请的人;
  - 分享文字本身已经写了房间名;
  - 不返回任何成员的昵称或状态。
- **为什么暴力猜不出**:`h` 是 sha256 十六进制，有 256 位;加上频率限制和 CDN 缓存，猜测和刷量都没有意义。
- **测试**:
  - `functions/test/` 下的单测(有效 / `h` 错 / 房间不存在 / 参数格式不对 / 超限 / 两种无效响应逐字节相同);
  - 模拟器测试(`npm run test:emu`)。
- **部署**:走 `deploy-functions.yml`,依赖它的权限先修好。这件事用户正在另一个会话里处理。

## 8. 换成自有域名(T13–T15,以后)

1. **T13**:用户买域名，在 Hosting 里接到同一个站点。两个域名提供同样的内容，包括关联文件。
2. **T14**:新域名同时加进两处:
   - App 的 `InviteLinkHosts.recognized`;
   - entitlements(`applinks:<新域名>`)。
   然后发一个版本。
3. **T15**:等 T14 的版本普及后，把 Remote Config 的 `invite_link_host` 设成新域名。
   - 普及程度用 `add-launch-safety-net` 的最低版本，或者统计里的版本分布来判断。
   - 老版本按 §2 的防呆会忽略这个值，继续生成 `web.app` 链接。

`cofit-lmdyd.web.app` 永远不从清单、entitlements、托管里移除。所以任何时候分享出去的链接都一直能用(spec「旧链接一直有效」)。

## 9. 统计接入点(配合 `add-launch-analytics` T5)

事件名与参数以 `docs/analytics/events.md` 的登记为准(`add-launch-analytics` T1 在登记)。本 change 只留好调用点:

- **`invite_shared`**:
  - 建房完成页的「分享给朋友」和「复制」;
  - 房间菜单的「邀请好友」。
  - 参数要能区分这三个来源。
- **`invite_link_opened`**:在写入 `pendingInviteProvider` 这个唯一的汇合点打点。
  - 由写入方带上入口：点链接 / 起名后粘贴 / 手动加入入口粘贴。
  - 再带上格式：网页链接 / App 专用链接。
  - 为此 `pendingInviteProvider` 的值要从 `InviteLinkEntity` 扩成带来源的小结构。
- **落地页不统计**(不设 cookie、不引第三方)。所以「链接打开 → 进房」只能从 App 内这一侧算起：没装 App 的人看了落地页但没装，这部分量不到。

## 10. 兼容与迁移

| 情况 | 结果 |
|---|---|
| 新 App + 新网页链接 | 直接进 App(关联域名) |
| 新 App + 旧 `cofit://` 链接 | 照旧进 App |
| 旧 App(≤ 1.0.0 (10),没有关联域名)+ 新网页链接 | 打开落地页 →「在 App 中打开」走 `cofit://` → 旧 App 照常弹出预览 |
| 旧 App 分享的链接 | 仍是 `cofit://`,收到的人装了 App 就能开;没装的人在 iMessage 里点不了,这是老问题,随旧版本淘汰 |
| 数据 | 房间的数据结构不变,不需要迁移;`invite_info_limits` 是新的服务端集合 |
| 登录前点链接 | 现有的滞留逻辑不变(`pendingInviteProvider` + AuthGate 跳过演示) |

## 11. 安全与隐私

- `h` 仍然只是「知道链接才能加入」的礼仪门槛，不是安全边界：任何登录用户都能自加入已知 `roomId` 的房间。本 change 不改这一点(proposal 的 Out of scope)。
- **新增的暴露面**只有 §7 的接口：凭正确的 `(roomId, h)` 拿到房间名和人数。
- **隐私政策**(T12 / 用户过目)要补一句:
  - 持有邀请链接的人可以在网页上看到房间名与成员人数;
  - 四种语言版本一起改。
- **App Privacy 表**:落地页不收集任何数据，不需要改。
  - 托管的访问日志(含 URL 里的房间 ID)留在 Google 的服务端日志里，与现有 Firebase 服务同类。
- **剪贴板**只在用户点「粘贴」或长按粘贴时读。

## 12. 已知限制

- 微信内置浏览器不放行 universal link,只能提示用户改用浏览器打开(T11 记为已知限制)。
- 装完 App 不会自动进房，要靠粘贴。自动进房要第三方归因服务(proposal 的 Out of scope)。
- 上架之前「去 App Store」没有可去的页面(见 §13 的问题 1)。
- 关联文件被 Apple CDN 缓存，改了要等。

## 13. 要用户定的

1. **上架前「去 App Store」指向哪里**:App Store 页要等正式上架才有。上架前是指向 TestFlight 公开链接，还是先隐藏这个按钮?
   - 默认：用 TestFlight 公开链接，上架后改成 App Store。需要用户提供两个值:
     - App Store Connect 里这个 App 的数字 Apple ID;
     - 外部组的公开链接(如果开了)。
2. **链接预览(Open Graph)的文字只用英文**,还是中英日并列一句?默认只用英文。
3. **LINE 里自动改用系统浏览器打开**(§5):默认做，T11 真机不行就退回只显示提示。

## 14. 顺序

- **M1**:T4(要等 T1b)。
- **M2**:T5 → T6(要等 T2,且 T4 已部署满一天)→ T7。
- **M3**:T8 → T9(要等 Functions 的 CI 修好)→ T10。
- **M4**:T11。

T5、T7 不依赖用户，可以先做。
