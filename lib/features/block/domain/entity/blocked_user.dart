// Firestore 文档: users/{uid}/blocks/{blockedUid}(本人私有,只增删不改)
import 'package:freezed_annotation/freezed_annotation.dart';

part 'blocked_user.freezed.dart';

/// 屏蔽名单里的一行(change add-block-user)。
/// 不存昵称:名单页按 [userId] 现读对方的资料;对方注销后这里只剩一个
/// 不再对应任何账号的标识。
@freezed
abstract class BlockedUser with _$BlockedUser {
  const factory BlockedUser({
    /// 被屏蔽者的账号标识,也是文档 id。
    required String userId,

    /// 屏蔽的时间;本地刚写入、服务端时间还没回来时为 null。
    DateTime? createdAt,

    /// 在哪个房间里屏蔽的(给开发者看记录用);没有房间上下文时为 null。
    String? roomId,
  }) = _BlockedUser;
}
