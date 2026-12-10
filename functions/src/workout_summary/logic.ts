/**
 * 个人运动汇总的纯逻辑(change add-workout-streak;总设计
 * docs/growth_card_economy_design.md §6.8、§7.1)。
 * 不碰 Firestore,方便单测;读写都在 handler.ts。
 *
 * 汇总是成长点、卡牌熟练度、连胜、日历共用的一份数:每条运动记录到达时折叠一次。
 * 日期一律是用户当地的 `YYYY-MM-DD` 字符串(字典序 = 时间序)。
 */

/** 汇总文档的形状版本。形状有不兼容改动时 +1,旧汇总会在下一条记录到达时重建。 */
export const SCHEMA_VERSION = 2;

/** Remote Config 服务端模板里的参数名。 */
export const CONFIG_PARAM_KEY = 'workout_summary_config';

/** 去重用:记住最近处理过的多少条记录。 */
export const RECENT_SESSION_IDS = 30;

/** `weekDays` 至少保留最近多少周(正在进行的连胜再长也整段保留)。 */
export const WEEKS_KEPT = 104;

/** 全部是内容:来自参数 `workout_summary_config`。 */
export interface SummaryConfig {
  /** 每个当地日计入奖励(成长点、熟练度)的卡数上限。 */
  dailyRewardCap: number;
  /** 「一起做」的卡额外给的成长点。 */
  togetherBonus: number;
  /** 一周里出过牌的天数达到多少,这周算数。 */
  activeDaysPerWeek: number;
  /** 一周从星期几开始:1 = 周一 … 7 = 周日。 */
  weekStartsOn: number;
  /** 汗滴:每天前 [sweatFirstCount] 张计入奖励的卡,每张给多少。 */
  sweatFirst: number;
  sweatFirstCount: number;
  /** 汗滴:当天其余计入奖励的卡,每张给多少。 */
  sweatRest: number;
  /** 汗滴:「一起做」的卡再给多少。 */
  sweatTogether: number;
}

export const DEFAULT_CONFIG: SummaryConfig = {
  dailyRewardCap: 12,
  togetherBonus: 1,
  activeDaysPerWeek: 3,
  weekStartsOn: 1,
  sweatFirst: 15,
  sweatFirstCount: 3,
  sweatRest: 5,
  sweatTogether: 5,
};

/** 解析配置 JSON;缺失、类型不对、取值越界的字段用默认值。 */
export function parseConfig(raw: string | undefined | null): SummaryConfig {
  if (!raw || raw.trim() === '') return { ...DEFAULT_CONFIG };
  let parsed: unknown;
  try {
    parsed = JSON.parse(raw);
  } catch {
    return { ...DEFAULT_CONFIG };
  }
  if (typeof parsed !== 'object' || parsed === null || Array.isArray(parsed)) {
    return { ...DEFAULT_CONFIG };
  }
  const obj = parsed as Record<string, unknown>;
  const intIn = (v: unknown, min: number, max: number, fallback: number) =>
    typeof v === 'number' && Number.isInteger(v) && v >= min && v <= max ? v : fallback;
  return {
    dailyRewardCap: intIn(obj.dailyRewardCap, 1, 1000, DEFAULT_CONFIG.dailyRewardCap),
    togetherBonus: intIn(obj.togetherBonus, 0, 100, DEFAULT_CONFIG.togetherBonus),
    activeDaysPerWeek: intIn(obj.activeDaysPerWeek, 1, 7, DEFAULT_CONFIG.activeDaysPerWeek),
    weekStartsOn: intIn(obj.weekStartsOn, 1, 7, DEFAULT_CONFIG.weekStartsOn),
    sweatFirst: intIn(obj.sweatFirst, 0, 10_000, DEFAULT_CONFIG.sweatFirst),
    sweatFirstCount: intIn(obj.sweatFirstCount, 0, 1000, DEFAULT_CONFIG.sweatFirstCount),
    sweatRest: intIn(obj.sweatRest, 0, 10_000, DEFAULT_CONFIG.sweatRest),
    sweatTogether: intIn(obj.sweatTogether, 0, 10_000, DEFAULT_CONFIG.sweatTogether),
  };
}

