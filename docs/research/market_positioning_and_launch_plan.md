# CoFit 市场定位、Launch 营销与扩张计划

> 日期:2026-12-05 · 作者:PM · 性质:**调研 + 建议**,不构成提案;要做的事按惯例在 `docs/spec/` 立 change。
> 与 [workout_logging_competitors.md](workout_logging_competitors.md) 的分工:那份回答「没人在线时靠什么留住单个用户」(留存机制与首屏);本文回答**CoFit 在全球健身 App 市场里站在哪、上线前要补什么、上线前后怎么推、之后往哪扩**。
> 基准:`main` @ 364d053(1.0.0 (7) 已上 TestFlight)。数字来源见 §11;二手估算已标注,只作方向参考。

---

## 0. TL;DR

1. **定位**:CoFit 的对手不是 Strava、Hevy、Keep 这类记录或课程工具。它站在三条趋势的交叉点:「**社交健身 × 治愈系角色 × 共在(body doubling)**」。一句话:**和朋友一起动一分钟的口袋健身房**。这个格子目前几乎没有直接竞品:「和朋友一起练」的独立 App 很多,但都是日志 + 动态流,没有一款做「此刻一起」+ 角色。
2. **市场**:健康健身 App 的下载量已经见顶(2025 年 39.6 亿次,同比 +0.8%),内购收入还在涨(45 亿美元,+13%)。也就是说,**拼的是留存和差异化,不是曝光**。行业 D30 留存只有 3–8%,社交类约 12%。CoFit 的社交属性是留存杠杆,前提是用户真的身处有朋友的房间。
3. **顺风**:Gen Z 把运动当社交(Strava 2025 年送出 140 亿个 kudos,俱乐部数量接近翻两番);「运动零食」(短时、无器械)占据热门健身内容的 76%;可爱角色类 App 接连爆款(Hank Green 的 Focus Friend 冲上美区总榜第 1;Finch 月收入约 100 万美元;Pengu 让朋友一起养宠物)。
4. **三个上线前必须解决的硬伤(P0)**:
   - **邀请链路断了**:邀请只有 `cofit://` 自定义 scheme。没装 App 的人点链接没有任何反应,iMessage 里甚至不能点。社交产品的增长环在第一步就断了。
   - **语言与可服务市场错配**:App 只有简体中文,而中国大陆既要 ICP 备案,Firebase 也连不上,等于**主语言对应的主市场不可服务**。
   - **看不到上线效果**:埋点只有推送和出牌两组事件,注册漏斗、邀请漏斗、留存都量不出来,也没有渠道归因。
5. **时间点**:新年是全年最大的健身流量窗口,**建议 12/17 前提交审核,12 月底软上线,1/1 开始「新年 31 天·一天一张卡」活动**。1 月买量最贵,所以 1 月只做自然流量与内容;付费测试放到 2 月以后、D7 达标再说。
6. **获客方式**:社交产品按「**圈子**」冷启动,不按「量」。先建 10 个种子房间(每个 5–8 人),把 D7 和房间内共练率做出来,再放大。主渠道:种子圈子、短视频(录屏里小人一起深蹲,天然适合传播)、App Store 推荐提名与 In-App Events。
7. **扩张顺序**:海外中文圈(零翻译成本、团队有网络)→ **日本**(团队在东京,高 LTV;4 月「新生活」是第二个窗口)→ 繁中(台湾、香港)→ 英语区规模化 → Android → 企业 / 团队场景。中国大陆至少 2027 年内不进。
8. **北极星指标**:**每周共练人数**,即一周内至少有一次「完成卡片时,同房间还有别人在线或在运动」的用户数。它同时度量「社交」和「运动」,是 CoFit 区别于所有记录类 App 的那件事。

---

## 1. CoFit 现状速写(新成员视角)

| 维度 | 事实 |
|---|---|
| 一句话 | 好友以「豆豆」小人出现在共享房间里;从手牌上滑打出一张 30–90 秒的动作卡就开始运动,别人实时看到 |
| 平台 / 技术 | iOS-only、仅 iPhone 竖屏;Flutter + Firebase(Auth / Firestore / FCM / Analytics / Remote Config / Functions)+ Ably 实时 |
| 已上 TestFlight(build 4–7) | 登录前演示房间、Apple / 邮箱登录、建房 / 发现公开房间 / 邀请深链、32 张官方卡 + 自建卡 + 牌组、今日面板(今日进度、今日推荐)、运动 memo、卡片「做多少」、伙伴开始运动推送(3 小时冷却、夜间不推)、账号删除 / 举报 / 踢人 |
| 暂停 / 未做 | AI 教练(暂停,涉及把数据发给 Google);连胜、单人提醒、小人解锁 / 换装、小人页(均为 idea);Universal Links;多语言;Android;Apple 健康;小组件;变现 |
| 语言 | UI 全简体中文。**没有任何 i18n 框架**:74 个 Dart 文件里约 570 行中文字面量;官方卡只有一个 `name` 字段;推送文案、memo、目标配置的中文写在 Remote Config / Functions 里 |
| 法律文档 | 隐私政策、用户协议只有中文版(GitHub Pages) |
| 团队 | 单人 + AI agent 的节奏;对外联系方式是 GitHub issues |

---

## 2. 市场全景

### 2.1 规模与趋势:存量市场,拼留存

| 指标 | 数据 | 含义 |
|---|---|---|
| 全球下载 | 2024 年 36 亿(+6%)→ 2025 年 39.6 亿(+0.8%) | 增量见顶,新 App 只能从别人手里抢注意力 |
| 全球内购收入 | 2025 年 45 亿美元(+13%) | 付费意愿在涨,AI 和订阅推高 ARPU |
| 1 月效应 | 2025 年 1 月内购创纪录(3.85 亿美元);「fitness」搜索热度每年 1 月平均比 12 月高约 23%;4 月起为夏季再爬坡 | **新年是全年最大窗口**,春季是第二个 |
| 新年用户质量 | 某年 1 月头部健康健身 App 的 30 日留存在 3.4%–15.8% 之间(Apptopia) | 1 月来的人多,走得也快 |
| iOS 的收入占比 | 健康健身类 iOS 装机约占 32%,收入却占约 93%(Singular,2025 Q2) | iOS-only 对变现够用;但对**社交**不够,Android 朋友进不来 |

