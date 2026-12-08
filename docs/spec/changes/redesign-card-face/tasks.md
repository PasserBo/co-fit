# Tasks: redesign-card-face

## Now
2026-12-09:用户「L6 我检查过了,不用改」:T8 真机看新卡面完成,不改。
2026-12-06:四处卡面(牌库小卡、详情大卡、创建预览、手牌小卡)都已换成姿势卡,测试通过,用英文界面渲染图自查过(390 宽字号 1.0 / 1.3、375 宽字号 1.3 的聚焦手牌、40 张卡的总览);2026-12-06 已推送 main(`f2eeb09`),**未在模拟器或真机上跑过**。下一步在用户:真机看(T8)。卡背与翻牌动画没做(T11)。

## M1 · 卡面
- [x] T1 小人定格姿势组件(取动作里最有代表性的一刻,静态)与四个类型的花色图形;新增尺寸 token `size.cardSuit` — owner: agent · verify: 单测 · done 2026-12-06
- [x] T2 牌库小卡:花色 + 时长、姿势、名称、底行「量 · 来源」+ 场景图标(新增尺寸 token `size.cardSceneIcon`,三个图标并排时「15 reps」不被挤成省略号)— owner: agent · verify: `action_card_test.dart`;40 张卡的渲染图 · done 2026-12-06
- [x] T3 详情大卡与创建预览:花色 + 类型名、姿势(详情里会动)、名称、「时长 · 强度」、量;来源徽章在顶行右侧(大卡从 120 加宽到 160 才放得下类型名 + 徽章);详情列出场景标签 — owner: agent · verify: `card_face_preview_test.dart` · done 2026-12-06
- [x] T4 手牌小卡:姿势 + 名称 + 时长,小人随可用高度缩放 — owner: agent · verify: `card_fan_test.dart`;375 宽、字号 1.3 的渲染图不溢出 · done 2026-12-06
- [x] T5 时长如实显示(卡面、牌组详情、加卡列表)— owner: agent · verify: `action_card_test.dart`「不满一分钟和 90 秒按秒写」· done 2026-12-06
- [x] T6 组件预览工具(`lib/widgetbook/`)里的卡片样例补上动作与标签 — owner: agent · verify: analyze · done 2026-12-06
- [x] T7 文档:`docs/ui_overhaul/STATUS.md` 登记新卡面、种子版花色与图标、没做的卡背 — owner: agent · done 2026-12-06
- [x] T7b 自建卡的动作选择器:动作从 12 个变成 39 个,改成懒加载,屏幕外的分组不跑动画 — owner: agent · verify: `motion_picker_sheet_test.dart` 3 条 · done 2026-12-06

## M2 · 用户确认
- [x] T8 真机看新卡面:牌库、详情、创建卡片、手牌(收起与聚焦),四种语言各看一眼;小屏(iPhone SE)+ 大字号 — owner: me · done 2026-12-09(用户确认,不改)
- [ ] T9 花色图形与场景图标是否请设计出一版 — owner: me
- [ ] T10 商店截图用新卡面重拍(上线计划 N6)— owner: me · after: T8

## M3 · 之后(不在首发范围)
- [ ] T11 卡背图案与打出时的翻牌动画 — owner: agent · 需要设计
- [ ] T12 今日推荐模块的时长改为如实显示 — owner: agent
