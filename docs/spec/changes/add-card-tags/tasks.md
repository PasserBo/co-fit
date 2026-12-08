# Tasks: add-card-tags

## Now
2026-12-09:用户「L6 我检查过了,不用改」:T6 标注与新卡、T14 真机看筛选条与卡面都完成,不改。剩 T9b 母语者校对(并入 launch_plan N4)。
2026-12-06(第三轮):已提交(`f2eeb09`)并推送 main,线上官方卡已是 40 张(带标签与专属动作)。App 侧的筛选、卡面图标、详情标签在这个提交里,等下一个 TestFlight 包。下一步在用户:过目 40 张卡的标注与新卡的名字(T6,有意见改 JSON 再推)、真机看一眼筛选条与卡面(T14)、母语者校对(T9b);线上那张旧文档 `tpl_strength_basic_01`(不符合现在的数据形状)已按用户要求于 2026-12-06 删除(本机 `firebase firestore:delete`,工作流 dispatch 需要仓库 admin 权限;删后线上 40 张,与 JSON 一致)。今日推荐按标签选卡(T12)不在首发范围。

## M1 · 数据与检查
- [x] T1 定词表与判定标准(`quiet` / `desk` / `no_sweat` / `bed` / `walk`),写进 `docs/default_card_templates.md` §2b — owner: agent · verify: 文档里每个标签有「算 / 不算」的判断规则和例子 · done 2026-12-06
- [x] T2 `firestore/card_templates.json`:顶层加 `tagVocabulary`;32 张卡各加 `tags`(按词表顺序,没有就是空数组)— owner: agent · verify: `node tool/seed_card_templates.mjs --validate-only` 通过 · done 2026-12-06
- [x] T3 `firestore/card_template_drafts.json`:8 张新卡草稿(四语名、类型、时长、强度与量、标签、`draft.motionPlan`)— owner: agent · verify: 同上(校验脚本也检查草稿) · done 2026-12-06
- [x] T4 `tool/seed_card_templates.mjs` 的检查:每张卡必须有 `tags`、只能用词表里的值、不重复、按词表顺序;正式卡不能带 `draft`;草稿与正式卡 id 不冲突、草稿必须有 `draft.motionPlan`。部署流程仍只读 `templates`,不读草稿 — owner: agent · verify: 校验通过;故意写错一个标签 / 把草稿 id 改成已有 id 时报错并指出是哪张卡 · done 2026-12-06
- [x] T5 `test/features/action/data/card_templates_json_test.dart` 加同样的检查(词表固定为这 5 个,改词表要同时改文档)— owner: agent · verify: T7 · done 2026-12-06(代码已写,agent 环境没有 Flutter,未运行)

## M2 · 用户确认与上线数据
- [x] T6 过目 `docs/default_card_templates.md` §2b 的标注表与 §6 的 8 张新卡(名字、时长、量、标签),有不同意见直接改 JSON 里那张卡 — owner: me · done 2026-12-09(用户确认,不改)
- [x] T7 本机跑 `fvm flutter test test/features/action/data/card_templates_json_test.dart test/features/welcome_tour/domain/welcome_tour_demo_test.dart`,全部通过 — owner: agent(这一轮的环境有 Flutter)· done 2026-12-06
  - evidence: 16 条全过(转正前);转正后同一文件随全量测试再跑,见 T13
- [x] T8 决定新卡是等专属动作做好再上架(默认),还是先用通用动画上架 — owner: me · done 2026-12-06
  - evidence: 用户决定进首发;专属动作当天做好(`complete-motion-clips`),8 张按默认条件转正,单测里的张数改为 40
- [x] T9 提交并推送 main;`gh run list --workflow=deploy-card-templates.yml` 确认 success — owner: agent(用户 2026-12-06 让提交并推送;T6 的过目没有先做,有不同意见改 JSON 再推一次即可)· done 2026-12-06
  - evidence: 提交 `f2eeb09`;Deploy Card Templates 成功:`done: 8 created, 32 updated, 0 deleted, 40 in JSON, 33 were online`;Docs 发布成功。线上还留着一张不在清单里的旧文档 `tpl_strength_basic_01`(脚本默认保留,要删需手动触发该工作流并打开 prune)
- [ ] T9b 日文、繁中、英文的新卡名与标签名请母语者校对(与 `add-i18n` 的校对一起)— owner: me

## M3 · 用上标签(2026-12-06 起进首发)
- [x] T10 App 读取 `tags`(官方卡带标签,自建卡为空;不认识的标签忽略)— owner: agent · verify: 单测 · done 2026-12-06
  - evidence: `card_scene_tag_test.dart`、`card_templates_json_test.dart`「App 读出来的标签就是数据里那些」
- [x] T11 牌库按场景筛选;卡面与详情显示场景图标;标签的四语文案 — owner: agent · verify: 单测 + 渲染图自查 · done 2026-12-06
  - evidence: `card_scene_filter_test.dart`、`library_tab_body_test.dart`「场景筛选」4 条、`action_card_test.dart`「场景图标最多 3 个」;英文界面渲染图看过(390 宽,字号 1.0 与 1.3)
- [ ] T12 今日推荐加「时段 × 标签」规则(时段表放远程配置)— owner: agent · 不在首发范围
- [x] T13 delta 规格(`specs/action-cards/spec.md`)与全量测试 — owner: agent · verify: `spec_tool.py check-delta`、`fvm flutter test` · done 2026-12-06
  - evidence: 见本文件末尾「验证记录」
- [x] T14 真机 / 模拟器看一眼:筛选条在四种语言下的宽度、图标是否看得懂(尤其「不出汗」)、小屏上卡面是否太挤 — owner: me · done 2026-12-09(用户确认,不改)

## 验证记录(2026-12-06,四个卡片相关的 change 共用)
- `fvm flutter analyze`:No issues found。
- `fvm flutter test`:647 条全部通过(上一轮基线 552 条)。
- `node tool/seed_card_templates.mjs --validate-only`:`ok: 40 张模板 + 9 副官方牌组通过检查`。
- `spec_tool.py check-delta`:三份 delta 无格式问题。
- 渲染图自查(英文界面、真实字体):牌库 390 宽字号 1.0 / 1.3、详情大卡与创建预览、手牌收起、375 宽字号 1.3 的聚焦手牌、40 张卡面总览。**没有在模拟器或真机上运行 App**。
