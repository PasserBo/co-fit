# Design: redesign-deck-flows(与 add-official-decks T12 一起做)

> 2026-12-06 · 动线与线框见 [docs/deck_flows.md](../../../deck_flows.md);行为见 `specs/decks/spec.md` 和 `add-official-decks` 的 delta。

## 1. 手牌指向哪副牌组

`users/{uid}.activeDeckId` 仍是唯一的「当前牌组」偏好,值有两种:

| 值 | 含义 |
|---|---|
| `official:<官方牌组 id>` | 直接用官方牌组(不复制) |
| 其他字符串 | 我的牌组的文档 id |

规则对 `activeDeckId` 只检查是字符串,**不用改**。前缀与解析集中在 `action/domain/deck_ref.dart`。

手牌的解析(纯函数 `resolveActiveDeck`,`action/domain/playable_deck.dart`):

1. 指向官方 → 清单里有这副 → 用它;清单里没有(下线了)→ 走 3。
2. 指向我的牌组 → 找到 → 用它;找不到 → 走 3。
3. 我的牌组不为空 → 第一副(沿用旧行为:旧用户不受影响)。
4. 否则 → 默认官方牌组(清单里第一副 `seed: true`;没有就第一副)。

新用户什么都不写:没有 `activeDeckId`、没有牌组 → 第 4 步给出「随手动一动」。所以 T12 里「不再播种」就是「不写任何东西」。

**兜底牌组**(`EnsureFallbackDeckUsecase`,取代 `SeedDefaultDecksUsecase`):卡已读到、我的牌组为空、默认官方牌组里一张卡都对不上线上卡时,建一副 `deck_1`(名字取当时系统语言的「我的牌组」,前 5 张卡)并设为手牌。只为「线上卡集很旧 / 清单读不到」这种极端情况兜底。

> 偏差(2026-12-06 agent 决定保留,用户可改):add-official-decks delta 写的是兜底牌组「名字按当前语言显示」;实现是**建牌组那一刻**的语言(和旧播种一致)。让它跟语言变需要「默认名」标记,属于 `add-deck-sharing` 的「新建的空白牌组用按语言显示的默认名」,这次不做。

**下线的官方牌组**:清单随 App 打包,下线 = 新版本的清单里没有它,旧数据也随之消失,所以正在用它的人退回自己的第一副牌组,没有就退回默认官方牌组(第 1 步 → 第 3 / 4 步;`playable_deck_test.dart` 锁住)。proposal 原来的默认答案「正在用的人照常能用」要等清单搬到线上(`add-official-decks` T10)或清单里保留「已下线」条目才做得到,见 proposal Decisions。

## 2. 我的牌组文档多两个可选键

`users/{uid}/decks/{deckId}`:

| 键 | 类型 | 何时写 |
|---|---|---|
| `officialDeckId` | string | 从官方牌组复制(或复制一副「指向官方」的牌组)时 |
| `nameEdited` | bool | 与 `officialDeckId` 一起写;用户改名后为 true |

- 只有带 `officialDeckId` 的牌组才写这两个键;旧牌组的写入与现在完全一样(规则没部署前也不受影响)。
- `name` 仍必填:副本存复制那一刻的官方名,给旧版本 App 看。存之前截到 20 个字(`clampDeckName`):1.0.0 (8) 及更早的版本每次保存牌组都校验名字 ≤ 20,存得更长会让旧版本改不了这副牌组,所以上限这次不放宽。英文官方名有 22–25 个字的,显示不受影响(按语言显示完整官方名);改名时输入框预填的完整官方名超出上限,要先删短才能保存(输入框标红、计数提示)。
- 显示名(`deckDisplayNames`,纯函数):`officialDeckId != null && !nameEdited` → 当前语言的官方名(清单里找不到就用存的 `name`);同一副官方牌组的多份未改名副本,按创建顺序从第二份起带编号(编号格式在文案表 `actionDeckCopyNumbered`)。其余 → 存的 `name`。
- 改名:输入框预填显示名;文字没变 = 不保存;变了 → `name` = 新文字,`nameEdited` = true。

### rules diff(要用户过目后随 push 部署)

