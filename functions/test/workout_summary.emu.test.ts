/**
 * 个人运动汇总 handler 集成测试:真实 Firestore 模拟器 + 假 Remote Config。
 * 运行:npm run test:emu。
 */
jest.mock('firebase-admin/remote-config', () => ({
  getRemoteConfig: () => ({
    getServerTemplate: async () => {
      throw new Error('no remote config in tests');
    },
  }),
}));

import { getApps, initializeApp } from 'firebase-admin/app';
import { Timestamp, getFirestore } from 'firebase-admin/firestore';

import { handleSessionCreated } from '../src/workout_summary/handler';
import { DEFAULT_CONFIG, RECENT_SESSION_IDS, SCHEMA_VERSION } from '../src/workout_summary/logic';

if (getApps().length === 0) {
  initializeApp({ projectId: 'demo-cofit' });
}
const db = getFirestore();

async function clear() {
  await fetch(
    `http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/demo-cofit/databases/(default)/documents`,
    { method: 'DELETE' },
  );
}

let seq = 0;

/**
 * 写一条运动记录(像客户端那样),返回它的 id 与数据。
 * [extra] 里值为 undefined 的键会被去掉(例:`{utcOffsetMinutes: undefined}` = 旧记录,没带时差)。
 */
async function writeSession(
  uid: string,
  completedAt: string,
  extra: Record<string, unknown> = {},
): Promise<{ sessionId: string; data: Record<string, unknown> }> {
  seq++;
  const sessionId = `s${seq}`;
  const at = Timestamp.fromDate(new Date(completedAt));
  const data: Record<string, unknown> = {
    sessionId,
    roomId: 'r1',
    userId: uid,
    templateId: 'squat',
    templateName: '深蹲',
    actionKey: 'strength',
    durationSec: 60,
    startedAt: at,
    completedAt: at,
    status: 'completed',
    utcOffsetMinutes: 0,
    ...extra,
  };
  for (const key of Object.keys(data)) {
    if (data[key] === undefined) delete data[key];
  }
  await db.doc(`users/${uid}/sessions/${sessionId}`).set(data);
  return { sessionId, data };
}

/** 写一条记录并触发处理。 */
async function complete(uid: string, completedAt: string, extra: Record<string, unknown> = {}) {
  const { sessionId, data } = await writeSession(uid, completedAt, extra);
  return handleSessionCreated({ userId: uid, sessionId, data });
}

const summaryOf = async (uid: string) => (await db.doc(`users/${uid}/stats/summary`).get()).data();
const monthOf = async (uid: string, month: string) =>
  (await db.doc(`users/${uid}/stats/month_${month}`).get()).data();
const cardOf = async (uid: string, card: string) => (await db.doc(`users/${uid}/card_stats/${card}`).get()).data();

beforeEach(async () => {
  await clear();
  await db.doc('users/lin').set({ uid: 'lin', nickname: '小林' });
});

describe('第一条记录', () => {
  it('建出汇总、月份、这张卡的次数', async () => {
    expect(await complete('lin', '2026-12-07T12:00:00Z')).toBe('rebuilt');
    expect(await summaryOf('lin')).toMatchObject({
      schemaVersion: SCHEMA_VERSION,
      weekStartsOn: 1,
      totalCards: 1,
      countedCards: 1,
      growthPoints: 1,
      activeDays: 1,
      lastActiveDate: '2026-12-07',
      typeCounts: { strength: 1 },
      weekDays: { '2026-12-07': 1 },
      period: { start: '2026-12-07', end: '2026-12-13', days: 1, target: 3, qualified: false },
    });
    expect((await summaryOf('lin'))!.updatedAt).toBeInstanceOf(Timestamp);
    expect(await monthOf('lin', '2026-12')).toMatchObject({ month: '2026-12', days: { '7': 1 } });
    expect(await cardOf('lin', 'squat')).toMatchObject({ templateId: 'squat', total: 1, counted: 1, together: 0 });
  });

  it('更新前的旧记录一并回填(没带时差的用新记录的时差)', async () => {
    // 三周前每周三天,都没带时差;东京用户(+540)
    const old = [
      '2026-11-16T01:00:00Z',
      '2026-11-17T01:00:00Z',
      '2026-11-18T01:00:00Z',
      '2026-11-23T01:00:00Z',
      '2026-11-24T01:00:00Z',
      '2026-11-25T01:00:00Z',
      // UTC 11/29 16:00 = 东京 11/30(周一)1:00:按东京时间算在 11/30 那一周
      '2026-11-29T16:00:00Z',
      '2026-12-01T01:00:00Z',
      '2026-12-02T01:00:00Z',
    ];
    for (const at of old) {
      await writeSession('lin', at, { utcOffsetMinutes: undefined });
    }
    expect(await complete('lin', '2026-12-07T01:00:00Z', { utcOffsetMinutes: 540 })).toBe('rebuilt');
    const summary = await summaryOf('lin');
    expect(summary).toMatchObject({
      totalCards: 10,
      activeDays: 10,
      firstActiveDate: '2026-11-16',
      lastActiveDate: '2026-12-07',
      weekDays: { '2026-11-16': 3, '2026-11-23': 3, '2026-11-30': 3, '2026-12-07': 1 },
      streak: { current: 3, longest: 3, latestQualifiedWeek: '2026-11-30', aliveThrough: '2026-12-13' },
    });
    expect(await monthOf('lin', '2026-11')).toMatchObject({
      days: { '16': 1, '17': 1, '18': 1, '23': 1, '24': 1, '25': 1, '30': 1 },
    });
    expect(await cardOf('lin', 'squat')).toMatchObject({ total: 10 });
  });

  it('没带时差也没有别的线索时用最近登记的设备的时差', async () => {
    await db.doc('users/lin/devices/t-old').set({ token: 't-old', utcOffsetMinutes: -300, updatedAt: Timestamp.fromMillis(1000) });
    await db.doc('users/lin/devices/t-new').set({ token: 't-new', utcOffsetMinutes: 540, updatedAt: Timestamp.fromMillis(2000) });
    const { sessionId, data } = await writeSession('lin', '2026-12-06T16:00:00Z', { utcOffsetMinutes: undefined });
    await handleSessionCreated({ userId: 'lin', sessionId, data });
    expect((await summaryOf('lin'))!.lastActiveDate).toBe('2026-12-07');
  });
});

