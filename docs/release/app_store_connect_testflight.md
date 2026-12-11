# CoFit 提交 App Store Connect + 开启 TestFlight 资料包

> 整理日期:2026-11-04。基准:`main` @ a81c281,Xcode 26.6,Flutter 3.41.8(fvm)。
> 用法:按 §0 → §1 → §2 → §3 的顺序走;§4 的文案直接复制进 App Store Connect;§5 是正式送审(非 TestFlight)才需要的。

---

## 0. 代码侧改动(2026-11-04 已全部落地)

| # | 项 | 改成了 | 为什么 |
|---|---|---|---|
| 0.1 | `ITSAppUsesNonExemptEncryption` | Info.plist 加 `<false/>` | 只用 HTTPS/TLS,属豁免;不加则每个 build 上传后都要在 Connect 手动回答出口合规问卷,TestFlight 才可用 |
| 0.2 | `CFBundleDisplayName` | `Cofit` → `CoFit` | 桌面图标下的名字,和品牌/商店名一致 |
| 0.3 | `TARGETED_DEVICE_FAMILY` | `1,2` → `1`(**仅 iPhone**,三个 Runner 配置) | UI 只按手机做;留 iPad 审核会在 iPad 上测,且要交 iPad 截图。以后要支持 iPad 再改回 `1,2` 并加 `UIRequiresFullScreen` |
| 0.4 | `UISupportedInterfaceOrientations` | 只留 `Portrait`;删掉 `~ipad` 那组 | 房间场景/扇形手牌没做横屏布局 |
| 0.5 | `ios/Runner/PrivacyInfo.xcprivacy` | 新增并加入 Runner 的 Copy Bundle Resources | App 级隐私清单,**与 §5.1 的 App Privacy 表必须一致**,改一处要同步另一处 |
| 0.6 | `scripts/build_ipa.sh` | 新增,固定带 `--dart-define-from-file=.env` | 忘传 → 包里没 Ably key,房间永远「未配置」 |
| 0.7 | `pubspec.yaml` 的 `description` | 一句话产品描述 | 不影响上架,顺手改 |

已经 OK、不用动的:
- 1024 图标无 alpha、尺寸正确(2026-11-05 已换成豆豆形象,源文件 `docs/brand/app_icon.svg`)。
- Bundle id `com.passerbo.cofitapp`、Team `J95TRWHWYM`、自动签名、Sign in with Apple entitlement。
- 账号删除、举报、房主踢人、登录页法律条款链接(审核 1.2 / 5.1.1(v) 的硬要求)都已实现。
- 隐私政策 / 用户协议两条 GitHub Pages 链接本次 curl 均 200。
- Deployment target 15.0;Xcode 26.6 满足「必须用 iOS 26 SDK 构建」的要求。

---

## 1. App Store Connect「新建 App」要填的

| 字段 | 值 |
|---|---|
| 平台 | iOS |
| 名称 | **CoFit**(商店名全球唯一,被占就用 `CoFit - 虚拟健身房` / `CoFit: Workout Together`) |
| 主要语言 | 简体中文(App 全部 UI 是中文) |
| 套装 ID | `com.passerbo.cofitapp`(下拉里应该已经有;没有说明 Developer 门户没注册显式 App ID,先去 Certificates, IDs & Profiles 注册并勾 Sign in with Apple) |
| SKU | `cofit-ios-001`(内部用,任意) |
| 用户访问权限 | 完全访问 |

建完 App 后在「App 信息」里补:

| 字段 | 值 |
|---|---|
| 副标题(30 字内) | `和好友一起打卡运动` |
| 类别 | 主要:健康健美(Health & Fitness);次要:社交(Social Networking) |
| 内容版权 | `© 2026 PasserBo` |
| 年龄分级 | 走新版问卷。关键答案:用户生成内容 **是**(房间名/卡名/昵称)、无聊天/私信、无不受限网页访问、无赌博/医疗/暴力。预期落在 **13+**,和隐私政策「不面向 13 岁以下」对齐 |
| 隐私政策 URL | `https://passerbo.github.io/co-fit/docs-legal-privacy/` |
| 用户协议 | 用 Apple 标准 EULA 即可;自定义条款链接可填 `https://passerbo.github.io/co-fit/docs-legal-terms/` |

