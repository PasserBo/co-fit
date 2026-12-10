"""CoFit 养成 / 卡牌熟练度 / 汗滴 / 房间灯串 的数值模拟。

配套 docs/growth_card_economy_design.md(§3.1、§4.2、§5.3、§6.5 的表都由本脚本生成)。
所有参数都是内容,改下面的常量重跑即可:

    python3 docs/research/economy_sim.py

画像是假设,上线后用 card_completed(含 others_active)的真实分布替换 PERSONAS。
只用标准库;固定随机种子,结果可复现。
"""
import math
import random

random.seed(11)
WEEKS = 52
N_USERS = 3000
N_ROOM_WEEKS = 4000

# ---------- 画像 ----------
# active_p:某天出牌的概率;extra:出牌那天张数 = 1 + Poisson(extra);
# co:一张卡是「一起做」的概率;deck:常用牌组张数;off_week:整周不来的概率
PERSONAS = {
    "轻度": dict(active_p=0.45, extra=0.5, co=0.15, deck=5, off_week=0.30),
    "常规": dict(active_p=0.70, extra=2.0, co=0.30, deck=5, off_week=0.10),
    "重度": dict(active_p=0.90, extra=5.0, co=0.40, deck=7, off_week=0.05),
}

# ---------- 规则参数(内容) ----------
DAILY_CAP = 12                    # 每天计入成长 / 汗滴 / 熟练度 / 灯串的张数上限
DAILY_GOAL = 2                    # 今日目标(daily_goal_config 默认)
STAGES = [0, 4, 30, 120, 360]     # 成长阶段 1–5 的成长点阈值
STAR_EVERY = 150                  # 阶段 5 之后每多少点一颗星
MASTERY = [0, 3, 10, 25, 60]      # 熟练度:新 / 顺手 / 拿手 / 招牌 / 闪光
MASTERY_NAMES = ["新", "顺手", "拿手", "招牌", "闪光"]
SWEAT_FIRST3, SWEAT_LATER, SWEAT_CO, SWEAT_GOAL = 15, 5, 5, 10
SEG = [2, 5, 9]                   # 灯串三段:系数 × 本周活跃人数(最少按 2 人)
SEG_REWARD = [10, 20, 30]         # 每段点亮时,本周点过灯的人各得汗滴
SINGLE_TARGET_PER_MEMBER = 5      # 对照组:提案原默认「每人 5 张 × 成员数」
PRICES = {"常见": 100, "精选": 250, "稀有": 600}
LAUNCH_CATALOG = 8 * 100 + 10 * 250 + 6 * 600   # 首发衣橱估算
MONTHLY_NEW = 2 * 100 + 2 * 250 + 600            # 每月上新估算


def poisson(lam):
    limit, k, p = math.exp(-lam), 0, 1.0
    while True:
        p *= random.random()
        if p <= limit:
            return k
        k += 1


def zipf(n, s=0.8):
    w = [1 / (i + 1) ** s for i in range(n)]
    t = sum(w)
    return [x / t for x in w]


def pct(xs, q):
    xs = sorted(xs)
    k = (len(xs) - 1) * q
    f, c = math.floor(k), math.ceil(k)
    return xs[f] if f == c else xs[f] + (xs[c] - xs[f]) * (k - f)


def day_sweat(counted, co, played):
    return (min(counted, 3) * SWEAT_FIRST3 + max(0, counted - 3) * SWEAT_LATER
            + co * SWEAT_CO + (SWEAT_GOAL if played >= DAILY_GOAL else 0))


def sim_user(p):
    growth = 1                       # 新手示范卡算 1(赋予进度)
    plays = [0] * p["deck"]
    plays[0] = 1
    w = zipf(p["deck"])
    stage_day, mastery_day, weeks = {1: 0}, {}, []
    for wk in range(WEEKS):
        off = random.random() < p["off_week"]
        cards = sweat = 0
        for dd in range(7):
            d = wk * 7 + dd
            if off or random.random() >= p["active_p"]:
                continue
            n = 1 + poisson(p["extra"])
            c = min(n, DAILY_CAP)
            co = sum(random.random() < p["co"] for _ in range(c))
            growth += c + co
            cards += c
            sweat += day_sweat(c, co, n)
            for _ in range(c):
                plays[random.choices(range(p["deck"]), w)[0]] += 1
            for si, th in enumerate(STAGES, 1):
                if growth >= th and si not in stage_day:
                    stage_day[si] = d
            for ti, th in enumerate(MASTERY):
                if ti and plays[0] >= th and ti not in mastery_day:
                    mastery_day[ti] = d
        weeks.append((cards, sweat))
    return dict(stage_day=stage_day, mastery_day=mastery_day, weeks=weeks, growth=growth)


