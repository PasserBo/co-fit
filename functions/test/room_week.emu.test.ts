/**
 * 房间本周灯串与小礼物的集成测试:真实 Firestore 模拟器 + 假 Remote Config。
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

import { handleSendGift } from '../src/gift/handler';
import { lightRoomBulbs } from '../src/room_week/handler';
import { SessionInput } from '../src/workout_summary/logic';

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
function session(completedAt: string, extra: Partial<SessionInput> = {}): SessionInput {
  seq++;
  return {
    sessionId: `s${seq}`,
    templateId: 'squat',
    actionKey: 'strength',
    completedAt: new Date(completedAt),
    utcOffsetMinutes: 0,
    together: false,
    ...extra,
  };
}

async function user(uid: string, bodyColor?: string) {
  await db.doc(`users/${uid}`).set({ uid, nickname: uid, avatarConfig: bodyColor ? { bodyColor } : {} });
}

async function room(roomId: string, ownerId: string, memberIds: string[]) {
  const members: Record<string, unknown> = {};
  for (const uid of memberIds) members[uid] = { userId: uid, role: uid === ownerId ? 'owner' : 'member' };
  await db.doc(`rooms/${roomId}`).set({ roomId, ownerId, members });
  for (const uid of memberIds) await db.doc(`users/${uid}/memberships/${roomId}`).set({ roomId });
}

const weekOf = async (roomId: string, weekStart: string) =>
  (await db.doc(`rooms/${roomId}/weeks/${weekStart}`).get()).data();
const walletOf = async (uid: string) => (await db.doc(`users/${uid}/stats/wallet`).get()).data();
const ledgerOf = async (uid: string) => (await db.collection(`users/${uid}/sweat_ledger`).get()).docs.map((d) => d.id);

beforeEach(async () => {
  await clear();
  await user('lin', 'coral');
  await user('mei');
  await room('r1', 'lin', ['lin', 'mei']);
});

describe('点灯', () => {
  it('一张卡在加入的每个房间里各点一个,颜色是身体色', async () => {
    await room('r2', 'mei', ['lin', 'mei']);
    const outcome = await lightRoomBulbs({ userId: 'lin', session: session('2026-12-08T12:00:00Z') });
    expect(outcome.lit.sort()).toEqual(['r1', 'r2']);
    const week = await weekOf('r1', '2026-12-07');
    expect(week).toMatchObject({ weekStart: '2026-12-07', bulbCount: 1, contributors: { lin: 1 }, targets: [4, 10, 18] });
    expect(week!.bulbs[0]).toMatchObject({ u: 'lin', c: 'coral' });
    expect((await weekOf('r2', '2026-12-07'))!.bulbCount).toBe(1);
    expect(week!.updatedAt).toBeInstanceOf(Timestamp);
  });

  it('同一条记录处理两次只点一个', async () => {
    const s = session('2026-12-08T12:00:00Z');
    await lightRoomBulbs({ userId: 'lin', session: s });
    const again = await lightRoomBulbs({ userId: 'lin', session: s });
    expect(again.lit).toEqual([]);
    expect((await weekOf('r1', '2026-12-07'))!.bulbCount).toBe(1);
  });

  it('一周按房主的时区切', async () => {
    // 房主在东京(+540):UTC 周日 16:00 已经是东京的周一
    await db.doc('users/lin/stats/summary').set({ utcOffsetMinutes: 540 });
    await lightRoomBulbs({ userId: 'mei', session: session('2026-12-13T16:00:00Z') });
    expect(await weekOf('r1', '2026-12-14')).toMatchObject({ utcOffsetMinutes: 540, bulbCount: 1 });
    expect(await weekOf('r1', '2026-12-07')).toBeUndefined();
  });

  it('已经不在房间里、或房间人太多:不点', async () => {
    await db.doc('rooms/r1').update({ members: { lin: { userId: 'lin', role: 'owner' } } });
    expect((await lightRoomBulbs({ userId: 'mei', session: session('2026-12-08T12:00:00Z') })).lit).toEqual([]);
    const many = ['lin', ...Array.from({ length: 12 }, (_, i) => `u${i}`)];
    await room('big', 'lin', many);
    expect((await lightRoomBulbs({ userId: 'lin', session: session('2026-12-08T12:00:00Z') })).lit).toEqual(['r1']);
  });

  it('到第 1 段:点过灯的人各得 10 汗滴,只发一次', async () => {
    for (let i = 0; i < 2; i++) await lightRoomBulbs({ userId: 'lin', session: session('2026-12-08T12:00:00Z') });
    await lightRoomBulbs({ userId: 'mei', session: session('2026-12-08T12:00:00Z') });
    const outcome = await lightRoomBulbs({ userId: 'mei', session: session('2026-12-08T13:00:00Z') });
    expect(outcome.rewards).toBe(2);
    expect((await weekOf('r1', '2026-12-07'))!.litSegments).toBe(1);
    expect(await walletOf('lin')).toMatchObject({ bonus: 10 });
    expect(await walletOf('mei')).toMatchObject({ bonus: 10 });
    expect(await ledgerOf('lin')).toEqual(['week_r1_2026-12-07_s1']);
    await lightRoomBulbs({ userId: 'lin', session: session('2026-12-08T14:00:00Z') });
    expect(await walletOf('lin')).toMatchObject({ bonus: 10 });
  });

  it('新的一周带上累计的金色周', async () => {
    for (let i = 0; i < 9; i++) await lightRoomBulbs({ userId: 'lin', session: session('2026-12-08T12:00:00Z') });
    for (let i = 0; i < 9; i++) await lightRoomBulbs({ userId: 'mei', session: session('2026-12-09T12:00:00Z') });
    expect(await weekOf('r1', '2026-12-07')).toMatchObject({ litSegments: 3, goldWeeks: 1 });
    expect(await walletOf('lin')).toMatchObject({ bonus: 60 });
    await lightRoomBulbs({ userId: 'lin', session: session('2026-12-15T12:00:00Z') });
    expect(await weekOf('r1', '2026-12-14')).toMatchObject({
      goldWeeksBefore: 1,
      goldWeeks: 1,
      lastWeekContributors: expect.arrayContaining(['lin', 'mei']),
    });
  });

  it('账号已删的人不发汗滴', async () => {
    for (let i = 0; i < 3; i++) await lightRoomBulbs({ userId: 'lin', session: session('2026-12-08T12:00:00Z') });
    await db.doc('users/lin').delete();
    await lightRoomBulbs({ userId: 'mei', session: session('2026-12-08T13:00:00Z') });
    expect(await walletOf('lin')).toBeUndefined();
    expect(await walletOf('mei')).toMatchObject({ bonus: 10 });
  });
});

describe('送小礼物', () => {
  const now = new Date('2026-12-11T03:00:00Z');
  const send = (from: string | null, data: unknown) =>
    handleSendGift({ auth: from ? { uid: from } : null, data }, { now });
  const gift = { roomId: 'r1', toUid: 'mei', giftKey: 'water' };

  beforeEach(async () => {
    await db.doc('users/lin/stats/summary').set({ sweatEarned: 50, utcOffsetMinutes: 0 });
  });

  it('扣 30,对方的「你不在时」里多一条', async () => {
    expect(await send('lin', gift)).toEqual({ balance: 20 });
    expect(await walletOf('lin')).toMatchObject({ spent: 30 });
    const inbox = await db.doc('users/mei/inbox/gift_lin_2026-12-11').get();
    expect(inbox.data()).toMatchObject({ type: 'gift', fromUid: 'lin', roomId: 'r1', giftKey: 'water' });
    expect(inbox.get('expiresAt').toMillis()).toBe(now.getTime() + 24 * 3_600_000);
    expect(await ledgerOf('lin')).toEqual(['gift_mei_2026-12-11']);
    expect(await walletOf('mei')).toBeUndefined();
  });

  it('一天给同一位朋友只能送一件', async () => {
    await db.doc('users/lin/stats/wallet').set({ bonus: 100 });
    await send('lin', gift);
    await expect(send('lin', { ...gift, giftKey: 'towel' })).rejects.toMatchObject({ code: 'already-exists' });
    expect(await walletOf('lin')).toMatchObject({ spent: 30 });
  });

  it('汗滴不够', async () => {
    await db.doc('users/lin/stats/wallet').set({ spent: 30 });
    await expect(send('lin', gift)).rejects.toMatchObject({ code: 'resource-exhausted' });
    expect((await db.collection('users/mei/inbox').get()).size).toBe(0);
  });

  it('没登录、参数不对、送给自己、不在同一个房间', async () => {
    await expect(send(null, gift)).rejects.toMatchObject({ code: 'unauthenticated' });
    await expect(send('lin', { ...gift, giftKey: 'gold_bar' })).rejects.toMatchObject({ code: 'invalid-argument' });
    await expect(send('lin', { ...gift, roomId: 'a/b' })).rejects.toMatchObject({ code: 'invalid-argument' });
    await expect(send('lin', { ...gift, toUid: 'lin' })).rejects.toMatchObject({ code: 'invalid-argument' });
    await user('stranger');
    await expect(send('lin', { ...gift, toUid: 'stranger' })).rejects.toMatchObject({ code: 'failed-precondition' });
  });

  it('对方屏蔽了我:不扣也不留,看起来和送到了一样', async () => {
    await db.doc('users/mei/blocks/lin').set({ blockedUid: 'lin' });
    expect(await send('lin', gift)).toEqual({ balance: 50 });
    expect((await db.collection('users/mei/inbox').get()).size).toBe(0);
    expect(await walletOf('lin')).toBeUndefined();
  });

  it('我屏蔽了对方:不能送', async () => {
    await db.doc('users/lin/blocks/mei').set({ blockedUid: 'mei' });
    await expect(send('lin', gift)).rejects.toMatchObject({ code: 'failed-precondition' });
  });
});
