/**
 * firestore.rules 中 add-partner-start-push 新增的四段。
 * 运行:npm run test:emu(Firestore 模拟器)。
 */
import {
  RulesTestEnvironment,
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Timestamp,
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  limit,
  query,
  where,
  serverTimestamp,
  setDoc,
} from 'firebase/firestore';
import { readFileSync } from 'fs';
import { resolve } from 'path';

let env: RulesTestEnvironment;

beforeAll(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-cofit',
    firestore: { rules: readFileSync(resolve(__dirname, '../../firestore.rules'), 'utf8') },
  });
});

afterAll(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'users/lin/memberships/r1'), { roomId: 'r1' });
  });
});

const lin = () => env.authenticatedContext('lin').firestore();
const zhou = () => env.authenticatedContext('zhou').firestore();

describe('devices', () => {
  const token = 'tok:abc';
  const valid = { token, platform: 'ios', updatedAt: serverTimestamp() };

  it('本人可以登记、删除', async () => {
    await assertSucceeds(setDoc(doc(lin(), `users/lin/devices/${token}`), valid));
    await assertSucceeds(deleteDoc(doc(lin(), `users/lin/devices/${token}`)));
  });
  it('不能读,包括本人', async () => {
    await assertFails(getDoc(doc(lin(), `users/lin/devices/${token}`)));
  });
  it('不能替别人登记', async () => {
    await assertFails(setDoc(doc(zhou(), `users/lin/devices/${token}`), valid));
  });
  it('可以带当地时差,超出范围或类型不对不行', async () => {
    await assertSucceeds(
      setDoc(doc(lin(), `users/lin/devices/${token}`), { ...valid, utcOffsetMinutes: 540 }),
    );
    await assertFails(
      setDoc(doc(lin(), `users/lin/devices/${token}`), { ...valid, utcOffsetMinutes: 2000 }),
    );
    await assertFails(
      setDoc(doc(lin(), `users/lin/devices/${token}`), { ...valid, utcOffsetMinutes: '540' }),
    );
  });
  it('可以带界面语言,太长或类型不对不行(add-i18n)', async () => {
    for (const locale of ['en', 'ja', 'zh-Hans', 'zh-Hant']) {
      await assertSucceeds(
        setDoc(doc(lin(), `users/lin/devices/${token}`), { ...valid, locale }),
      );
    }
    await assertSucceeds(
      setDoc(doc(lin(), `users/lin/devices/${token}`), {
        ...valid,
        utcOffsetMinutes: 540,
        locale: 'ja',
      }),
    );
    await assertFails(setDoc(doc(lin(), `users/lin/devices/${token}`), { ...valid, locale: 5 }));
    await assertFails(setDoc(doc(lin(), `users/lin/devices/${token}`), { ...valid, locale: '' }));
    await assertFails(
      setDoc(doc(lin(), `users/lin/devices/${token}`), { ...valid, locale: 'x'.repeat(17) }),
    );
  });
  it('token 必须等于文档 id,不能多字段', async () => {
    await assertFails(setDoc(doc(lin(), 'users/lin/devices/other'), valid));
    await assertFails(setDoc(doc(lin(), `users/lin/devices/${token}`), { ...valid, extra: 1 }));
  });
});

describe('settings', () => {
  it('本人可以写 notifications,可读可删', async () => {
    const ref = doc(lin(), 'users/lin/settings/notifications');
    await assertSucceeds(
      setDoc(ref, { partnerStartEnabled: false, mutedRoomIds: ['r1'], updatedAt: serverTimestamp() }),
    );
    await assertSucceeds(getDoc(ref));
    await assertSucceeds(deleteDoc(ref));
  });
  it('别人不可读写', async () => {
    await assertFails(getDoc(doc(zhou(), 'users/lin/settings/notifications')));
    await assertFails(
      setDoc(doc(zhou(), 'users/lin/settings/notifications'), { updatedAt: serverTimestamp() }),
    );
  });
  it('只允许 notifications 文档、合法类型', async () => {
    await assertFails(setDoc(doc(lin(), 'users/lin/settings/other'), { updatedAt: serverTimestamp() }));
    await assertFails(
      setDoc(doc(lin(), 'users/lin/settings/notifications'), {
        partnerStartEnabled: 'no',
        updatedAt: serverTimestamp(),
      }),
    );
  });
});

