# Tasks: add-i18n

## Now
2026-12-09:**用户走过英文界面主流程,没问题**(上线计划 12/13 检查点的「L2 英文主流程」这一项满足)。T18 其余三种语言与截图、T8 / T14 / T20 仍待做。
2026-12-06(第四次更新):**界面文案抽完了**。room / invite(T6)、错误提示(T7)、法律文档英文 / 日文版(T15)都已完成(2026-12-06 推送 main `fc4310b`,见各任务 evidence)。`fvm flutter analyze` 无告警,全量 653 个测试通过。`lib/` 里剩下的中文字面量只有 design.md §5b 列的例外(兼容旧数据的关键词 6 行、存储值 4 行、运动 memo 内置档位 3 行)和不抽的 ai_coach。
用户决定:**本地化完成之前不推外部测试组**(1.0.0 (8) 只在内部组)。下一步是 T18 模拟器四语走查,之后打新包再推外部。
**等用户**:
1. 过目 32 张卡的译名(T10)和行为规格(T2)。
2. 定用语表(design.md §7,现在是暂定的);找人校对日文与繁中(T22、T16)。
3. 简中标点是否改全角、「N min」的写法(还没回答)。
4. 法律文档译本(T15):英文 / 日文是 agent 译的,文首写了「以中文原文为准」——这句是否保留、要不要找人看一遍。
**没验证的**:四种语言下的登录后页面都没在模拟器或真机上看过(T18);真机按语言收推送(T19)没测。
**在模拟器上看过的**(iPhone 16e,2026-12-05):登录页的日文和英文。
⚠️ 推送函数的 CI 部署仍是坏的(部署用的服务账号缺 Service Account User 角色):`functions/` 再有改动还是要本机部署。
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
- [x] T6 第三批:room、invite — owner: agent · after: T1 · verify: 同上 · done 2026-12-06
  - 2026-12-06:用户要求先把本地化做完,`add-invite-landing`、`add-launch-analytics` 都还没开工,所以不再等它们;两者之后改 room / invite 时直接按文案表写
  - evidence: 文案表新增 `@_ROOM`(137 个键)与 `@_INVITE`(9 个键)两个分区;`lib/features/room/`、`lib/features/invite/` 扫描剩余中文字面量为 0。别人打出的官方卡名在 `room_main_view.dart` 的 `_mergedMembers` 里按本机语言换(`localizedOfficialCardName`,本机的卡读到后重建);`activity_hud.dart` 的「当前动作」已抽,演示房间测试的豁免清单清空。邀请失效的原因从中文字符串改成枚举 `InviteInvalidReason`。好友小人下的「深蹲 5min」改为 `roomActivityChip`(简中原文不变)。测试:`test/features/room/presentation/room_l10n_test.dart`(英文下房间界面无汉字、日文下无简中原文、邀请失效原因)
- [x] T7 错误提示:登录 / 网络 / 服务端拒绝等从异常转成的提示文字,统一走文案表,不直接显示英文或中文的原始报错 — owner: agent · after: T4–T6 · verify: 单测(各类异常 → 文案键) · done 2026-12-06
  - evidence: 登录页不再显示 Firebase 自带的英文 `message`,按错误码换成文案(`lib/features/auth/presentation/auth_error_text.dart`:网络、请求过多、账号停用、邮箱格式、邮箱或密码错误、邮箱已注册、密码太弱;Apple / Google 的 `invalid-credential` 是配置问题,只显示兜底句);牌库、牌组、卡片详情的 6 条失败提示去掉了拼在后面的原始报错,加载失败改为 `actionCardsLoadFailed` / `actionDecksLoadFailed`;room / invite 的失败提示同样不带原始报错。原始报错改为 `debugPrint`。测试:`test/features/auth/presentation/auth_error_text_test.dart`
- [ ] T8 日期、时长、数字的显示按语言(运动历史的日期分组、倒计时旁的说法、「N 名成员」的单复数)— owner: agent · after: T4–T6 · verify: 单测 + 英文截图

- [x] T23 「卡组」统一为「牌组」:简中两处「我的卡组」(牌库第二个 tab、没有牌组时的提示)改为「我的牌组」,文案表与生成的文案代码一起改;繁中 / 英文 / 日文核对后本来就一致(牌組 / deck / デッキ);用语表 §7 标为已定 — owner: agent · verify: `grep -rn 卡组 lib` 无结果 · done 2026-12-06
- [x] T24 运动历史里的官方卡名按现在的语言显示(1.0.0 (9) 用户反馈:记录里存的是完成时的语言,换语言后历史还是旧语言)— owner: agent · verify: 单测 + widget test · done 2026-12-07
  - evidence: `sessionCardName`(`action/domain/official_card_name.dart`)用于运动历史行、今日面板「刚才这张」、memo 详情;自建卡、已下架的卡、卡还没读到时用记录里的名字。`official_card_name_test.dart`「sessionCardName」4 条、`workout_history_body_test.dart`「官方卡的名字按现在的语言显示」。AI 教练的上下文仍用记录里的名字(不抽)