### 2.2 留存基准(给 §6.6 定目标用)

| 口径 | D1 | D7 | D30 | 来源 |
|---|---|---|---|---|
| 健康健身(iOS) | — | — | 3.9% | Braze |
| 健康健身 | 27% | — | — | Adjust |
| 全品类中位数 | 25% | 8% | 4% | UXCam(AppsFlyer 2025 年数据) |
| 社交类中位数 | 40% | 18% | 12% | 同上 |

> 结论:健康健身是低留存品类,社交是高留存品类。CoFit 的成败取决于**新用户能不能在第一天就进入一个有朋友的房间**:进得去,按社交 App 的曲线走;进不去,就是又一个一月下载、二月删掉的健身 App。

### 2.3 五个对 CoFit 有利的趋势

| 趋势 | 证据 | 对 CoFit 的意义 |
|---|---|---|
| **运动成为 Gen Z 的社交方式** | Strava 2025 年度报告:1.8 亿用户,全年送出 140 亿个 kudos(+20%),俱乐部数量接近翻两番;超过一半的 Gen Z 用户预计 2026 年更多用 Strava,同时少用或不增加 Instagram / TikTok;55% 的 Gen Z 把社交联系列为加入运动团体的首要理由 | 「和朋友一起」是真需求;但 Strava 的社交是**异步**的(事后点赞),CoFit 的是**同步**的(此刻看到) |
| **运动零食 / 微运动** | 热门健身内容里 76% 是短时、无器械的;BJSM 2025 年的荟萃分析支持短时多次运动的效果 | 30–90 秒一张卡,正好踩在这个心智上,营销可以直接用「exercise snacks」 |
| **可爱角色 + 习惯养成** | Focus Friend(一颗会织袜子的豆子)2025 年 8 月冲上美区等多国总榜第 1,后获 Google Play 年度应用;Finch 估算月收入约 100 万美元、月下载约 60 万;Pengu 让伴侣 / 朋友一起养一只宠物,4.8 分、23.8 万评分 | 「为了它回来」被反复验证;**用户愿意为角色的外观付费** |
| **共在 / body doubling** | Focusmate 累计 500 万+ 场会话,用户来自 150+ 国家 | 「有人在旁边我就能开始」是被验证的心理机制;CoFit 不用视频、不用约时间,门槛更低 |
| **朋友绑定的连胜** | Duolingo:三分之一的 DAU 有 Friend Streak;超过一半的 DAU 至少关注一位好友 | 「和朋友一起的连胜」是最强的社交留存机制之一 |

### 2.4 区域市场与准入

| 市场 | 准入 / 成本 | 需求与竞争 | 判断 |
|---|---|---|---|
| **中国大陆** | 2023 年起 App Store 上架新 App 必须有 ICP 备案,需要中国主体或本地发行商;Firebase(Auth / Firestore / FCM)在大陆不可用 | 本土有 Keep 等强势产品 | **不进**。上架时在 ASC 的「价格与销售范围」里**排除中国大陆**,避免下载后无法使用导致的差评 |
| **日本** | 需要日文本地化 | 市场规模估算差异大(IMARC:2025 年 1.72 亿美元,CAGR 15.5%;另一家估算高出一个量级);日本是公认的高 LTV 市场;**运动习惯比例最低的是 30–40 多岁男性(23.4%)和 40 多岁女性(17.2%)**,正是忙碌的上班族 | **主攻市场**:团队在东京,有用户洞察;4 月「新生活」是天然的第二个上线窗口 |
| **台湾 / 香港(繁中)** | 简转繁 + 校对,成本低 | 打菇、抓宝这类「角色 + 走路」的游戏化运动 App 在台湾讨论度高;Apple Fitness+ 2025 年 12 月登陆台湾 | 第二梯队,与日本同期或稍后 |
| **海外中文圈(新加坡、马来西亚、北美 / 日本 / 澳洲的华人与留学生)** | 现有简中 UI 直接可用 | 规模小,但**关系网密、团队有触达** | **种子市场 / 抢滩点** |
| **英语区(美、加、澳、新、英)** | 英文是审核、商店与全球兜底语言,必须做 | 收入最大、竞争最激烈;Focus Friend 和 Finch 的主场 | 内容驱动的自然增长;规模化买量等 LTV 清楚后再做 |
| **欧盟 / 英国** | Firebase Analytics 的应用实例 ID 在 GDPR 下可能需要征得同意(我不是律师,需要专业确认) | — | **首发可暂不开放**,补齐同意流程后再上 |

> 本地化的收益:Distimo 的早期研究显示,本地化后单个国家的下载平均增加 128%、收入增加 26%,中日两国提升最明显(研究年代较早,只作方向参考)。

---

## 3. 竞品格局与 CoFit 的位置

### 3.1 竞品地图(按「社交 / 角色」相关度分组)

