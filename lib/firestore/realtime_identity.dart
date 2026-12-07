/// 实时连接的身份规则(change move-realtime-auth-to-server)。
///
/// 服务端签发函数 `functions/src/realtime_token/logic.ts` 用同一规则签凭证:
/// 两边算出的 clientId 必须一致,否则连上后被判「凭证不兼容」、房间不可用。
library;

const String realtimeClientIdPrefix = 'cofit-';

/// 某个账号的连接身份。
String realtimeClientIdFor(String userId) => '$realtimeClientIdPrefix$userId';

/// 连接身份对应的账号;不是本 App 的身份返回 null。
String? userIdOfRealtimeClientId(String? clientId) {
  if (clientId == null ||
      !clientId.startsWith(realtimeClientIdPrefix) ||
      clientId.length == realtimeClientIdPrefix.length) {
    return null;
  }
  return clientId.substring(realtimeClientIdPrefix.length);
}

/// 读侧核对(design.md §4):在线状态 / 房间事件里写的账号,必须和连接身份一致。
///
/// 连接身份由服务端按登录账号签发,内容是发送方自己填的。返回可信的账号;
/// 内容里没写账号时用连接身份;对不上(冒充)或身份不是本 App 的,返回 null,调用方丢掉这一条。
String? verifiedRealtimeUserId({
  required String? clientId,
  required Object? claimedUserId,
}) {
  final fromConnection = userIdOfRealtimeClientId(clientId);
  if (fromConnection == null) {
    return null;
  }
  if (claimedUserId == null) {
    return fromConnection;
  }
  return claimedUserId.toString() == fromConnection ? fromConnection : null;
}