---

## 2. 打包上传

### 2.1 一次性准备

1. **Xcode → Settings → Accounts 里登录拥有 `J95TRWHWYM` 团队的 Apple ID**(TestFlight 上传用 Xcode 签名即可,不需要 App Store Connect API key)。
   ⚠️ 2026-11-05 实测:本机没登录账号、也没有该团队的 Apple Distribution 证书时,归档成功但导出 ipa 报 `exportArchive No Accounts / No signing certificate "iOS Distribution" found`。登录后 `-allowProvisioningUpdates` 会自动申请 Distribution 证书与 App Store profile,不需要手动去开发者网站建。
2. ~~`.env` 里有真实 `ABLY_API_KEY`~~ 2026-12-08 起不需要:实时连接的凭证登录后向服务端领,包里不带 Ably key(move-realtime-auth-to-server)。
3. 版本号:`pubspec.yaml` 当前 `1.0.0+3`(build 3 于 2026-11-18 上传)。**每次上传 build number 必须递增**(`+2`、`+3`…),同一 `1.0.0` 下可以传多个 build。

### 2.2 构建命令

```bash
scripts/build_ipa.sh
```

脚本等价于 `fvm flutter build ipa --release --dart-define-from-file=.env --export-options-plist=ios/ExportOptions.plist`;要覆盖版本号用 `scripts/build_ipa.sh 1.0.0 3`(build-name build-number)。导出配置在 `ios/ExportOptions.plist`(method `app-store-connect`、自动签名、上传符号)。

归档成功但导出失败(签名问题)时,修好签名后**只导出、不重编**:

```bash
scripts/export_ipa.sh
```

产物:`build/ios/ipa/*.ipa`(同时生成 `build/ios/archive/Runner.xcarchive`)。

> 第一次跑可能报「No signing certificate / provisioning profile」:用 Xcode 打开 `ios/Runner.xcworkspace` → Runner target → Signing & Capabilities 勾 Automatically manage signing、选 Team,Xcode 会自动创建 App Store 分发 profile,再重跑上面命令。
> 如果 `flutter clean` 过:先 `fvm flutter build ios --config-only`,再 `cd ios && LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 pod install`(CLAUDE.md 的既有坑)。

### 2.3 上传(三选一)

- **Transporter.app**(Mac App Store 免费):拖 `build/ios/ipa/*.ipa` → Deliver。最省事。
- Xcode Organizer:`open build/ios/archive/Runner.xcarchive` → Distribute App → App Store Connect → Upload。
- **命令行(推荐)**:`scripts/upload_testflight.sh` —— 用 App Store Connect API key 对现有归档做云签名并 `-exportArchive` 到 `destination: upload`,不依赖 Xcode 登录态(2026-11-12 实测:Xcode 已登录但 xcodebuild 仍报 `Failed to Use Accounts`,API key 路径可用)。配置 `~/.config/cofit-release/config.json` `{ "keyId", "issuerId" }`,私钥 `~/.appstoreconnect/private_keys/AuthKey_<keyId>.p8`;与 GeoGhost 共用同一团队 `J95TRWHWYM` 的发布 key(App Manager 角色)。
- 命令行(API key):`xcrun altool --upload-app -f build/ios/ipa/<name>.ipa -t ios --apiKey <KEY_ID> --apiIssuer <ISSUER>`(要先在 Connect → Users and Access → Integrations 建 API key)。

上传后 10–30 分钟处理完,Connect → TestFlight 页会出现 build;若 0.1 没加,这里会卡在「缺少出口合规信息」,点进去选「否,不使用非豁免加密」。处理完只有内部组自动拿到,**外部组要按 §3.2 再推一次**。

---

## 3. 开启 TestFlight

### 3.1 内部测试(不需要审核,传完即测)

1. TestFlight → 内部测试 → `+` 建组(如 `Core`),勾「自动分发新 build」。
2. 添加测试员:必须先在 **Users and Access** 里把对方加进团队(Developer / App Manager 角色都行),上限 100 人。
3. 对方装 TestFlight app,收邮件接受即可。

### 3.2 外部测试(第一个 build 要过 Beta App Review,通常 1 天内)

一次性:TestFlight → 外部测试 → `+` 建组(现有组 `Invited Testers`),可开「公开链接」让人扫码加入(上限 10,000);填「测试信息」(§4.1)和「Beta App 审核信息」(§4.2)。