describe('workout_starts', () => {
  const signal = (roomId: string) => ({
    roomId,
    startedAt: Timestamp.now(),
    createdAt: serverTimestamp(),
  });

  it('本人在自己是成员的房间可以创建', async () => {
    await assertSucceeds(setDoc(doc(lin(), 'users/lin/workout_starts/s1'), signal('r1')));
  });
  it('不是成员的房间不行', async () => {
    await assertFails(setDoc(doc(lin(), 'users/lin/workout_starts/s1'), signal('r2')));
  });
  it('不能替别人创建,不能读', async () => {
    await assertFails(setDoc(doc(zhou(), 'users/lin/workout_starts/s1'), signal('r1')));
    await assertFails(getDoc(doc(lin(), 'users/lin/workout_starts/s1')));
  });
  it('本人可以删除(账号删除)', async () => {
    await assertSucceeds(deleteDoc(doc(lin(), 'users/lin/workout_starts/s1')));
  });
});

describe('notification_state', () => {
  it('客户端不可写,本人可读可删', async () => {
    const ref = doc(lin(), 'users/lin/notification_state/partner_start');
    await assertFails(setDoc(ref, { lastSentAt: Timestamp.now() }));
    await assertSucceeds(getDoc(ref));
    await assertSucceeds(deleteDoc(ref));
    await assertFails(getDoc(doc(zhou(), 'users/lin/notification_state/partner_start')));
  });
});

describe('账号删除的清理(FirebaseUserDataEraser:逐个子集合 list → delete)', () => {
  const subcollections = [
    'memberships',
    'decks',
    'cards',
    'sessions',
    'session_memos',
    'devices',
    'settings',
    'workout_starts',
    'notification_state',
    'blocks',
  ];

  it('本人可以 list 每个子集合并删掉列出的文档', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      for (const name of subcollections) {
        await setDoc(doc(ctx.firestore(), `users/lin/${name}/x`), { v: 1 });
      }
    });
    for (const name of subcollections) {
      const snapshot = await assertSucceeds(
        getDocs(query(collection(lin(), `users/lin/${name}`), limit(300))),
      );
      for (const d of snapshot.docs) {
        await assertSucceeds(deleteDoc(d.ref));
      }
    }
  });
  it('别人不能 list 推送设备与开始信号', async () => {
    await assertFails(getDocs(collection(zhou(), 'users/lin/devices')));
    await assertFails(getDocs(collection(zhou(), 'users/lin/workout_starts')));
  });
});

