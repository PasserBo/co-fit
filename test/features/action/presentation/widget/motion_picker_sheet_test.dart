import 'package:cofit/core/theme/cofit_colors.dart';
import 'package:cofit/features/action/domain/entity/action_type.dart';
import 'package:cofit/features/action/presentation/widget/motion_picker_sheet.dart';
import 'package:cofit/features/avatar/presentation/widget/motion_preview_figure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<String?> _open(
  WidgetTester tester, {
  required ActionType type,
  String? selected,
  required Future<void> Function() act,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  String? result = 'not closed';
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: ThemeData(
          brightness: Brightness.dark,
        ).copyWith(extensions: [CoFitColors.dark]),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await MotionPickerSheet.show(
                  context,
                  type: type,
                  selected: selected,
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  // 小人一直在动,不能 pumpAndSettle。
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await act();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return result;
}

void main() {
  testWidgets('当前类型的动作排最前,点一个就返回它的 id', (tester) async {
    final result = await _open(
      tester,
      type: ActionType.cardio,
      act: () async {
        // 有氧组在最前:新加的运动零食动作也在里面
        expect(find.text('无跳开合'), findsOneWidget);
        expect(find.text('开合跳'), findsOneWidget);
        await tester.tap(find.text('无跳开合'));
      },
    );

    expect(result, 'step_jack');
  });

  testWidgets('「按类型默认」返回约定的空值', (tester) async {
    final result = await _open(
      tester,
      type: ActionType.strength,
      selected: 'squat',
      act: () async {
        await tester.tap(find.byType(MotionPreviewFigure).first);
      },
    );

    expect(result, MotionPickerSheet.useTypeDefault);
  });

  testWidgets('屏幕外的分组不挂载(不让几十个小人同时跑动画)', (tester) async {
    await _open(
      tester,
      type: ActionType.strength,
      act: () async {
        // 39 个动作 + 1 个默认;一屏放不下,挂载的应明显少于全部
        final mounted = find.byType(MotionPreviewFigure).evaluate().length;
        expect(mounted, greaterThan(0));
        expect(mounted, lessThan(40));
      },
    );
  });
}