| 类型 | 代表 | 社交形态 | 变现 | 对 CoFit 的启示 |
|---|---|---|---|---|
| 社交记录 | **Strava**、Hevy | 异步动态流、点赞、俱乐部、年度回顾 | Strava 订阅 11.99 美元 / 月或 79.99 美元 / 年 | 分享素材与年度回顾是传播峰值;CoFit 不要去拼数据深度 |
| 教练 / 计划 | **Ladder**、Keep、NTC、Apple Fitness+ | Ladder 的「队伍」:教练带队、队内聊天、加油 | Ladder PRO 29.99 美元 / 月、199.99 美元 / 年 | 小团体问责制付费意愿很高;但内容生产成本高,不是 CoFit 的路 |
| 治愈角色 / 养成 | **Finch**、**Focus Friend**、**Pengu** | Finch、Focus Friend 基本单人;Pengu 两人共养 + 小组件 | Finch Plus 39.99–69.99 美元 / 年;Pengu Pass 9.99 美元 / 月 | 角色 + 外观付费 + 小组件是被验证的组合;**它们都不是运动 App** |
| 共在 / body doubling | Focusmate、Flow Club | 视频陪伴、预约匹配陌生人 | 订阅 | 陪伴有效;视频门槛高,CoFit 的「小人代替摄像头」是更轻的版本 |
| 游戏化运动 | Pikmin Bloom、健身环大冒险、Pokémon Sleep | 地图、收集、低门槛 | 内购 / 硬件 | 「只奖励不惩罚」的角色设计 |
| 长尾「和朋友一起练」 | Gymspot、Maxr、BEAST UP、Acru、Gymcircle、cheerin' 等 | 日志 + 动态流 + 连胜 + 「朋友开始训练时通知你」 | 多为免费或低价订阅(如 Gymspot 1.99 美元 / 月) | 大多只有个位数评分。**「和朋友一起练」本身构不成差异**,差异必须来自形态(实时化身 + 一分钟卡) |

### 3.2 定位图

```
                      同步(此刻一起)
                            ▲
   Focusmate / Synagein     │      ★ CoFit
   (视频陪伴、直播课)         │      (小人化身 + 一分钟卡 + 实时房间)
                            │
 数据 / 表现 ◄───────────────┼───────────────► 角色 / 情感
                            │
   Strava · Hevy · Ladder   │      Finch · Focus Friend · Pengu
   长尾社交日志类             │      Pikmin Bloom
   (动态流、PR、计划)          │      (养成、收集、单人或共养)
                            ▼
                      异步(事后看到)
```

右上角是 CoFit 的独占格子。营销上要**同时占住「同步」和「角色」两个词**,只说一个就会被拿去和左上或右下的成熟产品比较。

### 3.3 优势(护城河候选)

1. **实时共在**:Ably presence 让人看到「朋友此刻在动」,而不是事后看记录。这是唯一不需要摄像头的 body doubling。
2. **极低门槛**:一张卡 30–90 秒;打开即房间,2 个手势就能开始。和 Apple Watch、Strava 的最短开始路径同一量级。
3. **抽象、无身材比较的角色**:形象设计明确选了「无性别、无身材」的豆人(avatar_character_design R7)。这是健身 App 里少见的心理安全卖点,也天然适合换装变现。
4. **动作是数据不是代码**:新动作、新庆祝的边际成本低,内容迭代快。
5. **隐私友好**:不开摄像头、不追踪、不上报用户 id、不做广告;推送有冷却和夜间静默。对日本用户和家长都是加分项。
6. **登录前演示房间**:注册前就能体验「多人小人一起动」,降低注册摩擦。

### 3.4 差距对标(按上线影响排序)

| # | 能力 | CoFit 现状 | 竞品标杆 | 差距 | 优先级 |
|---|---|---|---|---|---|
| G1 | **邀请落地** | 只有 `cofit://`;没装 App 的人点链接无反应 | 所有社交 App 都是 HTTPS 链接 + 网页兜底 + 延迟深链。Firebase Dynamic Links 已于 2025-08-25 关停,需要自建或用第三方 | ⛔ 关键 | **P0** |
| G2 | **多语言** | 仅简中,无 i18n 框架 | 头部 App 都是多语言 | ⛔ 关键 | **P0**(英文;日文看首发市场) |
| G3 | **上线衡量** | 只有推送和出牌事件 | — | ⛔ 看不到效果 | **P0** |
| G4 | 冷启动(没朋友时) | 演示房间 + 发现公开房间(按成员数排序、无审核) | Focusmate 匹配陌生人、Strava 俱乐部、Ladder 队伍 | 🟡 公开房间初期是空的 | **P1**:官方共练房间 + 固定「共练时刻」 |
| G5 | 好友互动 | 只能看,不能回应 | Strava kudos、Ladder 加油、Duolingo 好友连胜 | 🟡 | **P1**:「加油」反应(点朋友的小人) |
| G6 | 连胜 / 单人提醒 | 今日进度已有;连胜、提醒是 idea | Duolingo、Hevy、Strava | 🟡 | **P1**(已有提案 `add-workout-streak` / `add-workout-reminder`) |
| G7 | 传播素材 | 无分享卡、无回顾 | Strava 年度报告、Hevy 分享图、Focus Friend 的可爱短视频 | 🟡 | **P1**:分享卡(小人摆出你今天的动作) |
| G8 | 角色养成 / 外观 | 有动作,无外观、无成长 | Finch、Focus Friend、Pengu | 🟡 | P2(`add-avatar-unlocks` + avatar P3 / P4) |
| G9 | 小组件 | 无 | Pengu、Finch、Duolingo | 🟡 | P2:「朋友的小人此刻在动」小组件 |
| G10 | Android | 无 | 几乎所有竞品 | 🟡 朋友圈里的 Android 用户进不来 | P2(留存验证后;Flutter 迁移成本相对低) |
| G11 | Apple 健康 | 无 | Strava、Hevy | 🟢 一分钟卡对合环贡献小 | P3 |
| G12 | 账号关联 | Apple 与 Google / 邮箱 uid 不互通 | — | 🟢 Google 登录默认关,影响小 | P2 |
| G13 | 课程 / 计划 | 32 张卡 + 自建卡 | Ladder、Keep、NTC 的课程体系 | — 刻意不追 | — |
| G14 | 变现 | 无 | 见 §3.1 | 🟢 上线初期不需要 | P2(§7.3) |

### 3.5 两个品牌风险

