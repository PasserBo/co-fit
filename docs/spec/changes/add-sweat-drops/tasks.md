# Tasks: add-sweat-drops

## Now
2026-12-11:种子版本合进 main(`79215ee`),规则与云函数由 CI 部署成功,打进 1.0.0 (16) 上传 TestFlight。
下一步在用户:在 (16) 上真机试。(T10)
没验证的:`sendGift` 只在模拟器里跑过,没有对线上调用过;老用户的补算没有在真实账号上看过;界面没在真机上看过。

## M1 · 服务端
- [x] T1 汇总里加 `sweatEarned`、形状版本 +1、配置加四个汗滴参数 — owner: agent · verify: `npm test` · done 2026-12-11
  - evidence: `functions/test/room_week.test.ts`「汗滴:一张卡挣多少」2 项;原有汇总测试全过(单测 97 项、模拟器 86 项)
- [x] T2 callable `sendGift` — owner: agent · verify: `npm run test:emu` · done 2026-12-11
  - evidence: `functions/test/room_week.emu.test.ts`「送小礼物」6 项(扣款与收件箱、一天一件、不够、参数 / 未登录 / 不同房间、被屏蔽、屏蔽了对方)
- [x] T3 `firestore.rules`:`users/{uid}/sweat_ledger` 本人可读可删、不可写;账号删除清理列表加它 — owner: agent · verify: `npm run test:emu` · done 2026-12-11
  - evidence: `rules.emu.test.ts` 的清理用例与「客户端不可写」用例都加了 `sweat_ledger` 与 `stats/wallet`

## M2 · 客户端
- [x] T4 `lib/features/sweat/`:钱包、余额、礼物配置、`sendGift` — owner: agent · verify: 单测 · done 2026-12-11
  - evidence: `test/features/sweat/sweat_test.dart`「汗滴余额」「小礼物的配置」「送小礼物的结果」共 9 项
- [x] T5 小人页的「汗滴」一行与面板;朋友面板里的小礼物;「你不在时」的礼物一句 — owner: agent · after: T4 · verify: widget test · done 2026-12-11
  - evidence: 同上文件「朋友面板里的小礼物」3 项、最后 1 项(面板与一句话)
- [x] T6 文案四语(`@_SWEAT` 14 键)— owner: agent · verify: `arb_consistency_test` · done 2026-12-11
- [x] T7 埋点 `gift_sent` 登记并接上 — owner: agent · done 2026-12-11
  - evidence: `AnalyticsEvents.giftSent` + `pGiftKey`,登记在 docs/analytics/events.md;在 `_sendGift` 成功后记(房间主页面没有自动化测试,靠读代码)

## M3 · 上线
- [x] T8 确认 `firestore.rules` 的改动 — owner: me · after: T3 · done 2026-12-11
  - evidence: 用户回复「确认,继续」
- [x] T9 合进 main 并推送(云函数由 CI 部署;新函数 `sendGift` 第一次部署)— owner: agent · after: T8 · done 2026-12-11
  - evidence: `deploy-functions.yml` success;函数列表里有 `sendGift`,未登录调用返回 401
- [ ] T10 真机试:做一张卡后小人页的汗滴变多;给另一个账号送一件,对方在「你不在时」里看到 — owner: me · after: T9

## 以后
- [ ] T11 货币的名字定下来后改四语文案 — owner: me
