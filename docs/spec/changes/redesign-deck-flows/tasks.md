# Tasks: redesign-deck-flows

## Now
2026-12-06:M1–M3 与埋点(T14)的 agent 任务全部完成(和 `add-official-decks` T12 一起),编辑官方牌组改为「复制并编辑」不再确认(用户);自查 + 独立审查后修了 9 处(见 T11 / T12 / T9 下的记录);`fvm flutter analyze` 无问题、`fvm flutter test` 768 条全部通过、rules 模拟器测试通过。2026-12-06 用户确认 rules diff,已提交并推送 main(`bdb75ae`),rules 已由 CI 部署成功;1.0.0 (9) 已上传 TestFlight(内部组,`0cae7ce`)。几条 Open questions 由 agent 定下默认(见 proposal Decisions,用户可推翻)。
下一步在用户:模拟器 / 真机走一遍(T15);新文案校对(T16);官方牌组场景分组(T17);上线后登记 GA4 维度(T18)。

## M1 · 数据与手牌(和 add-official-decks T12 同一批)
- [x] T1 delta 与 design — owner: agent · verify: `spec_tool.py check-delta` 通过 · done 2026-12-06
  - evidence: `spec_tool.py check-delta docs/spec/changes/redesign-deck-flows/specs/decks/spec.md` exit 0
- [x] T2 手牌可以指向官方牌组(`official:<id>`)、解析顺序、新用户不写任何东西、兜底牌组 — owner: agent · verify: `playable_deck_test.dart`、`deck_flow_usecases_test.dart` · done 2026-12-06
  - evidence: `test/features/action/domain/playable_deck_test.dart`(解析顺序 6 条、引用解析、默认官方牌组)、`test/features/action/usecase/deck_flow_usecases_test.dart` 的 EnsureFallbackDeckUsecase 4 条与「新建牌组不抢手牌」2 条
- [x] T3 我的牌组记来源与是否改过名(两个可选键)、显示名与编号、改名规则 — owner: agent · verify: `deck_display_name_test.dart`、`deck_flow_usecases_test.dart` · done 2026-12-06
  - evidence: `deck_display_name_test.dart`(官方名、改过名、编号、来源下架)、`deck_flow_usecases_test.dart` 的 CopyDeckUsecase 5 条 / RenameDeckUsecase 2 条
- [x] T4 rules 允许 `officialDeckId` / `nameEdited` 两个可选键 + 模拟器测试 — owner: agent · verify: `functions/test/rules.emu.test.ts` 新增用例(要 Java) · done 2026-12-06
  - evidence: `cd functions && npm run test:emu` → 39 passed(新增 decks 4 条:旧形状、带来源与改名标记、空 / 非字符串来源与非布尔被拒、多字段与替别人写被拒)
- [x] T5 过目 rules diff(design.md §2),同意后随 push main 由 CI 部署 — owner: me · after: T4 · done 2026-12-06
  - evidence: 用户确认后推送 `bdb75ae`;CI「Deploy Firestore Rules」run 47651458065 success

## M2 · 牌库与详情
- [x] T6 牌组段:我的(含空状态)+ 官方区(名字、性格一行、张数、使用中)— owner: agent · verify: `deck_list_body_test.dart` · done 2026-12-06
  - evidence: `deck_list_body_test.dart` 7 条(两段顺序、空状态、官方也能「使用中」、只有我的有菜单、showCreate)
- [x] T7 卡牌段来源筛选(全部 / 官方 / 我做的,与场景叠加)— owner: agent · verify: `card_source_filter_test.dart`、`library_tab_body_test.dart` · done 2026-12-06
  - evidence: `deck_rules_test.dart`「cardsMatchingSource」、`deck_flow_widgets_test.dart`「牌库来源筛选」2 条;与场景筛选叠加(`LibraryTabBody` 先来源后场景)
- [x] T8 牌组详情两种状态(我的 / 官方)、用这副、复制并编辑(原「复制成我的」)、删除后手牌顺移 — owner: agent · verify: widget test · done 2026-12-06
  - evidence: `test/features/action/presentation/view/deck_flows_test.dart`:官方详情「用这副」不复制、「复制成我的」记来源进组牌页、删除最后一副正在用的牌组后手牌换成默认官方牌组
  - 2026-12-06 改(用户):编辑官方牌组不再确认,官方详情与房间弹层的入口都写「复制并编辑」;`deck_flows_test.dart`「编辑官方牌组不再确认」、`deck_flow_widgets_test.dart`「正在用的是官方牌组时…复制并编辑」
- [x] T9 新建牌组先选起点(官方 / 空白 / 复制当前手牌),默认名「我的牌组 N」— owner: agent · verify: `nextDefaultDeckNumber` 单测 + widget test · done 2026-12-06
  - evidence: `deck_display_name_test.dart`「nextDefaultDeckNumber」2 条、`deck_flows_test.dart`「新建牌组 → 空白」「→ 从官方牌组」
  - 2026-12-06 agent 定(审查发现):「复制当前手牌」复制自己的牌组时手牌不换,只有复制正在用的官方牌组才接替(delta「复制当前手牌」场景补了一句);`deck_flow_usecases_test.dart`「复制自己的手牌 → 手牌不变」
- [x] T10 卡片详情:勾选我的牌组、新建一副并加入、收录它的官方牌组、从手牌拿掉 — owner: agent · verify: widget test · done 2026-12-06
  - evidence: `deck_flows_test.dart`「卡片详情:勾选…」「从手牌打开:可以…拿掉」「手牌是官方牌组时…没有拿掉」

