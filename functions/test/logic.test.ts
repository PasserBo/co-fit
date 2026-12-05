import {
  DEFAULT_CONFIG,
  RoomInfo,
  buildNotificationText,
  chooseRoom,
  isCoolingDown,
  isQuietHours,
  isStale,
  languageOfDevice,
  parseConfig,
  parseSettings,
  sharedRoomsByRecipient,
  withoutBlockedRecipients,
} from '../src/partner_start/logic';

const early: RoomInfo = { roomId: 'r-early', name: '早起组', memberIds: ['lin', 'zhou', 'chen'] };
const noon: RoomInfo = { roomId: 'r-noon', name: '午休组', memberIds: ['lin', 'zhou'] };
const other: RoomInfo = { roomId: 'r-other', name: '别的组', memberIds: ['zhou', 'wang'] };

describe('parseConfig', () => {
  it('空串 / 非法 JSON / 非对象 → 默认值', () => {
    expect(parseConfig('')).toEqual(DEFAULT_CONFIG);
    expect(parseConfig(undefined)).toEqual(DEFAULT_CONFIG);
    expect(parseConfig('{oops')).toEqual(DEFAULT_CONFIG);
    expect(parseConfig('[1]')).toEqual(DEFAULT_CONFIG);
  });

  it('合法字段覆盖默认值,非法字段回落', () => {
    const config = parseConfig(
      JSON.stringify({ cooldownHours: 6, staleMinutes: -1, title: '', body: '{nickname} 动起来了' }),
    );
    expect(config.cooldownHours).toBe(6);
    expect(config.staleMinutes).toBe(DEFAULT_CONFIG.staleMinutes);
    expect(config.title).toBe(DEFAULT_CONFIG.title);
    expect(config.body).toBe('{nickname} 动起来了');
  });
});

describe('isStale', () => {
  const started = new Date('2026-11-26T08:00:00Z');
  it('10 分钟内到达不过期', () => {
    expect(isStale(started, new Date('2026-11-26T08:09:59Z'), 10)).toBe(false);
  });
  it('晚于 10 分钟到达(离线补写)过期', () => {
    expect(isStale(started, new Date('2026-11-26T08:15:00Z'), 10)).toBe(true);
  });
  it('客户端时钟偏快视为新鲜', () => {
    expect(isStale(started, new Date('2026-11-26T07:50:00Z'), 10)).toBe(false);
  });
});

describe('sharedRoomsByRecipient', () => {
  it('跨房间去重,发起人自己不是接收者', () => {
    const map = sharedRoomsByRecipient('lin', [early, noon, other]);
    expect([...map.keys()].sort()).toEqual(['chen', 'zhou']);
    expect(map.get('zhou')!.map((r) => r.roomId)).toEqual(['r-early', 'r-noon']);
    expect(map.get('chen')!.map((r) => r.roomId)).toEqual(['r-early']);
  });

  it('发起人已不在成员表里的房间不算', () => {
    const map = sharedRoomsByRecipient('lin', [other]);
    expect(map.size).toBe(0);
  });
});

describe('withoutBlockedRecipients', () => {
  const recipients = new Map([
    ['zhou', [early, noon]],
    ['chen', [early]],
  ]);
  it('发起人屏蔽了的接收者被去掉,其余不变', () => {
    const result = withoutBlockedRecipients(recipients, new Set(['zhou']));
    expect([...result.keys()]).toEqual(['chen']);
    expect(result.get('chen')).toEqual([early]);
  });
  it('没有屏蔽任何人 / 屏蔽的人不在接收者里 → 原样', () => {
    expect([...withoutBlockedRecipients(recipients, new Set()).keys()]).toEqual(['zhou', 'chen']);
    expect([...withoutBlockedRecipients(recipients, new Set(['wang'])).keys()]).toEqual([
      'zhou',
      'chen',
    ]);
  });
});