// ── 日期 ─────────────────────────────────────────────────────────────────────

const DAY_MS = 86_400_000;

/** 时差的合法范围(分钟),与 rules 一致。 */
export function clampOffset(utcOffsetMinutes: number): number {
  return Math.max(-840, Math.min(840, Math.trunc(utcOffsetMinutes)));
}

/** 某一刻在时差 [utcOffsetMinutes] 下的当地日期。 */
export function localDateOf(at: Date, utcOffsetMinutes: number): string {
  return new Date(at.getTime() + clampOffset(utcOffsetMinutes) * 60_000).toISOString().slice(0, 10);
}

function dateMs(date: string): number {
  return Date.parse(`${date}T00:00:00Z`);
}

export function addDays(date: string, days: number): string {
  return new Date(dateMs(date) + days * DAY_MS).toISOString().slice(0, 10);
}

/** [date] 所在那一周的第一天。 */
export function weekStartOf(date: string, weekStartsOn: number): string {
  const dayOfWeek = new Date(dateMs(date)).getUTCDay() || 7; // 1 = 周一 … 7 = 周日
  return addDays(date, -((dayOfWeek - weekStartsOn + 7) % 7));
}

/** `YYYY-MM-DD` → 月份文档的 id 部分 `YYYY-MM` 与日 `D`(不补零)。 */
export function monthIdOf(date: string): string {
  return date.slice(0, 7);
}

export function dayKeyOf(date: string): string {
  return String(Number(date.slice(8, 10)));
}

// ── 形状 ─────────────────────────────────────────────────────────────────────

/** 一条运动记录里汇总要用的部分。 */
export interface SessionInput {
  sessionId: string;
  templateId: string;
  /** 卡的类型(力量 / 有氧 / …),记录里的 `actionKey`。 */
  actionKey: string;
  completedAt: Date;
  /** 完成时设备的时差;旧记录没有。 */
  utcOffsetMinutes: number | null;
  /** 一起做:完成时房间里有别人也在做,或这张是跟着别人做的。 */
  together: boolean;
}

export interface StreakState {
  /** 连续算数的周数(截至最近活跃的那一周)。 */
  current: number;
  /** 达到过的最长连续周数,只增不减。 */
  longest: number;
  /** 算数需要的天数(写给客户端显示)。 */
  target: number;
  /** `current` 里最近的那一周的第一天;current 为 0 时是 null。 */
  latestQualifiedWeek: string | null;
  /** 到这一天(含)为止连胜还在;过了就断了。current 为 0 时是 null。 */
  aliveThrough: string | null;
}

/** 最近活跃的那一周。 */
export interface PeriodState {
  start: string;
  end: string;
  days: number;
  target: number;
  qualified: boolean;
}

export interface SummaryState {
  schemaVersion: number;
  weekStartsOn: number;
  utcOffsetMinutes: number;
  totalCards: number;
  countedCards: number;
  togetherCards: number;
  growthPoints: number;
  /** 靠做卡挣到的汗滴累计(不含房间奖励,不扣花掉的;那两项在 `stats/wallet`)。 */
  sweatEarned: number;
  typeCounts: Record<string, number>;
  activeDays: number;
  firstActiveDate: string | null;
  lastActiveDate: string | null;
  /** 周的第一天 → 那一周出过牌的天数。 */
  weekDays: Record<string, number>;
  streak: StreakState;
  period: PeriodState | null;
  recentSessionIds: string[];
}

/** 一个月里每天完成几张:日(不补零)→ 张数。 */
export type MonthDays = Record<string, number>;

export interface CardStat {
  templateId: string;
  total: number;
  /** 计入奖励的次数(熟练度用)。 */
  counted: number;
  together: number;
  firstAt: Date;
  lastAt: Date;
}

