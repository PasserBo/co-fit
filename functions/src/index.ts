import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { logger } from 'firebase-functions';
import { defineSecret } from 'firebase-functions/params';
import { setGlobalOptions } from 'firebase-functions/v2';
import { onDocumentCreated } from 'firebase-functions/v2/firestore';
import { onCall } from 'firebase-functions/v2/https';

import { handleSendGift } from './gift/handler';
import { handlePartnerStart } from './partner_start/handler';
import {
  ablyTokenRequester,
  handleIssueRealtimeToken,
} from './realtime_token/handler';
import { lightRoomBulbs } from './room_week/handler';
import { handleSessionCreated } from './workout_summary/handler';
import { parseSession } from './workout_summary/logic';

initializeApp();

// Firestore 在 nam5,触发器放同一多区域内的 us-central1。
setGlobalOptions({ region: 'us-central1', maxInstances: 10 });

/** 伙伴开始运动推送(change add-partner-start-push)。处理完总是删除信号文档。 */
export const partnerStartPush = onDocumentCreated(
  'users/{userId}/workout_starts/{sessionId}',
  async (event) => {
    const { userId, sessionId } = event.params;
    try {
      const data = event.data?.data();
      if (data) {
        await handlePartnerStart({ senderId: userId, sessionId, data });
      }
    } finally {
      await getFirestore()
        .doc(`users/${userId}/workout_starts/${sessionId}`)
        .delete()
        .catch((e) => logger.warn('partner_start: cleanup failed', e));
    }
  },
);

/** 超过这么久还没处理成功的事件不再重试(防止出错的事件重试一整周)。 */
const MAX_EVENT_AGE_MS = 60 * 60_000;

/**
 * 个人运动汇总(change add-workout-streak):每条运动记录写入时更新
 * `users/{uid}/stats/*` 与 `users/{uid}/card_stats/*`(成长点、连胜、日历、每张卡的次数)。
 * 处理是幂等的(按记录 id 去重),所以失败可以重试;坏数据不抛错,不会触发重试。
 */
export const workoutSummary = onDocumentCreated(
  { document: 'users/{userId}/sessions/{sessionId}', retry: true },
  async (event) => {
    const { userId, sessionId } = event.params;
    if (Date.now() - Date.parse(event.time) > MAX_EVENT_AGE_MS) {
      logger.error('workout_summary: event too old, dropped', { userId, sessionId });
      return;
    }
    const data = event.data?.data();
    if (!data) return;
    const outcome = await handleSessionCreated({ userId, sessionId, data });
    logger.info('workout_summary: done', { userId, sessionId, outcome });
    if (outcome === 'skipped') return;
    // 房间的本周灯串(change add-room-weekly-goal)。按记录 id 去重,所以重试时
    // 汇总已经算过(duplicate)也要再走一遍:上一次可能只做完了汇总。
    const completedAt = data.completedAt;
    const session = parseSession(
      sessionId,
      data,
      completedAt && typeof completedAt.toDate === 'function' ? completedAt.toDate() : null,
    );
    if (session) {
      const lit = await lightRoomBulbs({ userId, session });
      logger.info('room_week: done', { userId, sessionId, rooms: lit.lit.length, rewards: lit.rewards });
    }
  },
);

/** 只给服务端的实时服务 key(T4 用 `firebase functions:secrets:set` 存入)。只绑定在签发函数上。 */
const ablyServerKey = defineSecret('ABLY_SERVER_KEY');

/**
 * 实时连接短期凭证(change move-realtime-auth-to-server)。
 * 只有登录用户能调;凭证绑定登录的 uid,权限只在房间频道,有效期 1 小时。
 */
export const issueRealtimeToken = onCall(
  { secrets: [ablyServerKey], timeoutSeconds: 10 },
  (request) =>
    handleIssueRealtimeToken(request, () =>
      ablyTokenRequester(ablyServerKey.value()),
    ),
);

/**
 * 送小礼物(change add-sweat-drops):花汗滴给同房间的朋友留一件小东西。
 * 汗滴只由服务端记账;一天给同一位朋友只能送一件。
 */
export const sendGift = onCall({ timeoutSeconds: 15 }, (request) => handleSendGift(request));
