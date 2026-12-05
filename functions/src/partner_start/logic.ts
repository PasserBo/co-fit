/**
 * 伙伴开始运动推送的纯逻辑(change add-partner-start-push)。
 * 不碰 Firestore / Messaging,方便单测;读写都在 handler.ts。
 */

/** 推送配置。全部是内容:来自 Remote Config 参数 `partner_start_push_config`。 */
export interface PartnerStartConfig {
  /** 每个接收者两条推送之间至少间隔多少小时。 */
  cooldownHours: number;
  /** 开始运动的信号晚于开始时间多少分钟到达服务端就不再推送(离线补写)。 */
  staleMinutes: number;
  /**
   * 简体中文的文案(也是没有语言信息的旧版 App 收到的文案)。占位符:{room}、{nickname}。
   * 其他语言见 [texts]。
   */
  title: string;
  body: string;
  /** 发起人没有昵称时代替 {nickname}。 */
  fallbackNickname: string;
  /**
   * 其他语言的文案(change add-i18n),按接收者设备的语言选。键是语言键
   * (`en` / `ja` / `zh-Hant`,以后可以加);每种语言里没写的字段用内置默认值。
   */
  texts: Record<string, PushText>;
  /** 夜间时段(接收者设备当地时间的整点,[start, end),可跨零点;相等 = 不限制)。 */
  quietStartHour: number;
  quietEndHour: number;
}

/** 一种语言的推送文案。占位符:{room}、{nickname}。 */
export interface PushText {
  title: string;
  body: string;
  fallbackNickname: string;
}

export const CONFIG_PARAM_KEY = 'partner_start_push_config';

/** 没有语言信息的设备(登记时还不带语言的旧版 App)用的语言:旧版只有简体中文。 */
export const LEGACY_LANGUAGE = 'zh-Hans';

/** 设备报了语言、但服务端没有这种语言的文案时用的语言。 */
export const FALLBACK_LANGUAGE = 'en';

/** 简体中文以外各语言的内置文案;可被配置里的 `texts` 覆盖。 */
export const DEFAULT_TEXTS: Record<string, PushText> = {
  en: {
    title: '{room}',
    body: '{nickname} just started a workout in “{room}”!',
    fallbackNickname: 'A friend',
  },
  ja: {
    title: '{room}',
    body: '{nickname}が「{room}」で運動を始めました!',
    fallbackNickname: '友だち',
  },
  'zh-Hant': {
    title: '{room}',
    body: '你的「{room}」運動夥伴 {nickname} 開始運動了!',
    fallbackNickname: 'TA',
  },
};

export const DEFAULT_CONFIG: PartnerStartConfig = {
  cooldownHours: 3,
  staleMinutes: 10,
  title: '{room}',
  body: '你的「{room}」运动伙伴 {nickname} 开始运动了!',
  fallbackNickname: 'TA',
  texts: DEFAULT_TEXTS,
  quietStartHour: 23,
  quietEndHour: 8,
};

/** 解析配置 JSON;缺失、类型不对、取值越界的字段用默认值。 */
export function parseConfig(raw: string | undefined | null): PartnerStartConfig {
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
  const nonNegative = (v: unknown, fallback: number) =>
    typeof v === 'number' && Number.isFinite(v) && v >= 0 ? v : fallback;
  const hour = (v: unknown, fallback: number) =>
    typeof v === 'number' && Number.isInteger(v) && v >= 0 && v <= 23 ? v : fallback;
  const nonEmpty = (v: unknown, fallback: string) =>
    typeof v === 'string' && v.trim() !== '' ? v : fallback;
  return {
    cooldownHours: nonNegative(obj.cooldownHours, DEFAULT_CONFIG.cooldownHours),
    staleMinutes: nonNegative(obj.staleMinutes, DEFAULT_CONFIG.staleMinutes),
    title: nonEmpty(obj.title, DEFAULT_CONFIG.title),
    body: nonEmpty(obj.body, DEFAULT_CONFIG.body),
    fallbackNickname: nonEmpty(obj.fallbackNickname, DEFAULT_CONFIG.fallbackNickname),
    texts: parseTexts(obj.texts),
    quietStartHour: hour(obj.quietStartHour, DEFAULT_CONFIG.quietStartHour),
    quietEndHour: hour(obj.quietEndHour, DEFAULT_CONFIG.quietEndHour),
  };
}