⚠️ **外部组不会自动拿到新 build**。内部组勾了「自动分发」,上传处理完就能测;外部组每个 build 都要手动「填 What to Test → 加进组 → 提交 Beta 审核」,否则外部测试者一直停在旧 build(2026-11-29 发现:build 5–7 只到了内部组,外部组还停在 build 4)。

**每次上传后的推送流程**(脚本 `scripts/testflight_external.rb`,用与 §2.3 相同的 API key):

1. 先在 §4.1 写好这个 build 的 What to Test,代码块第一行必须是 `v<版本> (<build>)`,例如 `v1.0.0 (8)`;脚本按这一行找文案,找不到就退出。
2. 等 build 处理完(Connect 里出现,10–30 分钟),先只看状态:
   ```bash
   scripts/testflight_external.rb
   ```
   默认取 `pubspec.yaml` 的 build number;指定别的 build 用 `scripts/testflight_external.rb 8`。
3. 确认无误后推送:
   ```bash
   scripts/testflight_external.rb --submit
   ```
   脚本会:写入 What to Test(zh-Hans)→ 用 §4.2 的英文备注覆盖「Beta 审核备注」(保持与文档一致;联系人和演示账号不动)→ 把 build 加进所有外部组 → 状态为 `READY_FOR_BETA_SUBMISSION` 时提交 Beta 审核。可以重复执行,已做过的步骤会跳过。
4. 看脚本最后一行的外部状态:`IN_BETA_TESTING` = 外部测试者已能更新(同一版本号审过一次后,之后的 build 通常当场通过,build 7 即如此);`WAITING_FOR_BETA_REVIEW` = 等 Apple 审核,一般 1 天内。

中间的 build 不必逐个推,直接推最新的即可(build 5、6 就没有推给外部组)。手动做的话:Connect → TestFlight → 选 build → 填「测试内容」→ 外部组「构建版本」`+` 加入 → 提交审核。

### 3.3 测试账号准备(Beta App Review 和正式审核都要)

2026-11-19 已建好,脚本 `scripts/seed_review_account.py`(可重复执行):

- **演示账号**:邮箱密码账号 `review.cofit@example.com`,昵称 `Reviewer`(已完成起名,登录直接进主界面)。`example.com` 是保留域名,收不到信,审核也不需要收信。**密码只在 `keys/review_account.json`**(gitignored,权限 600),从那里复制到 App Store Connect。
- **测试房间**:`Review Room`,演示账号是房主,登录后直接看到这个房间;牌组由 App 首次登录时自动生成默认牌组,不需要预置。
- **数据怎么写的**:脚本走 Firebase 客户端 REST 接口,以演示账号自己的身份写 Firestore,和 App 一样受 rules 约束,不需要 service account。房间格式与 `create_room_usecase.dart` 一致,邀请链接可用(脚本会打印)。
- **账号被删了怎么办**:审核员若用演示账号试「删除账号」,数据会被清空;再跑一次脚本即可重建同一邮箱、同一密码的账号和新房间。
- 房间里别人的小人只在对方在线时出现。审核期间想让审核员看到实时状态,用另一台设备登录自己的账号,通过房间右上 ⋯ → 邀请好友加入 `Review Room` 并保持在线;做不到也没关系,登录前的演示房间已经展示了多人小人和打牌。
- Sign in with Apple 审核员会用自己的 Apple ID 试,不用准备。Google 登录按钮由 Remote Config 默认关,审核看不到,不用准备。

---

## 4. 可直接复制的文案

### 4.1 TestFlight「测试信息」

**Beta App 描述**(主语言简体中文;外部测试者和 Beta 审核都会看):
```
CoFit 是一座「虚拟健身房」:你和好友以小人形象出现在同一个房间里,实时看到谁在运动、在做什么动作。从底部手牌里上滑打出一张动作卡就开始运动,倒计时结束自动记入运动历史。

第一次打开时会先进入一个演示房间,不用登录就能看到自己的小人、几个「示例」小人,并亲手打出一张卡;之后再用 Apple 或邮箱登录,建房间、邀请好友一起练。

本轮想听到的反馈:演示房间是否让你明白这个 App 怎么玩、和好友在同一房间运动的感觉、打牌与倒计时是否顺手、遇到的任何卡顿或报错。
```

