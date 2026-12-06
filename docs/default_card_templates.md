# 默认卡片(card_templates)扩充提案(v0 · 2026-11-04 · 待决议)

> 状态:**2026-11-04 已落地为 SSOT**:`firestore/card_templates.json`(本文 §3 的 32 张)+ `tool/seed_card_templates.mjs` + `.github/workflows/deploy-card-templates.yml`。有 clip 的卡才填 `motionId`,其余按类型原型。与 [avatar_system_design.md](avatar_system_design.md) §4 配套:每张默认卡指定一个 `motionId`。
> 决议后:① 仓库内建立模板 SSOT 并走 CI 部署;② 按下表写入 Firestore;③ 调整首启种子牌组。
> **2026-12-06 更新(定位收到「运动零食」)**:官方卡 32 → 40 张(新增 8 张,见 §3b);每张卡都有专属动作(change `complete-motion-clips`);场景标签见 §2b;首启种子牌组改为官方牌组清单 `firestore/deck_templates.json`(§4);器械卡不下架,靠官方牌组主推运动零食。下文 §1–§3 的正文是 2026-11 的原始提案,数字以 JSON 为准。

---

## 1. 现状(代码事实)

- 默认卡只存在于 Firestore `card_templates`(rules:登录可读,客户端不可写),**仓库里没有任何副本、没有播种脚本**,目前靠 console 手填。本地无法读到线上到底有几张(firebase CLI 没有读文档命令),**扩充前请把线上现有模板清单贴给我**,或直接以本提案全量覆盖。
- 文档字段:`name`(string,简体中文卡名;旧版 App 只认它)、`names`(map,按语言取的卡名,见 §2a;2026-12-05 加)、`type`(自由字符串,`ActionType.fromRaw` 含 strength/cardio/core/flexibility 或 力量/有氧/核心/柔韧 即可归类)、`ablyActionId`(string)、`defaultDurationSec`(int)、`intensityBaseline{label}`(可选,label 含「慢/轻」→ 慢节奏、含「快/高」→ 快节奏)。
- 首启种子牌组 `SeedDefaultDecksUsecase` 按**下标**取卡(`cards[(i*2+j) % n]`),模板一多就会组出奇怪的牌组,需要改成按 id 指定。
- 自建卡表单的强度文案是「轻松 / 中等 / 挑战」,默认卡的 `intensityBaseline.label` 建议对齐这三个词(「轻松」命中「轻」→ 慢;「挑战」不含「快/高」→ 标准,见 §3 的 tempo 列)。

## 2. 模板 SSOT 与部署方式

与 firestore.rules 同一套路:**仓库是唯一事实源,push main 由 CI 用 service account 写入**,不本地 deploy。

- 文件:`firestore/card_templates.json`(数组,每项含 `id` + 字段),与 rules 并列。
- 脚本:`tool/seed_card_templates.mjs`(firebase-admin,`set(..., {merge:false})` 全量覆盖;不在 JSON 里的线上文档 → 删除,保证线上 = 仓库)。
- 工作流:`.github/workflows/deploy-card-templates.yml`,触发条件 `paths: ['firestore/card_templates.json']`,复用 `FIREBASE_SERVICE_ACCOUNT` secret。
- 客户端不变:仍是 `FirebaseActionTemplateRepository.getTemplateCards()` 一次性拉全表(32 张 ≈ 10KB,无需分页)。
- 新增可选字段:`motionId`(string,见 avatar 提案)、`equipment`(`none|dumbbell|mat|rope`,仅展示/筛选,不进入 enum)、`order`(int,牌库排序,现状按 Firestore 默认顺序不稳定)。rules `card_templates` 本来就是只读,不用改。

## 2a. 卡名的多语言(`names`,2026-12-05)

首发四种语言(英文 / 日文 / 简体中文 / 繁体中文,change `add-i18n`),官方卡的名字跟界面语言走。