export function emptySummary(config: SummaryConfig, utcOffsetMinutes = 0): SummaryState {
  return {
    schemaVersion: SCHEMA_VERSION,
    weekStartsOn: config.weekStartsOn,
    utcOffsetMinutes: clampOffset(utcOffsetMinutes),
    totalCards: 0,
    countedCards: 0,
    togetherCards: 0,
    growthPoints: 0,
    sweatEarned: 0,
    typeCounts: {},
    activeDays: 0,
    firstActiveDate: null,
    lastActiveDate: null,
    weekDays: {},
    streak: {
      current: 0,
      longest: 0,
      target: config.activeDaysPerWeek,
      latestQualifiedWeek: null,
      aliveThrough: null,
    },
    period: null,
    recentSessionIds: [],
  };
}

// ── 解析 ─────────────────────────────────────────────────────────────────────

const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;

function count(value: unknown): number {
  return typeof value === 'number' && Number.isFinite(value) && value >= 0 ? Math.trunc(value) : 0;
}

function dateOrNull(value: unknown): string | null {
  return typeof value === 'string' && DATE_RE.test(value) ? value : null;
}

function countMap(value: unknown, keyOk: (key: string) => boolean): Record<string, number> {
  const result: Record<string, number> = {};
  if (typeof value !== 'object' || value === null || Array.isArray(value)) return result;
  for (const [key, v] of Object.entries(value as Record<string, unknown>)) {
    const n = count(v);
    if (keyOk(key) && n > 0) result[key] = n;
  }
  return result;
}

/**
 * 汇总文档 → 状态。不存在、不是当前形状版本 → null(需要重建)。
 * 单个字段坏了按 0 / 空处理,不抛。
 */
export function parseSummary(data: Record<string, unknown> | undefined | null): SummaryState | null {
  if (!data || data.schemaVersion !== SCHEMA_VERSION) return null;
  const weekStartsOn = data.weekStartsOn;
  if (typeof weekStartsOn !== 'number' || !Number.isInteger(weekStartsOn) || weekStartsOn < 1 || weekStartsOn > 7) {
    return null;
  }
  const streakRaw = (typeof data.streak === 'object' && data.streak !== null ? data.streak : {}) as Record<string, unknown>;
  const periodRaw = (typeof data.period === 'object' && data.period !== null ? data.period : null) as Record<string, unknown> | null;
  const periodStart = dateOrNull(periodRaw?.start);
  const periodEnd = dateOrNull(periodRaw?.end);
  const recent = Array.isArray(data.recentSessionIds)
    ? data.recentSessionIds.filter((v): v is string => typeof v === 'string')
    : [];
  return {
    schemaVersion: SCHEMA_VERSION,
    weekStartsOn,
    utcOffsetMinutes: typeof data.utcOffsetMinutes === 'number' ? clampOffset(data.utcOffsetMinutes) : 0,
    totalCards: count(data.totalCards),
    countedCards: count(data.countedCards),
    togetherCards: count(data.togetherCards),
    growthPoints: count(data.growthPoints),
    sweatEarned: count(data.sweatEarned),
    typeCounts: countMap(data.typeCounts, (key) => key !== ''),
    activeDays: count(data.activeDays),
    firstActiveDate: dateOrNull(data.firstActiveDate),
    lastActiveDate: dateOrNull(data.lastActiveDate),
    weekDays: countMap(data.weekDays, (key) => DATE_RE.test(key)),
    streak: {
      current: count(streakRaw.current),
      longest: count(streakRaw.longest),
      target: count(streakRaw.target),
      latestQualifiedWeek: dateOrNull(streakRaw.latestQualifiedWeek),
      aliveThrough: dateOrNull(streakRaw.aliveThrough),
    },
    period:
      periodRaw && periodStart && periodEnd
        ? {
            start: periodStart,
            end: periodEnd,
            days: count(periodRaw.days),
            target: count(periodRaw.target),
            qualified: periodRaw.qualified === true,
          }
        : null,
    recentSessionIds: recent,
  };
}

/** 月份文档的 `days` → 每天张数。 */
export function parseMonthDays(data: Record<string, unknown> | undefined | null): MonthDays {
  return countMap(data?.days, (key) => /^([1-9]|[12]\d|3[01])$/.test(key));
}

