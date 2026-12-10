# Tasks: add-character-page

## Now
2026-12-10:种子版本的 agent 任务(T1–T5)完成,在分支 `claude/growth-loop` 上。
2026-12-11:用户 2026-12-11 真机(分支的 release 包)试过后:「全都试过了,挺不错的」。提案里的五个问题没有逐条回答,先按现在的默认做法保留(T6 仍开着:小人叫什么、导航标签)。
没验证的:没有在模拟器 / 真机上看过;运动记录的时间线没有搬进小人页(只是一行入口)。

## M1 · 种子版本
- [x] T1 `CharacterPageView`:昵称、小人、阶段与进度、派别、今日进度与连胜、外观 / 图鉴数 / 运动记录三行入口、设置入口 — owner: agent · verify: widget test + 渲染图 · done 2026-12-10
  - evidence: `growth_views_test.dart`「自己的形象与小人页」8 项、「CharacterHero」3 项;渲染图 `3_character_page.png`
- [x] T2 设置页:`MyPageView(asSettings: true)` 套标题栏;去掉统计格与「运动」分组 — owner: agent · verify: 现有 my_page 测试 + 新用例 · done 2026-12-10
  - evidence: `growth_views_test.dart`「设置」2 项;原 `my_page_body_test.dart` 不回归;渲染图 `4_settings.png`。设置在同一个导航位置里换内容(不是压栈的页面),所以退出登录 / 删除账号的流程没有变
- [x] T3 导航第三个槽位换成小人页 — owner: agent · after: T1, T2 · verify: 全量测试 · done 2026-12-10
  - evidence: `auth_gate_page.dart` 第三个页面换成 `CharacterTabView`;全量测试通过。`CharacterTabView` 的切换(齿轮 ↔ 关闭)本身没有自动化测试
- [x] T4 文案四语 — owner: agent · done 2026-12-10
  - evidence: 见 add-character-growth T7
- [x] T5 全量 analyze + test — owner: agent · done 2026-12-10
  - evidence: 见 add-character-growth T8

## M2 · 用户
- [ ] T6 看分支:拆分后的小人页与设置;回答提案里的五个问题(导航、叫什么、放什么、入口、牌库归属)— owner: me · verify: 用户回复
