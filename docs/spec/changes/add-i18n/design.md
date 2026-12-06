# Design: add-i18n

> 2026-12-05 · 框架已落地(tasks T1)。本文是抽文案时要守的约定;§5 之后是还没做的部分的设计,做到时再补细节。

## 1. 结构

| 东西 | 在哪 | 说明 |
|---|---|---|
| 文案表 | `lib/l10n/app_en.arb`(模板)、`app_ja.arb`、`app_zh.arb`(简体)、`app_zh_Hant.arb` | 一种语言一个文件 |
| 生成的代码 | `lib/l10n/generated/` | `fvm flutter gen-l10n` 或 `fvm flutter pub get` 生成,**提交进仓库**(和 freezed 的生成文件一样),不要手改 |
| 配置 | `l10n.yaml`、`pubspec.yaml` 的 `generate: true` | |
| 语言清单与回退规则 | `lib/core/l10n/app_locale.dart`(`AppLocale`) | 支持哪些语言、系统语言怎么落到其中一种、数据里用的语言键 |
| 取文案的入口 | `lib/core/l10n/l10n.dart` | `context.l10n.<键>`;同时导出 `AppLocalizations`、`AppLocale` |
| 系统层声明 | `ios/Runner/Info.plist` 的 `CFBundleLocalizations` | 系统设置里才会出现 CoFit 的语言选项 |

简体中文的文件叫 `app_zh.arb` 而不是 `app_zh_Hans.arb`:生成工具要求带脚本的 `zh_Hant` 必须有一个不带脚本的 `zh` 兜底。

## 2. 语言怎么选

`AppLocale.resolve`:按用户的语言偏好顺序取第一种支持的;一种都不支持显示英文。中文先看脚本(Hant / Hans),没有脚本信息时按地区(台湾、香港、澳门是繁体,其余简体)。两个 `MaterialApp`(正式的和启动失败的)都接了它。

数据里的语言键(`AppLocale.tag`)只有四种:`en`、`ja`、`zh-Hans`、`zh-Hant`。官方卡的多语言名字、设备登记的语言、远程配置里的文案都用这四个键;**上线后只加不改**。

## 3. 写文案的约定

1. **界面上出现的字一律进文案表**,代码里不写中文、英文字面量。先在 `app_en.arb` 加键和 `@键.description`(说明这句话出现在哪、在说什么,翻译的人只看得到这一行),再补另外三种语言。四个文件的键必须一致,`test/core/l10n/arb_consistency_test.dart` 会拦住漏掉的。
2. **键名**:`<feature><含义>`,小驼峰,以 feature 目录名开头——`roomCreateTitle`、`authEmailHint`、`memoFeelingEasy`。跨 feature 通用的用 `common` 开头(`commonCancel`、`commonSave`),导航用 `nav`。键名说的是含义,不是位置或文字本身(不要 `roomButton2`、`cancelText`)。
3. **带变量的句子用占位符**,不要拼字符串:`"roomMemberCount": "{count, plural, =1{1 member} other{{count} members}}"`。各语言语序不同,拼出来的句子在日文里一定是错的。中文、日文没有单复数,只写 `other`。
4. **不要复用「碰巧相同」的文字**:两个地方现在都写「保存」,但一个是保存昵称、一个是保存卡片,除非确实是同一个通用动作,否则各用各的键。
5. **默认参数里不能取文案**(没有 `context`):原来写成 `String label = '取消'` 的改成 `String? label`,在 `build` 里 `label ?? context.l10n.commonCancel`(见 `cofit_confirm_sheet.dart`)。原来的 `static const` 列表里带文字的,改成接收 `context` 的方法(见 `AppShell.destinationsOf`)。
6. **`context` 之外的层不产生文字**:usecase、repository、notifier 不返回给人看的句子,返回枚举 / 错误类型 / 键,由 presentation 层换成文案。现有代码里抛出带中文消息的异常,抽的时候一并改(tasks T7)。
7. **用户写的内容不翻译**:昵称、房间名、自建卡名、memo。
8. **AI 教练(`lib/features/ai_coach/`)和组件预览工具(`lib/widgetbook/`)不抽**。

