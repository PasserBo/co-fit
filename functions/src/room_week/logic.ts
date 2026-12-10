/**
 * 房间本周灯串的纯逻辑(change add-room-weekly-goal;总设计
 * docs/growth_card_economy_design.md §4.2)。不碰 Firestore;读写在 handler.ts。
 *
 * 一张完成的卡在这个人加入的每个房间里点亮一个灯泡。灯泡数到达三段目标时,
 * 本周点过灯的人各得一份汗滴;三段全亮的周数累计成房间的「金色周」。
 */

export const WEEK_SCHEMA_VERSION = 1;

/** Remote Config 服务端模板里的参数名。 */
export const ROOM_WEEK_CONFIG_KEY = 'room_week_config';

/** 一周的文档里最多存多少个灯泡的明细(再多只加总数)。 */
export const BULBS_KEPT = 600;

/** 全部是内容:来自参数 `room_week_config`。 */
export interface RoomWeekConfig {
  /** 每一段需要的灯泡数 = 这个数 × 本周活跃人数。从小到大。 */
  segments: number[];
  /** 每一段点亮时,本周点过灯的人各得多少汗滴。与 [segments] 等长。 */
  rewards: number[];
  /** 活跃人数最少按几人算。 */
  minActive: number;
  /** 每人每天在一个房间里最多点亮几个灯泡。 */
  dailyBulbCap: number;
  /** 成员超过这么多的房间不挂灯串。 */
  maxMembers: number;
  /** 一张卡最多计入这个人的几个房间。 */
  maxRooms: number;
  /** 一周从星期几开始:1 = 周一 … 7 = 周日。 */
  weekStartsOn: number;
}

export const DEFAULT_ROOM_WEEK_CONFIG: RoomWeekConfig = {
  segments: [2, 5, 9],
  rewards: [10, 20, 30],
  minActive: 2,
  dailyBulbCap: 12,
  maxMembers: 12,
  maxRooms: 10,
  weekStartsOn: 1,
};

function clone(config: RoomWeekConfig): RoomWeekConfig {
  return { ...config, segments: [...config.segments], rewards: [...config.rewards] };
}

/** 解析配置 JSON;缺失、类型不对、取值越界的字段用默认值。 */
export function parseRoomWeekConfig(raw: string | undefined | null): RoomWeekConfig {
  const fallback = clone(DEFAULT_ROOM_WEEK_CONFIG);
  if (!raw || raw.trim() === '') return fallback;
  let parsed: unknown;
  try {
    parsed = JSON.parse(raw);
  } catch {
    return fallback;
  }
  if (typeof parsed !== 'object' || parsed === null || Array.isArray(parsed)) return fallback;
  const obj = parsed as Record<string, unknown>;
  const intIn = (v: unknown, min: number, max: number, d: number) =>
    typeof v === 'number' && Number.isInteger(v) && v >= min && v <= max ? v : d;
  const ints = (v: unknown, min: number, max: number): number[] | null =>
    Array.isArray(v) && v.length > 0 && v.length <= 6 && v.every((n) => Number.isInteger(n) && n >= min && n <= max)
      ? (v as number[])
      : null;
  const segments = ints(obj.segments, 1, 1000);
  const rewards = ints(obj.rewards, 0, 100_000);
  // 段数与奖励必须成对,而且段要严格递增;否则整组用默认值。
  const paired =
    segments !== null &&
    rewards !== null &&
    segments.length === rewards.length &&
    segments.every((n, i) => i === 0 || n > segments[i - 1]);
  return {
    segments: paired ? [...segments!] : fallback.segments,
    rewards: paired ? [...rewards!] : fallback.rewards,
    minActive: intIn(obj.minActive, 1, 100, fallback.minActive),
    dailyBulbCap: intIn(obj.dailyBulbCap, 1, 1000, fallback.dailyBulbCap),
    maxMembers: intIn(obj.maxMembers, 1, 1000, fallback.maxMembers),
    maxRooms: intIn(obj.maxRooms, 1, 50, fallback.maxRooms),
    weekStartsOn: intIn(obj.weekStartsOn, 1, 7, fallback.weekStartsOn),
  };
}

/** 一个灯泡:谁、什么颜色、什么时候、哪条运动记录点的。 */
export interface Bulb {
  u: string;
  c: string;
  at: number;
  s: string;
}

