import '../../room/domain/entity/room_info_entity.dart';
import '../domain/invite_link_format.dart';
import '../domain/invite_link_hosts.dart';

/// 分享用的邀请链接。[host] 已经过 [InviteLinkHosts.shareHost] 的防呆。
class BuildInviteLinkUsecase {
  BuildInviteLinkUsecase({this.host = InviteLinkHosts.defaultShareHost});

  final String host;

  Uri execute({required RoomInfoEntity room}) {
    return link(roomId: room.roomId, hash: room.shareLinkHash);
  }

  /// 还没有房间实体时(刚建好房)直接用 id 与校验串。
  Uri link({required String roomId, required String hash}) {
    return InviteLinkFormat.build(roomId: roomId, hash: hash, host: host);
  }
}
