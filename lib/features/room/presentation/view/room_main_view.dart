import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_shell_index_provider.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/widget/cofit_confirm_sheet.dart';
import '../../../../core/widget/floating_dock.dart';
import '../../../action/domain/deck_traits.dart';
import '../../../action/domain/entity/action_deck.dart';
import '../../../action/domain/entity/action_template_card.dart';
import '../../../action/domain/entity/official_deck.dart';
import '../../../action/domain/follow_card.dart';
import '../../../action/domain/official_card_name.dart';
import '../../../action/domain/playable_deck.dart';
import '../../../action/presentation/action_template_usecase_provider.dart';
import '../../../action/presentation/deck_flows.dart';
import '../../../action/presentation/deck_texts.dart';
import '../../../action/presentation/view/all_decks_sheet_view.dart';
import '../../../action/presentation/view/card_detail_sheet_view.dart';
import '../../../action/presentation/widget/card_fan.dart';
import '../../../action/presentation/widget/deck_switcher.dart';
import '../../../action/provider/action_deck_repository_provider.dart';
import '../../../action/provider/action_decks_provider.dart';
import '../../../action/provider/own_action_session_notifier.dart';
import '../../../app_update/presentation/view/app_notice_banner_view.dart';
import '../../../app_update/provider/app_update_providers.dart';
import '../../../auth/presentation/user_bootstrap_provider.dart';
import '../../../block/domain/block_filter.dart';
import '../../../block/provider/block_providers.dart';
import '../../../cheer/domain/cheer_emoji.dart';
import '../../../cheer/domain/entity/live_cheer.dart';
import '../../../cheer/presentation/cheer_texts.dart';
import '../../../cheer/provider/cheer_providers.dart';
import '../../../room_week/presentation/view/room_week_garland_view.dart';
import '../../../sweat/domain/gift.dart';
import '../../../sweat/presentation/gift_texts.dart';
import '../../../sweat/provider/sweat_providers.dart';
import '../../../growth/domain/growth_config.dart';
import '../../../growth/presentation/growth_texts.dart';
import '../../../growth/provider/growth_providers.dart';
import '../../../workout_stats/domain/entity/workout_summary.dart';
import '../../../workout_stats/provider/workout_stats_providers.dart';
import '../../../avatar/domain/entity/avatar_look.dart';
import '../../../inbox/domain/entity/inbox_item.dart';
import '../../../inbox/provider/inbox_providers.dart';
import '../../../avatar/presentation/idle_avatar_figure.dart';
import '../../../avatar/presentation/renderer/avatar_renderer.dart';
import '../../../avatar/provider/avatar_renderer_provider.dart';
import '../../../../firestore/ably_state_machine.dart';
import '../../../home_sheet/domain/stage_rules.dart';
import '../../../home_sheet/presentation/module/home_sheet_module.dart';
import '../../../home_sheet/provider/home_sheet_providers.dart';
import '../../../home_sheet/usecase/auto_expand_policy.dart';
import '../../../home_sheet/presentation/stage/home_stage_controller.dart';
import '../../../home_sheet/presentation/widget/home_sheet_panel.dart';
import '../../../home_sheet/presentation/widget/stage_avatar_layer.dart';
import '../../domain/entity/room_presence_member.dart';
import '../../domain/entity/user_activity_status_entity.dart';
import '../../provider/followers_provider.dart';
import '../../provider/room_connection_status_provider.dart';
import '../../provider/own_activity_status_provider.dart';
import '../../provider/member_nickname_provider.dart';
import '../../provider/own_nickname_provider.dart';
import '../../data/room_repository_provider.dart';
import '../../provider/room_info_provider.dart';
import '../../../invite/presentation/share_invite.dart';
import '../../../invite/provider/invite_usecase_providers.dart';
import '../join_room_provider.dart';
import '../room_browser_provider.dart';
import '../widget/dissolve_room_dialog.dart';
import '../widget/friend_actions_sheet.dart';
import '../widget/activity_hud.dart';
import '../widget/avatar_bubble.dart';
import '../widget/room_actions_sheet.dart';
import '../widget/room_connection_banner.dart';
import '../widget/room_scene.dart';
import '../widget/room_top_bar.dart';
import 'my_rooms_page_view.dart';
import 'report_sheet_view.dart';
import 'room_create_page_view.dart';
import 'room_discover_page_view.dart';
import 'room_edit_sheet_view.dart';
import 'room_members_sheet_view.dart';
import '../../../notification/provider/notification_providers.dart';
import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_provider.dart';

/// 房间主界面(#6b 定稿):全屏沉浸场景,无底部 nav。
/// 漂浮气泡(presence)+ 左右滑切换房间 + 底部扇形手牌(#5d 聚焦/上滑打出)
/// + 牌组切换(#4a)。悬浮层一律覆盖,不挤压布局。
class RoomMainView extends ConsumerStatefulWidget {
  const RoomMainView({required this.userId, super.key});

  final String userId;

  @override
  ConsumerState<RoomMainView> createState() => _RoomMainViewState();
}

