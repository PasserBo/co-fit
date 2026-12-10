/** 个人运动汇总的纯逻辑(change add-workout-streak)。 */
import {
  DEFAULT_CONFIG,
  RECENT_SESSION_IDS,
  SCHEMA_VERSION,
  SessionInput,
  SummaryState,
  WEEKS_KEPT,
  addDays,
  applySession,
  computeStreak,
  emptySummary,
  isCardStatId,
  localDateOf,
  parseConfig,
  parseMonthDays,
  parseSession,
  parseSummary,
  rebuildSummary,
  typeKeyOf,
  weekStartOf,
} from '../src/workout_summary/logic';

const config = DEFAULT_CONFIG;

let seq = 0;
/** 当地日期 [date](时差 0)中午完成的一张卡。 */
function card(date: string, overrides: Partial<SessionInput> = {}): SessionInput {
  seq++;
  return {
    sessionId: `s${seq}`,
    templateId: 'squat',
    actionKey: 'strength',
    completedAt: new Date(`${date}T12:00:00Z`),
    utcOffsetMinutes: 0,
    together: false,
    ...overrides,
  };
}

/** 依次折叠,月份与卡的现状由测试自己维护。 */
function fold(sessions: SessionInput[], start?: SummaryState, cfg = config) {
  let summary = start ?? emptySummary(cfg);
  const months: Record<string, Record<string, number>> = {};
  const lastResults = [];
  for (const session of sessions) {
    const monthId = localDateOf(session.completedAt, session.utcOffsetMinutes ?? summary.utcOffsetMinutes).slice(0, 7);
    const result = applySession({
      summary,
      monthDays: months[monthId] ?? {},
      cardStat: null,
      session,
      config: cfg,
    });
    summary = result.summary;
    months[monthId] = result.monthDays;
    lastResults.push(result);
  }
  return { summary, months, results: lastResults };
}

describe('配置', () => {
  it('空、坏 JSON、不是对象 → 默认值', () => {
    expect(parseConfig('')).toEqual(DEFAULT_CONFIG);
    expect(parseConfig(null)).toEqual(DEFAULT_CONFIG);
    expect(parseConfig('{oops')).toEqual(DEFAULT_CONFIG);
    expect(parseConfig('[1]')).toEqual(DEFAULT_CONFIG);
  });
  it('单个字段越界或类型不对只回退那个字段', () => {
    expect(parseConfig('{"dailyRewardCap": 5, "activeDaysPerWeek": 9, "weekStartsOn": "1", "togetherBonus": 2}')).toEqual({
      ...DEFAULT_CONFIG,
      dailyRewardCap: 5,
      togetherBonus: 2,
      activeDaysPerWeek: DEFAULT_CONFIG.activeDaysPerWeek,
      weekStartsOn: DEFAULT_CONFIG.weekStartsOn,
    });
  });
});

describe('日期', () => {
  it('当地日期按时差算', () => {
    const at = new Date('2026-12-06T15:30:00Z');
    expect(localDateOf(at, 0)).toBe('2026-12-06');
    expect(localDateOf(at, 540)).toBe('2026-12-07'); // 东京 0:30
    expect(localDateOf(new Date('2026-12-07T03:00:00Z'), -300)).toBe('2026-12-06'); // 纽约 22:00
  });
  it('时差越界时夹到合法范围', () => {
    expect(localDateOf(new Date('2026-12-06T12:00:00Z'), 99999)).toBe('2026-12-07');
  });
  it('一周的第一天:周一开始', () => {
    expect(weekStartOf('2026-12-07', 1)).toBe('2026-12-07'); // 周一
    expect(weekStartOf('2026-12-13', 1)).toBe('2026-12-07'); // 周日
    expect(weekStartOf('2026-12-14', 1)).toBe('2026-12-14');
  });
  it('一周的第一天:周日开始', () => {
    expect(weekStartOf('2026-12-13', 7)).toBe('2026-12-13');
    expect(weekStartOf('2026-12-12', 7)).toBe('2026-12-06');
  });
  it('跨月跨年', () => {
    expect(addDays('2026-12-31', 1)).toBe('2027-01-01');
    expect(weekStartOf('2027-01-01', 1)).toBe('2026-12-28');
  });
});

