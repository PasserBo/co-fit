import 'dart:async';

import 'package:cofit/features/invite/data/app_links_deep_link_source.dart';
import 'package:cofit/features/invite/domain/entity/invite_link_entity.dart';
import 'package:cofit/features/invite/domain/invite_link_format.dart';

/// 不碰平台通道的深链来源:测试里用 [emit] 模拟「点开了邀请链接」。
class FakeDeepLinkSource implements AppLinksDeepLinkSource {
  final _controller = StreamController<ReceivedInviteLink>.broadcast();

  void emit(
    InviteLinkEntity invite, {
    InviteLinkKind kind = InviteLinkKind.web,
  }) => _controller.add((invite: invite, kind: kind));

  @override
  Future<InviteLinkEntity?> getInitialInvite() async => null;

  @override
  Stream<ReceivedInviteLink> watchInvites() => _controller.stream;
}