/**
 * 配置里的 `texts`:`{ "<语言键>": { title?, body?, fallbackNickname? } }`。
 * 内置语言里没写的字段用内置默认值;配置里新增的语言,缺的字段用英文的默认值。
 * 形状不对的条目忽略。
 */
function parseTexts(raw: unknown): Record<string, PushText> {
  const result: Record<string, PushText> = { ...DEFAULT_TEXTS };
  if (typeof raw !== 'object' || raw === null || Array.isArray(raw)) return result;
  const nonEmpty = (v: unknown, fallback: string) =>
    typeof v === 'string' && v.trim() !== '' ? v : fallback;
  for (const [language, value] of Object.entries(raw as Record<string, unknown>)) {
    if (typeof value !== 'object' || value === null || Array.isArray(value)) continue;
    // 简体中文走顶层的 title / body / fallbackNickname,不在这里配。
    if (language === LEGACY_LANGUAGE) continue;
    const entry = value as Record<string, unknown>;
    const base = DEFAULT_TEXTS[language] ?? DEFAULT_TEXTS[FALLBACK_LANGUAGE];
    result[language] = {
      title: nonEmpty(entry.title, base.title),
      body: nonEmpty(entry.body, base.body),
      fallbackNickname: nonEmpty(entry.fallbackNickname, base.fallbackNickname),
    };
  }
  return result;
}

/**
 * 设备登记里的语言 → 用哪种语言发。没有语言信息(旧版 App)= 简体中文;
 * 报了语言但没有对应文案 = 英文。
 */
export function languageOfDevice(
  locale: unknown,
  available: Record<string, PushText> = DEFAULT_TEXTS,
): string {
  if (typeof locale !== 'string' || locale.trim() === '') return LEGACY_LANGUAGE;
  const language = locale.trim();
  if (language === LEGACY_LANGUAGE) return LEGACY_LANGUAGE;
  return language in available ? language : FALLBACK_LANGUAGE;
}

/**
 * 信号是否过期:服务端收到时间(createdAt)比客户端的开始时间晚超过 staleMinutes。
 * 客户端时钟偏快(startedAt 在 createdAt 之后)视为新鲜。
 */
export function isStale(startedAt: Date, createdAt: Date, staleMinutes: number): boolean {
  return createdAt.getTime() - startedAt.getTime() > staleMinutes * 60_000;
}

/**
 * 设备当地时间是否在夜间时段。[utcOffsetMinutes] 未知(旧登记)视为不在夜间,照常发送。
 * 时段 [start, end) 按整点,start > end 表示跨零点(如 23 → 8);start == end 表示不限制。
 */
export function isQuietHours(
  now: Date,
  utcOffsetMinutes: number | null | undefined,
  startHour: number,
  endHour: number,
): boolean {
  if (typeof utcOffsetMinutes !== 'number' || !Number.isFinite(utcOffsetMinutes)) return false;
  if (startHour === endHour) return false;
  const local = new Date(now.getTime() + utcOffsetMinutes * 60_000);
  const h = local.getUTCHours();
  return startHour < endHour ? h >= startHour && h < endHour : h >= startHour || h < endHour;
}

export interface RoomInfo {
  roomId: string;
  name: string;
  memberIds: string[];
}

/**
 * 发起人所在房间 → 每个接收者与发起人的共同房间。
 * 只算发起人仍在成员表里的房间;发起人自己不是接收者。
 */
export function sharedRoomsByRecipient(
  senderId: string,
  rooms: RoomInfo[],
): Map<string, RoomInfo[]> {
  const result = new Map<string, RoomInfo[]>();
  for (const room of rooms) {
    if (!room.memberIds.includes(senderId)) continue;
    for (const memberId of room.memberIds) {
      if (memberId === senderId || memberId.trim() === '') continue;
      const list = result.get(memberId) ?? [];
      if (!list.some((r) => r.roomId === room.roomId)) list.push(room);
      result.set(memberId, list);
    }
  }
  return result;
}

