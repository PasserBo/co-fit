/**
 * 实时连接短期凭证的真服务冒烟(change move-realtime-auth-to-server T5)。
 *
 * 用服务端 key 走一遍签发代码(lib/,先 `npm run build`),再拿签出来的凭证去实时服务试:
 *   1. 房间频道能发消息          → 应成功
 *   2. 进 presence 后读在线名单    → 应成功,且自己的 clientId 是 cofit-<uid>
 *   3. 读房间频道历史消息          → 应被拒(40160)
 *   4. 往非 room: 频道发消息        → 应被拒(40160)
 *   5. 有效期                      → 约 1 小时
 *
 * 只打印检查结果,不打印 key 与凭证。运行(在 functions/ 下):
 *   ABLY_SERVER_KEY="$(NODENV_VERSION=20.12.0 firebase functions:secrets:access ABLY_SERVER_KEY --project cofit-lmdyd 2>/dev/null)" \
 *     node --use-system-ca scripts/smoke_realtime_token.js
 * `--use-system-ca`:本机网络有 HTTPS 中间证书时 Node 默认不信任,会报 self-signed certificate。
 */
const Ably = require('ably');
const { ablyTokenRequester, handleIssueRealtimeToken } = require('../lib/realtime_token/handler.js');

const KEY_SHAPE = /^[^\s.:]+\.[^\s.:]+:\S+$/;

function readKey() {
  const lines = (process.env.ABLY_SERVER_KEY || '')
    .split(/\r?\n/)
    .map((l) => l.trim())
    .filter((l) => l.length > 0);
  const key = lines[lines.length - 1] || '';
  if (!KEY_SHAPE.test(key)) {
    console.error('ABLY_SERVER_KEY 为空或格式不对(应为 appId.keyId:secret)。不打印内容。');
    process.exit(2);
  }
  return key;
}

const results = [];
function record(name, ok, detail) {
  results.push({ name, ok });
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? `  (${detail})` : ''}`);
}

async function expectRejected(name, fn) {
  try {
    await fn();
    record(name, false, '没有被拒');
  } catch (e) {
    record(name, e && e.code === 40160, `code ${e && e.code}`);
  }
}

async function main() {
  const key = readKey();
  const uid = `smoke-${Date.now()}`;
  const expectedClientId = `cofit-${uid}`;
  const room = `room:${uid}:events`;

  let issued;
  try {
    issued = await handleIssueRealtimeToken({ auth: { uid } }, () => ablyTokenRequester(key));
  } catch (e) {
    record('签发', false, `${e && e.code}`);
    return;
  }
  record('签发', typeof issued.token === 'string' && issued.token.length > 0);
  record('身份', issued.clientId === expectedClientId, issued.clientId);
  const ttlMinutes = Math.round((issued.expiresAtMs - Date.now()) / 60000);
  record('有效期约 60 分钟', ttlMinutes >= 55 && ttlMinutes <= 61, `${ttlMinutes} 分钟`);

  const rest = new Ably.Rest({ token: issued.token });
  try {
    await rest.channels.get(room).publish('smoke', { ok: true });
    record('房间频道发消息', true);
  } catch (e) {
    record('房间频道发消息', false, `code ${e && e.code}`);
  }
  await expectRejected('读历史被拒', () => rest.channels.get(room).history());
  await expectRejected('非 room: 频道被拒', () => rest.channels.get(`smoke:${uid}`).publish('smoke', { ok: true }));

  const realtime = new Ably.Realtime({ token: issued.token, clientId: expectedClientId });
  try {
    const channel = realtime.channels.get(room);
    await channel.presence.enter({ userId: uid });
    const members = await channel.presence.get();
    const self = members.find((m) => m.clientId === expectedClientId);
    record('进 presence 并读到自己', Boolean(self), `${members.length} 人`);
    await channel.presence.leave();
  } catch (e) {
    record('进 presence 并读到自己', false, `code ${e && e.code}`);
  } finally {
    realtime.close();
  }
}

main()
  .catch((e) => record('冒烟脚本异常', false, `${e && e.code}`))
  .finally(() => {
    const failed = results.filter((r) => !r.ok).length;
    console.log(failed === 0 ? `\n全部通过(${results.length} 项)` : `\n${failed} 项失败`);
    process.exit(failed === 0 ? 0 : 1);
  });