describe('chooseRoom', () => {
  it('同在两个房间:用出牌的房间', () => {
    expect(chooseRoom([early, noon], new Set(), 'r-noon')!.roomId).toBe('r-noon');
  });

  it('出牌的房间被静音:用另一个共同房间', () => {
    expect(chooseRoom([early, noon], new Set(['r-noon']), 'r-noon')!.roomId).toBe('r-early');
  });

  it('出牌的房间不是共同房间:按名称选第一个', () => {
    expect(chooseRoom([noon, early], new Set(), 'r-x')!.name).toBe(
      ['早起组', '午休组'].sort((a, b) => a.localeCompare(b))[0],
    );
  });

  it('唯一的共同房间被静音:不推', () => {
    expect(chooseRoom([early], new Set(['r-early']), 'r-early')).toBeNull();
  });
});

describe('isCoolingDown', () => {
  const now = new Date('2026-11-26T12:00:00Z');
  it('从没收过 → 不在冷却', () => {
    expect(isCoolingDown(null, now, 3)).toBe(false);
  });
  it('1 小时前收过,冷却 3 小时 → 冷却中', () => {
    expect(isCoolingDown(new Date('2026-11-26T11:00:00Z'), now, 3)).toBe(true);
  });
  it('4 小时前收过 → 冷却结束', () => {
    expect(isCoolingDown(new Date('2026-11-26T08:00:00Z'), now, 3)).toBe(false);
  });
});

describe('parseSettings', () => {
  it('文档不存在 = 开、无静音', () => {
    const s = parseSettings(undefined);
    expect(s.partnerStartEnabled).toBe(true);
    expect(s.mutedRoomIds.size).toBe(0);
  });
  it('关闭与静音', () => {
    const s = parseSettings({ partnerStartEnabled: false, mutedRoomIds: ['a', 1, 'b'] });
    expect(s.partnerStartEnabled).toBe(false);
    expect([...s.mutedRoomIds]).toEqual(['a', 'b']);
  });
});

describe('buildNotificationText', () => {
  it('按默认文案替换房间名与昵称', () => {
    expect(buildNotificationText(DEFAULT_CONFIG, '早起组', '小林')).toEqual({
      title: '早起组',
      body: '你的「早起组」运动伙伴 小林 开始运动了!',
    });
  });
  it('没有昵称时用兜底称呼', () => {
    expect(buildNotificationText(DEFAULT_CONFIG, '早起组', '  ').body).toContain('伙伴 TA 开始');
  });
});

