# Tasks: add-launch-safety-net

## Now
2026-12-05:提案已确认,M1、M2 都进首发,未开始。两个里程碑互不依赖,可以并行。
新写的界面文案直接进文案表(等 `add-i18n` 的 T1 落地;如果它还没落地,先做 T1–T2 的纯规则部分)。

## M1 · 更新提示与公告
- [ ] T1 写 delta(`app-update-and-notice`);用户确认 — owner: agent · verify: `spec_tool.py check` 通过 + 用户说可以
- [ ] T2 规则纯函数:当前版本号 + 远程的最低 / 建议版本 → 不限制 / 建议更新 / 必须更新;远程值缺失或格式不对 = 不限制 — owner: agent · verify: 单测(各档、缺失、乱填、比较 build 号而不是字符串)
- [ ] T3 远程参数:`min_supported_build`、`recommended_build`(数字)、`app_notice`(JSON 字符串:id、各语言正文、可选链接);加进 `FeatureFlags`,默认 = 不限制、无公告 — owner: agent · after: T2 · verify: 单测(默认值、解析失败回退)
- [ ] T4 必须更新页(挡在所有页面之前,含登录前的演示房间)+ 建议更新提示(每个版本一次)+ 「去更新」打开 App Store 页面 — owner: agent · after: T3 · verify: widget test(三种状态);界面先走 `ui-implementation` skill,确认类弹层用 `showCoFitConfirmSheet`
- [ ] T5 公告条:房间页顶部,可关闭,同一条公告关掉后不再出现 — owner: agent · after: T3 · verify: widget test(显示、关闭后不再显示、换了 id 重新显示)
- [ ] T6 模拟器演练:本地把最低版本设成比当前高 → 看到必须更新页;设回去 → 正常进入 — owner: agent · after: T4 · verify: 截图
- [ ] T7 (上线前做一次)Firebase console → Remote Config 新建上面三个参数并发布默认值;在 TestFlight 包上把 `min_supported_build` 调高再调回,确认提示出现又消失 — owner: me · after: T6,包含本 change 的 TestFlight 包 · verify: 用户确认

## M2 · 崩溃上报
- [ ] T8 接入崩溃上报:未捕获的错误与原生崩溃都上报;不设置用户标识;debug 构建不上报 — owner: agent · verify: `fvm flutter analyze`;iOS 构建通过(注意 iOS 插件走 SPM,符号文件上传要配进 `scripts/build_ipa.sh`)
- [ ] T9 隐私三处同步:隐私政策(各语言版本)、`ios/Runner/PrivacyInfo.xcprivacy`、`docs/release/app_store_connect_testflight.md` §5.1 的隐私表说明(新增「诊断 → 崩溃数据」,不关联身份、不追踪、用途:App 功能)— owner: agent · after: T8 · verify: 用户确认隐私政策文字
- [ ] T10 App Store Connect → App 隐私:按 T9 的说明新增一项 — owner: me · after: T9 · verify: 用户确认
- [ ] T11 TestFlight 包上触发一次测试崩溃(debug 菜单或临时开关,验证后移除),Firebase console → Crashlytics 里看到带代码行的堆栈 — owner: me · after: T8 · verify: 截图或口头确认

## M3 · 收尾
- [ ] T12 文档:`CLAUDE.md`(新参数、崩溃上报、隐私三处)、`docs/release/launch_plan.md` 上线日清单 — owner: agent · after: T7 · verify: 用户过目
