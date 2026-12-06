# Board

> **上线前的顺序、日程与取舍线:[docs/release/launch_plan.md](../release/launch_plan.md)**(2026-12-05)。下表前五行是上线前要做的新 change(已确认),第六行屏蔽用户(2026-12-05 用户决定进首发);其余进行中的 change 上线前只剩真机走查与归档。
> **整体现状(哪些完成、哪些没完成)见 launch_plan.md §0,2026-12-06 更新。**
> ⚠️ 2026-12-05 核对:下面几行原先写的「代码完成未提交」「等确认规则 diff」已过时——代码都在 main 上,`firestore.rules` 已随 11/25–11/29 的推送部署成功,功能在 1.0.0 (6) / (7) 里。各 change 的 tasks.md 已于 2026-12-05 逐条对账(总计划 L0)。

| Change | State | Next step | Owner |
|---|---|---|---|
| [add-invite-landing](changes/add-invite-landing/proposal.md) | accepted | **上线前必须**(L1)。首发不买域名,用项目自带的托管地址,App 里留好切换点。下一步:写 delta 与 design(T3);用户给 CI 服务账号加托管部署权限(T1b),见 [tasks.md](changes/add-invite-landing/tasks.md) | agent(T3)· me(T1b) |
| [add-i18n](changes/add-i18n/proposal.md) | in-progress | **上线前必须**(L2:英文、日文、简中;繁中应做)。已完成:框架、全部界面文案(room / invite、错误提示、法律文档英日译本于 2026-12-06 推送 main `fc4310b`)、官方卡名四语、推送按接收者语言、memo 配置文案。规则(设备登记多一个 `locale` 键)已部署,官方卡已同步,推送函数已本机部署(CI 仍缺权限)。本地化完成前不推外部测试组。下一步:T18 模拟器四语走查,之后打新包推外部;等用户过目卡名译名、行为规格、用语表,见 [tasks.md](changes/add-i18n/tasks.md) | me(译名、用语、走查) |
| [add-launch-analytics](changes/add-launch-analytics/proposal.md) | accepted | **上线前必须**(L3)。先在事件表登记(T1,事件名上线后不能改,要用户过目),见 [tasks.md](changes/add-launch-analytics/tasks.md) | agent |
| [add-launch-safety-net](changes/add-launch-safety-net/proposal.md) | accepted | **上线前必须**(L4,更新提示 + 公告 + 崩溃上报全部进首发)。从 delta(T1)与规则(T2)开始,见 [tasks.md](changes/add-launch-safety-net/tasks.md) | agent |
| [move-realtime-auth-to-server](changes/move-realtime-auth-to-server/proposal.md) | in-progress | **上线前必须**(L5,两步都进首发)。T1 完成:权限清单已写好。**下一步用户做 T2**:Ably 控制台把现有 key 收紧为资源 `room:*`、能力只留 Publish / Subscribe / Presence(十分钟);短期凭证依赖 Functions 的 CI 部署修好,见 [tasks.md](changes/move-realtime-auth-to-server/tasks.md) | me(T2) |
| [add-block-user](changes/add-block-user/proposal.md) | in-progress | **进首发(2026-12-05 用户决定),第一档代码已写完,2026-12-05 已推送 main、规则与服务端推送过滤都已部署;未走查**:单向隐藏 + 推送双向断开。全量测试通过(App 552 条,服务端单测 24 + 模拟器 33 条);没在模拟器 / 真机上跑过,房间主页面的过滤接线没有自动化测试。下一步在用户:读规格(T2)、事件名(T15)、条款文字(T19——改动已随推送公开,文字还没逐句确认)→ 双账号走查(T23、T24)。房间页的几个文件 `add-i18n` 后面还要抽文案。见 [tasks.md](changes/add-block-user/tasks.md) | me |
| [add-card-tags](changes/add-card-tags/proposal.md) | in-progress | **进首发(2026-12-06 用户决定)**。标签词表、40 张卡的标注、8 张新运动零食卡(已转正)、App 读取标签、牌库场景筛选、卡面图标与详情标签、四语文案都已写好,测试通过,**2026-12-06 已推送 main(`f2eeb09`),线上官方卡已是 40 张**;App 侧已在 1.0.0 (8) 里。下一步在用户:过目标注与新卡(T6)、真机看一眼筛选条(T14)、译名校对(T9b);今日推荐按标签选卡(T12)不在首发,见 [tasks.md](changes/add-card-tags/tasks.md) | me |
| [complete-motion-clips](changes/complete-motion-clips/proposal.md) | in-progress | **进首发**。40 张官方卡都有专属动作(新做 27 个)+ 椅子 / 桌子 / 墙道具;「官方卡必须有专属动作」由单测守住。代码写完、测试通过,2026-12-06 已推送 main。下一步在用户:真机在房间里看一遍(T9),决定偏弱的几个动作重做还是保留(T10),见 [tasks.md](changes/complete-motion-clips/tasks.md) | me |
| [redesign-card-face](changes/redesign-card-face/proposal.md) | in-progress | **进首发**。卡面改成小人姿势卡(牌库 / 详情 / 创建预览 / 手牌)+ 类型花色 + 时长如实显示;无设计稿,按方向文档线框做的种子版本。代码写完、测试通过,2026-12-06 已推送 main,**未在真机看过**。下一步在用户:真机四种语言各看一眼(T8)、花色与图标要不要设计出图(T9)、商店截图重拍(T10);卡背与翻牌没做,见 [tasks.md](changes/redesign-card-face/tasks.md) | me |
| [add-official-decks](changes/add-official-decks/proposal.md) | in-progress | **进首发**。官方牌组清单 9 副(随 App 打包),新用户播种其中 5 副,默认手牌「随手动一动」;只做数据,浏览入口等牌组管理方式调整(用户 2026-12-06)。代码写完、测试通过,2026-12-06 已推送 main。下一步在用户:过目牌组名字与组成(T6)、新账号走一遍(T7),见 [tasks.md](changes/add-official-decks/tasks.md)。2026-12-06 改:官方牌组不改就直接用,新用户不再播种副本,默认手牌直接是官方「随手动一动」(T13 取消);**T12 已完成**(和 `redesign-deck-flows` 同一批,2026-12-06 已推送 main `bdb75ae`)。 | me |
| [add-room-create-and-discovery](changes/add-room-create-and-discovery/proposal.md) | in-progress | 2026-12-05 对账:代码从 1.0.0 (4) 起在包里,agent 任务全部完成。剩真机双账号走查(T11)和「审核演示房间是否公开」的决定(T12),之后归档 | me |
| [add-ai-coach-beta](changes/add-ai-coach-beta/proposal.md) | in-progress | **暂停中**:2026-11-27 上线前暂时关闭(远程开关 `beta_ai_coach_enabled` 未配置 = 关,debug 也不再强制显示);重开前先处理日志清理 / 超时 / 报错文案,M2 需先启用 Firebase AI Logic | me |
| [add-home-sheet](changes/add-home-sheet/proposal.md) | in-progress | 2026-12-05 对账:**唯一还要写功能代码的进行中 change**——App 被系统结束后重开时补播庆祝没实现(T13 的一半);房间页一侧没有自动化测试(T11、T12);模拟器走查(T7)、两份文档(T17)未做。之后真机手感与完整走查(T8、T19),见 [tasks.md](changes/add-home-sheet/tasks.md) | agent → me |
| [add-usage-analytics](changes/add-usage-analytics/proposal.md) | in-progress | 2026-12-05 对账:M1 在 1.0.0 (7) 里;M2 已移到 `add-launch-analytics`。剩用户三件:ASC 的 App 隐私表(T5,**提交审核前必须改**)、后台确认事件(T6)、建漏斗(T7),之后归档,见 [tasks.md](changes/add-usage-analytics/tasks.md) | me |
| [add-daily-card-goal](changes/add-daily-card-goal/proposal.md) | in-progress | 2026-12-05 对账:在 1.0.0 (6) 里,agent 任务全部完成。剩真机确认数字变化的时机与达成反馈(T8),之后归档,见 [tasks.md](changes/add-daily-card-goal/tasks.md) | me |
| [add-workout-streak](changes/add-workout-streak/proposal.md) | idea | 今日面板的连胜模块 + 历史页日历;design 需规划个人运动汇总与可替换的连胜规则 | agent |
| [add-workout-reminder](changes/add-workout-reminder/proposal.md) | idea | 依赖 add-daily-card-goal;落地体验待首屏方案 | agent |
| [add-avatar-unlocks](changes/add-avatar-unlocks/proposal.md) | idea | 依赖 add-workout-streak;里程碑与奖励做成独立清单 | agent |
| [add-workout-memo](changes/add-workout-memo/proposal.md) | in-progress | 2026-12-05 对账:在 1.0.0 (6) 里,规则已部署。剩模拟器截图(T6,或由真机走查代替)与真机走一遍(T8),之后归档,见 [tasks.md](changes/add-workout-memo/tasks.md) | me |
| [add-character-page](changes/add-character-page/proposal.md) | idea | 把「我的」拆成小人页 + 设置,运动记录归小人;排在 add-workout-memo 之后;有 5 个待定问题 | me |
| [add-follow-card](changes/add-follow-card/proposal.md) | idea | 方向文档 C3:点正在运动的朋友 → 跟着做同一张卡、两个小人同拍、一起庆祝。等用户决定做不做;4 个待定问题 | me |
| [add-scene-recommendations](changes/add-scene-recommendations/proposal.md) | idea | C4 的剩余部分(`add-official-decks` 只做了数据):首次进入问「在哪儿动」来决定默认手牌;今日推荐按时间段 × 场景标签。等用户决定 | me |
| [add-character-growth](changes/add-character-growth/proposal.md) | idea | C7:按张数成长 + 一起做的加成、阶段可见、习惯动作、免费身体色(前提:好友状态从身体变色改为描边,需设计 #6c);依赖 `add-workout-streak` 的个人汇总;小人页仍归 `add-character-page` | me |
| [add-room-weekly-goal](changes/add-room-weekly-goal/proposal.md) | idea | C8:房间本周共同目标 + 本周卡 + 场地装饰;只奖励、不连坐、不排名 | me |
| [add-avatar-customization](changes/add-avatar-customization/proposal.md) | idea | C9:汗滴(按张数)换外观、月度限定、付费形象包;依赖 `add-character-growth`;收费形态待定 | me |
| [add-deck-sharing](changes/add-deck-sharing/proposal.md) | idea | C10:浏览官方牌组并收下、分享自己的牌组(收下的是副本);默认等牌组管理与浏览方式调整时一起设计;牌组名规则已定(官方名按看的人的语言、用户写的原样,2026-12-06) | me |
| [redesign-deck-flows](changes/redesign-deck-flows/proposal.md) | in-progress | **进首发**(用户 2026-12-06:做完再首发)。牌组动线:牌库分「卡牌 / 牌组」,官方牌组在牌组段下半部分,**不改就直接用、要改才「复制并编辑」**(不再确认);卡片详情勾选进哪副;牌组详情(我的 / 官方);组牌页取代加卡弹层;房间两步改手牌;埋点已接。2026-12-06 agent 部分全部完成,并经独立审查修了组牌页自己关掉、连点建两副、删除时多关一页等 9 处问题;analyze / 全量测试 / rules 模拟器测试 / 小屏大字布局检查通过;2026-12-06 已推送 main(`bdb75ae`),rules 已由 CI 部署成功,打进 1.0.0 (9) 上传 TestFlight(内部组)。下一步在用户:在 (9) 上走一遍(T15)、文案校对(T16)、场景分组(T17),见 [tasks.md](changes/redesign-deck-flows/tasks.md) | me |
| [add-card-packs](changes/add-card-packs/proposal.md) | idea | 新官方卡以卡包上线:房间 / 牌库 / 小圆点提示,拆包仪式,档案;新卡拆了才出现(用户 2026-12-06)。依赖清单上线(`add-official-decks` T10)| me |
| [add-card-prescription](changes/add-card-prescription/proposal.md) | in-progress | 2026-12-05 对账:在 1.0.0 (6) 里,规则与官方卡数据已部署。剩一份文档(T7,agent)与真机看手牌小卡、自建卡表单(T6),之后归档,见 [tasks.md](changes/add-card-prescription/tasks.md) | agent(T7)· me(T6) |
| [add-partner-start-push](changes/add-partner-start-push/proposal.md) | in-progress | 2026-12-05 对账:在 1.0.0 (7) 里,agent 任务全部完成。剩:**CI 部署 Functions 的权限**(T19 B:给 CI 的服务账号在 `cofit-lmdyd@appspot.gserviceaccount.com` 上加「Service Account User」角色;上线前有三个 change 要改服务端,先修)、隐私说明过目(T20)、真机双账号走查(T21),见 [tasks.md](changes/add-partner-start-push/tasks.md) | me |
