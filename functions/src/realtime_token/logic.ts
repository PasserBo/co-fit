/**
 * 实时连接短期凭证的参数(change move-realtime-auth-to-server)。
 * 设计:docs/spec/changes/move-realtime-auth-to-server/design.md §2
 *
 * 纯函数,不碰网络:身份只由登录的 uid 决定,权限与有效期固定。
 */

/** App 侧同一规则:`AblyService` 填的 clientId 必须与这里一致,否则连上后被判「凭证不兼容」。 */
export const CLIENT_ID_PREFIX = 'cofit-';

/** 1 小时。不要超过 1 小时:key 若以后打开 Revocable tokens,更长的凭证会被拒。 */
export const TOKEN_TTL_MS = 60 * 60 * 1000;

/** 与 T2 收紧后的 key 相同:只在房间频道上收发消息与上下线。 */
export const TOKEN_CAPABILITY: Readonly<Record<string, readonly string[]>> = {
  'room:*': ['publish', 'subscribe', 'presence'],
};

export interface RealtimeTokenParams {
  clientId: string;
  /** JSON 字符串,原样交给实时服务。 */
  capability: string;
  ttl: number;
}

export function clientIdForUser(uid: string): string {
  return CLIENT_ID_PREFIX + uid;
}

export function tokenParamsForUser(uid: string): RealtimeTokenParams {
  if (uid.length === 0 || uid.includes('*')) {
    throw new Error('realtime_token: invalid uid');
  }
  return {
    clientId: clientIdForUser(uid),
    capability: JSON.stringify(TOKEN_CAPABILITY),
    ttl: TOKEN_TTL_MS,
  };
}
