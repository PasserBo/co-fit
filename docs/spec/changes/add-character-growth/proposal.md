# Proposal: 小人会长大——每完成一张卡就长一点,朋友看得见

> State: idea · Updated: 2026-12-06

## Intent

小人现在只有动作,没有成长:做过 100 张卡和做过 1 张卡的小人一模一样。养成是 CoFit 的三根支柱之一,而 Finch 这类 App 证明了「为了它回来」是有效的。CoFit 的成长要满足三点:按**张数**算,不按分钟(运动零食:30 秒和 90 秒的卡同样算一次);和朋友一起做的那张多算一点(小团体);成长在房间里被朋友看见。同时让每个人选一个自己的身体颜色,在小团体里一眼认出谁是谁。

怎么知道有效:升阶前后的出牌频率;选了身体色的用户 D7 留存;没出牌的日子里小人页被打开的比例(配合 `add-character-page`)。

## Scope

In scope:
- 成长点:每完成一张卡 +1,每天计入的上限是内容(起步 12 张);完成时房间里有别人也在运动,或这张是跟着朋友做的,再 +1。
- 约 5 个成长阶段,在房间里好友大小(46px)的小人上也看得出来;具体视觉交给设计,要过剪影测试,不用「头顶长叶子 / 开花」。
- 升阶时有庆祝,房间里的朋友也看得到。
- 习惯动作:小人待机时偶尔做一下自己最常做的那个动作的迷你版,朋友在房间里也看得到。
- 身体颜色:首次进入时选一种(约 6 种,可以跳过,之后可以改);朋友在房间里看到的是我选的颜色,改了很快生效。
- 朋友的运动状态(运动中 / 暂停 / 挂机)不再用整个身体变色表示,改成沿身体的描边和脚下光圈,把身体颜色让给用户。
- 只奖励不惩罚:不运动不会掉阶段、不会生病。

Out of scope:
- 小人页本身(`add-character-page`,成长在那里展示)。
- 里程碑解锁新动作 / 配色(`add-avatar-unlocks`)。
- 换装、汗滴、商店、付费(`add-avatar-customization`)。
- 房间的共同进度(`add-room-weekly-goal`)。
- 卡面上的小人穿自己的颜色(`redesign-card-face` 的后续)。

## Capabilities
- `character-growth`(new)
- `room-member-status`(new:好友的运动状态在房间里怎么显示——从身体变色改为描边与光圈)

## Approach

成长点和阶段从「个人运动汇总」推算。这份汇总 `add-workout-streak` 本来就要做(累计张数、活跃天数、连胜),设计时把成长点和「一起做」的次数一并放进去,避免以后再迁移一次数据。身体颜色和成长阶段随运动状态一起同步给房间里的人。状态显示的改法(设计 #6c,`avatar_bean_spec.md` §4 已有方向)要先出设计。

## Decisions
- 2026-12-05: 方向文档 §4.2–§4.3:成长按张数、加一起做的加成、先成长后换装、免费身体色以状态色迁移为前提(§6 C7)。
- 2026-12-06: 立为提案;小人页沿用已有的 `add-character-page`,本 change 只管成长 — 用户:把剩下的 C3、C4、C7、C8、C9、C10 都写成简易 change。

## Open questions
- 阶段的视觉(光圈环数、胸前徽记或别的)— 需要设计。
- 每天上限 12 张、一起做 +1,是否合适?
- 已有运动记录要不要回填成长?(默认:回填张数;「一起做」的加成不回填,旧记录里没有这项信息)
- 身体颜色几种,在哪一步选?

## Links
- 方向: [docs/positioning_product_expansion.md](../../../positioning_product_expansion.md) §4.2–§4.4、§6 C7
- 依赖: [add-workout-streak](../add-workout-streak/proposal.md)(个人运动汇总)
- 相关: [add-character-page](../add-character-page/proposal.md)、[add-avatar-unlocks](../add-avatar-unlocks/proposal.md)、[avatar_system_design.md](../../../avatar_system_design.md) §5.6、[avatar_bean_spec.md](../../../avatar_bean_spec.md) §4