describe('推送按接收者设备的语言(add-i18n)', () => {
  it('设备的语言:没有语言信息的旧版 = 简体中文;不认识的语言 = 英文', () => {
    expect(languageOfDevice(undefined)).toBe('zh-Hans');
    expect(languageOfDevice('')).toBe('zh-Hans');
    expect(languageOfDevice(42)).toBe('zh-Hans');
    expect(languageOfDevice('zh-Hans')).toBe('zh-Hans');
    expect(languageOfDevice('zh-Hant')).toBe('zh-Hant');
    expect(languageOfDevice('ja')).toBe('ja');
    expect(languageOfDevice('en')).toBe('en');
    expect(languageOfDevice('ko')).toBe('en');
  });

  it('四种语言的默认文案;房间名与昵称保持原文', () => {
    const text = (language: string) =>
      buildNotificationText(DEFAULT_CONFIG, '早起组', '小林', language);
    expect(text('zh-Hans').body).toBe('你的「早起组」运动伙伴 小林 开始运动了!');
    expect(text('zh-Hant').body).toBe('你的「早起组」運動夥伴 小林 開始運動了!');
    expect(text('en').body).toBe('小林 just started a workout in “早起组”!');
    expect(text('ja').body).toBe('小林が「早起组」で運動を始めました!');
    for (const language of ['zh-Hans', 'zh-Hant', 'en', 'ja']) {
      expect(text(language).title).toBe('早起组');
    }
  });

  it('没有昵称时各语言用自己的兜底称呼', () => {
    const body = (language: string) =>
      buildNotificationText(DEFAULT_CONFIG, 'Morning', null, language).body;
    expect(body('en')).toBe('A friend just started a workout in “Morning”!');
    expect(body('ja')).toBe('友だちが「Morning」で運動を始めました!');
    expect(body('zh-Hant')).toContain('夥伴 TA 開始');
  });

  it('配置里的 texts 按语言覆盖,没写的字段与没写的语言用内置默认', () => {
    const config = parseConfig(
      JSON.stringify({
        body: '{nickname} 动起来了',
        texts: { en: { body: '{nickname} is moving in {room}' }, ja: 'oops', ko: { body: '{nickname} 시작' } },
      }),
    );
    // 顶层字段只管简体中文(和没有语言信息的旧版)
    expect(buildNotificationText(config, 'R', 'N', 'zh-Hans').body).toBe('N 动起来了');
    expect(buildNotificationText(config, 'R', 'N').body).toBe('N 动起来了');
    expect(buildNotificationText(config, 'R', 'N', 'en').body).toBe('N is moving in R');
    expect(buildNotificationText(config, 'R', null, 'en').body).toBe('A friend is moving in R');
    // 形状不对的条目忽略 → 内置日文
    expect(buildNotificationText(config, 'R', 'N', 'ja').body).toBe('Nが「R」で運動を始めました!');
    // 配置里新增的语言:设备报这种语言时用它
    expect(languageOfDevice('ko', config.texts)).toBe('ko');
    expect(buildNotificationText(config, 'R', 'N', 'ko').body).toBe('N 시작');
    expect(buildNotificationText(config, 'R', 'N', 'ko').title).toBe('R');
  });

  it('只改了简体中文的旧配置:其他语言不受影响', () => {
    const config = parseConfig(JSON.stringify({ body: '{nickname} 动起来了', fallbackNickname: '有人' }));
    expect(buildNotificationText(config, 'R', null, 'zh-Hans').body).toBe('有人 动起来了');
    expect(buildNotificationText(config, 'R', null, 'en').body).toBe(
      'A friend just started a workout in “R”!',
    );
  });
});

describe('isQuietHours', () => {
  // 2026-11-26T00:00Z = 东京 9:00(+540)、纽约 19:00(-300)、洛杉矶 16:00(-480)
  const now = new Date('2026-11-26T00:00:00Z');

  it('跨零点的夜间时段 23–8', () => {
    expect(isQuietHours(new Date('2026-11-26T07:00:00Z'), -300, 23, 8)).toBe(true); // 纽约 2:00
    expect(isQuietHours(now, 540, 23, 8)).toBe(false); // 东京 9:00
    expect(isQuietHours(new Date('2026-11-25T14:00:00Z'), 540, 23, 8)).toBe(true); // 东京 23:00
    expect(isQuietHours(new Date('2026-11-25T23:00:00Z'), 540, 23, 8)).toBe(false); // 东京 8:00
  });

  it('不跨零点的时段', () => {
    expect(isQuietHours(now, -480, 13, 17)).toBe(true); // 洛杉矶 16:00
    expect(isQuietHours(now, -300, 13, 17)).toBe(false); // 纽约 19:00
  });

  it('时区未知 / 时段相等 → 不限制', () => {
    expect(isQuietHours(new Date('2026-11-26T07:00:00Z'), undefined, 23, 8)).toBe(false);
    expect(isQuietHours(now, 540, 0, 0)).toBe(false);
  });

  it('配置解析夜间时段', () => {
    expect(parseConfig(JSON.stringify({ quietStartHour: 22, quietEndHour: 7 }))).toMatchObject({
      quietStartHour: 22,
      quietEndHour: 7,
    });
    expect(parseConfig(JSON.stringify({ quietStartHour: 24, quietEndHour: 1.5 }))).toMatchObject({
      quietStartHour: 23,
      quietEndHour: 8,
    });
  });
});