- **名字撞车**:App Store 健康健身类已有 **CoFit-365**(社交健身)、**CO-FIT**(手表配套 App)、**COFiT - Fitness**(社交健身记录)。商店名必须带区分性后缀,比如 `CoFit: Workout With Friends`;注册商标前需要查重。
- **「豆子」联想**:Focus Friend 在 2025 年让「陪伴型豆子」在英语区出圈。CoFit 的豆豆有四肢、主打运动,但英文营销**不要叫 bean**(可以用 buddy 或给它起名),视觉上强调动作和 lime 运动配色,避免被看成跟风。

---

## 4. 定位

### 4.1 目标用户

| | 主要用户 | 次要用户 |
|---|---|---|
| 是谁 | 20–35 岁的上班族 / 留学生,「想动但一个人动不起来」,有一个 3–8 人的亲密小圈子,而且这些朋友常常不在同一个城市或国家 | 情侣 / 异地恋、室友、远程团队、学校社团 |
| 场景 | 下班到家瘫在沙发上、工位午休、睡前 | 约好「每晚 9 点一起动一下」 |
| 现有替代 | 一个人看 YouTube 跟练(坚持不下去)、微信 / LINE 群里互相打卡(没有「此刻」的感觉) | 视频通话一起练(太重) |

### 4.2 Jobs-to-be-done

> 「当我一个人在家犯懒的时候,我想**感觉到有朋友在陪我动一下**,这样我才愿意开始;而且最好一分钟就算数,不用开摄像头、不用跟谁比身材。」

### 4.3 定位陈述

> 对于**想运动却一个人坚持不下来的年轻人和他们的小圈子**,CoFit 是一座**口袋里的虚拟健身房**:打出一张一分钟的动作卡,你的小人就在朋友面前动起来。不同于 Strava、Hevy 那种事后晒成绩的记录工具,CoFit 让你**此刻**就感觉到有人陪着练,而且不开摄像头、不比身材。

### 4.4 我们不是什么

不是训练计划 App(不和 Ladder、Keep 拼课程),不是数据追踪 App(不和 Strava、Hevy 拼深度),不是直播健身(不开摄像头)。**说「不」的这些,本身就是卖点。**

### 4.5 信息支柱与候选口号

| 支柱 | 一句话 | 证据 / 演示 |
|---|---|---|
| 有人陪着 | 打开就看到朋友的小人在动 | 房间录屏:三个小人同时深蹲 |
| 一分钟就算数 | 不用换衣服、不用计划 | 30 秒平板支撑卡 |
| 可爱、无压力 | 不开摄像头、不比身材、不羞辱 | 小人只奖励不惩罚 |
| 尊重你的时间 | 推送有冷却,夜里不打扰 | 设置页 |

候选口号(需要 A/B 测试与母语者润色):

- 中:「一个人练不动?拉上好友,一起动一分钟。」(与现有宣传文本一致)
- 英:「Tiny workouts. Together.」/「The pocket gym where your friends show up.」
- 日:「友だちと、1分だけ一緒にうごこう。」

> ⚠️ 文案红线:不做减重 / 医疗功效承诺,不用身材对比图(审核风险,也违背 R7)。

---

## 5. 上线前调整计划

按「上线前必须 / 上线后 30 天内 / 一个季度内」分三档。工时按「单人 + AI agent」粗估:S ≈ 1–3 天,M ≈ 1 周,L ≈ 2 周以上。

### 5.1 P0:上线前必须(目标 12/17 提交审核)

| # | 事项 | 做法 | 工时 | 为什么 |
|---|---|---|---|---|
| P0-1 | **邀请落地页 + Universal Links** | 买自有域名(隐私政策也可以一起迁过去),托管 AASA;分享链接改为 `https://<域名>/r/<roomId>?h=…`;网页显示房间名、在线小人剪影和「打开 App / 去 App Store」两个按钮;App 加 Associated Domains。延迟深链(装完自动进房)先用轻量方案:装完后在 onboarding 问「有邀请链接吗?」并支持粘贴;量起来后再评估 Branch、AppsFlyer、Airbridge 等(FDL 已停,不能再用) | M | 社交增长环的第一步;现在没装 App 的人点链接是死路 |
| P0-2 | **英文本地化**(日文视首发市场决定) | 引入 Flutter `intl` / ARB,抽取约 570 行字面量;官方卡 `name` 改成多语言(推翻 default_card_templates.md 里「建议不加」的结论);推送文案在 Functions 里按接收者语言选(设备登记时带上 `locale`,与现有 `utcOffsetMinutes` 同一处);Remote Config 的 memo、目标等文案按设备语言加条件;隐私政策和用户协议出英文版 | M–L | 审核员、英语区、全球兜底;日本和繁中市场的前提 |
| P0-3 | **ASC 商店设置** | 主语言改为**英文**(没有本地化的区域都显示主语言),加简中、繁中、日文本地化;排除中国大陆;首发先不开放欧盟、英国(见 §2.4);商店名带区分性后缀(§3.5) | S | 避免「下载了不能用」和名字撞车 |
| P0-4 | **上线漏斗埋点** | 按 events.md 规则补事件:`tour_started`、`tour_card_played`、`sign_up_completed`、`onboarding_completed`、`room_created`、`room_joined`(参数 `source` = invite / discover / id)、`invite_shared`、`invite_link_opened`;在 `card_completed` 上加 `others_active` 分档参数(0 / 1 / 2+,即完成时同房间是否有别人在线或在运动,**不上报房间 id**)——这是北极星指标的数据来源;App Store 推广链接统一带 `ct=` 渠道参数 | S–M | 上线后第一周就要回答「人从哪来、卡在哪、有没有一起练」 |
| P0-5 | **商店素材** | 每个语言 5 张 6.9 英寸截图 + 一段 15–30 秒 App 预览视频(房间里多个小人一起动,这是最有说服力的画面,可以用演示房间录);副标题和关键词按语言写(候选见 §6.3,需用 ASO 工具验证搜索量) | M | 商店转化率是所有渠道的乘数 |
| P0-6 | **提交推荐提名** | ASC → Featuring Nominations → App Launch,写清楚「无摄像头的共在健身、一分钟卡、无身材比较的角色」;Apple 建议**至少提前 3 周**提交 | S | 免费、对独立开发者开放;新年健身专题是机会 |
| P0-7 | **把进行中的 change 收尾** | 今日面板、memo、卡片的量、伙伴推送的真机走查(BOARD 上的 T7、T8、T21 等)与 rules diff 确认;**AI 教练保持关闭**(数据发给 Google,隐私三处未同步) | S–M | 首发版本要稳定 |

