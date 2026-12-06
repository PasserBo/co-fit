import 'package:cofit/core/analytics/analytics_provider.dart';
import 'package:cofit/core/analytics/analytics_tracker.dart';
import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/action/data/in_memory_action_deck_repository.dart';
import 'package:cofit/features/action/data/shared_preferences_recent_decks_repository.dart';
import 'package:cofit/features/action/domain/entity/action_deck.dart';
import 'package:cofit/features/action/domain/entity/action_source.dart';
import 'package:cofit/features/action/domain/entity/action_template_card.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/domain/entity/card_scene_tag.dart';
import 'package:cofit/features/action/domain/entity/official_deck.dart';
import 'package:cofit/features/action/domain/official_deck_repository.dart';
import 'package:cofit/features/action/presentation/action_template_usecase_provider.dart';
import 'package:cofit/features/action/presentation/view/all_decks_sheet_view.dart';
import 'package:cofit/features/action/presentation/view/card_detail_sheet_view.dart';
import 'package:cofit/features/action/presentation/view/card_library_page.dart';
import 'package:cofit/features/action/presentation/view/deck_builder_page_view.dart';
import 'package:cofit/features/action/presentation/view/deck_detail_page_view.dart';
import 'package:cofit/features/action/presentation/view/new_deck_sheet_view.dart';
import 'package:cofit/features/action/presentation/widget/deck_switcher.dart';
import 'package:cofit/features/action/provider/action_deck_repository_provider.dart';
import 'package:cofit/features/auth/provider/auth_state_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 牌组动线的新页面在最小验收屏(375×667)+ 系统字体 1.3 倍下不溢出、不报错
/// (ui-implementation 第 5 步)。英文、日文文案普遍比中文长,三种语言各跑一遍。
/// 拉丁字母用 App 自带的 Space Grotesk 量宽度(测试默认字体每个字母都是
/// 一个全角方块,英文会被算得比真实宽很多);中文仍是全角方块,和真实接近。

const _small = Size(375, 667);
const _large = Size(430, 932);
const _textScale = 1.3;

ActionTemplateCard _card(String id, ActionType type, ActionSource source) =>
    ActionTemplateCard(
      id: id,
      name: '卡片名字有点长的动作 $id',
      type: type,
      rawType: type.name,
      source: source,
      ablyActionId: id,
      defaultDurationSec: 45,
      tags: const [CardSceneTag.quiet, CardSceneTag.desk],
    );

final _cards = [
  for (final (i, type) in ActionType.values.indexed)
    _card('o$i', type, ActionSource.official),
  _card('m0', ActionType.core, ActionSource.custom),
];

const _official = [
  OfficialDeck(
    id: 'anytime',
    name: '随手动一动(名字很长的官方牌组)',
    cardIds: ['o0', 'o1', 'o2', 'o3'],
    seed: true,
  ),
  OfficialDeck(id: 'desk', name: '工位 3 分钟', cardIds: ['o1'], seed: true),
];

class _FakeOfficialDecks implements OfficialDeckRepository {
  @override
  Future<List<OfficialDeck>> getOfficialDecks() async => _official;
}

Future<InMemoryActionDeckRepository> _repository() async {
  final repository = InMemoryActionDeckRepository();
  await repository.createDeck(
    const ActionDeck(
      id: 'd1',
      name: '我的牌组名字也写得非常长',
      cardIds: ['o0', 'o1', 'o2', 'o3', 'm0', 'o0'],
      officialDeckId: 'anytime',
      nameEdited: true,
    ),
  );
  await repository.setActiveDeckId('d1');
  return repository;
}

Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  required Locale locale,
  required InMemoryActionDeckRepository repository,
  required Widget home,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        analyticsTrackerProvider.overrideWithValue(
          const NoopAnalyticsTracker(),
        ),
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
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(_textScale)),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
}

/// 卡片详情里的小人一直在动,pumpAndSettle 停不下来;固定推进一段时间。
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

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