class _RoomMainViewState extends ConsumerState<RoomMainView>
    with TickerProviderStateMixin {
  PageController? _pageController;
  Timer? _ticker;
  bool _fanFocused = false;

  /// 今日推荐让手牌停在的那张卡;接下来打出的正是它 → 埋点
  /// `from_recommendation` = 1。打出任意一张或收起手牌后清掉。
  String? _recommendedPickId;
  int _fanCenterIndex = 0;
  bool _popoverOpen = false;
  bool _isPlaying = false;

  /// 今日面板(台子):展开程度、自己小人的上台 / 下台(add-home-sheet)。
  late final HomeStageController _stage = HomeStageController(
    vsync: this,
    expanded: AutoExpandPolicy.shouldExpand(
      trigger: AutoExpandTrigger.coldStart,
      layout: ref.read(homeSheetLayoutProvider),
      now: DateTime.now(),
    ),
    onLand: _onStageLand,
    onUserToggle: _logStageToggle,
  );
  final _sheetKey = GlobalKey();

  /// 完成庆祝(design.md §5.5)。
  /// [_heldStatus]:升台途中继续显示的运动状态——落到台上才把「已完成」
  /// 交给小人,完成动作在台上播。
  UserActivityStatusEntity? _heldStatus;
  UserActivityStatusEntity? _lastActiveStatus;
  final ValueNotifier<int> _celebrations = ValueNotifier(0);
  Timer? _celebrationBeatTimer;
  Timer? _autoExpandTimer;
  List<String> _sheetModuleIds = const [];

  /// 没被看到的完成(完成时正在选卡 / 牌组下拉打开):退出后补播一次。
  int _pendingCelebrations = 0;
  DateTime? _pendingCelebrationAt;

  /// 上次离开 App 的时间(回到前台时判断是否自动展开)。
  DateTime? _leftAppAt;
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onHide: () => _leftAppAt = DateTime.now(),
    onResume: _onAppResumed,
  );

  bool get _overlayOpen => _fanFocused || _popoverOpen || !_visible;

  /// 房间页此刻是否真的在屏幕上:在「房间」tab,且上面没有压着别的页面 / sheet。
  /// IndexedStack 里隐藏的 tab 动画与计时器照常跑,不看这个的话庆祝会在
  /// 看不见的地方播完(只剩触感),回来时已经没了。
  bool get _visible =>
      ref.read(appShellIndexProvider) == _roomTabIndex &&
      (ModalRoute.of(context)?.isCurrent ?? true);

  static const _roomTabIndex = 0;

  /// 从别的 tab / 页面回到房间页时,补播期间没被看到的完成。
  void _onBecameVisible() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pendingCelebrations > 0 && !_overlayOpen) {
        _replayPendingCelebration();
      }
    });
  }

  bool _wasRouteCurrent = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.of(context)?.isCurrent ?? true;
    if (current && !_wasRouteCurrent) {
      _onBecameVisible();
    }
    _wasRouteCurrent = current;
  }

  void _onStageLand() {
    unawaited(HapticFeedback.lightImpact());
    if (_heldStatus != null && mounted) {
      // 落到台上:放开「已完成」,小人开始完成动作
      setState(() => _heldStatus = null);
      _scheduleCelebrationBeat();
    }
  }

  /// 起跳被打断(没落到台上)时也要放开,避免小人一直停在运动状态。
  void _onStageChanged() {
    if (_heldStatus != null && !_stage.isHopping && mounted) {
      setState(() => _heldStatus = null);
    }
  }

  /// 节拍与触感对齐完成动作的第一次落地。
  void _scheduleCelebrationBeat() {
    _celebrationBeatTimer?.cancel();
    _celebrationBeatTimer = Timer(
      CoFitMotion.avatarFinish * CoFitDecor.finishFirstLanding,
      () {
        if (!mounted) {
          return;
        }
        unawaited(HapticFeedback.mediumImpact());
        _celebrations.value++;
      },
    );
  }

  /// 自己做完一张卡。正在选卡 / 牌组下拉打开时不打断,记下来稍后补播。
  void _onOwnSessionCompleted() {
    final layout = ref.read(homeSheetLayoutProvider);
    if (!_stage.available ||
        !AutoExpandPolicy.shouldExpand(
          trigger: AutoExpandTrigger.completed,
          layout: layout,
          now: DateTime.now(),
        )) {
      return;
    }
    if (_overlayOpen) {
      _pendingCelebrations++;
      _pendingCelebrationAt = DateTime.now();
      return;
    }
    _playCelebration();
  }

  /// 播一次完成庆祝:台子升起接住小人,落到台上后小人做完成动作。
  /// 升台途中让小人继续显示最后的运动状态([_heldStatus]),落地时放开,
  /// 编排器由此进入完成动作;补播时同样如此(起手后接完成)。
  void _playCelebration() {
    if (_stage.onStage && !_stage.isHopping) {
      // 已在台上:完成动作原地播,只需要节拍
      _scheduleCelebrationBeat();
      return;
    }
    final hold = _lastActiveStatus;
    if (hold != null) {
      setState(() => _heldStatus = hold);
      _stage.expand(react: false);
    } else {
      _stage.expand();
      _scheduleCelebrationBeat();
    }
  }

  /// 退出选卡 / 关闭下拉后:有没被看到的完成且未过期 → 补播一次。
  void _replayPendingCelebration() {
    final count = _pendingCelebrations;
    final at = _pendingCelebrationAt;
    _pendingCelebrations = 0;
    _pendingCelebrationAt = null;
    if (!_stage.available ||
        !PendingCelebrationPolicy.shouldReplay(
          pendingCount: count,
          lastCompletedAt: at,
          now: DateTime.now(),
          layout: ref.read(homeSheetLayoutProvider),
        )) {
      return;
    }
    _playCelebration();
  }

  void _onAppResumed() {
    final leftAt = _leftAppAt;
    _leftAppAt = null;
    if (!mounted || !_stage.available || _stage.onStage || _overlayOpen) {
      return;
    }
    if (!AutoExpandPolicy.shouldExpand(
      trigger: AutoExpandTrigger.resumed,
      layout: ref.read(homeSheetLayoutProvider),
      now: DateTime.now(),
      leftAt: leftAt,
    )) {
      return;
    }
    // 稍等一下再展开,让用户看到面板是怎么来的
    _autoExpandTimer?.cancel();
    _autoExpandTimer = Timer(CoFitMotion.stageAutoExpandDelay, () {
      if (mounted && !_overlayOpen) {
        _stage.expand();
      }
    });
  }

  /// 面板实测高度(含底部安全区);首帧测量前为 0。
  double _sheetHeight = 0;

  /// 面板里要显示的模块:按布局配置取,去掉此刻没有内容的。没有模块时面板不出现。
  List<Widget> _sheetModules(List<ActionTemplateCard> fanCards) {
    final host = _SheetHost(this, fanCards);
    final specs = resolveHomeSheetModules(ref.watch(homeSheetLayoutProvider));
    _sheetModuleIds = [for (final spec in specs) spec.id];
    final visible = [
      for (final spec in specs)
        if (ref.watch(spec.status) != HomeSheetModuleStatus.empty) spec,
    ];
    if (visible.isEmpty) {
      return const [];
    }
    return [
      for (final spec in visible)
        KeyedSubtree(key: ValueKey(spec.id), child: spec.build(host)),
    ];
  }

  /// 面板是否存在随模块变化;在帧结束后同步给台子(不能在 build 中通知)。
  void _syncStageAvailability(bool available) {
    if (_stage.available == available) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // 用 setState:自己的小人是否显示取决于台子状态,只通知台子的
        // listener 不会让本页重建,面板没模块时小人会一直不出现。
        setState(() => _stage.setAvailable(available));
      }
    });
  }

  /// 今日推荐等模块调用:手牌进入选卡状态并停在指定的卡上。
  bool _focusFanOnCard(String cardId, List<ActionTemplateCard> fanCards) {
    final index = fanCards.indexWhere((card) => card.id == cardId);
    _recommendedPickId = index >= 0 ? cardId : null;
    setState(() {
      _fanFocused = true;
      _popoverOpen = false;
      if (index >= 0) {
        _fanCenterIndex = index;
      }
    });
    return index >= 0;
  }

  void _measureSheet() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final height = _sheetKey.currentContext?.size?.height ?? 0;
      if (height != _sheetHeight) {
        setState(() => _sheetHeight = height);
      }
    });
  }

  /// 手牌区的元素随面板展开下沉并淡出;面板没完全收起前不响应点击。
  Widget _sinkWithStage(Widget child) {
    return AnimatedBuilder(
      animation: _stage,
      child: child,
      builder: (context, child) {
        final extent = _stage.extent;
        return IgnorePointer(
          ignoring: extent > 0,
          child: Opacity(
            opacity: (1 - extent / CoFitDecor.fanSinkFadeBy).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, CoFitDimens.sizeFanSink * extent),
              child: child,
            ),
          ),
        );
      },
    );
  }

  /// 用户自己展开 / 收起今日面板(自动的不记)。
  void _logStageToggle(bool expanded, {required bool dragged}) {
    unawaited(
      ref.read(analyticsTrackerProvider).log(AnalyticsEvents.homeSheetToggled, {
        AnalyticsEvents.pExpanded: AnalyticsEvents.flag(expanded),
        AnalyticsEvents.pGesture: dragged
            ? AnalyticsEvents.gestureDrag
            : AnalyticsEvents.gestureTap,
      }),
    );
  }

  void _toggleStage() {
    if (!_stage.available || _stage.isBusy) {
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    _stage.toggle();
  }

  @override
  void initState() {
    super.initState();
    // 会话剩余时间/到点回待机是随 now 的派生值(ActionSession 设计),
    // 有会话在进行时每秒重建一次以驱动倒计时与过期判定。
    _stage.addListener(_onStageChanged);
    _lifecycle; // 开始监听前后台切换
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      final hasSessions = ref
          .read(roomBrowserProvider)
          .activityByRoom
          .values
          .any((snapshot) => !snapshot.isEmpty);
      if (hasSessions) {
        setState(() {});
      }
    });
  }

  /// presence 成员 + 事件流会话 合并:有会话者用会话状态覆盖,
  /// 否则保留 presence 自带快照(两条通道输出同一形状)。
  List<RoomPresenceMember> _mergedMembers(
    RoomBrowserState browser,
    String roomId,
    DateTime now,
  ) {
    // 屏蔽过滤(change add-block-user):名单里的人在这一页的任何地方都不出现
    // ——场景、人数、运动状态都从这份过滤后的名单往下算。名单还没读到时只留
    // 自己。build 里 watch 了同一个 provider,名单一变整页重建。
    final members = visibleToViewer(
      withSelfPresent(
        browser.presenceByRoom[roomId] ?? const <RoomPresenceMember>[],
        selfUserId: widget.userId,
        nickname: ref.read(ownNicknameProvider),
        activityStatus: ref.read(ownActivityStatusProvider),
      ),
      ref.read(blockedUserIdsProvider),
      (m) => m.userId,
      selfUserId: widget.userId,
    );
    final snapshot = browser.activityByRoom[roomId];
    final withSessions = (snapshot == null || snapshot.isEmpty)
        ? members
        : [
            for (final member in members)
              switch (snapshot.activityStatusOf(member.userId, now)) {
                null => member,
                final status => member.copyWith(activityStatus: status),
              },
          ];
    final cards = ref.read(templateCardsProvider).value;
    if (cards == null) {
      return withSessions;
    }
    return [
      for (final member in withSessions) _withLocalCardName(member, cards),
    ];
  }

  /// 别人打出的卡名是对方语言的:官方卡换成本机语言的名字,
  /// 自建卡(名字是用户写的)和本机找不到的卡保持原样(change add-i18n)。
  RoomPresenceMember _withLocalCardName(
    RoomPresenceMember member,
    List<ActionTemplateCard> cards,
  ) {
    final status = member.activityStatus;
    final name = localizedOfficialCardName(
      cards: cards,
      templateId: status.templateId,
      nameFromSender: status.templateName,
    );
    if (name == status.templateName) {
      return member;
    }
    return member.copyWith(activityStatus: status.copyWith(templateName: name));
  }

  /// 在线成员 + Firestore 成员名单:离线成员以变暗占位留在场景里。
  /// 昵称:离线者无 presence,按 uid 读 profile(rules 对登录用户放开 read)。
  RoomRoster _roster(
    WidgetRef ref,
    String roomId,
    List<RoomPresenceMember> online,
  ) {
    final roomInfo = ref.watch(roomInfoProvider(roomId)).value;
    // 成员名单里的离线成员同样要过屏蔽过滤([online] 已经过滤过)。
    final rosterIds = visibleToViewer(
      roomMemberIdsOf(roomInfo, online),
      ref.watch(blockedUserIdsProvider),
      (uid) => uid,
      selfUserId: widget.userId,
    );
    final onlineIds = {for (final m in online) m.userId};
    return withOfflineMembers(
      online,
      rosterIds: rosterIds,
      nicknames: {
        for (final uid in rosterIds)
          if (!onlineIds.contains(uid))
            uid: ref.watch(memberNicknameProvider(uid)).value,
      },
    );
  }

  /// 顶栏/内容给悬浮 dock 让出的左侧空间(与牌库页一致)。
  static const _dockInset =
      CoFitDimens.spacingLg +
      FloatingDock.collapsedWidth +
      CoFitDimens.spacingSm;

  void _closeOverlays() {
    _recommendedPickId = null;
    setState(() {
      _fanFocused = false;
      _popoverOpen = false;
    });
    if (_pendingCelebrations > 0) {
      _replayPendingCelebration();
    }
  }

  /// 点牌组名:开 / 关换牌组弹层;打开时记一条使用数据。
  void _togglePopover() {
    final opening = !_popoverOpen;
    setState(() => _popoverOpen = opening);
    if (opening) {
      DeckFlows.log(context, AnalyticsEvents.deckSwitcherOpened);
    }
  }

  /// 换手牌(我的或官方牌组的引用),重新发牌。[from] 是埋点的 `source`。
  Future<void> _switchDeck(String deckRef, {required String from}) async {
    setState(() => _popoverOpen = false);
    final deck = playableDeckOfRef(
      ref: deckRef,
      myDecks: ref.read(actionDecksProvider).value ?? const <ActionDeck>[],
      officialDecks:
          ref.read(officialDecksProvider).value ?? const <OfficialDeck>[],
    );
    if (deck == null) {
      return;
    }
    final ok = await DeckFlows.use(context, deck, from: from, announce: false);
    if (ok && mounted) {
      setState(() => _fanCenterIndex = 0);
    }
  }

  Future<void> _openAllDecks() async {
    setState(() => _popoverOpen = false);
    final selected = await AllDecksSheetView.show(context);
    if (selected != null && mounted) {
      await _switchDeck(selected, from: AnalyticsEvents.sourceRoomAllDecks);
    }
  }

  /// 换牌组弹层的「编辑」/「复制并编辑」:进组牌页(官方牌组先复制),回来后重新发牌。
  Future<void> _editDeck(PlayableDeck deck) async {
    setState(() => _popoverOpen = false);
    await DeckFlows.edit(context, deck, from: AnalyticsEvents.sourceRoom);
    if (mounted) {
      setState(() => _fanCenterIndex = 0);
    }
  }

  void _openDeckDetail(PlayableDeck deck) {
    setState(() => _popoverOpen = false);
    unawaited(DeckFlows.openDetail(context, deck.ref));
  }

  /// 弹层里的「最近用过」:去掉正在用的、找不到的,最多 3 副。
  List<DeckSwitcherEntry> _recentDeckEntries(PlayableDeck? active) {
    final l10n = context.l10n;
    final myDecks =
        ref.watch(actionDecksProvider).value ?? const <ActionDeck>[];
    final officialDecks =
        ref.watch(officialDecksProvider).value ?? const <OfficialDeck>[];
    final myNames = ref.watch(myDeckDisplayNamesProvider);
    final cards =
        ref.watch(templateCardsProvider).value ?? const <ActionTemplateCard>[];
    final cardsById = {for (final card in cards) card.id: card};
    final entries = <DeckSwitcherEntry>[];
    for (final deckRef
        in ref.watch(recentDeckRefsProvider).value ?? const <String>[]) {
      if (deckRef == active?.ref) {
        continue;
      }
      final deck = playableDeckOfRef(
        ref: deckRef,
        myDecks: myDecks,
        officialDecks: officialDecks,
      );
      if (deck == null) {
        continue;
      }
      entries.add(
        DeckSwitcherEntry(
          ref: deck.ref,
          name: playableDeckNameText(l10n, deck, myNames),
          cardCount: cardsOfDeck(deck.cardIds, cardsById).length,
          isOfficial: deck.isOfficial,
        ),
      );
      if (entries.length == 3) {
        break;
      }
    }
    return entries;
  }

  Future<void> _playCard(ActionTemplateCard card, String roomId) async {
    if (_isPlaying) {
      return;
    }
    setState(() => _isPlaying = true);
    final fromRecommendation = card.id == _recommendedPickId;
    _recommendedPickId = null;
    try {
      await ref
          .read(ownActionSessionProvider.notifier)
          .play(
            card: card,
            roomId: roomId,
            userId: widget.userId,
            fromRecommendation: fromRecommendation,
          );
      if (!mounted) {
        return;
      }
      _closeOverlays();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.roomPlayed(card.name))),
        );
    } catch (error) {
      debugPrint('play card failed: $error');
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.roomPlayFailed)));
    } finally {
      if (mounted) {
        setState(() => _isPlaying = false);
      }
    }
  }

  // ── 房间互动:加油 / 跟一张(change add-cheer、add-follow-card)──────────

  /// 一次加油 → 小人头顶的表情([LiveCheer.eventId] 变了就重播)。
  static AvatarReaction _reactionOf(LiveCheer cheer) => AvatarReaction(
    glyph: CheerEmojis.of(cheer.emojiKey).glyph,
    token: cheer.eventId,
  );

  /// 点了朋友的小人:TA 正在做一张卡时可以加油 / 跟 TA 做;任何时候都可以
  /// 送一件小礼物(change add-sweat-drops)。
  Future<void> _onFriendTap(String roomId, RoomPresenceMember member) async {
    final status = member.activityStatus;
    final sessionId = status.sessionId;
    final exercising =
        status.activityState == UserActivityState.active && sessionId != null;
    _closeOverlays();
    final l10n = context.l10n;
    final cardName = exercising
        ? status.templateName ?? status.actionKey ?? ''
        : '';
    final giftConfig = ref.read(giftConfigProvider);
    final action = await FriendActionsSheet.show(
      context,
      name: RoomScene.displayName(member),
      cardName: cardName,
      emojis: [
        if (exercising)
          for (final emoji in CheerEmojis.all)
            (
              key: emoji.key,
              glyph: emoji.glyph,
              label: cheerEmojiLabel(l10n, emoji.key),
            ),
      ],
      cheered:
          exercising &&
          ref
              .read(sentCheersProvider.notifier)
              .contains(member.userId, sessionId),
      followCardName: exercising ? _followCardFor(status)?.name : null,
      gifts: [
        for (final key in giftConfig.gifts)
          (key: key, glyph: giftGlyph(key), label: giftLabel(l10n, key)),
      ],
      giftPrice: giftConfig.price,
      sweatBalance: ref.read(sweatBalanceProvider),
    );
    if (!mounted || action == null) {
      return;
    }
    switch (action) {
      case FriendCheerAction(:final emojiKey):
        if (sessionId == null) {
          return;
        }
        await _sendCheer(
          roomId: roomId,
          member: member,
          sessionId: sessionId,
          emojiKey: emojiKey,
          cardName: cardName,
        );
      case FriendFollowAction():
        await _followFriend(roomId: roomId, friendId: member.userId);
      case FriendGiftAction(:final giftKey):
        await _sendGift(roomId: roomId, member: member, giftKey: giftKey);
    }
  }

  /// 送一件小礼物:汗滴由服务端扣,对方在「你不在时」里看到。
  Future<void> _sendGift({
    required String roomId,
    required RoomPresenceMember member,
    required String giftKey,
  }) async {
    final l10n = context.l10n;
    final name = RoomScene.displayName(member);
    try {
      await ref
          .read(sweatRepositoryProvider)
          .sendGift(roomId: roomId, toUid: member.userId, giftKey: giftKey);
      unawaited(
        ref.read(analyticsTrackerProvider).log(AnalyticsEvents.giftSent, {
          AnalyticsEvents.pGiftKey: giftKey,
        }),
      );
      if (mounted) {
        _showSnack(l10n.giftSent(name, giftGlyph(giftKey)));
      }
    } on GiftException catch (e) {
      if (mounted) {
        _showSnack(giftFailureText(l10n, e.failure));
      }
    }
  }

  /// 现在能不能跟着做这张卡;能 → 要打出的卡。
  ActionTemplateCard? _followCardFor(UserActivityStatusEntity status) {
    return followCardOf(
      status: status,
      selfExercising: ref.read(ownActionSessionProvider) != null,
      cards:
          ref.read(templateCardsProvider).value ?? const <ActionTemplateCard>[],
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sendCheer({
    required String roomId,
    required RoomPresenceMember member,
    required String sessionId,
    required String emojiKey,
    required String cardName,
  }) async {
    final failed = context.l10n.cheerSendFailed;
    // 实时连接没通时发布不会报错(消息直接被丢掉),所以先看连接。
    if (ref.read(roomConnectionStatusProvider(roomId)) !=
        RoomConnectionStatus.live) {
      _showSnack(failed);
      return;
    }
    try {
      final event = await ref
          .read(sendCheerUsecaseProvider)
          .execute(
            roomId: roomId,
            fromUid: widget.userId,
            targetUid: member.userId,
            targetSessionId: sessionId,
            emojiKey: emojiKey,
            cardName: cardName.isEmpty ? null : cardName,
          );
      // 自己这边立刻显示,不等消息从服务端绕回来(回来的那条按 id 去重)。
      ref
          .read(roomBrowserProvider.notifier)
          .ingestRoomEvent(roomId: roomId, event: event);
      ref.read(sentCheersProvider.notifier).add(member.userId, sessionId);
      unawaited(HapticFeedback.selectionClick());
      unawaited(
        ref.read(analyticsTrackerProvider).log(AnalyticsEvents.cheerSent, {
          AnalyticsEvents.pEmoji: emojiKey,
        }),
      );
    } catch (error) {
      debugPrint('send cheer failed: $error');
      if (mounted) {
        _showSnack(failed);
      }
    }
  }

  /// 跟着 [friendId] 做他正在做的卡。按**此刻**的状态重新算一次:面板开着的这几秒里
  /// 对方的剩余时间在变,也可能已经做完。
  Future<void> _followFriend({
    required String roomId,
    required String friendId,
  }) async {
    if (_isPlaying) {
      return;
    }
    final l10n = context.l10n;
    RoomPresenceMember? friend;
    for (final member in _mergedMembers(
      ref.read(roomBrowserProvider),
      roomId,
      DateTime.now(),
    )) {
      if (member.userId == friendId) {
        friend = member;
        break;
      }
    }
    final card = friend == null ? null : _followCardFor(friend.activityStatus);
    if (friend == null ||
        card == null ||
        ref.read(roomConnectionStatusProvider(roomId)) !=
            RoomConnectionStatus.live) {
      _showSnack(l10n.followStartFailed);
      return;
    }
    setState(() => _isPlaying = true);
    try {
      await ref
          .read(ownActionSessionProvider.notifier)
          .play(
            card: card,
            roomId: roomId,
            userId: widget.userId,
            followedUid: friendId,
            followedCardName: friend.activityStatus.templateName,
          );
      if (!mounted) {
        return;
      }
      _closeOverlays();
      _showSnack(l10n.followStarted(RoomScene.displayName(friend)));
    } catch (error) {
      debugPrint('follow card failed: $error');
      if (mounted) {
        _showSnack(l10n.followStartFailed);
      }
    } finally {
      if (mounted) {
        setState(() => _isPlaying = false);
      }
    }
  }

  /// 有人开始跟着我做。App 在前台:提示一句,并把留给我的那条记录删掉(当场看到了);
  /// 不在前台:什么都不做,记录留到「你不在时」。
  void _onFollowedBy(String followerId, String followerSessionId) {
    if (!mounted || !ref.read(appInForegroundProvider)()) {
      return;
    }
    String? name;
    for (final members in ref.read(roomBrowserProvider).presenceByRoom.values) {
      for (final member in members) {
        if (member.userId == followerId) {
          name = RoomScene.displayName(member);
        }
      }
    }
    _showSnack(context.l10n.followNotice(name ?? context.l10n.inboxSomeone));
    unawaited(
      ref
          .read(inboxControllerProvider.notifier)
          .markSeen(
            type: InboxItemTypes.follow,
            fromUid: followerId,
            sessionId: followerSessionId,
          ),
    );
  }

  void _openBrowse() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MyRoomsPageView(userId: widget.userId),
      ),
    );
  }

  Future<void> _openRoomActions({
    required String roomId,
    required String roomName,
    required bool isOwner,
  }) async {
    final action = await showModalBottomSheet<RoomSheetAction>(
      context: context,
      backgroundColor: Theme.of(context).extension<CoFitColors>()!.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CoFitDimens.radiusLg),
        ),
      ),
      builder: (context) => RoomActionsSheet(
        roomName: roomName,
        isOwner: isOwner,
        isPushMuted: ref
            .read(notificationSettingsProvider)
            .value
            ?.isRoomMuted(roomId),
      ),
    );
    if (!mounted || action == null) {
      return;
    }
    switch (action) {
      case RoomSheetAction.leave:
        await _confirmAndLeaveRoom(roomId: roomId, roomName: roomName);
      case RoomSheetAction.editInfo:
        final room = ref.read(roomInfoProvider(roomId)).value;
        if (room == null) {
          return;
        }
        await RoomEditSheetView.show(context, room: room);
      case RoomSheetAction.invite:
        await _shareInvite(roomId: roomId, roomName: roomName);
      case RoomSheetAction.members:
        await RoomMembersSheetView.show(
          context,
          roomId: roomId,
          viewerId: widget.userId,
        );
      case RoomSheetAction.toggleMute:
        await _togglePushMute(roomId: roomId, roomName: roomName);
      case RoomSheetAction.report:
        final submitted = await ReportSheetView.show(
          context,
          roomId: roomId,
          roomName: roomName,
          reporterId: widget.userId,
        );
        if (submitted == true && mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(context.l10n.blockReportReceived)),
            );
        }
      case RoomSheetAction.dissolve:
        await _confirmAndDissolveRoom(roomId: roomId, roomName: roomName);
    }
  }

  /// 静音 / 取消静音这个房间的伙伴推送(change add-partner-start-push)。
  Future<void> _togglePushMute({
    required String roomId,
    required String roomName,
  }) async {
    final muted =
        ref.read(notificationSettingsProvider).value?.isRoomMuted(roomId) ??
        false;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await ref
          .read(setRoomPushMutedUsecaseProvider)
          .execute(userId: widget.userId, roomId: roomId, muted: !muted);
      unawaited(
        ref.read(analyticsTrackerProvider).log(AnalyticsEvents.roomPushMuted, {
          AnalyticsEvents.pMuted: AnalyticsEvents.flag(!muted),
        }),
      );
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              muted
                  ? l10n.roomPushUnmuted(roomName)
                  : l10n.roomPushMuted(roomName),
            ),
          ),
        );
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.roomSettingSaveFailed)));
    }
  }

  Future<void> _shareInvite({
    required String roomId,
    required String roomName,
  }) async {
    final room = ref.read(roomInfoProvider(roomId)).value;
    if (room == null) {
      return;
    }
    final link = ref.read(buildInviteLinkUsecaseProvider).execute(room: room);
    await shareInviteAndLog(
      sharer: ref.read(inviteSharerProvider),
      analytics: ref.read(analyticsTrackerProvider),
      text: context.l10n.roomShareText(roomName, '$link'),
      source: AnalyticsEvents.sourceRoomMenu,
    );
  }

  Future<void> _confirmAndDissolveRoom({
    required String roomId,
    required String roomName,
  }) async {
    final confirmed = await showDissolveRoomDialog(context, roomName: roomName);
    if (confirmed != true || !mounted) {
      return;
    }
    try {
      await ref
          .read(dissolveRoomUsecaseProvider)
          .execute(roomId: roomId, ownerId: widget.userId);
      await ref.read(ablyRuntimeProvider.notifier).leaveRoom(roomId: roomId);
      await ref.read(userBootstrapProvider.notifier).refreshJoinedRooms();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.roomDissolved(roomName))),
        );
    } catch (error) {
      debugPrint('dissolve room failed: $error');
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.roomDissolveFailed)),
        );
    }
  }

  Future<void> _confirmAndLeaveRoom({
    required String roomId,
    required String roomName,
  }) async {
    final confirmed = await showCoFitConfirmSheet(
      context,
      title: context.l10n.roomLeaveTitle(roomName),
      message: context.l10n.roomLeaveMessage,
      confirmLabel: context.l10n.roomActionLeave,
      danger: true,
      icon: Icons.logout_rounded,
    );
    if (confirmed != true || !mounted) {
      return;
    }

    try {
      // 顺序:Firestore 退出 → Ably presence 退出 → 刷新已加入列表
      // (roomBrowserProvider 会随之取消该房间的订阅)。
      await ref
          .read(leaveRoomUsecaseProvider)
          .execute(roomId: roomId, userId: widget.userId);
      await ref.read(ablyRuntimeProvider.notifier).leaveRoom(roomId: roomId);
      await ref.read(userBootstrapProvider.notifier).refreshJoinedRooms();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.roomLeft(roomName))),
        );
    } catch (error) {
      debugPrint('leave room failed: $error');
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.roomLeaveFailed)));
    }
  }

  /// 被房主移出 / 房间被解散 的实时清理。进行中的房间记在这里,避免每帧重复触发;
  /// 清理成功后移除(重新加入后再被移出还能再检测到),失败则留到下次启动再试。
  final Set<String> _goneCleanupStarted = {};

  Future<void> _handleGoneRoom(String roomId, {required bool dissolved}) async {
    if (!_goneCleanupStarted.add(roomId)) {
      return;
    }
    // 快照流里可能是旧的服务端帧(例如刚重新加入、新帧还没到),
    // 动手前向服务端再确认一次;确认不了(离线)就先不动。
    try {
      final fresh = await ref
          .read(firebaseRoomRepositoryProvider)
          .fetchRoomInfo(roomId: roomId, serverOnly: true);
      final stillGone = dissolved
          ? fresh == null
          : fresh != null && !fresh.isMember(widget.userId);
      if (!stillGone) {
        _goneCleanupStarted.remove(roomId);
        return;
      }
    } catch (_) {
      _goneCleanupStarted.remove(roomId);
      return;
    }
    if (!mounted) {
      _goneCleanupStarted.remove(roomId);
      return;
    }
    final name = ref.read(roomInfoProvider(roomId)).value?.name;
    final l10n = context.l10n;
    final hasName = name != null && name.isNotEmpty;
    final message = dissolved
        ? (hasName ? l10n.roomGoneDissolvedNamed(name) : l10n.roomGoneDissolved)
        : (hasName ? l10n.roomGoneRemovedNamed(name) : l10n.roomGoneRemoved);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    final ok = await cleanupRemovedRoom(
      ref,
      roomId: roomId,
      userId: widget.userId,
    );
    if (ok) {
      _goneCleanupStarted.remove(roomId);
    }
  }

  /// 对**所有**已加入房间做检测(不只当前聚焦的那间)。
  void _watchGoneRooms(List<String> joinedRoomIds) {
    for (final roomId in joinedRoomIds) {
      final info = ref.watch(roomInfoProvider(roomId));
      final dissolved = info.hasValue && info.value == null;
      final removed = wasRemovedFromRoom(info.value, widget.userId);
      if (dissolved || removed) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            unawaited(_handleGoneRoom(roomId, dissolved: dissolved));
          }
        });
      }
    }
  }

  void _createFirstRoom() {
    RoomCreatePageView.push(context, userId: widget.userId);
  }

  void _discoverRooms() {
    RoomDiscoverPageView.push(context, userId: widget.userId);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _celebrationBeatTimer?.cancel();
    _autoExpandTimer?.cancel();
    _lifecycle.dispose();
    _pageController?.dispose();
    _stage.dispose();
    _celebrations.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final browser = ref.watch(roomBrowserProvider);
    final joinedRoomIds = browser.joinedRoomIds;

    // 开发者发布的公告(关掉过的不算);这种语言和英文都没有正文 → 不显示。
    final notice = ref.watch(visibleAppNoticeProvider);
    final noticeText = appNoticeTextFor(context, notice);
    final noticeBar = notice == null || noticeText == null
        ? null
        : AppNoticeBannerView(notice: notice, text: noticeText);

    if (joinedRoomIds.isEmpty) {
      return _EmptyRooms(
        onCreate: _createFirstRoom,
        onDiscover: _discoverRooms,
        onBrowse: _openBrowse,
        notice: noticeBar,
      );
    }

    final focusedRoomId = browser.focusedRoomId ?? joinedRoomIds.first;
    final roomIndex = (joinedRoomIds.indexOf(
      focusedRoomId,
    )).clamp(0, joinedRoomIds.length - 1);
    _pageController ??= PageController(initialPage: roomIndex);

    // 外部聚焦变更(邀请加入后跳转)→ PageView 跟随;
    // 用户自己滑动产生的变更被 currentPage 相等分支吸收。
    ref.listen<String?>(roomBrowserProvider.select((s) => s.focusedRoomId), (
      _,
      next,
    ) {
      final controller = _pageController;
      if (next == null || controller == null || !controller.hasClients) {
        return;
      }
      final targetIndex = ref
          .read(roomBrowserProvider)
          .joinedRoomIds
          .indexOf(next);
      if (targetIndex < 0 ||
          (controller.page?.round() ?? controller.initialPage) == targetIndex) {
        return;
      }
      controller.animateToPage(
        targetIndex,
        duration: CoFitMotion.fanTransition,
        curve: Curves.easeOut,
      );
    });

    ref.listen<int>(appShellIndexProvider, (previous, next) {
      if (next == _roomTabIndex && previous != _roomTabIndex) {
        _onBecameVisible();
      }
    });

    // 已加入列表变化(前面的房间被解散 / 移出 / 退出)时页序会错位:聚焦的房间没变,
    // PageView 却停在同一页码上,显示的是另一间。按聚焦房间的新下标对齐。
    ref.listen<List<String>>(
      roomBrowserProvider.select((s) => s.joinedRoomIds),
      (_, next) {
        final controller = _pageController;
        if (controller == null || !controller.hasClients || next.isEmpty) {
          return;
        }
        final focused = ref.read(roomBrowserProvider).focusedRoomId;
        final index = focused == null ? 0 : next.indexOf(focused);
        if (index < 0 || controller.page?.round() == index) {
          return;
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && controller.hasClients) {
            controller.jumpToPage(index);
          }
        });
      },
    );

    final now = DateTime.now();
    // 屏蔽名单、本机的卡变了要重建(_mergedMembers 里是 read)。
    ref.watch(blockedUserIdsProvider);
    ref.watch(templateCardsProvider);
    final members = _mergedMembers(browser, focusedRoomId, now);
    final activeCount = members
        .where(
          (m) => m.activityStatus.activityState == UserActivityState.active,
        )
        .length;
    final roomInfo = ref.watch(roomInfoProvider(focusedRoomId)).value;
    final connection = ref.watch(roomConnectionStatusProvider(focusedRoomId));
    final hasBanner = connection != RoomConnectionStatus.live;
    _watchGoneRooms(joinedRoomIds);

    final activeDeck = ref.watch(activePlayableDeckProvider);
    final activeDeckName = activeDeck == null
        ? null
        : playableDeckNameText(
            context.l10n,
            activeDeck,
            ref.watch(myDeckDisplayNamesProvider),
          );
    final fanCards = ref.watch(activeHandProvider);

    RoomPresenceMember? self;
    for (final member in members) {
      if (member.userId == widget.userId) {
        self = member;
        break;
      }
    }

    final safeTop = MediaQuery.paddingOf(context).top;
    // 底部 home indicator / 手势条:扇形手牌与牌组 chip 整体抬高,场景同步让位。
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final screenSize = MediaQuery.sizeOf(context);
    final sheetModules = _sheetModules(fanCards);
    _syncStageAvailability(sheetModules.isNotEmpty);
    final selfMember = self;
    // 自己运动中时顶栏下方显示 HUD。
    final selfHudStatus =
        selfMember != null &&
            selfMember.activityStatus.activityState == UserActivityState.active
        ? selfMember.activityStatus
        : null;
    // 自己小人显示的状态:升台途中(或计时已到、完成事件还没处理时)
    // 继续显示最后的运动状态,落到台上才切到「已完成」。
    final ownSession = ref.watch(ownActionSessionProvider);
    ref.listen(ownActionSessionProvider, (previous, next) {
      if (previous != null && next == null) {
        _onOwnSessionCompleted();
      }
    });
    // 有人开始跟着我做(add-follow-card):新出现的人提示一次。
    ref.listen<Map<String, String>>(followersOfSelfProvider, (previous, next) {
      for (final entry in next.entries) {
        if (previous?[entry.key] != entry.value) {
          _onFollowedBy(entry.key, entry.value);
        }
      }
    });
    // 自己小人的样子(身体色、成长阶段)变了:重新告诉房间里的人。
    final ownLook = ref.watch(ownAvatarLookProvider);
    ref.listen<AvatarLook>(ownAvatarLookProvider, (previous, next) {
      unawaited(ref.read(ablyRuntimeProvider.notifier).reassertPresence());
    });
    // 小人进入新的成长阶段:提示一句(汇总第一次读到时不算升阶)。
    ref.listen<AsyncValue<WorkoutSummary?>>(workoutSummaryProvider, (
      previous,
      next,
    ) {
      final before = previous?.value;
      final after = next.value;
      if (before == null || after == null) {
        return;
      }
      final config = ref.read(growthConfigProvider);
      final was = growthProgressOf(before.growthPoints, config);
      final now = growthProgressOf(after.growthPoints, config);
      if (now.stage > was.stage && mounted) {
        unawaited(HapticFeedback.mediumImpact());
        _showSnack(
          context.l10n.growthLevelUp(growthStageLabel(context.l10n, now.stage)),
        );
      }
    });
    // 给我的加油(不管发在哪个房间)冒在自己的小人头顶;读它也让加油的监听开始工作。
    final selfCheer = ref.watch(selfLiveCheerProvider);
    final followedByOthers = ref.watch(followersOfSelfProvider).isNotEmpty;
    final liveStatus = selfMember?.activityStatus;
    if (liveStatus != null &&
        liveStatus.activityState != UserActivityState.idle) {
      _lastActiveStatus = liveStatus;
    }
    final selfStatus =
        _heldStatus ??
        (ownSession != null &&
                liveStatus?.activityState == UserActivityState.idle &&
                _lastActiveStatus != null
            ? _lastActiveStatus
            : liveStatus);
    _stage.reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (sheetModules.isNotEmpty) {
      _measureSheet();
    }
    // 场景收起态的下边距(手牌区),展开时过渡到面板高度。
    final collapsedInset = safeBottom + CoFitDimens.sizeFanHeight;

    return Scaffold(
      body: Stack(
        children: [
          // 场景:左右滑切换房间
          Positioned.fill(
            child: GestureDetector(
              // 点房间里没有按钮的地方(含好友小人)= 收起今日面板
              behavior: HitTestBehavior.translucent,
              onTap: () {
                if (_stage.onStage && !_stage.isBusy) {
                  _stage.collapse();
                }
              },
              child: PageView.builder(
                controller: _pageController,
                itemCount: joinedRoomIds.length,
                onPageChanged: (index) {
                  ref
                      .read(roomBrowserProvider.notifier)
                      .setFocusedRoom(joinedRoomIds[index]);
                },
                itemBuilder: (context, index) {
                  final roomId = joinedRoomIds[index];
                  return AnimatedBuilder(
                    animation: _stage,
                    builder: (context, child) => Padding(
                      padding: EdgeInsets.only(
                        top: safeTop + CoFitDimens.sizeMinTapTarget,
                        bottom: StageRules.sceneBottomInset(
                          collapsedInset: collapsedInset,
                          sheetHeight: _sheetHeight,
                          extent: _stage.extent,
                        ),
                      ),
                      child: child,
                    ),
                    child: Consumer(
                      builder: (context, ref, _) {
                        final roster = _roster(
                          ref,
                          roomId,
                          _mergedMembers(browser, roomId, now),
                        );
                        return RoomScene(
                          members: roster.members,
                          offlineUserIds: roster.offlineUserIds,
                          selfUserId: widget.userId,
                          renderer: ref.watch(avatarRendererProvider),
                          // 自己的小人在独立一层(下方),不随房间滑动
                          showSelf: false,
                          reactions: {
                            for (final entry
                                in ref
                                    .watch(roomLiveCheersProvider(roomId))
                                    .entries)
                              entry.key: _reactionOf(entry.value),
                          },
                          onFriendTap: (member) =>
                              unawaited(_onFriendTap(roomId, member)),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),

          // 自己的小人:独立一层,不随房间滑动;画在今日面板后面。
          // 面板高度测出来之前先不画台上的小人,避免首帧跳一下。
          if (selfMember != null && (_sheetHeight > 0 || !_stage.onStage))
            Positioned.fill(
              child: StageAvatarLayer(
                controller: _stage,
                floatRect: Rect.fromLTRB(
                  0,
                  safeTop + CoFitDimens.sizeMinTapTarget,
                  screenSize.width,
                  screenSize.height - collapsedInset,
                ),
                floatAnchor: RoomScene.selfAnchor,
                sheetHeight: _sheetHeight,
                feetY:
                    avatarViewboxHeight(CoFitDimens.sizeFigureSelf) *
                    avatarFeetFraction,
                onTap: _toggleStage,
                builder: (context) => AvatarBubble(
                  key: const ValueKey('self'),
                  name: context.l10n.roomSelfName,
                  state: selfStatus!.activityState,
                  actionType: RoomScene.actionTypeOf(
                    selfMember.copyWith(activityStatus: selfStatus),
                  ),
                  motionId: selfStatus.motionId,
                  chipText: RoomScene.chipTextOf(
                    selfMember.copyWith(activityStatus: selfStatus),
                    context.l10n,
                  ),
                  isSelf: true,
                  renderer: ref.watch(avatarRendererProvider),
                  // 跟着朋友做时用对方的相位并按时钟对齐,两个小人同拍;
                  // 被别人跟着做时自己也要对齐时钟。
                  phaseSeed: RoomScene.phaseSeedOf(
                    selfStatus.followedUid ?? selfMember.userId,
                  ),
                  clockSynced:
                      selfStatus.followedUid != null || followedByOthers,
                  reaction: selfCheer == null ? null : _reactionOf(selfCheer),
                  look: ownLook,
                  grounded: _stage.onStage,
                  groundedReaction: _stage.reactToLastChange,
                  labelOpacity: _stage.labelOpacity,
                ),
              ),
            ),

          // 顶栏
          Positioned(
            top: safeTop + CoFitDimens.spacingSm,
            left: _dockInset,
            right: CoFitDimens.spacingLg,
            child: RoomTopBar(
              roomName: roomInfo?.name.isNotEmpty == true
                  ? roomInfo!.name
                  : focusedRoomId,
              memberCount: _roster(ref, focusedRoomId, members).members.length,
              activeCount: activeCount,
              roomIndex: roomIndex + 1,
              roomTotal: joinedRoomIds.length,
              onBrowseRooms: _openBrowse,
              onRoomActions: () => _openRoomActions(
                roomId: focusedRoomId,
                roomName: roomInfo?.name.isNotEmpty == true
                    ? roomInfo!.name
                    : focusedRoomId,
                isOwner: roomInfo?.ownerId == widget.userId,
              ),
            ),
          ),

          // 顶栏下方,从上往下:连接状态提示(live 时没有)、公告、自己运动中的 HUD。
          // 最上面是本周灯串(还没读到时不占位置)。
          Positioned(
            top: safeTop + CoFitDimens.sizeMinTapTarget + CoFitDimens.spacingXl,
            left: CoFitDimens.spacingLg,
            right: CoFitDimens.spacingLg,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: CoFitDimens.spacingSm,
              children: [
                RoomWeekGarlandView(
                  roomId: focusedRoomId,
                  roomName: roomInfo?.name.isNotEmpty == true
                      ? roomInfo!.name
                      : focusedRoomId,
                ),
                if (hasBanner) RoomConnectionBanner(status: connection),
                ?noticeBar,
                if (selfHudStatus != null) ActivityHud(status: selfHudStatus),
              ],
            ),
          ),

          // 聚焦模式 scrim(盖住场景与顶栏,点击关闭)
          if (_fanFocused)
            Positioned.fill(
              child: GestureDetector(
                onTap: _closeOverlays,
                child: ColoredBox(
                  color: colors.bgDeep.withValues(
                    alpha: CoFitOpacities.overlay,
                  ),
                ),
              ),
            ),

          // 聚焦模式顶部标题 + 牌组切换(#6b)
          if (_fanFocused)
            Positioned(
              top: safeTop + CoFitDimens.spacingXl,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Text(
                    context.l10n.roomFanFocusTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: CoFitDimens.spacingSm),
                  DeckChip(
                    deckName: activeDeckName ?? context.l10n.roomNoDeck,
                    open: _popoverOpen,
                    onTap: _togglePopover,
                  ),
                ],
              ),
            ),

          // 扇形手牌
          Positioned(
            left: 0,
            right: 0,
            bottom: safeBottom,
            child: _sinkWithStage(
              CardFan(
                cards: fanCards,
                focused: _fanFocused,
                centerIndex: _fanCenterIndex,
                onTapCollapsed: () => setState(() => _fanFocused = true),
                onFocusCard: (index) => setState(() => _fanCenterIndex = index),
                onPlay: (card) => unawaited(_playCard(card, focusedRoomId)),
                onLongPressCard: (card) => unawaited(
                  CardDetailSheetView.show(
                    context,
                    card: card,
                    from: AnalyticsEvents.sourceHand,
                    fromHand: true,
                  ),
                ),
              ),
            ),
          ),

          // 收起态牌组 chip(#6b 左下)
          if (!_fanFocused)
            Positioned(
              left: CoFitDimens.spacingXl,
              bottom: safeBottom + CoFitDimens.sizeDeckChipBottom,
              child: _sinkWithStage(
                DeckChip(
                  deckName: activeDeckName ?? context.l10n.roomNoDeck,
                  open: _popoverOpen,
                  onTap: _togglePopover,
                ),
              ),
            ),

          // 今日面板(台子):展开时盖住收起态手牌,收起时完全移出屏幕
          if (sheetModules.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedBuilder(
                animation: _stage,
                builder: (context, _) => FractionalTranslation(
                  translation: Offset(0, 1 - _stage.extent),
                  child: Transform.translate(
                    offset: Offset(0, _stage.dipOffset),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight:
                            screenSize.height *
                            CoFitDecor.sheetMaxHeightFraction,
                      ),
                      child: HomeSheetPanel(
                        key: _sheetKey,
                        modules: sheetModules,
                        revealed: _stage.modulesRevealed,
                        bottomPadding: safeBottom,
                        reduceMotion: _stage.reduceMotion,
                        onHandleTap: _toggleStage,
                        onHandleDragStart: _stage.dragStart,
                        onHandleDragUpdate: (dy) {
                          if (_sheetHeight > 0) {
                            _stage.dragUpdate(-dy / _sheetHeight);
                          }
                        },
                        onHandleDragEnd: _stage.dragEnd,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // 牌组下拉(悬浮,不挤压布局)
          if (_popoverOpen) ...[
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _popoverOpen = false),
                behavior: HitTestBehavior.translucent,
                child: const SizedBox.expand(),
              ),
            ),
            Positioned(
              left: _fanFocused ? 0 : CoFitDimens.spacingXl,
              right: _fanFocused ? 0 : null,
              top: _fanFocused
                  ? safeTop + CoFitDimens.sizeMinTapTarget * 2
                  : null,
              bottom: _fanFocused
                  ? null
                  : safeBottom +
                        CoFitDimens.sizeDeckChipBottom +
                        CoFitDimens.sizeDockItem +
                        CoFitDimens.spacingSm,
              child: Align(
                alignment: _fanFocused
                    ? Alignment.topCenter
                    : Alignment.bottomLeft,
                child: DeckPopover(
                  current: activeDeck == null
                      ? null
                      : DeckSwitcherEntry(
                          ref: activeDeck.ref,
                          name: activeDeckName!,
                          cardCount: fanCards.length,
                          isOfficial: activeDeck.isOfficial,
                        ),
                  recent: _recentDeckEntries(activeDeck),
                  onSelect: (deckRef) => unawaited(
                    _switchDeck(
                      deckRef,
                      from: AnalyticsEvents.sourceRoomRecent,
                    ),
                  ),
                  onEditCurrent: () {
                    if (activeDeck != null) {
                      unawaited(_editDeck(activeDeck));
                    }
                  },
                  onDetailCurrent: () {
                    if (activeDeck != null) {
                      _openDeckDetail(activeDeck);
                    }
                  },
                  onSeeAll: () => unawaited(_openAllDecks()),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 今日面板模块对房间页的窄接口实现。
class _SheetHost implements HomeSheetHost {
  const _SheetHost(this._state, this._fanCards);

  final _RoomMainViewState _state;
  final List<ActionTemplateCard> _fanCards;

  // 面板 / 小人的动画播完前不响应模块的操作(用户决议 2026-11-21)。
  @override
  void collapseSheet() {
    if (!_state._stage.isBusy) {
      _state._stage.collapse(react: false);
    }
  }

  @override
  bool focusFanOnCard(String cardId) {
    if (_state._stage.isBusy) {
      return false;
    }
    return _state._focusFanOnCard(cardId, _fanCards);
  }

  @override
  ValueListenable<int> get celebrations => _state._celebrations;

  @override
  Duration celebrationDelay(String moduleId) {
    final index = _state._sheetModuleIds.indexOf(moduleId);
    return CoFitMotion.celebrateBeatStagger * (index < 0 ? 0 : index);
  }
}

/// 房间 tab 空态(新用户首屏):主 CTA 直接建房,次 CTA 去「我的房间」手输 ID。
class _EmptyRooms extends StatelessWidget {
  const _EmptyRooms({
    required this.onCreate,
    required this.onDiscover,
    required this.onBrowse,
    this.notice,
  });

  final VoidCallback onCreate;
  final VoidCallback onDiscover;
  final VoidCallback onBrowse;

  /// 公告条;没有就是 null。放在左上导航下方,内容区在剩下的空间里居中。
  final Widget? notice;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;

    final notice = this.notice;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (notice != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  CoFitDimens.spacingLg,
                  CoFitDimens.sizeMinTapTarget + CoFitDimens.spacingXl,
                  CoFitDimens.spacingLg,
                  0,
                ),
                child: notice,
              ),
            Expanded(child: _content(context, colors, textTheme)),
          ],
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    CoFitColors colors,
    TextTheme textTheme,
  ) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: CoFitDimens.sizeAuthFormMaxWidth,
        ),
        child: Padding(
          padding: const EdgeInsets.all(CoFitDimens.spacing3xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: CoFitDimens.spacingLg,
            children: [
              const IdleAvatarFigure(figureHeight: CoFitDimens.sizeFigureHero),
              Column(
                spacing: CoFitDimens.spacingXs,
                children: [
                  Text(
                    context.l10n.roomEmptyTitle,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: CoFitFontWeights.heading,
                    ),
                  ),
                  Text(
                    context.l10n.roomEmptyBody,
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CoFitDimens.spacingSm,
                children: [
                  FilledButton(
                    onPressed: onCreate,
                    child: Text(context.l10n.roomCreateAction),
                  ),
                  OutlinedButton.icon(
                    onPressed: onDiscover,
                    icon: const Icon(Icons.explore_rounded),
                    label: Text(context.l10n.roomDiscoverAction),
                  ),
                  TextButton(
                    onPressed: onBrowse,
                    child: Text(
                      context.l10n.roomHaveInvite,
                      style: TextStyle(color: colors.textSecondary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