describe('解析', () => {
  it('运动记录:缺完成时间、卡 id、不是 completed → 不计', () => {
    const at = new Date('2026-12-07T12:00:00Z');
    expect(parseSession('s', { templateId: 'squat', status: 'completed' }, null)).toBeNull();
    expect(parseSession('s', { templateId: ' ', status: 'completed' }, at)).toBeNull();
    expect(parseSession('s', { templateId: 'squat', status: 'aborted' }, at)).toBeNull();
  });
  it('运动记录:一起做 = 房间里有人在做,或跟着别人做', () => {
    const at = new Date('2026-12-07T12:00:00Z');
    const base = { templateId: 'squat', status: 'completed', actionKey: 'strength' };
    expect(parseSession('s', base, at)).toMatchObject({ together: false, utcOffsetMinutes: null });
    expect(parseSession('s', { ...base, othersExercising: true }, at)?.together).toBe(true);
    expect(parseSession('s', { ...base, followedUid: 'zhou' }, at)?.together).toBe(true);
    expect(parseSession('s', { ...base, followedUid: ' ' }, at)?.together).toBe(false);
    expect(parseSession('s', { ...base, utcOffsetMinutes: 540 }, at)?.utcOffsetMinutes).toBe(540);
  });
  it('汇总:不存在或形状版本不同 → null', () => {
    expect(parseSummary(undefined)).toBeNull();
    expect(parseSummary({ schemaVersion: SCHEMA_VERSION + 1, weekStartsOn: 1 })).toBeNull();
    expect(parseSummary({ schemaVersion: SCHEMA_VERSION, weekStartsOn: 9 })).toBeNull();
  });
  it('汇总:坏字段按 0 / 空处理', () => {
    const parsed = parseSummary({
      schemaVersion: SCHEMA_VERSION,
      weekStartsOn: 1,
      totalCards: 'many',
      weekDays: { '2026-12-07': 2, bad: 3, '2026-11-30': -1 },
      streak: { current: 2, longest: 'x' },
      recentSessionIds: ['a', 1, 'b'],
    });
    expect(parsed).toMatchObject({
      totalCards: 0,
      weekDays: { '2026-12-07': 2 },
      streak: { current: 2, longest: 0 },
      recentSessionIds: ['a', 'b'],
      period: null,
    });
  });
  it('折叠的结果写出去再读回来不变', () => {
    const { summary } = fold([card('2026-12-07'), card('2026-12-08', { together: true })]);
    expect(parseSummary(JSON.parse(JSON.stringify(summary)))).toEqual(summary);
  });
  it('月份文档只认 1–31', () => {
    expect(parseMonthDays({ days: { '1': 2, '31': 1, '32': 5, '01': 3, x: 1 } })).toEqual({ '1': 2, '31': 1 });
    expect(parseMonthDays(undefined)).toEqual({});
  });
  it('类型键与卡 id', () => {
    expect(typeKeyOf('strength')).toBe('strength');
    expect(typeKeyOf('')).toBe('other');
    expect(typeKeyOf('a.b/c')).toBe('a_b_c');
    expect(isCardStatId('squat')).toBe(true);
    expect(isCardStatId('a/b')).toBe(false);
    expect(isCardStatId('..')).toBe(false);
    expect(isCardStatId('__x__')).toBe(false);
  });
});

