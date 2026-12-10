/**
 * 房间本周灯串:一条运动记录写入后,在这个人加入的每个房间里点亮一个灯泡,
 * 并在某一段点亮时给本周点过灯的人发汗滴。
 * 规格:docs/spec/changes/add-room-weekly-goal/specs/
 * 设计:docs/spec/changes/add-room-weekly-goal/design.md
 */
import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { logger } from 'firebase-functions';

import { serverConfigLoader } from '../shared/server_config';
import { SessionInput, addDays, clampOffset, localDateOf, weekStartOf } from '../workout_summary/logic';
import {
  ROOM_WEEK_CONFIG_KEY,
  RoomWeekConfig,
  RoomWeekState,
  applyBulb,
  parseRoomWeek,
  parseRoomWeekConfig,
  weekRewardLedgerId,
} from './logic';

const loadConfig = serverConfigLoader(ROOM_WEEK_CONFIG_KEY, parseRoomWeekConfig);

/** 身体色键只认短的小写字母;别的一律当默认(白)。 */
function colorKeyOf(value: unknown): string {
  return typeof value === 'string' && /^[a-z_]{1,24}$/.test(value) ? value : 'white';
}

function weekDoc(week: RoomWeekState): Record<string, unknown> {
  return { ...week, updatedAt: FieldValue.serverTimestamp() };
}

export interface LightOutcome {
  /** 点亮了灯泡的房间。 */
  lit: string[];
  /** 发出的汗滴笔数。 */
  rewards: number;
}

/**
 * 在 [userId] 加入的每个房间里,为这条运动记录点亮一个灯泡。
 * 幂等:同一条记录在同一个房间只点一次(灯泡上记着记录 id),汗滴按流水 id 去重。
 * 每个房间一个事务,互不影响;任何一个失败会抛出(触发器会重试)。
 */
export async function lightRoomBulbs(params: {
  userId: string;
  session: SessionInput;
  config?: RoomWeekConfig;
}): Promise<LightOutcome> {
  const { userId, session } = params;
  const config = params.config ?? (await loadConfig());
  const db = getFirestore();
  const userRef = db.collection('users').doc(userId);

  const [userSnap, membershipsSnap] = await Promise.all([userRef.get(), userRef.collection('memberships').get()]);
  if (!userSnap.exists) return { lit: [], rewards: 0 };
  const avatarConfig = userSnap.get('avatarConfig') as Record<string, unknown> | undefined;
  const color = colorKeyOf(avatarConfig?.bodyColor);
  const roomIds = membershipsSnap.docs
    .map((doc) => doc.id)
    .sort()
    .slice(0, config.maxRooms);

  const outcome: LightOutcome = { lit: [], rewards: 0 };
  for (const roomId of roomIds) {
    const roomRef = db.collection('rooms').doc(roomId);
    const weeksRef = roomRef.collection('weeks');
    const result = await db.runTransaction(async (tx) => {
      const roomSnap = await tx.get(roomRef);
      const members = roomSnap.get('members') as Record<string, unknown> | undefined;
      if (!roomSnap.exists || !members || !(userId in members)) return null;
      const memberIds = Object.keys(members);
      if (memberIds.length > config.maxMembers) return null;

      // 一周按房主的时区切;房主没有汇总(还没做过卡)时用这条记录的时差。
      const ownerId = roomSnap.get('ownerId') as string | undefined;
      let offset = session.utcOffsetMinutes ?? 0;
      if (ownerId && ownerId !== userId) {
        const ownerSummary = await tx.get(db.doc(`users/${ownerId}/stats/summary`));
        const ownerOffset = ownerSummary.get('utcOffsetMinutes');
        if (typeof ownerOffset === 'number' && Number.isFinite(ownerOffset)) offset = ownerOffset;
      }
      offset = clampOffset(offset);

      const localDate = localDateOf(session.completedAt, offset);
      const weekStart = weekStartOf(localDate, config.weekStartsOn);
      const weekRef = weeksRef.doc(weekStart);
      const weekSnap = await tx.get(weekRef);
      const week = parseRoomWeek(weekSnap.data());
      if (week && week.bulbs.some((b) => b.s === session.sessionId)) return null;

      let previous: { weekStart: string; contributors: string[]; goldWeeks: number } | null = null;
      if (!week) {
        const previousSnap = await tx.get(
          weeksRef.where('weekStart', '<', weekStart).orderBy('weekStart', 'desc').limit(1),
        );
        const parsed = previousSnap.empty ? null : parseRoomWeek(previousSnap.docs[0].data());
        if (parsed) {
          previous = {
            weekStart: parsed.weekStart,
            contributors: Object.keys(parsed.contributors),
            goldWeeks: parsed.goldWeeks,
          };
        }
      }

      const applied = applyBulb({
        week,
        previous,
        roomId,
        weekStart,
        previousWeekStart: addDays(weekStart, -7),
        endsAtMs: Date.parse(`${addDays(weekStart, 7)}T00:00:00Z`) - offset * 60_000,
        utcOffsetMinutes: offset,
        uid: userId,
        color,
        sessionId: session.sessionId,
        atMs: session.completedAt.getTime(),
        localDate,
        memberIds,
        config,
      });
      if (!applied.lit) return null;

      // 先读完(流水有没有、账号还在不在),再写。
      const rewardRefs = applied.rewards.map((reward) => ({
        reward,
        userRef: db.collection('users').doc(reward.uid),
        ledgerRef: db.doc(`users/${reward.uid}/sweat_ledger/${weekRewardLedgerId(roomId, weekStart, reward.segment)}`),
      }));
      const snaps =
        rewardRefs.length === 0 ? [] : await tx.getAll(...rewardRefs.flatMap((r) => [r.userRef, r.ledgerRef]));

      tx.set(weekRef, weekDoc(applied.week));
      let paid = 0;
      const totals = new Map<string, number>();
      rewardRefs.forEach((r, i) => {
        const userExists = snaps[i * 2].exists;
        const alreadyPaid = snaps[i * 2 + 1].exists;
        if (!userExists || alreadyPaid) return;
        tx.set(r.ledgerRef, {
          amount: r.reward.amount,
          reason: 'room_week_segment',
          roomId,
          weekStart,
          segment: r.reward.segment,
          createdAt: FieldValue.serverTimestamp(),
        });
        totals.set(r.reward.uid, (totals.get(r.reward.uid) ?? 0) + r.reward.amount);
        paid++;
      });
      // 一个人一次可能拿到几段:合成一笔写进钱包。
      for (const [uid, amount] of totals) {
        tx.set(
          db.doc(`users/${uid}/stats/wallet`),
          { bonus: FieldValue.increment(amount), updatedAt: FieldValue.serverTimestamp() },
          { merge: true },
        );
      }
      return { paid, newSegments: applied.newSegments };
    });
    if (result) {
      outcome.lit.push(roomId);
      outcome.rewards += result.paid;
      if (result.newSegments.length > 0) {
        logger.info('room_week: segment lit', { roomId, segments: result.newSegments });
      }
    }
  }
  return outcome;
}