describe('之后的记录', () => {
  it('逐条累加,不再重建', async () => {
    await complete('lin', '2026-12-07T12:00:00Z');
    expect(await complete('lin', '2026-12-07T13:00:00Z', { othersExercising: true })).toBe('applied');
    expect(await complete('lin', '2026-12-08T12:00:00Z', { templateId: 'plank', actionKey: 'core', followedUid: 'zhou' })).toBe('applied');
    expect(await summaryOf('lin')).toMatchObject({
      totalCards: 3,
      countedCards: 3,
      togetherCards: 2,
      growthPoints: 5,
      activeDays: 2,
      typeCounts: { strength: 2, core: 1 },
      weekDays: { '2026-12-07': 2 },
    });
    expect(await monthOf('lin', '2026-12')).toMatchObject({ days: { '7': 2, '8': 1 } });
    expect(await cardOf('lin', 'squat')).toMatchObject({ total: 2, together: 1 });
    expect(await cardOf('lin', 'plank')).toMatchObject({ total: 1, together: 1 });
  });

  it('同一条记录投递两次只算一次', async () => {
    await complete('lin', '2026-12-07T12:00:00Z');
    const { sessionId, data } = await writeSession('lin', '2026-12-07T13:00:00Z');
    expect(await handleSessionCreated({ userId: 'lin', sessionId, data })).toBe('applied');
    expect(await handleSessionCreated({ userId: 'lin', sessionId, data })).toBe('duplicate');
    expect(await summaryOf('lin')).toMatchObject({ totalCards: 2 });
    expect(await monthOf('lin', '2026-12')).toMatchObject({ days: { '7': 2 } });
  });

  it('触发重建的那条记录再投递一次也只算一次', async () => {
    const { sessionId, data } = await writeSession('lin', '2026-12-07T12:00:00Z');
    expect(await handleSessionCreated({ userId: 'lin', sessionId, data })).toBe('rebuilt');
    expect(await handleSessionCreated({ userId: 'lin', sessionId, data })).toBe('duplicate');
    expect(await summaryOf('lin')).toMatchObject({ totalCards: 1 });
  });

  it('每天只有前 N 张计入奖励', async () => {
    const config = { ...DEFAULT_CONFIG, dailyRewardCap: 2 };
    for (let i = 0; i < 4; i++) {
      const { sessionId, data } = await writeSession('lin', `2026-12-07T1${i}:00:00Z`, { othersExercising: true });
      await handleSessionCreated({ userId: 'lin', sessionId, data, config });
    }
    expect(await summaryOf('lin')).toMatchObject({ totalCards: 4, countedCards: 2, togetherCards: 2, growthPoints: 4 });
    expect(await cardOf('lin', 'squat')).toMatchObject({ total: 4, counted: 2 });
  });

  it('一周动满三天:连胜 1 周', async () => {
    await complete('lin', '2026-12-07T12:00:00Z');
    await complete('lin', '2026-12-09T12:00:00Z');
    expect((await summaryOf('lin'))!.streak).toMatchObject({ current: 0 });
    await complete('lin', '2026-12-12T12:00:00Z');
    expect(await summaryOf('lin')).toMatchObject({
      streak: { current: 1, longest: 1, target: 3, latestQualifiedWeek: '2026-12-07', aliveThrough: '2026-12-20' },
      period: { days: 3, qualified: true },
    });
  });

  it('离线补传的旧记录算进它自己的那一天和那个月', async () => {
    await complete('lin', '2026-12-07T12:00:00Z');
    expect(await complete('lin', '2026-11-30T12:00:00Z')).toBe('applied');
    expect(await summaryOf('lin')).toMatchObject({
      activeDays: 2,
      firstActiveDate: '2026-11-30',
      lastActiveDate: '2026-12-07',
      weekDays: { '2026-11-30': 1, '2026-12-07': 1 },
    });
    expect(await monthOf('lin', '2026-11')).toMatchObject({ days: { '30': 1 } });
  });

  it('并发到达的几条记录一条不丢、一条不重', async () => {
    await complete('lin', '2026-12-07T08:00:00Z');
    const written = await Promise.all(
      Array.from({ length: 6 }, (_, i) => writeSession('lin', `2026-12-07T1${i}:00:00Z`)),
    );
    await Promise.all(written.map(({ sessionId, data }) => handleSessionCreated({ userId: 'lin', sessionId, data })));
    expect(await summaryOf('lin')).toMatchObject({ totalCards: 7, activeDays: 1 });
    expect(await monthOf('lin', '2026-12')).toMatchObject({ days: { '7': 7 } });
    expect(await cardOf('lin', 'squat')).toMatchObject({ total: 7 });
  });

  it('汇总还不存在时并发到达:都算进去,各算一次', async () => {
    const written = await Promise.all(
      Array.from({ length: 5 }, (_, i) => writeSession('lin', `2026-12-07T1${i}:00:00Z`)),
    );
    await Promise.all(written.map(({ sessionId, data }) => handleSessionCreated({ userId: 'lin', sessionId, data })));
    expect(await summaryOf('lin')).toMatchObject({ totalCards: 5 });
    expect(await monthOf('lin', '2026-12')).toMatchObject({ days: { '7': 5 } });
  });
});