## M3 · 不在界面里的文案
- [x] T9 官方卡多语言:`firestore/card_templates.json` 的名字、强度标签、量的单位改为按语言取值,schema 与种子脚本同步;App 读卡时按当前语言取,取不到退回英文;旧版 App 仍能读到名字 — owner: agent · after: T1 · verify: schema 校验通过;单测(三种语言、缺译回退、旧形状仍可读);`deploy-card-templates.yml` success · done 2026-12-05
  - 2026-12-05: **卡名已完成**。`firestore/card_templates.json` 每张卡加了 `names`(四语),原 `name` 保留给旧版;App 读卡时按语言取(当前语言 → 英文 → `name`),`names` 不存在时照旧;种子脚本校验四语齐全(`node tool/seed_card_templates.mjs --validate-only` 通过)。测试:`official_card_name_test.dart`、`firebase_action_template_repository_test.dart`、`card_templates_json_test.dart`(读真实数据:32 张四语齐全、英文名无中日文)
  - 与原任务写法的出入:强度标签与量的单位**没有改数据形状**——存的仍是原来的中文值,显示时按语言映射(T5 已做),所以旧版与新版数据完全兼容。仓库里没有 `card_templates.schema.json` 这个文件,「schema 校验」改为种子脚本校验 + Dart 测试
  - evidence: 2026-12-05 推送 main 后 `deploy-card-templates.yml` run 47526236926 success(0 created, 32 updated, 0 deleted;线上多出的 `tpl_strength_basic_01` 不在 JSON 里,没开 prune 所以保留)。四种语言的牌库与手牌没在模拟器上看过,归 T18
  - 注意:新版把本机语言的卡名写进出牌事件,**旧版 App 会原样显示对方语言的卡名**(英文用户出牌,旧版中文用户看到 Squat)
- [ ] T10 32 张官方卡的英文、日文名与标签初稿 — owner: agent · after: T9 · verify: 用户过目(健身动作有通用叫法,日文照日本健身 App 常用的片假名 / 汉字写法,如 スクワット、腕立て伏せ)
  - 2026-12-05: 32 张卡的英文 / 日文 / 繁中名已写进数据,**等用户过目**。拿不准的:skater(Skater hop / スケータージャンプ / 滑冰跳)、side_bend(Standing side stretch)、breathing(英 / 日只写了「深呼吸」)、neck_stretch 英文偏长(小卡面可能截断)、繁中的 提踵 / 肩推 / 抬腿跑 / 靠牆深蹲
- [x] T11 设备登记带上语言;`firestore.rules` 放行这个新键 — owner: agent · after: T1 · verify: 单测 + 模拟器规则测试;**规则 diff 贴给用户确认后才推送**(与 `add-block-user` 的规则改动合成一次) · done 2026-12-05
  - 2026-12-05: 代码完成:设备登记多带 `locale`(`en` / `ja` / `zh-Hans` / `zh-Hant`,每次回前台更新);`firestore.rules` 的 devices 一段放行这个可选键(字符串,2–16 个字符)。测试:`notification_usecase_test.dart` 两条、`functions/test/rules.emu.test.ts`「可以带界面语言」一条(模拟器 35 条全过)
  - 2026-12-05 用户确认了规则 diff(devices 一段多放行可选的 `locale` 键)。(下一条:已部署。)⚠️ 新版 App 登记设备时会带 `locale`,规则没部署之前会被服务端拒绝(登记失败 = 收不到推送),所以规则必须先于新版上线;规则走 CI,推 main 即部署
  - evidence: 2026-12-05 推送 main(`4508877`),`deploy-rules.yml` run 47526236858 success——devices 的 `locale` 与 `add-block-user` 的屏蔽名单两段一起部署(屏蔽名单一段用户在推送前看过 diff)
- [x] T12 推送正文按接收者语言选:服务端内置四语默认值,远程配置可覆盖;设备没有语言信息时(旧版 App)用简体中文;有语言信息但不在四种之内时用英文 — owner: agent · after: T11,且 Functions 的 CI 部署已修好 · verify: `cd functions && npm test`(四种语言、旧设备无语言信息 → 简中、未知语言 → 英文) · done 2026-12-05
  - evidence: `functions/src/partner_start/logic.ts`(`DEFAULT_TEXTS` 英 / 日 / 繁中、`languageOfDevice`、`textFor`;配置新增可选的 `texts: {语言键: {title, body, fallbackNickname}}`,顶层的 `title` / `body` 只管简体中文与没有语言信息的旧版)、`handler.ts`(每台设备按自己的语言发)。`npm test` 29 条全过(新增 5 条:四语默认文案、旧设备 → 简中、未知语言 → 英文、配置按语言覆盖、只改简中的旧配置不影响其他语言);模拟器 `handler.emu.test.ts` 新增一条(同一人日文与旧版两台设备各收各的语言);`npm run build` 通过
  - **已部署**:2026-12-05 用户说「部署吧」,本机 `firebase deploy --only functions`(源码 = main `4508877`)→ `partnerStartPush(us-central1)` Successful update operation(nodejs22, v2),连同 `add-block-user` 的屏蔽过滤一起上线。真机上按语言收推送没测(T19)。此前:2026-12-05 推送后 `deploy-functions.yml` run 47526236808 仍失败(缺 `iam.serviceAccounts.ActAs`),要本机部署或先修 CI;部署时会连同 `add-block-user`(`006cc43`)对同一个函数的改动一起上线