export interface RoomWeekState {
  schemaVersion: number;
  roomId: string;
  /** 这一周的第一天(房主当地日期),也是文档 id。 */
  weekStart: string;
  /** 这一周结束的时刻(毫秒)。 */
  endsAtMs: number;
  utcOffsetMinutes: number;
  bulbs: Bulb[];
  bulbCount: number;
  /** uid → 这周点了几个。 */
  contributors: Record<string, number>;
  /** uid → 当地日期 → 那天点了几个(每天上限用)。 */
  dayCounts: Record<string, Record<string, number>>;
  /** 上一周点过灯的人(算活跃人数用)。 */
  lastWeekContributors: string[];
  activeMembers: number;
  targets: number[];
  rewards: number[];
  litSegments: number;
  /** 这一周之前,房间累计三段全亮的周数。 */
  goldWeeksBefore: number;
  /** 含这一周。 */
  goldWeeks: number;
}

const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;

function count(v: unknown): number {
  return typeof v === 'number' && Number.isFinite(v) && v >= 0 ? Math.trunc(v) : 0;
}

function countList(v: unknown): number[] {
  return Array.isArray(v) ? v.map(count) : [];
}

/** 周文档 → 状态;不存在或形状版本不对 → null。坏字段按空处理。 */
export function parseRoomWeek(data: Record<string, unknown> | undefined | null): RoomWeekState | null {
  if (!data || data.schemaVersion !== WEEK_SCHEMA_VERSION) return null;
  if (typeof data.weekStart !== 'string' || !DATE_RE.test(data.weekStart)) return null;
  const bulbs: Bulb[] = [];
  if (Array.isArray(data.bulbs)) {
    for (const raw of data.bulbs) {
      if (typeof raw !== 'object' || raw === null) continue;
      const b = raw as Record<string, unknown>;
      if (typeof b.u === 'string' && typeof b.s === 'string') {
        bulbs.push({ u: b.u, c: typeof b.c === 'string' ? b.c : '', at: count(b.at), s: b.s });
      }
    }
  }
  const contributors: Record<string, number> = {};
  if (typeof data.contributors === 'object' && data.contributors !== null) {
    for (const [uid, n] of Object.entries(data.contributors as Record<string, unknown>)) {
      if (count(n) > 0) contributors[uid] = count(n);
    }
  }
  const dayCounts: Record<string, Record<string, number>> = {};
  if (typeof data.dayCounts === 'object' && data.dayCounts !== null) {
    for (const [uid, days] of Object.entries(data.dayCounts as Record<string, unknown>)) {
      if (typeof days !== 'object' || days === null) continue;
      const perDay: Record<string, number> = {};
      for (const [date, n] of Object.entries(days as Record<string, unknown>)) {
        if (DATE_RE.test(date) && count(n) > 0) perDay[date] = count(n);
      }
      dayCounts[uid] = perDay;
    }
  }
  return {
    schemaVersion: WEEK_SCHEMA_VERSION,
    roomId: typeof data.roomId === 'string' ? data.roomId : '',
    weekStart: data.weekStart,
    endsAtMs: count(data.endsAtMs),
    utcOffsetMinutes: typeof data.utcOffsetMinutes === 'number' ? Math.trunc(data.utcOffsetMinutes) : 0,
    bulbs,
    bulbCount: Math.max(count(data.bulbCount), bulbs.length),
    contributors,
    dayCounts,
    lastWeekContributors: Array.isArray(data.lastWeekContributors)
      ? data.lastWeekContributors.filter((v): v is string => typeof v === 'string')
      : [],
    activeMembers: count(data.activeMembers),
    targets: countList(data.targets),
    rewards: countList(data.rewards),
    litSegments: count(data.litSegments),
    goldWeeksBefore: count(data.goldWeeksBefore),
    goldWeeks: count(data.goldWeeks),
  };
}

/** 本周活跃人数:这周或上周点过灯、而且还在房间里的人,最少按 [minActive] 算。 */
export function activeMembersOf(params: {
  contributors: Iterable<string>;
  lastWeekContributors: Iterable<string>;
  memberIds: Iterable<string>;
  minActive: number;
}): number {
  const members = new Set(params.memberIds);
  const active = new Set<string>();
  for (const uid of params.contributors) if (members.has(uid)) active.add(uid);
  for (const uid of params.lastWeekContributors) if (members.has(uid)) active.add(uid);
  return Math.max(params.minActive, active.size);
}

export interface SweatReward {
  uid: string;
  /** 第几段,从 1 开始。 */
  segment: number;
  amount: number;
}

export interface BulbResult {
  week: RoomWeekState;
  /** 这张卡有没有点亮灯泡(超过当天上限就没有)。 */
  lit: boolean;
  /** 这一下新点亮的段(从 1 开始)。 */
  newSegments: number[];
  /** 这一下要发的汗滴。同一个人同一段只该发一次,由调用方按流水去重。 */
  rewards: SweatReward[];
}

