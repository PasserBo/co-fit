import 'package:cofit/features/action/data/in_memory_action_deck_repository.dart';
import 'package:cofit/features/action/data/shared_preferences_recent_decks_repository.dart';
import 'package:cofit/features/action/domain/entity/action_deck.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/domain/entity/official_deck.dart';
import 'package:cofit/features/action/domain/playable_deck.dart';
import 'package:cofit/features/action/domain/recent_decks_repository.dart';
import 'package:cofit/features/action/usecase/copy_deck_usecase.dart';
import 'package:cofit/features/action/usecase/create_deck_usecase.dart';
import 'package:cofit/features/action/usecase/ensure_fallback_deck_usecase.dart';
import 'package:cofit/features/action/usecase/rename_deck_usecase.dart';
import 'package:cofit/features/action/usecase/switch_active_deck_usecase.dart';
import 'package:cofit/features/action/usecase/update_deck_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

ActionTemplateCard _card(String id) => ActionTemplateCard(
  id: id,
  name: id,
  type: ActionType.strength,
  rawType: 'strength',
  ablyActionId: id,
  defaultDurationSec: 60,
);

const _move = OfficialDeck(
  id: 'move',
  name: '随手动一动',
  cardIds: ['a', 'b'],
  seed: true,
);

class _FailingRecentDecks implements RecentDecksRepository {
  @override
  Future<List<String>> load({required String userId}) =>
      Future.error(StateError('disk'));

  @override
  Future<void> save({required String userId, required List<String> refs}) =>
      Future.error(StateError('disk'));
}

