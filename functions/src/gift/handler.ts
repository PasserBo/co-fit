/**
 * 送小礼物:callable `sendGift`。
 * 只有服务端能动汗滴:扣送的人的余额、写流水、在对方的「你不在时」里留一条。
 * 设计:docs/spec/changes/add-sweat-drops/design.md
 */
import { FieldValue, Timestamp, getFirestore } from 'firebase-admin/firestore';
import { logger } from 'firebase-functions';
import { HttpsError } from 'firebase-functions/v2/https';

import { serverConfigLoader } from '../shared/server_config';
import { clampOffset, localDateOf } from '../workout_summary/logic';
import {
  GIFT_CONFIG_KEY,
  GiftConfig,
  giftInboxId,
  giftLedgerId,
  isGiftKey,
  isPlainId,
  parseGiftConfig,
  sweatBalanceOf,
} from './logic';

const loadConfig = serverConfigLoader(GIFT_CONFIG_KEY, parseGiftConfig);

export interface GiftRequest {
  auth?: { uid: string } | null;
  data?: unknown;
}

export interface GiftResult {
  /** 送出之后的汗滴余额。 */
  balance: number;
}

export async function handleSendGift(
  request: GiftRequest,
  options: { config?: GiftConfig; now?: Date } = {},
): Promise<GiftResult> {
  const fromUid = request.auth?.uid;
  if (!fromUid) throw new HttpsError('unauthenticated', 'Sign in first.');
  const data = (typeof request.data === 'object' && request.data !== null ? request.data : {}) as Record<
    string,
    unknown
  >;
  const { roomId, toUid, giftKey } = data;
  if (!isPlainId(roomId) || !isPlainId(toUid) || typeof giftKey !== 'string' || !isGiftKey(giftKey)) {
    throw new HttpsError('invalid-argument', 'Bad gift request.');
  }
  if (toUid === fromUid) throw new HttpsError('invalid-argument', 'Cannot gift yourself.');

  const config = options.config ?? (await loadConfig());
  if (!config.gifts.includes(giftKey)) throw new HttpsError('invalid-argument', 'Unknown gift.');
  const now = options.now ?? new Date();

  const db = getFirestore();
  const fromRef = db.collection('users').doc(fromUid);
  const toRef = db.collection('users').doc(toUid);
  const summaryRef = fromRef.collection('stats').doc('summary');
  const walletRef = fromRef.collection('stats').doc('wallet');

  return db.runTransaction(async (tx) => {
    const [roomSnap, toSnap, summarySnap, walletSnap, blockedMe, blockedThem] = await tx.getAll(
      db.collection('rooms').doc(roomId),
      toRef,
      summaryRef,
      walletRef,
      toRef.collection('blocks').doc(fromUid),
      fromRef.collection('blocks').doc(toUid),
    );
    const members = roomSnap.get('members') as Record<string, unknown> | undefined;
    if (!roomSnap.exists || !members || !(fromUid in members) || !(toUid in members) || !toSnap.exists) {
      throw new HttpsError('failed-precondition', 'Not in the same room.');
    }
    if (blockedThem.exists) throw new HttpsError('failed-precondition', 'Not in the same room.');

    const balance = sweatBalanceOf({
      earned: summarySnap.get('sweatEarned'),
      bonus: walletSnap.get('bonus'),
      spent: walletSnap.get('spent'),
    });
    // 对方屏蔽了我:什么都不留、也不扣,对送的人看起来和送到了一样。
    if (blockedMe.exists) return { balance };

    const offset = clampOffset(
      typeof summarySnap.get('utcOffsetMinutes') === 'number' ? summarySnap.get('utcOffsetMinutes') : 0,
    );
    const localDate = localDateOf(now, offset);
    const inboxRef = toRef.collection('inbox').doc(giftInboxId(fromUid, localDate));
    const ledgerRef = fromRef.collection('sweat_ledger').doc(giftLedgerId(toUid, localDate));
    const [inboxSnap, ledgerSnap] = await tx.getAll(inboxRef, ledgerRef);
    if (inboxSnap.exists || ledgerSnap.exists) {
      throw new HttpsError('already-exists', 'Already sent today.');
    }
    if (balance < config.price) throw new HttpsError('resource-exhausted', 'Not enough sweat drops.');

    tx.set(inboxRef, {
      type: 'gift',
      fromUid,
      roomId,
      giftKey,
      createdAt: FieldValue.serverTimestamp(),
      expiresAt: Timestamp.fromMillis(now.getTime() + config.ttlHours * 3_600_000),
    });
    tx.set(ledgerRef, {
      amount: -config.price,
      reason: 'gift',
      roomId,
      toUid,
      giftKey,
      createdAt: FieldValue.serverTimestamp(),
    });
    tx.set(
      walletRef,
      { spent: FieldValue.increment(config.price), updatedAt: FieldValue.serverTimestamp() },
      { merge: true },
    );
    logger.info('gift: sent', { roomId, giftKey });
    return { balance: balance - config.price };
  });
}