/**
 * 把一张完成的卡点进这个房间的这一周。纯函数:不改入参。
 * [week] 为 null = 这一周还没有文档;这时用 [previous](房间最近的一周,没有为 null)
 * 带出上周点过灯的人与累计的金色周数。去重(同一条记录不点两次)由调用方先查。
 */
export function applyBulb(params: {
  week: RoomWeekState | null;
  previous: { weekStart: string; contributors: string[]; goldWeeks: number } | null;
  roomId: string;
  weekStart: string;
  /** [weekStart] 的前一周的第一天(判断 [previous] 是不是紧挨着的上一周)。 */
  previousWeekStart: string;
  endsAtMs: number;
  utcOffsetMinutes: number;
  uid: string;
  color: string;
  sessionId: string;
  atMs: number;
  /** 这张卡在房间时区下的当地日期。 */
  localDate: string;
  memberIds: string[];
  config: RoomWeekConfig;
}): BulbResult {
  const { config, uid, previous } = params;
  const base: RoomWeekState = params.week ?? {
    schemaVersion: WEEK_SCHEMA_VERSION,
    roomId: params.roomId,
    weekStart: params.weekStart,
    endsAtMs: params.endsAtMs,
    utcOffsetMinutes: params.utcOffsetMinutes,
    bulbs: [],
    bulbCount: 0,
    contributors: {},
    dayCounts: {},
    lastWeekContributors:
      previous !== null && previous.weekStart === params.previousWeekStart ? [...previous.contributors] : [],
    activeMembers: 0,
    targets: [],
    rewards: [],
    litSegments: 0,
    goldWeeksBefore: previous?.goldWeeks ?? 0,
    goldWeeks: previous?.goldWeeks ?? 0,
  };

  const doneThatDay = base.dayCounts[uid]?.[params.localDate] ?? 0;
  if (doneThatDay >= config.dailyBulbCap) {
    return { week: base, lit: false, newSegments: [], rewards: [] };
  }

  const wasContributor = (base.contributors[uid] ?? 0) > 0;
  const contributors = { ...base.contributors, [uid]: (base.contributors[uid] ?? 0) + 1 };
  const bulbCount = base.bulbCount + 1;
  const activeMembers = activeMembersOf({
    contributors: Object.keys(contributors),
    lastWeekContributors: base.lastWeekContributors,
    memberIds: params.memberIds,
    minActive: config.minActive,
  });
  const targets = config.segments.map((n) => n * activeMembers);
  // 点亮过的段不会因为后来人数变多又灭掉。
  const litSegments = Math.max(base.litSegments, targets.filter((t) => bulbCount >= t).length);
  const full = config.segments.length;

  const newSegments: number[] = [];
  for (let seg = base.litSegments + 1; seg <= litSegments; seg++) newSegments.push(seg);

  const rewards: SweatReward[] = [];
  const amountOf = (seg: number) => config.rewards[seg - 1] ?? 0;
  for (const seg of newSegments) {
    for (const contributor of Object.keys(contributors)) {
      if (amountOf(seg) > 0) rewards.push({ uid: contributor, segment: seg, amount: amountOf(seg) });
    }
  }
  if (!wasContributor) {
    // 这周晚来的人:已经亮着的段也有份。
    for (let seg = 1; seg <= base.litSegments; seg++) {
      if (amountOf(seg) > 0) rewards.push({ uid, segment: seg, amount: amountOf(seg) });
    }
  }

  const bulb: Bulb = { u: uid, c: params.color, at: params.atMs, s: params.sessionId };
  const week: RoomWeekState = {
    ...base,
    bulbs: [...base.bulbs, bulb].slice(-BULBS_KEPT),
    bulbCount,
    contributors,
    dayCounts: {
      ...base.dayCounts,
      [uid]: { ...(base.dayCounts[uid] ?? {}), [params.localDate]: doneThatDay + 1 },
    },
    activeMembers,
    targets,
    rewards: [...config.rewards],
    litSegments,
    goldWeeks: base.goldWeeksBefore + (litSegments >= full ? 1 : 0),
  };
  return { week, lit: true, newSegments, rewards };
}

/** 流水文档的 id:同一个人、同一房间、同一周、同一段只有一条。 */
export function weekRewardLedgerId(roomId: string, weekStart: string, segment: number): string {
  return `week_${roomId}_${weekStart}_s${segment}`;
}
