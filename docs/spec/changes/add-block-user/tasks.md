# Tasks: add-block-user

## Now
2026-12-05:第一档的代码写完了——App 端(名单、过滤、成员表入口、确认面板、名单页、举报开关、「我的」入口)、权限规则、服务端推送过滤、查看举报与屏蔽的脚本、文档。`fvm flutter analyze` 无告警,全量 `fvm flutter test` 552 条通过;`functions` 单测 24 条、模拟器测试 33 条通过。**已在本地提交到 main(2026-12-05,只含本 change 的改动,没有推送),未部署。** 提交前把暂存区导出到干净目录单独验证过:分析无告警,App 552 条、服务端 24 + 33 条测试通过。
**没有验证的**:没有在模拟器 / 真机上跑过(模拟器上没有登录的账号);房间主页面与「我的房间」页的过滤接线没有自动化测试(过滤规则本身有单测);规则与服务端没有部署到线上;查看脚本只在本地模拟器上跑过。
下一步都在用户这边:读规格(T2)→ 确认规则 diff(T4)、事件名(T15)、条款文字(T19)→ 推送(规则随推送自动部署,条款与隐私政策随推送公开,所以要先确认 T4、T19)→ 部署服务端(T17)→ 双账号走查(T23、T24)。
屏蔽用的文案键(`block*`)已随 `add-i18n` 第一批的提交进了文案表;`firestore.rules` 和 `functions/` 里 `add-i18n` 第二批的改动没有进这次提交,留在工作区由那边提交。

## M0 · 开工前
- [x] T1 确认两点设计:① 单向(对方在共同房间里仍看得到我),② 屏蔽后完全移除(人数也不算对方),不留匿名占位 — owner: me · verify: 用户回答,记进 proposal 的 Decisions · done 2026-12-05
  - evidence: 用户「按推荐开工」;proposal Decisions 2026-12-05 第三条
- [ ] T2 用户读一遍行为规格 [specs/room-safety/spec.md](specs/room-safety/spec.md) — owner: me · verify: 用户说可以(或指出要改的)

2026-12-05 补(上线规划的会话记):用户说「推送吧」,`006cc43` 已随 main 推送——**规则已部署(T4 完成);条款与隐私政策的改动已随文档发布公开,但 T19 的条款文字用户还没有逐句确认**;`deploy-functions.yml` run 47526236808 仍因缺权限失败,服务端过滤当时没上线,随后用户说「部署吧」,已本机部署(T17 完成)。上面「下一步」里「确认规则 diff」「推送」两步已完成。

## M1 · 数据与规则
- [x] T3 `firestore.rules` 加 `users/{uid}/blocks/{blockedUid}` 一段(design §2),`functions/test/rules.emu.test.ts` 加用例 — owner: agent · verify: `cd functions && npm run test:emu`(要 Java)· done 2026-12-05
  - evidence: `rules.emu.test.ts`「blocks(屏蔽名单)」6 条(本人建 / 读 / 列 / 删;带房间与空房间;别人含被屏蔽者不可读写;不能屏蔽自己;字段与文档 id 不一致、多字段、非服务端时间被拒;不可改)+ 账号删除清理列表加了 `blocks`;`NODENV_VERSION=20.12.0 npm run test:emu` 33 条通过
- [x] T4 把 T3 的规则 diff 贴给用户确认,确认后才推送 main(CI 自动部署)。`add-i18n` 的 T11 也要改规则(设备登记加语言),两处合成一次确认 — owner: me · after: T3 · verify: 用户说可以;推送后 `gh run list --workflow=deploy-rules.yml` 显示 success · done 2026-12-05
  - evidence: 2026-12-05 在上线规划的会话里把屏蔽名单一段贴给用户,用户回「推送吧」;推送 main(`4508877`)后 `deploy-rules.yml` run 47526236858 success(和 `add-i18n` 的 devices `locale` 一段一起部署)
  - 2026-12-05: diff 就是 design.md §2 那一段(新增 15 行,`rooms`、`reports` 等其余部分一行没动);`git diff firestore.rules` 可看
- [x] T5 `FirebaseUserDataEraser._subcollections` 加 `'blocks'` — owner: agent · verify: 规则模拟器测试里「本人可以 list 每个子集合并删掉列出的文档」包含 `blocks` · done 2026-12-05
  - evidence: `firebase_user_data_eraser.dart`;`rules.emu.test.ts` 的清理列表;`fvm flutter test test/features/profile` 通过(Dart 侧的清理是假对象,没有列表可测)

