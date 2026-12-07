# Tasks: add-launch-safety-net

## Now
2026-12-07(实现):T2–T6、T8 完成(代码在 `lib/features/app_update/`、`lib/core/crash/`;app_update 57 个测试、全量 840 个测试通过;iOS release 构建通过;模拟器演练截图过);T9 隐私政策文字用户已确认。之后:用户做 T7(console 建参数 + TestFlight 演练)、T10(ASC 隐私表加两项)、T11(测试崩溃);T12 文档在 T7 之后。代码已推送 main,**2026-12-07 打进 1.0.0 (11) 上传 TestFlight**(dSYM 已上传),T7 / T11 可以用这个包做。
2026-12-07:T1 的 delta 已写([specs/app-update-and-notice/spec.md](specs/app-update-and-notice/spec.md),5 条要求),`check-delta` 通过,**用户同日确认**;agent 接着做 T2–T6、T8。三条 agent 默认见 proposal Decisions 2026-12-07(回到前台也检查、运动中不打断、登录前不提示 / 不显示公告、公告缺语言退回英文)。
2026-12-05:提案已确认,M1、M2 都进首发。两个里程碑互不依赖,可以并行。
新写的界面文案直接进文案表(等 `add-i18n` 的 T1 落地;如果它还没落地,先做 T1–T2 的纯规则部分)。

## M1 · 更新提示与公告
- [x] T1 写 delta(`app-update-and-notice`);用户确认 — owner: agent · verify: `spec_tool.py check` 通过 + 用户说可以 · done 2026-12-07(用户按默认确认)
  - 2026-12-07: delta 已写,5 条要求:版本过旧时必须更新 / 运动进行中不被更新页打断 / 有新版本时建议更新 / 房间页的公告 / 拿不到设置时什么都不挡;`check-delta` exit 0。崩溃上报(M2)没有用户可见行为,不进 delta。**等用户过目**
- [x] T2 规则纯函数:当前版本号 + 远程的最低 / 建议版本 → 不限制 / 建议更新 / 必须更新;远程值缺失或格式不对 = 不限制 — owner: agent · verify: 单测(各档、缺失、乱填、比较 build 号而不是字符串) · done 2026-12-07
  - `lib/features/app_update/domain/app_update_status.dart`(`resolveAppUpdateStatus`、`shouldPromptRecommendedUpdate`);`test/features/app_update/domain/app_update_status_test.dart` 14 例通过(含 9 < 10、乱填、读不到本机构建号 = 不限制、建议版本调高 / 调低)
- [x] T3 远程参数:`min_supported_build`、`recommended_build`(数字)、`app_notice`(JSON 字符串:id、各语言正文、可选链接);加进 `FeatureFlags`,默认 = 不限制、无公告 — owner: agent · after: T2 · verify: 单测(默认值、解析失败回退) · done 2026-12-07
  - 三个参数在 App 里都按字符串读(console 里建成数字或字符串都行);`FeatureFlags` 加了值相等(回前台重拉时内容没变不触发下游重建)。`feature_flags_test.dart`、`app_notice_test.dart`(空串 / 非 JSON / 无 id / 无正文 / 非 https 链接 / 语言回退)、`app_update_providers_test.dart` 通过
- [x] T4 必须更新页(挡在所有页面之前,含登录前的演示房间)+ 建议更新提示(每个版本一次)+ 「去更新」打开 App Store 页面 — owner: agent · after: T3 · verify: widget test(三种状态);界面先走 `ui-implementation` skill,确认类弹层用 `showCoFitConfirmSheet` · done 2026-12-07
  - `AppUpdateGate` 放在 `MaterialApp.builder`(换掉整个 Navigator);`RecommendedUpdatePrompter` 包在登录后的 `AppShell` 外(房间 tab、上面没压别的页、没在运动时才弹,弹出即记下)。「去更新」→ `https://apps.apple.com/app/id6830678977`,打不开给提示。文案 9 个键进四语文案表(`@_APP_UPDATE` 分区)。`app_update_gate_test.dart`(过旧 / 够新 / 填错 / 运动中不挡、结束后挡 / 回前台重拉后挡 / 英日文案)、`recommended_update_prompter_test.dart`(提示一次 / 提示过不再 / 调高再提示 / 过旧不提示 / 运动中延后 / 不在房间 tab 延后)通过
- [x] T5 公告条:房间页顶部,可关闭,同一条公告关掉后不再出现 — owner: agent · after: T3 · verify: widget test(显示、关闭后不再显示、换了 id 重新显示) · done 2026-12-07
  - 房间页顶栏下方一列:连接状态提示 → 公告 → 自己运动中的 HUD(原来 HUD 按固定高度让位,现在随上面有几条自动排);空状态在左上导航下方。`app_notice_bar_test.dart`(按语言 / 退回英文 / 都没有不显示 / 关掉记本机 / 关过的不出现、新 id 出现 / 无链接不显示「查看详情」/ 320 宽 + 1.3 倍字不溢出)通过
