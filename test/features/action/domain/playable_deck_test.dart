import 'package:cofit/features/action/domain/deck_ref.dart';
import 'package:cofit/features/action/domain/entity/action_deck.dart';
import 'package:cofit/features/action/domain/entity/official_deck.dart';
import 'package:cofit/features/action/domain/playable_deck.dart';
import 'package:flutter_test/flutter_test.dart';

const _move = OfficialDeck(
  id: 'move',
  name: '随手动一动',
  cardIds: ['a', 'b'],
  seed: true,
);
const _desk = OfficialDeck(id: 'desk', name: '工位', cardIds: ['c'], seed: true);
const _extra = OfficialDeck(
  id: 'extra',
  name: '加练',
  cardIds: ['d'],
  seed: false,
);
const _mine1 = ActionDeck(id: 'd1', name: '我的', cardIds: ['a']);
const _mine2 = ActionDeck(id: 'd2', name: '晚上', cardIds: ['b']);

void main() {
  group('deck ref', () {
    test('官方牌组的引用带前缀,能解析回 id', () {
      expect(officialDeckRef('move'), 'official:move');
      expect(officialDeckIdOfRef('official:move'), 'move');
    });

    test('我的牌组 id、空、只有前缀都不是官方引用', () {
      expect(officialDeckIdOfRef('d1'), isNull);
      expect(officialDeckIdOfRef(null), isNull);
      expect(officialDeckIdOfRef('official:'), isNull);
    });
  });

  group('defaultOfficialDeck', () {
    test('第一副标为播种的', () {
      expect(defaultOfficialDeck(const [_extra, _move, _desk]), _move);
    });

    test('都没标就第一副,空清单为 null', () {
      expect(defaultOfficialDeck(const [_extra]), _extra);
      expect(defaultOfficialDeck(const []), isNull);
    });
  });

  group('resolveActiveDeck(design.md §1 的顺序)', () {
    test('指向官方牌组且清单里有 → 它,不复制', () {
      final deck = resolveActiveDeck(
        activeRef: 'official:desk',
        myDecks: const [_mine1],
        officialDecks: const [_move, _desk],
      );
      expect(deck?.isOfficial, isTrue);
      expect(deck?.ref, 'official:desk');
      expect(deck?.cardIds, ['c']);
    });

    test('指向我的牌组且找得到 → 它', () {
      final deck = resolveActiveDeck(
        activeRef: 'd2',
        myDecks: const [_mine1, _mine2],
        officialDecks: const [_move],
      );
      expect(deck?.mine, _mine2);
    });

    test('指向的牌组不在了,我的牌组不为空 → 第一副(旧用户行为不变)', () {
      expect(
        resolveActiveDeck(
          activeRef: 'gone',
          myDecks: const [_mine1, _mine2],
          officialDecks: const [_move],
        )?.mine,
        _mine1,
      );
      expect(
        resolveActiveDeck(
          activeRef: 'official:retired',
          myDecks: const [_mine2],
          officialDecks: const [_move],
        )?.mine,
        _mine2,
      );
    });

    test('新用户什么都没写 → 默认官方牌组', () {
      final deck = resolveActiveDeck(
        activeRef: null,
        myDecks: const [],
        officialDecks: const [_extra, _move],
      );
      expect(deck?.ref, 'official:move');
    });

    test('官方牌组下架且没有自己的牌组 → 默认官方牌组', () {
      final deck = resolveActiveDeck(
        activeRef: 'official:retired',
        myDecks: const [],
        officialDecks: const [_move],
      );
      expect(deck?.ref, 'official:move');
    });

    test('什么都没有 → null', () {
      expect(
        resolveActiveDeck(
          activeRef: null,
          myDecks: const [],
          officialDecks: const [],
        ),
        isNull,
      );
    });
  });

  group('playableDeckOfRef', () {
    test('按引用找我的或官方,找不到为 null(不回退)', () {
      expect(
        playableDeckOfRef(
          ref: 'official:move',
          myDecks: const [],
          officialDecks: const [_move],
        )?.official,
        _move,
      );
      expect(
        playableDeckOfRef(
          ref: 'd1',
          myDecks: const [_mine1],
          officialDecks: const [],
        )?.mine,
        _mine1,
      );
      expect(
        playableDeckOfRef(
          ref: 'gone',
          myDecks: const [_mine1],
          officialDecks: const [_move],
        ),
        isNull,
      );
    });
  });

  test('副本的来源', () {
    final copy = PlayableDeck.mine(
      const ActionDeck(
        id: 'd3',
        name: '随手动一动',
        cardIds: [],
        officialDeckId: 'move',
      ),
    );
    expect(copy.basedOnOfficialId, 'move');
    expect(PlayableDeck.official(_move).basedOnOfficialId, 'move');
    expect(PlayableDeck.mine(_mine1).basedOnOfficialId, isNull);
  });
}
