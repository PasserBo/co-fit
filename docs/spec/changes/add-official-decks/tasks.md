# Tasks: add-official-decks

## Now
2026-12-06:清单(9 副,其中 5 副播种)、检查、App 读取与播种都已写好并通过测试,2026-12-06 已推送 main(`f2eeb09`);新卡数据已部署,T7 可以做了。下一步在用户:过目牌组的名字与组成(T6,要改直接改清单,对之后注册的用户生效)、新账号走一遍(T7)。浏览入口等牌组管理方式的调整(T9)。
2026-12-06 追加:牌组名改为记来源、按语言显示(T12、T13),agent 待做,要在首发包之前完成。

## M1 · 数据与播种
- [x] T1 官方牌组清单 `firestore/deck_templates.json`:9 副,四语名字、卡 id、是否播种 — owner: agent · verify: T2 · done 2026-12-06
- [x] T2 检查:`tool/seed_card_templates.mjs`(每次运行都查,含部署前)与 `deck_templates_json_test.dart`——只用正式卡、不放要哑铃 / 跳绳的卡、四语齐全不重名、默认手牌全是不用垫子且安静的卡 — owner: agent · verify: `node tool/seed_card_templates.mjs --validate-only` · done 2026-12-06
  - evidence: `ok: 40 张模板 + 9 副官方牌组通过检查`
- [x] T3 App 读清单(随 App 打包),牌组名按系统语言取 — owner: agent · verify: `deck_templates_json_test.dart`「App 按每种语言读出来的牌组就是数据里那一种」「坏数据不抛错」· done 2026-12-06
- [x] T4 首次发牌组改为按清单播种;缺卡跳过、整副缺卡不发、全发不出来给一副兜底牌组;已有牌组的用户不动 — owner: agent · verify: `seed_default_decks_usecase_test.dart` 6 条 · done 2026-12-06
- [x] T5 去掉旧的三个默认牌组名文案,新增兜底牌组名(四语);delta 规格 — owner: agent · verify: 文案表一致性测试、`spec_tool.py check-delta` · done 2026-12-06
- [ ] T12 播种时记下每副牌组来自哪副官方牌组,不写死名字;没改过名的牌组按当前语言显示官方名(兜底牌组同理),用户改名后原样显示、不再随语言变 — owner: agent · verify: 播种测试补「换语言后名字跟着变」「改名后不再变」「只改了卡、没改名仍跟着变」;delta 已更新(2026-12-06)
- [ ] T13 测试版用户已有的播种牌组补记来源:名字与某副官方牌组在任一语言下完全一致才补,对不上的不动,内容一律不改 — owner: agent · after: T12 · verify: 测试覆盖「中文名对上」「日文名对上」「改过名对不上」

## M2 · 用户确认
- [ ] T6 过目 9 副牌组的名字(四种语言)与组成、播种哪几副;要改直接改 `firestore/deck_templates.json`(改完跑 T2 的检查)— owner: me
- [ ] T7 新账号在模拟器 / 真机上走一遍:第一次进房间手里是「随手动一动」的五张,牌组列表里有五副 — owner: me · after: 新卡数据已部署(`add-card-tags` T9)
- [ ] T8 日文、繁中、英文牌组名请母语者校对 — owner: me

## M3 · 之后
- [ ] T9 官方牌组的浏览 / 使用 / 复制入口 — owner: agent · 2026-12-06 转到 [`redesign-deck-flows`](../redesign-deck-flows/proposal.md)(官方牌组放在牌库「牌组」段下半部分,用户定)
- [ ] T10 清单是否搬到线上(不发版就能改)— owner: me 决定 · after: T9 的方案
- [ ] T11 首次进入按场景提问后发牌组;今日推荐按时段 — 各自另立 change
