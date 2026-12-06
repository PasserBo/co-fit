# Proposal: 给小人换装——用运动攒的汗滴换外观,另有少量付费形象包

> State: idea · Updated: 2026-12-06

## Intent

成长第一版(`add-character-growth`)只给了身体颜色。换装是养成的第二步,也是 CoFit 将来的收入来源:外观会被房间里的朋友看见,本身就有社交展示的价值。沿用 [avatar_system_design.md](../../../avatar_system_design.md) §5 的路线(槽位、软货币、免费物品、月度限定、付费形象包),但按「运动零食」的定位调整:汗滴按完成的张数产出,不按分钟。

怎么知道有效:换过装的用户 D30 留存;汗滴的消耗率;付费包的购买率与退款率。

## Scope

In scope:
- 外观槽位:身体花纹、头饰、眼镜、光圈特效、庆祝特效;每个槽位有哪些物品是内容清单。
- 汗滴:每完成一张卡获得(每天上限与成长相同),只能用来换外观,不能用钱买。
- 大部分物品用汗滴换;少数只能通过里程碑(`add-avatar-unlocks`)或活动获得。
- 每月一件限定物品,当月运动满若干天可以领取。
- 形象编辑器:先试穿再保存;朋友在房间里看到的是保存后的样子。
- 付费:一次性买断的形象包(每包 4–6 件,至少一件庆祝特效),可以恢复购买。付费只卖外观:不卖动作、不卖连胜冻结、不影响任何数值;不做抽卡,不做需要充值的货币。

Out of scope:
- 订阅(CoFit+)。
- 物品交易、赠送(以后可以和「明信片」一起考虑)。
- 卡面上的小人穿自己的外观(`redesign-card-face` 的后续)。

## Capabilities
- `avatar-customization`(new)
- `purchases`(new)

## Approach

按 `avatar_system_design.md` §5 与 `avatar_implementation_plan.md` 的 P3–P4 推进,改两处:汗滴按张数产出;形象数据随运动状态同步给房间里的人(和身体颜色走同一条路)。付费走 Apple 应用内购买,需要用户在 App Store Connect 签付费协议、建商品并过审核。

## Decisions
- 2026-12-05: 方向文档 §4.2 第 4 条:先成长、后换装;§4.5 列为成长 2.0(§6 C9)。
- 2026-12-06: 立为提案 — 用户:把剩下的 C3、C4、C7、C8、C9、C10 都写成简易 change。

## Open questions
- 收费形态:设计文档推荐先做一次性形象包、不做订阅和充值货币(该文档 §9 第 4 条,用户未确认)。
- 首批物品数量和美术来源。
- 定价档位;汗滴的产出与物品价格。
- 是否等成长第一版上线、看过数据再做?(默认:是)

## Links
- 方向: [docs/positioning_product_expansion.md](../../../positioning_product_expansion.md) §4.5、§6 C9
- 设计: [avatar_system_design.md](../../../avatar_system_design.md) §5、[avatar_game_references.md](../../../avatar_game_references.md)
- 依赖: `add-character-growth`(身体颜色与状态显示的改动是前提)
- 相关: [add-avatar-unlocks](../add-avatar-unlocks/proposal.md)