/**
 * 运动记录文档 → 汇总要用的部分。[completedAt] 由 handler 从 Timestamp 转好传入。
 * 缺必需字段 → null(这条不计)。
 */
export function parseSession(
  sessionId: string,
  data: Record<string, unknown>,
  completedAt: Date | null,
): SessionInput | null {
  const templateId = typeof data.templateId === 'string' ? data.templateId.trim() : '';
  if (!completedAt || templateId === '' || data.status !== 'completed') return null;
  const offset = data.utcOffsetMinutes;
  const followed = typeof data.followedUid === 'string' && data.followedUid.trim() !== '';
  return {
    sessionId,
    templateId,
    actionKey: typeof data.actionKey === 'string' ? data.actionKey.trim() : '',
    completedAt,
    utcOffsetMinutes: typeof offset === 'number' && Number.isFinite(offset) ? clampOffset(offset) : null,
    together: data.othersExercising === true || followed,
  };
}

/** 类型作为 map 的键:空的归到 other,去掉会被当成路径的字符。 */
export function typeKeyOf(actionKey: string): string {
  const cleaned = actionKey.replace(/[.\/\[\]*`~]/g, '_').slice(0, 32);
  return cleaned === '' ? 'other' : cleaned;
}

/** 能不能给这张卡记次数(卡 id 要能当文档 id)。 */
export function isCardStatId(templateId: string): boolean {
  return (
    templateId !== '' &&
    templateId.length <= 200 &&
    !templateId.includes('/') &&
    templateId !== '.' &&
    templateId !== '..' &&
    !/^__.*__$/.test(templateId)
  );
}

// ── 连胜 ─────────────────────────────────────────────────────────────────────

/**
 * 由每周活跃天数算连胜与最近活跃那一周的进度(design.md §4)。
 * [lastActiveDate] 为 null(还没有任何记录)时连胜为 0、没有 period。
 */
export function computeStreak(params: {
  weekDays: Record<string, number>;
  lastActiveDate: string | null;
  config: SummaryConfig;
  previousLongest: number;
}): { streak: StreakState; period: PeriodState | null } {
  const { weekDays, lastActiveDate, config, previousLongest } = params;
  const target = config.activeDaysPerWeek;
  const qualified = (week: string) => (weekDays[week] ?? 0) >= target;

  if (!lastActiveDate) {
    return {
      streak: { current: 0, longest: previousLongest, target, latestQualifiedWeek: null, aliveThrough: null },
      period: null,
    };
  }

  const anchorWeek = weekStartOf(lastActiveDate, config.weekStartsOn);
  // 最近活跃的那一周自己还没算数时,从它的前一周开始数:本周还在进行中,不算断。
  const previousWeek = addDays(anchorWeek, -7);
  const start = qualified(anchorWeek) ? anchorWeek : qualified(previousWeek) ? previousWeek : null;
  let current = 0;
  for (let week = start; week !== null && qualified(week); week = addDays(week, -7)) {
    current++;
  }

  // 窗口内最长的一段连续算数的周。
  let longestRun = 0;
  let run = 0;
  let previous: string | null = null;
  for (const week of Object.keys(weekDays).sort()) {
    if (!qualified(week)) {
      run = 0;
    } else {
      run = previous !== null && addDays(previous, 7) === week && run > 0 ? run + 1 : 1;
    }
    longestRun = Math.max(longestRun, run);
    previous = week;
  }

  return {
    streak: {
      current,
      longest: Math.max(previousLongest, longestRun, current),
      target,
      latestQualifiedWeek: start,
      aliveThrough: start === null ? null : addDays(start, 13),
    },
    period: {
      start: anchorWeek,
      end: addDays(anchorWeek, 6),
      days: weekDays[anchorWeek] ?? 0,
      target,
      qualified: qualified(anchorWeek),
    },
  };
}

/** 只留最近 [WEEKS_KEPT] 周;正在进行的连胜整段保留。 */
function pruneWeekDays(
  weekDays: Record<string, number>,
  anchorWeek: string,
  streak: StreakState,
): Record<string, number> {
  let cutoff = addDays(anchorWeek, -7 * (WEEKS_KEPT - 1));
  if (streak.latestQualifiedWeek !== null && streak.current > 0) {
    const streakStart = addDays(streak.latestQualifiedWeek, -7 * (streak.current - 1));
    if (streakStart < cutoff) cutoff = streakStart;
  }
  const result: Record<string, number> = {};
  for (const [week, days] of Object.entries(weekDays)) {
    if (week >= cutoff) result[week] = days;
  }
  return result;
}

// ── 折叠 ─────────────────────────────────────────────────────────────────────

export interface ApplyResult {
  summary: SummaryState;
  /** 这条记录的当地日期。 */
  localDate: string;
  monthId: string;
  /** 更新后的那个月。 */
  monthDays: MonthDays;
  /** 更新后的这张卡的次数;卡 id 不能当文档 id 时为 null。 */
  cardStat: CardStat | null;
  /** 这张卡有没有计入奖励(当天前 N 张)。 */
  counted: boolean;
  /** 是不是这一天的第一张。 */
  newActiveDay: boolean;
  /** 这张卡挣到的汗滴。 */
  sweat: number;
}

/** 当天已经做过 [doneThatDay] 张时,再做一张挣多少汗滴。 */
export function sweatOfCard(doneThatDay: number, together: boolean, config: SummaryConfig): number {
  if (doneThatDay >= config.dailyRewardCap) return 0;
  const base = doneThatDay < config.sweatFirstCount ? config.sweatFirst : config.sweatRest;
  return base + (together ? config.sweatTogether : 0);
}

/**
 * 把一条运动记录折叠进汇总。纯函数:不改入参。
 * [monthDays] 是这条记录当地日期所在月份的现状,[cardStat] 是这张卡的现状(没有为 null)。
 * 去重(同一条记录不折叠两次)由调用方保证,这里只把 id 记进 recentSessionIds。
 */
export function applySession(params: {
  summary: SummaryState;
  monthDays: MonthDays;
  cardStat: CardStat | null;
  session: SessionInput;
  config: SummaryConfig;
}): ApplyResult {
  const { summary, session, config } = params;
  const offset = session.utcOffsetMinutes ?? summary.utcOffsetMinutes;
  const localDate = localDateOf(session.completedAt, offset);
  const monthId = monthIdOf(localDate);
  const dayKey = dayKeyOf(localDate);

  const doneThatDay = params.monthDays[dayKey] ?? 0;
  const newActiveDay = doneThatDay === 0;
  const counted = doneThatDay < config.dailyRewardCap;
  const together = counted && session.together;
  const sweat = sweatOfCard(doneThatDay, session.together, config);
  const monthDays: MonthDays = { ...params.monthDays, [dayKey]: doneThatDay + 1 };

  const week = weekStartOf(localDate, config.weekStartsOn);
  const weekDays = newActiveDay
    ? { ...summary.weekDays, [week]: (summary.weekDays[week] ?? 0) + 1 }
    : summary.weekDays;
  const lastActiveDate =
    summary.lastActiveDate === null || localDate > summary.lastActiveDate ? localDate : summary.lastActiveDate;
  const firstActiveDate =
    summary.firstActiveDate === null || localDate < summary.firstActiveDate ? localDate : summary.firstActiveDate;

  const { streak, period } = computeStreak({
    weekDays,
    lastActiveDate,
    config,
    previousLongest: summary.streak.longest,
  });

  const typeKey = typeKeyOf(session.actionKey);
  const next: SummaryState = {
    schemaVersion: SCHEMA_VERSION,
    weekStartsOn: config.weekStartsOn,
    utcOffsetMinutes: offset,
    totalCards: summary.totalCards + 1,
    countedCards: summary.countedCards + (counted ? 1 : 0),
    togetherCards: summary.togetherCards + (together ? 1 : 0),
    growthPoints: summary.growthPoints + (counted ? 1 : 0) + (together ? config.togetherBonus : 0),
    sweatEarned: summary.sweatEarned + sweat,
    typeCounts: { ...summary.typeCounts, [typeKey]: (summary.typeCounts[typeKey] ?? 0) + 1 },
    activeDays: summary.activeDays + (newActiveDay ? 1 : 0),
    firstActiveDate,
    lastActiveDate,
    weekDays: pruneWeekDays(weekDays, weekStartOf(lastActiveDate, config.weekStartsOn), streak),
    streak,
    period,
    recentSessionIds: [...summary.recentSessionIds.filter((id) => id !== session.sessionId), session.sessionId].slice(
      -RECENT_SESSION_IDS,
    ),
  };

  const previousStat = params.cardStat;
  const cardStat: CardStat | null = isCardStatId(session.templateId)
    ? {
        templateId: session.templateId,
        total: (previousStat?.total ?? 0) + 1,
        counted: (previousStat?.counted ?? 0) + (counted ? 1 : 0),
        together: (previousStat?.together ?? 0) + (together ? 1 : 0),
        firstAt:
          previousStat && previousStat.firstAt.getTime() <= session.completedAt.getTime()
            ? previousStat.firstAt
            : session.completedAt,
        lastAt:
          previousStat && previousStat.lastAt.getTime() >= session.completedAt.getTime()
            ? previousStat.lastAt
            : session.completedAt,
      }
    : null;

  return { summary: next, localDate, monthId, monthDays, cardStat, counted, newActiveDay, sweat };
}

export interface RebuildResult {
  summary: SummaryState;
  /** `YYYY-MM` → 那个月每天的张数。 */
  months: Record<string, MonthDays>;
  /** 卡 id → 次数。 */
  cardStats: Record<string, CardStat>;
}

/**
 * 从全部运动记录从头算一遍(汇总不存在、形状版本旧、周的起始日变了)。
 *
 * [sessions] 顺序不限(这里按完成时间排);[idsByCreateTime] 是这些记录按**写入时间**
 * 从早到晚的 id——去重名单取其中最新的,所以和重建同时到达的记录不会被再算一次。
 * [fallbackOffset]:没带时差的旧记录用它。
 * 成长点与最长连胜只增不减:取 [previous] 里已有的与重算结果的较大者。
 */
export function rebuildSummary(params: {
  sessions: SessionInput[];
  idsByCreateTime: string[];
  config: SummaryConfig;
  fallbackOffset: number;
  previous?: { growthPoints: number; longest: number; sweatEarned?: number } | null;
}): RebuildResult {
  const { config } = params;
  const ordered = [...params.sessions].sort(
    (a, b) => a.completedAt.getTime() - b.completedAt.getTime() || a.sessionId.localeCompare(b.sessionId),
  );
  let summary = emptySummary(config, params.fallbackOffset);
  const months: Record<string, MonthDays> = {};
  const cardStats: Record<string, CardStat> = {};
  const seen = new Set<string>();
  for (const session of ordered) {
    if (seen.has(session.sessionId)) continue;
    seen.add(session.sessionId);
    const offset = session.utcOffsetMinutes ?? summary.utcOffsetMinutes;
    const monthId = monthIdOf(localDateOf(session.completedAt, offset));
    const result = applySession({
      summary,
      monthDays: months[monthId] ?? {},
      cardStat: cardStats[session.templateId] ?? null,
      session,
      config,
    });
    summary = result.summary;
    months[result.monthId] = result.monthDays;
    if (result.cardStat) cardStats[session.templateId] = result.cardStat;
  }
  const previous = params.previous;
  const longest = Math.max(summary.streak.longest, previous?.longest ?? 0);
  return {
    summary: {
      ...summary,
      growthPoints: Math.max(summary.growthPoints, previous?.growthPoints ?? 0),
      // 挣到的汗滴只增不减:花掉的记在钱包里,重建不能让余额变成负数。
      sweatEarned: Math.max(summary.sweatEarned, previous?.sweatEarned ?? 0),
      streak: { ...summary.streak, longest },
      recentSessionIds: params.idsByCreateTime.filter((id) => seen.has(id)).slice(-RECENT_SESSION_IDS),
    },
    months,
    cardStats,
  };
}
