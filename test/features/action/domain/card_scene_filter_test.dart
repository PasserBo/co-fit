import 'package:cofit/features/action/domain/card_scene_filter.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/domain/entity/card_scene_tag.dart';
import 'package:flutter_test/flutter_test.dart';

ActionTemplateCard _card(String id, [List<CardSceneTag> tags = const []]) =>
    ActionTemplateCard(
      id: id,
      name: id,
      type: ActionType.strength,
      rawType: 'strength',
      ablyActionId: id,
      defaultDurationSec: 60,
      tags: tags,
    );

void main() {
  final cards = [
    _card('squat', [CardSceneTag.quiet, CardSceneTag.desk]),
    _card('jumping_jack'),
    _card('cat_cow', [CardSceneTag.quiet, CardSceneTag.bed]),
    _card('march', [CardSceneTag.quiet, CardSceneTag.desk, CardSceneTag.walk]),
  ];

  test('没选标签 = 全部卡,顺序不变', () {
    expect(cardsMatchingScenes(cards, {}).map((c) => c.id), [
      'squat',
      'jumping_jack',
      'cat_cow',
      'march',
    ]);
  });

  test('选了几个就要同时都带(取交集)', () {
    expect(cardsMatchingScenes(cards, {CardSceneTag.quiet}).map((c) => c.id), [
      'squat',
      'cat_cow',
      'march',
    ]);
    expect(
      cardsMatchingScenes(cards, {
        CardSceneTag.quiet,
        CardSceneTag.desk,
      }).map((c) => c.id),
      ['squat', 'march'],
    );
    expect(
      cardsMatchingScenes(cards, {CardSceneTag.desk, CardSceneTag.bed}),
      isEmpty,
    );
  });

  test('出现过的标签按词表顺序列出', () {
    expect(sceneTagsIn(cards), [
      CardSceneTag.quiet,
      CardSceneTag.desk,
      CardSceneTag.bed,
      CardSceneTag.walk,
    ]);
    expect(sceneTagsIn([_card('a'), _card('b')]), isEmpty);
  });
}
