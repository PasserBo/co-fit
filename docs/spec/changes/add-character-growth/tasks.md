# Tasks: add-character-growth

## Now
2026-12-10:种子版本的 agent 任务(T1–T8)完成,在分支 `claude/growth-loop` 上;T9–T11 没做(习惯动作、别人看到的升阶庆祝、首次选色引导)。
2026-12-11(之后):T9–T11 写完,在分支 `claude/growth-habits` 上(从 main 开出),全量 analyze 无问题、测试 1170 项通过;没有在真机上看过。下一步在用户(T14):看这三项的效果。
2026-12-11:用户 2026-12-11 真机(分支的 release 包)试过后:「全都试过了,挺不错的」(T12)。下一步:把分支合进 main(用户决定何时);之后是 T9–T11。
没验证的:没有在模拟器 / 真机上跑过;两台设备之间形象的同步(对方看到我的身体色与阶段)只有解析的单测;46px 下阶段之间的区别只看过渲染图(外环与虚线看得出,星和徽记很小)。

## M1 · 成长与形象
- [x] T1 `growth/domain`:阶段配置与 `growthProgressOf`、派别 `factionOf` — owner: agent · verify: 单测 · done 2026-12-10
  - evidence: `test/features/growth/growth_domain_test.dart`:配置解析 3 项、`growthProgressOf` 5 项、派别 4 项
- [x] T2 `AvatarLook`;在线状态带 `avatar`;`RoomPresenceMember.look` — owner: agent · verify: 单测 · done 2026-12-10
  - evidence: 同文件「AvatarLook」3 项(写出 / 读回 / 在线名单解析);`AblyRuntimeNotifier._presenceData` 带 `avatar`(没有自动化测试,读代码)
- [x] T3 身体色:键与色值(token `avatar.body.*`)、资料里的 `avatarConfig.bodyColor`、选色面板 — owner: agent · verify: 单测 + widget test · done 2026-12-10
  - evidence: 同文件「身体色」1 项;`growth_views_test.dart`「BodyColorSheet」2 项、小人页里选色 / 选同色不保存 / 保存失败 3 项;token `avatar.body.*`、`color.mint.300`、`color.lilac.300`
- [x] T4 运动状态改用描边(`AvatarBubble`),朋友用自己的身体色 — owner: agent · after: T2, T3 · verify: widget test + 渲染图 · done 2026-12-10
  - evidence: `growth_views_test.dart`「小人气泡:身体色与运动状态(描边)」7 项(朋友运动中 / 挂机 / 暂停 / 默认白 / 自己 / 离线 / 阶段记号);渲染图 `1_room_status_and_colors.png`
- [x] T5 阶段的种子视觉(外环 / 纹样 / 徽记 / 星)— owner: agent · after: T2 · verify: 渲染图 · done 2026-12-10
  - evidence: `growth_views_test.dart`「成长的记号画得出来」;渲染图 `2_growth_stages.png`(朋友大小与自己大小、6 个阶段)
- [x] T6 自己的形象同步到房间(`ownAvatarLookProvider` → presence)+ 升阶提示 — owner: agent · after: T1, T2 · verify: 单测 · done 2026-12-10
  - evidence: `growth_views_test.dart` 小人页用例里断言 `ownAvatarLookProvider`(阶段、徽记、身体色、不认识的颜色);房间页里「形象变了就重申在线状态」「升阶提示」两处监听没有自动化测试
- [x] T7 文案四语、`growth_stages` 参数 — owner: agent · done 2026-12-10
  - evidence: 四个 arb 的 `@_GROWTH`(26 键)、`@_CHARACTER`(5 键)、`@_MASTERY`(11 键);`FeatureFlags.growthStages` / `masteryTiers`
- [x] T8 全量 analyze + test — owner: agent · done 2026-12-10
  - evidence: 2026-12-10:`fvm flutter analyze` No issues;`fvm flutter test` 1139 项通过

## M2 · 第一版之后补上的
- [x] T9 习惯动作(阶段 2 起,待机时偶尔做最常做的动作)— owner: agent · verify: 单测 + widget test · done 2026-12-11
  - evidence: `test/features/growth/growth_habit_levelup_test.dart`:`habitMotionOf` 4 项、编排 6 项、渲染播够遍数 1 项、气泡 5 项;`growth_views_test.dart`「习惯动作:阶段够了以后…」「第 1 阶段没有习惯动作」。没有在真机 / 两台设备上看过
- [x] T10 升阶时房间里其他人看到的庆祝 — owner: agent · verify: 单测 + widget test · done 2026-12-11
  - evidence: 同文件「小人气泡:升阶的庆祝」5 项、「自己的升阶记号」3 项、「AvatarLook:习惯动作与升阶记号」。没有用两个账号实机看过
- [x] T11 首次进入的选色引导 — owner: agent · verify: widget test · done 2026-12-11
  - evidence: `onboarding_page_view_test.dart`「首次进入时选身体色」3 项;`growth_views_test.dart`「还没选过颜色:外观这一行自己提醒;选白色也算选过」「选了和现在一样的颜色:不保存」

## M3 · 用户
- [x] T12 看分支上的渲染图 / 跑一下:描边表示状态是否可以接受、6 种身体色、阶段的种子视觉、阶段名 — owner: me · verify: 用户回复 · done 2026-12-11
  - evidence: 用户 2026-12-11 真机(分支的 release 包)试过后:「全都试过了,挺不错的」;阶段名没有单独谈,仍是暂定
- [ ] T14 真机看补上的三项:习惯动作的频率与时长、升阶庆祝(两个账号同在一个房间)、起名字页的选色与小人页「外观」的提醒 — owner: me · verify: 用户回复
- [ ] T13 `growth_stages` 可选:Remote Config(客户端)新建字符串参数改门槛;不建用内置默认 — owner: me