## M2 · 客户端逻辑(不含界面)
- [x] T6 `lib/features/block/`:`BlockedUser` 实体、`BlockRepository` 接口与实现、`blockedUserIdsProvider` — owner: agent · verify: 单测;`fvm flutter analyze` · done 2026-12-05
  - evidence: `test/features/block/provider/block_providers_test.dart` 6 条(第一帧之前为 null;屏蔽 / 解除立刻反映;离线未确认也反映;未登录为空;名单按账号分开;读取出错按空名单)
- [x] T7 `block_filter.dart`:`withoutBlocked` / `splitBlocked` / `visibleToViewer` — owner: agent · verify: 单测 · done 2026-12-05
  - evidence: `test/features/block/domain/block_filter_test.dart` 10 条
- [x] T8 `BlockUserUsecase`、`UnblockUserUsecase`;写入不死等服务端(`settleWrite`,3 秒内没有回音视为已排队)— owner: agent · after: T6 · verify: 单测 · done 2026-12-05
  - evidence: `test/features/block/usecase/block_user_usecase_test.dart` 15 条(只屏蔽、带举报、带说明、带移出、举报失败、移出失败、没有房间上下文、屏蔽失败、屏蔽自己、重复屏蔽、离线、迟到的错误、解除三条)
- [ ] T9 接上过滤(design §4 的表):房间页的成员与人数、成员表、举报候选、我的房间、发现页;名单加载中时房间只显示自己 — owner: agent · after: T6, T7 · verify: `test/features/room` 里补 widget / 单测;全量 `fvm flutter test` 通过
  - 2026-12-05: 五处都接了,全量测试通过。有 widget test 的:成员表(行数、顶部计数、折叠行、名单读到之前不显示别人)、举报候选、发现页(列表与搜索)。**没有自动化测试的:房间主页面(场景、顶栏人数、「N 人运动中」)与「我的房间」页的在线人数**——这两页原本就没有 widget test,只能靠 T23 的走查确认,所以这条先不勾

## M3 · 界面
- [x] T10 成员表:除自己以外的行可点,出操作面板(屏蔽 / 举报 / 房主的移出;原来行尾的「移出」并进来);末尾的「N 位已屏蔽的用户」折叠行 — owner: agent · after: T9 · verify: widget test · done 2026-12-05
  - evidence: `room_members_and_report_sheet_test.dart`「RoomMembersSheetView」7 条;新组件 `room_member_actions_sheet.dart`;`room_actions_sheet.dart` 的行组件改为公开的 `RoomActionRow`
- [ ] T11 屏蔽确认面板(design §5)— owner: agent · after: T8, T10 · verify: widget test;模拟器截图给用户看
  - 2026-12-05: `block_confirm_sheet_view.dart` 写完,widget test 8 条通过(后果说明、取消、屏蔽房主的提示、同时举报默认关、房主的同时移出默认开、取消移出、移出失败的说明、屏蔽失败留在面板上)。**模拟器截图没有做**,所以先不勾
- [x] T12 「我的」加「已屏蔽的用户」一行(带人数)+ 名单页 — owner: agent · after: T6 · verify: widget test · done 2026-12-05
  - evidence: `test/features/block/presentation/blocked_users_page_test.dart` 5 条;`my_page_body_test.dart`「已屏蔽的用户」3 条
- [x] T13 举报面板:举报对象是成员时出现「同时屏蔽」;从成员表进来时预选那位成员 — owner: agent · after: T8 · verify: widget test · done 2026-12-05
  - evidence: `room_members_and_report_sheet_test.dart`「ReportSheetView」7 条(对象是房间时没有开关、预选、已屏蔽的人不在候选里、只举报、同时屏蔽、屏蔽失败不提交举报)
- [x] T14 统计事件:先在 `docs/analytics/events.md` 登记 `user_blocked`、`user_unblocked`,再接代码 — owner: agent · after: T11, T12 · verify: 单测(记录上报的事件名与参数)· done 2026-12-05
  - evidence: 事件表「屏蔽」一节 + 3 个新参数;`analytics_events.dart`;上面两个测试文件里对事件名与参数的断言(成功才上报、取消与失败不上报、没移成功记 0)
- [ ] T15 用户过目事件名与参数(上线后不能改;和 `add-launch-analytics` T1 一起看)— owner: me · after: T14 · verify: 用户说可以

## M4 · 服务端
- [x] T16 `functions/src/partner_start/`:发起人屏蔽的接收者不发;接收者屏蔽了发起人不发,且判断在占用推送间隔之前 — owner: agent · verify: `npm test`;`npm run test:emu` · done 2026-12-05
  - evidence: `logic.test.ts`「withoutBlockedRecipients」2 条(共 24 条通过);`handler.emu.test.ts` 新增 2 条(接收者屏蔽了发起人:不发且不占间隔、别人照发;发起人屏蔽了接收者:不发);`npm run build` 通过
