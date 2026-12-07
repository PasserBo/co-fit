import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { logger } from 'firebase-functions';
import { defineSecret } from 'firebase-functions/params';
import { setGlobalOptions } from 'firebase-functions/v2';
import { onDocumentCreated } from 'firebase-functions/v2/firestore';
import { onCall } from 'firebase-functions/v2/https';

import { handlePartnerStart } from './partner_start/handler';
import {
  ablyTokenRequester,
  handleIssueRealtimeToken,
} from './realtime_token/handler';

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
