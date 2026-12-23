"""One scene per chapter (96): a place template, the chapter's cast in a pose, and the chapter's things.

The things come from the chapter's `spot:` lines in content/lesson/<level>.txt when there are any (word at x, y as
0..1 of the scene); otherwise the default things below go into the place's free slots, and make_art.py writes their
points to content/art/scene_spots.tsv so a lesson can tap them."""

from .cast import person, CAST, NI_BACK
from .ink import tr, rect, circ, GREY, WHITE
from .places import PLACES, SW, SH
from .wordbase import W

# chapter id: place, people ("key:arm:mood"; `ni` is 你, drawn from behind in front of the others), default things
# (word pictures, used when the lesson has no `spot:` lines). UI audit round 2, batch I (Dec 2026): the place is where
# the lesson's `narr:` happens and the people are the lesson's `cast:` (QA UR2-1: 19 places and 66 casts were wrong);
# an unnamed role (clerk, doctor, landlord…) joins when the chapter dialogue's other part is there in person. A cast
# member the story puts somewhere else (on the phone, away, in another room) is in OFF below with the reason, and
# make_art.py --check and test/scene_cast_test.dart hold the drawn cast to `cast:` minus OFF.
# 你's flatmate (室友) has 你's gender, so a scene never draws them (OFF).
CHAPTERS = {
    "h1-01": ("classroom", "ni:down aina:down:smile liuxiaolu:down:smile wangdan:wave:happy", "书 本子"),
    "h1-02": ("restaurant", "ni:point suhaimi:down:happy waiter:hold:smile", "茶 饺子 包子"),
    "h1-03": ("shop", "ni:point clerk:down:smile", "苹果 香蕉 钱"),
    "h1-04": ("classroom", "ni:down liuxiaolu:point:talk wangdan:down:smile", "手机 本子"),
    "h1-05": ("home", "ni:down suhaimi:phone:happy wangdan:down:smile", "照片 手机"),
    "h1-06": ("mall", "ni:point aina:down:smile clerk:down:smile", "书店 衣服"),
    "h1-07": ("station", "ni:point clerk:down:smile liuxiaolu:down:smile", "火车 票"),
    "h1-08": ("home", "ni:phone", "伞 雨"),
    "h1-09": ("classroom", "ni:down liuxiaolu:point:talk wangdan:down:smile", "书 电影"),
    "h1-10": ("home", "ni:phone", "手机 电话"),
    "h2-01": ("downtown", "ni:point man:point:smile", "地铁 出租车"),
    "h2-02": ("station", "ni:point clerk:down:smile suhaimi:down:smile", "票 箱子"),
    "h2-03": ("restaurant", "ni:phone aina:wave:happy liuxiaolu:down:smile wangdan:down:smile", "手机 桌子"),
    "h2-04": ("clothes_shop", "ni:hold clerk:down:smile liuxiaolu:point:talk", "衣服 裤子"),
    "h2-05": ("bank", "ni:point aina:down:smile clerk:down:smile", "钱 卡"),
    "h2-06": ("pharmacy", "ni:point clerk:hold:smile", "药 水"),
    "h2-07": ("barber", "ni:down aina:down:smile man:point:talk", "椅子 头发"),
    "h2-08": ("gym", "ni:down suhaimi:cheer:happy wangdan:down:smile", "篮球 足球"),
    "h2-09": ("cinema", "ni:point liuxiaolu:down:smile wangdan:down:happy", "电影 票"),
    "h2-10": ("cafe", "ni:point aina:down:worry waiter:down:smile", "咖啡 包"),
    "h3-01": ("hotel_room", "ni:phone liuxiaolu:down:smile", "床 电话"),
    "h3-02": ("hospital", "ni:down doctor:point:talk suhaimi:down:worry", "药 水"),
    "h3-03": ("office", "ni:phone", "电脑 手机"),
    "h3-04": ("street", "ni:phone man:down:smile", "电脑 手机"),
    "h3-05": ("office", "ni:point liuxiaolu:desk:talk wangdan:desk:smile", "电脑 纸"),
    "h3-06": ("repair", "ni:point man:desk:smile wangdan:down:smile", "手机 电脑"),
    "h3-07": ("shop", "ni:point aina:down:worry", "礼物 茶"),
    "h3-08": ("library", "ni:down liuxiaolu:point:talk wangdan:down:smile", "书 电影"),
    "h3-09": ("street", "ni:phone aina:down:worry", "出租车 手机"),
    "h3-10": ("kitchen", "ni:point suhaimi:down:happy teacher:hold:smile", "菜 碗"),
    "h3-11": ("home", "ni:down", "碗 冰箱"),
    "h3-12": ("airport", "ni:point clerk:down:smile", "机票 护照"),
    "h3-13": ("home", "ni:point liuxiaolu:point:talk suhaimi:down:smile wangdan:down:smile", "地图 手机"),
    "h3-14": ("home", "ni:cheer man:hold:smile", "水 灯"),
    "h3-15": ("clothes_shop", "ni:hold clerk:down:smile liuxiaolu:point:talk", "大衣 衣服"),
    "h3-16": ("office", "ni:down liuxiaolu:desk:sleep", "电脑 咖啡"),
    "h4-01": ("shoe_shop", "ni:hold clerk:down:smile liuxiaolu:down:smile", "鞋 椅子"),
    "h4-02": ("office", "ni:down zhengximo:desk:talk", "电脑 杯子"),
    "h4-03": ("home", "ni:down man:point:talk", "钥匙 窗户"),
    "h4-04": ("bank", "ni:point clerk:down:talk", "手机 卡"),
    "h4-05": ("home", "ni:point liuxiaolu:point:talk wangdan:down:smile", "地图 箱子"),
    "h4-06": ("airport", "ni:phone clerk:down:smile liuxiaolu:down:worry", "飞机 箱子"),
    "h4-07": ("office", "ni:phone liuxiaolu:desk:smile", "手机 饮料"),
    "h4-08": ("pantry", "ni:down liuxiaolu:point:talk", "水果 杯子"),
    "h4-09": ("bedroom", "ni:phone", "床 药"),
    "h4-10": ("cafe", "ni:down aina:point:talk", "书 咖啡"),
    "h4-11": ("home", "ni:point woman:point:talk", "钥匙 窗户"),
    "h4-12": ("home", "ni:phone", "杯子 手机"),
    "h4-13": ("office", "ni:down zhengximo:desk:talk", "电脑 纸"),
    "h4-14": ("street", "ni:phone", "手机 卡"),
    "h4-15": ("hospital", "ni:down doctor:point:talk liuxiaolu:down:worry", "药 杯子"),
    "h4-16": ("restaurant", "ni:point aina:down:happy suhaimi:wave:laugh", "蛋糕 照片"),
    "h4-17": ("office", "ni:phone zhengximo:desk:smile", "电话 本子"),
    "h4-18": ("cinema", "ni:point liuxiaolu:down:smile wangdan:down:laugh", "票 电影"),
    "h4-19": ("service_hall", "ni:hold aina:down:smile clerk:down:talk", "护照 照片"),
    "h4-20": ("shop", "ni:point clerk:point:talk", "电脑 包"),
    "h5-01": ("meeting", "ni:point liuxiaolu:down:smile zhengximo:down:smile", "电脑 咖啡"),
    "h5-02": ("hotel_room", "ni:point suhaimi:down:worry", "钥匙 箱子"),
    "h5-03": ("restaurant", "ni:hold aina:hold:happy wangdan:hold:smile", "茶 筷子"),
    "h5-04": ("home", "ni:down", "电脑 耳机"),
    "h5-05": ("meeting", "ni:point liuxiaolu:down:smile wangdan:down:smile zhengximo:point:talk", "电脑 咖啡"),
    "h5-06": ("home", "ni:phone", "电脑 本子"),
    "h5-07": ("home", "ni:point man:point:talk", "钥匙 冰箱"),
    "h5-08": ("park", "ni:wave aina:wave:happy", "书 地图"),
    "h5-09": ("home", "ni:point", "手机 电视"),
    "h5-10": ("office", "ni:down zhengximo:desk:talk", "电脑 杯子"),
    "h5-11": ("meeting", "ni:point liuxiaolu:point:talk zhengximo:down:smile", "电脑 椅子"),
    "h5-12": ("meeting", "ni:point zhengximo:down:smile", "电脑 杯子"),
    "h5-13": ("meeting", "ni:point liuxiaolu:down:smile man:point:worry wangdan:down:smile", "电脑 椅子"),
    "h5-14": ("bank", "ni:point clerk:down:talk", "卡 笔"),
    "h5-15": ("park", "ni:point aina:down:smile woman:down:smile", "树 袋子"),
    "h5-16": ("cafe", "ni:point suhaimi:down:worry", "咖啡 手机"),
    "h5-17": ("corridor", "ni:point man:down:worry", "门 灯"),
    "h5-18": ("meeting", "ni:point man:down:smile suhaimi:down:smile", "电脑 地图"),
    "h5-19": ("office", "ni:point liuxiaolu:desk:smile zhengximo:desk:talk", "杯子 灯"),
    "h5-20": ("classroom", "ni:down aina:point:talk kid:wave:happy", "书 椅子"),
    "h6-01": ("stage", "ni:point woman:point:talk", "杯子 椅子"),
    "h6-02": ("meeting", "ni:point aina:down:smile wangdan:down:smile", "地图 电脑"),
    "h6-03": ("meeting", "ni:point aina:down:smile liuxiaolu:point:worry", "电脑 咖啡"),
    "h6-04": ("studio", "ni:down man:point:talk", "耳机 电脑"),
    "h6-05": ("meeting", "ni:point liuxiaolu:down:smile wangdan:down:smile zhengximo:down:worry", "电脑 杯子"),
    "h6-06": ("station", "ni:down man:point:talk", "地铁 地图"),
    "h6-07": ("heritage", "ni:hold aina:hold:happy elder:hold:smile", "纸 桌子"),
    "h6-08": ("cafe", "ni:down liuxiaolu:down:worry", "咖啡 电脑"),
    "h6-09": ("village", "ni:down suhaimi:point:smile wangdan:down:smile", "茶 鸟"),
    "h6-10": ("bedroom", "ni:phone", "手机 书"),
    "h6-11": ("studio", "ni:down woman:point:talk", "本子 书"),
    "h6-12": ("meeting", "ni:point zhengximo:down:worry", "手机 电脑"),
    "h6-13": ("stage", "ni:point man:point:talk", "杯子 椅子"),
    "h6-14": ("meeting", "ni:point liuxiaolu:down:smile zhengximo:down:smile", "电脑 手机"),
    "h6-15": ("meeting", "ni:point woman:point:talk", "地图 椅子"),
    "h6-16": ("home", "ni:down suhaimi:hold:happy", "鞋 电脑"),
    "h6-17": ("park", "ni:point elder:down:smile woman:point:talk", "树 椅子"),
    "h6-18": ("park", "ni:down suhaimi:point:talk wangdan:down:smile", "茶 树"),
    "h6-19": ("lab", "ni:point elder:desk:talk", "电脑 书"),
    "h6-20": ("studio", "ni:down wangdan:down:smile woman:point:talk", "耳机 地图"),
}