- [x] T17 部署 Functions:CI 权限修好了就随 push main 自动部署并看 `gh run list --workflow=deploy-functions.yml`;没修好就照 `add-partner-start-push` T24 的方式本机部署。旧版 App 不受影响(没有名单时过滤是空操作),可以先于客户端上线 — owner: me · after: T16 · verify: Firebase console → Functions 里 `partnerStartPush` 的更新时间是当天 · done 2026-12-05
  - evidence(上线规划的会话记): 2026-12-05 用户说「部署吧」,本机 `firebase deploy --only functions`(源码 = main `4508877`)→ `partnerStartPush(us-central1)` Successful update operation(nodejs22, v2);CI 的 run 47526236808 仍因缺权限失败。没有在 console 里看更新时间,以部署命令的输出为准;屏蔽后不收推送没有在真机上验证(T24)

## M5 · 合规与文档
- [x] T18 `scripts/list_safety_records.js`:列出最近 N 天的举报、按被屏蔽者汇总的屏蔽人数(达到 `--min-blockers` 的标出来)— owner: agent · verify: 在模拟器或线上跑一次 · done 2026-12-05
  - evidence: 本地 Firestore 模拟器里放 2 条举报、3 条屏蔽后运行,输出符合预期(只列 7 天内的举报;被 2 人屏蔽的账号带标记)。**没有在线上跑过**:不带条件的集合组查询在线上是否需要先建索引没有验证——第一次线上运行如果报缺索引,错误信息里有建索引的链接;要用管理端凭证(脚本头部写了两种方式)
- [ ] T19 使用条款 §3(零容忍、可以屏蔽、24 小时内处理)与隐私政策(屏蔽名单一行、删除账号的清理范围、别人名单里留下的标识)— owner: agent · verify: 用户确认文字(对外承诺)
  - 2026-12-05: 简体中文两份已改(`docs/legal/terms.md`、`privacy.md`),**等用户确认**;两份文件顶部的生效日期没有动,确认后一起改。英文、日文版随 `add-i18n` T15 写时带上这几处
- [ ] T20 `docs/release/app_store_connect_testflight.md`:§4.2 审核备注加屏蔽的路径、§5.1 隐私表来源、§5.4 自查 — owner: agent · after: T11 · verify: 用户过目
  - 2026-12-05: 三处已改,**等用户过目**。备注第 6 步(移出成员的路径变了)和新增的第 6a 步只对包含本 change 的 build 成立,文档里加了提醒:给更早的 build 再跑 `testflight_external.rb` 之前要先改回去
- [ ] T21 上线期间每天跑一次 T18 的脚本;有问题的账号在 Firebase console → Authentication 里停用 — owner: me · after: T18,上线后 · verify: 用户确认这个习惯排进了上线日清单
- [ ] T22 文档同步:`CLAUDE.md`(新子集合 `blocks`、过滤规则与两个注意点、新 feature `block`)、`docs/flows_status.md`、`docs/ui_overhaul/STATUS.md`(stub 登记)— owner: agent · after: T9 · verify: 用户过目
  - 2026-12-05: 三处已改,**等用户过目**。`docs/project_overview.md` 没有改(注意点写进了 `CLAUDE.md`)

## M6 · 走查与归档
- [ ] T23 模拟器双账号走查:A 屏蔽 B → A 的场景、人数、成员表都没有 B;B 照常看到 A;重启 App 不闪现;离线屏蔽立刻生效;解除后 B 回来;房主屏蔽并移出;小屏(375×667)+ 大字下确认面板不溢出 — owner: agent(需要用户先在模拟器上登录两个账号,或同意新建两个测试账号)· after: T10–T13 · verify: 截图 + 步骤记录
- [ ] T24 真机双账号走查(进 TestFlight 包后):上面几步 + 推送——A 屏蔽 B 后,B 开始运动 A 不收到、A 开始运动 B 不收到、同房间第三人照常收到;解除后恢复 — owner: me · after: T17, T23,包含本 change 的 TestFlight 包 · verify: 用户确认
- [ ] T25 归档:`spec_tool.py archive docs/spec/changes/add-block-user --baseline <hash>`(先不带 `--apply` 看一遍),提案改 `done`,从 BOARD 移除 — owner: agent · after: T24 · verify: `spec_tool.py check docs/spec/capabilities/room-safety/spec.md` 通过
