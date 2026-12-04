# Tasks: add-i18n

## Now
2026-12-05(第二次更新):第一批界面文案已抽完(T4、T5):auth、profile、welcome_tour、action、home_sheet、daily_goal、workout_memo、notification、core、main。四个文案表各约 260 个键(不含屏蔽用户那个 change 自己加的分区)。`fvm flutter analyze` 无告警,全量 552 个测试通过(同一工作区里 `add-block-user` 也在改代码,这个数字包含它的测试)。已提交到本地 main,未推送。
**还剩的中文字面量**(都有原因):room 155 行与 invite 8 行(T6,等 `add-invite-landing`、`add-launch-analytics` 合并);ai_coach 25 行(不抽);兼容旧数据的关键词匹配 6 行(`ActionType.fromRaw`、`AvatarTempo.fromIntensityLabel`);写进数据的存储值 4 行(强度三档、次数的单位「个」);运动 memo 感受档位的内置默认值 3 行(T13)。
**等用户**:① 过目行为规格(T2);② 定用语表(design.md §7,现在是暂定的);③ 找人校对日文与繁中(T22、T16);④ 下面「要用户定的」。
**在模拟器上看过的**(iPhone 16e,debug 构建,2026-12-05):登录页的日文和英文——标语、Apple 登录、邮箱登录、条款那一行都按语言显示;日文的条款那行在「同意したこ / とになります」处折行,不好看但没截断。登录后的页面和演示房间没有在模拟器上看过(模拟器上没有登录的账号,演示房间已经看过一次不再出现)。
**没验证的**:英文、日文下较长的文字是否溢出或截断(类型 chip 的 Flexibility、牌组详情摘要、登录页底部两个并排的文字按钮、「我的」页三格统计),只有 widget test,没有逐页在模拟器上看过。
**要用户定的**(抽取时冒出来的):
- 简体中文的原文用的是半角标点(`,` `:` `?`);日文、繁中的译文我统一成了全角。简中要不要也改成全角?(改的话现有测试里断言的原文要一起改)
- 「N min」:简中、繁中、英文都写 `10 min`(沿用现在的设计),日文写 `10分`。
- 官方卡的强度(轻松 / 中等 / 挑战)现在会按语言显示,但卡名在 T9 之前仍是中文——英文界面下会出现「英文强度 + 中文卡名」,T9 做完才一致。
- 登录失败时优先显示的是 Firebase 给的英文原文;牌库加载失败会把开发者报错原样显示出来。这两处留给 T7。
- 演示房间里运动中的小标题「当前动作」还是中文(它在 room 目录里,T6 一起抽)。
下一步(agent):T9(官方卡多语言)、T11–T13、T15 都可以开始;T6 等前置。
⚠️ `lib/features/room/`、`lib/features/invite/` 要等 `add-invite-landing` 与 `add-launch-analytics` 合进 main 之后再抽;`add-block-user` 也在改 room,注意先后。
⚠️ 四个文案表文件按 feature 分区,加键只加在自己的分区里(design.md §5)。

## M1 · 框架
- [x] T1 引入官方多语言方案(`flutter_localizations` + `intl`,ARB 文案表,模板语言用英文),App 入口接上语言列表与回退规则;写一页约定(键名规则、占位符、复数、谁能加键)到 design.md — owner: agent · verify: `fvm flutter analyze` 无新增告警;单测(系统语言 en / ja / zh-Hans / zh-Hant / ko 分别落到 英 / 日 / 简 / 繁 / 英;zh-HK、zh-TW 落到繁);`CLAUDE.md` 加一条「界面文案一律进文案表」 · done 2026-12-05
  - evidence: `l10n.yaml`、`lib/l10n/app_{en,ja,zh,zh_Hant}.arb`、`lib/core/l10n/{app_locale,l10n}.dart`、`lib/main.dart`;`test/core/l10n/app_locale_test.dart`(8 个用例:四种语言、简繁按脚本与地区、不支持的语言、偏好顺序、语言键)、`arb_consistency_test.dart`(键与占位符四语一致)、`l10n_context_test.dart`(界面随语言变、繁中、无代理时不崩);`fvm flutter analyze` No issues;约定在 design.md;`CLAUDE.md` 已加「界面文案」一节
