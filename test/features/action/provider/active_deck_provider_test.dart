import 'dart:async';

import 'package:cofit/features/action/data/in_memory_action_deck_repository.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/domain/entity/official_deck.dart';
import 'package:cofit/features/action/domain/official_deck_repository.dart';
import 'package:cofit/features/action/presentation/action_template_usecase_provider.dart';
import 'package:cofit/features/action/provider/action_deck_repository_provider.dart';
import 'package:cofit/features/action/provider/action_decks_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 手牌要等存下来的引用读到再解析:冷启动不能先闪一下默认官方牌组。

ActionTemplateCard _card(String id) => ActionTemplateCard(
  id: id,
  name: id,
  type: ActionType.strength,
  rawType: 'strength',
  ablyActionId: id,
  defaultDurationSec: 60,
);

const _decks = [
  OfficialDeck(id: 'move', name: '随手动一动', cardIds: ['a'], seed: true),
  OfficialDeck(id: 'desk', name: '工位 3 分钟', cardIds: ['b'], seed: false),
];

class _FakeOfficialDecks implements OfficialDeckRepository {
  @override
  Future<List<OfficialDeck>> getOfficialDecks() async => _decks;
}

/// 手牌引用由测试决定什么时候读到(或读失败)。
class _SlowActiveRefRepository extends InMemoryActionDeckRepository {
  final activeRef = Completer<String?>();

  @override
  Future<String?> getActiveDeckId() => activeRef.future;
}

ProviderContainer _container(_SlowActiveRefRepository repository) {
  final container = ProviderContainer(
    overrides: [
      actionDeckRepositoryProvider.overrideWithValue(repository),
      officialDeckRepositoryProvider.overrideWithValue(_FakeOfficialDecks()),
      templateCardsProvider.overrideWith(
        (ref) async => [_card('a'), _card('b')],
      ),
    ],
  );
  addTearDown(container.dispose);
  // 保持订阅,免得 autoDispose / 重建打断读取。
  container.listen(activePlayableDeckProvider, (_, _) {});
  container.listen(activeHandLoadingProvider, (_, _) {});
  return container;
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  test('引用没读到 → 手牌为空并算作加载中;读到后按引用解析', () async {
    final repository = _SlowActiveRefRepository();
    final container = _container(repository);
    for (var i = 0; i < 5; i++) {
      await _flush();
    }

    expect(container.read(actionDecksProvider).hasValue, isTrue);
    expect(container.read(activePlayableDeckProvider), isNull);
    expect(container.read(activeHandLoadingProvider), isTrue);

    repository.activeRef.complete('official:desk');
    await _flush();

    expect(container.read(activeDeckRefProvider), 'official:desk');
    expect(container.read(activeHandProvider).map((c) => c.id), ['b']);
    expect(container.read(activeHandLoadingProvider), isFalse);
  });

  test('引用读失败 → 按「没选过」解析成默认官方牌组', () async {
    final repository = _SlowActiveRefRepository();
    final container = _container(repository);
    repository.activeRef.completeError(StateError('offline'));
    for (var i = 0; i < 5; i++) {
      await _flush();
    }

    expect(container.read(activeDeckRefProvider), 'official:move');
    expect(container.read(activeHandLoadingProvider), isFalse);
  });
}
