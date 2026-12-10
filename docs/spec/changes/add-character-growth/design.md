# Design: add-character-growth(种子版本)

第二期的三个 change(本 change、`add-card-mastery`、`add-character-page`)共用的数据与接线都写在这里。分支 `claude/growth-loop`,没有设计稿,视觉是种子版本。

## 1. 成长点从哪来

`users/{uid}/stats/summary.growthPoints`(`add-workout-streak` 的服务端汇总,已经在算:每张计入的卡 +1,一起做再 +1,只增不减)。本 change 不新增任何服务端数据。

## 2. 阶段是内容(客户端算)

`lib/features/growth/domain/growth_config.dart`,Remote Config **客户端**字符串参数 `growth_stages`(JSON),空 = 内置默认:

```json
{"thresholds": [0, 4, 30, 120, 360], "starEvery": 150}
```

- `growthProgressOf(points, config)` → 第几阶段(1 起)、几颗星、到下一阶(或下一颗星)还差多少、这一段的进度。
- 阶段数 = `thresholds` 的长度;门槛必须从 0 开始严格递增,否则整份用默认值。
- 阶段的名字是文案(按阶段序号取,`growth_texts.dart`),超出文案数量的阶段只写「阶段 N」。
- 服务端不知道阶段:改门槛不发版,也不动数据。

## 3. 派别

`factionOf(typeCounts)`:累计不到 5 张不给派别;某一类占到 40% 以上且是最多的 → 那一类的派别;否则均衡派。只描述,不评判。

## 4. 形象(`AvatarLook`)与同步

`lib/features/avatar/domain/entity/avatar_look.dart`:

| 字段 | 含义 |
|---|---|
| `bodyColor` | 身体色的键(见 §5);null = 默认白 |
| `stage` | 成长阶段(1 起) |
| `stars` | 星数 |
| `badge` | 胸前徽记 = 最常做的类型(`actionKey` 原文);阶段 3 起才有 |

- 自己的形象 `ownAvatarLookProvider`(growth)= 资料里的身体色 + 由汇总算出的阶段 / 星 / 徽记。
- 同步给房间里的人:在线状态的 `data` 多一个可选键 `avatar`(上表的 map)。`RoomPresenceMember` 解析成 `look`;旧版本不发这个键 = 默认形象,旧版本收到也忽略。
- 接线:growth 把算出来的形象写进 room 的 `ownAvatarLookStateProvider`(与 `ownActivityStatusProvider` 同一个模式:firestore 层只读 room 的 provider),变了就 `reassertPresence()`。
- 朋友的阶段由对方自己上报,可以伪造;只是外观,不做校验。

## 5. 身体色

- 存在资料文档 `users/{uid}.avatarConfig.bodyColor`(规则里 `avatarConfig` 本来就是任意 map,**不改规则**)。
- 键只加不改:`white`(默认)/ `coral` / `sun` / `sky` / `mint` / `lilac`;色值在 theme 层 `CoFitAvatarColors`(token 组 `avatar.body.*`,薄荷与丁香是新色值,seed v1)。不认识的键 = 白。
- 不提供 lime 系:lime 是「运动中」的描边色,也是自己小人的描边色。
- 在小人页「外观」里选(`BodyColorSheet`),点了立即保存;保存失败提示并退回。

## 6. 运动状态的显示(#6c:从身体变色改为描边)

按 `avatar_bean_spec.md` §4,只改 `AvatarBubble._resolveAppearance`:

| | 身体 | 描边 | 光圈 | 整体透明度 |
|---|---|---|---|---|
| 自己 | 自己的身体色 | lime @90 常亮 | 运动中 类型色 / 暂停 amber / 待机 lime | 不变 |
| 朋友 · 运动中 | TA 的身体色 | lime | 类型色 @28 | 1 |
| 朋友 · 暂停 | TA 的身体色 | amber | amber @25 | 暂停动作自带的 0.75 |
| 朋友 · 挂机 | TA 的身体色 | 无 | 身体色 @18 | 0.70 |
| 离线 | 灰 | 无 | 无 | 0.70(不变) |

名字下面那行状态文字的颜色不变(运动中 lime / 暂停 amber / 挂机灰)。

## 7. 阶段的种子视觉(画在 `RigAvatarPainter` 里,数据在 `AvatarAppearance.growth`)

| 阶段 | 画法 |
|---|---|
| 1 | 现状:脚下一个实心光圈 |
| 2 | 光圈外多一道细环 |
| 3 | + 胸前徽记:最常做的类型的花色(菱形 / 三角 / 圆 / 叶形,与卡面花色同一套形状) |
| 4 | 外环变成带纹样的环(虚线) |
| 5 | 纹样环加粗加亮 |
| 星 | 环的前沿排小圆点,最多画 5 颗,更多的只在小人页用数字写 |

