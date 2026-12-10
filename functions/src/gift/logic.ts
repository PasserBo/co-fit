/**
 * 小礼物的纯逻辑(总设计 docs/growth_card_economy_design.md §4.5、§6.4)。
 * 花汗滴给同房间的朋友留一件小东西;对方得到的是「被惦记」,不是汗滴。
 */

/** Remote Config 服务端模板里的参数名。 */
export const GIFT_CONFIG_KEY = 'gift_config';

/** 全部是内容:来自参数 `gift_config`。 */
export interface GiftConfig {
  /** 一件小礼物多少汗滴。 */
  price: number;
  /** 能送的小礼物(键只加不改;画成什么由 App 决定)。 */
  gifts: string[];
  /** 小礼物留多久(小时)。 */
  ttlHours: number;
}

export const DEFAULT_GIFT_CONFIG: GiftConfig = {
  price: 30,
  gifts: ['water', 'towel', 'flower', 'snack'],
  ttlHours: 24,
};

export function parseGiftConfig(raw: string | undefined | null): GiftConfig {
  const fallback: GiftConfig = { ...DEFAULT_GIFT_CONFIG, gifts: [...DEFAULT_GIFT_CONFIG.gifts] };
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
  const gifts =
    Array.isArray(obj.gifts) && obj.gifts.length > 0 && obj.gifts.every((g) => typeof g === 'string' && isGiftKey(g))
      ? (obj.gifts as string[])
      : fallback.gifts;
  return {
    price: intIn(obj.price, 0, 100_000, fallback.price),
    gifts: [...gifts],
    ttlHours: intIn(obj.ttlHours, 1, 24 * 30, fallback.ttlHours),
  };
}

export function isGiftKey(value: string): boolean {
  return /^[a-z_]{1,24}$/.test(value);
}

/** 文档 id 里能用的 id(uid、房间 id)。 */
export function isPlainId(value: unknown): value is string {
  return typeof value === 'string' && /^[A-Za-z0-9_-]{1,128}$/.test(value);
}

/** 汗滴余额 = 做卡挣的 + 房间奖励 − 花掉的;不会小于 0。 */
export function sweatBalanceOf(params: { earned: unknown; bonus: unknown; spent: unknown }): number {
  const n = (v: unknown) => (typeof v === 'number' && Number.isFinite(v) && v > 0 ? Math.trunc(v) : 0);
  return Math.max(0, n(params.earned) + n(params.bonus) - n(params.spent));
}

/** 一天给同一位朋友只能送一件:收件箱与流水的文档 id 都带上送的人当地的日期。 */
export function giftInboxId(fromUid: string, localDate: string): string {
  return `gift_${fromUid}_${localDate}`;
}

export function giftLedgerId(toUid: string, localDate: string): string {
  return `gift_${toUid}_${localDate}`;
}