- 每张卡多一个 `names`:`{"en": "...", "ja": "...", "zh-Hans": "...", "zh-Hant": "..."}`。键是 App 里 `AppLocale.tag` 的四种语言键,**只加不改**。
- 原来的 `name`(简体中文)**保留不动**:已发布的旧版 App 只认它。`names["zh-Hans"]` 必须与 `name` 相同。
- 种子脚本会检查:每张卡有 `names`、四个键都是非空字符串、`zh-Hans` 与 `name` 相同;不满足直接报错(指出哪张卡哪个键),不写线上。只检查不连线上:`node tool/seed_card_templates.mjs --validate-only`。
- App 读卡(`FirebaseActionTemplateRepository`)取名字的顺序:`names[当前语言]` → `names["en"]` → `name`。`names` 不存在或形状不对时用 `name`,不报错——线上数据还没更新、或以后新加的卡漏了某种语言,都不会坏。规则在 `lib/features/action/domain/official_card_name.dart`。
- 房间里别人打出的卡:事件里带的是对方语言的名字,本机按卡的 id 换成自己语言的名字(同一文件的 `localizedOfficialCardName`);找不到 id(对方的自建卡)就显示对方带来的原文。
- 运动记录存的是完成那一刻显示的卡名,之后换语言不改已有记录。
- 译名约定:英文用通用英文名,句首大写其余小写(Push-up、Glute bridge);日文用日本健身 App 常见的写法(スクワット、腕立て伏せ);繁中用台湾的说法(伏地挺身、棒式),不是简转繁。与界面文案表里 `motion*` 的动作名是同一个动作时叫法一致。
- 强度标签(`intensityBaseline.label`)和量的单位(`amounts[].unit`)**数据不变**,仍存简体中文值,App 显示时按语言换(`lib/features/action/presentation/card_prescription_text.dart`)。

## 2b. 场景标签(`tags`,2026-12-06,change `add-card-tags`)

为「运动零食」定位服务([positioning_product_expansion.md](positioning_product_expansion.md) §2.2–§2.3):用户选卡时想的是「我现在在哪、方不方便」,不是练哪块肌肉。

- 字段 `tags`:字符串数组,只能取 JSON 顶层 `tagVocabulary` 里的值,按词表顺序、不重复;一个标签都没有就写 `[]`(表示判断过,不是漏了)。
- 已发布的 App 不读这个字段,加上它不影响任何线上版本;App 读取与显示(牌库筛选、卡面图标、今日推荐)见 change `add-card-tags` 的 M3。
- 检查:`node tool/seed_card_templates.mjs --validate-only` 与 `test/features/action/data/card_templates_json_test.dart`。
- 加新标签:先在本节写判定标准,再改 `tagVocabulary` 和单测里固定的词表;**键只加不改**(以后界面文字按键走多语言,和卡名的语言键同理)。

### 判定标准

| 键 | 中文 | 算 | 不算 | 边界例子 |
|---|---|---|---|---|
| `quiet` | 安静 | 全程没有腾空(双脚同时离地)、不跺脚、没有重物落地,楼下和隔壁听不到 | 开合跳、高抬腿、波比跳、跳绳、滑冰步、原地跑 | 登山跑算(双脚不同时离地) |
| `desk` | 工位 | 在办公室就能做:站着或坐着,不用趴下、躺下、跪下;除了墙、椅子、桌子不需要别的东西;不用专门腾出一块空地 | 要垫子的、要哑铃 / 跳绳的、会跳的 | 靠墙静蹲算(办公室有墙);弓步蹲算(原地前后脚) |
| `no_sweat` | 不出汗 | 穿着上班的衣服做完不会出汗;目前与强度「轻松」完全重合 | 强度「中等」「挑战」的卡 | 原地踏步算(有氧但轻松) |
| `bed` | 床上 / 沙发 | 在床上或沙发上就能做:坐着、躺着或四点跪姿,不需要站立,也不需要硬地面支撑;强度轻松 | 站姿的;平板、下犬式这类要硬地面支撑的;强度不是轻松的 | 卷腹、仰卧举腿不算(强度中等) |
| `walk` | 走动 | 动作本身就是走或踏步(原地或真的走动),手机可以放进口袋 | 跑、跳 | 原地踏步算,原地跑不算 |

### 40 张卡的标注

合计:安静 34 · 工位 17 · 不出汗 17 · 床上 10 · 走动 3;一个标签都没有的 6 张(开合跳、原地跑、高抬腿、波比跳、跳绳、滑冰步)全是会跳的有氧卡。带 🆕 的是 2026-12-06 新增的卡。

