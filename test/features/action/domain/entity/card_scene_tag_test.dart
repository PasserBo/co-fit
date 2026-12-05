import 'package:cofit/features/action/domain/entity/card_scene_tag.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('数据里的键与词表一致,顺序就是词表顺序', () {
    expect(CardSceneTag.values.map((t) => t.key), [
      'quiet',
      'desk',
      'no_sweat',
      'bed',
      'walk',
    ]);
  });

  test('读出来按词表顺序排,重复的只留一个', () {
    expect(CardSceneTag.listFrom(['walk', 'quiet', 'walk', 'desk']), [
      CardSceneTag.quiet,
      CardSceneTag.desk,
      CardSceneTag.walk,
    ]);
  });

  test('不认识的值丢掉,不是数组就当没有标签,都不抛错', () {
    expect(CardSceneTag.listFrom(['quiet', 'stairs', 3, null]), [
      CardSceneTag.quiet,
    ]);
    expect(CardSceneTag.listFrom(null), isEmpty);
    expect(CardSceneTag.listFrom('quiet'), isEmpty);
    expect(CardSceneTag.listFrom(const <String>[]), isEmpty);
  });
}