- [x] T6 模拟器演练:本地把最低版本设成比当前高 → 看到必须更新页;设回去 → 正常进入 — owner: agent · after: T4 · verify: 截图 · done 2026-12-07
  - iPhone 16e 模拟器(日文):临时把默认最低版本改成 999 → 冷启动直接是「CoFit をアップデートしてください」页(登录页之前);点「アップデート」打开 apps.apple.com(模拟器没有 App Store,真机会打开 App Store),切回 CoFit 仍是这一页。改回后正常进入登录页,登录前没有建议更新提示、没有公告。临时改动已还原。登录后的提示与公告没在模拟器上看(要用正式环境的账号登录),由 widget test 覆盖,真机在 T7 看
- [ ] T7 (上线前做一次)Firebase console → Remote Config 新建上面三个参数并发布默认值;在 TestFlight 包上把 `min_supported_build` 调高再调回,确认提示出现又消失 — owner: me · after: T6,包含本 change 的 TestFlight 包 · verify: 用户确认
  - 怎么做:console → Remote Config → 添加参数 `min_supported_build`、`recommended_build`、`app_notice`,类型都选「字符串」,默认值留空 → 发布。演练时把 `min_supported_build` 改成比手机上的构建号大(例如当前是 11 就填 12)→ 发布。
  - ⚠️ TestFlight 包是 release 构建,Remote Config **最多缓存 1 小时**:改完参数想马上看到,删掉 App 重装(或等 1 小时后从后台切回来)。
  - ⚠️ 上架前「去更新」打开的 App Store 页面还不存在(显示找不到),这是预期的。
  - 公告的写法(一行 JSON):`{"id":"2026-12-20-sync","text":{"en":"…","ja":"…","zh-Hans":"…","zh-Hant":"…"},"url":"https://…"}`;`id` 每条新公告都换一个,`url` 可省略、只认 https;撤下公告 = 把参数改回空。

## M2 · 崩溃上报
- [x] T8 接入崩溃上报:未捕获的错误与原生崩溃都上报;不设置用户标识;debug 构建不上报 — owner: agent · verify: `fvm flutter analyze`;iOS 构建通过(注意 iOS 插件走 SPM,符号文件上传要配进 `scripts/build_ipa.sh`) · done 2026-12-07
  - `firebase_crashlytics` 5.4.1(SPM);`lib/core/crash/crash_reporting.dart` 在 Firebase 初始化后调用:框架错误 `recordFlutterFatalError`、异步错误 `recordError(fatal: true)`,debug 构建关掉收集。`scripts/build_ipa.sh`:归档后用 Xcode 为本仓库解析的 firebase-ios-sdk 里的 `upload-symbols` 上传 `Runner.xcarchive/dSYMs`(找不到 / 失败只警告;导出失败时也先传完符号再按 flutter 的结果退出)。`fvm flutter analyze` 无问题;`fvm flutter build ios --release --no-codesign` 成功(第一次和全量测试同时跑时失败过一次,单独重跑通过)
- [x] T9 隐私三处同步:隐私政策(各语言版本)、`ios/Runner/PrivacyInfo.xcprivacy`、`docs/release/app_store_connect_testflight.md` §5.1 的隐私表说明(新增「诊断 → 崩溃数据」,不关联身份、不追踪、用途:App 功能)— owner: agent · after: T8 · verify: 用户确认隐私政策文字 · done 2026-12-07(用户确认文字)
  - 2026-12-07:三语隐私政策 §1.2 新增「崩溃报告」一条、§4 的 Firebase 列表加 Crashlytics、生效日期改为 2026-12-07;PrivacyInfo 与 §5.1 表新增两项「诊断 → 崩溃数据」「诊断 → 其他诊断数据」(不关联身份、不追踪、App 功能)——Crashlytics SDK 自带的隐私清单声明的就是这两项,所以比原计划多一项。
- [ ] T10 App Store Connect → App 隐私:按 T9 的说明新增一项 — owner: me · after: T9 · verify: 用户确认
- [ ] T11 TestFlight 包上触发一次测试崩溃(debug 菜单或临时开关,验证后移除),Firebase console → Crashlytics 里看到带代码行的堆栈 — owner: me · after: T8 · verify: 截图或口头确认

## M3 · 收尾
- [ ] T12 文档:`CLAUDE.md`(新参数、崩溃上报、隐私三处)、`docs/release/launch_plan.md` 上线日清单 — owner: agent · after: T7 · verify: 用户过目
