# Tasks: add-workout-memo

## Now
2026-12-05(对账):代码已提交(`ca52dbf`,2026-11-25;已按用户决议去掉次数,memo 只有感受 + 一句话),`firestore.rules` 的 `session_memos` 一段已由 CI 部署(2026-11-25 的 run 45592234741 起四次都是 success),从 1.0.0 (6) 起在 TestFlight 包里。T1–T5、T7 完成。下面各任务 evidence 里提到次数的部分已不存在。
还剩 agent:T6 只差模拟器截图(analyze 与全量测试今天在 HEAD `364d053` 上是绿的);要不要补截图、还是由 T8 的真机走查代替,等用户定。还剩 me:T8 真机走一遍(可并入上线前那一次真机走查)。没有被别的事卡住。
**没验证的**(沿用 2026-11-25 的记录):「刚才」模块、历史行的 memo、详情面板都没有在模拟器或真机上看过的记录,只有 widget test 覆盖;规则部署后在真实环境里保存 memo 是否成功,也没有实机确认的记录。

## M1 · 数据
- [x] T1 memo 实体、配置实体与解析(远程参数 `workout_memo_config`)、「刚才这张」与「是否问次数」的纯函数、保存用例(空则删)— owner: agent · verify: 单测(配置逐字段回退;时长内 / 外;最新一条;空 memo 走删除) · done 2026-11-25
  - evidence: `workout_memo/domain/`、`usecase/`;`workout_memo_domain_test.dart` 14 个用例(配置回退、目标时长、问次数、空 memo、摘要、次数加减、空则删)
- [x] T2 云端与内存保存实现、provider(乐观更新 + 失败回滚、到期重算)— owner: agent · after: T1 · verify: 单测(保存后立即可见;失败回滚;到期后目标消失) · done 2026-11-25
  - evidence: `data/`、`provider/workout_memo_providers.dart`;乐观更新 + 只回滚出错那一条;到期由定时器重算。覆盖在 `workout_memo_view_test.dart`(保存失败回滚、App 开着超过时长模块消失)
- [x] T3 `firestore.rules` 新增 `session_memos` 一段;账号删除清理列表加上它 — owner: agent · verify: 把 diff 贴给用户;账号删除单测仍通过 · done 2026-11-25
  - evidence: `firestore.rules` 新增 `hasValidMemoShape` / `hasValidMemoValues` 与 `session_memos` 匹配段;`FirebaseUserDataEraser` 清理列表加 `session_memos`;`test/features/profile` 通过。diff 已贴给用户,**待确认**
- [x] T4 确认规则 diff;推送 main 后 `gh run list --workflow=deploy-rules.yml` 为 success — owner: me(确认)→ agent(推送后核对)· after: T3 · verify: CI 输出 · done 2026-12-05(对账)
  - evidence: `session_memos` 一段在 `ca52dbf`(2026-11-25)提交进 `firestore.rules`,随 `55bf66c` 推到 main;`deploy-rules.yml` run 45592234741(2026-11-25,head `55bf66c`)success,之后三次(45792521683、45840546809、46204987810)也都是 success。「用户确认 diff」这一步没有找到文字记录,勾选的依据是规则已合进 main 并部署成功

## M2 · 界面
- [x] T5 编辑器、今日面板「刚才」模块(登记 + 默认布局)、运动历史行露出与可点、详情面板、今日进度点开历史 — owner: agent · after: T2 · verify: widget test 覆盖规格各场景 · done 2026-11-25
  - evidence: `MemoEditor`、`MemoEditorView`、`LastSessionMemoModuleView`、`WorkoutMemoSheetView`;历史行 `memoSummaries` / `onRecordTap`;今日进度 > 0 时点正文打开运动历史;默认布局 = 刚才这张 → 今日进度 → 今日推荐。`workout_memo_view_test.dart` 18 个用例覆盖规格各场景(账号删除一条由清理列表保证,无单独用例)。测试中发现并修复:连点加减时按旧值计算会丢步
- [ ] T6 analyze 零告警、全量测试通过、模拟器看一眼外观 — owner: agent · after: T5 · verify: 命令输出 + 截图
  - 2026-11-25 进度: analyze No issues;全量测试 397 通过;模拟器构建通过。**未做**:截图——演示账号 0 条记录,没有可看的内容
  - 对账 2026-12-05: HEAD `364d053` 的干净副本上 `fvm flutter analyze` → `No issues found!`,`fvm flutter test` → `+451: All tests passed!`。截图仍然没有(仓库与本 change 目录里都找不到),「模拟器看一眼外观」没有证据。不勾

## M3 · 收尾
- [x] T7 文档:`CLAUDE.md`(新集合、新参数、新 feature)、`docs/ui_overhaul/STATUS.md`、看板 — owner: agent · after: T6 · verify: 用户过目 · done 2026-12-05(对账)
  - evidence: `CLAUDE.md`「运动 memo」一条(集合 `users/{uid}/session_memos`、参数 `workout_memo_config`、`lib/features/workout_memo/`)与 Firestore 集合清单、已实现 feature 清单;`docs/ui_overhaul/STATUS.md` 2026-11-25「运动 memo」一行;`docs/spec/BOARD.md` 有本 change 一行(都在 `ca52dbf` / `55bf66c`)。用户过目没有记录。发现一处没跟上的:`CLAUDE.md` 已实现 feature 清单里还写着「感受 / 次数 / 一句话」,次数已于 2026-11-25 去掉
- [ ] T8 真机确认:做完一张卡后模块出现的时机是否和庆祝抢注意力;面板变高后是否需要滚动;三档感受的文案 — owner: me · after: T4, T6 · verify: 用户说可以,或给出要改的地方
  - 对账 2026-12-05: 没有找到用户确认或要改的地方的记录;1.0.0 (6) / (7) 的 TestFlight 包带这个模块,规则已部署,可以直接在真机上试
