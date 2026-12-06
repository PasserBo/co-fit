import 'dart:async';

import 'package:cofit/core/analytics/analytics_provider.dart';
import 'package:cofit/core/analytics/analytics_tracker.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/action/data/in_memory_action_deck_repository.dart';
import 'package:cofit/features/action/data/shared_preferences_recent_decks_repository.dart';
import 'package:cofit/features/action/domain/entity/action_deck.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/domain/entity/official_deck.dart';
import 'package:cofit/features/action/domain/official_deck_repository.dart';
import 'package:cofit/features/action/domain/playable_deck.dart';
import 'package:cofit/features/action/presentation/action_template_usecase_provider.dart';
import 'package:cofit/features/action/presentation/deck_flows.dart';
import 'package:cofit/features/action/presentation/view/card_detail_sheet_view.dart';
import 'package:cofit/features/action/presentation/view/card_library_page.dart';
import 'package:cofit/features/action/presentation/view/deck_detail_page_view.dart';
import 'package:cofit/features/action/provider/action_deck_repository_provider.dart';
import 'package:cofit/features/action/provider/action_decks_provider.dart';
import 'package:cofit/features/auth/provider/auth_state_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 牌组动线(redesign-deck-flows)的页面级测试:内存仓库 + 官方清单假实现。
/// 没挂多语言代理,文案是简体中文。

ActionTemplateCard _card(String id) => ActionTemplateCard(
  id: id,
  name: '卡$id',
  type: ActionType.strength,
  rawType: 'strength',
  ablyActionId: id,
  defaultDurationSec: 60,
);

final _cards = [_card('a'), _card('b'), _card('c')];

const _move = OfficialDeck(
  id: 'move',
  name: '随手动一动',
  cardIds: ['a', 'b'],
  seed: true,
);

class _FakeOfficialDecks implements OfficialDeckRepository {
  @override
  Future<List<OfficialDeck>> getOfficialDecks() async => const [_move];
}

/// 存牌组总是失败(离线 / 被拒)。
class _FailingUpdateRepository extends InMemoryActionDeckRepository {
  @override
  Future<void> updateDeck(ActionDeck deck) =>
      Future.error(StateError('offline'));
}

/// 像真的 Firestore 一样慢:建 / 存牌组要等 [gate] 放行(服务端还没确认),
/// 读列表要 [readDelay]。同一台设备上的写入按发出顺序生效。
class _SlowRepository extends InMemoryActionDeckRepository {
  Completer<void>? gate;
  Duration readDelay = Duration.zero;

  Future<void> _wait() async {
    final wait = gate;
    if (wait != null) {
      await wait.future;
    }
  }

  @override
  Future<void> updateDeck(ActionDeck deck) async {
    await _wait();
    return super.updateDeck(deck);
  }

  @override
  Future<void> createDeck(ActionDeck deck) async {
    await _wait();
    return super.createDeck(deck);
  }

  @override
  Future<List<ActionDeck>> getDecks() async {
    if (readDelay > Duration.zero) {
      await Future<void>.delayed(readDelay);
    }
    return super.getDecks();
  }
}

/// 测试里直接读仓库:先关掉假的读延迟(假时间只在 pump 时前进,直接 await 会卡住)。
Future<List<ActionDeck>> _readNow(_SlowRepository repository) {
  repository.readDelay = Duration.zero;
  return repository.getDecks();
}

/// 每帧 50ms 推进 [n] 帧(读列表慢的时候用;pumpAndSettle 在慢读期间会提前停)。
Future<void> _frames(WidgetTester tester, int n) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

late ProviderContainer _container;

/// 记下所有埋点(事件名, 参数)。
class _RecordingTracker implements AnalyticsTracker {
  final events = <(String, Map<String, Object>)>[];

  @override
  Future<void> log(String name, [Map<String, Object> params = const {}]) async {
    events.add((name, Map.of(params)));
  }
}

late _RecordingTracker _tracker;

/// 某个事件记下的参数,按发生顺序。
List<Map<String, Object>> _logged(String name) => [
  for (final (event, params) in _tracker.events)
    if (event == name) params,
];

