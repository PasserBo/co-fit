import { DEFAULT_GIFT_CONFIG, giftInboxId, isPlainId, parseGiftConfig, sweatBalanceOf } from '../src/gift/logic';
import {
  DEFAULT_ROOM_WEEK_CONFIG,
  RoomWeekState,
  activeMembersOf,
  applyBulb,
  parseRoomWeek,
  parseRoomWeekConfig,
  weekRewardLedgerId,
} from '../src/room_week/logic';
import { DEFAULT_CONFIG, sweatOfCard } from '../src/workout_summary/logic';

const config = DEFAULT_ROOM_WEEK_CONFIG;
let seq = 0;

function light(
  week: RoomWeekState | null,
  uid: string,
  extra: Partial<Parameters<typeof applyBulb>[0]> = {},
) {
  seq++;
  return applyBulb({
    week,
    previous: null,
    roomId: 'r1',
    weekStart: '2026-12-07',
    previousWeekStart: '2026-11-30',
    endsAtMs: Date.parse('2026-12-14T00:00:00Z'),
    utcOffsetMinutes: 0,
    uid,
    color: 'coral',
    sessionId: `s${seq}`,
    atMs: seq,
    localDate: '2026-12-08',
    memberIds: ['a', 'b', 'c'],
    config,
    ...extra,
  });
}

/** 让 [uid] 连点 [n] 个(每天最多 12 个,所以换着日期点)。 */
function lightMany(week: RoomWeekState | null, uid: string, n: number) {
  let current = week;
  const rewards = [];
  for (let i = 0; i < n; i++) {
    const result = light(current, uid, { localDate: `2026-12-${String(7 + (i % 7)).padStart(2, '0')}` });
    current = result.week;
    rewards.push(...result.rewards);
  }
  return { week: current!, rewards };
}

describe('汗滴:一张卡挣多少', () => {
  it('当天前 3 张 15,之后 5,第 13 张起没有', () => {
    expect(sweatOfCard(0, false, DEFAULT_CONFIG)).toBe(15);
    expect(sweatOfCard(2, false, DEFAULT_CONFIG)).toBe(15);
    expect(sweatOfCard(3, false, DEFAULT_CONFIG)).toBe(5);
    expect(sweatOfCard(11, false, DEFAULT_CONFIG)).toBe(5);
    expect(sweatOfCard(12, false, DEFAULT_CONFIG)).toBe(0);
  });
  it('一起做再加 5;超过上限的卡一起做也没有', () => {
    expect(sweatOfCard(0, true, DEFAULT_CONFIG)).toBe(20);
    expect(sweatOfCard(5, true, DEFAULT_CONFIG)).toBe(10);
    expect(sweatOfCard(12, true, DEFAULT_CONFIG)).toBe(0);
  });
});

describe('灯串配置', () => {
  it('空、坏数据用默认值', () => {
    expect(parseRoomWeekConfig('')).toEqual(config);
    expect(parseRoomWeekConfig('{oops')).toEqual(config);
  });
  it('段和奖励不成对或不递增:整组用默认值', () => {
    expect(parseRoomWeekConfig('{"segments":[2,5],"rewards":[10,20,30]}').segments).toEqual([2, 5, 9]);
    expect(parseRoomWeekConfig('{"segments":[5,2,9],"rewards":[1,2,3]}').rewards).toEqual([10, 20, 30]);
    expect(parseRoomWeekConfig('{"segments":[1,2],"rewards":[5,6],"minActive":3}')).toMatchObject({
      segments: [1, 2],
      rewards: [5, 6],
      minActive: 3,
    });
  });
});

describe('本周活跃人数', () => {
  it('这周或上周点过灯、还在房间里的人,最少 2', () => {
    expect(activeMembersOf({ contributors: ['a'], lastWeekContributors: [], memberIds: ['a', 'b', 'c'], minActive: 2 })).toBe(2);
    expect(
      activeMembersOf({ contributors: ['a'], lastWeekContributors: ['b', 'c', 'gone'], memberIds: ['a', 'b', 'c'], minActive: 2 }),
    ).toBe(3);
  });
});