describe('折叠一条记录', () => {
  it('第一张:活跃天、周、月份、成长点、类型', () => {
    const { summary, months, results } = fold([card('2026-12-07')]);
    expect(summary).toMatchObject({
      totalCards: 1,
      countedCards: 1,
      togetherCards: 0,
      growthPoints: 1,
      typeCounts: { strength: 1 },
      activeDays: 1,
      firstActiveDate: '2026-12-07',
      lastActiveDate: '2026-12-07',
      weekDays: { '2026-12-07': 1 },
    });
    expect(months['2026-12']).toEqual({ '7': 1 });
    expect(results[0]).toMatchObject({ counted: true, newActiveDay: true, localDate: '2026-12-07' });
  });
  it('一起做的卡多一个成长点', () => {
    const { summary } = fold([card('2026-12-07', { together: true }), card('2026-12-07')]);
    expect(summary).toMatchObject({ countedCards: 2, togetherCards: 1, growthPoints: 3 });
  });
  it('同一天做很多张只算一个活跃日', () => {
    const { summary } = fold([card('2026-12-07'), card('2026-12-07'), card('2026-12-07')]);
    expect(summary).toMatchObject({ totalCards: 3, activeDays: 1, weekDays: { '2026-12-07': 1 } });
  });
  it('每天只有前 N 张计入奖励,之后的照常记张数', () => {
    const cfg = { ...config, dailyRewardCap: 2 };
    const { summary, months, results } = fold(
      [card('2026-12-07'), card('2026-12-07', { together: true }), card('2026-12-07', { together: true })],
      undefined,
      cfg,
    );
    expect(summary).toMatchObject({ totalCards: 3, countedCards: 2, togetherCards: 1, growthPoints: 3 });
    expect(months['2026-12']).toEqual({ '7': 3 });
    expect(results.map((r) => r.counted)).toEqual([true, true, false]);
  });
  it('第二天上限重新算', () => {
    const cfg = { ...config, dailyRewardCap: 1 };
    const { summary } = fold([card('2026-12-07'), card('2026-12-07'), card('2026-12-08')], undefined, cfg);
    expect(summary).toMatchObject({ totalCards: 3, countedCards: 2 });
  });
  it('跨零点完成的卡按当地日期算', () => {
    // 东京周一 0:03 完成 = UTC 周日 15:03
    const { summary } = fold([card('x', { completedAt: new Date('2026-12-13T15:03:00Z'), utcOffsetMinutes: 540 })]);
    expect(summary.lastActiveDate).toBe('2026-12-14');
    expect(summary.weekDays).toEqual({ '2026-12-14': 1 });
  });
  it('没带时差的记录沿用上一次的时差', () => {
    const first = card('x', { completedAt: new Date('2026-12-07T12:00:00Z'), utcOffsetMinutes: 540 });
    const second = card('x', { completedAt: new Date('2026-12-07T16:00:00Z'), utcOffsetMinutes: null });
    const { summary } = fold([first, second]);
    expect(summary.utcOffsetMinutes).toBe(540);
    expect(summary.lastActiveDate).toBe('2026-12-08'); // 东京 1:00
  });
  it('晚到的旧记录(离线补传)算进它自己的那一天', () => {
    const { summary, months } = fold([card('2026-12-09'), card('2026-12-07')]);
    expect(summary).toMatchObject({
      activeDays: 2,
      firstActiveDate: '2026-12-07',
      lastActiveDate: '2026-12-09',
      weekDays: { '2026-12-07': 2 },
    });
    expect(months['2026-12']).toEqual({ '9': 1, '7': 1 });
  });
  it('记住最近处理过的记录,最多 N 条', () => {
    const sessions = Array.from({ length: RECENT_SESSION_IDS + 5 }, () => card('2026-12-07'));
    const { summary } = fold(sessions);
    expect(summary.recentSessionIds).toHaveLength(RECENT_SESSION_IDS);
    expect(summary.recentSessionIds.at(-1)).toBe(sessions.at(-1)!.sessionId);
    expect(summary.recentSessionIds).not.toContain(sessions[0].sessionId);
  });
  it('每张卡的次数:第一次、最近一次、计入与一起做', () => {
    const first = applySession({
      summary: emptySummary(config),
      monthDays: {},
      cardStat: null,
      session: card('2026-12-07', { together: true }),
      config,
    });
    expect(first.cardStat).toMatchObject({ templateId: 'squat', total: 1, counted: 1, together: 1 });
    const second = applySession({
      summary: first.summary,
      monthDays: first.monthDays,
      cardStat: first.cardStat,
      session: card('2026-12-05'),
      config,
    });
    expect(second.cardStat).toMatchObject({ total: 2, counted: 2, together: 1 });
    expect(second.cardStat!.firstAt.toISOString()).toBe('2026-12-05T12:00:00.000Z');
    expect(second.cardStat!.lastAt.toISOString()).toBe('2026-12-07T12:00:00.000Z');
  });
  it('卡 id 不能当文档 id 时不记这张卡的次数,其余照常', () => {
    const result = applySession({
      summary: emptySummary(config),
      monthDays: {},
      cardStat: null,
      session: card('2026-12-07', { templateId: 'a/b' }),
      config,
    });
    expect(result.cardStat).toBeNull();
    expect(result.summary.totalCards).toBe(1);
  });
  it('不改入参', () => {
    const summary = emptySummary(config);
    const monthDays = {};
    applySession({ summary, monthDays, cardStat: null, session: card('2026-12-07'), config });
    expect(summary).toEqual(emptySummary(config));
    expect(monthDays).toEqual({});
  });
});