## 4. 测试

- 没有挂多语言代理的树里,`context.l10n` 给的是**简体中文**。所以现有那些只包了一层 `MaterialApp`、断言中文的 widget test 不用改,抽完文案后照样通过;组件预览工具也一样。正式 App 走不到这条路。
- 要测某种语言,给 `MaterialApp` 加 `localizationsDelegates: AppLocalizations.localizationsDelegates`、`supportedLocales: AppLocale.supported`、`locale: AppLocale.ja`(例子见 `test/core/l10n/l10n_context_test.dart`)。
- 抽完一个目录后,用脚本统计该目录剩余的中文字面量应为 0(注释不算)。

## 5. 并行抽取时怎么不打架

四个文案表文件是所有批次共用的,按 feature 分了区:每个区以一行 `"@_AUTH": {},` 这样的分区标记开头(标记本身不产生文案),最后是 `"@_END": {}`。

- 加键只加在**自己 feature 的分区里**,不动别的分区、不动 `@_END`。
- `common*`、`nav*`、`motion*`(动作名)、`intensity*`(强度档位)这几个区由统筹的 session 维护;抽取时发现还缺通用键,先用自己前缀的键,在汇报里列出来,由统筹的 session 事后合并去重。
- 顺序:先把一批键四种语言都加好 → `fvm flutter gen-l10n` → 再改代码。别的 session 可能正改到一半,`analyze` 和测试只看自己负责的目录。
- `lib/features/room/`、`lib/features/invite/` 等 `add-invite-landing`、`add-launch-analytics` 合进 main 后再抽。

## 5b. 没有 `context` 的地方

- **规则与数据不产生句子**:domain / usecase / repository / notifier 里原来带中文的 `label`、`unit`、拼好的显示文字,改成只留**键**(枚举或字符串 key),显示文字搬到 presentation 的一个小函数里,按键从 `l10n` 取(例子:`lib/features/avatar/presentation/motion_names.dart` 的 `motionDisplayName`)。
- **存进数据库的字段不改形状**:运动记录、自建卡里已有的 `unit`、`intensityLabel` 等照旧写、照旧读(不迁移数据、不改规则);显示时认得出键的按键取文案,认不出的显示存的原文。
- **一次性播种的默认内容**(如新用户的默认牌组名):在 provider 接线处用 `appLocalizationsProvider`(`lib/core/l10n/l10n_provider.dart`)取当时系统语言的文案传进去;写进去之后就是用户自己的内容,不再跟语言变。
- **给开发者看的报错**(`StateError`、断言、日志)不进文案表,直接改成英文。会显示给用户的错误不能是这种:改成错误类型,由界面换成文案。
- **不是文案的中文不动**:解析旧数据时匹配中文关键词的逻辑(如 `ActionType` 从类型字符串里认「力量」「有氧」、`AvatarTempo.fromIntensityLabel` 认「慢」「轻」)是兼容逻辑,保留;后者等官方卡多语言(T9)时改成按键判断。
- **远程配置的内置默认值**(如运动 memo 的感受档位 `轻松 / 刚好 / 吃力`)留给 T13 一起改。

## 6. 还没做的部分(设计要点,做到时补)

- **官方卡(T9)**:`firestore/card_templates.json` 里的名字、强度标签、单位由字符串改为按 §2 的语言键取值的结构。旧版 App 只认字符串,所以保留原来的字段(简体中文),多语言放进新字段;App 读的时候先按当前语言取新字段,取不到用英文,再取不到用旧字段。
- **推送(T11、T12)**:设备登记多带一个语言键(§2 的四种之一,和 `utcOffsetMinutes` 同一处、同样每次回前台更新);服务端按接收者设备的语言选正文,没有语言信息的设备(旧版 App)用简体中文——它们一定是旧的中文版本。需要改 `firestore.rules` 放行这个键。
- **远程配置里的文案(T13)**:感受档位等显示文字从单个字符串扩成按语言键取值的结构,只有一种语言时照常工作。
- **法律文档(T15)**:`docs/legal/` 下每种语言一份文件,`legal_links.dart` 按 `AppLocale.tag` 选地址,没有对应语言时用英文。