> 时间提醒:往年 12 月下旬审核会变慢(2024 年 Apple 提示 12/20–12/26 可能延迟)。**最终构建最晚 12/17 提交,审核通过后选手动发布**,由我们决定上线时刻。
> 如果 P0-1、P0-2 在 12/17 前做不完,见 §6.2 的 Plan B。

### 5.2 P1:上线后 30 天内(1 月迭代)

| # | 事项 | 说明 |
|---|---|---|
| P1-1 | **共练时刻 + 官方房间** | 每天固定两个时段(如 12:30 和 21:00,按时区)在官方公开房间「开门」,推送「共练时刻开始了」;作为 App Store In-App Event 上架。解决新用户没朋友、公开房间是空的这个冷启动问题 |
| P1-2 | **「加油」反应** | 点朋友正在动的小人 → 对方小人头上冒一个表情;App 不在前台时可选推送(复用冷却)。成本低,让旁观者也参与互动 |
| P1-3 | **周连胜**(`add-workout-streak`) | 按周计,和新年 31 天挑战配合;后续加「和好友的连胜」(Duolingo Friend Streak 的验证最强) |
| P1-4 | **单人提醒**(`add-workout-reminder`) | 当天没出牌才发,一天最多一条,用小人的口吻 |
| P1-5 | **分享卡** | 完成后可以生成「我的小人 + 今天的动作 + 第 N 天」,竖版适配 Stories 和 TikTok,带邀请链接。别家做不出「你的小人在做你刚做的动作」这种画面 |

### 5.3 P2:一个季度内(2–4 月)

小人页 + 外观自定义免费层(`add-character-page`、avatar P3)→ 解锁(`add-avatar-unlocks`)→ 「朋友小人状态」小组件 → Android 评估 → 首个付费外观包(avatar P4)→ 账号关联。

---

## 6. Launch 营销策略

### 6.1 原则

1. **密度优先于规模**:100 个「每个房间都有 4 个活跃朋友」的用户,比 10,000 个散户更有价值。社交产品的留存来自房间,不来自个人。
2. **零 / 低预算,内容驱动**:产品本身就是内容,小人一起深蹲的画面适合短视频。
3. **先测后放**:D7、共练率、邀请转化达标前,不花钱买量。
4. **用 App Store 自己的免费工具**:推荐提名、In-App Events、推广链接、ASO。

### 6.2 时间线(Plan A:新年上线)

| 阶段 | 时间 | 关键动作 | 出口标准 |
|---|---|---|---|
| **0 准备** | 12/5–12/17 | 完成 P0;12/11 前提交推荐提名;建落地页 + 等候名单;开 TikTok、Instagram、小红书、X 账号,囤 15–20 条短视频;招募 **10 个种子房间**(团队自己的朋友圈、在日留学生 / 华人社群、同事,每个房间 5–8 人)并转为 TestFlight 外部测试 | 12/17 提交审核 |
| **1 软上线** | 审核通过 → 12/31 | 手动发布(首发区域见 §2.4);种子房间迁到正式版;每天看漏斗,修卡点;准备 1 月的 In-App Event | 种子房间的 D7 与共练率有数 |
| **2 新年 Launch** | 1/1–1/31 | **In-App Event「新年 31 天·一天一张卡」**;每天发短视频(「Day N」系列);邀请 10–20 个微型创作者(日本、台湾和华人圈的健身、可爱、办公室生活类博主)用自己的房间录视频;社区发帖(Reddit 等,遵守各版规);1 月中旬发 P1-1、P1-2 | 见 §6.6 |
| **3 留存与复盘** | 2/1–3/31 | 发连胜、提醒、分享卡;情人节 In-App Event「和 TA 一起动」(2/7–2/14);D7 达标后做 Apple Search Ads 小额测试(品牌词 + 少量品类词);3 月复盘、定日本战役 | 进入 §7 |
| **4 日本「新生活」** | 4 月 | 日文版 + 日文 ASO;「新生活、1 日 1 分」主题活动;日本创作者;LINE 分享优化 | — |

**Plan B(P0 来不及时)**:不赶 1 月 1 日。1 月改为扩大 TestFlight 公开链接测试(上限 1 万人)来验证留存,正式上线移到 2 月中旬,日本 4 月作为真正的首发战役。代价是错过新年流量;好处是首发时邀请链路和英文都齐了。**不建议在邀请链路断着的情况下正式上线**:第一波流量进来却无法裂变,会浪费掉最贵的那一次曝光。

### 6.3 渠道打法