describe('连胜', () => {
  /** 从 [weekStart] 那周的周一起连续 [days] 天各做一张。 */
  const week = (weekStart: string, days: number) =>
    Array.from({ length: days }, (_, i) => card(addDays(weekStart, i)));

  it('一周里动满 3 天这周算数', () => {
    const two = fold(week('2026-12-07', 2)).summary;
    expect(two.streak).toMatchObject({ current: 0, longest: 0, target: 3, aliveThrough: null });
    expect(two.period).toEqual({ start: '2026-12-07', end: '2026-12-13', days: 2, target: 3, qualified: false });

    const three = fold(week('2026-12-07', 3)).summary;
    expect(three.streak).toEqual({
      current: 1,
      longest: 1,
      target: 3,
      latestQualifiedWeek: '2026-12-07',
      aliveThrough: '2026-12-20',
    });
    expect(three.period).toMatchObject({ days: 3, qualified: true });
  });
  it('连续几周都算数', () => {
    const { summary } = fold([...week('2026-11-23', 3), ...week('2026-11-30', 4), ...week('2026-12-07', 3)]);
    expect(summary.streak).toMatchObject({ current: 3, longest: 3, latestQualifiedWeek: '2026-12-07' });
  });
  it('本周还没算数、上周算数:连胜不变,到本周日为止还在', () => {
    const { summary } = fold([...week('2026-11-30', 3), ...week('2026-12-07', 1)]);
    expect(summary.streak).toMatchObject({
      current: 1,
      latestQualifiedWeek: '2026-11-30',
      aliveThrough: '2026-12-13',
    });
    expect(summary.period).toMatchObject({ start: '2026-12-07', days: 1, qualified: false });
  });
  it('中间有一周没算数:连胜断了,最长保留', () => {
    const { summary } = fold([
      ...week('2026-11-09', 3),
      ...week('2026-11-16', 3),
      ...week('2026-11-23', 1),
      ...week('2026-11-30', 3),
    ]);
    expect(summary.streak).toMatchObject({ current: 1, longest: 2, latestQualifiedWeek: '2026-11-30' });
  });
  it('隔了几周才回来:连胜为 0,最长保留', () => {
    const { summary } = fold([...week('2026-11-02', 3), ...week('2026-11-09', 3), ...week('2026-12-07', 1)]);
    expect(summary.streak).toMatchObject({ current: 0, longest: 2, latestQualifiedWeek: null, aliveThrough: null });
  });
  it('晚到的旧记录补齐了那一周:连胜接上', () => {
    const { summary } = fold([
      ...week('2026-11-23', 3),
      ...week('2026-11-30', 2),
      ...week('2026-12-07', 3),
      card('2026-12-04'), // 11/30 那周的第 3 天,晚到
    ]);
    expect(summary.streak).toMatchObject({ current: 3, longest: 3 });
  });
  it('门槛改了按新门槛从每周天数重算,最长不变小', () => {
    const before = fold([...week('2026-11-30', 3), ...week('2026-12-07', 3)]).summary;
    expect(before.streak.current).toBe(2);
    const stricter = computeStreak({
      weekDays: before.weekDays,
      lastActiveDate: before.lastActiveDate,
      config: { ...config, activeDaysPerWeek: 4 },
      previousLongest: before.streak.longest,
    });
    expect(stricter.streak).toMatchObject({ current: 0, longest: 2, target: 4 });
  });
  it('还没有任何记录', () => {
    expect(computeStreak({ weekDays: {}, lastActiveDate: null, config, previousLongest: 0 })).toEqual({
      streak: { current: 0, longest: 0, target: 3, latestQualifiedWeek: null, aliveThrough: null },
      period: null,
    });
  });
  it('每周天数只留最近一段,但正在进行的连胜整段保留', () => {
    const start = '2024-01-01'; // 周一
    const sessions: SessionInput[] = [];
    // 一周没算数,然后连续算数 WEEKS_KEPT + 6 周
    sessions.push(...week(start, 1));
    for (let i = 1; i <= WEEKS_KEPT + 6; i++) {
      sessions.push(...week(addDays(start, 7 * i), 3));
    }
    const { summary } = fold(sessions);
    expect(summary.streak.current).toBe(WEEKS_KEPT + 6);
    expect(Object.keys(summary.weekDays)).toHaveLength(WEEKS_KEPT + 6);
    expect(summary.weekDays[start]).toBeUndefined();
  });
});