都在脚下与胸前,不动头顶、不改体形。等设计出图后只换这几段画法。

## 8. 小人页(`add-character-page`)

- 导航第三个槽位的页面换成 `CharacterPageView`(`lib/features/growth/presentation/view/`):昵称 + 大号小人(当前形象)+ 阶段名与进度条 + 派别;今日进度与连胜(复用现有摘要组件);三行入口:外观 / 图鉴 N/M / 运动记录;右上角齿轮进「设置」。
- 「设置」= 原来的「我的」页内容(`MyPageView(asSettings: true)`):去掉三个统计格与「运动」分组,其余原样,外面套一个带返回的标题栏。
- 图鉴 N/M:N = `card_stats` 里做过的、且现在认识的卡;M = 现在可用的卡的总数。这一版只是一个数,不可点。

## 9. 卡牌熟练度(`add-card-mastery`)

- 数据:`users/{uid}/card_stats/{templateId}.counted`(服务端已经在写)。`workout_stats` 加 `CardStat` 与 `watchCardStats`。
- 档位是内容:Remote Config 客户端字符串参数 `mastery_tiers`,空 = `{"thresholds": [3, 10, 25, 60]}`(顺手 / 拿手 / 招牌 / 闪光)。`masteryOf(count, config)` → 档位、到下一档还差几次、这一档内的进度。
- 这一版的界面:牌库卡片下方三个进度点(到下一档的进度,不写总数);卡片详情里「我和这张卡」一段(档位名、做过几次、再几次到下一档、第一次是哪天、一起做过几次)。
- 卡面随档位变化(边框染色、破框、会动、闪光)这一版**没做**:卡面是 `redesign-card-face` 的种子版本,等它定稿再叠档位效果。

## 10. 2026-12-11 补上的三件事

**升阶时别人也看得到**:没有加新的房间消息。`AvatarLook` 多一个可选的 `levelUpAt`(这次打开 App 以来最近一次升阶的时刻,毫秒),随在线状态的 `avatar` 一起发。`OwnLevelUpNotifier`(growth)看个人运动汇总:前后两份汇总都在、阶段或星数变多 → 记下此刻(汇总第一次读到不算)。看的一方在 `AvatarBubble` 里比较同一个小人前后两次的 `levelUpAt`:换了新值、对方前后都在线、而且和本机时间相差不到 2 分钟(`motion.levelUpFreshness`)→ 头顶冒一个庆祝记号,和加油的表情同一个位置同一种动法,有加油时让给加油。一出现就带着记号的小人(我后进房间、对方离线变在线)不庆祝。旧版本不发也不认这个键。

**习惯动作**:`habitMotionOf`(`growth/domain/habit.dart`)= 阶段 ≥ 2 时,`card_stats` 里 `total` 最多、而且现在认识并带动作的那张卡的动作 id(次数相同取最近做的)。它是 `AvatarLook.habit`,由发出的人决定有没有;看的人不认识这个动作就不做。播放:`AvatarMotionState.habit`——`AvatarMotionSequencer.playHabit` 只在待机时开始,渲染器把这个循环动作播几遍(凑到 `motion.habitPlay` 3.6 秒左右,1–3 遍)后回调,回到待机;业务状态变化、上台 / 下台都立即让路。`AvatarBubble` 每隔 `motion.habitInterval`(24 秒)+ 按相位错开的最多 18 秒触发一次,到点时不在待机就跳过。配色上它和待机一样(没有状态描边,朋友仍是变淡的)。这一版是**原大小的动作做一小会儿**,不是缩小的「迷你版」;小人页上的大号小人不做,只多一行「习惯动作:深蹲」。

**首次选色**:新用户在起名字的页面(`OnboardingPageView`)直接选,`CompleteOnboardingUsecase.execute(bodyColor:)` 写进 `avatarConfig.bodyColor`(不选也写下默认的 `white`:他看到过了)。老用户:资料里没有 `bodyColor` 键 = 没选过(`hasChosenBodyColorProvider`),小人页「外观」一行的值换成「选一个颜色」并用主色;这时选白色也会保存。没有弹窗、没有按设备记的「提示过了」(用户的偏好:引导靠已有元素自身的状态变化)。

## 11. 没做的

招牌动作(用户自选,依赖卡牌熟练度的「招牌」档)、卡面的档位效果、图鉴页面;习惯动作的「迷你版」画法与小人页上的演示。