英文版(若 Test Information 加了英文本地化):
```
CoFit is a "virtual gym": you and your friends appear as avatars in a shared room and see who is working out, and what they are doing, in real time. Swipe up a card from your hand to start an exercise; when the countdown ends it is saved to your workout history.

On first launch you enter a demo room without signing in: you see your own avatar and a few sample avatars, and play a card yourself. Then sign in with Apple or email, create a room and invite friends to work out together.

Feedback we are looking for: whether the demo room explains how the app works, how it feels to work out in the same room as friends, whether playing cards and the countdown feel smooth, and any lag or errors you hit.
```

**反馈邮箱**:填你的邮箱。**营销 URL**:可空。**隐私政策 URL**:`https://passerbo.github.io/co-fit/docs-legal-privacy/`。

**What to Test**(每个 build 可改;只写一个账号就能测完的步骤,Beta 审核员只有演示账号):
```
v1.0.0 (16)
这一版相对上一版(15)的变化:
- 「我的」变成小人页:你的小人、成长阶段、外观(身体色)、习惯动作、汗滴、图鉴、运动记录。原来的设置(房间、通知、已屏蔽的用户、退出登录、删除账号)在右上角的齿轮里。
- 小人会成长:做卡攒成长点,到门槛升一个阶段;身体色房间里的人都看得到。朋友运动中是黄绿色描边、暂停是橙色描边。
- 周连胜:一周动够 3 天算一周,今日面板与运动记录里能看到;运动记录里多了运动日历。
- 房间顶部的「本周灯串」:房间里每个人完成一张卡就点亮一盏,颜色是 TA 的身体色,点亮到一段每人得汗滴;每周重新开始,上周的会变成一张明信片。
- 汗滴:做卡就有(以前做过的卡,在更新后完成第一张卡时一起补算)。
- 点正在运动的朋友的小人:加油、跟 TA 做同一张卡;点任何朋友的小人可以用汗滴送个小东西。对方不在时,会在今日面板的「你不在时」里看到。
- 牌库里每张卡下面有熟练度(新 / 顺手 / 拿手 …),卡片详情里有「我和这张卡」。
1. 打开「我的」:看到自己的小人;点「外观」换一个身体色,回到房间,小人颜色跟着变
2. 在房间里完成一张卡:顶部灯串亮一盏(你的身体色),点灯串看本周进度;今日面板里的连胜有变化
3. 回到「我的」:「汗滴」一行有数字,点开看说明;「运动记录」里有连胜与运动日历
4. 「牌库」里刚做过的卡下面出现熟练度,点开卡片看「我和这张卡」
5. 「我的」右上角齿轮 → 设置:原来的各项都在,点关闭回到小人页
有第二个账号的话:两人进同一个房间,一方做卡时另一方点 TA 的小人 → 加油 / 跟 TA 做 / 送个小东西;灯串上两人的灯各是各的颜色。
已知问题:小人的阶段外观、灯串、汗滴的名字与图案都是暂定的早期版本;汗滴目前只能用来送小东西。
```

```
v1.0.0 (15)
本次没有界面变化:测试版的使用统计改为即时上传(方便开发者核对),统计内容不变,照常使用即可。
1. 打开 App,走一遍演示房间、登录、进房间、完成一张卡,都不应有异常
2. 在房间右上「⋯ → 邀请好友」分享链接给自己,再点这个链接:App 直接打开并显示邀请
前几版的内容(牌组、多语言、屏蔽、网页邀请链接、断网约 15 秒显示「网络已断开」)照旧可测。
已知问题:形象自定义尚未开放。
```

```
v1.0.0 (14)
本次没有界面变化:新增邀请相关的使用统计(分享邀请、点开邀请链接的次数,不带任何个人信息),照常使用即可。
1. 建一个新房间,在建好后的邀请卡上点「分享给朋友」,选一个对象或取消,都不应有异常
2. 在房间右上「⋯ → 邀请好友」分享链接,发给自己(备忘录或信息),再点这个链接:App 直接打开并显示邀请
3. 把 App 从后台划掉,再点同一个链接:App 启动后同样显示邀请
前几版的内容(牌组、多语言、屏蔽、网页邀请链接、断网约 15 秒显示「网络已断开」)照旧可测。
已知问题:形象自定义尚未开放。
```