def first_growth(p, trials=5000):
    """新用户第一次长大是第几天(注册当天一定打了至少一张)。"""
    days = []
    for _ in range(trials):
        g, hit = 1, None
        for d in range(28):
            if d == 0 or random.random() < p["active_p"]:
                n = 1 + poisson(p["extra"])
                c = min(n, DAILY_CAP)
                g += c + sum(random.random() < p["co"] for _ in range(c))
            if g >= STAGES[1]:
                hit = d
                break
        days.append(hit)
    share = lambda cond: 100 * sum(1 for x in days if x is not None and cond(x)) / trials
    return share(lambda x: x == 0), share(lambda x: x <= 2), share(lambda x: x <= 6)


def median_weeks(days):
    got = [x for x in days if x is not None]
    if len(got) <= len(days) / 2:
        return "一年内过半未到"
    return f"{pct(got, .5) / 7:.1f} 周"


def main():
    users = {k: [sim_user(p) for _ in range(N_USERS)] for k, p in PERSONAS.items()}

    print("== 成长阶段(中位到达时间)")
    for k, us in users.items():
        same, three, week = first_growth(PERSONAS[k])
        cols = [median_weeks([u["stage_day"].get(s) for u in us]) for s in range(3, 6)]
        stars = max(0, (pct([u["growth"] for u in us], .5) - STAGES[-1]) // STAR_EVERY)
        print(f"{k}: 第一次长大 当天 {same:.0f}% / 三天内 {three:.0f}% / 一周内 {week:.0f}%;"
              f"阶段3 {cols[0]};阶段4 {cols[1]};阶段5 {cols[2]};一年后约 {stars:.0f} 颗星")

    print("\n== 最常打的那张卡到各熟练度档位(中位)")
    for k, us in users.items():
        cols = [f"{MASTERY_NAMES[t]} {median_weeks([u['mastery_day'].get(t) for u in us])}" for t in range(1, 5)]
        print(f"{k}: " + ";".join(cols))

    print("\n== 每周张数 / 个人汗滴(P25 / P50 / P75)")
    for k, us in users.items():
        wc = [c for u in us for c, _ in u["weeks"]]
        ws = [s for u in us for _, s in u["weeks"]]
        print(f"{k}: 张数 {pct(wc, .25):.0f} / {pct(wc, .5):.0f} / {pct(wc, .75):.0f};"
              f"汗滴 {pct(ws, .25):.0f} / {pct(ws, .5):.0f} / {pct(ws, .75):.0f}")

    rooms = {
        "2人·情侣常规": ["常规"] * 2,
        "3人·全轻度": ["轻度"] * 3,
        "4人·全常规": ["常规"] * 4,
        "4人·1重2常1轻": ["重度", "常规", "常规", "轻度"],
        "5人·1常4轻": ["常规"] + ["轻度"] * 4,
        "8人·2重3常3轻": ["重度"] * 2 + ["常规"] * 3 + ["轻度"] * 3,
    }
    room_sweat = {k: [] for k in PERSONAS}
    print(f"\n== 房间灯串:三段 {SEG} × 本周活跃人数 的点亮率;对照:每人 {SINGLE_TARGET_PER_MEMBER} 张 × 成员数")
    for name, members in rooms.items():
        hits, single_hits, totals = [0, 0, 0], 0, []
        for _ in range(N_ROOM_WEEKS):
            week = []
            for m in members:
                u = random.choice(users[m])
                i = random.randrange(1, WEEKS)
                week.append((m, u["weeks"][i][0], u["weeks"][i - 1][0]))
            active = max(2, sum(1 for _, c, prev in week if c > 0 or prev > 0))
            total = sum(c for _, c, _ in week)
            totals.append(total)
            lit = 0
            for j, a in enumerate(SEG):
                if total >= a * active:
                    hits[j] += 1
                    lit = j + 1
            if total >= SINGLE_TARGET_PER_MEMBER * len(members):
                single_hits += 1
            for m, c, _ in week:
                room_sweat[m].append(sum(SEG_REWARD[:lit]) if c > 0 else 0)
        rates = " / ".join(f"{100 * h / N_ROOM_WEEKS:.0f}%" for h in hits)
        print(f"{name}: 本周张数中位 {pct(totals, .5):.0f};三段 {rates};"
              f"对照单一目标 {100 * single_hits / N_ROOM_WEEKS:.0f}%")

    print("\n== 购买力(每周汗滴含房间奖励的中位估计)")
    for k, us in users.items():
        weekly = pct([s for u in us for _, s in u["weeks"]], .5) + sum(room_sweat[k]) / len(room_sweat[k])
        buys = ";".join(f"{n}({v}) {v / weekly:.1f} 周" for n, v in PRICES.items())
        print(f"{k}: 每周约 {weekly:.0f};{buys};买完首发衣橱({LAUNCH_CATALOG}){LAUNCH_CATALOG / weekly:.0f} 周;"
              f"每月上新({MONTHLY_NEW})÷ 月收入 {MONTHLY_NEW / (weekly * 4.33):.0%}")


if __name__ == "__main__":
    main()
