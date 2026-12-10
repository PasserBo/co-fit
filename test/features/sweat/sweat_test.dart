import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/inbox/domain/entity/inbox_item.dart';
import 'package:cofit/features/inbox/presentation/inbox_texts.dart';
import 'package:cofit/features/room/presentation/widget/friend_actions_sheet.dart';
import 'package:cofit/features/sweat/data/firebase_sweat_repository.dart';
import 'package:cofit/features/sweat/domain/gift.dart';
import 'package:cofit/features/sweat/domain/sweat_wallet.dart';
import 'package:cofit/features/sweat/presentation/gift_texts.dart';
import 'package:cofit/features/sweat/presentation/widget/sweat_sheet.dart';
import 'package:cofit/features/sweat/provider/sweat_providers.dart';
import 'package:cofit/features/workout_stats/domain/entity/workout_summary.dart';
import 'package:cofit/features/workout_stats/provider/workout_stats_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _gifts = <FriendCheerOption>[
  (key: 'water', glyph: '🥤', label: '一杯喝的'),
  (key: 'towel', glyph: '🧣', label: '毛巾'),
];

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(375, 667);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: CoFitTheme.dark,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(375, 667),
          textScaler: TextScaler.linear(1.3),
        ),
        child: Scaffold(body: child),
      ),
    ),
  );
}