```
v1.0.0 (13)
这一版相对外部测试的上一版(7)的变化:
- 界面跟随系统语言:英文 / 日文 / 简体中文 / 繁体中文,其他语言显示英文。
- 牌组:官方牌组可以直接当手牌用,想改就「复制并编辑」成自己的。卡面换成小人摆出这张卡的动作,牌库可以按场景筛选。
- 屏蔽用户:屏蔽后对方的小人、昵称、运动状态都不再显示;「我的 → 已屏蔽的用户」可以解除。
- 邀请链接改为网页链接(https://cofit-lmdyd.web.app/r/…):装了 App 时点链接直接打开 App 并显示邀请,没装时打开网页。旧的 cofit:// 链接仍然可用。新账号起名后如果还没有房间,会问一次「有邀请链接吗?」;「我的房间 → 粘贴或输入加入」也能直接粘贴邀请链接。
- 实时连接改为登录后向服务器领取凭证;断网约 15 秒就显示「网络已断开」,恢复后自动重连。
- 闪退时崩溃信息会自动发给开发者,重新打开即可。
1. 新账号登录并起名后,手牌是官方牌组;房间左下角点牌组名 →「查看全部牌组 →」换一副别的官方牌组,手牌立即换掉
2. 「牌库 → 牌组」点一副官方牌组 →「复制并编辑」:点下面的卡加进来、点上面的卡拿掉、长按拖动排序,点「完成」后出现在「我的牌组」里
3. 进房间出一张卡:倒计时正常,房间顶部没有一直显示「正在连接」;切到后台一两分钟再回来,仍然正常
4. 在房间里分享邀请链接,发给自己(备忘录或信息),再点这个链接:App 直接打开并显示邀请
5. 「我的房间 → 粘贴或输入加入」粘贴这个链接:进入邀请预览
6. 在房间里打开飞行模式:约 15 秒内顶部变成「网络已断开,恢复后自动重连」;关掉飞行模式,几秒内恢复正常
7. 把系统语言切到英文 / 日文 / 繁体中文:界面文字跟着换;留意有没有被截断或溢出
有第二个账号的话:A 把邀请链接发给 B,B 点开加入;两人互相看到小人和运动状态,一方出卡另一方立即看到。也可以试屏蔽:右上「⋯ → 房间成员」点对方 →「屏蔽」。
已知问题:形象自定义尚未开放。
```

### 4.2 Beta App 审核信息 / App 审核信息(英文,审核员看)

| 字段 | 值 |
|---|---|
| 联系人 | 你的姓名 / 电话 / 邮箱 |
| 需要登录 | **是** |
| 演示账号 | `review.cofit@example.com` / 密码见 `keys/review_account.json`(§3.3) |
| 备注 | 见下 |

> ⚠️ 备注用**英文界面的标签**(审核员的设备多半是英文,App 跟随系统语言),改界面文案时同步这里。**不能超过 4000 字符**(App Store Connect 的上限;2026-12-09 从 5082 压到现在的长度)。第 6 步移出成员的路径、第 7 步(屏蔽)、英文标签只对 1.0.0 (8) 起的 build 成立;「Me」里的齿轮 → Settings 这条路径只对 1.0.0 (16) 起成立。`scripts/testflight_external.rb` 会用这段备注覆盖 Beta 审核备注——给更早的 build 再跑脚本之前,先把这些改回去。

