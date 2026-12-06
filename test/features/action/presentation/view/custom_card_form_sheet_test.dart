import 'package:cofit/core/theme/cofit_colors.dart';
import 'package:cofit/features/action/presentation/view/custom_card_form_sheet_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 新建卡片的表单能关掉(1.0.0 (9) 真机反馈:表单占满屏幕后没有任何退出方式)。

/// 表单里的小人一直在动,pumpAndSettle 等不到静止;按弹层动画的时长推进。
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _openSheet(WidgetTester tester, List<bool?> results) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: ThemeData(
          brightness: Brightness.dark,
        ).copyWith(extensions: [CoFitColors.dark]),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  results.add(await CustomCardFormSheetView.show(context)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await _settle(tester);
  expect(find.byType(CustomCardFormSheetView), findsOneWidget);
}

void main() {
  testWidgets('点右上的关闭 → 表单关掉,什么都不建', (tester) async {
    final results = <bool?>[];
    await _openSheet(tester, results);

    await tester.tap(find.byKey(const ValueKey('custom_card_form_close')));
    await _settle(tester);

    expect(find.byType(CustomCardFormSheetView), findsNothing);
    expect(results, [null]);
  });

  testWidgets('填了一半也能关;顶部有可以拖的把手', (tester) async {
    final results = <bool?>[];
    await _openSheet(tester, results);
    await tester.enterText(find.byType(TextField).first, '半截');
    await tester.pump();

    final sheet = tester.widget<BottomSheet>(find.byType(BottomSheet));
    expect(sheet.showDragHandle, isTrue);

    await tester.tap(find.byKey(const ValueKey('custom_card_form_close')));
    await _settle(tester);
    expect(find.byType(CustomCardFormSheetView), findsNothing);
    expect(results, [null]);
  });
}
