import 'package:cofit/features/action/domain/deck_display_name.dart';
import 'package:cofit/features/action/domain/entity/action_deck.dart';
import 'package:cofit/features/action/domain/entity/official_deck.dart';
import 'package:flutter_test/flutter_test.dart';

const _official = [
  OfficialDeck(id: 'move', name: 'Move a little', cardIds: ['a'], seed: true),
  OfficialDeck(id: 'desk', name: 'At the desk', cardIds: ['b'], seed: true),
];

void main() {
  group('deckDisplayNames', () {
    test('没改过名的副本显示当前语言的官方名,不用存下来的名字', () {
      final names = deckDisplayNames(
        myDecks: const [
          ActionDeck(
            id: 'd1',
            name: '随手动一动',
            cardIds: [],
            officialDeckId: 'move',
          ),
        ],
        officialDecks: _official,
      );
      expect(names['d1'], const DeckDisplayName(name: 'Move a little'));
    });

    test('改过名的副本、普通牌组显示存下来的名字', () {
      final names = deckDisplayNames(
        myDecks: const [
          ActionDeck(
            id: 'd1',
            name: '午休',
            cardIds: [],
            officialDeckId: 'move',
            nameEdited: true,
          ),
          ActionDeck(id: 'd2', name: '晚上', cardIds: []),
        ],
        officialDecks: _official,
      );
      expect(names['d1'], const DeckDisplayName(name: '午休'));
      expect(names['d2'], const DeckDisplayName(name: '晚上'));
    });

    test('同一副官方牌组的多份副本从第二份起编号,改过名的不占号', () {
      final names = deckDisplayNames(
        myDecks: const [
          ActionDeck(id: 'a', name: 'x', cardIds: [], officialDeckId: 'move'),
          ActionDeck(
            id: 'b',
            name: '改了',
            cardIds: [],
            officialDeckId: 'move',
            nameEdited: true,
          ),
          ActionDeck(id: 'c', name: 'x', cardIds: [], officialDeckId: 'move'),
          ActionDeck(id: 'd', name: 'y', cardIds: [], officialDeckId: 'desk'),
        ],
        officialDecks: _official,
      );
      expect(names['a']!.copyNumber, 1);
      expect(
        names['c'],
        const DeckDisplayName(name: 'Move a little', copyNumber: 2),
      );
      expect(names['d']!.copyNumber, 1);
    });

    test('来源官方牌组已不在清单里 → 退回存下来的名字', () {
      final names = deckDisplayNames(
        myDecks: const [
          ActionDeck(
            id: 'd1',
            name: '旧官方名',
            cardIds: [],
            officialDeckId: 'retired',
          ),
        ],
        officialDecks: _official,
      );
      expect(names['d1']!.name, '旧官方名');
    });
  });

  group('nextDefaultDeckNumber', () {
    String nameOf(int n) => n == 1 ? '我的牌组' : '我的牌组 $n';

    test('没人用默认名 → 1', () {
      expect(nextDefaultDeckNumber(const ['晚上'], nameOf), 1);
    });

    test('取还没出现过的最小编号', () {
      expect(nextDefaultDeckNumber(const ['我的牌组'], nameOf), 2);
      expect(nextDefaultDeckNumber(const ['我的牌组', '我的牌组 3'], nameOf), 2);
      expect(nextDefaultDeckNumber(const ['我的牌组', '我的牌组 2'], nameOf), 3);
    });
  });
}