| 类型 | 卡 | 安静 | 工位 | 不出汗 | 床上 | 走动 |
|---|---|---|---|---|---|---|
| 力量 | 深蹲 | ✓ | ✓ |   |   |   |
| 力量 | 弓步蹲 | ✓ | ✓ |   |   |   |
| 力量 | 俯卧撑 | ✓ |   |   |   |   |
| 力量 | 臀桥 | ✓ |   | ✓ | ✓ |   |
| 力量 | 靠墙静蹲 | ✓ | ✓ |   |   |   |
| 力量 | 哑铃弯举 | ✓ |   |   |   |   |
| 力量 | 肩上推举 | ✓ |   |   |   |   |
| 力量 | 提踵 | ✓ | ✓ | ✓ |   |   |
| 力量 | 坐站起立 🆕 | ✓ | ✓ | ✓ |   |   |
| 力量 | 桌边俯卧撑 🆕 | ✓ | ✓ |   |   |   |
| 有氧 | 开合跳 |   |   |   |   |   |
| 有氧 | 原地跑 |   |   |   |   |   |
| 有氧 | 高抬腿 |   |   |   |   |   |
| 有氧 | 波比跳 |   |   |   |   |   |
| 有氧 | 登山跑 | ✓ |   |   |   |   |
| 有氧 | 跳绳 |   |   |   |   |   |
| 有氧 | 滑冰步 |   |   |   |   |   |
| 有氧 | 原地踏步 | ✓ | ✓ | ✓ |   | ✓ |
| 有氧 | 无跳开合 🆕 | ✓ | ✓ |   |   |   |
| 有氧 | 快速踏步 🆕 | ✓ | ✓ |   |   | ✓ |
| 有氧 | 起身走走 🆕 | ✓ | ✓ | ✓ |   | ✓ |
| 核心 | 平板支撑 | ✓ |   |   |   |   |
| 核心 | 侧平板 | ✓ |   |   |   |   |
| 核心 | 卷腹 | ✓ |   |   |   |   |
| 核心 | 空中单车 | ✓ |   |   |   |   |
| 核心 | 俄罗斯转体 | ✓ |   |   |   |   |
| 核心 | 死虫式 | ✓ |   | ✓ | ✓ |   |
| 核心 | 鸟狗式 | ✓ |   | ✓ | ✓ |   |
| 核心 | 仰卧举腿 | ✓ |   |   |   |   |
| 核心 | 站立对侧卷腹 🆕 | ✓ | ✓ |   |   |   |
| 柔韧 | 肩颈拉伸 | ✓ | ✓ | ✓ | ✓ |   |
| 柔韧 | 猫牛式 | ✓ |   | ✓ | ✓ |   |
| 柔韧 | 下犬式 | ✓ |   | ✓ |   |   |
| 柔韧 | 婴儿式 | ✓ |   | ✓ | ✓ |   |
| 柔韧 | 站立前屈 | ✓ | ✓ | ✓ |   |   |
| 柔韧 | 髋部拉伸 | ✓ |   | ✓ | ✓ |   |
| 柔韧 | 站立体侧屈 | ✓ | ✓ | ✓ |   |   |
| 柔韧 | 深呼吸放松 | ✓ | ✓ | ✓ | ✓ |   |
| 柔韧 | 扩胸夹背 🆕 | ✓ | ✓ | ✓ | ✓ |   |
| 柔韧 | 坐姿转体 🆕 | ✓ | ✓ | ✓ | ✓ |   |

## 3. 首批 32 张默认卡

时长取「打一张牌 = 一组」的尺度(30–120s),与自建卡预设 `[30,45,60,90,120]` 一致;`tempo` 是 `AvatarTempo.fromIntensityLabel` 的推断结果,仅供核对。

### 力量 strength(8)

| id | name | motionId | 默认时长 | 强度 label | tempo | equipment | 备注 |
|---|---|---|---|---|---|---|---|
| squat | 深蹲 | squat | 60 | 中等 | 标准 | none | 现有原型 |
| lunge | 弓步蹲 | lunge | 60 | 中等 | 标准 | none | 侧视,左右腿交替 |
| pushup | 俯卧撑 | pushup | 45 | 挑战 | 标准 | mat | 侧视 |
| glute_bridge | 臀桥 | glute_bridge | 60 | 轻松 | 慢 | mat | 侧视 |
| wall_sit | 靠墙静蹲 | wall_sit | 45 | 挑战 | 标准 | none | 静姿 + 微颤;自习室友好 |
| biceps_curl | 哑铃弯举 | biceps_curl | 60 | 中等 | 标准 | dumbbell | 道具:哑铃 |
| shoulder_press | 肩上推举 | shoulder_press | 60 | 中等 | 标准 | dumbbell | 道具:哑铃 |
| calf_raise | 提踵 | calf_raise | 60 | 轻松 | 慢 | none | 站立可做,自习室友好 |

