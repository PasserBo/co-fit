# CoFit 用户流程与页面完成度(2026-10-22 盘点,2026-10-26 更新)

> 盘点基准:`main` @ 034a161 之后的工作树(最近更新至 da48ef9)。架构总览见 [project_overview.md](project_overview.md)。设计进度明细仍以 [ui_overhaul/STATUS.md](ui_overhaul/STATUS.md) 为准,本文只回答两个问题:**用户能走通哪些路径**、**每个页面离上架差什么**。
>
> 状态图例:✅ 可上架 / 🟡 可用但有占位或已知边界 / ⛔ 阻塞上架 / ⬜ 未做(v2)

## 1. 导航骨架

```
main() ──► AuthGatePage(三态门控)
            ├─ authState loading ──────────────► Splash
            ├─ user == null ──────────────────► 有滞留邀请链接 / 演示已看过 ► LoginPageView
            │                                   首次启动(未看过) ──────► WelcomeTourView(演示房间)─跳过/登录─► LoginPageView
            ├─ profile loading ───────────────► Splash(防闪)
            ├─ profile == null ───────────────► OnboardingPageView
            └─ profile != null ───────────────► InviteLinkGate ▸ AppShell
                                                   ├─ [房间] RoomMainView
                                                   ├─ [牌库] CardLibraryPage
                                                   └─ [我的] MyPageView
```

- AppShell = `IndexedStack` + 左上悬浮 dock(房间/牌库/我的 三槽位),无底部导航。
- 工具页一律 `Navigator.push` 压栈,带返回 AppBar;表单与确认类一律 bottom sheet / dialog。
- 深链(`cofit://room/<id>?h=<hash>`)在登录前到达会滞留,登录后由 `InviteLinkGate` 弹邀请预览。

## 2. 用户流程

### F1 首次进入 → 演示房间 → 登录 → 起名

```
WelcomeTourView(仅首次启动,离线可用)
  ├─ 示例小人 ×3(标注「示例」)+ 自己 + 4 张演示卡 + 三步引导气泡
  ├─ 打出一张卡 ──► 本地会话(缩短到 10s)──► HUD 倒计时 ──► 完成 ──► 收尾卡「登录,把好友叫进来」
  └─ 右上「跳过」/ 收尾卡登录 ──► 标记已看过 ──► LoginPageView
LoginPageView ─(Apple / Google / 邮箱)─► OnboardingPageView(昵称必填)─► AppShell[房间]
     └─ 邮箱:注册 / 登录 / 忘记密码(重置邮件)
```

| 步骤 | 状态 | 备注 |
|---|---|---|
| 登录前演示房间 | ✅ | 2026-11-18(规格 [spec/capabilities/welcome-tour](spec/capabilities/welcome-tour/spec.md)):首次启动先进演示,邀请链接冷启动优先走登录页;看过/跳过/登录过后不再出现;演示不写任何云端数据。真机走查通过,随 1.0.0 (3) 上 TestFlight |
| 三种登录 | ✅ | Apple 2026-09-17 真机验证;**Google 登录由 Remote Config `auth_google_enabled` 控制,默认关**(2026-10-26,uid 不互通问题解决前不开放) |
| 登录页法律条款链接 | ✅ | 2026-10-26:「登录即表示同意《用户协议》与《隐私政策》」,外开 GitHub Pages |
| 取消登录 | ✅ | `AuthCancelledException` 静默 |
| Onboarding 起名 | ✅ | 空名禁用 CTA |
| Onboarding 形象区 | 🟡→✅ | 原「形象定制 即将上线」角标 + toast,本次盘点已移除(审核指南 2.1 不接受占位) |

### F2 房间:进入 → 看小人 → 打牌运动

```
AppShell[房间]
  ├─ 无房间:空态 ──► 「新建房间」(建房页)/「发现公开房间」/「有邀请链接或房间 ID?」
  └─ 有房间:RoomMainView(PageView 左右滑切房)
       ├─ 顶栏 ⋯ ──► RoomActionsSheet
       │     房主:编辑信息 / 邀请好友 / 成员管理(新) / 举报(新) / 解散
       │     成员:举报(新) / 退出房间
       ├─ 顶栏 + ──► MyRoomsPageView(我的房间列表 / 发现 / 新建 / 手输 ID)
       │     ├─ 发现 ──► RoomDiscoverPageView(公开房间:搜索 / 预览 / 加入并进入)
       │     └─ 新建 ──► RoomCreatePageView(建好直接进房 + 「已就绪」分享卡)
       ├─ 扇形手牌 tap ──► 聚焦模式 ──► 上滑打出 ──► HUD 倒计时
       └─ 牌组 chip ──► DeckPopover ──► 查看全部(_DeckSheet)
```