describe('blocks(屏蔽名单,change add-block-user)', () => {
  const valid = { blockedUid: 'zhou', createdAt: serverTimestamp() };

  it('本人可以屏蔽、读取、列出、解除', async () => {
    await assertSucceeds(setDoc(doc(lin(), 'users/lin/blocks/zhou'), valid));
    await assertSucceeds(getDoc(doc(lin(), 'users/lin/blocks/zhou')));
    await assertSucceeds(getDocs(collection(lin(), 'users/lin/blocks')));
    await assertSucceeds(deleteDoc(doc(lin(), 'users/lin/blocks/zhou')));
  });
  it('可以带屏蔽发生的房间,空字符串不行', async () => {
    await assertSucceeds(
      setDoc(doc(lin(), 'users/lin/blocks/zhou'), { ...valid, roomId: 'r1' }),
    );
    await assertFails(setDoc(doc(lin(), 'users/lin/blocks/chen'), {
      blockedUid: 'chen',
      createdAt: serverTimestamp(),
      roomId: '',
    }));
  });
  it('别人不可读写,包括被屏蔽的人', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'users/lin/blocks/zhou'), { blockedUid: 'zhou' });
    });
    await assertFails(getDoc(doc(zhou(), 'users/lin/blocks/zhou')));
    await assertFails(getDocs(collection(zhou(), 'users/lin/blocks')));
    await assertFails(deleteDoc(doc(zhou(), 'users/lin/blocks/zhou')));
    await assertFails(setDoc(doc(zhou(), 'users/lin/blocks/chen'), {
      blockedUid: 'chen',
      createdAt: serverTimestamp(),
    }));
  });
  it('不能屏蔽自己', async () => {
    await assertFails(setDoc(doc(lin(), 'users/lin/blocks/lin'), {
      blockedUid: 'lin',
      createdAt: serverTimestamp(),
    }));
  });
  it('字段必须和文档 id 一致,不能多字段,时间必须是服务端时间', async () => {
    await assertFails(setDoc(doc(lin(), 'users/lin/blocks/zhou'), {
      blockedUid: 'chen',
      createdAt: serverTimestamp(),
    }));
    await assertFails(setDoc(doc(lin(), 'users/lin/blocks/zhou'), { ...valid, nickname: 'x' }));
    await assertFails(setDoc(doc(lin(), 'users/lin/blocks/zhou'), {
      blockedUid: 'zhou',
      createdAt: Timestamp.fromMillis(0),
    }));
    await assertFails(setDoc(doc(lin(), 'users/lin/blocks/zhou'), { blockedUid: 'zhou' }));
  });
  it('建了之后不能改', async () => {
    await assertSucceeds(setDoc(doc(lin(), 'users/lin/blocks/zhou'), valid));
    await assertFails(
      setDoc(doc(lin(), 'users/lin/blocks/zhou'), { ...valid, roomId: 'r1' }),
    );
  });
});

describe('rooms 列表', () => {
  beforeEach(async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'rooms/pub'), { visibility: 'public', name: 'a' });
      await setDoc(doc(ctx.firestore(), 'rooms/hidden'), { visibility: 'unlisted', name: 'b' });
    });
  });

  it('只能列出公开房间', async () => {
    await assertSucceeds(
      getDocs(query(collection(lin(), 'rooms'), where('visibility', '==', 'public'))),
    );
    await assertFails(getDocs(collection(lin(), 'rooms')));
  });
  it('知道 id 的仅邀请房间仍可单独读取', async () => {
    await assertSucceeds(getDoc(doc(lin(), 'rooms/hidden')));
  });
});

describe('decks(复制官方牌组记下来源,change redesign-deck-flows)', () => {
  const base = {
    deckId: 'd1',
    name: '随手动一动',
    cardTemplateIds: ['a', 'b'],
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  };

  it('旧形状仍然可以', async () => {
    await assertSucceeds(setDoc(doc(lin(), 'users/lin/decks/d1'), base));
  });
  it('可以带来源与是否改过名', async () => {
    await assertSucceeds(
      setDoc(doc(lin(), 'users/lin/decks/d1'), {
        ...base,
        officialDeckId: 'move_a_little',
        nameEdited: false,
      }),
    );
    await assertSucceeds(
      setDoc(doc(lin(), 'users/lin/decks/d2'), {
        ...base,
        deckId: 'd2',
        officialDeckId: 'move_a_little',
        nameEdited: true,
      }),
    );
  });
  it('来源不能是空字符串或非字符串,改过名必须是布尔', async () => {
    await assertFails(
      setDoc(doc(lin(), 'users/lin/decks/d1'), { ...base, officialDeckId: '' }),
    );
    await assertFails(
      setDoc(doc(lin(), 'users/lin/decks/d1'), { ...base, officialDeckId: 3 }),
    );
    await assertFails(
      setDoc(doc(lin(), 'users/lin/decks/d1'), { ...base, nameEdited: 'yes' }),
    );
  });
  it('仍然不能多别的字段,不能替别人写', async () => {
    await assertFails(setDoc(doc(lin(), 'users/lin/decks/d1'), { ...base, extra: 1 }));
    await assertFails(setDoc(doc(zhou(), 'users/lin/decks/d1'), base));
  });
});
