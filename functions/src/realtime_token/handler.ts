/**
 * 签发实时连接短期凭证:callable `issueRealtimeToken`。
 * 设计:docs/spec/changes/move-realtime-auth-to-server/design.md §2
 *
 * - 只有登录用户能调;App 传来的参数一律不看。
 * - 服务端用只给服务端的 key 向实时服务换好凭证,只把凭证字符串交给 App
 *   (App 用的 ably_flutter 在 iOS 上解错凭证对象的到期时间,见 design §2.3)。
 * - 日志不写凭证、不写 key。
 */
import { logger } from 'firebase-functions';
import { HttpsError } from 'firebase-functions/v2/https';

import { RealtimeTokenParams, tokenParamsForUser } from './logic';

export interface RealtimeTokenResult {
  token: string;
  expiresAtMs: number;
  clientId: string;
}

/** 实时服务签回来的凭证里我们用到的部分。 */
export interface IssuedToken {
  token: string;
  expires: number;
  clientId?: string;
}

/** 向实时服务换凭证。单测注入假的;线上用 [ablyTokenRequester]。 */
export type TokenRequester = (params: RealtimeTokenParams) => Promise<IssuedToken>;

/** callable 请求里用到的部分。`data` 只为说明「收到也不看」。 */
export interface IssueRequest {
  auth?: { uid: string } | null;
  data?: unknown;
}

export async function handleIssueRealtimeToken(
  request: IssueRequest,
  requestToken: () => TokenRequester,
): Promise<RealtimeTokenResult> {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new HttpsError('unauthenticated', 'Sign in to connect.');
  }
  const params = tokenParamsForUser(uid);

  let issued: IssuedToken;
  try {
    issued = await requestToken()(params);
  } catch (e) {
    // 只记错误码:实时服务的报错信息里可能带 key 名或请求内容。
    logger.warn('realtime_token: request failed', { uid, code: errorCodeOf(e) });
    throw new HttpsError('unavailable', 'Realtime token unavailable.');
  }

  if (typeof issued?.token !== 'string' || issued.token.length === 0) {
    logger.warn('realtime_token: empty token', { uid });
    throw new HttpsError('unavailable', 'Realtime token unavailable.');
  }
  if (issued.clientId !== undefined && issued.clientId !== params.clientId) {
    logger.error('realtime_token: clientId mismatch', { uid });
    throw new HttpsError('unavailable', 'Realtime token unavailable.');
  }

  return {
    token: issued.token,
    expiresAtMs: issued.expires,
    clientId: params.clientId,
  };
}

function errorCodeOf(e: unknown): number | string | undefined {
  if (e !== null && typeof e === 'object') {
    const code = (e as { code?: unknown }).code;
    if (typeof code === 'number' || typeof code === 'string') {
      return code;
    }
  }
  return undefined;
}

type AblyRest = InstanceType<typeof import('ably').Rest>;
let cachedRest: { key: string; rest: AblyRest } | null = null;

/**
 * 线上用的换凭证实现。`ably` 只在第一次签发时加载,
 * 免得同一份代码里的 partnerStartPush 冷启动也要加载它。
 */
export function ablyTokenRequester(key: string): TokenRequester {
  return async (params) => {
    if (key.length === 0) {
      throw new Error('ABLY_SERVER_KEY is empty');
    }
    if (cachedRest === null || cachedRest.key !== key) {
      const Ably = await import('ably');
      cachedRest = { key, rest: new Ably.Rest({ key }) };
    }
    const details = await cachedRest.rest.auth.requestToken({
      clientId: params.clientId,
      capability: params.capability,
      ttl: params.ttl,
    });
    return {
      token: details.token,
      expires: details.expires,
      clientId: details.clientId,
    };
  };
}
