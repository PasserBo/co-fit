/**
 * 个人运动汇总:`users/{uid}/sessions/{sessionId}` 创建时触发。
 * 规格:docs/spec/changes/add-workout-streak/specs/
 * 设计:docs/spec/changes/add-workout-streak/design.md
 */
import { DocumentReference, FieldValue, Timestamp, Transaction, getFirestore } from 'firebase-admin/firestore';
import { logger } from 'firebase-functions';

import { serverConfigLoader } from '../shared/server_config';
import {
  CONFIG_PARAM_KEY,
  CardStat,
  MonthDays,
  SessionInput,
  SummaryConfig,
  SummaryState,
  applySession,
  isCardStatId,
  localDateOf,
  monthIdOf,
  parseConfig,
  parseMonthDays,
  parseSession,
  parseSummary,
  rebuildSummary,
} from './logic';

const loadConfig = serverConfigLoader(CONFIG_PARAM_KEY, parseConfig);

export type SummaryOutcome = 'applied' | 'rebuilt' | 'duplicate' | 'skipped';

function toDate(value: unknown): Date | null {
  return value instanceof Timestamp ? value.toDate() : null;
}

function summaryDoc(summary: SummaryState): Record<string, unknown> {
  return { ...summary, updatedAt: FieldValue.serverTimestamp() };
}

function monthDoc(monthId: string, days: MonthDays): Record<string, unknown> {
  return { month: monthId, days, updatedAt: FieldValue.serverTimestamp() };
}

function cardStatDoc(stat: CardStat): Record<string, unknown> {
  return {
    templateId: stat.templateId,
    total: stat.total,
    counted: stat.counted,
    together: stat.together,
    firstAt: Timestamp.fromDate(stat.firstAt),
    lastAt: Timestamp.fromDate(stat.lastAt),
    updatedAt: FieldValue.serverTimestamp(),
  };
}

function parseCardStat(templateId: string, data: Record<string, unknown> | undefined): CardStat | null {
  if (!data) return null;
  const firstAt = toDate(data.firstAt);
  const lastAt = toDate(data.lastAt);
  if (!firstAt || !lastAt) return null;
  const n = (v: unknown) => (typeof v === 'number' && Number.isFinite(v) && v >= 0 ? Math.trunc(v) : 0);
  return {
    templateId,
    total: n(data.total),
    counted: n(data.counted),
    together: n(data.together),
    firstAt,
    lastAt,
  };
}

/** 没带时差的旧记录:用最近登记的设备的时差;没有设备信息时是 null。 */
async function latestDeviceOffset(tx: Transaction, userRef: DocumentReference): Promise<number | null> {
  const devices = await tx.get(userRef.collection('devices'));
  let best: { offset: number; at: number } | null = null;
  for (const doc of devices.docs) {
    const offset = doc.get('utcOffsetMinutes');
    const at = toDate(doc.get('updatedAt'))?.getTime() ?? 0;
    if (typeof offset === 'number' && Number.isFinite(offset) && (best === null || at > best.at)) {
      best = { offset, at };
    }
  }
  return best?.offset ?? null;
}

/**
 * 把一条新写入的运动记录折叠进汇总;必要时从全部记录重建。
 * 事务保证:同一条记录不会被算两次(recentSessionIds),并发的重建与增量互不丢数。
 * [config] 只给测试用;线上读 Remote Config 服务端模板。
 */
export async function handleSessionCreated(params: {
  userId: string;
  sessionId: string;
  data: Record<string, unknown>;
  config?: SummaryConfig;
}): Promise<SummaryOutcome> {
  const { userId, sessionId, data } = params;
  const config = params.config ?? (await loadConfig());
  const session = parseSession(sessionId, data, toDate(data.completedAt));
  if (!session) {
    logger.warn('workout_summary: malformed session', { userId, sessionId });
    return 'skipped';
  }

  const db = getFirestore();
  const userRef = db.collection('users').doc(userId);
  const statsRef = userRef.collection('stats');
  const summaryRef = statsRef.doc('summary');
  const cardStatsRef = userRef.collection('card_stats');

  return db.runTransaction(async (tx) => {
    const [userSnap, summarySnap] = await tx.getAll(userRef, summaryRef);
    // 账号已删:晚到的记录不能把汇总又建出来。
    if (!userSnap.exists) return 'skipped';

    const raw = summarySnap.data() as Record<string, unknown> | undefined;
    const existing = parseSummary(raw);

    if (!existing || existing.weekStartsOn !== config.weekStartsOn) {
      const sessionsSnap = await tx.get(userRef.collection('sessions'));
      const storedOffset = typeof raw?.utcOffsetMinutes === 'number' ? raw.utcOffsetMinutes : null;
      const fallbackOffset =
        session.utcOffsetMinutes ?? storedOffset ?? (await latestDeviceOffset(tx, userRef)) ?? 0;
      const inputs: SessionInput[] = [];
      for (const doc of sessionsSnap.docs) {
        const input = parseSession(doc.id, doc.data(), toDate(doc.get('completedAt')));
        if (input) inputs.push(input);
      }
      const idsByCreateTime = [...sessionsSnap.docs]
        .sort(
          (a, b) =>
            a.createTime.seconds - b.createTime.seconds || a.createTime.nanoseconds - b.createTime.nanoseconds,
        )
        .map((doc) => doc.id);
      const streakRaw = (typeof raw?.streak === 'object' && raw.streak !== null ? raw.streak : {}) as Record<
        string,
        unknown
      >;
      const result = rebuildSummary({
        sessions: inputs,
        idsByCreateTime,
        config,
        fallbackOffset,
        previous: {
          growthPoints: typeof raw?.growthPoints === 'number' ? raw.growthPoints : 0,
          longest: typeof streakRaw.longest === 'number' ? streakRaw.longest : 0,
          sweatEarned: typeof raw?.sweatEarned === 'number' ? raw.sweatEarned : 0,
        },
      });
      tx.set(summaryRef, summaryDoc(result.summary));
      for (const [monthId, days] of Object.entries(result.months)) {
        tx.set(statsRef.doc(`month_${monthId}`), monthDoc(monthId, days));
      }
      for (const stat of Object.values(result.cardStats)) {
        tx.set(cardStatsRef.doc(stat.templateId), cardStatDoc(stat));
      }
      logger.info('workout_summary: rebuilt', { userId, sessions: inputs.length });
      return 'rebuilt';
    }

    if (existing.recentSessionIds.includes(sessionId)) return 'duplicate';

    const offset = session.utcOffsetMinutes ?? existing.utcOffsetMinutes;
    const monthRef = statsRef.doc(`month_${monthIdOf(localDateOf(session.completedAt, offset))}`);
    const cardRef = isCardStatId(session.templateId) ? cardStatsRef.doc(session.templateId) : null;
    const [monthSnap, cardSnap] = await tx.getAll(...(cardRef ? [monthRef, cardRef] : [monthRef]));

    const result = applySession({
      summary: existing,
      monthDays: parseMonthDays(monthSnap.data()),
      cardStat: cardSnap ? parseCardStat(session.templateId, cardSnap.data()) : null,
      session,
      config,
    });
    tx.set(summaryRef, summaryDoc(result.summary));
    tx.set(monthRef, monthDoc(result.monthId, result.monthDays));
    if (cardRef && result.cardStat) {
      tx.set(cardRef, cardStatDoc(result.cardStat));
    }
    return 'applied';
  });
}
