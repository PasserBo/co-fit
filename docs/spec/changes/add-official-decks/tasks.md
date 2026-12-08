# Tasks: add-official-decks

## Now
2026-12-09:用户「L6 我检查过了,不用改」:T6 牌组名字与组成完成,不改。剩 T7 新账号走一遍、T8 母语者校对(并入 N4)。
2026-12-06:清单(9 副,其中 5 副播种)、检查、App 读取与播种都已写好并通过测试,2026-12-06 已推送 main(`f2eeb09`);新卡数据已部署,T7 可以做了。下一步在用户:过目牌组的名字与组成(T6,要改直接改清单,对之后注册的用户生效)、新账号走一遍(T7)。浏览入口等牌组管理方式的调整(T9)。
2026-12-06 再追加:用户定了**官方牌组不改就直接用、要改才复制**,新用户不再播种副本 → T12 改写为「默认手牌直接用官方牌组」,T13 取消;T4 的播种逻辑要改掉。和 `redesign-deck-flows`(进首发)一起做。
2026-12-06 T12 完成(和 `redesign-deck-flows` M1–M3 同一批,已推送 main `bdb75ae`):播种代码与测试已删除,新用户手牌直接解析为第一副 `seed: true` 的官方牌组。下一步仍在用户:T6、T7、T8。

## M1 · 数据与播种
- [x] T1 官方牌组清单 `firestore/deck_templates.json`:9 副,四语名字、卡 id、是否播种 — owner: agent · verify: T2 · done 2026-12-06
- [x] T2 检查:`tool/seed_card_templates.mjs`(每次运行都查,含部署前)与 `deck_templates_json_test.dart`——只用正式卡、不放要哑铃 / 跳绳的卡、四语齐全不重名、默认手牌全是不用垫子且安静的卡 — owner: agent · verify: `node tool/seed_card_templates.mjs --validate-only` · done 2026-12-06
  - evidence: `ok: 40 张模板 + 9 副官方牌组通过检查`
- [x] T3 App 读清单(随 App 打包),牌组名按系统语言取 — owner: agent · verify: `deck_templates_json_test.dart`「App 按每种语言读出来的牌组就是数据里那一种」「坏数据不抛错」· done 2026-12-06
- [x] T4 (2026-12-06 被 T12 取代,代码与测试已删除)首次发牌组改为按清单播种;缺卡跳过、整副缺卡不发、全发不出来给一副兜底牌组;已有牌组的用户不动 — owner: agent · verify: `seed_default_decks_usecase_test.dart` 6 条 · done 2026-12-06
- [x] T5 去掉旧的三个默认牌组名文案,新增兜底牌组名(四语);delta 规格 — owner: agent · verify: 文案表一致性测试、`spec_tool.py check-delta` · done 2026-12-06
- [x] T12 新用户不再复制牌组:默认手牌直接是官方「随手动一动」(当前使用的牌组可以是一副官方牌组,名字与内容从清单读、按当前语言显示);官方牌组全都组不出来时仍给兜底牌组;已有牌组的用户不动 — owner: agent · verify: 替换 T4 的播种测试(新用户手牌是那五张、我的牌组为空、换语言后手牌牌组名跟着变、全缺卡时有兜底);delta 已改写(2026-12-06)· done 2026-12-06
  - evidence: `playable_deck_test.dart`「新用户什么都没写 → 默认官方牌组」;`deck_flow_usecases_test.dart`「默认官方牌组对得上线上的卡 → 什么都不写」「官方牌组一张都对不上…建前 5 张的兜底牌组」;牌组名按语言读取见 `deck_templates_json_test.dart`「App 按每种语言读出来的牌组就是数据里那一种」;`seed_default_decks_usecase(.dart|_test.dart)` 已删除
- [x] ~~T13 测试版用户已有的播种牌组补记来源~~ dropped: 2026-12-06 测试版只在内部组,副本保持原样(见 Decisions)

## M2 · 用户确认
- [x] T6 过目 9 副牌组的名字(四种语言)与组成、播种哪几副;要改直接改 `firestore/deck_templates.json`(改完跑 T2 的检查)— owner: me · done 2026-12-09(用户确认,不改)
- [ ] T7 新账号在模拟器 / 真机上走一遍:第一次进房间手里是「随手动一动」的五张,我的牌组为空、官方牌组在牌组段下半部分(依赖 `redesign-deck-flows`) — owner: me · after: 新卡数据已部署(`add-card-tags` T9)
- [ ] T8 日文、繁中、英文牌组名请母语者校对 — owner: me

## M3 · 之后
- [x] T9 官方牌组的浏览 / 使用 / 复制入口 — owner: agent · 2026-12-06 转到 [`redesign-deck-flows`](../redesign-deck-flows/proposal.md)(官方牌组放在牌库「牌组」段下半部分;不改就直接用、要改才复制;进首发 — 用户) · done 2026-12-06
  - evidence: 由 `redesign-deck-flows` M2–M3 完成,推送 `bdb75ae`;`deck_list_body_test.dart`、`deck_flows_test.dart`
- [ ] T10 清单是否搬到线上(不发版就能改)— owner: me 决定 · after: T9 的方案
- [ ] T11 首次进入按场景提问后发牌组;今日推荐按时段 — 各自另立 change