| 步骤 | 状态 | 备注 |
|---|---|---|
| 房间场景(presence 气泡 + 昵称) | ✅ | 头像为豆豆骨架小人(2026-11-04 P1,形象自定义待 P3);自己由本地兜底必然在场(2026-10-26) |
| 同一人多房间运动状态一致 | 🟡→✅ | 打牌/完成改为广播 presence 到所有已订阅房间(2026-10-26) |
| 打牌 → 事件流 → 倒计时 → 回待机 | ✅ | 会话中 app 被杀:下次启动补记打卡 / 恢复倒计时(2026-10-26) |
| 切房 / 切牌组 | ✅ | |
| 建房 → 成功态 → 分享链接 | ✅ | 2026-11-19 改为建房整页(默认公开),建好直接进房再弹「已就绪」分享卡。分享文案含 `cofit://`,iMessage 中不可点(无 Universal Links) |
| 发现公开房间(浏览 / 搜索 / 加入) | ⛔→✅ | 2026-11-19 change [add-room-create-and-discovery](spec/changes/add-room-create-and-discovery/proposal.md):成员数排序、客户端搜索、无审核无上限;入口=房间空态 / 我的房间 / 我的页 |
| 「我的房间」返回键 | 🐞→✅ | 2026-11-19 修复:AppBar 里的 FilledButton 撑坏工具栏,返回键点了没反应(见 project_overview 坑 10) |
| 房主改名/描述/可见性 | ✅ | |
| 房主解散 | ✅ | 成员侧懒清理 |
| 成员退出 | ✅ | rules 禁止房主退出 |
| 房主移出成员(踢人) | ⛔→✅ | UGC 合规(指南 1.2)必需。`RemoveRoomMemberUsecase` + 成员管理 sheet;被移出者经 Firestore 快照流**秒级**感知并清理(2026-10-26,仅认服务端帧) |
| 举报房间/成员 | ⛔→✅ | 本次新增 `reports` 集合 + 举报 sheet(房主与成员都可用) |
| 屏蔽用户 | 🟡 代码完成,未走查 | 2026-12-05(change `add-block-user`):成员表点一位成员 → 屏蔽(确认里可选同时举报;房主可同时移出);屏蔽者在所有房间看不到对方、人数不算、双方不再互相推送;「我的 → 已屏蔽的用户」解除。单向:对方仍看得到屏蔽者。未在模拟器 / 真机上看过,服务端过滤未部署 |
| 房间页连接状态(断网/未配置/重连) | ⛔→✅ | 2026-10-26 新增提示条,live 时不显示 |
| 房主移交 | ⬜ | v2,首版靠解散 |
| 能量爆发粒子 / 飞卡动画 | ⬜ | 润色项 |

### F3 邀请:链接 → 预览 → 加入

```
分享文本 ──► 对方点 cofit:// ──► app_links ──► pendingInviteProvider
   ├─ 未登录:滞留 → 登录/起名后弹出
   └─ 已登录:InvitePreviewSheetView ──► 加入 ──► 跳到该房间
                                        └─ 失效态「知道了」
```

| 步骤 | 状态 | 备注 |
|---|---|---|
| 冷/热启动解析 | ✅ | |
| 预览 → 加入 → 聚焦跳房 | ✅ | |
| 预览的成员剪影 | 🟡 | 静态装饰,`RoomInfoEntity` 本次补了 `memberIds`,预览可改为真实人数(未改,留待设计) |
| 没装 app 的人点链接 | ⛔(体验) | 需要 Universal Links:域名 + AASA。和隐私政策共用一个域名即可 |

### F4 牌库:浏览 → 自建卡 → 牌组

> 2026-12-06:动线按 [deck_flows.md](deck_flows.md) 重做(change `redesign-deck-flows`,与 `add-official-decks` 一起做;新卡包另见 `add-card-packs`)。共用动线在 `action/presentation/deck_flows.dart`。

```
AppShell[牌库]
  ├─ 卡牌段:来源筛选(全部/官方/我做的)+ 场景筛选 ──► 卡片 tap ──► CardDetailSheetView
  │         (勾选在我的哪些牌组里 / 新建一副并加入 / 收录在哪些官方牌组 / 编辑 / 删除)
  │                       └─ ＋ 新建自建卡 ──► CustomCardFormSheetView
  └─ 牌组段:DeckListBody(我的牌组在上,官方牌组在下)
        ├─ 行 tap ──► DeckDetailPageView(我的:设为手牌 / 组牌 / 改名 / 删除;
        │                               官方:用这副 / 复制并编辑 / 基于它的我的牌组)
        │             └─ 组牌 ──► DeckBuilderPageView(点加点掉、拖动排序、撤销,自动保存)
        └─ 新建牌组 ──► NewDeckSheetView(从官方牌组 / 空白 / 复制当前手牌)──► 组牌页
房间:牌组 chip ──► DeckPopover(正在用的 + 编辑/详情、最近用过、全部牌组 ──► AllDecksSheetView)
      长按手牌 ──► CardDetailSheetView(fromHand:从这副牌组拿掉)
```

