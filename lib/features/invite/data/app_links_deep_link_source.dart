import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';

import '../domain/entity/invite_link_entity.dart';
import '../domain/invite_link_format.dart';

/// 深链数据源:包装 app_links,输出解析后的邀请链接。
/// 非邀请格式的链接被静默丢弃。
class AppLinksDeepLinkSource {
  AppLinksDeepLinkSource({AppLinks? appLinks})
    : _appLinks = appLinks ?? AppLinks();

  final AppLinks _appLinks;

  /// 冷启动链接(app 由链接拉起时);无则 null。
  Future<InviteLinkEntity?> getInitialInvite() async {
    final uri = await _appLinks.getInitialLink();
    if (uri == null) {
      return null;
    }
    return InviteLinkFormat.tryParse(uri);
  }

  /// 链接流:app 运行中点开的链接,以及冷启动时拉起 app 的那一条(app_links 6 会发一次)。
  /// 网页邀请链接(关联域名)和旧的 `cofit://` 链接都从这里来。
  Stream<ReceivedInviteLink> watchInvites() {
    return _appLinks.uriLinkStream
        .map((uri) {
          final invite = InviteLinkFormat.tryParse(uri);
          if (kDebugMode) {
            // 只在 debug 构建打印(不带校验串),方便在模拟器上确认链接进来了。
            debugPrint(
              '[invite] link ${uri.scheme}://${uri.host}${uri.path} → '
              '${invite == null ? 'ignored' : 'room ${invite.roomId}'}',
            );
          }
          if (invite == null) {
            return null;
          }
          return (invite: invite, kind: InviteLinkFormat.kindOf(uri));
        })
        .where((received) => received != null)
        .cast<ReceivedInviteLink>();
  }
}
