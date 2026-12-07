/**
 * 实时连接短期凭证(change move-realtime-auth-to-server T5)。
 * 实时服务用假的;真服务的冒烟见 scripts/smoke_realtime_token.js。
 */
const warn = jest.fn();
const error = jest.fn();
jest.mock('firebase-functions', () => ({ logger: { warn, error } }));

import { HttpsError } from 'firebase-functions/v2/https';

import {
  IssuedToken,
  TokenRequester,
  handleIssueRealtimeToken,
} from '../src/realtime_token/handler';
import {
  RealtimeTokenParams,
  TOKEN_TTL_MS,
  clientIdForUser,
  tokenParamsForUser,
} from '../src/realtime_token/logic';

const SECRET = 'appId.keyId:SUPER-SECRET-VALUE';

function fakeRequester(result: IssuedToken | Error) {
  const calls: RealtimeTokenParams[] = [];
  const requester: TokenRequester = async (params) => {
    calls.push(params);
    if (result instanceof Error) {
      throw result;
    }
    return result;
  };
  return { calls, thunk: jest.fn(() => requester) };
}

async function expectHttpsError(promise: Promise<unknown>, code: string) {
  await expect(promise).rejects.toBeInstanceOf(HttpsError);
  await promise.catch((e: HttpsError) => expect(e.code).toBe(code));
}

beforeEach(() => {
  warn.mockClear();
  error.mockClear();
});

describe('tokenParamsForUser', () => {
  it('身份只由 uid 决定:cofit-<uid>', () => {
    expect(clientIdForUser('u1')).toBe('cofit-u1');
    expect(tokenParamsForUser('u1').clientId).toBe('cofit-u1');
  });

  it('权限只有房间频道上的收发与上下线', () => {
    const capability = JSON.parse(tokenParamsForUser('u1').capability);
    expect(capability).toEqual({ 'room:*': ['publish', 'subscribe', 'presence'] });
  });

  it('有效期 1 小时,不超过 1 小时', () => {
    expect(tokenParamsForUser('u1').ttl).toBe(TOKEN_TTL_MS);
    expect(TOKEN_TTL_MS).toBe(3_600_000);
  });

  it('空 uid、带 * 的 uid 不签', () => {
    expect(() => tokenParamsForUser('')).toThrow();
    expect(() => tokenParamsForUser('*')).toThrow();
  });
});

describe('handleIssueRealtimeToken', () => {
  const ok: IssuedToken = { token: 'tok-1', expires: 1_700_003_600_000, clientId: 'cofit-u1' };

  it('未登录被拒,也不去实时服务要', async () => {
    const fake = fakeRequester(ok);
    await expectHttpsError(handleIssueRealtimeToken({ auth: null }, fake.thunk), 'unauthenticated');
    await expectHttpsError(handleIssueRealtimeToken({}, fake.thunk), 'unauthenticated');
    expect(fake.thunk).not.toHaveBeenCalled();
  });

  it('登录用户拿到凭证字符串,身份绑定该用户', async () => {
    const fake = fakeRequester(ok);
    const result = await handleIssueRealtimeToken({ auth: { uid: 'u1' } }, fake.thunk);
    expect(result).toEqual({ token: 'tok-1', expiresAtMs: 1_700_003_600_000, clientId: 'cofit-u1' });
    expect(fake.calls).toEqual([tokenParamsForUser('u1')]);
  });

  it('App 传来的参数不看:不能借此换身份、扩权限、拉长有效期', async () => {
    const fake = fakeRequester(ok);
    await handleIssueRealtimeToken(
      {
        auth: { uid: 'u1' },
        data: { clientId: 'cofit-someone-else', capability: '{"*":["*"]}', ttl: 86_400_000 },
      },
      fake.thunk,
    );
    expect(fake.calls).toEqual([tokenParamsForUser('u1')]);
  });

  it('实时服务出错 → unavailable;日志只有错误码,没有报错原文', async () => {
    const failure = Object.assign(new Error(`invalid key ${SECRET}`), { code: 40101 });
    const fake = fakeRequester(failure);
    await expectHttpsError(handleIssueRealtimeToken({ auth: { uid: 'u1' } }, fake.thunk), 'unavailable');
    expect(warn).toHaveBeenCalledTimes(1);
    const logged = JSON.stringify(warn.mock.calls);
    expect(logged).toContain('40101');
    expect(logged).not.toContain('SUPER-SECRET-VALUE');
  });

  it('签回空凭证 → unavailable', async () => {
    const fake = fakeRequester({ token: '', expires: 0 });
    await expectHttpsError(handleIssueRealtimeToken({ auth: { uid: 'u1' } }, fake.thunk), 'unavailable');
  });

  it('签回的身份对不上 → unavailable,不把凭证交出去', async () => {
    const fake = fakeRequester({ token: 'tok-x', expires: 1, clientId: 'cofit-u2' });
    await expectHttpsError(handleIssueRealtimeToken({ auth: { uid: 'u1' } }, fake.thunk), 'unavailable');
    expect(error).toHaveBeenCalledTimes(1);
  });

  it('成功时不写日志(凭证不进日志)', async () => {
    const fake = fakeRequester(ok);
    await handleIssueRealtimeToken({ auth: { uid: 'u1' } }, fake.thunk);
    expect(warn).not.toHaveBeenCalled();
    expect(error).not.toHaveBeenCalled();
  });
});
