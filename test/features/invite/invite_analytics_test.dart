import 'dart:async';

import 'package:cofit/core/analytics/analytics_events.dart';
import 'package:cofit/core/analytics/analytics_provider.dart';
import 'package:cofit/core/theme/cofit_theme.dart';
import 'package:cofit/features/auth/provider/auth_state_provider.dart';
import 'package:cofit/features/invite/domain/entity/invite_link_entity.dart';
import 'package:cofit/features/invite/domain/invite_link_format.dart';
import 'package:cofit/features/invite/domain/invite_sharer.dart';
import 'package:cofit/features/invite/presentation/share_invite.dart';
import 'package:cofit/features/invite/provider/pending_invite_provider.dart';
import 'package:cofit/features/room/presentation/widget/room_created_sheet.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/analytics/recording_analytics_tracker.dart';
import 'fake_deep_link_source.dart';

/// 邀请两条统计(add-launch-analytics T5):`invite_shared`、`invite_link_opened`。
/// 口径见 docs/analytics/events.md「上线漏斗」。
class _FakeUser implements User {
  @override
  String get uid => 'u1';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSharer implements InviteSharer {
  _FakeSharer(this.result, {this.error});

  final bool? result;
  final Object? error;
  final shared = <String>[];

  @override
  Future<bool?> share(String text) async {
    shared.add(text);
    if (error != null) {
      throw error!;
    }
    return result;
  }
}

const _invite = InviteLinkEntity(roomId: 'r1', hash: 'abc');

void main() {
  group('invite_link_opened', () {
    late FakeDeepLinkSource source;
    late RecordingAnalyticsTracker tracker;

    ProviderContainer createContainer(Stream<User?> authState) {
      source = FakeDeepLinkSource();
      tracker = RecordingAnalyticsTracker();
      final container = ProviderContainer(
        overrides: [
          deepLinkSourceProvider.overrideWithValue(source),
          analyticsTrackerProvider.overrideWithValue(tracker),
          authStateProvider.overrideWith((ref) => authState),
        ],
      );
      addTearDown(container.dispose);
      // 订阅链接流(App 里由 AuthGate 在启动时 watch)。
      container.listen(pendingInviteProvider, (_, _) {});
      return container;
    }

    Future<void> flush() => Future<void>.delayed(Duration.zero);

    test('已登录时点开网页链接:link_kind=web, signed_in=1', () async {
      final container = createContainer(Stream.value(_FakeUser()));
      source.emit(_invite);
      await flush();

      expect(container.read(pendingInviteProvider), _invite);
      expect(tracker.paramsOf(AnalyticsEvents.inviteLinkOpened), [
        {'link_kind': 'web', 'signed_in': 1},
      ]);
    });

    test('未登录时点开旧链接:link_kind=scheme, signed_in=0', () async {
      createContainer(Stream.value(null));
      source.emit(_invite, kind: InviteLinkKind.scheme);
      await flush();

      expect(tracker.paramsOf(AnalyticsEvents.inviteLinkOpened), [
        {'link_kind': 'scheme', 'signed_in': 0},
      ]);
    });

    test('冷启动时链接比登录态先到:等登录态出来再记', () async {
      final auth = StreamController<User?>();
      addTearDown(auth.close);
      final container = createContainer(auth.stream);
      source.emit(_invite);
      await flush();

      // 邀请已经交给后面的流程,统计还在等登录态。
      expect(container.read(pendingInviteProvider), _invite);
      expect(tracker.names, isEmpty);

      auth.add(_FakeUser());
      await flush();
      expect(tracker.paramsOf(AnalyticsEvents.inviteLinkOpened), [
        {'link_kind': 'web', 'signed_in': 1},
      ]);
    });

    test('每点开一次记一次', () async {
      createContainer(Stream.value(_FakeUser()));
      source.emit(_invite);
      source.emit(_invite);
      await flush();

      expect(tracker.paramsOf(AnalyticsEvents.inviteLinkOpened), hasLength(2));
    });

    test('在 App 里粘贴的邀请不记', () async {
      final container = createContainer(Stream.value(_FakeUser()));
      container.read(pendingInviteProvider.notifier).open(_invite);
      await flush();

      expect(container.read(pendingInviteProvider), _invite);
      expect(tracker.names, isEmpty);
    });

    test('读不到登录态:不记,邀请照常', () async {
      final container = createContainer(Stream.error(StateError('no auth')));
      source.emit(_invite);
      await flush();

      expect(container.read(pendingInviteProvider), _invite);
      expect(tracker.names, isEmpty);
    });
  });

  group('InviteLinkFormat.kindOf', () {
    test('cofit:// → scheme;网页链接 → web', () {
      expect(
        InviteLinkFormat.kindOf(Uri.parse('cofit://room/r1?h=abc')),
        InviteLinkKind.scheme,
      );
      expect(
        InviteLinkFormat.kindOf(Uri.parse('COFIT://room/r1?h=abc')),
        InviteLinkKind.scheme,
      );
      expect(
        InviteLinkFormat.kindOf(
          Uri.parse('https://cofit-lmdyd.web.app/r/r1?h=abc'),
        ),
        InviteLinkKind.web,
      );
    });
  });

  group('invite_shared', () {
    late RecordingAnalyticsTracker tracker;

    setUp(() => tracker = RecordingAnalyticsTracker());

    Future<_FakeSharer> share(bool? result, {Object? error}) async {
      final sharer = _FakeSharer(result, error: error);
      await shareInviteAndLog(
        sharer: sharer,
        analytics: tracker,
        text: 'join me',
        source: AnalyticsEvents.sourceRoomMenu,
      );
      return sharer;
    }

    test('选了分享对象:completed=1,带 source', () async {
      final sharer = await share(true);

      expect(sharer.shared, ['join me']);
      expect(tracker.paramsOf(AnalyticsEvents.inviteShared), [
        {'source': 'room_menu', 'completed': 1},
      ]);
    });

    test('取消:completed=0', () async {
      await share(false);

      expect(tracker.paramsOf(AnalyticsEvents.inviteShared), [
        {'source': 'room_menu', 'completed': 0},
      ]);
    });

    test('系统不告诉结果:不记', () async {
      await share(null);

      expect(tracker.names, isEmpty);
    });

    test('分享出错:不记,也不往外抛', () async {
      await share(null, error: StateError('platform'));

      expect(tracker.names, isEmpty);
    });

    testWidgets('建房后的邀请卡:点分享把邀请文字交给调用方', (tester) async {
      final texts = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: CoFitTheme.dark,
          home: Scaffold(
            body: SingleChildScrollView(
              child: RoomCreatedSheet(
                roomName: '午休组',
                link: Uri.parse('https://cofit-lmdyd.web.app/r/r1?h=abc'),
                onShare: (text) async => texts.add(text),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.ios_share_rounded));
      await tester.pump();

      expect(texts, hasLength(1));
      expect(texts.single, contains('午休组'));
      expect(texts.single, contains('https://cofit-lmdyd.web.app/r/r1?h=abc'));
    });
  });
}