void main() {
  group('EnsureFallbackDeckUsecase(新用户不再播种)', () {
    final cards = [for (final id in 'abcdefg'.split('')) _card(id)];

    test('默认官方牌组对得上线上的卡 → 什么都不写', () async {
      final repository = InMemoryActionDeckRepository();
      await EnsureFallbackDeckUsecase(
        repository,
        fallbackDeckName: '我的牌组',
      ).execute(cards: cards, officialDecks: const [_move]);

      expect(await repository.getDecks(), isEmpty);
      expect(await repository.getActiveDeckId(), isNull);
    });

    test('卡还没读到 → 什么都不写', () async {
      final repository = InMemoryActionDeckRepository();
      await EnsureFallbackDeckUsecase(
        repository,
        fallbackDeckName: '我的牌组',
      ).execute(cards: const [], officialDecks: const []);

      expect(await repository.getDecks(), isEmpty);
    });

    test('官方牌组一张都对不上、自己也没有牌组 → 建前 5 张的兜底牌组并设为手牌', () async {
      final repository = InMemoryActionDeckRepository();
      await EnsureFallbackDeckUsecase(
        repository,
        fallbackDeckName: '我的牌组',
      ).execute(
        cards: cards,
        officialDecks: const [
          OfficialDeck(id: 'old', name: '旧', cardIds: ['zz'], seed: true),
        ],
      );

      final decks = await repository.getDecks();
      expect(decks.single.id, EnsureFallbackDeckUsecase.fallbackDeckId);
      expect(decks.single.name, '我的牌组');
      expect(decks.single.cardIds, ['a', 'b', 'c', 'd', 'e']);
      expect(
        await repository.getActiveDeckId(),
        EnsureFallbackDeckUsecase.fallbackDeckId,
      );
    });

    test('已经有自己的牌组 → 不再建兜底', () async {
      final repository = InMemoryActionDeckRepository();
      await repository.createDeck(
        const ActionDeck(id: 'd1', name: '我的', cardIds: ['a']),
      );
      await EnsureFallbackDeckUsecase(
        repository,
        fallbackDeckName: '我的牌组',
      ).execute(cards: cards, officialDecks: const []);

      expect((await repository.getDecks()).single.id, 'd1');
    });
  });

  group('CreateDeckUsecase 的手牌钉住', () {
    test('还没选过手牌时先记下当前手牌,新牌组不会抢走手牌', () async {
      final repository = InMemoryActionDeckRepository();
      await CreateDeckUsecase(
        repository,
      ).execute(name: '我的牌组', currentHandRef: 'official:move');

      expect(await repository.getActiveDeckId(), 'official:move');
    });

    test('已经选过手牌 → 不动', () async {
      final repository = InMemoryActionDeckRepository();
      await repository.createDeck(
        const ActionDeck(id: 'd1', name: 'A', cardIds: []),
      );
      await repository.setActiveDeckId('d1');
      await CreateDeckUsecase(
        repository,
      ).execute(name: '我的牌组', currentHandRef: 'official:move');

      expect(await repository.getActiveDeckId(), 'd1');
    });

    test('名字超长时截到上限', () {
      expect(
        clampDeckName('x' * (CreateDeckUsecase.nameMaxLength + 5)),
        hasLength(CreateDeckUsecase.nameMaxLength),
      );
      expect(clampDeckName('  短  '), '短');
    });
  });

  group('CopyDeckUsecase', () {
    late InMemoryActionDeckRepository repository;
    late CopyDeckUsecase usecase;

    setUp(() {
      repository = InMemoryActionDeckRepository();
      usecase = CopyDeckUsecase(repository, CreateDeckUsecase(repository));
    });

    test('复制官方牌组:记下来源、没改过名、卡一样', () async {
      final copy = await usecase.execute(
        source: PlayableDeck.official(_move),
        storedName: '随手动一动',
        defaultName: '我的牌组',
        currentHandRef: 'd9',
      );

      expect(copy.officialDeckId, 'move');
      expect(copy.nameEdited, isFalse);
      expect(copy.name, '随手动一动');
      expect(copy.cardIds, ['a', 'b']);
    });

    test('复制的正是手牌 → 副本接替成为手牌', () async {
      final copy = await usecase.execute(
        source: PlayableDeck.official(_move),
        storedName: '随手动一动',
        defaultName: '我的牌组',
        currentHandRef: 'official:move',
      );

      expect(await repository.getActiveDeckId(), copy.id);
    });

    test('复制自己的手牌(新建 → 复制当前手牌)→ 手牌不变,新牌组不抢手牌', () async {
      await repository.createDeck(
        const ActionDeck(id: 'd1', name: '晨练', cardIds: ['a']),
      );
      await repository.setActiveDeckId('d1');
      final copy = await usecase.execute(
        source: PlayableDeck.mine(
          const ActionDeck(id: 'd1', name: '晨练', cardIds: ['a']),
        ),
        storedName: '晨练',
        defaultName: '我的牌组 2',
        currentHandRef: 'd1',
      );

      expect(copy.name, '我的牌组 2');
      expect(await repository.getActiveDeckId(), 'd1');
    });

    test('复制的不是手牌 → 手牌不变', () async {
      await repository.createDeck(
        const ActionDeck(id: 'd1', name: 'A', cardIds: []),
      );
      await repository.setActiveDeckId('d1');
      await usecase.execute(
        source: PlayableDeck.official(_move),
        storedName: '随手动一动',
        defaultName: '我的牌组',
        currentHandRef: 'd1',
      );

      expect(await repository.getActiveDeckId(), 'd1');
    });

    test('复制没改过名的副本 → 仍指向官方', () async {
      final copy = await usecase.execute(
        source: PlayableDeck.mine(
          const ActionDeck(
            id: 'd1',
            name: '随手动一动',
            cardIds: ['a'],
            officialDeckId: 'move',
          ),
        ),
        storedName: '随手动一动 2',
        defaultName: '我的牌组',
        currentHandRef: null,
      );

      expect(copy.officialDeckId, 'move');
    });

    test('复制用户写过名字的牌组 → 用默认名,不带来源', () async {
      final copy = await usecase.execute(
        source: PlayableDeck.mine(
          const ActionDeck(
            id: 'd1',
            name: '午休',
            cardIds: ['a'],
            officialDeckId: 'move',
            nameEdited: true,
          ),
        ),
        storedName: '午休',
        defaultName: '我的牌组 2',
        currentHandRef: null,
      );

      expect(copy.name, '我的牌组 2');
      expect(copy.officialDeckId, isNull);
    });
  });

  group('RenameDeckUsecase', () {
    const copy = ActionDeck(
      id: 'd1',
      name: '随手动一动',
      cardIds: [],
      officialDeckId: 'move',
    );

    test('没改文字 → 不保存,仍按语言显示官方名', () async {
      final repository = InMemoryActionDeckRepository();
      await repository.createDeck(copy);
      final changed = await RenameDeckUsecase(UpdateDeckUsecase(repository))
          .execute(
            deck: copy,
            displayedName: 'Move a little',
            newName: ' Move a little ',
          );

      expect(changed, isFalse);
      expect((await repository.getDecks()).single.nameEdited, isFalse);
    });

    test('改了 → 存用户写的名字并标记改过名', () async {
      final repository = InMemoryActionDeckRepository();
      await repository.createDeck(copy);
      final changed = await RenameDeckUsecase(
        UpdateDeckUsecase(repository),
      ).execute(deck: copy, displayedName: '随手动一动', newName: '午休');

      final saved = (await repository.getDecks()).single;
      expect(changed, isTrue);
      expect(saved.name, '午休');
      expect(saved.nameEdited, isTrue);
      expect(saved.officialDeckId, 'move');
    });
  });

  group('SwitchActiveDeckUsecase', () {
    test('设为手牌(官方不复制),并把新旧两副记进最近用过', () async {
      final repository = InMemoryActionDeckRepository();
      final recent = InMemoryRecentDecksRepository();
      await SwitchActiveDeckUsecase(
        repository,
        recent,
        userId: 'u1',
      ).execute(ref: 'official:move', previousRef: 'd1');

      expect(await repository.getActiveDeckId(), 'official:move');
      expect(await repository.getDecks(), isEmpty);
      expect(await recent.load(userId: 'u1'), ['official:move', 'd1']);
    });

    test('最近用过写失败不挡换牌组', () async {
      final repository = InMemoryActionDeckRepository();
      await SwitchActiveDeckUsecase(
        repository,
        _FailingRecentDecks(),
        userId: 'u1',
      ).execute(ref: 'official:move', previousRef: null);

      expect(await repository.getActiveDeckId(), 'official:move');
    });

    test('未登录不记最近用过', () async {
      final recent = InMemoryRecentDecksRepository();
      await SwitchActiveDeckUsecase(
        InMemoryActionDeckRepository(),
        recent,
        userId: null,
      ).execute(ref: 'official:move', previousRef: null);

      expect(await recent.load(userId: 'u1'), isEmpty);
    });
  });
}