- [ ] T2 写 delta(`localization` 能力);用户确认 — owner: agent · verify: `spec_tool.py check` 通过 + 用户说可以
  - 2026-12-05: delta 已写([specs/localization/spec.md](specs/localization/spec.md),11 条要求),`spec_tool.py check-delta` 通过;**等用户过目**。其中一条和原任务写法不同,请留意:接收者是旧版本(没有语言信息)时,通知用简体中文而不是英文——旧版本一定是只有中文的版本
- [x] T3 `Info.plist` 声明支持的语言(系统设置里出现 CoFit 的语言选项),应用显示名保持 CoFit — owner: agent · after: T1 · verify: 模拟器系统设置里能给 CoFit 单独选语言(截图) · done 2026-12-05
  - evidence: `ios/Runner/Info.plist` 的 `CFBundleLocalizations` = en / ja / zh-Hans / zh-Hant(构建产物里的 Info.plist 同样四项);模拟器 iPhone 16e(iOS 18.4)debug 构建,系统设置 → アプリ → CoFit 出现「優先する言語 → 言語:日本語」一行(2026-12-05 截图核对,未存进仓库)

## M2 · 界面文案(英文 + 简中)
- [x] T4 第一批:auth、profile、welcome_tour、notification、daily_goal、workout_memo、home_sheet、avatar、core、main — owner: agent · after: T1 · verify: 全量 `fvm flutter test` 通过;脚本统计这些目录里的中文字面量为 0 · done 2026-12-05
  - evidence: 这些目录扫描剩余的中文字面量只有 design.md §5b 列的例外(avatar 2 行兼容逻辑、workout_memo 3 行配置默认值留给 T13);全量测试通过。新增测试:`test/features/daily_goal/presentation/daily_goal_texts_test.dart`(四语、单复数)、`test/features/auth/presentation/widget/legal_consent_footer_test.dart`(四语各两个链接)、`test/features/welcome_tour/presentation/welcome_tour_view_l10n_test.dart`(英文 / 日文下演示房间没有中文,豁免 room 里的「当前动作」一处)。domain 里的显示文字改成了键:今日进度的单位(`DailyProgressUnits`)、演示房间的卡与示例成员、启动阶段的说明
- [x] T5 第二批:action(牌库、自建卡、牌组、运动历史)— owner: agent · after: T1 · verify: 同上;与 T4 改的文件不重叠,可并行 · done 2026-12-05
  - evidence: `lib/features/action/` 扫描剩 8 行,都是例外(4 行兼容关键词、4 行存储值);`test/features/action/presentation/card_prescription_text_test.dart`(四语:次数 15、重量 5 kg、距离 200 m、类型名、单复数、未知种类);`workout_history_body_test.dart` 加了英 / 日 / 繁的断言。API 变化:类型名 `ActionType.labelOf(l10n)`;量与强度的显示文字搬到 `presentation/card_prescription_text.dart`;默认牌组名由调用方按当时系统语言传入(`SeedDefaultDecksUsecase(repo, deckNames:)`);存进数据库的值与形状没变
- [ ] T6 第三批:room、invite — owner: agent · after: T1,且 `add-invite-landing` 的 M2 与 `add-launch-analytics` 已合进 main · verify: 同上
- [ ] T7 错误提示:登录 / 网络 / 服务端拒绝等从异常转成的提示文字,统一走文案表,不直接显示英文或中文的原始报错 — owner: agent · after: T4–T6 · verify: 单测(各类异常 → 文案键)
- [ ] T8 日期、时长、数字的显示按语言(运动历史的日期分组、倒计时旁的说法、「N 名成员」的单复数)— owner: agent · after: T4–T6 · verify: 单测 + 英文截图

