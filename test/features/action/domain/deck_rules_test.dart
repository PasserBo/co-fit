import 'package:cofit/features/action/domain/card_source_filter.dart';
import 'package:cofit/features/action/domain/deck_card_edit.dart';
import 'package:cofit/features/action/domain/deck_traits.dart';
import 'package:cofit/features/action/domain/entity/action_source.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/domain/entity/card_scene_tag.dart';
import 'package:cofit/features/action/domain/recent_decks_repository.dart';
import 'package:flutter_test/flutter_test.dart';

ActionTemplateCard _card(
  String id, {
  ActionType type = ActionType.strength,
  int sec = 60,
  List<CardSceneTag> tags = const [],
  ActionSource source = ActionSource.official,
}) => ActionTemplateCard(
  id: id,
  name: id,
  type: type,
  rawType: type.name,
  source: source,
  ablyActionId: id,
  defaultDurationSec: sec,
  tags: tags,
);

void main() {
  group('deckTraitsOf', () {
    test('张数、总时长、四种类型的张数', () {
      final traits = deckTraitsOf([
        _card('a', sec: 45),
        _card('b', type: ActionType.cardio, sec: 60),
        _card('c', sec: 90),
      ]);
      expect(traits.cardCount, 3);
      expect(traits.totalSec, 195);
      expect(traits.approxMinutes, 3);
      expect(traits.typeCounts[ActionType.strength], 2);
      expect(traits.typeCounts[ActionType.cardio], 1);
      expect(traits.typeCounts[ActionType.core], 0);
    });

    test('共有场景 = 每张卡都带的,按词表顺序', () {
      final traits = deckTraitsOf([
        _card('a', tags: const [CardSceneTag.noSweat, CardSceneTag.quiet]),
        _card(
          'b',
          tags: const [
            CardSceneTag.quiet,
            CardSceneTag.desk,
            CardSceneTag.noSweat,
          ],
        ),
      ]);
      expect(traits.commonTags, [CardSceneTag.quiet, CardSceneTag.noSweat]);
    });

    test('有一张没标签的卡就没有共有场景;空组为 0 分钟', () {
      expect(
        deckTraitsOf([
          _card('a', tags: const [CardSceneTag.quiet]),
          _card('b'),
        ]).commonTags,
        isEmpty,
      );
      final empty = deckTraitsOf(const []);
      expect(empty.approxMinutes, 0);
      expect(empty.commonTags, isEmpty);
    });

    test('不到半分钟也至少算 1 分钟', () {
      expect(deckTraitsOf([_card('a', sec: 20)]).approxMinutes, 1);
    });
  });

  test('cardsOfDeck:按牌组顺序,跳过线上已经没有的,重复照留', () {
    final byId = {'a': _card('a'), 'b': _card('b')};
    expect(cardsOfDeck(const ['b', 'ghost', 'a', 'b'], byId).map((c) => c.id), [
      'b',
      'a',
      'b',
    ]);
  });

  test('cardsMatchingSource', () {
    final cards = [
      _card('o1'),
      _card('m1', source: ActionSource.custom),
      _card('o2'),
    ];
    expect(cardsMatchingSource(cards, CardSourceFilter.all), hasLength(3));
    expect(
      cardsMatchingSource(cards, CardSourceFilter.official).map((c) => c.id),
      ['o1', 'o2'],
    );
    expect(cardsMatchingSource(cards, CardSourceFilter.mine).map((c) => c.id), [
      'm1',
    ]);
  });

  group('改牌组里的卡', () {
    test('勾选:没有就加到最后,有就拿掉所有这张', () {
      expect(cardIdsWithToggled(const ['a', 'b'], 'c'), ['a', 'b', 'c']);
      expect(cardIdsWithToggled(const ['a', 'b', 'a'], 'a'), ['b']);
    });

    test('拿掉', () {
      expect(cardIdsWithout(const ['a', 'b', 'a'], 'a'), ['b']);
      expect(cardIdsWithout(const ['a'], 'z'), ['a']);
    });

    test('拖动排序', () {
      expect(cardIdsMoved(const ['a', 'b', 'c'], 0, 2), ['b', 'c', 'a']);
      expect(cardIdsMoved(const ['a', 'b', 'c'], 2, 0), ['c', 'a', 'b']);
      expect(cardIdsMoved(const ['a', 'b', 'c'], 1, 9), ['a', 'c', 'b']);
    });
  });

  test('最近用过:放到最前、去重、最多 6 条', () {
    expect(recentDeckRefsAfterUse(const ['x', 'y'], 'y'), ['y', 'x']);
    final full = [for (var i = 0; i < recentDeckRefsLimit; i++) 'd$i'];
    final next = recentDeckRefsAfterUse(full, 'new');
    expect(next, hasLength(recentDeckRefsLimit));
    expect(next.first, 'new');
    expect(next, isNot(contains('d${recentDeckRefsLimit - 1}')));
  });
}