| 渠道 | 市场 | 打法 | 成本 | 主要 KPI |
|---|---|---|---|---|
| **种子圈子** | 全部 | 一对一拉群建房;给房主「创始房间」身份(以后可以兑换限定外观) | 时间 | 房间内 4 人以上活跃比例 |
| **短视频**(TikTok、Reels、Shorts) | 英、日 | 内容支柱:①「多个小人一起深蹲」录屏 ②「异地好友每晚 9 点一起动一分钟」 ③「办公室 1 分钟挑战」 ④ 开发者日记(build in public);前 3 秒必须出现多个小人同时动 | 低 | 播放 → 商店页的点击、推广链接的安装量 |
| **小红书** | 海外华人、留学生 | 「留学生 / 异地恋一起打卡」叙事;图文 + 录屏 | 低 | 同上 |
| **微型创作者 / UGC** | 日、台、华人圈 | 给 10–20 位创作者免费内测资格和创始外观,让他们拍「我和朋友的房间」;行业经验是找小创作者用新账号发,由算法决定分发 | 低到中 | 单条视频带来的安装 |
| **App Store 推荐** | 全部 | 推荐提名(launch 与每个大版本);In-App Events(新年、情人节、共练时刻、新生活);每个市场的 ASO | 免费 | 商店曝光 → 下载转化率 |
| **社区** | 英、日、台 | Reddit、Discord、note(日)、X(日)、Dcard / PTT(台);讲故事,不硬广 | 时间 | 推荐流量 |
| **付费**(2 月后) | 先一个市场 | Apple Search Ads 品牌词 + 少量品类词;第三方估算健康健身 iOS CPI 在 2–5 美元区间,1 月最贵 | 每月几百美元起 | CPI、被邀请率、D7 |

**ASO 关键词候选**(需验证搜索量与竞争度):

- 英:workout with friends, fitness buddy, accountability, 1 minute workout, exercise snacks, virtual gym, habit
- 日:友達 運動、1分 筋トレ、運動習慣、宅トレ、ながら運動、励まし合い
- 繁中:一起運動、運動夥伴、健身打卡、1 分鐘運動
- 简中:一起运动、健身打卡、运动搭子、虚拟健身房

### 6.4 产品内增长环

```
 ①建房 ──► ②分享链接(落地页预览房间小人)──► ③好友安装、进房
   ▲                                              │
   │                                              ▼
 ⑥被推送拉回来 ◄── ⑤「伙伴开始运动」推送 ◄── ④好友打出一张卡
   │
   └──► ⑦完成后生成分享卡 ──► 社交平台 ──► 新用户 ──► ①
```

| 环节 | 指标 | 现状 |
|---|---|---|
| ② 分享 | 每个新房主平均分享次数 | 无落地页,P0-1 |
| ③ 安装进房 | 链接打开 → 进房转化率 | 无法测量,P0-4 |
| ⑤ 推送 | 推送点开率、点开后 30 分钟出牌率 | 已有事件 |
| ⑦ 分享卡 | 分享率、分享带来的安装 | P1-5 |

### 6.5 上线日检查清单

- [ ] 生产环境 rules / Functions 已部署,CI 正常(Functions 的 CI 部署权限仍缺,BOARD 上有记录)
- [ ] Ably 与 Firebase(Blaze)的用量告警和预算上限已设置
- [ ] 演示账号可用(`scripts/seed_review_account.py`)
- [ ] 落地页、AASA、隐私政策(中英)可访问
- [ ] 推广链接带 `ct=` 渠道参数,每个渠道一个
- [ ] 官方共练房间已建好,有人值守
- [ ] 回复用户反馈的渠道(邮箱、GitHub issues 之外,至少再开一个大众渠道,如 X、Discord)
- [ ] 有事故时的回滚路径(Remote Config 开关、上一个 build)

### 6.6 KPI 与目标(**目标是建议值**,用种子期数据校准)

| 层级 | 指标 | 建议目标 | 参照 |
|---|---|---|---|
| **北极星** | 每周共练人数(一周内至少一次 `card_completed` 且 `others_active ≥ 1`) | 上线后 8 周内,占周活跃用户的 40% 以上 | — |
| 激活 | 新用户 D0 打出第一张卡(不含演示房间) | ≥ 60% | — |
| 激活 | 新用户 D1 之前身处一个至少 2 人的房间 | ≥ 40% | — |
| 裂变 | 新房主 D3 内分享次数 / 链接打开 → 进房率 | ≥ 1.5 / ≥ 30% | — |
| 留存 | D1 / D7 / D30 | ≥ 35% / ≥ 18% / ≥ 8% | 健康健身 D1 约 27%、D30 约 3–8%;社交 D30 约 12% |
| 推送 | App 内询问同意率 / 推送点开后 30 分钟出牌率 | ≥ 50% / ≥ 20% | — |
| 负面 | 关闭推送率、举报数、一星评价占比 | 持续监控 | — |

---

## 7. 扩张策略

### 7.1 扩张顺序:先关系图,再语言,再平台

| 阶段 | 时间 | 市场 / 人群 | 前提 | 主要动作 |
|---|---|---|---|---|
| A 抢滩 | 2026-12 → 2027-02 | 海外中文圈 + 英文(全球兜底) | P0 完成 | 种子房间、新年活动、内容 |
| B 主攻日本 + 繁中 | 2027-03 → 06 | 日本、台湾、香港 | 日文 / 繁中本地化;D7 达标 | 4 月新生活;日本创作者;LINE 分享;日文 ASO |
| C 平台与规模 | 2027 H2 | Android;英语区开始付费买量 | 留存与 LTV 有数据 | Flutter 出 Android(FCM、Ably、Firebase 都支持);Apple Search Ads / Meta 测试 |
| D 场景扩展 | 2027 H2+ | 远程团队、公司健康经营、学校社团 | 「团队房间」与管理员功能 | 日本企业的健康经营与员工健康需求;台湾也有企业健走类 App 先例 |
| 暂缓 | — | 中国大陆 | ICP(需中国主体或发行商)+ 后端迁出 Firebase(Auth / Firestore / 推送) | 2027 年内不做 |
| 暂缓 | — | 欧盟、英国 | 统计数据的同意流程 + 法务确认 | 阶段 B 之后再评估 |

### 7.2 进入每个新市场的标准动作

1. UI、卡名、推送、隐私政策本地化,由母语者校对。
2. 商店页本地化:截图里的小人名字和房间名也要本地化。
3. 当地的 In-App Event 节点(日本:新年、新生活、夏前;台湾:春节、暑假)。
4. 官方共练房间按当地时区开门。
5. 5–10 位当地创作者冷启动。
6. 两周后看当地 D7 和共练率,决定加码还是停。

### 7.3 变现路线(上线时不收费)