Future<void> _loadAppFont() async {
  final loader = FontLoader('SpaceGrotesk');
  for (final weight in ['Regular', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/SpaceGrotesk-$weight.ttf'));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadAppFont);

  for (final locale in const [Locale('zh'), Locale('en'), Locale('ja')]) {
    for (final size in const [_small, _large]) {
      final label =
          '${locale.languageCode} ${size.width.toInt()}×${size.height.toInt()}';

      testWidgets('$label 我的牌组详情', (tester) async {
        await _pump(
          tester,
          size: size,
          locale: locale,
          repository: await _repository(),
          home: const DeckDetailPageView(deckRef: 'd1'),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('deck_detail_primary')), findsOne);
      });

      testWidgets('$label 官方牌组详情(有基于它的我的牌组)', (tester) async {
        await _pump(
          tester,
          size: size,
          locale: locale,
          repository: await _repository(),
          home: const DeckDetailPageView(deckRef: 'official:anytime'),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('deck_detail_copy_d1')), findsOne);
      });

      testWidgets('$label 组牌页', (tester) async {
        await _pump(
          tester,
          size: size,
          locale: locale,
          repository: await _repository(),
          home: const DeckBuilderPageView(deckId: 'd1'),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('deck_builder_stats')), findsOne);
      });

      testWidgets('$label 牌库牌组段', (tester) async {
        await _pump(
          tester,
          size: size,
          locale: locale,
          repository: await _repository(),
          home: const CardLibraryPage(),
        );
        await tester.pumpAndSettle();
        // 先看卡牌段(带来源筛选),再切到牌组段。
        expect(find.byKey(const ValueKey('library_source_mine')), findsOne);
        await tester.tap(
          find
              .text(
                const {
                  'zh': '牌组',
                  'en': 'Decks',
                  'ja': 'デッキ',
                }[locale.languageCode]!,
              )
              .first,
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('deck_row_d1')), findsOne);
      });

      testWidgets('$label 新建牌组(两页)', (tester) async {
        await _pump(
          tester,
          size: size,
          locale: locale,
          repository: await _repository(),
          home: _launcher(NewDeckSheetView.show),
        );
        await tester.tap(find.text('go'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('new_deck_copy_hand')), findsOne);
        await tester.tap(find.byKey(const ValueKey('new_deck_official')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('new_deck_official_anytime')),
          findsOne,
        );
      });

      testWidgets('$label 卡片详情(从手牌打开)', (tester) async {
        await _pump(
          tester,
          size: size,
          locale: locale,
          repository: await _repository(),
          home: _launcher(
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
          findsOne,
        );
      });

      testWidgets('$label 全部牌组', (tester) async {
        await _pump(
          tester,
          size: size,
          locale: locale,
          repository: await _repository(),
          home: _launcher(AllDecksSheetView.show),
        );
        await tester.tap(find.text('go'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('deck_row_d1')), findsOne);
      });

      testWidgets('$label 房间换牌组弹层(官方手牌)', (tester) async {
        await _pump(
          tester,
          size: size,
          locale: locale,
          repository: await _repository(),
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomLeft,
              child: DeckPopover(
                current: const DeckSwitcherEntry(
                  ref: 'official:anytime',
                  name: '随手动一动(名字很长的官方牌组)',
                  cardCount: 4,
                  isOfficial: true,
                ),
                recent: const [
                  DeckSwitcherEntry(
                    ref: 'd1',
                    name: '我的牌组名字也写得非常长',
                    cardCount: 6,
                  ),
                  DeckSwitcherEntry(
                    ref: 'official:desk',
                    name: '工位 3 分钟',
                    cardCount: 1,
                  ),
                ],
                onSelect: (_) {},
                onEditCurrent: () {},
                onDetailCurrent: () {},
                onSeeAll: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('deck_popover_edit')), findsOne);
      });
    }
  }
}
