"""HSK 3, chapters 13 to 16 (see panels_h3a.py)"""

from .ink import (INK, WHITE, SEAL, INDIGO, JADE, OCHRE, SUN, ORANGE, PINK, PURPLE, WOOD, WOOD_D, SKYW, WATER, GREY, GREY_L, circ, ell, rect, path, line,
                  flat, dot, tr)
from .cast import person, huhu
from .panels import NI, WALK, GRASS, SKY, sign, area, arrow, suitcase, OPEN_MAP
from .stagekit import (at, wd, wc, room, outside, sun, moon, cloud, drops, flakes, window, board, clock, table, counter, building, tree, say, think, ask, cross, tag, unseen, book, heart, lantern)
from .panels_h1b import _halves
from .panels_h2 import SUNNY, note, ringing, _phone, HUNDRED, _rail
from .panels_h2b import bolt, bed, lying, _no
from .panels_h3a import held, day, bars, carton, _bedroom, courier
from .panels_h3b import TICK, big_phone, cake, _office, screen
from .panels_h3c import SM, _flat


# ---------------------------------------------------------------- 13 Merencanakan liburan bersama
def old_house(x, y, w, h, fill="#F6E3B8", lamp=True):
    """a house of the old street: a curved tile roof, red lanterns"""
    c = x + w / 2
    return (rect(x, y - h, w, h, fill, 1, 1.8) + path(f"M{x - 9} {y - h + 4}Q{x + 4} {y - h - 4} {x + 8} {y - h - 18}H{x + w - 8}Q{x + w - 4} {y - h - 4} {x + w + 9} {y - h + 4}Z", "#5E6A78", 1.8)
            + rect(c - 9, y - 30, 18, 30, "#7E3B2A", 1, 1.6) + rect(x + 6, y - h + 14, 13, 14, WHITE, 1, 1.2) + rect(x + w - 19, y - h + 14, 13, 14, WHITE, 1, 1.2)
            + (ell(x + 5, y - h + 40, 5, 6, SEAL, 1.4) + ell(x + w - 5, y - h + 40, 5, 6, SEAL, 1.4) if lamp else ""))


def old_street(x, y, s=1.0, n=3):
    return tr("".join(old_house(i * 62, 0, 50, 58 + (i % 2) * 14, ("#F6E3B8", "#F1EBDF", "#F3D9C3")[i % 3]) for i in range(n)), x, y, s)