describe('重建的时机', () => {
  it('形状版本旧:下一条记录到达时重建,成长点不变小', async () => {
    await complete('lin', '2026-12-07T12:00:00Z');
    await db.doc('users/lin/stats/summary').update({ schemaVersion: 0, growthPoints: 40, 'streak.longest': 7 });
    expect(await complete('lin', '2026-12-08T12:00:00Z')).toBe('rebuilt');
    expect(await summaryOf('lin')).toMatchObject({
      schemaVersion: SCHEMA_VERSION,
      totalCards: 2,
      growthPoints: 40,
      streak: { longest: 7 },
    });
  });

  it('一周的起始日改了:重建', async () => {
    await complete('lin', '2026-12-12T12:00:00Z'); // 周六
    await complete('lin', '2026-12-13T12:00:00Z'); // 周日
    expect((await summaryOf('lin'))!.weekDays).toEqual({ '2026-12-07': 2 });
    const { sessionId, data } = await writeSession('lin', '2026-12-14T12:00:00Z');
    expect(
      await handleSessionCreated({ userId: 'lin', sessionId, data, config: { ...DEFAULT_CONFIG, weekStartsOn: 7 } }),
    ).toBe('rebuilt');
    expect(await summaryOf('lin')).toMatchObject({
      weekStartsOn: 7,
      weekDays: { '2026-12-06': 1, '2026-12-13': 2 },
    });
  });

  it('重建后的去重名单包含全部最近写入的记录', async () => {
    const written = [];
    for (let i = 0; i < RECENT_SESSION_IDS + 3; i++) {
      written.push(await writeSession('lin', `2026-11-${String(1 + (i % 28)).padStart(2, '0')}T12:00:00Z`));
    }
    const last = written.at(-1)!;
    expect(await handleSessionCreated({ userId: 'lin', sessionId: last.sessionId, data: last.data })).toBe('rebuilt');
    const recent = (await summaryOf('lin'))!.recentSessionIds as string[];
    expect(recent).toHaveLength(RECENT_SESSION_IDS);
    expect(recent).toEqual(written.slice(-RECENT_SESSION_IDS).map((w) => w.sessionId));
  });
});

describe('不处理的情况', () => {
  it('账号已删(用户文档不在):不建汇总', async () => {
    await db.doc('users/lin').delete();
    expect(await complete('lin', '2026-12-07T12:00:00Z')).toBe('skipped');
    expect(await summaryOf('lin')).toBeUndefined();
  });

  it('坏数据:跳过,不抛', async () => {
    expect(await handleSessionCreated({ userId: 'lin', sessionId: 'bad', data: { templateId: 'squat' } })).toBe('skipped');
    expect(await summaryOf('lin')).toBeUndefined();
  });

  it('卡 id 不能当文档 id:汇总照算,不记这张卡的次数', async () => {
    expect(await complete('lin', '2026-12-07T12:00:00Z', { templateId: 'custom/1' })).toBe('rebuilt');
    expect(await complete('lin', '2026-12-07T13:00:00Z', { templateId: 'custom/1' })).toBe('applied');
    expect(await summaryOf('lin')).toMatchObject({ totalCards: 2 });
    expect((await db.collection('users/lin/card_stats').get()).size).toBe(0);
  });
});