### 有氧 cardio(8)

| id | name | motionId | 默认时长 | 强度 label | tempo | equipment | 备注 |
|---|---|---|---|---|---|---|---|
| jumping_jack | 开合跳 | jumping_jack | 45 | 中等 | 标准 | none | 正面 |
| run_in_place | 原地跑 | run_in_place | 60 | 中等 | 标准 | none | 现有原型 |
| high_knees | 高抬腿 | high_knees | 30 | 挑战 | 标准 | none | 侧视,膝盖抬到 90° |
| burpee | 波比跳 | burpee | 30 | 挑战 | 标准 | none | 侧视,蹲-撑-跳 三段 |
| mountain_climber | 登山跑 | mountain_climber | 30 | 挑战 | 标准 | mat | 侧视 |
| jump_rope | 跳绳 | jump_rope | 60 | 中等 | 标准 | rope | 道具:绳(可无实物) |
| skater | 滑冰步 | skater | 45 | 中等 | 标准 | none | 正面左右跳 |
| march | 原地踏步 | march | 90 | 轻松 | 慢 | none | 低强度版原地跑,久坐起身用 |

### 核心 core(8)

| id | name | motionId | 默认时长 | 强度 label | tempo | equipment | 备注 |
|---|---|---|---|---|---|---|---|
| plank | 平板支撑 | plank | 45 | 挑战 | 标准 | mat | 现有原型 |
| side_plank | 侧平板 | side_plank | 30 | 挑战 | 标准 | mat | 正面视角(身体朝观众) |
| crunch | 卷腹 | crunch | 45 | 中等 | 标准 | mat | 侧视 |
| bicycle_crunch | 空中单车 | bicycle_crunch | 45 | 中等 | 标准 | mat | 侧视,腿交替 |
| russian_twist | 俄罗斯转体 | russian_twist | 45 | 中等 | 标准 | mat | 正面,躯干左右转 |
| dead_bug | 死虫式 | dead_bug | 60 | 轻松 | 慢 | mat | 侧视,对侧手脚 |
| bird_dog | 鸟狗式 | bird_dog | 60 | 轻松 | 慢 | mat | 侧视 |
| leg_raise | 仰卧举腿 | leg_raise | 45 | 中等 | 标准 | mat | 侧视 |

### 柔韧 flexibility(8)

| id | name | motionId | 默认时长 | 强度 label | tempo | equipment | 备注 |
|---|---|---|---|---|---|---|---|
| neck_stretch | 肩颈拉伸 | neck_stretch | 60 | 轻松 | 慢 | none | 现有原型;自习室友好 |
| cat_cow | 猫牛式 | cat_cow | 60 | 轻松 | 慢 | mat | 侧视,脊柱起伏 |
| downward_dog | 下犬式 | downward_dog | 45 | 轻松 | 慢 | mat | 侧视静姿 + 呼吸起伏 |
| child_pose | 婴儿式 | child_pose | 60 | 轻松 | 慢 | mat | 侧视静姿 |
| forward_fold | 站立前屈 | forward_fold | 45 | 轻松 | 慢 | none | 侧视 |
| hip_stretch | 髋部拉伸 | hip_stretch | 60 | 轻松 | 慢 | mat | 正面(鸽子式简化) |
| side_bend | 站立体侧屈 | side_bend | 45 | 轻松 | 慢 | none | 正面,自习室友好 |
| breathing | 深呼吸放松 | breathing | 90 | 轻松 | 慢 | none | 正面,胸腔缩放;「休息也算打卡」 |

`type` 字段统一写英文枚举名(`strength/cardio/core/flexibility`),`ablyActionId` = `id`(事件标识与文档 id 一致,方便日志排查)。

## 3b. 2026-12-06 新增的 8 张运动零食卡