describe('点灯', () => {
  it('第一盏:建出这一周,目标按 2 人算', () => {
    const { week, lit, newSegments, rewards } = light(null, 'a');
    expect(lit).toBe(true);
    expect(week).toMatchObject({
      weekStart: '2026-12-07',
      bulbCount: 1,
      contributors: { a: 1 },
      activeMembers: 2,
      targets: [4, 10, 18],
      litSegments: 0,
      goldWeeks: 0,
    });
    expect(week.bulbs[0]).toMatchObject({ u: 'a', c: 'coral' });
    expect(newSegments).toEqual([]);
    expect(rewards).toEqual([]);
  });

  it('到第 1 段:点过灯的人各得 10', () => {
    let { week } = lightMany(null, 'a', 2);
    week = light(week, 'b').week;
    const result = light(week, 'b');
    expect(result.newSegments).toEqual([1]);
    expect(result.week.litSegments).toBe(1);
    expect(result.rewards).toEqual([
      { uid: 'a', segment: 1, amount: 10 },
      { uid: 'b', segment: 1, amount: 10 },
    ]);
  });

  it('晚来的人:已经亮着的段也有份;人数变多不会让亮过的段灭掉', () => {
    const { week } = lightMany(null, 'a', 4);
    expect(week.litSegments).toBe(1);
    let result = light(week, 'b');
    expect(result.rewards).toEqual([{ uid: 'b', segment: 1, amount: 10 }]);
    result = light(result.week, 'c');
    // 三个人都点过:目标变成 6 / 15 / 27,第 1 段(6 个)正好又到了,但不重复算新点亮
    expect(result.week).toMatchObject({ activeMembers: 3, targets: [6, 15, 27], litSegments: 1 });
    expect(result.newSegments).toEqual([]);
    expect(result.rewards).toEqual([{ uid: 'c', segment: 1, amount: 10 }]);
  });

  it('三段全亮:金色周 +1,只加一次', () => {
    const { week, rewards } = lightMany(null, 'a', 18);
    expect(week.litSegments).toBe(3);
    expect(week.goldWeeks).toBe(1);
    expect(rewards.map((r) => r.amount)).toEqual([10, 20, 30]);
    expect(light(week, 'a', { localDate: '2026-12-13' }).week.goldWeeks).toBe(1);
  });

  it('每人每天最多 12 个', () => {
    let week: RoomWeekState | null = null;
    for (let i = 0; i < 12; i++) week = light(week, 'a').week;
    const result = light(week, 'a');
    expect(result.lit).toBe(false);
    expect(result.week.bulbCount).toBe(12);
    expect(light(week, 'b').lit).toBe(true);
    expect(light(week, 'a', { localDate: '2026-12-09' }).lit).toBe(true);
  });

  it('新的一周:带上紧挨着的上一周点过灯的人与累计的金色周', () => {
    const fromLastWeek = light(null, 'a', {
      previous: { weekStart: '2026-11-30', contributors: ['b', 'c'], goldWeeks: 2 },
    });
    expect(fromLastWeek.week).toMatchObject({
      lastWeekContributors: ['b', 'c'],
      activeMembers: 3,
      goldWeeksBefore: 2,
      goldWeeks: 2,
    });
    const fromLongAgo = light(null, 'a', {
      previous: { weekStart: '2026-11-16', contributors: ['b', 'c'], goldWeeks: 2 },
    });
    expect(fromLongAgo.week).toMatchObject({ lastWeekContributors: [], activeMembers: 2, goldWeeks: 2 });
  });

  it('写出去再读回来是同一份', () => {
    const { week } = lightMany(null, 'a', 5);
    expect(parseRoomWeek(JSON.parse(JSON.stringify(week)))).toEqual(week);
    expect(parseRoomWeek({ schemaVersion: 99 })).toBeNull();
    expect(parseRoomWeek(undefined)).toBeNull();
  });

  it('奖励流水的 id 按房间、周、段区分', () => {
    expect(weekRewardLedgerId('r1', '2026-12-07', 2)).toBe('week_r1_2026-12-07_s2');
  });
});

describe('小礼物', () => {
  it('配置:空与坏数据用默认值', () => {
    expect(parseGiftConfig('')).toEqual(DEFAULT_GIFT_CONFIG);
    expect(parseGiftConfig('{"price":-1,"gifts":["Bad Key"]}')).toEqual(DEFAULT_GIFT_CONFIG);
    expect(parseGiftConfig('{"price":50,"gifts":["tea"]}')).toMatchObject({ price: 50, gifts: ['tea'] });
  });
  it('余额 = 挣的 + 房间奖励 − 花掉的,不小于 0', () => {
    expect(sweatBalanceOf({ earned: 100, bonus: 30, spent: 60 })).toBe(70);
    expect(sweatBalanceOf({ earned: 10, bonus: undefined, spent: 60 })).toBe(0);
    expect(sweatBalanceOf({ earned: 'x', bonus: null, spent: undefined })).toBe(0);
  });
  it('id 规则', () => {
    expect(giftInboxId('me', '2026-12-11')).toBe('gift_me_2026-12-11');
    expect(isPlainId('abc_DEF-123')).toBe(true);
    expect(isPlainId('a/b')).toBe(false);
    expect(isPlainId('')).toBe(false);
  });
});