- **原则**:房间和出牌永远免费。社交产品的价值来自网络,不能让「没付费的朋友进不来」。
- **第一步:外观包**(与 avatar_system_design §5.5 一致):非消耗型形象包、庆祝特效。外观在房间里被朋友看到,本身就有社交展示价值。
- **第二步:CoFit+ 订阅**(视数据而定):更多统计、小组件样式、更多房间、每月专属外观。参照:Finch Plus 约 40–70 美元 / 年,Pengu Pass 9.99 美元 / 月,Strava 79.99 美元 / 年。
- **行业现实**:健康健身是 60 天内每安装收入最高的订阅品类(0.63 美元),但只有 5% 的健康健身 App 能在头两年做到 1 万美元收入。**先把留存做出来,变现时机放在 D30 稳定之后。**

---

## 8. 风险与对策

| 风险 | 可能性 | 影响 | 对策 |
|---|---|---|---|
| 新用户进来看到空房间 | 高 | 高 | 演示房间(已有)+ 官方共练房间 + 共练时刻(P1-1)+ 引导第一天就邀请 1 个朋友 |
| 邀请链路不通,无法裂变 | 现状如此 | 致命 | P0-1;做不完就走 Plan B |
| 1 月流量来得快走得快 | 高 | 中 | 活动设计成 31 天连续;2 月看留存再投入 |
| 推送被嫌烦 → 关通知或卸载 | 中 | 中 | 冷却、夜间静默已有;盯「关闭推送率」 |
| 名字撞车、「豆子」联想 | 中 | 中 | §3.5 |
| 单人开发带宽 | 高 | 高 | 严格守 P0 范围;P1 按数据排序;营销内容尽量做成可复用的模板 |
| Firebase / Ably 成本在流量峰值时失控 | 低 | 中 | 用量告警 + 预算上限;Ably 连接数要估算 |
| 隐私合规(AI 教练、欧盟) | 中 | 中 | AI 教练保持关闭;欧盟暂不开放 |
| UGC 风险(公开房间名、昵称) | 中 | 中 | 举报、踢人已有;发现页无审核,上线后定期巡查,必要时加关键词过滤 |

---

## 9. 需要拍板的决策

| # | 问题 | 选项 | PM 建议 |
|---|---|---|---|
| D1 | 正式上线时间 | Plan A 新年 / Plan B 2 月中 + 日本 4 月 | **A**,前提是 P0-1、P0-2 在 12/17 前能完成;否则 B |
| D2 | 首发语言 | 简中 + 英 / 再加日 / 再加繁中 | 首发**简中 + 英**,繁中顺手做(成本低);日文在 3 月前完成 |
| D3 | 首发区域 | 全球 / 排除部分 | 排除中国大陆、欧盟、英国 |
| D4 | 域名与落地页 | 自有域名 / 第三方深链服务 | 先自有域名 + 简单落地页;量起来后再评估第三方 |
| D5 | 营销预算 | 0 / 每月几百美元 | 1 月为 0;2 月后在 D7 达标的前提下每月数百美元做测试 |
| D6 | Android 时间点 | 2027 H1 / H2 | H2,以留存数据为门槛 |
| D7 | 首次变现时间点 | 上线即收 / D30 稳定后 | D30 稳定后,先上外观包 |

---

## 10. PM 接下来 4 周

| 周 | PM | 开发(owner + agent) | 设计 |
|---|---|---|---|
| 12/7–12/13 | 拍板 D1–D5;推荐提名(12/11 前);招募种子房间;落地页文案;创作者名单 | P0-1(域名、AASA、落地页)、P0-4 埋点、i18n 框架 | 商店截图、预览视频脚本、落地页 |
| 12/14–12/20 | 商店文案(多语言)、关键词;ASC 区域与语言设置;12/17 提交审核 | P0-2 英文与繁中;P0-7 走查;构建 1.0.0 (8) | 截图定稿;分享卡草图 |
| 12/21–12/27 | 软上线;漏斗看板;种子迁移;1 月 In-App Event 提交 | 线上问题修复 | 短视频素材 |
| 12/28–1/3 | 新年活动上线;每日内容;创作者发布 | P1-1 共练时刻、P1-2 加油 | 活动视觉 |

立 change 建议(进 `docs/spec/BOARD.md`):`add-invite-landing`、`add-i18n`、`add-launch-analytics`、`add-co-workout-hours`、`add-cheers`、`add-share-card`。

> ⚠️ `docs/` 推送到 main 后会由 GitSpec 发布到 GitHub Pages(**公开**)。本文含竞争与营销计划,如果不想公开,请放到 `docs/` 以外,或在提交前移除。

---

## 11. 参考来源