describe('重建', () => {
  it('和逐条折叠的结果一致,顺序无关', () => {
    const sessions = [
      card('2026-11-30'),
      card('2026-12-01', { together: true }),
      card('2026-12-02', { templateId: 'plank', actionKey: 'core' }),
      card('2026-12-07'),
      card('2026-12-07'),
    ];
    const folded = fold(sessions).summary;
    const rebuilt = rebuildSummary({
      sessions: [...sessions].reverse(),
      idsByCreateTime: sessions.map((s) => s.sessionId),
      config,
      fallbackOffset: 0,
    });
    expect(rebuilt.summary).toEqual(folded);
    expect(rebuilt.months).toEqual({ '2026-11': { '30': 1 }, '2026-12': { '1': 1, '2': 1, '7': 2 } });
    expect(rebuilt.cardStats.squat).toMatchObject({ total: 4, counted: 4, together: 1 });
    expect(rebuilt.cardStats.plank).toMatchObject({ total: 1 });
  });
  it('旧记录没带时差:用给的时差', () => {
    const rebuilt = rebuildSummary({
      sessions: [card('x', { completedAt: new Date('2026-12-06T16:00:00Z'), utcOffsetMinutes: null })],
      idsByCreateTime: [],
      config,
      fallbackOffset: 540,
    });
    expect(rebuilt.summary.lastActiveDate).toBe('2026-12-07');
    expect(rebuilt.months).toEqual({ '2026-12': { '7': 1 } });
  });
  it('去重名单取写入时间最新的,而不是完成时间最新的', () => {
    const old = card('2026-11-01'); // 很早完成,但刚刚才写入(离线补传)
    const recent = Array.from({ length: RECENT_SESSION_IDS }, () => card('2026-12-07'));
    const rebuilt = rebuildSummary({
      sessions: [old, ...recent],
      idsByCreateTime: [...recent.map((s) => s.sessionId), old.sessionId],
      config,
      fallbackOffset: 0,
    });
    expect(rebuilt.summary.recentSessionIds).toContain(old.sessionId);
    expect(rebuilt.summary.recentSessionIds).toHaveLength(RECENT_SESSION_IDS);
  });
  it('成长点与最长连胜只增不减', () => {
    const rebuilt = rebuildSummary({
      sessions: [card('2026-12-07')],
      idsByCreateTime: [],
      config,
      fallbackOffset: 0,
      previous: { growthPoints: 50, longest: 9 },
    });
    expect(rebuilt.summary.growthPoints).toBe(50);
    expect(rebuilt.summary.streak.longest).toBe(9);
  });
  it('同一条记录出现两次只算一次', () => {
    const session = card('2026-12-07');
    const rebuilt = rebuildSummary({
      sessions: [session, { ...session }],
      idsByCreateTime: [session.sessionId],
      config,
      fallbackOffset: 0,
    });
    expect(rebuilt.summary.totalCards).toBe(1);
  });
  it('没有任何记录', () => {
    const rebuilt = rebuildSummary({ sessions: [], idsByCreateTime: [], config, fallbackOffset: 0 });
    expect(rebuilt.summary).toEqual(emptySummary(config));
    expect(rebuilt.months).toEqual({});
  });
});
