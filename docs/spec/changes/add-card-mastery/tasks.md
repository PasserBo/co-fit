# Tasks: add-card-mastery

## Now
2026-12-10:种子版本的 agent 任务(T1–T6)完成,在分支 `claude/growth-loop` 上。卡面的档位效果(T7)没做。
2026-12-11:用户 2026-12-11 真机(分支的 release 包)试过后:「全都试过了,挺不错的」(T8)。下一步:随分支合进 main;卡面的档位效果(T7)等卡面定稿。
没验证的:没有在模拟器 / 真机上看过;每张卡的次数要等服务端汇总部署后才有数据。

## M1 · 种子版本
- [x] T1 `workout_stats`:`CardStat`、`watchCardStats`、provider — owner: agent · verify: 单测 · done 2026-12-10
  - evidence: `test/features/mastery/mastery_test.dart`「CardStat 与 provider」2 项
- [x] T2 `mastery/domain`:档位配置与 `masteryOf` — owner: agent · verify: 单测 · done 2026-12-10
  - evidence: 同文件:配置解析 2 项、`masteryOf` 5 项(含进度点不受浮点误差影响)
- [x] T3 牌库卡片下方的进度点 — owner: agent · after: T1, T2 · verify: widget test · done 2026-12-10
  - evidence: 同文件「MasteryDots」2 项;牌库页的接线(`LibraryTabBody.cardFooter`)靠现有牌库测试不回归 + 渲染图 `6_mastery.png`
- [x] T4 卡片详情「我和这张卡」— owner: agent · after: T1, T2 · verify: widget test · done 2026-12-10
  - evidence: 同文件「CardMasterySection」4 项;卡片详情里的接线靠现有详情测试不回归
- [x] T5 文案四语、`mastery_tiers` 参数 — owner: agent · done 2026-12-10
  - evidence: 见 add-character-growth T7
- [x] T6 全量 analyze + test — owner: agent · done 2026-12-10
  - evidence: 见 add-character-growth T8

## M2 · 之后
- [ ] T7 卡面的档位效果与升档动画(等 `redesign-card-face` 定稿)— owner: agent
- [x] T8 用户看分支:档位名、进度点的样子 — owner: me · verify: 用户回复 · done 2026-12-11
  - evidence: 用户 2026-12-11 真机(分支的 release 包)试过后:「全都试过了,挺不错的」