## 7. 用语表(暂定——2026-12-05 用户还没定,先按这张表抽,定了之后统一改)

2026-12-06 已定:「牌组」一行(用户:统一为牌组,其他语言也统一)。其余各行仍是暂定;「卡包 / 官方牌组 / 组牌」三行是 2026-12-06 为 `redesign-deck-flows`、`add-card-packs` 加的初稿。

| 概念 | 简中 | 繁中(台湾用语) | 英文 | 日文 |
|---|---|---|---|---|
| 房间 | 房间 | 房間 | room | ルーム |
| 小人(用户的形象) | 小人 | 小人 | buddy(不叫 bean、不叫 avatar) | バディ |
| 动作卡 / 卡 | 动作卡 / 卡 | 動作卡 / 卡 | exercise card / card | エクササイズカード / カード |
| 打出一张卡 / 出牌 | 打出 | 打出 | play (a card) | (カードを)出す |
| 手牌 | 手牌 | 手牌 | hand | 手札 |
| 牌组(**已定**,不用「卡组」)| 牌组(量词「一副」「一组」都可)| 牌組 | deck | デッキ |
| 官方牌组 | 官方牌组 | 官方牌組 | official deck | 公式デッキ |
| 组牌(编辑一副牌组)| 组牌 | 組牌 | build a deck | デッキを組む |
| 卡包 | 卡包 | 卡包 | card pack / pack | カードパック / パック |
| 牌库 | 牌库 | 牌庫 | card library(标签页上写 Cards) | カードライブラリ(标签页上写 カード) |
| 运动(做一张卡) | 运动 | 運動 | workout / work out | 運動(する) |
| 运动历史 | 运动历史 | 運動紀錄 | workout history | 運動の記録 |
| 今日进度 / 今日目标 | 今日进度 / 今日目标 | 今日進度 / 今日目標 | today's progress / today's goal | 今日の進み具合 / 今日の目標 |
| 好友 / 朋友 / 伙伴 | 好友 / 朋友 / 伙伴 | 好友 / 朋友 / 夥伴 | friend(s)(都用 friend,不用 buddy,避免和小人混) | 友だち / 仲間 |
| 房主 / 成员 | 房主 / 成员 | 房主 / 成員 | owner / member | オーナー / メンバー |
| 昵称 | 昵称 | 暱稱 | nickname | ニックネーム |
| 登录 / 退出登录 | 登录 / 退出登录 | 登入 / 登出 | sign in / sign out | ログイン / ログアウト |
| 账号 / 邮箱 / 密码 | 账号 / 邮箱 / 密码 | 帳號 / 電子郵件 / 密碼 | account / email / password | アカウント / メールアドレス / パスワード |
| 设置 / 通知 | 设置 / 通知 | 設定 / 通知 | settings / notifications | 設定 / 通知 |
| 强度档位 | 轻松 / 中等 / 挑战 | 輕鬆 / 中等 / 挑戰 | Easy / Moderate / Challenging | らくらく / ふつう / チャレンジ |
| 类型 | 力量 / 有氧 / 核心 / 柔韧 | 肌力 / 有氧 / 核心 / 柔軟 | Strength / Cardio / Core / Flexibility | 筋力 / 有酸素 / 体幹 / 柔軟 |

语气:
- **英文**:句首大写其余小写(sentence case),短、口语、友好;按钮用动词(Save、Sign in);不用感叹号堆砌;不出现减重 / 疗效的说法。
- **日文**:です・ます体;对用户不用命令形(「〜してください」可以,「〜しろ」不行);按钮用名词或体言止め(保存、ログイン、削除);全角标点;半角英数字前后不加空格的地方照日文 App 的习惯。
- **繁中**:不是简转繁——用台湾的说法(登入、暱稱、帳號、設定、訊息、儲存、影片、網路)。
- **简中**:保持现在的原文,一个字都不改(现有测试断言的是这些原文)。例外:2026-12-06 把两处「我的卡组」改成「我的牌组」(用户定的用语,没有测试断言这两句)。