Future<void> _pump(
  WidgetTester tester,
  InMemoryActionDeckRepository repository,
  Widget home,
) async {
  _tracker = _RecordingTracker();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        analyticsTrackerProvider.overrideWithValue(_tracker),
        authStateProvider.overrideWith((ref) => Stream.value(null)),
        actionDeckRepositoryProvider.overrideWithValue(repository),
        officialDeckRepositoryProvider.overrideWithValue(_FakeOfficialDecks()),
        recentDecksRepositoryProvider.overrideWithValue(
          InMemoryRecentDecksRepository(),
        ),
        templateCardsProvider.overrideWith((ref) async => _cards),
      ],
      child: MaterialApp(
        theme: CoFitTheme.dark,
        home: Consumer(
          builder: (context, ref, _) {
            _container = ProviderScope.containerOf(context);
            // 让手牌相关的 provider 一直有人听着,和房间页一样。
            ref.watch(activePlayableDeckProvider);
            return home;
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// 卡片详情里的小人一直在动,pumpAndSettle 等不到停;固定推进一段时间。
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// 一个按钮,点了跑 [run](拿得到挂在页面下的 context)。
Widget _launcher(Future<void> Function(BuildContext context) run) {
  return Scaffold(
    body: Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => run(context),
          child: const Text('go'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('官方牌组详情:用这副 → 直接成为手牌,不复制', (tester) async {
    final repository = InMemoryActionDeckRepository();
    await repository.createDeck(
      const ActionDeck(id: 'd1', name: '晚上', cardIds: ['c']),
    );
    await repository.setActiveDeckId('d1');
    await _pump(
      tester,
      repository,
      const DeckDetailPageView(deckRef: 'official:move'),
    );

    expect(find.text('官方'), findsOneWidget);
    expect(find.text('用这副'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('deck_detail_primary')));
    await tester.pumpAndSettle();

    expect(await repository.getActiveDeckId(), 'official:move');
    expect(await repository.getDecks(), hasLength(1));
    final primary = tester.widget<FilledButton>(
      find.byKey(const ValueKey('deck_detail_primary')),
    );
    expect(primary.onPressed, isNull);
    expect(_logged('deck_set_as_hand'), [
      {
        'deck_kind': 'official',
        'official_deck_id': 'move',
        'source': 'deck_detail',
      },
    ]);
  });

  testWidgets('官方牌组详情:复制并编辑 → 记下来源,直接进组牌页', (tester) async {
    final repository = InMemoryActionDeckRepository();
    await _pump(
      tester,
      repository,
      const DeckDetailPageView(deckRef: 'official:move'),
    );

    expect(find.text('复制并编辑'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('deck_detail_secondary')));
    await tester.pumpAndSettle();

    final decks = await repository.getDecks();
    expect(decks.single.officialDeckId, 'move');
    expect(decks.single.cardIds, ['a', 'b']);
    expect(find.byKey(const ValueKey('deck_builder_done')), findsOneWidget);
    // 复制的正是手牌(新用户的默认官方牌组)→ 副本接替成为手牌。
    expect(await repository.getActiveDeckId(), decks.single.id);
    expect(_logged('deck_created'), [
      {
        'start': 'official',
        'source': 'deck_detail',
        'official_deck_id': 'move',
        'my_deck_count': 1,
      },
    ]);
    expect(_logged('deck_builder_opened'), [
      {'source': 'deck_detail_copy'},
    ]);
    // 副本接替成为手牌是自动的,不算用户换手牌。
    expect(_logged('deck_set_as_hand'), isEmpty);
  });

  testWidgets('编辑官方牌组不再确认:直接复制一份,在副本上改', (tester) async {
    final repository = InMemoryActionDeckRepository();
    await _pump(
      tester,
      repository,
      _launcher(
        (context) =>
            DeckFlows.edit(context, PlayableDeck.official(_move), from: 'room'),
      ),
    );

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect((await repository.getDecks()).single.officialDeckId, 'move');
    expect(find.byKey(const ValueKey('deck_builder_done')), findsOneWidget);
    // 改的正是手牌(默认官方牌组)→ 副本接替成为手牌。
    final copyId = (await repository.getDecks()).single.id;
    expect(await repository.getActiveDeckId(), copyId);
    expect(_logged('deck_created').single['source'], 'room');
    expect(_logged('deck_builder_opened'), [
      {'source': 'room'},
    ]);
  });

  testWidgets('组牌页:点库里的卡加进去、点牌组里的卡拿掉,自动保存', (tester) async {
    final repository = InMemoryActionDeckRepository();
    await repository.createDeck(
      const ActionDeck(id: 'd1', name: '晚上', cardIds: ['a']),
    );
    await _pump(
      tester,
      repository,
      _launcher(
        (context) => DeckFlows.openBuilder(context, 'd1', from: 'deck_detail'),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('library_card_c')));
    await tester.pumpAndSettle();
    expect((await repository.getDecks()).single.cardIds, ['a', 'c']);
    expect(find.text('已加入「卡c」'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('deck_slot_0_a')));
    await tester.pumpAndSettle();
    expect((await repository.getDecks()).single.cardIds, ['c']);

    await tester.tap(find.text('撤销'));
    await tester.pumpAndSettle();
    expect((await repository.getDecks()).single.cardIds, ['a', 'c']);

    await tester.tap(find.byKey(const ValueKey('deck_builder_done')));
    await tester.pumpAndSettle();
    expect(find.text('go'), findsOneWidget);
    expect(_logged('deck_builder_closed'), [
      {
        'added_count': 1,
        'removed_count': 1,
        'moved_count': 0,
        'undo_count': 1,
        'card_count': 2,
      },
    ]);
  });

  testWidgets('组牌页:保存失败 → 退回保存前的样子', (tester) async {
    final repository = _FailingUpdateRepository();
    await repository.createDeck(
      const ActionDeck(id: 'd1', name: '晚上', cardIds: ['a']),
    );
    await _pump(
      tester,
      repository,
      _launcher(
        (context) => DeckFlows.openBuilder(context, 'd1', from: 'deck_detail'),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('library_card_c')));
    await tester.pumpAndSettle();

    expect((await repository.getDecks()).single.cardIds, ['a']);
    expect(find.byKey(const ValueKey('deck_slot_1_c')), findsNothing);
    expect(find.byKey(const ValueKey('deck_slot_0_a')), findsOneWidget);
  });

  testWidgets('组牌页:上一次保存还没回来就点完成 → 最后的改动照样存上,撤销提示收起', (tester) async {
    final repository = _SlowRepository();
    await repository.createDeck(
      const ActionDeck(id: 'd1', name: '晚上', cardIds: ['a']),
    );
    await _pump(
      tester,
      repository,
      _launcher(
        (context) => DeckFlows.openBuilder(context, 'd1', from: 'deck_detail'),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    final gate = repository.gate = Completer<void>();
    await tester.tap(find.byKey(const ValueKey('library_card_c')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('library_card_b')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('deck_builder_done')));
    await tester.pumpAndSettle();

    expect(find.text('go'), findsOneWidget);
    expect(find.text('撤销'), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();
    expect((await repository.getDecks()).single.cardIds, ['a', 'c', 'b']);
  });

  testWidgets('牌库来源筛选:换了才记一条 library_source_filtered', (tester) async {
    await _pump(
      tester,
      InMemoryActionDeckRepository(),
      const CardLibraryPage(),
    );

    await tester.tap(find.byKey(const ValueKey('library_source_official')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('library_source_official')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('library_source_mine')));
    await tester.pumpAndSettle();

    expect(_logged('library_source_filtered'), [
      {'filter': 'official'},
      {'filter': 'mine'},
    ]);
  });

  group('读写像真机一样慢', () {
    testWidgets('新建空白牌组:列表还在重读时进组牌页,不会自己关掉,第一下改动照样存上', (tester) async {
      final repository = _SlowRepository();
      await _pump(tester, repository, _launcher(DeckFlows.createNew));
      repository.readDelay = const Duration(milliseconds: 200);

      await tester.tap(find.text('go'));
      await _frames(tester, 10);
      await tester.tap(find.byKey(const ValueKey('new_deck_blank')));
      await _frames(tester, 20);
      expect(find.byKey(const ValueKey('deck_builder_done')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('library_card_c')));
      await _frames(tester, 20);
      expect((await _readNow(repository)).single.cardIds, ['c']);
      expect(find.byKey(const ValueKey('deck_builder_done')), findsOneWidget);
    });

    testWidgets('官方牌组复制并编辑:组牌页不会自己关掉;连点只复制一副', (tester) async {
      final repository = _SlowRepository();
      await _pump(
        tester,
        repository,
        const DeckDetailPageView(deckRef: 'official:move'),
      );
      repository.readDelay = const Duration(milliseconds: 200);
      final gate = repository.gate = Completer<void>();

      await tester.tap(find.byKey(const ValueKey('deck_detail_secondary')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('deck_detail_secondary')));
      await tester.pump();
      gate.complete();
      await _frames(tester, 20);

      expect(await _readNow(repository), hasLength(1));
      expect(find.byKey(const ValueKey('deck_builder_done')), findsOneWidget);
    });

    testWidgets('牌组详情盖在别的页面上:删除后只回到下面那一页', (tester) async {
      final repository = _SlowRepository();
      await repository.createDeck(
        const ActionDeck(id: 'd1', name: '晚上', cardIds: ['a']),
      );
      await repository.createDeck(
        const ActionDeck(id: 'd2', name: '早上', cardIds: ['b']),
      );
      await _pump(
        tester,
        repository,
        _launcher(
          (context) => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('中间那页')),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      unawaited(DeckFlows.openDetail(tester.element(find.text('中间那页')), 'd1'));
      await tester.pumpAndSettle();
      repository.readDelay = const Duration(milliseconds: 200);

      await tester.tap(find.byKey(const ValueKey('deck_detail_menu')));
      await _frames(tester, 10);
      await tester.tap(find.text('删除牌组'));
      await _frames(tester, 10);
      await tester.tap(find.text('删除'));
      await _frames(tester, 20);

      expect((await _readNow(repository)).map((d) => d.id), ['d2']);
      expect(find.text('中间那页'), findsOneWidget);
    });

    testWidgets('从手牌拿掉:连点只存一次,只关面板自己', (tester) async {
      final repository = _SlowRepository();
      await repository.createDeck(
        const ActionDeck(id: 'd1', name: '晚上', cardIds: ['a', 'b']),
      );
      await repository.setActiveDeckId('d1');
      await _pump(
        tester,
        repository,
        _launcher(
          (context) => CardDetailSheetView.show(
            context,
            card: _cards.first,
            from: 'hand',
            fromHand: true,
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await _settle(tester);
      final gate = repository.gate = Completer<void>();

      final remove = find.byKey(const ValueKey('card_detail_remove_from_hand'));
      await tester.tap(remove);
      await tester.pump();
      await tester.tap(remove, warnIfMissed: false);
      await tester.pump();
      gate.complete();
      await _settle(tester);

      expect((await _readNow(repository)).single.cardIds, ['b']);
      expect(find.text('go'), findsOneWidget);
    });

    testWidgets('组牌页:保存还没回来时长按看详情 → 等保存落地再打开,在详情里改不会盖掉刚才的改动', (tester) async {
      final repository = _SlowRepository();
      await repository.createDeck(
        const ActionDeck(id: 'd1', name: '晚上', cardIds: ['a']),
      );
      await _pump(
        tester,
        repository,
        _launcher(
          (context) =>
              DeckFlows.openBuilder(context, 'd1', from: 'deck_detail'),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();

      final gate = repository.gate = Completer<void>();
      await tester.tap(find.byKey(const ValueKey('library_card_c')));
      await tester.pump();
      await tester.longPress(find.byKey(const ValueKey('library_card_b')));
      await _frames(tester, 4);
      expect(find.byKey(const ValueKey('card_detail_deck_d1')), findsNothing);

      repository.gate = null;
      gate.complete();
      await _settle(tester);
      expect(find.byKey(const ValueKey('card_detail_deck_d1')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('card_detail_deck_d1')));
      await _settle(tester);
      expect((await _readNow(repository)).single.cardIds, ['a', 'c', 'b']);

      // 关掉详情:组牌页跟上详情里的改动。
      await tester.tapAt(const Offset(10, 10));
      await _settle(tester);
      expect(find.byKey(const ValueKey('deck_slot_2_b')), findsOneWidget);
    });
  });

  testWidgets('新建牌组 → 空白:默认名、进组牌页,手牌不跳', (tester) async {
    final repository = InMemoryActionDeckRepository();
    await _pump(tester, repository, _launcher(DeckFlows.createNew));

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('new_deck_blank')));
    await tester.pumpAndSettle();

    final deck = (await repository.getDecks()).single;
    expect(deck.name, '我的牌组');
    expect(deck.cardIds, isEmpty);
    expect(find.byKey(const ValueKey('deck_builder_empty')), findsOneWidget);
    expect(await repository.getActiveDeckId(), 'official:move');
    expect(_logged('deck_created'), [
      {'start': 'blank', 'source': 'new_deck_sheet', 'my_deck_count': 1},
    ]);
    expect(_logged('deck_builder_opened'), [
      {'source': 'new_deck_sheet'},
    ]);
  });

  testWidgets('新建牌组 → 从官方牌组:选一副后复制', (tester) async {
    final repository = InMemoryActionDeckRepository();
    await _pump(tester, repository, _launcher(DeckFlows.createNew));

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('new_deck_official')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('new_deck_official_move')));
    await tester.pumpAndSettle();

    final deck = (await repository.getDecks()).single;
    expect(deck.officialDeckId, 'move');
    expect(find.byKey(const ValueKey('deck_builder_done')), findsOneWidget);
  });

  testWidgets('卡片详情:勾选我的牌组就加进去,再点拿掉', (tester) async {
    final repository = InMemoryActionDeckRepository();
    await repository.createDeck(
      const ActionDeck(id: 'd1', name: '晚上', cardIds: ['b']),
    );
    await _pump(
      tester,
      repository,
      _launcher(
        (context) => CardDetailSheetView.show(
          context,
          card: _cards.first,
          from: 'library',
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await _settle(tester);

    expect(find.text('在我的哪些牌组里'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('card_detail_official_move')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('card_detail_deck_d1')));
    await _settle(tester);
    expect((await repository.getDecks()).single.cardIds, ['b', 'a']);

    await tester.tap(find.byKey(const ValueKey('card_detail_deck_d1')));
    await _settle(tester);
    expect((await repository.getDecks()).single.cardIds, ['b']);
    expect(_logged('card_detail_opened'), [
      {'source': 'library'},
    ]);
    expect(_logged('deck_card_toggled'), [
      {'source': 'card_detail', 'added': 1},
      {'source': 'card_detail', 'added': 0},
    ]);
  });

  testWidgets('从手牌打开:可以把这张卡从正在用的我的牌组拿掉', (tester) async {
    final repository = InMemoryActionDeckRepository();
    await repository.createDeck(
      const ActionDeck(id: 'd1', name: '晚上', cardIds: ['a', 'b', 'a']),
    );
    await repository.setActiveDeckId('d1');
    await _pump(
      tester,
      repository,
      _launcher(
        (context) => CardDetailSheetView.show(
          context,
          card: _cards.first,
          from: 'hand',
          fromHand: true,
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await _settle(tester);

    await tester.tap(
      find.byKey(const ValueKey('card_detail_remove_from_hand')),
    );
    await _settle(tester);
    expect((await repository.getDecks()).single.cardIds, ['b']);
    expect(_logged('deck_card_toggled'), [
      {'source': 'hand', 'added': 0},
    ]);
  });

  testWidgets('手牌是官方牌组时,从手牌打开没有「拿掉」', (tester) async {
    final repository = InMemoryActionDeckRepository();
    await _pump(
      tester,
      repository,
      _launcher(
        (context) => CardDetailSheetView.show(
          context,
          card: _cards.first,
          from: 'hand',
          fromHand: true,
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await _settle(tester);

    expect(
      find.byKey(const ValueKey('card_detail_remove_from_hand')),
      findsNothing,
    );
  });

  testWidgets('删除最后一副正在用的牌组 → 提示并换成默认官方牌组', (tester) async {
    final repository = InMemoryActionDeckRepository();
    await repository.createDeck(
      const ActionDeck(id: 'd1', name: '晚上', cardIds: ['a']),
    );
    await repository.setActiveDeckId('d1');
    await _pump(tester, repository, const DeckDetailPageView(deckRef: 'd1'));

    await tester.tap(find.byKey(const ValueKey('deck_detail_menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除牌组'));
    await tester.pumpAndSettle();
    expect(find.textContaining('随手动一动'), findsWidgets);
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();

    expect(await repository.getDecks(), isEmpty);
    expect(_container.read(activeDeckRefProvider), 'official:move');
    expect(_logged('deck_deleted'), [
      {'was_hand': 1, 'my_deck_count': 0},
    ]);
  });
}
