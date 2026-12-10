# Tasks: add-workout-streak

## Now
2026-12-10:agent 任务(T1、T3–T11)全部完成,代码在分支 `claude/growth-loop` 上(`9f3ad25`),**没合进 main、没部署**。
下一步在用户:看 rules 的 diff(T2)→ 推 main(CI 部署 rules 与 Functions,T12)→ 真机看一遍(T13)。
没验证的:触发器只在模拟器上测过,没有在真实项目上跑过;连胜模块与日历只做过离屏渲染(简中 / 英文 / 日文小屏),没在模拟器 / 真机上看过;完成一张卡后汇总几秒内到达的体感没测过。

## M1 · 服务端个人汇总
- [x] T1 `firestore.rules`:`sessions` 放行可选键 `utcOffsetMinutes` / `othersExercising` / `followedUid`;新增 `stats`、`card_stats` 两段(本人读、删,不可写)— owner: agent · verify: `functions/test/rules.emu.test.ts` 新增用例(`npm run test:emu`) · done 2026-12-10
  - evidence: `functions/test/rules.emu.test.ts`「sessions 的可选键与个人运动汇总」7 项 + 清理列表用例,`firebase emulators:exec` 全部通过(63 项)
- [ ] T2 用户确认 T1 的 diff(`git diff firestore.rules`)— owner: me · after: T1 · verify: 用户回复
- [x] T3 纯逻辑 `functions/src/workout_summary/logic.ts`:配置解析、当地日期、周的第一天、折叠一条记录、连胜、重建 — owner: agent · verify: `functions/test/workout_summary.test.ts`(`npm test`) · done 2026-12-10
  - evidence: `functions/test/workout_summary.test.ts` 41 项(配置、日期、解析、折叠、连胜、重建),`npx jest` 81 项通过
- [x] T4 `handler.ts` + `index.ts` 的 `workoutSummary` 触发器:事务、去重、重建、账号已删跳过 — owner: agent · after: T3 · verify: `functions/test/workout_summary.emu.test.ts` · done 2026-12-10
  - evidence: `functions/test/workout_summary.emu.test.ts` 17 项(首条重建与回填、增量、重复投递、每日上限、离线补传、并发、形状版本 / 周起始日变化、账号已删、坏数据)
- [x] T5 账号删除清理列表加 `stats`、`card_stats` — owner: agent · verify: 现有 eraser 单测 + 读代码 · done 2026-12-10
  - evidence: `FirebaseUserDataEraser._subcollections` 加 `stats`、`card_stats`;rules 测试「本人可以 list 每个子集合并删掉」含这两项

## M2 · 客户端
- [x] T6 运动记录带 `utcOffsetMinutes` 与 `othersExercising`(完成时读 `roomCompanyReaderProvider`;补记的不带)— owner: agent · verify: usecase / notifier 单测 · done 2026-12-10
  - evidence: `record_completed_session_usecase_test.dart`「带上设备时差…」、`own_action_session_notifier_test.dart` 三处断言 `othersExercising`;补记的记录只带时差
- [x] T7 `lib/features/workout_stats/`:汇总、月份的 entity + repository + provider — owner: agent · verify: 解析单测 · done 2026-12-10
  - evidence: `test/features/workout_stats/workout_summary_test.dart` 7 项
- [x] T8 `lib/features/streak/`:`streak_status.dart` 纯函数;今日面板 `streak` 模块(新汇总到达时更新、本周算数时强调);运动历史页连胜行 — owner: agent · after: T7 · verify: 纯函数单测 + widget test · done 2026-12-10
  - evidence: `test/features/streak/domain/streak_status_test.dart` 8 项、`streak_views_test.dart` 里 StreakSummary 7 项 + 模块 6 项;离屏渲染看过三种语言
- [x] T9 运动日历(历史页,按月、深浅、往前翻到第一次运动的月份)— owner: agent · after: T7 · verify: widget test · done 2026-12-10
  - evidence: `streak_views_test.dart` 里 WorkoutCalendar 6 项 + 运动历史卡 4 项(翻到第一次运动的月份为止、不能翻到未来)
- [x] T10 文案四语进文案表(`@_STREAK`),`fvm flutter gen-l10n` — owner: agent · verify: analyze 通过,四个 arb 键一致 · done 2026-12-10
  - evidence: 四个 arb 的 `@_STREAK` 分区 11 个键,`arb_consistency_test` 通过;日期写法加 `yearMonth` / `narrowWeekdays`
- [x] T11 全量 `fvm flutter analyze` + `fvm flutter test`,`functions` 的 `npm test` + `npm run test:emu` — owner: agent · after: T1–T10 · done 2026-12-10
  - evidence: 2026-12-10:`fvm flutter analyze` No issues;`fvm flutter test` 全部通过;`functions`:`npx jest` 81 项、模拟器 63 项通过

## M3 · 上线(me)
- [ ] T12 推送 main 后确认两条 CI:`gh run list --workflow=deploy-rules.yml`、`gh run list --workflow=deploy-functions.yml` 都 success;Functions 列表里出现 `workoutSummary`(us-central1)— owner: me · after: T2, T11
- [ ] T13 真机:完成一张卡 → 几秒内今日面板出现连胜一块、运动历史出现日历并点亮今天;老账号的历史记录被回填 — owner: me · after: T12 · verify: 用户确认
- 可选:Remote Config **服务端模板**新建字符串参数 `workout_summary_config`(JSON,形状见 design.md §5)改门槛;不建就用内置默认(每周 3 天、周一开始、每天 12 张计入)。
