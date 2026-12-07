import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/invite/domain/entity/invite_link_entity.dart';
import 'package:cofit/features/invite/presentation/widget/invite_paste_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// 「有邀请链接吗?」(add-invite-landing T7,spec「起名后可以粘贴邀请」)。
const _link = 'https://cofit-lmdyd.web.app/r/room-123?h=abc123def456';
const _invite = InviteLinkEntity(roomId: 'room-123', hash: 'abc123def456');

void main() {
  late List<Object?> results;
  late int clipboardReads;

  setUp(() {
    results = [];
    clipboardReads = 0;
  });

  void mockClipboard(WidgetTester tester, String? text) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.getData') {
          clipboardReads++;
          return text == null ? null : <String, dynamic>{'text': text};
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
  }

  Future<void> openSheet(
    WidgetTester tester, {
    TextScaler textScaler = TextScaler.noScaling,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CoFitTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                results.add(
                  await showModalBottomSheet<InviteLinkEntity>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const InvitePasteSheet(),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  FilledButton openButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, '打开邀请'));

  testWidgets('打开时不读剪贴板;框是空的时「打开邀请」不可点', (tester) async {
    mockClipboard(tester, _link);
    await openSheet(tester);

    expect(find.text('有邀请链接吗?'), findsOneWidget);
    expect(clipboardReads, 0);
    expect(openButton(tester).onPressed, isNull);
  });

  testWidgets('粘贴整段分享文字:认出链接,关闭并带回邀请', (tester) async {
    await openSheet(tester);

    await tester.enterText(
      find.byType(TextField),
      '来 CoFit 一起运动!加入我的房间「早起组」:\n$_link',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, '打开邀请'));
    await tester.pumpAndSettle();

    expect(find.byType(InvitePasteSheet), findsNothing);
    expect(results, [_invite]);
  });

  testWidgets('认不出:提示没有找到,弹层不关;改了再试可以', (tester) async {
    await openSheet(tester);

    await tester.enterText(find.byType(TextField), '明天早上 7 点见');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, '打开邀请'));
    await tester.pumpAndSettle();

    expect(find.text('没有找到邀请链接。可以改一下再试,或者跳过。'), findsOneWidget);
    expect(find.byType(InvitePasteSheet), findsOneWidget);
    expect(results, isEmpty);

    // 一改内容提示就收起
    await tester.enterText(find.byType(TextField), _link);
    await tester.pump();
    expect(find.text('没有找到邀请链接。可以改一下再试,或者跳过。'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, '打开邀请'));
    await tester.pumpAndSettle();
    expect(results, [_invite]);
  });

  testWidgets('点「粘贴」:读剪贴板,认出邀请直接关闭', (tester) async {
    mockClipboard(tester, '加入我的房间:$_link');
    await openSheet(tester);

    await tester.tap(find.text('粘贴'));
    await tester.pumpAndSettle();

    expect(clipboardReads, 1);
    expect(results, [_invite]);
  });

  testWidgets('点「粘贴」但内容里没有邀请:留在框里并提示', (tester) async {
    mockClipboard(tester, 'hello');
    await openSheet(tester);

    await tester.tap(find.text('粘贴'));
    await tester.pumpAndSettle();

    expect(find.text('hello'), findsOneWidget);
    expect(find.text('没有找到邀请链接。可以改一下再试,或者跳过。'), findsOneWidget);
    expect(results, isEmpty);
  });

  testWidgets('点「粘贴」但剪贴板是空的:提示没有内容', (tester) async {
    mockClipboard(tester, null);
    await openSheet(tester);

    await tester.tap(find.text('粘贴'));
    await tester.pumpAndSettle();

    expect(find.text('剪贴板里没有内容'), findsOneWidget);
    expect(find.byType(InvitePasteSheet), findsOneWidget);
  });

  testWidgets('跳过:关闭,不带回邀请', (tester) async {
    await openSheet(tester);

    await tester.tap(find.text('跳过'));
    await tester.pumpAndSettle();

    expect(find.byType(InvitePasteSheet), findsNothing);
    expect(results, [null]);
  });

  testWidgets('小屏 + 大字 + 认不出的提示:不溢出', (tester) async {
    tester.view.physicalSize = const Size(375, 667) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await openSheet(tester, textScaler: const TextScaler.linear(1.3));

    await tester.enterText(
      find.byType(TextField),
      List.filled(6, '明天早上 7 点见,别忘了带水').join('\n'),
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, '打开邀请'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('跳过'), findsOneWidget);
  });
}