## M3 · 组牌页与房间
- [x] T11 组牌页(取代加卡弹层):卡位拖动 / 点掉、实时统计、牌库筛选、点加点掉、长按看详情、撤销、失败恢复 — owner: agent · verify: widget test · done 2026-12-06
  - evidence: `deck_flows_test.dart`「组牌页:点加点掉、撤销」「保存失败 → 退回保存前的样子」;旧的加卡弹层 `deck_add_cards_sheet_view.dart` 已删除
  - 2026-12-06 自查修了两处:上一次保存还没回来就点「完成」,排在后面的改动会丢(离开时补发);离开后「撤销」提示还留在上一页、点了没反应(离开时收起)。`deck_flows_test.dart`「上一次保存还没回来就点完成…」
  - 2026-12-06 独立审查(子代理,用慢仓库复现)后又修了:①「复制并编辑」/「新建牌组」进组牌页后,列表还在重读、旧列表里没有新牌组,组牌页当成被删自己关掉(且第一下改动不存)——重读中不判「被删」,保存前等列表读完;② 从手牌「拿掉」连点或保存中划掉面板,会关到下面的页面——防连点、只关自己;③ 牌组详情盖在别的页面上时删除,会连下面那页一起关——`DeckFlows.leaveMissingDeckPage`;④ 连点「复制并编辑」/「新建一副并加入」建出两副——建 / 复制牌组同一时间只跑一次;⑤ 组牌页保存中长按看详情,在详情里改会盖掉刚才的改动——等保存落地再打开,之后服务端的变化在本地没有待存改动时自动跟上;⑥ 组牌页改名会把旧的卡写回——改名带本地最新的卡。`deck_flows_test.dart`「读写像真机一样慢」5 条
- [x] T12 房间换牌组弹层:正在用(编辑 / 详情)、最近 3 副(本机)、全部牌组两部分;长按手牌看卡片详情 — owner: agent · verify: `deck_flow_widgets_test.dart`、`deck_flow_usecases_test.dart` · done 2026-12-06
  - evidence: `deck_flow_widgets_test.dart`「DeckPopover」2 条、「长按手牌里的卡回传这张卡」;`SwitchActiveDeckUsecase` 3 条(最近用过、写失败不挡、未登录不记)
  - 2026-12-06 自查补:冷启动时手牌要等存下来的手牌引用读到再解析,不再先闪一下默认官方牌组;`test/features/action/provider/active_deck_provider_test.dart` 2 条
- [x] T13 四语文案、`flutter analyze`、全量测试 — owner: agent · verify: `fvm flutter test` · done 2026-12-06
  - evidence: 新文案 46 条四语齐全(`fvm flutter gen-l10n`),去掉旧加卡弹层 / 旧卡片详情的 21 条无用文案;`fvm flutter analyze` No issues;`fvm flutter test` 全部通过(709 条)

  - 2026-12-06 补:`deck_flows_layout_test.dart`——新页面(我的 / 官方牌组详情、组牌页、牌库两段、新建牌组两页、卡片详情、全部牌组、换牌组弹层)在 375×667 与 430×932、系统字体 1.3 倍、中 / 英 / 日三种语言下不溢出(48 条;拉丁字母用 App 自带的 Space Grotesk 量宽度)
## M4 · 之后 / 用户
- [x] T14 埋点:用官方牌组、从房间进组牌、新建起点、组牌改动 — 先登记 `docs/analytics/events.md` 给用户过目再接 — owner: agent → me(过目)· done 2026-12-06
  - 2026-12-06 草案已登记(「牌组」一节:必要 4 个 + `card_started` 加 `hand_kind`,可选 5 个),用户过目通过(「The event could start」),全部接上
  - evidence: `deck_flows_test.dart` 各用例检查记下的事件与参数(`deck_set_as_hand` / `deck_created` / `deck_builder_opened` / `deck_builder_closed` / `deck_card_toggled` / `card_detail_opened` / `deck_deleted`);`card_started.hand_kind`、`deck_switcher_opened` 只经 analyze,没有单测;`library_source_filtered` 见 `deck_flows_test.dart`「牌库来源筛选…」
- [ ] T18 上线后在 Firebase console → Analytics → 自定义定义 登记新维度 `deck_kind`、`official_deck_id`、`start`、`hand_kind` — owner: me · after: 1.0.0 (9) 上线
  - 2026-12-10:和 `add-launch-analytics` T10 一起登,步骤见 [docs/analytics/ga4_setup.md](../../../analytics/ga4_setup.md)
- [ ] T15 模拟器 / 真机走一遍:新账号(手牌是「随手动一动」、我的牌组为空)、用官方牌组、编辑时复制、组牌撤销、房间两步改手牌 — owner: me · after: M1–M3
  - 2026-12-06 agent:模拟器 debug 包能编译安装(`fvm flutter build ios --simulator --debug --dart-define-from-file=.env`,第一次因 SPM 生成包的最低版本报错、重跑即过),但停在登录页,agent 不登录正式环境,所以界面走查留给用户;布局另由 `deck_flows_layout_test.dart` 覆盖
- [ ] T16 新文案的日文 / 繁中 / 英文校对(并入 launch_plan N4)— owner: me
- [ ] T17 官方牌组的场景分组(工位 / 在家 / 睡前…)随牌组内容细化一起定;定了再把官方区分组 — owner: me 决定