/**
 * 去掉发起人屏蔽了的接收者(change add-block-user):屏蔽是「推送双向断开」,
 * 我屏蔽了谁,我开始运动也不通知谁。反方向(接收者屏蔽了发起人)在 handler 里
 * 逐个接收者判断。
 */
export function withoutBlockedRecipients<T>(
  recipients: Map<string, T>,
  blockedBySender: ReadonlySet<string>,
): Map<string, T> {
  if (blockedBySender.size === 0) return recipients;
  const result = new Map<string, T>();
  for (const [recipientId, value] of recipients) {
    if (!blockedBySender.has(recipientId)) result.set(recipientId, value);
  }
  return result;
}

/**
 * 推送里写哪个房间:出牌的房间优先;它不是共同房间或被静音时,
 * 用其余未静音的共同房间里按名称排第一个的。全部静音返回 null(不推)。
 */
export function chooseRoom(
  shared: RoomInfo[],
  mutedRoomIds: ReadonlySet<string>,
  startRoomId: string,
): RoomInfo | null {
  const eligible = shared.filter((r) => !mutedRoomIds.has(r.roomId));
  if (eligible.length === 0) return null;
  const startRoom = eligible.find((r) => r.roomId === startRoomId);
  if (startRoom) return startRoom;
  return [...eligible].sort(
    (a, b) => a.name.localeCompare(b.name) || a.roomId.localeCompare(b.roomId),
  )[0];
}

/** 接收者是否还在冷却中。 */
export function isCoolingDown(
  lastSentAt: Date | null | undefined,
  now: Date,
  cooldownHours: number,
): boolean {
  if (!lastSentAt) return false;
  return now.getTime() - lastSentAt.getTime() < cooldownHours * 3_600_000;
}

export interface RecipientSettings {
  partnerStartEnabled: boolean;
  mutedRoomIds: Set<string>;
}

/** 设置文档 → 设置;文档不存在 / 字段缺失 = 开、无静音。 */
export function parseSettings(data: Record<string, unknown> | undefined): RecipientSettings {
  const enabled = data?.partnerStartEnabled;
  const muted = data?.mutedRoomIds;
  return {
    partnerStartEnabled: enabled === false ? false : true,
    mutedRoomIds: new Set(
      Array.isArray(muted) ? muted.filter((v): v is string => typeof v === 'string') : [],
    ),
  };
}

/** 替换 {room} / {nickname}。 */
export function renderTemplate(template: string, vars: { room: string; nickname: string }): string {
  return template.replace(/\{room\}/g, vars.room).replace(/\{nickname\}/g, vars.nickname);
}

/** [language](`languageOfDevice` 的结果)对应的文案。 */
export function textFor(config: PartnerStartConfig, language: string): PushText {
  if (language !== LEGACY_LANGUAGE) {
    const text = config.texts[language] ?? config.texts[FALLBACK_LANGUAGE];
    if (text) return text;
  }
  return { title: config.title, body: config.body, fallbackNickname: config.fallbackNickname };
}

/** 推送的标题与正文。房间名与昵称是用户写的原文,不翻译。 */
export function buildNotificationText(
  config: PartnerStartConfig,
  roomName: string,
  nickname: string | undefined | null,
  language: string = LEGACY_LANGUAGE,
): { title: string; body: string } {
  const text = textFor(config, language);
  const vars = {
    room: roomName,
    nickname: nickname && nickname.trim() !== '' ? nickname.trim() : text.fallbackNickname,
  };
  return {
    title: renderTemplate(text.title, vars),
    body: renderTemplate(text.body, vars),
  };
}

/** 发送失败时,这些错误码说明 token 已失效,应删除设备登记。 */
export const INVALID_TOKEN_ERROR_CODES: ReadonlySet<string> = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
]);

/** 推送 data 里的类型标记,客户端据此识别。 */
export const PUSH_TYPE = 'partner_start';