```
CoFit is a social fitness app: friends appear as avatars in a shared "virtual gym" room and see each other's live workout status. Users start a short workout by playing an exercise card from their hand. The UI follows the device language (English, Japanese, Simplified and Traditional Chinese; other languages fall back to English). Labels below are the English UI.

How to test:
1. On first launch a demo room opens before sign-in (no account or network needed). Tap the cards at the bottom and swipe the center card up to start a 10-second demo workout. Tap "Skip" or "Sign in and invite friends" to continue. The demo is shown once per install.
2. On the sign-in screen tap "Sign in with email" and use the demo account above, or use Sign in with Apple.
3. The demo account owns a room named "Review Room". Members who are not online appear as dimmed avatars marked "Offline"; live workout status is shown only for online members. To see live status, sign in on a second device with Sign in with Apple and join via ⋯ (top right) → "Invite friends".
4. Tab "Me" shows your avatar; the gear icon (top right) opens Settings, which holds everything referred to below as Settings. Rooms: Settings → "Create a room" (choose "Public", then "Create and enter"), or "Find public rooms" → tap a room → "Join and enter".
5. In a room, the lower half is the Today panel with your own avatar on its top edge. Tap your avatar, or drag the panel handle down, to collapse it and show your hand of cards; tap your avatar again to reopen it. Tap the cards and swipe one up to start a workout; a countdown runs and the workout is logged under tab "Me" → "Workout log".
6. ⋯ menu (top right): invite, members, mute notifications for this room, report a room or member, and disband (owner). Owners remove a member via "Manage members" → tap the member → "Remove from room".
7. Blocking (any member): ⋯ → "Members" (owners: "Manage members") → tap another member → "Block" → confirm. For the blocker, that user's avatar, nickname and workout status disappear from every room, member counts exclude them, public rooms they own are hidden from "Find public rooms", and neither side gets notifications about the other. The blocked user is not notified. "Also report" sends a report in the same step. Unblock in Settings → "Blocked users". Reports are reviewed within 24 hours; blocks are recorded and reviewed with them. Blocking needs a second account; the demo-room avatars are samples, not users.
8. Push notifications: after joining or creating a room, an in-app sheet ("Get notified when friends start a workout?") explains the purpose first; the system dialog appears only after "Turn on notifications". When a friend in the same room starts a workout, the others get one notification (at most one per person every 3 hours). Turn it off in Settings → "Notifications", or mute a single room from its ⋯ menu.
9. Account deletion: Settings → "Delete account" removes all user data and revokes the Apple credential. Please test it with a Sign in with Apple account so the demo account stays available for other reviewers. An email account that signed in more than a few minutes ago is asked to sign in again first (a Firebase security requirement).

Notes:
- No HealthKit, location, camera, photos or ads. Push notifications are used only for step 8 (no marketing).
- Demo-room avatars are labelled "Sample"; they are not real users and nothing in the demo is uploaded.
- Google Sign-In exists in code but is disabled by a remote flag; only Sign in with Apple and email are shown.
- Invite links are web links (https://cofit-lmdyd.web.app/r/<room id>). With the app installed they open it directly (Universal Links) and show the invitation; otherwise they open a web page. Older cofit:// links still work.
```

---

## 5. 正式提交 App Store 才需要的(TestFlight 不需要)

### 5.1 App Privacy(数据收集声明)

先回答「是否收集数据」→ **是**。逐项:

| Apple 数据类型 | 收集? | 关联到用户身份 | 用于追踪 | 用途 | 来源 |
|---|---|---|---|---|---|
| 联系信息 → 电子邮件地址 | 是 | 是 | 否 | App 功能 | Firebase Auth(邮箱登录 / Apple 中继邮箱) |
| 标识符 → 用户 ID | 是 | 是 | 否 | App 功能 | Firebase uid + **昵称**(Apple 定义里 screen name / handle 属 User ID,不是 Name),Ably presence 带 userId |
| 健康与健身 → 健身 | 是 | 是 | 否 | App 功能 | `users/{uid}/sessions` 运动记录 |
| 用户内容 → 其他用户内容 | 是 | 是 | 否 | App 功能 | 房间名/描述、自建卡、牌组、举报内容、屏蔽名单(add-block-user,2026-12-05;不新增类别) |
| 使用数据 → 产品交互 | 是 | **否** | 否 | 分析 | Google Analytics for Firebase(通知询问 / 推送点开 / 出牌等事件,不上报用户 id;change add-usage-analytics,2026-11-26) |
| 标识符 → 设备 ID | 是 | **否** | 否 | 分析 | Firebase Analytics 的应用实例 ID(不收集 IDFA,IDFV 采集已关) |
| 诊断 → 崩溃数据 | 是 | **否** | 否 | App 功能 | Firebase Crashlytics:崩溃时的调用栈与应用状态(不设置用户标识;debug 构建不上报;change add-launch-safety-net,2026-12-07) |
| 诊断 → 其他诊断数据 | 是 | **否** | 否 | App 功能 | Firebase Crashlytics:设备型号、系统版本等排查用的设备信息,以及出错前的使用统计事件(与 Analytics 同一批事件) |
| 位置 / 联系人 / 照片 / 广告数据 / 诊断 → 性能数据 | 否 | — | — | — | 无广告 SDK、无 Performance Monitoring |
| 联系信息 → 姓名 | **否** | — | — | — | Apple 登录虽请求 `fullName` scope,但返回的姓名未读取、未上传;昵称归 User ID。⚠️ 若将来打开 Google 登录,Firebase Auth 会自动存 Google 账号的真实姓名到 `displayName`,届时要改为「是」 |

