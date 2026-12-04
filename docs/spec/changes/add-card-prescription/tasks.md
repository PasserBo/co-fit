# Tasks: add-card-prescription

## Now
2026-12-05(对账):代码已提交(`ca52dbf`,2026-11-25;数值输入拒绝 NaN、恢复时用快照还原卡等修补在 `706d987`)。运动记录新增的两个可选字段已随 `firestore.rules` 由 CI 部署,官方卡的量已由 `deploy-card-templates.yml` 同步(同一次推送,2026-11-25,都是 success),所以「代码不能先于规则上线」这个顾虑已经解除;从 1.0.0 (6) 起在 TestFlight 包里。T1–T5 完成。
还剩 agent:T7(`docs/default_card_templates.md` 的字段说明加 amounts,纯文档)。还剩 me:T6 真机看一遍(可并入上线前那一次真机走查)。没有被别的事卡住。
**没验证的**(沿用 2026-11-25 的记录):自建卡表单里选种类、填数值这一段没有自动化测试(`test/` 里没有这个表单的测试),也没有在模拟器 / 真机上看过的记录;卡面多一行后在手牌小卡上会不会太挤没有实机确认。proposal 的 Open question(强度评级要不要保留、怎么呈现)仍未定。
数据形状:卡片 `intensityBaseline = {label?, amounts?: [{kind, value, unit}]}`;运动记录新增可选的 `intensityLabel`、`amounts`(同样的列表)。种类清单在 `CardAmountKind.all`(次数 / 重量 / 距离;没有组数——一张卡就是一组),是内容,可增减。

- [x] T1 量的数据模型(种类清单、数值 + 单位、读写、显示文字)— owner: agent · verify: 单测 · done 2026-11-25
  - evidence: `action/domain/entity/card_amount.dart`;`card_prescription_test.dart`「CardAmount」4 个用例
- [x] T2 完成时把卡上的强度与量随运动记录保存;本机快照与被结束后的补记同样带上 — owner: agent · after: T1 · verify: 单测(保存、读回、旧记录、补记)· done 2026-11-25
  - evidence: `ActionSessionRecord.intensityLabel / amounts / prescriptionText`、`PendingSessionSnapshot`、两个 usecase 与 `OwnActionSessionNotifier`;`card_prescription_test.dart`「运动记录保存当时的强度与量」4 个用例
- [x] T3 显示:卡面预览与详情多一行量;手牌 / 牌库小卡的时长后面接量;运动历史行与 memo 详情带出强度与量;自建卡表单「做多少(可选,可多选)」— owner: agent · after: T1 · verify: widget test · done 2026-11-25
  - evidence: `card_prescription_test.dart`「显示」2 个用例(卡面、历史行)。**缺**:表单与小卡没有用例
- [x] T4 官方 32 张卡补内容(`firestore/card_templates.json`)— owner: agent · verify: JSON 合法;同步脚本的必填检查不受影响 · done 2026-11-25
  - evidence: 21 张填了量,11 张按时间做的不填;推送 main 后由 `deploy-card-templates.yml` 同步(未推送)
- [x] T5 确认 `firestore.rules` 的 diff;推送 main 后核对 `deploy-rules.yml` 与 `deploy-card-templates.yml` 都是 success — owner: me(确认)→ agent(核对)· verify: CI 输出 · done 2026-12-05(对账)
  - evidence: 运动记录的 `intensityLabel` / `amounts` 两个可选字段与官方卡内容都在 `ca52dbf`(2026-11-25),随 `55bf66c` 推到 main;同一次推送的 `deploy-rules.yml` run 45592234741 与 `deploy-card-templates.yml` run 45592234915 都是 success(head `55bf66c`)。`firestore/card_templates.json` 32 张里 21 张带 amounts。「用户确认 diff」这一步没有找到文字记录,勾选的依据是规则已合进 main 并部署成功
- [ ] T6 真机看一遍:手牌小卡是否太挤、自建卡表单填量、历史行;官方卡的数值想改的告诉 agent — owner: me · after: T5 · verify: 用户说可以
  - 对账 2026-12-05: 没有找到用户确认的记录;前置的 T5 已完成,1.0.0 (6) / (7) 的 TestFlight 包带这些显示,可以直接在真机上看
- [ ] T7 文档:`docs/default_card_templates.md`(字段说明加 amounts)— owner: agent · verify: 用户过目
  - 对账 2026-12-05: 没有做——`docs/default_card_templates.md` 里搜不到 `amounts`,字段说明仍只写到 `intensityBaseline.label`;这个文件最后一次改动是 2026-11-04(`f161447`)。不勾
