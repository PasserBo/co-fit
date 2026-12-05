import 'package:cofit/features/action/data/in_memory_action_deck_repository.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/domain/entity/official_deck.dart';
import 'package:cofit/features/action/usecase/seed_default_decks_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

ActionTemplateCard _card(String id) => ActionTemplateCard(
  id: id,
  name: id,
  type: ActionType.strength,
  rawType: 'strength',
  ablyActionId: id,
  defaultDurationSec: 60,
);

List<ActionTemplateCard> _cards(Iterable<String> ids) =>
    ids.map(_card).toList();

const _official = [
  OfficialDeck(
    id: 'anytime',
    name: 'Anytime snacks',
    cardIds: ['squat', 'step_jack', 'calf_raise'],
    seed: true,
  ),
  OfficialDeck(
    id: 'noodle',
    name: 'While the noodles cook',
    cardIds: ['squat', 'wall_sit'],
    seed: false,
  ),
  OfficialDeck(
    id: 'desk',
    name: '3 minutes at your desk',
    cardIds: ['sit_to_stand', 'neck_stretch'],
    seed: true,
  ),
];

const _allIds = [
  'squat',
  'step_jack',
  'calf_raise',
  'wall_sit',
  'sit_to_stand',
  'neck_stretch',
];

SeedDefaultDecksUsecase _usecase(InMemoryActionDeckRepository repository) =>
    SeedDefaultDecksUsecase(repository, fallbackDeckName: 'My deck');

void main() {
  test('播种 seed 为 true 的官方牌组,按清单顺序,第一副是当前牌组', () async {
    final repository = InMemoryActionDeckRepository();

    await _usecase(
      repository,
    ).execute(cards: _cards(_allIds), officialDecks: _official);

    final decks = await repository.getDecks();
    expect(decks.map((d) => d.id), ['deck_1', 'deck_2']);
    // 名字来自官方牌组清单(接线处已按系统语言取好),usecase 自己不带文字
    expect(decks.map((d) => d.name), [
      'Anytime snacks',
      '3 minutes at your desk',
    ]);
    expect(decks[0].cardIds, ['squat', 'step_jack', 'calf_raise']);
    expect(decks[1].cardIds, ['sit_to_stand', 'neck_stretch']);
    expect(await repository.getActiveDeckId(), 'deck_1');
  });

  test('幂等:再跑一次不会多出牌组', () async {
    final repository = InMemoryActionDeckRepository();
    final usecase = _usecase(repository);

    await usecase.execute(cards: _cards(_allIds), officialDecks: _official);
    await usecase.execute(cards: _cards(_allIds), officialDecks: _official);

    expect(await repository.getDecks(), hasLength(2));
  });

  test('还没有读到卡时什么都不做', () async {
    final repository = InMemoryActionDeckRepository();

    await _usecase(
      repository,
    ).execute(cards: const [], officialDecks: _official);

    expect(await repository.getDecks(), isEmpty);
  });

  test('用户已有牌组时不动', () async {
    final repository = InMemoryActionDeckRepository(
      seedCards: _cards(['a', 'b', 'c', 'd']),
    );
    final before = await repository.getDecks();

    await _usecase(
      repository,
    ).execute(cards: _cards(_allIds), officialDecks: _official);

    expect(await repository.getDecks(), before);
  });

  test('线上缺的卡跳过;一张都不在线上的牌组不播种', () async {
    final repository = InMemoryActionDeckRepository();

    // 「随手」只上线了 squat、calf_raise;「工位」两张都还没上线
    await _usecase(repository).execute(
      cards: _cards(['squat', 'calf_raise', 'wall_sit']),
      officialDecks: _official,
    );

    final decks = await repository.getDecks();
    expect(decks, hasLength(1));
    expect(decks.single.id, 'deck_1');
    expect(decks.single.cardIds, ['squat', 'calf_raise']);
    expect(await repository.getActiveDeckId(), 'deck_1');
  });

  test('一副都播不出来(清单为空 / 线上是旧卡集)时给一副兜底牌组', () async {
    for (final officialDecks in [const <OfficialDeck>[], _official]) {
      final repository = InMemoryActionDeckRepository();

      await _usecase(repository).execute(
        cards: _cards(['a', 'b', 'c', 'd', 'e', 'f', 'g']),
        officialDecks: officialDecks,
      );

      final decks = await repository.getDecks();
      expect(decks, hasLength(1));
      expect(decks.single.name, 'My deck');
      expect(decks.single.cardIds, ['a', 'b', 'c', 'd', 'e']);
      expect(await repository.getActiveDeckId(), 'deck_1');
    }
  });
}