- 「是否用于追踪」全部 **否**,所以不会触发 ATT。
- Firebase Remote Config 取参时带 OS 版本/国家/语言做定向,Firebase 文档未归入任何需申报类型,且不关联用户,按 Apple「仅用于功能、不存储、不关联」豁免处理,不申报。
- 推送:推送令牌、通知设置、设备时差只用于发通知(App 功能),Apple 的数据类型里没有对应项;推送内容(房间名、昵称)已在「其他用户内容 / 用户 ID」里。
- 这张表和 §0.6 的 `PrivacyInfo.xcprivacy` 必须保持一致;隐私政策 §1 已逐条对应。

### 5.2 截图

- 必交:**6.9 英寸 iPhone**(iPhone 17 Pro Max / 16 Pro Max 模拟器,1320×2868),3–10 张。6.5 英寸可由 6.9 自动缩放。
- 已改为仅 iPhone,不需要 iPad 截图。
- 建议 5 张:房间场景(多个小人在线)/ 扇形手牌聚焦 / 打卡倒计时 HUD / 牌库 / 运动历史。多个小人在线的画面可以直接用登录前的演示房间截。
- 命令:booted 模拟器 `xcrun simctl io booted screenshot room.png`;iPhone 17 Pro 模拟器出的是 6.3 英寸尺寸,**需要换 Pro Max 模拟器**。

### 5.3 商店文案

**宣传文本(170 字,可随时改)**:
```
一个人练不动?把好友拉进同一个虚拟健身房,看见彼此在动,打一张卡就开始。
```

**描述**:
```
CoFit 是一座「虚拟健身房」。

你和好友以小人形象出现在同一个房间里,谁在运动、在做什么动作,实时可见。不用约时间、不用开摄像头,打开 App 就能感受到「有人陪着练」。

· 房间:新建或通过邀请链接加入,左右滑动切换多个房间
· 动作卡:从手牌里打出一张卡(深蹲、平板支撑、开合跳……)即开始计时,结束自动记录
· 牌库:官方动作卡 + 自建卡,自由组成牌组
· 运动历史:每次打卡都有记录与统计
· 实时状态:运动中 / 暂停 / 挂机,房间里一眼看清

支持 Apple 登录与邮箱登录,可随时在「我的」里删除账号。
```

**关键词(100 字符,逗号分隔)**:
```
健身,打卡,运动,好友,一起运动,虚拟健身房,自律,训练,计时,workout,fitness,social
```

**技术支持 URL**:`https://github.com/PasserBo/co-fit/issues`
**营销 URL**:可空。

### 5.4 审核易踩点自查

- [ ] 1.2 UGC:举报 ✅、移出成员 ✅、隐私政策里有联系方式 ✅;**屏蔽用户**:从包含 `add-block-user` 的 build(1.0.0 (8))起有,路径见 §4.2 备注第 6a 步;更早的 build 仍靠退出房间 / 房主移出。提交前确认:举报 24 小时内有人看(`node scripts/list_safety_records.js`);条款里有零容忍与屏蔽的说明;登录页「登录即表示同意」的被动写法是否要改成明确的同意动作(有被拒先例,未定)。
- [ ] 2.1 无占位 UI:「形象定制即将上线」已移除;再全局 grep 一遍「即将上线 / coming soon / TODO」文案。
- [ ] 4.8 第三方登录:有 Google 登录就必须有 Sign in with Apple ✅。
- [ ] 5.1.1(v) 账号删除 ✅(App 内可直接删,不是只给链接)。
- [ ] 断网:房间页有连接状态提示条 ✅。
- [ ] 首次启动不弹任何权限(本 App 没有权限申请)✅。