```diff
     function hasValidDeckShape(data) {
       return data.keys().hasAll([
           'deckId',
           'name',
           'cardTemplateIds',
           'createdAt',
           'updatedAt',
         ]) &&
         data.keys().hasOnly([
           'deckId',
           'name',
           'cardTemplateIds',
           'createdAt',
           'updatedAt',
+          'officialDeckId',
+          'nameEdited',
-        ]);
+        ]) &&
+        (!data.keys().hasAny(['officialDeckId']) || isNonEmptyString(data.officialDeckId)) &&
+        (!data.keys().hasAny(['nameEdited']) || data.nameEdited is bool);
     }
```

旧版本 App(1.0.0 (8) 及以前)更新牌组时只写 `name` / `cardTemplateIds` / `updatedAt`,两个新键原样留着,规则照样通过;旧版本给副本改名不会把 `nameEdited` 置 true(只影响内部测试组,接受)。

## 3. 读模型

`PlayableDeck`(`action/domain/playable_deck.dart`,不是 freezed,纯派生):

```
ref            // 写进 activeDeckId 的值
kind           // mine | official
cardIds        // 原样(含线上没有的 id;显示时再过滤)
mine?          // ActionDeck
official?      // OfficialDeck
basedOnOfficialId // 我的副本记的来源 / 官方牌组自己的 id
```

显示名不在这里(要语言和编号),由 presentation 用 `deckDisplayNames` 算好传给纯组件。

provider(`action/provider/action_decks_provider.dart`):

- `actionDecksProvider`:我的牌组(先跑兜底)。
- `activePlayableDeckProvider`:解析后的手牌牌组(取代 `activeDeckProvider`;后者保留为「手牌是我的牌组时的那副」,给旧调用点)。
- `activeHandProvider`:不变(过滤线上没有的卡)。
- `deckDisplayNameProvider` 系列:`myDeckDisplayNamesProvider`(id → 显示名)、官方名直接用 `OfficialDeck.name`(清单已按系统语言取)。
- `recentDeckRefsProvider`:最近用过的牌组(本机,SharedPreferences,按用户分键 `cofit.recent_decks.v1.<uid>`,最多 6 条,显示时去掉正在用的、取前 3)。

## 4. 页面

| 页面 / 组件 | 文件 | 说明 |
|---|---|---|
| 牌组段 | `widget/deck_list_body.dart`(纯) | 我的(含空状态)+ 官方区;行组件共用 |
| 官方行性格一行 | `domain/deck_traits.dart` | 共有场景(取全部可用卡的交集,最多 2 个)+ 总秒数 |
| 卡牌段来源筛选 | `domain/card_source_filter.dart` + `widget/library_tab_body.dart` | 全部 / 官方 / 我做的 |
| 新建起点 | `view/new_deck_sheet_view.dart` | 三个起点;「从官方牌组」先列官方牌组 |
| 牌组详情 | `view/deck_detail_page_view.dart` | 按 ref 打开,两种状态;不再是编辑器 |
| 组牌页 | `view/deck_builder_page_view.dart` | 本地状态立即生效,写入排队;撤销 = 恢复上一份 cardIds |
| 卡片详情 | `view/card_detail_sheet_view.dart` | 勾选我的牌组、新建并加入、收录它的官方牌组、从手牌拿掉 |
| 房间换牌组 | `widget/deck_switcher.dart`(纯)+ `room_main_view.dart` | 正在用(编辑 / 详情)+ 最近 3 副 + 全部牌组(两部分) |
| 复制官方 / 编辑前确认 | `presentation/deck_actions.dart` | 页面共用的「打开详情 / 用这副 / 复制再编辑」流程 |

旧的「加卡弹层」(`deck_add_cards_sheet_view.dart`)删除。

写入失败的处理:组牌页与卡片详情的勾选都先改本地显示,写入失败再恢复并提示。写入沿用现有仓库的 `await`(Firestore 离线时会等到恢复连接);组牌页把写入串成队列,不会乱序覆盖。

## 5. 不做 / 留到以后

- 官方牌组按场景分组的架子:分组还没定(proposal Open questions),先按清单顺序一列。官方牌组多到放不下时的二级页也不做(现在 9 副)。
- 卡片详情里的「来自卡包」、新卡角标(`add-card-packs`)。
- 牌组封面、发牌动画(研究文档 B1–B2)。
- 埋点:proposal 的「怎么知道有效」需要新事件(用官方牌组、从房间进组牌、新建起点),事件名上线后不能改,先登记到 `docs/analytics/events.md` 由用户过目再接(tasks T14)。
