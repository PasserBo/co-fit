# Design: add-workout-streak

本 change 同时是**个人运动汇总**的落地:总设计([growth_card_economy_design.md](../../../growth_card_economy_design.md) §6.8、§7.1)里成长点、卡牌熟练度、汗滴都要从同一份汇总出,这里一次把形状定好,周连胜和日历是它的第一批读者。

## 1. 数据流

```
完成一张卡(RecordCompletedSessionUsecase,照旧只追加)
  └─ users/{uid}/sessions/{sessionId}      + 可选键 utcOffsetMinutes / othersExercising / followedUid
        │ onDocumentCreated(us-central1)
        ▼
  functions/ workoutSummary(src/workout_summary/)
    一个事务里:
      读 users/{uid}(不存在 = 账号已删,跳过)、stats/summary
      ├─ 汇总不存在 / schemaVersion 旧 / weekStartsOn 与配置不同 → 重建:读全部 sessions,从头折叠
      └─ 否则增量:sessionId 在 recentSessionIds 里 → 跳过(重复投递);
                  读这条记录当地日期所在的 stats/month_YYYY-MM 与 card_stats/{templateId},折叠这一条
      写 stats/summary、month 文档、card_stats 文档
        │
        ▼ 客户端 snapshots()
  今日面板「连胜」模块、运动历史页的连胜行与日历
```

- 客户端**不写**汇总,也不自己算连胜:服务端把「现在连胜几周、到哪天为止还算数、本周几天 / 要几天」都写进汇总,客户端只拿今天的日期去比。换规则(按天、加冻结)只改服务端。
- 触发器至少投递一次:用 `recentSessionIds`(最近 30 条)去重。重建时取**写入时间**最新的 30 条,所以和重建同时到达的记录不会被算两次,也不会漏。
- 离线完成的卡等联网后才写到服务端,汇总那时才更新;在那之前连胜与日历显示旧值(今日进度不受影响,它照旧从本机缓存的记录算)。

## 2. 运动记录新增的可选键(`users/{uid}/sessions`)

| 键 | 类型 | 含义 |
|---|---|---|
| `utcOffsetMinutes` | int,−840…840 | 完成时设备当地时间与 UTC 的差。服务端用 `completedAt + 时差` 得到当地日期 |
| `othersExercising` | bool | 完成那一刻,自己加入的任一房间里有别人也在做一张卡(与埋点 `others_exercising` 同一口径,`roomCompanyOf`) |
| `followedUid` | 非空字符串 | 这张卡是跟着谁做的(`add-follow-card` 用,本 change 只放行键) |

- 「一起做」= `othersExercising == true` 或有 `followedUid`。被结束后补记的记录没有这两项(不知道当时房间里有谁),不算一起做。
- 旧记录没有时差:依次用汇总里上次记下的时差、最近登记的设备时差、0。

## 3. 汇总文档(只有服务端写;本人可读、可删)

`users/{uid}/stats/summary`

| 字段 | 含义 |
|---|---|
| `schemaVersion` | 现在是 1。形状有不兼容改动时 +1,旧汇总在下一条记录到达时重建 |
| `weekStartsOn` | 一周从星期几开始(1 = 周一)。和配置不同时重建 |
| `utcOffsetMinutes` | 最近一条记录的时差(旧记录回填用) |
| `totalCards` | 完成的卡,全部 |
| `countedCards` | 计入奖励的卡:每个当地日的前 N 张(N = `dailyRewardCap`,起步 12) |
| `togetherCards` | 计入奖励的卡里「一起做」的张数 |
| `growthPoints` | 成长点:每张计入的卡 +1,一起做再 +`togetherBonus`。只增不减(重建时取新旧较大者)。本 change 只记数,不显示 |
| `typeCounts` | 类型 → 张数(全部卡;以后派别用) |
| `activeDays` | 出过牌的当地日总数 |
| `firstActiveDate` / `lastActiveDate` | `YYYY-MM-DD` |
| `weekDays` | 周的第一天 `YYYY-MM-DD` → 那一周出过牌的天数;只留最近 104 周 |
| `streak` | `{current, longest, target, latestQualifiedWeek, aliveThrough}`,见 §4 |
| `period` | `lastActiveDate` 所在那一周:`{start, end, days, target, qualified}` |
| `recentSessionIds` | 最近处理过的 30 条记录 id(去重) |
| `updatedAt` | 服务端时间 |