- [x] T13 远程配置里的文案(`workout_memo_config`、`daily_goal_config`、`home_sheet_layout` 的内置默认值与远程值)支持按语言取 — owner: agent · after: T1 · verify: 单测(配置里只有一种语言时不出错) · done 2026-12-05
  - evidence: 有文字的只有 `workout_memo_config` 的感受档位(`daily_goal_config`、`home_sheet_layout` 里没有给人看的字)。内置三档按语言显示(`memoFeelEasy/Ok/Hard`);远程配置的 `label` 可以是一个字符串(所有语言都显示它),也可以按语言键给 `{"en": "...", "ja": "..."}`(取当前语言 → 英文 → 第一个)。`workout_memo_domain_test.dart` 新增 3 条。只有一种语言的旧配置照常工作
- [ ] T14 演示房间的示例昵称、房间名按语言 — owner: agent · after: T4 · verify: 英文截图
- [x] T15 隐私政策与用户协议英文版、日文版;App 内按语言打开对应地址 — owner: agent(初稿)→ me(过目)· verify: 四个新地址可访问;`legal_links.dart` 单测 · done 2026-12-06(初稿;等用户过目)
  - evidence: `docs/legal/privacy-en.md`、`privacy-ja.md`、`terms-en.md`、`terms-ja.md`(文首注明以中文原文为准);发布后地址 `/co-fit/docs-legal-privacy-en/` 等(GitSpec 规则:`/` 与 `_` 变 `-`,已用线上现有页面核对)。`LegalLinks.privacyPolicyFor` / `termsOfServiceFor` 按 `AppLocale.tag` 选:英 / 日用译本,简繁中文用原文,其他语言用英文(T17 默认改为繁中打开中文原文——原文是正本,繁中用户读简体比读英文顺)。登录页页脚与「我的」页都接了。中文原文补了一处:推送设备登记还存界面语言(T11 起就有,原文漏了)。测试:`test/core/legal/legal_links_test.dart`、`legal_consent_footer_test.dart`。新地址要等推送 main、Docs 工作流发布后才能访问

## M4 · 日文
- [ ] T21 日文文案表初稿:界面、错误提示、演示房间的示例昵称与房间名;先定一页用语表(小人的称呼、房间 / 卡 / 牌组 / 出牌怎么说、语气)再铺开 — owner: agent · after: T4–T6 的英文已合并 · verify: 用语表用户过目;脚本检查日文文案表与英文的键一一对应、没有残留的英文或中文
- [ ] T22 日文校对:对着模拟器截图过一遍,不是只看文案表(日文长度和换行问题只有在界面上才看得出)— owner: me 或日语母语者 · after: T21, T18 的日文截图 · verify: 校对人确认;要改的地方列给 agent

## M5 · 繁体中文(取舍线上可后做)
- [ ] T16 由简中生成繁中文案表与卡名,按台湾用语校对一遍(如「登录 / 登入」「信息 / 訊息」)— owner: agent(初稿)→ me 或母语者(校对)· after: T4–T6, T9 · verify: 校对人确认
- [ ] T17 法律文档是否出繁中版 — owner: me · verify: 决定后告诉 agent(默认:繁中界面打开英文版)

## M6 · 验收
- [ ] T18 模拟器四种语言各走一遍主流程并截图:演示房间 → 登录 → 起名 → 建房 → 出一张卡 → 历史;iPhone SE 上看英文、日文有没有溢出或截断 — owner: agent · after: M2, M3, T21 · verify: 截图附在本任务下
  - 2026-12-09 用户在 TestFlight 包上走过英文主流程,没问题;日文 / 简中 / 繁中与截图未做。
- [ ] T19 真机:两台设备分别设成英文和日文,互相触发一次推送,确认推送正文是接收者的语言 — owner: me · after: T12, T18 · verify: 用户确认
- [ ] T20 文档:`CLAUDE.md`、`docs/project_overview.md`、`docs/default_card_templates.md`(字段说明与「建议不加」那段)— owner: agent · after: T18 · verify: 用户过目