为「运动零食」补缺口:工位能做、不出声、不用垫子、走动(选卡理由见 [positioning_product_expansion.md](positioning_product_expansion.md) §2.3C)。`equipment` 都是 `none`:椅子、桌子和墙是家具,不算器械(与靠墙静蹲一致);小人的动作里会画出椅子 / 桌子。日文、繁中、英文名待母语者校对。

| id | 卡名(简中 / 英 / 日) | 类型 | 时长 | 强度 · 量 | 标签 | motionId |
|---|---|---|---|---|---|---|
| `sit_to_stand` | 坐站起立 / Sit-to-stand / イス立ち座り | 力量 | 60s | 轻松 · 12 个 | 安静 · 工位 · 不出汗 | `sit_to_stand` |
| `desk_pushup` | 桌边俯卧撑 / Desk push-up / 机で腕立て伏せ | 力量 | 45s | 中等 · 12 个 | 安静 · 工位 | `desk_pushup` |
| `step_jack` | 无跳开合 / Step jack / ステップジャック | 有氧 | 45s | 中等 · 24 个 | 安静 · 工位 | `step_jack` |
| `fast_march` | 快速踏步 / Fast march / すばやく足踏み | 有氧 | 60s | 中等 · 120 m | 安静 · 工位 · 走动 | `fast_march` |
| `walk_break` | 起身走走 / Walk break / ウォーキング休憩 | 有氧 | 180s | 轻松 · 250 m | 安静 · 工位 · 不出汗 · 走动 | `walk` |
| `standing_cross_crunch` | 站立对侧卷腹 / Standing cross crunch / スタンディングクロスクランチ | 核心 | 45s | 中等 · 20 个 | 安静 · 工位 | `standing_cross_crunch` |
| `shoulder_squeeze` | 扩胸夹背 / Shoulder blade squeeze / 肩甲骨寄せ | 柔韧 | 45s | 轻松 · 15 个 | 安静 · 工位 · 不出汗 · 床上 | `shoulder_squeeze` |
| `seated_twist` | 坐姿转体 / Seated twist / イスでツイスト | 柔韧 | 45s | 轻松 | 安静 · 工位 · 不出汗 · 床上 | `seated_twist` |

同一天,原来 19 张没有专属动作的旧卡也补齐了 `motionId`(都等于卡的 id;「原地踏步」从 `run_in_place` 改为与「起身走走」共用的 `walk`)。§3 表里的 motionId 列现在全部成立。单测 `card_templates_json_test.dart` 会拦住没有专属动作、或动作类型与卡不一致的官方卡。

## 4. 官方牌组(`firestore/deck_templates.json`,2026-12-06,change `add-official-decks`)

官方牌组是按场景组好的牌,用来主推运动零食(器械卡、垫子卡不下架,但默认手牌里没有它们)。

- 文件:`firestore/deck_templates.json`,**随 App 打包**(`pubspec.yaml` 的 assets),不写进 Firestore。牌库「牌组」段的官方牌组、房间换牌组都读它(change `redesign-deck-flows`)。
- 字段:`id`(只加不改)、`name`(简体中文)、`names`(四种语言,规则同卡名 §2a)、`cardIds`(只能用正式的官方卡,有序、可重复)、`seed`(true = 推给新用户;第一副为 true 的是默认手牌)。
- 新用户(2026-12-06 改,change `redesign-deck-flows`):**不再复制任何牌组**。没选过手牌、自己也没有牌组时,手牌直接是第一副 `seed` 为 true 的官方牌组(用户资料里什么都不写),名字随系统语言。只有当这副官方牌组一张卡都对不上线上的卡时,才建一副「我的牌组」(牌库最前面的 5 张)兜底。已有牌组的用户不受影响。代码:`resolveActiveDeck`(`action/domain/playable_deck.dart`)、`EnsureFallbackDeckUsecase`、`AssetOfficialDeckRepository`。
- 检查:`node tool/seed_card_templates.mjs --validate-only`(部署官方卡之前也会查,免得删卡把牌组弄坏)与 `test/features/action/data/deck_templates_json_test.dart`——卡 id 存在、不放要哑铃 / 跳绳的卡、四语名字齐全不重名、至少一副播种、默认手牌全是不用垫子且安静的卡。
- 改内容:直接改 JSON(名字、组成、推哪几副都是内容),跑上面的检查,发版后对所有正在用这副官方牌组的人生效(官方牌组不复制,改了就是改了;复制成自己的那份不变)。删一副官方牌组时,正在用它的人退回自己的第一副牌组,没有就退回默认官方牌组。