`users/{uid}/stats/month_YYYY-MM`:`{month: 'YYYY-MM', days: {'1': 2, '15': 3}, updatedAt}`——每天完成几张。日历读它;「当天第几张」的上限判断也读它,所以乱序到达的旧记录(离线补传)也算得对。

`users/{uid}/card_stats/{templateId}`:`{templateId, total, counted, together, firstAt, lastAt, updatedAt}`——每张卡做过几次。本 change 只写不读,`add-card-mastery` 用 `counted` 算档位。`templateId` 含 `/` 的不记。

## 4. 连胜怎么算(纯函数,`logic.ts`)

- 一周 = 从 `weekStartsOn` 开始的 7 个当地日。一周里出过牌的天数 ≥ `activeDaysPerWeek`(起步 3),这周**算数**。
- `current`:从「最近活跃的那一周」往回数连续算数的周数;那一周自己还没算数时,从它的前一周开始数(本周还在进行中,不算断)。
- `latestQualifiedWeek`:`current` 里最近的那一周;`aliveThrough` = 它的下一周的最后一天。客户端:今天 ≤ `aliveThrough` → 连胜还在;过了 → 断了,显示「重新开始」与 `longest`。
- `longest`:只增(每次取已存值与窗口内最长一段的较大者)。
- `period`:客户端判断今天在不在 `[start, end]`;在 → 本周 `days / target`;不在(新的一周还没出过牌)→ `0 / target`。

规则换成别的(按天 + 冻结等)时,只要仍然写出 `streak` 与 `period` 这两块,客户端不用改;需要的原始数据(每天张数)在 month 文档里,改规则后 `schemaVersion + 1` 触发重建即可。

## 5. 配置是内容

Remote Config **服务端模板**字符串参数 `workout_summary_config`(JSON),缺失或解析失败用内置默认:

```json
{"dailyRewardCap": 12, "togetherBonus": 1, "activeDaysPerWeek": 3, "weekStartsOn": 1}
```

- `dailyRewardCap`、`togetherBonus` 改了只影响之后的记录。
- `activeDaysPerWeek` 改了,下一条记录到达时连胜按新门槛从 `weekDays` 重算(`longest` 不会变小)。
- `weekStartsOn` 改了会触发重建。

## 6. 回填

汇总不存在时的第一次触发会读这个人全部的运动记录从头算:张数、活跃天、每周天数、连胜、每月每天的张数、每张卡的次数都回填;「一起做」只有带 `othersExercising` / `followedUid` 的记录才算。更新后还没出过牌的老用户暂时没有汇总(连胜模块与日历不出现),出一张牌后就有了——TestFlight 阶段用户很少,不另做「主动要求回填」的接口。

## 7. 安全规则

- `sessions`:放行 §2 的三个可选键并校验类型与范围,其余不变(仍然只追加)。
- `users/{uid}/stats/{docId}`、`users/{uid}/card_stats/{cardId}`:本人 `read`、`delete`(账号删除要先列出再删),`create` / `update` 一律拒绝(只有服务端写)。
- `FirebaseUserDataEraser._subcollections` 增加 `stats`、`card_stats`。
- 触发器写之前确认 `users/{uid}` 还在,避免账号删除后晚到的记录把汇总又建出来。

## 8. 客户端

- `lib/features/workout_stats/`:汇总与月份的 entity、repository 接口与 Firestore 实现(`snapshots()`)、provider。以后成长、熟练度也读这里。
  - ⚠️ 第一帧可能来自本地缓存:只用于显示,不据此做任何写入或清理。
- `lib/features/streak/`:`domain/streak_status.dart`(纯函数:汇总 + 今天 → 显示什么);今日面板模块 `streak`;运动历史页的连胜行与日历(纯展示组件 + 读 provider 的 view)。
- 今日面板默认布局在 `daily_progress` 后面加 `streak`;没有汇总时模块状态为 empty(不出现)。
- 模块显示的值在服务端的新汇总到达时更新(通常在完成后几秒内,不和完成庆祝的节拍对齐——汇总比庆祝晚到);本周刚算数的那一次有一下强调(火苗放大回弹 + 触感)。
- 文案四语进文案表(分区 `@_STREAK`);日期用 `l10n_dates`。

## 9. 风险与取舍

- 每条运动记录多一次函数调用和 3–4 次文档读写,量很小。
- 冷启动的函数要几秒,完成后连胜模块可能晚几秒才变;今日进度不依赖它。
- 「一起做」由客户端上报,可以伪造;奖励只是外观,收益很低(总设计 §6.8 的判断)。
- 首次重建要读全部运动记录,重度用户一年约两千条,只发生一次。