| 步骤 | 状态 | 备注 |
|---|---|---|
| 官方卡 + 自建卡合并展示 | ✅ | 自建卡读取失败不阻塞官方 |
| 自建卡增删改 | ✅ | 删卡自动从牌组摘除 |
| 牌组增删改、排序、设为手牌 | ✅ | 新用户不再播种:手牌直接是默认官方牌组;改官方牌组先复制 |
| 卡片「分享给好友」↗ | 🟡→✅ | 原 SnackBar「开发中」,本次隐藏入口(social v2) |
| 类型行「查看全部」 | 🟡→✅ | 原 SnackBar「开发中」,本次隐藏入口 |
| 创建后滚动定位 + 外发光 | ⬜ | 润色项 |

### F5 我的:资料 → 历史 → 账号

```
AppShell[我的]
  ├─ hero(小人 + 昵称 + @handle)
  ├─ 统计(房间 / 牌组 / 卡牌)
  ├─ 运动(累计时长 / 完成次数)──► WorkoutHistoryPageView
  ├─ 账号(昵称可编辑 / 邮箱)
  ├─ 退出登录
  └─ 删除账号 ──► 二次确认 ──► 重认证 ──► 清数据 ──► 注销
```

| 步骤 | 状态 | 备注 |
|---|---|---|
| 昵称编辑 | ✅ | |
| 运动历史(本周小结 + 7 日微柱) | ✅ | 客户端聚合最近 100 条 |
| 删除账号 | ✅ | 顺序由单测锁住 |
| 「编辑形象」按钮 | 🟡→✅ | 原 toast「开发中」,本次移除 |
| 法律条款 / 举报联系方式 | ✅ | 2026-10-26:我的页「关于」分组 → 隐私政策 / 用户协议(GitHub Pages);联系方式为 GitHub issues |

## 3. 页面清单(按文件)

| 页面 | 文件 | 完成度 |
|---|---|---|
| 登录 | `auth/presentation/view/login_page_view.dart` | ✅ |
| Onboarding | `profile/presentation/view/onboarding_page_view.dart` | ✅(本次去占位) |
| 房间主界面 | `room/presentation/view/room_main_view.dart` | ✅(本次加成员管理/举报) |
| 我的房间 | `room/presentation/view/my_rooms_page_view.dart` | ✅ |
| 建房页 | `room/presentation/view/room_create_page_view.dart`(成功卡 `widget/room_created_sheet.dart`) | ✅ 2026-11-19 替代建房 sheet |
| 发现房间 | `room/presentation/view/room_discover_page_view.dart` + `public_room_preview_sheet_view.dart` | ✅ 2026-11-19 新增 |
| 编辑房间 sheet | `room/presentation/view/room_edit_sheet_view.dart` | ✅ |
| 成员管理 sheet | `room/presentation/view/room_members_sheet_view.dart` | ✅ 新增 |
| 举报 sheet | `room/presentation/view/report_sheet_view.dart` | ✅ 新增 |
| 邀请预览 sheet | `invite/presentation/view/invite_preview_sheet_view.dart` | ✅ |
| 牌库 | `action/presentation/view/card_library_page.dart` | ✅(本次去 stub) |
| 卡片详情 sheet | `action/presentation/view/card_detail_sheet_view.dart` | ✅ |
| 自建卡表单 sheet | `action/presentation/view/custom_card_form_sheet_view.dart` | ✅ |
| 牌组详情 | `action/presentation/view/deck_detail_page_view.dart` | ✅ |
| 牌组加卡 sheet | `action/presentation/view/deck_add_cards_sheet_view.dart` | ✅ |
| 运动历史 | `action/presentation/view/workout_history_page_view.dart` | ✅ |
| 我的 | `auth/presentation/view/my_page_view.dart` | ✅(本次去占位) |

## 4. 上架前仍需补的(非代码)

1. ~~App 图标与启动图~~ → 2026-10-26 临时品牌版;2026-11-05 图标与启动图都换成豆豆形象。
2. ~~隐私政策 + 用户协议页面~~ → 2026-10-26 已上 GitHub Pages(`docs/legal/`)。Universal Links 的 AASA 仍需自有域名(GitHub Pages 项目站点路径带 `/co-fit/`,不能做 AASA)。
3. ~~`PrivacyInfo.xcprivacy`~~ → 2026-11-04 已加 App 级清单(`ios/Runner/PrivacyInfo.xcprivacy`),与 App Privacy 表对应。
4. App Store Connect:演示账号(邮箱账号,预先进好一个有人的房间)、截图、数据收集声明 → 资料包见 [release/app_store_connect_testflight.md](release/app_store_connect_testflight.md)。
5. ~~Release 构建时 `--dart-define-from-file=.env` 的传递方式~~ → 2026-11-04 `scripts/build_ipa.sh`。
6. ~~产品决议:Google 登录是否保留~~ → 2026-10-26 决议:保留代码,Remote Config 默认关。
