import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../block/provider/block_providers.dart';
import '../domain/entity/user_activity_status_entity.dart';
import '../domain/room_company.dart';
import '../presentation/room_browser_provider.dart';

/// 读「此刻房间里有没有别人」(埋点用,见 [roomCompanyOf])。
typedef RoomCompanyReader =
    RoomCompany Function({required String selfUserId, required DateTime now});

/// 用当前各房间的在线名单 + 事件流会话算分档。运动状态和房间页同一取法:
/// 事件流里有这个人的会话就用会话(按 [now] 判断有没有到点),否则用在线名单自带的。
final roomCompanyReaderProvider = Provider<RoomCompanyReader>((ref) {
  return ({required selfUserId, required now}) {
    final browser = ref.read(roomBrowserProvider);
    return roomCompanyOf(
      rooms: [
        for (final roomId in browser.joinedRoomIds)
          [
            for (final member in browser.presenceByRoom[roomId] ?? const [])
              (
                userId: member.userId,
                exercising:
                    (browser.activityByRoom[roomId]?.activityStatusOf(
                              member.userId,
                              now,
                            ) ??
                            member.activityStatus)
                        .activityState !=
                    UserActivityState.idle,
              ),
          ],
      ],
      selfUserId: selfUserId,
      blockedIds: ref.read(blockedUserIdsProvider),
    );
  };
});