**市场与留存**
- Sensor Tower:[2025 年健康健身 App 收入与下载(State of Mobile 2026)](https://sensortower.com/blog/health-and-fitness-apps-ai) · [2025 State of Mobile:健康健身](https://sensortower.com/blog/state-of-mobile-health-and-fitness-in-2025)
- Surfshark:[「fitness」搜索的 1 月峰值](https://surfshark.com/research/chart/ai-fitness)
- Apptopia:[新年健康健身 App 留存](https://apptopia.com/blog/?p=612)
- Braze:[App 留存基准](https://www.braze.com/resources/articles/mobile-app-retention) · Adjust:[留存率基准](https://www.adjust.com/blog/what-makes-a-good-retention-rate/) · UXCam:[分品类留存基准 2026](https://uxcam.com/blog/mobile-app-retention-benchmarks/)
- Singular:[2025 Q2 季度趋势(iOS / Android 安装与收入占比)](https://www.singular.net/quarterly-report-2025-q2/)
- RevenueCat:[State of Subscription Apps 2025](https://revenuecat.com/blog/company/the-state-of-subscription-apps-2025-launch) · Athletech News:[健身 App 赢家通吃](https://athletechnews.com/fitness-apps-monetizable-winner-take-all-or-most/)
- AppTweak:[Apple Ads 基准](https://www.apptweak.com/aso-blog/apple-ads-benchmarks) · The Social Outline:[健康健身 CPI 2026](https://thesocialoutline.com/blog/cpi-benchmarks-health-fitness-apps) · SEMnexus:[分品类 CPI](https://semnexus.com/cpi-trends-by-vertical-2026-what-benchmarks-tell-you)

**趋势**
- Strava 2025 年度报告:[Endurance Sportswire](https://www.endurancesportswire.com/strava-releases-12th-annual-year-in-sport-trend-report-revealing-that-doomscrolling-is-out-movement-is-in/) · [Athletech News](https://athletechnews.com/running-walking-strength-training-strava-year-in-sport-report/) · [BikeRadar](https://www.bikeradar.com/news/strava-year-in-sport-2025) · [YPulse](https://www.ypulse.com/newsfeed/2025/12/04/ypulse-just-said-it-and-the-data-proves-it-gen-z-is-turning-strava-into-social-media/) · [年中报告](https://www.endurancesportswire.com/?p=221014)
- 运动零食:[Athletech News](https://athletechnews.com/exercise-snacks-are-dominating-fitness-content/) · [BJSM 博客](https://blogs.bmj.com/bjsm/2025/10/24/exercise-snacks-small-bouts-big-benefits/)
- Focus Friend:[Fast Company](https://www.fastcompany.com/91388304/focus-friend-app-store-hank-green-bria-sullivan) · [TechCrunch](https://techcrunch.com/2025/08/18/hank-greens-focus-friend-app-is-climbing-the-app-store-charts-and-its-extremely-cute) · [Google Play 年度应用](https://techcrunch.com/?p=3068755)
- Finch:[Adapty 付费墙库(收入与下载为估算)](https://adapty.io/paywall-library/finch/) · Pengu:[App Store](https://apps.apple.com/app/id6462927800) · [screensdesign](https://screensdesign.com/discover/apps/pengu-raise-virtual-ai-pets/)
- Focusmate:[Stacker / Reasons to be Cheerful](https://stacker.com/stories/lifestyle/seeking-resist-distractions-and-focus-virtual-coworking-strangers-can-boost)
- Duolingo:[FY2024 股东信(Friend Streak)](https://capedge.com/filing/1562088/0001562088-25-000039/DUOL-8K/file/3) · [Q2 2024 股东信](https://www.sec.gov/Archives/edgar/data/1562088/000156208824000203/q2fy24duolingo06-30x24shar.htm)

**区域与准入**
- 中国 ICP:[MacRumors](https://www.macrumors.com/2023/10/03/apple-adopts-tighter-china-app-store-rules/) · [Linklaters](https://techinsights.linklaters.com/post/102j72l/china-the-new-app-filing-regime-keeps-mobile-apps-under-tight-scrutiny) · Firebase 在中国:[AppInChina](https://appinchina.co/does-firebase-work-in-china)
- 日本:[IMARC 日本健身 App 市场](https://www.imarcgroup.com/report/ja/japan-fitness-app-market) · [Astute Analytica(另一估算)](https://www.globenewswire.com/news-release/2025/09/11/3148803/0/en/Japan-Fitness-App-Market-to-Reach-US-13-39-Billion-by-2033-Astute-Analytica.html) · [运动习惯比例(厚劳省 R6,经生命保险文化中心)](https://www.jili.or.jp/lifeplan/rich/1256.html) · [体育厅 R5 运动实施率](https://www.mext.go.jp/sports/b_menu/houdou/jsa_00167.html) · [Adjust 日本 App 趋势](https://www.adjust.com/resources/ebooks/japan-app-trends/)
- 台湾:[TVBS 步行运动 App 排行](https://news.tvbs.com.tw/life/4012478) · [Apple Fitness+ 登陆台湾](https://www.bella.tw/articles/design&gadget/55096/apple-fitness-app-exercise)
- 本地化:[Distimo 研究(PocketGamer.biz)](https://www.pocketgamer.biz/data-and-research/45474/distimo-90-of-the-top-apps-delivered-in-english-but-localization-increasingly-important/)

**竞品**
- Strava:[官方价格](https://strava.com/pricing) · Ladder:[App Store(含价格)](https://apps.apple.com/zw/app/id1502936453?l=en-gb) · [joinladder.com](https://www.joinladder.com/llms.txt)
- 长尾社交健身:[Gymspot](https://apps.apple.com/app/id6756526158) · [Maxr](https://apps.apple.com/us/app/maxr-social-fitness-streaks/id6747325633) · [BEAST UP](https://apps.apple.com/us/app/id6473608948) · [Acru](https://apps.apple.com/app/id6751795232) · [Gymcircle](https://apps.apple.com/us/app/gymcircle/id6470938207)
- 同名 App:[CoFit-365](https://apps.apple.com/us/app/cofit-365/id6443740496) · [CO-FIT](https://apps.apple.com/us/app/co-fit/id1514529526) · [COFiT - Fitness](https://apps.apple.com/us/app/id6755593891)

**Apple 与工具**
- [App Store 推荐提名](https://developer.apple.com/app-store/getting-featured/) · [提名模板(建议提前 3 周)](https://www.developer.apple.com/help/app-store-connect/reference/nominations/nominations-template) · [2024 年假期审核提示](https://www.macrumors.com/2024/12/02/app-store-review-times-holidays/)
- Firebase Dynamic Links 关停:[Firebase FAQ](https://firebase.google.com/support/dynamic-links-faq/) · [Branch](https://www.branch.io/resources/blog/life-after-firebase-dynamic-links-three-paths-to-a-better-deep-linking-stack/)
- 创作者 / UGC:[Adapty:创作者 vs 投放](https://adapty.io/blog/creators-vs-paid-ads-for-subscription-apps/) · [Superwall:病毒式 App 的秘密](https://superwall.com/blog/the-secret-behind-weirdly-viral-apps)