def h3_13_1():
    """下个月可以休息三天，你想去海边，还是去老街看看？ / 我想去老街走走。"""
    cal = rect(10, 10, 74, 60, WHITE, 3) + rect(10, 10, 74, 11, SEAL, 2, 1.4) + "".join(rect(16 + (i % 5) * 13, 27 + (i // 5) * 13, 10, 10, SUN if 6 <= i <= 8 else GREY_L, 2, 1) for i in range(15))
    return (room("#E8EEF2", "#CFC9C0") + cal + person("liuxiaolu", 94, 197, 1.12, mood="talk", arm="point") + say(154, 44, 108, 62, 106, 92, wc("海", 128, 44, 44) + sign("？", 156, 54, 24, SEAL) + old_street(172, 66, .52, 1)) + person(NI, 256, 197, 1.12, arm="wave") + say(292, 44, 108, 62, 264, 92, old_street(249, 68, .56, 3))
            + at("街", 292, 48, 52, 32) + at("放假 假期", 47, 40, 44, 36))


def fast_train(x, y, s=1.0):
    """a high-speed train, its nose to the right at x"""
    return tr(path("M-250 0V-54H-60Q-22 -50 4 -14Q8 0 -4 0Z", WHITE, 2) + path("M-250 -16H2Q8 -4 -4 0H-250Z", INDIGO, 1.6) + "".join(rect(-240 + i * 26, -44, 18, 14, SKYW, 2, 1.3) for i in range(7)) + path("M-52 -48Q-28 -44 -14 -28H-40Z", INK, 1.4) + line("M-250 4H10", 3, GREY), x, y, s)


def h3_13_2():
    """坐高铁去苏州只要两个多小时。 / 每个人两千块应该可以了，我们坐高铁去吧！"""
    return (outside(SUNNY, "#D9D1C7", 128) + tree(26, 128, .8) + old_street(262, 126, .5, 3) + fast_train(268, 146, 1.0) + clock(64, 34, 22, 9) + arrow("M94 34H120M110 25L120 34L110 43", 5) + clock(150, 34, 22, 11, 20) + tag("二千块", 228, 34, 20) + area(-4, 160, 368, 50, WALK) + line("M0 160H360", 1.6)
            + person("liuxiaolu", 84, 198, .78, arm="point", mood="happy") + person(NI, 136, 198, .78, arm="cheer") + at("高铁", 144, 120, 128, 36) + at("只要", 107, 34, 72, 28, own=True))


def h3_13_3():
    """你想住离老街近的宾馆吗？ / 对，住得近，出门比较方便。"""
    return (outside(SUNNY, "#E3DACB", 140) + building(22, 140, 96, 118, "宾馆", "#E3ECF5", INDIGO) + old_street(160, 140, 1.0, 3) + person(NI, 92, 198, .92, arm="point") + person("liuxiaolu", 40, 198, .92, mood="happy") + arrow("M134 172H200M187 160L200 172L187 184", 7) + at("宾馆", 70, 82, 54, 64))


def h3_13_4():
    """我在网上买高铁票，你找一找宾馆和好吃的地方。 / 我今天晚上找好了发给你。"""
    return (_flat("night") + person("liuxiaolu", 122, 208, 1.12, arm="point", mood="laugh", bust=True) + person(NI, 246, 208, 1.12, arm="point", bust=True) + table(20, 346, 154) + screen(182, 154, 58, wc("高铁", 182, 126, 36)) + screen(310, 154, 58, wc("宾馆", 310, 126, 28))
            + say(174, 42, 72, 52, 132, 96, wc("票", 174, 42, 44)) + say(300, 42, 104, 54, 256, 96, wc("宾馆", 276, 42, 38) + wc("面条", 322, 42, 36)) + at("开心", 122, 116, 34, 34))


def h3_13_5():
    """您是第一次来吗？想去哪些地方看看？ / 我想去最有名的地方看看。"""
    post = rect(150, 10, 84, 82, "#CFE3F2", 3, 2) + path("M150 82L176 40L192 66L206 48L234 82V92H150Z", "#8DAE8F", 1.8) + sun(216, 28, 6) + tr(path("M0 -11L3.2 -3.6L11 -3.4L5 1.6L7 9.4L0 5L-7 9.4L-5 1.6L-11 -3.4L-3.2 -3.6Z", SUN, 1.4), 170, 26, 1.0)
    return (room("#F6EADB", "#DFC9A8") + rect(18, 12, 112, 34, JADE, 3) + sign("欢迎", 74, 38, 26) + post + person("woman", 74, 208, 1.12, arm="point", mood="talk", bust=True) + counter(6, 160, 154) + wd("地图", 134, 151, 38) + person(NI, 246, 197, 1.12) + person("wangdan", 314, 197, 1.12, mood="happy") + at("有名", 192, 50, 52, 50))


def boat(cx, y, w=130, riders=""):
    k = w / 130
    return riders + tr(path("M-65 -22Q-58 10 -30 12H30Q58 10 65 -22Q40 -10 0 -10Q-40 -10 -65 -22Z", WOOD_D, 2.2), cx, y, k)


def h3_13_6():
    """最有名的是这条河，可以坐船看两边。 / 请给我两张船票，我和朋友一起。"""
    tk = lambda x, y, r: tr(rect(-22, -13, 44, 26, "#CFE3F2", 3, 1.6) + wc("船", 0, 0, 22), x, y, 1, rot=r)
    return (outside(SUNNY, WATER, 104) + old_street(-6, 104, .84, 3) + old_street(222, 104, .84, 3) + "".join(line(f"M{x} {y}q8 -6 16 0t16 0", 2, WHITE) for x, y in ((20, 130), (300, 126), (60, 184), (280, 180), (150, 190), (16, 160), (316, 154)))
            + boat(180, 164, 190, person(NI, 150, 176, .96, arm="wave", bust=True) + person("liuxiaolu", 212, 176, .96, arm="point", mood="happy", bust=True)) + tk(176, 26, -8) + tk(200, 40, 8)
            + at("船", 180, 154, 100, 34) + at("河", 180, 146, 176, 48) + at("张", 188, 32, 38, 26))


def fall_tree(cx, base, s=1.0, c=ORANGE):
    return tree(cx, base, s).replace("#5E9E6E", c)


def h3_13_7():
    """现在是秋天，山上的树都很漂亮。您喜欢爬山吗？ / 山上能照相吗？"""
    mt = path("M-10 200L104 66L170 126L250 34L380 200Z", "#A9B98A", 2.2)
    return (outside(SUNNY, GRASS, 196) + cloud(50, 32, .8) + mt + "".join(fall_tree(x, y, s, c) for x, y, s, c in ((40, 172, .8, SUN), (110, 120, .7, ORANGE), (310, 150, .8, ORANGE), (338, 186, .9, SUN), (290, 112, .6, SEAL))) + line("M70 200Q150 176 190 150T250 60", 5, "#E9D3AE")
            + person("suhaimi", 150, 192, .86, arm="point", mood="happy") + person(NI, 214, 168, .8, arm="point", flip=False) + wc("照相机", 330, 34, 40)
            + at("山", 250, 82, 74, 52) + at("树 秋天", 110, 94, 30, 34) + at("爬", 182, 136, 70, 56) + at("照相 照 拍照", 330, 34, 26, 22))


def h3_13_8():
    """最好下午四点上去，太阳下山的时候特别漂亮。我在地图上给您画一下。"""
    m = rect(120, 98, 172, 56, "#FBF3E6", 3, 2) + line("M163 98V154M206 98V154M249 98V154", 1) + line("M134 144Q170 118 200 136T276 110", 3.4, SEAL) + path("M250 128L268 104L284 128Z", "#8DAE8F", 1.4) + circ(134, 144, 4, INDIGO, 1.2)
    sky = rect(118, 8, 176, 78, "#F3C9A0", 4, 2) + path("M118 74L170 34L214 70L250 44L294 78V86H118Z", "#7D8F78", 1.8)
    s0 = rect(118, 8, 176, 78, "#F3C9A0", 4, 2) + circ(214, 52, 17, "#E8603C", 1.8) + path("M118 72L170 40L214 68L250 52L294 76V86H118Z", "#7D8F78", 1.8)
    return (room("#F6EADB", "#DFC9A8") + s0 + clock(326, 40, 24, 4) + person("woman", 74, 208, 1.12, arm="point", mood="happy", bust=True) + counter(6, 306, 156) + tr(m, 0, 0) + person(NI, 330, 197, 1.05, arm="point", flip=True) + at("太阳 特别", 214, 46, 30, 32))


def h3_13_p1():
    """我们坐高铁去老街。"""
    return (outside(SUNNY, "#D9D1C7", 150) + old_street(222, 150, .78, 3) + fast_train(222, 170, .92) + arrow("M60 78H150M136 66L150 78L136 90", 8)
            + person("aina", 276, 198, .72, arm="cheer", mood="happy") + person("wangdan", 322, 198, .72, arm="wave", mood="happy"))


def h3_13_p2():
    """他用手机拍照。"""
    return (outside(SUNNY, GRASS) + "".join(fall_tree(x, 156, 1.0, c) for x, c in ((204, ORANGE), (330, SUN))) + person("suhaimi", 90, 197, 1.2, arm="point", mood="happy") + wc("手机", 132, 100, 34) + line("M150 92l12 -6M152 102h13M150 112l12 6", 2.6, SUN) + person("aina", 266, 197, 1.2, arm="cheer", mood="happy") + at("拍照", 120, 106, 54, 40))


def h3_13_p3():
    """她用筷子吃面条。"""
    st = line("M196 92L224 128M206 88L230 126", 3.4, WOOD_D)
    return (room("#F3E0CC", "#E3C9A3") + lantern(40) + lantern(320) + person("aina", 176, 212, 1.4, arm="eat", mood="laugh", bust=True) + table(50, 310, 154) + wd("面条", 232, 156, 62))


# ---------------------------------------------------------------- 14 Tidak ada air panas dua hari
def shower(x, y, hot=False):
    """a shower and its tap: blue drops, or steam"""
    pipe = line(f"M{x} {y + 104}V{y}H{x + 26}V{y + 8}", 4.4, GREY) + path(f"M{x + 12} {y + 16}L{x + 18} {y + 8}H{x + 34}L{x + 40} {y + 16}Z", GREY_L, 1.8)
    w = line("".join(f"M{x + 16 + i * 7} {y + 22 + (i % 2) * 5}v12M{x + 16 + i * 7} {y + 44 + (i % 2) * 5}v12M{x + 16 + i * 7} {y + 66 + (i % 2) * 5}v12" for i in range(4)), 2.4, "#D97B4F" if hot else INDIGO)
    st = line(f"M{x + 50} {y + 60}q7 -8 0 -16t0 -16M{x + 64} {y + 66}q7 -8 0 -16t0 -16", 3, "#E8A07C") if hot else ""
    knob = circ(x, y + 58, 9, SEAL if hot else INDIGO, 2)
    return pipe + w + st + knob


def _bath(x0=-4, w=368):
    tiles = line("".join(f"M{x} -4V150" for x in range(int(x0) + 30, int(x0 + w), 30)) + "".join(f"M{x0} {y}h{w}" for y in (22, 54, 86, 118)), .8, "#C3D5DE")
    return area(x0, -4, w, 154, "#E3EEF2") + tiles + area(x0, 150, w, 60, "#C9D6DC") + line(f"M{x0} 150h{w}", 1.6)


def h3_14_1():
    """你说房子里什么东西坏了？ / 洗澡没有热水了，已经两天了。"""
    return (_halves(_bath(-4, 206), _cosy2(200), 200) + shower(24, 26) + person(NI, 134, 197, 1.12, arm="phone") + held(NI, 134) + bars(50, 24, 1.2) + person("elder", 282, 197, 1.12, arm="phone", mood="talk") + held("elder", 282) + say(296, 42, 76, 58, 286, 92, wc("房子", 296, 42, 46))
            + at("洗澡", 50, 78, 40, 64) + at("房子", 296, 42, 32, 32))


def _cosy2(x0):
    return area(x0, -4, 370 - x0, 154, "#F6EBDD") + area(x0, 150, 370 - x0, 60, "#E0CBA8") + line(f"M{x0} 150H360", 1.6)


def h3_14_2():
    """冷水有没有问题？ / 冷水没问题，只是水一直不热。"""
    tap = lambda x, c, ok: rect(x - 34, 12, 68, 88, WHITE, 5, 1.8) + line(f"M{x - 18} 44H{x + 6}Q{x + 14} 44 {x + 14} 54", 7, GREY) + circ(x - 10, 34, 8, c, 1.8) + line(f"M{x + 14} 62v8M{x + 14} 76v8", 3.4, INDIGO)
    return (_bath() + tap(104, INDIGO, 1) + TICK(74, 82, 1.0) + tap(188, SEAL, 0) + cross(172, 82, 9) + person(NI, 272, 197, 1.12, arm="phone") + held(NI, 272) + at("只是 一直", 188, 56, 42, 48))


def h3_14_3():
    """他明天下午两点有时间，你在家吗？ / 我在家，请他来以前给我打个电话。"""
    return (_halves(_cosy2(-4), _flat2(180)) + person("elder", 76, 197, 1.12, arm="phone", mood="talk") + held("elder", 76) + say(82, 42, 112, 60, 80, 92, day(54, 42, "明天", 42, 42) + clock(108, 42, 21, 2)) + person(NI, 266, 197, 1.12, arm="phone") + held(NI, 266) + say(276, 42, 92, 56, 268, 92, wc("电话", 254, 42, 36) + wc("门", 298, 42, 38))
            + at("以前", 276, 42, 50, 34))


def _flat2(x0):
    return area(x0, -4, 370 - x0, 154, "#E9E1EE") + area(x0, 150, 370 - x0, 60, "#D8C6B0") + line(f"M{x0} 150H360", 1.6)


def h3_14_4():
    """修的钱都是我的。还有别的东西坏了吗？ / 别的地方都很好，谢谢您！"""
    ok = "".join(wc(h, x, 40, z) + TICK(x + 10, 58, .62) for h, x, z in (("灯", 236, 36), ("冰箱", 278, 36), ("洗衣机", 322, 36)))
    return (_halves(_cosy2(-4), _flat2(180)) + person("elder", 84, 197, 1.12, arm="point", mood="happy", flip=False) + note(132, 116, "一百", HUNDRED, .95) + rect(212, 12, 136, 60, WHITE, 12, 1.8) + ok + person(NI, 266, 197, 1.12, arm="phone") + held(NI, 266) + at("别的", 280, 42, 74, 36) + at("声", 266, 100, 30))


def toolbox(cx, base, s=1.0):
    return tr(path("M-12 -26V-34H12V-26", "none", 3) + rect(-26, -26, 52, 26, SEAL, 3) + line("M-26 -15H26", 1.8) + rect(-5, -19, 10, 8, SUN, 1, 1.4), cx, base, s)


def wrench(cx, cy, s=1.0, rot=0):
    return tr(line("M0 -4V26", 6, GREY) + path("M-8 -16V-6Q-8 0 0 0Q8 0 8 -6V-16L3 -10H-3Z", GREY, 1.6), cx, cy, s, rot=rot)


def h3_14_5():
    """我是来看热水的。听说洗澡没有热水，是吗？ / 冬天用冷水洗澡太冷了。"""
    return (room("#F1EBDF", "#DDD0BA") + rect(14, 26, 84, 126, WOOD_D, 2) + rect(22, 34, 68, 118, "#D5E0EA", 1, 1.4) + flakes(30, 44, 84, 140, 18) + person("clerk", 106, 197, 1.12, mood="talk") + toolbox(152, 197, 1.1) + person(NI, 238, 197, 1.12) + say(260, 44, 96, 62, 246, 92, wc("洗澡", 238, 44, 44) + wc("雪", 284, 44, 40))
            + at("冬天", 56, 92, 42, 62) + at("听说", 260, 44, 54, 38))


def h3_14_6():
    """问题不大，有个小东西坏了，差不多半个小时。 / 我在家等，一边等一边做饭。"""
    left = _bath(-4, 188)
    right = _cosy2(180)
    stove = rect(286, 150, 80, 56, WHITE, 2) + rect(280, 144, 90, 8, GREY_L, 2) + rect(300, 122, 48, 20, GREY, 4) + line("M348 128H362", 4) + line("M312 114q5 -6 0 -12M324 114q5 -6 0 -12M336 114q5 -6 0 -12", 2.4, GREY)
    return (_halves(left, right) + line("M132 150V50H112", 4.4, GREY) + circ(132, 92, 11, SEAL, 2) + person("clerk", 72, 197, 1.12, arm="point", mood="smile") + wrench(114, 98, .9, 60) + toolbox(150, 197, .9) + clock(36, 34, 20, 2) + stove + person(NI, 240, 197, 1.12, arm="point") + clock(222, 34, 20, 2, 30)
            + at("一边", 284, 134, 62, 58) + at("差不多", 222, 34, 28))


def h3_14_7():
    """修好了，您打开试试，看看水热不热。 / 热了！终于有热水了！"""
    return (_bath() + shower(176, 26, True) + person("clerk", 84, 197, 1.12, arm="point", mood="happy") + toolbox(40, 197, .9) + person(NI, 266, 197, 1.12, arm="cheer") + person(SM, 322, 197, 1.05, arm="wave", mood="happy") + at("终于", 214, 80, 48, 60))


def h3_14_8():
    """我下个月还要来检查一次。 / 您最好下午来，上午我要上班。"""
    b = rect(188, 10, 158, 72, WHITE, 12, 1.8) + line("M267 16V76", 1.2) + sign("上午", 212, 36, 18, INK) + clock(246, 34, 14, 9) + cross(226, 62, 9) + sign("下午", 292, 36, 18, INK) + clock(328, 34, 14, 3) + TICK(300, 60, .9)
    return (room("#F1EBDF", "#DDD0BA") + rect(14, 26, 84, 126, WOOD_D, 2) + rect(22, 34, 68, 118, SUNNY, 1, 1.4) + person("clerk", 116, 197, 1.12, mood="talk", arm="wave") + toolbox(66, 197, 1.0) + b + path("M250 81L248 96L262 81", WHITE, 1.8) + person(NI, 244, 200, 1.0, arm="point") + at("最好", 306, 46, 42, 36))


def h3_14_p1():
    """太晚了，我得回家了。"""
    return (area(-4, -4, 368, 154, "#33436C") + area(-4, 150, 368, 60, "#A79F9B") + line("M0 150H360", 1.6) + moon(46, 36, 12) + dot(90, 26, 1.6, SUN) + dot(220, 40, 1.6, SUN) + dot(330, 24, 1.6, SUN) + building(16, 150, 104, 88, "饭店", "#F6E3D3", SEAL) + clock(176, 48, 26, 11) + person("wangdan", 168, 197, 1.12, arm="wave", mood="talk") + wd("家", 304, 152, 78)
            + arrow("M206 170H262M248 158L262 170L248 182", 7))


def h3_14_p2():
    """他们得搬家了。"""
    van = rect(214, 74, 102, 82, WHITE, 3, 2.2) + path("M316 100H338Q350 104 354 126V156H316Z", INDIGO, 2) + path("M322 108H336Q343 112 345 126H322Z", SKYW, 1.6) + circ(244, 158, 14, INK) + circ(244, 158, 5, GREY_L, 1.2) + circ(326, 158, 14, INK) + circ(326, 158, 5, GREY_L, 1.2) + carton(248, 146, .62) + carton(288, 146, .62)
    return (outside(SUNNY, "#CFC8C0", 150) + wd("房子", 54, 152, 96) + van + person("suhaimi", 146, 197, 1.12, arm="hold", mood="happy", hold=carton(0, 20, .62)) + person("liuxiaolu", 86, 197, 1.05, arm="point", mood="talk") + at("搬家", 220, 126, 134, 64))


def h3_14_p3():
    """太热了，得开空调。"""
    return (room("#FBE9D6", "#E3C9A3") + wc("空调", 226, 48, 92) + person("aina", 118, 197, 1.2, arm="point", mood="worry") + huhu(222, 192, 1.25, "sleep") + line("M88 72q-5 7 0 11q5 -4 0 -11M152 70q-5 7 0 11q5 -4 0 -11", 2.2, INDIGO) + sun(38, 38, 13) + at("空调", 226, 40, 58, 36))


# ---------------------------------------------------------------- 15 Membeli mantel untuk Ayah
BLACK, BLUE = "#3A3432", "#3E6FA8"


def coat(cx, cy, s=1.0, fill=BLACK):
    """a long winter coat"""
    return tr(path("M-14 -40L-24 -34L-38 14L-26 18L-22 4V42H22V4L26 18L38 14L24 -34L14 -40L0 -26Z", fill, 2 / s) + line("M0 -26V42", 1.6 / s, GREY_L if fill == BLACK else INK) + "".join(circ(5, y, 2, SUN, .8) for y in (-10, 6, 22)) + path("M-14 -40L0 -26L14 -40L18 -28L4 -14L0 -20L-4 -14L-18 -28Z", fill, 1.4 / s), cx, cy, s)


def _store(goods=""):
    return room("#F4E9EC", "#DCCFC4") + rect(16, 10, 96, 34, PURPLE, 3) + sign("衣服", 64, 36, 25) + goods


def dadpic(cx, base, s=1.0, fat=1.0, shirt_=None):
    b = unseen(lambda: person("dad", 0, 0, 1.0))
    return f'<g transform="translate({cx} {base}) scale({s * fat:g} {s:g})">{b}</g>'


def h3_15_1():
    """冬天的大衣刚到，您是给自己买还是给家里人买？ / 我想给我爸爸买一件大衣。"""
    return (_store(_rail(118, 222, 26) + coat(146, 76, .92) + coat(192, 76, .92, BLUE)) + person("woman", 70, 197, 1.12, arm="point", mood="talk") + person(NI, 252, 197, 1.12) + person("liuxiaolu", 322, 197, 1.12, mood="happy") + say(286, 42, 104, 62, 262, 92, dadpic(262, 70, .5) + coat(306, 44, .54))
            + at("大衣", 168, 76, 58, 44))


def h3_15_2():
    """您爸爸大概多高？ / 他一米七五，不太胖。"""
    rul = rect(196, 12, 12, 92, SUN, 1, 1.6) + line("".join(f"M196 {20 + i * 10}h{7 if i % 2 else 4}" for i in range(9)), 1.2) + sign("一米七五", 162, 40, 16, SEAL) + line("M130 24H196", 2.4, SEAL)
    p = rect(122, 6, 226, 106, WHITE, 10, 1.8) + rul + dadpic(232, 104, .74, .72) + dadpic(272, 104, .74) + dadpic(320, 104, .74, 1.42) + f'<rect x="250" y="16" width="44" height="93" rx="8" fill="none" stroke="{SEAL}" stroke-width="3.4"/>'
    return (_store() + tr(p, 235 * .18, 0, .82) + person("woman", 70, 197, 1.12, mood="talk") + person(NI, 214, 197, .98, arm="point")
            + at("米", 175, 28, 34, 16) + at("胖", 305, 54, 26, 40) + at("瘦", 232.5, 54, 17, 40))


def h3_15_3():
    """穿这个号就合适。我们有黑色和蓝色的。 / 就要黑色吧。"""
    return (_store(_rail(122, 262, 14) + line("M160 14v14M224 14v14", 2) + coat(160, 74, 1.12) + coat(224, 74, 1.12, BLUE)) + person("woman", 70, 197, 1.12, arm="point", mood="talk") + person(NI, 300, 197, 1.12, arm="point", flip=True) + f'<rect x="114" y="20" width="92" height="110" rx="10" fill="none" stroke="{SEAL}" stroke-width="3.6"/>'
            + at("合适", 160, 74, 50, 58) + at("蓝", 224, 74, 44, 56))


def h3_15_4():
    """如果穿了不合适，一个星期里都可以来换。 / 我用手机给钱吧。"""
    back = circ(186, 46, 34, WHITE, 1.8) + f'<path d="M166 40A22 22 0 0 1 206 38M206 54A22 22 0 0 1 166 56" fill="none" stroke="{SEAL}" stroke-width="4.4" stroke-linecap="round"/>' + line("M208 26L207 39L195 36M164 68L165 55L177 58", 4.4, SEAL) + coat(186, 47, .36)
    clothes = "".join(wc(h, x, y, z) for h, x, y, z in (("上衣", 252, 32, 40), ("衬衫", 306, 32, 44)))
    return (_store() + back + line("M226 12H338", 3.4, WOOD_D) + clothes + person("woman", 74, 208, 1.12, arm="point", mood="happy", bust=True) + counter(6, 196, 154) + person(NI, 250, 197, 1.12, arm="point", flip=True) + big_phone(206, 112, 22) + person("liuxiaolu", 324, 197, 1.12, mood="happy")
            + at("换", 186, 46, 38) + at("上衣", 252, 32, 26, 24) + at("衬衫", 306, 32, 28, 26) + at("怕"))


def h3_15_5():
    """我上个星期买的大衣，我爸爸穿了有点小。"""
    tight = unseen(lambda: person("dad", 276, 84, .72, mood="worry")) + coat(276, 48, .48)
    return (_store() + person("woman", 74, 208, 1.12, mood="talk", bust=True) + counter(6, 160, 154) + coat(128, 122, .56) + person(NI, 198, 197, 1.12, arm="point", flip=True) + say(288, 47, 104, 82, 222, 98, tight + bars(306, 28, .9)) + at("还", 128, 120, 26, 30, own=True))


def h3_15_6():
    """您想换大一点的吗？ / 对，请给我换大一点的。"""
    return (_store() + coat(170, 66, .8) + arrow("M208 62H238M226 50L238 62L226 74", 6) + coat(290, 62, 1.18) + person("woman", 70, 197, 1.12, arm="point", mood="talk") + person(NI, 206, 197, .98, arm="wave") + at("大小", 230, 62, 108, 58))


def h3_15_7():
    """黑色的大一号没有了，您要不要试试蓝色的？ / 可以，我爸爸也喜欢这个颜色。"""
    mirror = rect(272, 14, 74, 140, WOOD, 6) + rect(279, 21, 60, 126, SKYW, 4, 1.4)
    return (_store() + coat(140, 60, .8) + cross(140, 60, 17) + mirror + person("woman", 70, 197, 1.12, arm="point", mood="talk") + person(NI, 214, 197, 1.12) + coat(214, 142, .98, BLUE) + unseen(lambda: person(NI, 309, 150, .8, bust=True)) + coat(309, 106, .7, BLUE) + at("试", 214, 142, 46, 52))


def h3_15_8():
    """这件大一号。如果还不合适，再来找我。 / 好的，谢谢你！"""
    bag = path("M196 112H244L248 160H192Z", PURPLE, 2) + path("M208 112Q208 94 220 94Q232 94 232 112", "none", 3) + sign("衣服", 220, 143, 19)
    return (_store() + person("woman", 128, 197, 1.12, arm="point", mood="happy") + bag + person(NI, 284, 197, 1.12, arm="wave") + wc("裙子", 166, 40, 46) + wc("裤子", 222, 40, 46) + line("M136 12H252", 3.4, WOOD_D) + at("裙子", 166, 40, 28, 28))


def h3_15_p1():
    """如果冷，就穿大衣。"""
    return (outside("#D5E0EA", "#EEF2F5") + flakes(10, 10, 350, 140, 34) + person("wangdan", 180, 197, 1.3, mood="happy") + coat(180, 137, 1.28))


def h3_15_p2():
    """如果热，就穿短裤。"""
    pants = path("M-13 -44H13L15 -24H2L0 -32L-2 -24H-15Z", OCHRE, 1.6) + rect(-13, -24, 9, 20, "#A9704A", 3, 1.6) + rect(4, -24, 9, 20, "#A9704A", 3, 1.6)
    return (outside(SUNNY, "#F1DDB0") + sun(300, 42, 18) + tree(48, 156, 1.1) + person("suhaimi", 180, 197, 1.3, arm="cheer", mood="happy") + tr(pants, 180, 197, 1.3) + at("短裤 短", 180, 152, 32, 22))


def h3_15_p3():
    """如果去跑步，就穿这双鞋。"""
    return (outside(SUNNY, GRASS) + tree(320, 154, 1.0) + person("liuxiaolu", 110, 197, 1.2, arm="point", mood="happy") + wd("鞋", 190, 176, 62) + wd("鞋", 236, 186, 62) + say(196, 46, 90, 66, 134, 92, wc("跑步", 196, 46, 56)) + at("双 鞋", 214, 164, 62, 32))


# ---------------------------------------------------------------- 16 Kebiasaan tidur & sehat
def night_bed(cx, cy, w=70, k=NI):
    """someone asleep, for a bubble"""
    b, over = bed(0, 80, 176, PURPLE)
    s = w / 176
    return unseen(lambda: tr(b + lying(k, 0, 80) + over, cx - w / 2, cy - 40 * s, s))


def h3_16_1():
    """你最近看起来身体特别好！ / 我最近每天十一点以前睡觉，早上还去跑步。"""
    return (_office() + person("liuxiaolu", 86, 197, 1.12, arm="point", mood="talk") + person(NI, 200, 197, 1.12, arm="cheer") + say(200, 42, 174, 62, 200, 92, night_bed(148, 50, 58) + clock(196, 42, 19, 11) + wc("跑步", 250, 42, 46))
            + at("最近 健康", 200, 124, 42, 70))


def h3_16_2():
    """我昨天看手机，看到一点才睡。你有什么好办法？ / 我睡觉以前把手机放在别的房间。"""
    return (room("#E8EEF2", "#CFC9C0") + person("liuxiaolu", 84, 197, 1.12, mood="worry") + say(118, 42, 116, 60, 92, 92, wc("手机", 86, 42, 40) + moon(112, 30, 7) + clock(146, 42, 21, 1)) + person(NI, 246, 197, 1.12) + say(266, 42, 144, 60, 254, 92, wc("手机", 216, 42, 34) + arrow("M232 42H246M240 36L246 42L240 48", 3.4) + wc("门", 262, 42, 38) + line("M282 20V64", 1.2) + wc("书", 310, 42, 38))
            + at("才", 146, 42, 28) + at("办法 习惯", 266, 42, 76, 36))


def h3_16_3():
    """你吃饭有什么要注意的吗？ / 我多吃水果，少喝奶茶，每天都吃早饭。"""
    return (_office() + rect(104, 8, 188, 84, WHITE, 14, 1.8) + wc("水果", 138, 50, 54) + TICK(150, 80, .7) + wc("奶茶", 198, 48, 46) + cross(202, 74, 9) + wc("早饭", 256, 50, 52) + TICK(268, 80, .7) + path("M206 91L212 104L222 91", WHITE, 1.8) + person("liuxiaolu", 84, 197, 1.05, mood="smile") + person(NI, 214, 197, .94, arm="wave"))


def h3_16_4():
    """我从今天晚上开始也试试早睡！我们一起坚持。"""
    left = area(-4, -4, 188, 210, "#3E3A5E") + area(-4, 156, 188, 50, "#5A5273") + line("M0 156H180", 1.6)
    right = area(180, -4, 190, 210, "#33436C") + area(180, 156, 190, 50, "#52618A") + line("M180 156H360", 1.6)
    b1, o1 = bed(-34, 180, 200, PURPLE)
    b2, o2 = bed(196, 180, 200, INDIGO)
    return (_halves(left, right) + clock(140, 40, 22, 11) + moon(44, 40, 12) + clock(330, 40, 22, 11) + b1 + lying("liuxiaolu", -34, 180) + o1 + b2 + lying(NI, 196, 180) + o2 + line("M214 24V44", 2) + path("M200 60L208 44H220L228 60Z", "#8D8AA0", 1.8)
            + at("坚持", 180, 120, 160, 60) + at("关 灯", 214, 50, 26, 24, own=True))


def _park():
    return outside(SUNNY, GRASS, 146) + tree(34, 148, 1.1) + tree(84, 146, .8) + tree(330, 148, 1.1) + sun(278, 30, 10) + rect(226, 126, 50, 6, WOOD, 1, 1.8) + rect(226, 112, 50, 6, WOOD, 1, 1.8) + line("M234 112V146M268 112V146", 2.6)


def _run(k, x, y, s=1.0, mood="happy"):
    return line(f"M{x - 34 * s:.0f} {y - 60 * s:.0f}h-14M{x - 32 * s:.0f} {y - 44 * s:.0f}h-20M{x - 34 * s:.0f} {y - 28 * s:.0f}h-12", 2.4, GREY) + person(k, x, y, s, arm="point", legs="walk", mood=mood)


def h3_16_5():
    """下班以后你要去跑步吗？ / 好啊，我们一起去公园跑步吧。"""
    return (_office() + clock(120, 38, 22, 5, 30) + person("liuxiaolu", 90, 197, 1.12, arm="point", mood="happy") + person(NI, 206, 197, 1.12, arm="wave") + say(236, 42, 108, 62, 216, 92, wc("公园", 236, 42, 62)) + at("公园", 236, 42, 60, 38))


def h3_16_6():
    """你每次跑多长时间？ / 我们先跑半个小时，慢一点。"""
    return _park() + clock(160, 40, 26, 6, 30) + _run("liuxiaolu", 140, 197, 1.05, "worry") + _run(NI, 238, 197, 1.05) + at("锻炼 练 健康", 190, 142, 100, 54)


def h3_16_7():
    """跑完我们去吃点东西吧，我请客。 / 但是我们不要吃得太多！"""
    return (room("#F3E0CC", "#E3C9A3") + rect(20, 14, 84, 34, SEAL, 3) + sign("饭店", 62, 40, 25) + person("liuxiaolu", 110, 208, 1.12, arm="wave", mood="happy", bust=True) + person(NI, 250, 208, 1.12, arm="wave", bust=True) + table(40, 320, 154) + wd("面条", 156, 155, 36) + wd("面条", 204, 155, 36)
            + say(290, 42, 100, 62, 260, 96, "".join(wc(h, x, y, 25) for h, x, y in (("饺子", 262, 32), ("鱼", 290, 32), ("肉", 318, 32), ("包子", 276, 54), ("米饭", 306, 54))) + cross(290, 44, 15)))


def h3_16_8():
    """那我们明天也一起跑，怎么样？ / 好啊，我们一起坚持！"""
    return _park() + day(180, 40, "明天", 52, 50, on=True) + person("liuxiaolu", 134, 197, 1.12, arm="wave", mood="happy") + person(NI, 226, 197, 1.12, arm="wave", flip=True) + at("坚持", 180, 120, 46, 40)


def h3_16_p1():
    """外卖看起来很好吃。"""
    bag = path("M176 92H224L228 142H172Z", "#E9CF9B", 2) + path("M188 92Q188 78 200 78Q212 78 212 92", "none", 2.6) + wc("面条", 200, 120, 32)
    return (room("#E9E3D6", "#CFC4B2") + rect(268, 28, 78, 124, WOOD_D, 2) + rect(276, 36, 62, 116, "#F6EBDD", 1, 1.4) + courier(122, 197, 1.15, arm="point", mood="happy") + bag + person("wangdan", 276, 197, 1.15, arm="cheer", mood="happy") + at("外卖", 200, 112, 36, 40))


def h3_16_p2():
    """他看起来很累。"""
    return (room("#E8EEF2", "#CFC9C0") + window(20, 14, 60, 58, "night") + clock(292, 42, 24, 11) + person("suhaimi", 160, 212, 1.4, mood="worry", bust=True) + table(50, 310, 156) + screen(250, 156, 70) + wd("书", 86, 157, 40) + wd("咖啡", 204, 157, 24))


def h3_16_p3():
    """小狗看起来很开心。"""
    return (_park() + wd("狗", 206, 192, 92) + person("aina", 112, 197, 1.2, arm="point", mood="laugh") + heart(238, 92, 1.0) + at("养", 206, 156, 54, 44))