# lesson cast members the picture leaves out, with the story's reason (a scene draws who is there, in person)
OFF = {
    "h1-03": {"suhaimi": "asked you to buy the fruit; not at the shop"},
    "h1-08": {"suhaimi": "sends a message about the weather", "wangdan": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h1-10": {"aina": "calls you", "wangdan": "not with you while you take the call"},
    "h2-01": {"liuxiaolu": "waits for you at the subway station"},
    "h2-03": {"suhaimi": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h2-06": {"suhaimi": "ill at home; you buy the medicine"},
    "h3-03": {"aina": "you tell her on the phone", "wangdan": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h3-04": {"shiyou": "the flatmate is never drawn (你's gender)"},
    "h3-06": {"suhaimi": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h3-07": {"wangdan": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h3-11": {"shiyou": "the flatmate is never drawn (你's gender)"},
    "h3-12": {"suhaimi": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h3-13": {"aina": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h3-14": {"shiyou": "the flatmate is never drawn (你's gender)"},
    "h3-16": {"wangdan": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h4-03": {"liuxiaolu": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h4-04": {"liuxiaolu": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h4-06": {"zhengximo": "gets your message at the office"},
    "h4-08": {"wangdan": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h4-09": {"zhengximo": "you call him from bed", "liuxiaolu": "at the office"},
    "h4-10": {"wangdan": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h4-11": {"liuxiaolu": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h4-12": {"liuxiaolu": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h4-13": {"liuxiaolu": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h4-14": {"liuxiaolu": "not with you while you call the bank"},
    "h4-17": {"liuxiaolu": "on leave in her home town"},
    "h4-19": {"wangdan": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h4-20": {"zhengximo": "you report your choice to him later", "liuxiaolu": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h5-04": {"liuxiaolu": "in the video meeting", "wangdan": "in the video meeting"},
    "h5-06": {"liuxiaolu": "not with you while you call the course", "wangdan": "not with you while you call the course"},
    "h5-07": {"shiyou": "the flatmate is never drawn (你's gender)"},
    "h5-09": {"shiyou": "the flatmate is never drawn (你's gender)", "wangdan": "not in the flat that evening"},
    "h5-10": {"wangdan": "a talk between you and your manager"},
    "h5-12": {"wangdan": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)", "liuxiaolu": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h5-14": {"suhaimi": "you go to the bank alone"},
    "h5-16": {"wangdan": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h5-17": {"shiyou": "the flatmate is never drawn (你's gender)", "wangdan": "not in the building"},
    "h5-18": {"wangdan": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h5-20": {"zhengximo": "away on a business trip"},
    "h6-01": {"liuxiaolu": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)", "suhaimi": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h6-02": {"zhengximo": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h6-03": {"wangdan": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)", "zhengximo": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h6-04": {"suhaimi": "not in the studio", "liuxiaolu": "not in the studio"},
    "h6-06": {"suhaimi": "not at the interview", "liuxiaolu": "not at the interview"},
    "h6-07": {"liuxiaolu": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h6-10": {"liuxiaolu": "calls you late at night"},
    "h6-11": {"wangdan": "not at the interview", "aina": "not at the interview"},
    "h6-13": {"zhengximo": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)", "liuxiaolu": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h6-15": {"suhaimi": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)", "liuxiaolu": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h6-17": {"aina": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h6-19": {"zhengximo": "not in the 景 story (content-curriculum audit; Josh: Ikuti cerita)"},
    "h6-20": {"aina": "not in the studio"},
}

# named people the 景 story puts in the scene though the lesson's cast: line leaves them out (for content-curriculum)
EXTRA: dict[str, dict[str, str]] = {}

# things to find that the place itself holds (a building, the road): no word picture is laid over them
STANDS = {"downtown": ("地铁", "路", "商场")}



def drawn(cid, word):
    """whether the chapter's scene shows this word: a word picture, or a thing the place itself holds"""
    return word in W or word in STANDS.get(CHAPTERS[cid][0], ())


PERSON_S = .94
NI_S = 1.04          # 你 stands in front, nearer the viewer than the others
NI_FEET = 238        # 你's feet: at the bottom edge, so a wide crop may cut the legs and never the head
STAFF = ("clerk", "waiter", "doctor")
THING_S = 46
THING_R = 19         # the drawn part of a word picture around its centre (the box is 46 wide with a margin)
GAP = 62             # the least room between two people's centres
NI_GAP = 52          # between 你 (in front) and anyone behind
UNNAMED = ("teacher", "waiter", "doctor", "clerk", "kid", "elder", "man", "woman")


def thing(word, x, y, size=THING_S):
    """a word picture placed in a scene, centred at x, y"""
    return tr(tr(W[word](), -50, -50), x, y, size / 100)


def people_of(cid):
    """[(key, arm, mood)] of a chapter's picture; 你 is `ni`"""
    out = []
    for tok in CHAPTERS[cid][1].split():
        k, arm, mood = (tok.split(":") + ["", ""])[:3]
        out.append((k, arm or "down", mood or "smile"))
    return out


def _overlap(a, b):
    """the overlapping area of two boxes (x0, y0, x1, y1)"""
    w = min(a[2], b[2]) - max(a[0], b[0])
    h = min(a[3], b[3]) - max(a[1], b[1])
    return w * h if w > 0 and h > 0 else 0


def _feet(pl, k, arm):
    """(feet y, waist up) of someone standing in place pl"""
    if pl.counter and (k in STAFF or arm == "desk"):
        return pl.counter + 44, True
    if pl.desk:
        return pl.desk + 44, True
    return pl.floor, arm == "desk"


def person_box(pl, k, arm, x):
    """the box a person covers in the scene (x0, y0, x1, y1); 你 stands in front"""
    if k == "ni":
        sc = NI_S
        return x - 24 * sc, NI_FEET - 106 * sc, x + 24 * sc, SH
    y, bust = _feet(pl, k, arm)
    sc = PERSON_S * CAST[k]["h"]
    top = y - 106 * sc
    bottom = y
    if bust:
        bottom = min(y, (pl.counter or pl.desk or y) + 2)
    reach = 30 if arm in ("point", "wave", "cheer") else 24
    return x - reach * sc, top, x + reach * sc, bottom


def thing_box(x, y):
    return x - THING_R, y - THING_R, x + THING_R, y + THING_R


def place_people(pl, ppl, things):
    """x of each person: 你 on the left in front, the others left to right behind; none on a thing, evenly spread"""
    boxes = [thing_box(x, y) for _, x, y, *_ in things]

    def cost(k, arm, x):
        return sum(_overlap(person_box(pl, k, arm, x), b) for b in boxes)

    ni = [p for p in ppl if p[0] == "ni"]
    rest = [p for p in ppl if p[0] != "ni"]
    n = len(rest)
    xs_c = list(range(36, 328, 4))
    best = (float("inf"), None)
    for xn in (list(range(44, 150, 4)) + list(range(214, 320, 4)) if ni else [None]):
        c0 = cost("ni", ni[0][1], xn) * 50 if ni else 0
        if n == 0:
            if c0 < best[0]:
                best = (c0, (xn, []))
            continue
        lo, hi = (70, 300) if not ni else ((xn + 40, 320) if xn < SW / 2 else (40, xn - 40))
        ideal = [lo + (hi - lo) * (i + .5) / n for i in range(n)]
        # dp[i][j]: least cost with person i at xs_c[j]
        prev = {}
        for j, x in enumerate(xs_c):
            if ni and abs(x - xn) < NI_GAP:
                continue
            prev[j] = (cost(rest[0][0], rest[0][1], x) * 50 + abs(x - ideal[0]), [x])
        for i in range(1, n):
            cur = {}
            for j, x in enumerate(xs_c):
                if ni and abs(x - xn) < NI_GAP:
                    continue
                cands = [v for jj, v in prev.items() if x - xs_c[jj] >= GAP]
                if not cands:
                    continue
                c, path_ = min(cands, key=lambda v: v[0])
                cur[j] = (c + cost(rest[i][0], rest[i][1], x) * 50 + abs(x - ideal[i]), path_ + [x])
            prev = cur
        if prev:
            c, path_ = min(prev.values(), key=lambda v: v[0])
            if c + c0 < best[0]:
                best = (c + c0, (xn, path_))
    xn, xs = best[1]
    out, it = [], iter(xs)
    for k, arm, mood in ppl:
        out.append(xn if k == "ni" else next(it))
    return out


def compose(cid, spots=None):
    """the scene's SVG body and the points of its things [(word, x, y as 0..1)] and people [(castId, x, y)]"""
    place_id, _, things = CHAPTERS[cid]
    pl = PLACES[place_id]()
    out = [pl.back]
    ppl = people_of(cid)
    if spots:
        placed = [(w, fx * SW, fy * SH, THING_S) for w, fx, fy in spots if drawn(cid, w)]
    else:
        placed = [(w,) + tuple(sl) for w, sl in zip([t for t in things.split() if t in W], pl.slots)]
    xs = place_people(pl, ppl, placed)
    where, figs, back_figs, front_fig = [], [], [], ""
    for (k, arm, mood), x in zip(ppl, xs):
        if k == "ni":
            front_fig = person(NI_BACK, x, NI_FEET, NI_S, arm=arm)
            where.append(("ni", x / SW, (NI_FEET - 86 * NI_S) / SH, person_box(pl, k, arm, x)))
            continue
        y, bust = _feet(pl, k, arm)
        flip = x > SW / 2 + 10 and arm in ("point", "phone", "hold", "desk", "wave")
        fig = person(k, x, y, PERSON_S, arm=arm, mood=mood, flip=flip, bust=bust)
        if pl.laptops and pl.desk:
            fig += rect(x - 20, pl.desk - 22, 40, 22, GREY, 2, 1.8) + circ(x, pl.desk - 11, 3, WHITE, 1.2)
        staff = pl.counter and (k in STAFF or arm == "desk")
        (back_figs if staff or pl.desk else figs).append(fig)
        where.append((k, x / SW, (y - 86 * PERSON_S) / SH, person_box(pl, k, arm, x)))
    # things high on the wall go behind the people, things on tables and counters in front; a lesson's spots on top;
    # 你 nearest of all, in front of everything but the things to find
    stands = STANDS.get(place_id, ())
    wall = [p for p in placed if p[-1] == "w"]
    rest = [p for p in placed if p not in wall and p[0] not in stands]
    out += [thing(*p[:4]) for p in wall] + back_figs + [pl.front] + figs + [front_fig] + [thing(*p[:4]) for p in rest]
    pts = [(p[0], round(p[1] / SW, 3), round(p[2] / SH, 3)) for p in placed]
    # each person with the box they cover (x0 y0 x1 y1 as 0..1), so a test can check no thing to find sits on them
    box = lambda b: " ".join(str(round(v / d, 3)) for v, d in zip(b, (SW, SH, SW, SH)))
    return "".join(out), pts, [(k, round(x, 3), round(y, 3), box(b)) for k, x, y, b in where]


# where a thing to find may sit (as 0..1 of the scene): a picture as wide as 2 : 1 still shows it whole, since the app
# fits the 3 : 2 scene to the box by cropping (QA UR2-2; lib/ui/lesson/common.dart keeps the box no wider than 2 : 1)
BAND_X = (.07, .93)
BAND_Y = (.17, .83)


def _on(tb, pb, part=6):
    """a thing sits on a person when its centre is on them or more than a sixth of it covers them (fit_spots asks for
    an eighth, so a fitted spot stays clear of the line after rounding)"""
    cx, cy = (tb[0] + tb[2]) / 2, (tb[1] + tb[3]) / 2
    inside = pb[0] <= cx <= pb[2] and pb[1] <= cy <= pb[3]
    return inside or _overlap(tb, pb) > (2 * THING_R) ** 2 / part


def clashes(cid, spots=None):
    """[(word, person)] where a thing to find sits on someone in the picture (QA UR2-4)"""
    pl = PLACES[CHAPTERS[cid][0]]()
    ppl = people_of(cid)
    placed = [(w, fx * SW, fy * SH) for w, fx, fy in (spots or []) if drawn(cid, w)]
    xs = place_people(pl, ppl, [p + (THING_S,) for p in placed])
    return [(w, k) for w, x, y in placed for (k, arm, _), px in zip(ppl, xs)
            if _on(thing_box(x, y), person_box(pl, k, arm, px))]


def fit_spots(cid, spots):
    """the lesson's spots moved as little as needed so that each is inside the band, on nobody and clear of the other
    things; spots with no picture stay as they are. → [(word, x, y)] (0..1, 2 decimals)"""
    pl = PLACES[CHAPTERS[cid][0]]()
    ppl = people_of(cid)
    cur = [list(s) for s in spots]
    for _ in range(3):
        placed = [(w, x * SW, y * SH, THING_S) for w, x, y in cur if drawn(cid, w)]
        xs = place_people(pl, ppl, placed)
        boxes = [person_box(pl, k, arm, px) for (k, arm, _), px in zip(ppl, xs)]
        moved = False
        for i, (w, x, y) in enumerate(cur):
            if not drawn(cid, w):
                continue
            others = [(ox * SW, oy * SH) for j, (ow, ox, oy) in enumerate(cur) if j != i and drawn(cid, ow)]

            def bad(fx, fy):
                if not (BAND_X[0] <= fx <= BAND_X[1] and BAND_Y[0] <= fy <= BAND_Y[1]):
                    return True
                tb = thing_box(fx * SW, fy * SH)
                if any(_on(tb, b, 8) for b in boxes):
                    return True
                return any(abs(fx * SW - ox) < 2 * THING_R - 4 and abs(fy * SH - oy) < 2 * THING_R - 4 for ox, oy in others)

            if not bad(x, y):
                continue
            best = None
            for r in range(1, 60):
                for dx in range(-r, r + 1):
                    for dy in (-r, r) if abs(dx) != r else range(-r, r + 1):
                        fx, fy = round(x + dx * .01, 2), round(y + dy * .01, 2)
                        if not bad(fx, fy):
                            d = (dx * dx + (dy * 1.5) ** 2)
                            if best is None or d < best[0]:
                                best = (d, fx, fy)
                if best:
                    break
            if best:
                cur[i] = [w, best[1], best[2]]
                moved = True
        if not moved:
            break
    return [tuple(s) for s in cur]
