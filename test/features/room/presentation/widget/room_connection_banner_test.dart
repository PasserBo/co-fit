import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/core/theme/cofit_colors.dart';
import 'package:cofit/features/room/presentation/widget/room_connection_banner.dart';
import 'package:cofit/features/room/provider/room_connection_status_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, RoomConnectionStatus status) {
  return tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        brightness: Brightness.dark,
      ).copyWith(extensions: [CoFitColors.dark]),
      home: Scaffold(
        body: Center(child: RoomConnectionBanner(status: status)),
      ),
    ),
  );
}

void main() {
  testWidgets('live renders nothing', (tester) async {
    await _pump(tester, RoomConnectionStatus.live);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('each non-live status shows its label', (tester) async {
    for (final status in RoomConnectionStatus.values) {
      // 没挂多语言代理的树里显示简体中文。
      final label = RoomConnectionBanner.labelOf(
        status,
        lookupAppLocalizations(const Locale('zh')),
      );
      if (label == null) continue;
      await _pump(tester, status);
      await tester.pump();
      expect(find.text(label), findsOneWidget, reason: '$status');
    }
  });
}