| id | 牌组(简中 / 英 / 日) | 卡(按顺序) | 约 | 播种 |
|---|---|---|---|---|
| `anytime` | 随手动一动 / Anytime snacks / いつでもちょこっと | 深蹲、无跳开合、站立对侧卷腹、扩胸夹背、提踵 | 4 分 15 秒 | ✓(默认手牌) |
| `desk_3min` | 工位 3 分钟 / 3 minutes at your desk / デスクで3分 | 坐站起立、扩胸夹背、坐姿转体、肩颈拉伸 | 3 分 30 秒 | ✓ |
| `quiet` | 安静版 / The quiet set / 静かにできる | 无跳开合、弓步蹲、站立对侧卷腹、靠墙静蹲、站立前屈 | 4 分 | ✓ |
| `morning` | 晨间唤醒 / Morning wake-up / 朝の目覚め | 猫牛式、原地踏步、深蹲、站立前屈 | 4 分 15 秒 | ✓ |
| `bedtime` | 睡前放松 / Bedtime wind-down / 寝る前にゆるめる | 猫牛式、婴儿式、髋部拉伸、深呼吸放松 | 4 分 30 秒 | ✓ |
| `sitting_break` | 久坐打断 / Sitting break / 座りっぱなしリセット | 起身走走、快速踏步、站立体侧屈 | 4 分 45 秒 |  |
| `noodle_3min` | 等泡面的 3 分钟 / While the noodles cook / カップ麺の3分 | 深蹲、提踵、靠墙静蹲 | 2 分 45 秒 |  |
| `ad_break` | 广告时间 / Ad break / CMのあいだに | 坐姿转体、扩胸夹背、臀桥、深呼吸放松 | 4 分 |  |
| `one_minute_breathless` | 一分钟喘起来 / Out of breath in a minute / 1分で息が上がる | 快速踏步、无跳开合、高抬腿 | 2 分 15 秒 |  |

原来的三副(考研自习室 / 晨间唤醒 / 碎片时间)不再播种;已经拿到它们的用户保留原样。`add-official-decks` 期间短暂播种过的官方牌组副本也保留原样(它们是用户自己的牌组,不带来源,显示存下来的名字)。

## 5. 待决议

1. 以上 32 张是否全量覆盖线上现有模板?还是先贴线上清单给我合并。
2. 是否接受新增 `motionId / equipment / order` 三个可选字段(rules 不用改)。
3. ~~「自习室友好」标签是否值得做成 `tags` 字段供牌库筛选(本期不建议,先用牌组表达)。~~ **2026-12-06 推翻**:定位改为「运动零食」后要按场景选卡,用户决定给现有与新卡都加标签,见 §2b(词表与标注)与 §6(草稿卡)。
4. ~~名称是否需要英文/日文副本(`nameEn` 等)——现在 App 无多语言,建议不加。~~ **2026-12-05 用户确认首发四种语言,推翻原结论**:每张卡加 `names`(英 / 日 / 简 / 繁),`name` 保留给旧版 App,见 §2a。

## 6. 加新官方卡的流程(草稿 → 转正)

还没有专属动作的新卡先写在 `firestore/card_template_drafts.json`:字段与正式卡相同,另有 `draft.motionPlan`(专属动作怎么做)与可选的 `draft.note`。**部署流程不读这个文件**,里面的卡不会出现在线上;`--validate-only` 与单测会检查它(id 与卡名不和正式卡冲突、四语齐全、标签合法、写了动作计划)。

- 转正条件:专属动作做好(登记进 `MotionClipLibrary`、有四语动作名),自己看过 46px 下认得出。
- 转正步骤:填 `motionId` → 删 `draft` → 整条移进 `card_templates.json` 的 `templates`(按 `order` 排)→ 改单测里的总张数 → 需要的话加进官方牌组(§4)。
- 2026-12-06:第一批 8 张(§3b)已转正,草稿文件现在是空的。方向文档 §2.3C 第一批里还没做的 4 张(坐姿抬腿、靠墙天使、手腕前臂拉伸、爬楼梯 1 分钟)和第二批「床上 / 沙发」可以按这个流程加。
