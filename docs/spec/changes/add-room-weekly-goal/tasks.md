# Tasks: add-room-weekly-goal

## Now
2026-12-11:种子版本合进 main(`79215ee`),规则与云函数由 CI 部署成功,打进 1.0.0 (16) 上传 TestFlight。
下一步在用户:在 (16) 上真机试。(T11)
没验证的:只有单测与模拟器测试,没有在真机上、也没有用两个账号看过灯串变亮;房间主页面里的接线没有自动化测试。

## M1 · 服务端
- [x] T1 `functions/src/room_week/logic.ts`:配置解析、活跃人数、`applyBulb`(三段、每天上限、晚来的人、金色周)— owner: agent · verify: `npm test` · done 2026-12-11
  - evidence: `functions/test/room_week.test.ts`「灯串配置」「本周活跃人数」「点灯」共 11 项
- [x] T2 `functions/src/room_week/handler.ts` + 接进 `workoutSummary` — owner: agent · after: T1 · verify: `npm run test:emu` · done 2026-12-11
  - evidence: `functions/test/room_week.emu.test.ts`「点灯」7 项(每个房间各点一个、去重、按房主时区切周、不在房间 / 人太多不点、第 1 段发汗滴只发一次、新的一周带上金色周、账号已删不发)
- [x] T3 `firestore.rules`:`rooms/{roomId}/weeks` 成员可读、谁都不能写 — owner: agent · verify: `npm run test:emu` · done 2026-12-11
  - evidence: `functions/test/rules.emu.test.ts`「房间的本周灯串」2 项

## M2 · 客户端
- [x] T4 `lib/features/room_week/` domain / data / provider — owner: agent · verify: 单测 · done 2026-12-11
  - evidence: `test/features/room_week/room_week_test.dart`「RoomWeek.fromMap」「splitRoomWeeks」「garlandOf」共 12 项
- [x] T5 灯串组件、房间页顶部的灯串、说明面板(分段、明信片、贴纸)— owner: agent · after: T4 · verify: widget test · done 2026-12-11
  - evidence: 同上文件「WeekGarland」「RoomWeekGarlandView」「RoomWeekSheetView」共 8 项(含小屏大字不溢出)
- [x] T6 token:`size.garland*`、`size.weekSticker`、`decor.garland*` — owner: agent · done 2026-12-11
- [x] T7 文案四语(`@_ROOM_WEEK` 17 键)— owner: agent · verify: `arb_consistency_test` · done 2026-12-11
- [x] T8 明信片分享的埋点来源 `week_postcard` 登记 — owner: agent · done 2026-12-11

## M3 · 上线
- [x] T9 确认 `firestore.rules` 的改动 — owner: me · after: T3 · verify: 用户回复 · done 2026-12-11
  - evidence: 规则改动贴在对话里,用户回复「确认,继续」
- [x] T10 合进 main 并推送(规则与云函数由 CI 部署)— owner: agent · after: T9 · done 2026-12-11
  - evidence: `79215ee`;`deploy-rules.yml`、`deploy-functions.yml` success;1.0.0 (16) 已上传 TestFlight
- [ ] T11 真机试:做一张卡看灯串亮一盏;两个账号看到对方的颜色;周一看明信片 — owner: me · after: T10

## 以后
- [ ] T12 账号删除时清掉周文档里的 uid(服务端)— owner: agent
- [ ] T13 本周卡 — owner: agent · 等用户定要不要
- [ ] T14 明信片存成图片、成员合影 — owner: agent
