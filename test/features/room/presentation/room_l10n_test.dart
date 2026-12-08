// room 目录抽文案(change add-i18n,T6):英文、日文下房间相关的界面不能剩下中文。
// 房间名、昵称是用户写的内容,这里一律用拉丁字母,方便断言。
import 'package:cofit/core/l10n/l10n.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/invite/usecase/resolve_invite_usecase.dart';
import 'package:cofit/features/room/presentation/widget/public_room_tile.dart';
import 'package:cofit/features/room/presentation/widget/room_actions_sheet.dart';
import 'package:cofit/features/room/presentation/widget/room_connection_banner.dart';
import 'package:cofit/features/room/presentation/widget/room_created_sheet.dart';
import 'package:cofit/features/room/presentation/widget/room_top_bar.dart';
import 'package:cofit/features/room/provider/room_connection_status_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 汉字(简繁日共用)。日文界面允许假名,但房间相关的词都应该是日文写法,
/// 所以日文下只检查「简体中文原文」不再出现。
final _han = RegExp(r'[㐀-鿿]');

Widget _app(Locale locale, Widget child) {
  return MaterialApp(
    theme: CoFitTheme.dark,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocale.supported,
    locale: locale,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

Widget _screens() {
  return Column(
    children: [
      const RoomTopBar(
        roomName: 'Morning crew',
        memberCount: 3,
        activeCount: 1,
        roomIndex: 1,
        roomTotal: 2,
      ),
      const RoomConnectionBanner(status: RoomConnectionStatus.offline),
      PublicRoomTile(
        name: 'Morning crew',
        description: 'Stretch',
        memberCount: 1,
        joined: false,
        onTap: () {},
      ),
      const RoomActionsSheet(
        roomName: 'Morning crew',
        isOwner: true,
        isPushMuted: false,
      ),
      const RoomActionsSheet(
        roomName: 'Morning crew',
        isOwner: false,
        isPushMuted: true,
      ),
      RoomCreatedSheet(
        roomName: 'Morning crew',
        link: Uri.parse('cofit://room/abc?h=x'),
        onShare: (_) async {},
      ),
    ],
  );
}

Set<String> _texts(WidgetTester tester) {
  return {
    for (final widget in tester.widgetList<Text>(find.byType(Text)))
      widget.data ?? widget.textSpan?.toPlainText() ?? '',
    for (final widget in tester.widgetList<RichText>(find.byType(RichText)))
      widget.text.toPlainText(),
  };
}

void main() {
  testWidgets('英文下房间界面没有汉字', (tester) async {
    await tester.pumpWidget(_app(const Locale('en'), _screens()));
    await tester.pump();
    final texts = _texts(tester);
    expect(texts.where(_han.hasMatch), isEmpty);
    expect(texts, contains('3 members · 1 working out'));
    expect(texts, contains('1 member'));
    expect(texts, contains('Disband room'));
    expect(texts, contains('Leave room'));
    expect(texts, contains('“Morning crew” is ready'));
  });

  testWidgets('日文下房间界面是日文', (tester) async {
    await tester.pumpWidget(_app(const Locale('ja'), _screens()));
    await tester.pump();
    final texts = _texts(tester);
    for (final zh in ['房间', '成员', '邀请好友', '解散房间', '退出房间', '已就绪']) {
      expect(texts.where((t) => t.contains(zh)), isEmpty, reason: zh);
    }
    expect(texts, contains('ルームを解散'));
    expect(texts, contains('メンバー 3人 · 運動中 1人'));
  });

  test('邀请失效的原因是枚举,不带写死的句子', () {
    const error = InviteInvalidException(InviteInvalidReason.linkMismatch);
    expect(error.reason, InviteInvalidReason.linkMismatch);
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.inviteLinkInvalid, isNot(matches(_han)));
    expect(en.inviteRoomNotFound, isNot(matches(_han)));
  });
}