## M3 · 不在界面里的文案
- [ ] T9 官方卡多语言:`firestore/card_templates.json` 的名字、强度标签、量的单位改为按语言取值,schema 与种子脚本同步;App 读卡时按当前语言取,取不到退回英文;旧版 App 仍能读到名字 — owner: agent · after: T1 · verify: schema 校验通过;单测(三种语言、缺译回退、旧形状仍可读);`deploy-card-templates.yml` success
- [ ] T10 32 张官方卡的英文、日文名与标签初稿 — owner: agent · after: T9 · verify: 用户过目(健身动作有通用叫法,日文照日本健身 App 常用的片假名 / 汉字写法,如 スクワット、腕立て伏せ)
- [ ] T11 设备登记带上语言;`firestore.rules` 放行这个新键 — owner: agent · after: T1 · verify: 单测 + 模拟器规则测试;**规则 diff 贴给用户确认后才推送**(与 `add-block-user` 的规则改动合成一次)
- [ ] T12 推送正文按接收者语言选:服务端内置四语默认值,远程配置可覆盖;设备没有语言信息时(旧版 App)用简体中文;有语言信息但不在四种之内时用英文 — owner: agent · after: T11,且 Functions 的 CI 部署已修好 · verify: `cd functions && npm test`(四种语言、旧设备无语言信息 → 简中、未知语言 → 英文)
- [ ] T13 远程配置里的文案(`workout_memo_config`、`daily_goal_config`、`home_sheet_layout` 的内置默认值与远程值)支持按语言取 — owner: agent · after: T1 · verify: 单测(配置里只有一种语言时不出错)
- [ ] T14 演示房间的示例昵称、房间名按语言 — owner: agent · after: T4 · verify: 英文截图
- [ ] T15 隐私政策与用户协议英文版、日文版;App 内按语言打开对应地址 — owner: agent(初稿)→ me(过目)· verify: 四个新地址可访问;`legal_links.dart` 单测

## M4 · 日文
- [ ] T21 日文文案表初稿:界面、错误提示、演示房间的示例昵称与房间名;先定一页用语表(小人的称呼、房间 / 卡 / 牌组 / 出牌怎么说、语气)再铺开 — owner: agent · after: T4–T6 的英文已合并 · verify: 用语表用户过目;脚本检查日文文案表与英文的键一一对应、没有残留的英文或中文
- [ ] T22 日文校对:对着模拟器截图过一遍,不是只看文案表(日文长度和换行问题只有在界面上才看得出)— owner: me 或日语母语者 · after: T21, T18 的日文截图 · verify: 校对人确认;要改的地方列给 agent

## M5 · 繁体中文(取舍线上可后做)
- [ ] T16 由简中生成繁中文案表与卡名,按台湾用语校对一遍(如「登录 / 登入」「信息 / 訊息」)— owner: agent(初稿)→ me 或母语者(校对)· after: T4–T6, T9 · verify: 校对人确认
- [ ] T17 法律文档是否出繁中版 — owner: me · verify: 决定后告诉 agent(默认:繁中界面打开英文版)

## M6 · 验收
- [ ] T18 模拟器四种语言各走一遍主流程并截图:演示房间 → 登录 → 起名 → 建房 → 出一张卡 → 历史;iPhone SE 上看英文、日文有没有溢出或截断 — owner: agent · after: M2, M3, T21 · verify: 截图附在本任务下
- [ ] T19 真机:两台设备分别设成英文和日文,互相触发一次推送,确认推送正文是接收者的语言 — owner: me · after: T12, T18 · verify: 用户确认
- [ ] T20 文档:`CLAUDE.md`、`docs/project_overview.md`、`docs/default_card_templates.md`(字段说明与「建议不加」那段)— owner: agent · after: T18 · verify: 用户过目