/// 等两个流都把第一帧交出来。
Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  group('汗滴余额', () {
    test('做卡挣的 + 房间奖励 − 花掉的,不小于 0', () {
      expect(
        sweatBalanceOf(
          earned: 100,
          wallet: const SweatWallet(bonus: 30, spent: 60),
        ),
        70,
      );
      expect(
        sweatBalanceOf(earned: 10, wallet: const SweatWallet(spent: 60)),
        0,
      );
    });

    test('钱包:没有文档是空的;坏字段按 0', () {
      expect(SweatWallet.fromMap(null), SweatWallet.empty);
      expect(
        SweatWallet.fromMap({'bonus': 30, 'spent': 'x'}),
        const SweatWallet(bonus: 30),
      );
    });

    test('汇总里读出做卡挣的汗滴', () {
      expect(WorkoutSummary.fromMap({'sweatEarned': 45})!.sweatEarned, 45);
      expect(WorkoutSummary.fromMap({})!.sweatEarned, 0);
    });

    test('汇总或钱包还没读到:余额是 null;读到了才有数', () async {
      final container = ProviderContainer(
        overrides: [
          workoutSummaryProvider.overrideWith(
            (ref) => Stream.value(const WorkoutSummary(sweatEarned: 50)),
          ),
          sweatWalletProvider.overrideWith(
            (ref) => Stream.value(const SweatWallet(bonus: 10, spent: 30)),
          ),
        ],
      );
      addTearDown(container.dispose);
      final seen = <int?>[];
      container.listen(
        sweatBalanceProvider,
        (_, next) => seen.add(next),
        fireImmediately: true,
      );
      expect(seen, [null]);
      await _settle();
      expect(seen.last, 30);
    });

    test('一张卡都没做过(没有汇总):余额是 0', () async {
      final container = ProviderContainer(
        overrides: [
          workoutSummaryProvider.overrideWith((ref) => Stream.value(null)),
          sweatWalletProvider.overrideWith(
            (ref) => Stream.value(SweatWallet.empty),
          ),
        ],
      );
      addTearDown(container.dispose);
      final seen = <int?>[];
      container.listen(
        sweatBalanceProvider,
        (_, next) => seen.add(next),
        fireImmediately: true,
      );
      await _settle();
      expect(seen.last, 0);
    });
  });

  group('小礼物的配置', () {
    test('空、坏数据用默认值', () {
      expect(GiftConfig.parse(''), GiftConfig.defaults);
      expect(GiftConfig.parse('{oops'), GiftConfig.defaults);
      expect(GiftConfig.parse('[1]'), GiftConfig.defaults);
    });

    test('只留这个版本画得出来的礼物;一件都不认识就用默认的', () {
      final config = GiftConfig.parse(
        '{"price":50,"gifts":["flower","robot","water"]}',
      );
      expect(config.price, 50);
      expect(config.gifts, ['flower', 'water']);
      expect(
        GiftConfig.parse('{"price":-1,"gifts":["robot"]}'),
        GiftConfig.defaults,
      );
    });
  });

  group('送小礼物的结果', () {
    test('服务端的错误码 → 没成功的原因', () {
      expect(
        FirebaseSweatRepository.failureOfCode('already-exists'),
        GiftFailure.alreadySent,
      );
      expect(
        FirebaseSweatRepository.failureOfCode('resource-exhausted'),
        GiftFailure.notEnough,
      );
      expect(
        FirebaseSweatRepository.failureOfCode('failed-precondition'),
        GiftFailure.notAllowed,
      );
      expect(
        FirebaseSweatRepository.failureOfCode('unavailable'),
        GiftFailure.unavailable,
      );
    });

    test('返回里读出余额;读不出来算没成功', () {
      expect(FirebaseSweatRepository.balanceFromResponse({'balance': 20}), 20);
      expect(
        () => FirebaseSweatRepository.balanceFromResponse(const {}),
        throwsA(isA<GiftException>()),
      );
    });
  });

  group('朋友面板里的小礼物', () {
    Future<FriendAction?> open(
      WidgetTester tester, {
      required int? balance,
      List<FriendCheerOption> emojis = const [],
    }) async {
      FriendAction? result;
      await _pump(
        tester,
        Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () async {
                result = await FriendActionsSheet.show(
                  context,
                  name: '小林',
                  cardName: '',
                  emojis: emojis,
                  gifts: _gifts,
                  giftPrice: 30,
                  sweatBalance: balance,
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      if (find
          .byKey(const ValueKey('friend_sheet_gift_water'))
          .evaluate()
          .isNotEmpty) {
        await tester.tap(find.byKey(const ValueKey('friend_sheet_gift_water')));
        await tester.pumpAndSettle();
      }
      return result;
    }

    testWidgets('朋友没在做卡:没有加油那一排,只有小礼物;小屏大字不溢出', (tester) async {
      final result = await open(tester, balance: 45);
      expect(tester.takeException(), isNull);
      expect(result, isA<FriendGiftAction>());
      expect((result! as FriendGiftAction).giftKey, 'water');
    });

    testWidgets('汗滴不够:写明不够,点了没反应', (tester) async {
      final result = await open(tester, balance: 10);
      expect(find.text('汗滴还不够'), findsOneWidget);
      expect(result, isNull);
    });

    testWidgets('余额还没读到:不能送', (tester) async {
      final result = await open(tester, balance: null);
      expect(
        find.byKey(const ValueKey('friend_sheet_gift_balance')),
        findsNothing,
      );
      expect(result, isNull);
    });
  });

  testWidgets('「你不在时」里的小礼物一句话;汗滴面板写着余额', (tester) async {
    late AppLocalizations l10n;
    await _pump(
      tester,
      Builder(
        builder: (context) {
          l10n = context.l10n;
          return const SweatSheet(balance: 120);
        },
      ),
    );
    expect(find.byKey(const ValueKey('sweat_sheet_balance')), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final item = InboxItem.fromMap('gift_mei_2026-12-11', {
      'type': 'gift',
      'fromUid': 'mei',
      'roomId': 'r1',
      'giftKey': 'flower',
    })!;
    expect(item.type, InboxItemTypes.gift);
    expect(inboxLineText(l10n, item, '小美'), '小美 给你留了 ${giftGlyph('flower')}');
    expect(giftFailureText(l10n, GiftFailure.alreadySent), '今天已经给 TA 送过了');
  });
}
