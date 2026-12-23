"""HSK 3, chapters 1 to 4: eleven pictures a chapter (the second dialogue has its own four, -5 to -8)"""

from .ink import (INK, WHITE, SEAL, INDIGO, JADE, OCHRE, SUN, ORANGE, PURPLE, WOOD, WOOD_D, SKYW, WATER, GREY, GREY_L, circ, ell, rect, path, line,
                  flat, dot, tr)
from .cast import person, huhu
from .panels import NI, WALK, GRASS, SKY, sign, area, arrow, suitcase
from .stagekit import (at, wd, wc, room, outside, sun, moon, cloud, window, board, clock, table, counter, building, tree, say, think, ask, cross, tag, unseen, chair)
from .panels_h1b import _halves
from .panels_h2 import SUNNY, note, ringing, _phone, HUNDRED
from .panels_h2b import bolt, bed, lying, _no, _pharmacy, BALL


def held(k, x, s=1.12, flip=False):
    """a phone in the raised hand of someone at x"""
    return _phone(x + (-1 if flip else 1) * 12 * s - 3.5, 197 - 84 * s - 6)


def day(cx, cy, text, w=46, h=46, on=False, body=""):
    """a calendar leaf: its day, a red frame when it is the one"""
    s = rect(cx - w / 2, cy - h / 2, w, h, WHITE, 3, 1.8) + rect(cx - w / 2, cy - h / 2, w, 9, SEAL if on else GREY, 2, 1.4)
    k = min(20, (w - 6) / max(1, len(text)))
    s += (sign(text, cx, cy + (4 if not body else -h * .02) + k * .4, k, INK) if text else "") + body
    return s + (f'<rect x="{cx - w / 2 - 4}" y="{cy - h / 2 - 4}" width="{w + 8}" height="{h + 8}" rx="6" fill="none" stroke="{SEAL}" stroke-width="3.4"/>' if on else "")


def bars(x, y, s=1.0):
    """something is wrong here"""
    return tr(line("M0 -9L-3 -17M9 -5L16 -11M-9 -5L-16 -11", 2.6, SEAL), x, y, s)


# ---------------------------------------------------------------- 1 Check-in & fasilitas hotel
def _lobby():
    keys = rect(24, 58, 92, 40, WOOD_D, 2) + "".join(line(f"M{34 + i * 18} 66v6", 1.6) + circ(34 + i * 18, 76, 3.4, SUN, 1.2) + line(f"M{34 + i * 18} 80v9", 2, SUN) for i in range(5))
    return room("#F6EADB", "#DFC9A8") + rect(16, 14, 108, 34, "#7A5A2E", 3) + sign("酒店", 70, 40, 26) + keys


def _front_desk(k, mood="talk", arm="down"):
    return _lobby() + person(k, 70, 208, 1.12, arm=arm, mood=mood, bust=True) + counter(4, 142, 154)


def _lift(x, y=150, floor="8", open_=True):
    s = rect(x, y - 112, 64, 112, GREY_L, 2) + rect(x + 14, y - 106, 36, 16, INK, 3) + sign(floor, x + 32, y - 93.5, 13, "#F2B632")
    if open_:
        return s + rect(x + 7, y - 84, 50, 84, "#F3E3C9", 1) + rect(x + 7, y - 84, 9, 84, GREY, 1, 1.6) + rect(x + 48, y - 84, 9, 84, GREY, 1, 1.6)
    return s + rect(x + 7, y - 84, 50, 84, GREY, 1) + line(f"M{x + 32} {y - 84}V{y}", 1.8)


def _bedroom(x0, x1, y, fill=INDIGO):
    """a made hotel bed seen from the side"""
    return (rect(x0, y - 58, 12, 58, WOOD_D, 3) + rect(x0 + 8, y - 32, x1 - x0 - 8, 26, WHITE, 4) + ell(x0 + 32, y - 37, 20, 9, WHITE) + rect(x0 + 62, y - 36, x1 - x0 - 62, 28, fill, 4)
            + line(f"M{x0 + 16} {y - 6}V{y}M{x1 - 8} {y - 6}V{y}", 4))


def h3_01_1():
    """欢迎来我们酒店！ / 我在网上要了一个房间。这是我的护照。"""
    return (_front_desk("woman") + rect(150, 16, 92, 30, SEAL, 3) + sign("欢迎", 196, 39, 23) + person(NI, 200, 197, 1.12, arm="point", flip=True) + wd("护照", 152, 128, 25)
            + person("liuxiaolu", 280, 197, 1.12, mood="happy") + suitcase(326, 197, 1.3) + suitcase(236, 197, 1.3)
            + at("护照", 152, 112, 24) + at("欢迎", 196, 31, 52, 22))


def h3_01_2():
    """您对房间有什么要求吗？ / 请给我一个安静一点的房间。"""
    quiet = _bub_room()
    return (_front_desk("woman", arm="point") + person(NI, 196, 197, 1.12) + person("liuxiaolu", 326, 197, 1.05)
            + think(254, 40, 140, 66, 206, 84, quiet) + at("安静 要求", 254, 40, 74, 36))


def _bub_room():
    return tr(_bedroom(0, 124, 58), 200, 24, .72) + moon(306, 28, 8) + line("M232 18h9l-9 10h9M248 13h7l-7 8h7", 2.4, INDIGO)


def h3_01_3():
    """八楼806很安静。早饭七点到十点在二楼。 / 我最晚几点要离开房间？"""
    b = rect(148, 10, 92, 92, "#2F4A3C", 3) + sign("806", 174, 40, 18) + tr(_bedroom(0, 100, 50), 198, 20, .36) + line("M154 54H234", 1.2, WHITE) \
        + sign("早饭", 172, 74, 15) + wc("早饭", 214, 74, 34) + sign("7-10", 172, 93, 14, SUN)
    return (_front_desk("woman", arm="point") + b + person(NI, 280, 197, 1.12) + say(300, 44, 92, 60, 284, 94, suitcase(280, 62, 1.0) + clock(314, 44, 21, None))
            + at("离开", 300, 44, 50, 36) + at("早饭", 214, 74, 24))


def h3_01_4():
    """早上需要我们叫您起床吗？ / 不用了，我自己能起来。"""
    return (_front_desk("woman") + say(178, 40, 88, 52, 100, 92, wc("电话", 158, 42, 32) + clock(196, 40, 19, 7)) + person(NI, 246, 197, 1.12, arm="wave")
            + say(304, 44, 92, 62, 256, 92, wc("起床", 304, 44, 56)) + at("需要", 178, 40, 50, 32) + at("不用 自己", 304, 44, 50, 36))


def h3_01_5():
    """您好，请问您有什么需要？ / 我的房间里没有水，能送一些上来吗？"""
    left = area(-4, -4, 206, 154, "#E9E1EE") + area(-4, 150, 206, 60, "#D8C6B0") + line("M0 150H200", 1.6) + window(14, 12, 48, 54, "night") + _bedroom(-26, 92, 186, PURPLE)
    right = area(200, -4, 170, 154, "#F6EADB") + area(200, 150, 170, 60, "#DFC9A8") + line("M200 150H360", 1.6) + rect(236, 14, 92, 32, "#7A5A2E", 3) + sign("酒店", 282, 38, 24)
    return (_halves(left, right, 200) + person(NI, 128, 197, 1.12, arm="phone") + held(NI, 128) + say(104, 40, 72, 58, 122, 90, wc("水", 104, 40, 46) + cross(104, 44, 14))
            + person("clerk", 288, 208, 1.12, arm="phone", mood="talk", bust=True) + _phone(298, 105) + counter(212, 366, 154)
            + at("屋子 室", 80, 120, 78, 74))


def h3_01_6():
    """酒店附近有银行吗？ / 出门往右走五分钟就到了，银行旁边还有一个公园。"""
    return (outside(ground="#E3DACB", fy=140) + sun(180, 24, 9) + building(10, 140, 92, 112, "酒店", "#F3E3C9", "#7A5A2E") + building(196, 140, 84, 96, "银行", "#E3ECF5", INDIGO)
            + tree(304, 142, .9) + tree(338, 142, 1.1) + rect(296, 126, 30, 5, WOOD, 1, 1.6) + line("M300 131v9M322 131v9", 2)
            + person(NI, 70, 198, .72, arm="point") + arrow("M112 172H226M214 160L226 172L214 184", 7)
            + at("银行", 238, 92, 48, 54) + at("附近", 148, 118, 142, 74))


def h3_01_7():
    """您需要一张地图吗？ / 好的，请给我一张地图，谢谢。"""
    door = rect(20, 24, 74, 128, WOOD_D, 2) + rect(27, 31, 60, 121, "#F6EADB", 1, 1.4) + sign("806", 57, 20, 13, INK)
    tray = rect(138, 122, 70, 5, GREY_L, 2) + wd("水", 154, 122, 19) + wd("地图", 188, 122, 34)
    return (room("#E9E1EE", "#D8C6B0") + door + person("clerk", 112, 197, 1.12, arm="point", mood="happy") + tray + person(NI, 236, 197, 1.12, arm="wave", flip=True) + _bedroom(280, 420, 190, PURPLE)
            + at("地图", 188, 108, 26) + at("地", 180, 184, 120, 18, own=True))


def h3_01_8():
    """需要我们帮您叫出租车吗？ / 请帮我叫一辆出租车去机场。"""
    days = day(150, 34, "今天", 48, 44) + day(206, 34, "明天", 48, 44) + day(262, 34, "后天", 48, 44)
    return (outside(ground="#D9D1C7", fy=140) + building(4, 140, 100, 122, "酒店", "#F3E3C9", "#7A5A2E") + days + wd("出租车", 264, 180, 128) + person(NI, 160, 197, .98, arm="wave")
            + suitcase(196, 197, 1.1) + person("clerk", 84, 197, .98, arm="wave", mood="happy") + at("辆 出租车", 264, 148, 70, 40) + at("后天", 262, 34, 34, 30))


def h3_01_p1():
    """他走进来了。"""
    door = rect(20, 22, 84, 130, WOOD_D, 2) + rect(28, 30, 68, 122, SUNNY, 1, 1.4)
    clean = "".join(tr(path("M0 -9L2.4 -2.4L9 0L2.4 2.4L0 9L-2.4 2.4L-9 0L-2.4 -2.4Z", SUN, 1.2), x, y, s) for x, y, s in ((176, 34, 1), (330, 40, 1.2), (318, 178, 1), (190, 172, .8)))
    broom = line("M271 76L252 172", 4, WOOD_D) + path("M244 166L260 170L256 194L234 190Z", SUN, 1.8)
    return (room("#EAF1EA", "#DCC9AB") + door + window(196, 18, 66, 60) + person("wangdan", 92, 197, 1.15, arm="wave", mood="happy") + arrow("M126 150H178M166 138L178 150L166 162", 7)
            + person("aina", 298, 197, 1.12, arm="point", mood="happy", flip=True) + broom + clean
            + at("打扫", 272, 136, 52, 66) + at("干净", 230, 176, 116, 24))


def h3_01_p2():
    """我拿出来一个牙刷。"""
    case = rect(96, 128, 168, 62, SEAL, 8) + rect(96, 118, 168, 16, "#7E2E1B", 6) + line("M150 190v6M210 190v6", 5)
    return (room("#F4E9D8") + person("suhaimi", 180, 186, 1.2, arm="cheer", mood="happy") + wc("牙刷", 236, 66, 74) + case + arrow("M292 146V92M280 104L292 92L304 104", 7)
            + at("牙刷", 236, 66, 44, 26))


def h3_01_p3():
    """我们坐电梯上去。"""
    return (room("#EEF0F2", "#D5CFC6") + rect(104, 12, 152, 140, GREY_L, 3) + rect(150, 18, 60, 22, INK, 3) + sign("8层", 180, 35.5, 17, "#F2B632") + rect(116, 46, 128, 106, "#F3E3C9", 1)
            + rect(116, 46, 14, 106, GREY, 1) + rect(230, 46, 14, 106, GREY, 1) + person("liuxiaolu", 156, 196, 1.15, mood="happy", arm="point") + person(NI, 214, 196, 1.15)
            + arrow("M296 130V48M282 62L296 48L310 62", 9) + at("电梯", 180, 98, 82, 90) + at("层", 180, 29, 36, 18))


# ---------------------------------------------------------------- 2 Ke dokter & apotek
def thermo(cx, cy, s=1.0):
    return tr(rect(-4.5, -24, 9, 38, WHITE, 4.5, 1.8) + rect(-1.6, -14, 3.2, 28, SEAL, 1.5, .01) + circ(0, 18, 7.5, SEAL, 1.8) + line("M7 -18h5M7 -10h5M7 -2h5", 1.4), cx, cy, s)


def _clinic(eye=True):
    return (room("#E8F0F2", "#D6DBDA") + rect(16, 14, 56, 34, WHITE, 3) + line("M44 20V42M33 31H55", 8, SEAL)
            + (rect(300, 26, 46, 70, WHITE, 2) + wc("牙", 323, 60, 30) if eye else ""))


def _examined(x=214, mood="smile"):
    """你 on the patient's chair"""
    return person(NI, x, 200, 1.12, legs="sit") + rect(x - 32, 182, 64, 8, INDIGO, 3) + line(f"M{x - 24} 190V202M{x + 24} 190V202", 3.4)


def h3_02_1():
    """请问你哪里不舒服？ / 我有点发烧，而且头很疼。"""
    return (_clinic(False) + person("doctor", 104, 197, 1.12, arm="point", mood="talk") + _examined() + bolt(182, 84) + bolt(246, 84) + thermo(276, 56, 1.35)
            + line("M292 30q6 5 0 10t0 10", 2.6, SEAL) + person("suhaimi", 318, 197, 1.1, mood="worry") + at("发烧", 276, 58, 22, 40) + at("而且 疼", 214, 92, 48, 30))


def h3_02_2():
    """这样几天了？ / 发烧两天了，还没吃过药。"""
    ds = "".join(day(x, 40, t, 56, 52) for x, t in ((140, "前天"), (204, "昨天"), (268, "今天")))
    hot = "".join(line(f"M{x - 12} 76v10M{x} 74v14M{x + 12} 76v10", 3, SEAL) for x in (204, 268))
    return (_clinic(False) + ds + hot + person("doctor", 84, 197, 1.12, mood="talk") + _examined(204) + wd("药", 296, 150, 44) + cross(294, 130, 15) + table(262, 332, 152)
            + at("前天", 140, 40, 38, 34) + at("药", 296, 130, 32, 28))


def h3_02_3():
    """只是感冒，我给你开一点感冒药，饭后吃。 / 吃饭要注意什么？"""
    first = rect(134, 10, 130, 60, WHITE, 6) + wc("米饭", 162, 42, 34) + arrow("M184 42H208M200 34L208 42L200 50", 4) + wc("药", 236, 42, 36)
    bad = wc("酒", 300, 44, 44) + wc("饮料", 336, 46, 24)
    return (_clinic(False) + first + person("doctor", 92, 197, 1.12, arm="point", mood="happy") + _examined(264) + say(312, 44, 88, 62, 276, 96, bad + cross(302, 52, 11))
            + wd("药", 150, 151, 34) + table(126, 178, 152) + at("感冒", 150, 136, 26, 24) + at("注意", 312, 44, 46, 36) + at("酒", 300, 44, 25, 28) + at("饮料", 336, 46, 18, 24))


def h3_02_4():
    """你以前吃药有没有不舒服过？ / 没有，我吃药没问题。"""
    return (_clinic(False) + person("doctor", 80, 197, 1.12, arm="point", mood="smile") + person(NI, 194, 197, 1.12, arm="wave") + person("suhaimi", 300, 197, 1.12, arm="cheer", mood="happy")
            + wd("茶", 134, 151, 40) + table(100, 162, 152) + say(236, 44, 70, 52, 206, 90, wc("药", 226, 44, 32) + line("M246 44l7 8l12 -16", 5, JADE)))


def h3_02_5():
    """您要买什么药？ / 我昨天踢球以后腿一直很疼。"""
    kick = unseen(lambda: tr(person(NI, 0, 0, .6, arm="cheer"), 246, 80)) + tr(BALL, 290, 70, .62)
    return (_pharmacy() + person("man", 78, 208, 1.12, mood="talk", bust=True) + counter(10, 160, 154) + person(NI, 236, 197, 1.12, arm="point", flip=True) + say(266, 48, 104, 78, 244, 92, kick)
            + bolt(268, 168, 1.1) + bolt(206, 176, .9) + at("腿", 236, 174, 32, 28))


def h3_02_6():
    """走路的时候特别疼吗？脚可以动吗？ / 脚还能动。"""
    foot = wc("脚", 270, 48, 60) + line("M236 34q-8 14 0 28M304 34q8 14 0 28", 3, SEAL)
    return (_pharmacy() + person("man", 96, 197, 1.12, arm="point", mood="worry") + person(NI, 226, 200, 1.12, legs="sit") + rect(192, 182, 70, 8, INDIGO, 3) + line("M200 190V202M254 190V202", 3.4)
            + say(270, 48, 96, 78, 240, 96, foot) + at("脚", 270, 48, 34, 38))


def h3_02_7():
    """别担心…一天用两次，这几天先别运动了。 / 晚上可以洗澡吗？"""
    plan = rect(134, 8, 206, 78, WHITE, 5) + line("M238 14V80", 1.2) + sun(160, 30, 8) + moon(208, 30, 9) + wc("药", 160, 62, 24) + wc("药", 208, 62, 24) + tr(BALL, 290, 47, 1.05) + _no(290, 47, 28)
    return (_pharmacy(goods=False) + plan + person("man", 78, 208, 1.12, arm="point", mood="happy", bust=True) + wd("药", 134, 153, 38) + counter(10, 170, 154) + person(NI, 244, 197, 1.05)
            + at("应该 担心", 290, 47, 40, 38))


def h3_02_8():
    """如果明天还疼，最好去医院检查一下。 / 我记住了。"""
    out = unseen(lambda: person("elder", 320, 148, .56, arm="wave", mood="happy"))
    return (_pharmacy(goods=False) + person("man", 78, 208, 1.12, mood="talk", bust=True) + counter(10, 160, 154) + person(NI, 210, 197, 1.12)
            + say(264, 45, 162, 78, 220, 94, building(196, 79, 92, 66, "医院") + sun(332, 20, 6)) + tr(out, 0, -70)
            + at("检查 如果", 242, 46, 52, 38) + at("记", 210, 100, 26) + at("出院 刚刚", 320, 52, 20, 30))


def h3_02_p1():
    """他牙疼，等了很久。"""
    return (_clinic() + clock(136, 42, 24, 2) + arrow("M170 42H206M196 32L206 42L196 52", 5) + clock(240, 42, 24, 5) + person("wangdan", 150, 200, 1.2, legs="sit", mood="worry", arm="phone") + rect(84, 180, 200, 9, INDIGO, 3)
            + line("M96 189V204M272 189V204", 4) + bolt(188, 96, 1.0) + person("elder", 236, 200, 1.12, legs="sit", mood="sleep")
            + at("久", 188, 42, 82, 32) + at("牙", 323, 60, 28, 36))


def h3_02_p2():
    """他在医院住了三天。"""
    b, over = bed(104, 176, 214, INDIGO)
    return (_clinic(False) + "".join(day(x, 36, "", 42, 44, body=sun(x, 41, 7)) for x in (150, 200, 250)) + b + lying("suhaimi", 104, 176, "smile") + over + person("doctor", 66, 197, 1.12, arm="point", mood="happy")
            + at("住院", 200, 138, 108, 56) + at("病人", 164, 122, 44, 34))


def h3_02_p3():
    """她睡了十个小时。"""
    b, over = bed(66, 180, 226, PURPLE)
    return (room("#E3E1EC", "#D2C4B0") + clock(92, 40, 24, 10) + moon(134, 34, 9) + arrow("M152 40H196M184 28L196 40L184 52", 6) + clock(236, 40, 24, 8) + sun(284, 36, 9) + b + lying("aina", 66, 180) + over)


# ---------------------------------------------------------------- 3 Mengatur & mengubah janji
def _work(x0=-4, w=190):
    """你's office side of a phone call"""
    return area(x0, -4, w, 154, "#E8EEF2") + area(x0, 150, w, 60, "#CFC9C0") + line(f"M{x0} 150h{w}", 1.6)


def _cosy(x0=180, w=190):
    return area(x0, -4, w, 154, "#F6EBDD") + area(x0, 150, w, 60, "#E6D3B5") + line(f"M{x0} 150h{w}", 1.6)


def meeting(cx, cy, s=1.0):
    """people round a table, the board behind them"""
    head = lambda x, c: circ(x, -8, 6, "#E7BE98", 1.6) + path(f"M{x - 9} 10Q{x - 9} -1 {x} -1Q{x + 9} -1 {x + 9} 10Z", c, 1.6)
    return tr(rect(-22, -32, 44, 20, WHITE, 2, 1.6) + line("M-15 -18L-4 -25L4 -20L15 -28", 2, SEAL) + head(-26, INDIGO) + head(0, SEAL) + head(26, JADE) + rect(-40, 8, 80, 8, WOOD, 3, 1.8), cx, cy, s)


def h3_03_1():
    """我们说好明天中午一起吃饭，对吧？ / 明天公司有事要开会，可能去不了。"""
    lunch = wc("饭店", 52, 44, 40) + clock(94, 44, 18, 12)
    return (_halves(_cosy(-4, 188), _work(180, 190)) + person("aina", 74, 197, 1.12, arm="phone", mood="talk") + held("aina", 74, 1.12) + say(72, 44, 100, 58, 72, 92, lunch)
            + person(NI, 268, 197, 1.12, arm="phone") + held(NI, 268) + say(270, 44, 108, 64, 268, 94, meeting(270, 50, .95)) + rect(188, 146, 50, 6, WOOD, 1) + line("M194 152V196M232 152V196", 3) + wd("电脑", 213, 147, 36)
            + at("开会", 270, 44, 56, 36))


def h3_03_2():
    """工作重要！那你想换到哪天？ / 我们换到星期五中午怎么样？"""
    row = "".join(day(x, 36, t, 40, 42, on=t == "五") for x, t in zip((66, 112, 158, 204, 256), "一二三四五"))
    return (area(-4, -4, 368, 210, "#F1EBDF") + area(-4, 150, 368, 60, "#DDD0BA") + line("M0 150H360", 1.6) + row + cross(158, 42, 12) + clock(312, 36, 22, 12)
            + arrow("M158 70Q206 92 250 72M236 66L252 70L244 84", 5) + person(NI, 86, 197, 1.05, arm="phone") + held(NI, 86, 1.05) + person("aina", 292, 197, 1.05, arm="phone", mood="happy") + held("aina", 292, 1.05)
            + at("工作日", 158, 36, 122, 32) + at("同意", 292, 140, 36, 56) + at("后来", 256, 36, 32, 32))


def _oldplace(x, y, s=1.0):
    return tr(building(0, 0, 70, 84, "学校", door=True) + building(80, 0, 84, 70, "饭店", "#F6E3D3", SEAL), x, y, s)


def h3_03_3():
    """还是老地方吗？ / 好啊，老地方见，这次我请客！"""
    return (room("#F1EBDF", "#DDD0BA") + think(166, 50, 196, 92, 112, 110, _oldplace(90, 87, .94)) + person("aina", 72, 197, 1.05, arm="phone", mood="happy") + held("aina", 72, 1.05)
            + person(NI, 316, 197, 1.12, arm="point", flip=True) + note(262, 122, "一百", HUNDRED, 1.0) + note(270, 113, "一百", HUNDRED, 1.0)
            + at("老 地方", 206, 56, 48, 42) + at("请客", 266, 118, 38, 26))


def h3_03_4():
    """你想吃中国菜还是外国菜？ / 吃中国菜吧，我想吃鱼。"""
    return (_halves(_cosy(-4, 188), _work(180, 190)) + person("aina", 74, 197, 1.12, arm="phone", mood="talk") + held("aina", 74) + say(82, 44, 124, 58, 72, 92, wc("饺子", 46, 44, 36) + sign("？", 83, 54, 24, SEAL) + wc("面包", 118, 44, 34))
            + person(NI, 268, 197, 1.12, arm="phone") + held(NI, 268) + say(270, 44, 88, 58, 268, 92, wc("鱼", 270, 44, 56)))


def h3_03_5():
    """明天中午一起吃饭，你也去吗？ / 我们换到星期五了。"""
    return (_halves(_cosy(-4, 188), _work(180, 190)) + person("wangdan", 74, 197, 1.12, arm="phone", mood="talk") + held("wangdan", 74) + say(80, 44, 108, 58, 72, 92, wc("米饭", 56, 44, 34) + clock(98, 44, 18, 12))
            + person(NI, 268, 197, 1.12, arm="phone") + held(NI, 268) + say(270, 44, 120, 62, 268, 92, day(236, 44, "明天", 40, 40) + cross(236, 48, 9) + arrow("M260 44H276M270 37L277 44L270 51", 3.4) + day(302, 44, "五", 34, 36, on=True)))


def h3_03_6():
    """我上午有课，十二点半到。 / 没关系，十二点半也可以，我们等你。"""
    cls = rect(18, 12, 116, 58, WOOD_D, 3) + rect(23, 17, 106, 48, "#2F4A3C", 1, 1.4) + sign("上课", 62, 48, 22) + clock(108, 41, 15, 12)
    return (_halves(_cosy(-4, 188), _work(180, 190)) + cls + person("wangdan", 74, 197, 1.05, arm="phone", mood="talk") + held("wangdan", 74, 1.05) + person(NI, 268, 197, 1.12, arm="wave")
            + clock(214, 46, 26, 12, 30) + say(308, 44, 84, 56, 278, 92, wc("椅子", 290, 44, 36) + line("M312 44l7 8l12 -16", 5, JADE)))


def h3_03_7():
    """还是去学校旁边的老地方吗？ / 对，这次我请客。"""
    return (outside(ground="#E3DACB", fy=140) + sun(26, 26, 9) + _oldplace(84, 140, 1.36) + person("wangdan", 128, 197, .95, arm="point", mood="talk") + person(NI, 230, 197, .95, arm="wave") + note(270, 120, "一百", HUNDRED, .9)
            + at("见面", 178, 160, 84, 42))


def h3_03_8():
    """我给艾娜打个电话，告诉她我能来。 / 别忘了！ / 放心，我不会忘的。"""
    return (_halves(_cosy(-4, 188), area(180, -4, 190, 154, "#E3EBE3") + area(180, 150, 190, 60, "#CDBFA8") + line("M180 150H360", 1.6)) + window(196, 16, 46, 52, "night") + person("wangdan", 82, 197, 1.12, arm="phone", mood="happy") + held("wangdan", 82)
            + say(72, 44, 92, 52, 78, 90, day(50, 44, "五", 32, 36, on=True) + line("M76 44l7 8l14 -18", 5, JADE)) + person("aina", 278, 197, 1.12, arm="phone", mood="happy") + held("aina", 278) + at("放心", 82, 120, 44, 50))


def h3_03_p1():
    """我等了半天，看不见他。"""
    run = unseen(lambda: person("wangdan", 322, 150, .42, arm="cheer")) + line("M340 118h10M342 126h12M340 134h9", 1.6, GREY)
    return (outside(ground="#E3DACB", fy=140) + building(20, 140, 118, 104, "饭店", "#F6E3D3", SEAL) + person("aina", 150, 197, 1.1, mood="worry", arm="phone") + clock(274, 48, 30, 12, 15) + run
            + say(196, 50, 44, 36, 162, 86, text="？", size=24, ink=SEAL) + at("刻", 274, 48, 36) + at("半天 好久", 150, 130, 42, 62) + at("迟到", 328, 128, 26, 28))


def h3_03_p2():
    """菜太多了，我们吃不完。"""
    foods = "".join(wd(h, x, 154, w) for h, x, w in (("鱼", 58, 48), ("米饭", 104, 34), ("饺子", 148, 48), ("面条", 196, 34), ("包子", 242, 46), ("菜", 288, 26), ("肉", 320, 34)))
    return (room("#F3E0CC", "#E3C9A3") + person("liuxiaolu", 116, 208, 1.2, mood="worry", bust=True) + person("suhaimi", 246, 208, 1.2, mood="worry", bust=True) + table(20, 346, 154) + foods)


def h3_03_p3():
    """我听不懂。"""
    return (room("#EDF0EA") + board(116, 14, 92, 60, "汉字", 30) + person("teacher", 70, 197, 1.2, arm="point", mood="talk") + person("aina", 262, 197, 1.2, mood="worry") + say(296, 44, 56, 44, 268, 80, text="？", size=30, ink=SEAL)
            + line("M118 104q10 10 0 22M130 98q16 16 0 34M144 92q20 22 0 46", 3, SEAL))


# ---------------------------------------------------------------- 4 Kurir menelepon saat kamu di kantor
def carton(cx, base, s=1.0, text="", open_=False):
    """a cardboard parcel"""
    b = rect(-34, -44, 68, 44, "#D9B27C", 2) + rect(-7, -44, 14, 44 if not text else 14, "#EBCF9F", 0, 1.4)
    if open_:
        b = path("M-34 -44L-52 -58L-14 -58L0 -46Z", "#E6C796", 1.8) + path("M34 -44L52 -58L14 -58L0 -46Z", "#E6C796", 1.8) + rect(-34, -44, 68, 44, "#D9B27C", 2)
    return tr(b + (sign(text, 0, -10, min(20, 60 / len(text)), INK) if text else ""), cx, base, s)


def _cap(x, y, s):
    """the courier's cap"""
    return tr(path("M-13 -89Q-13 -103 0 -103Q13 -103 13 -89Z", JADE, 1.8) + path("M4 -90H22Q22 -86 14 -86H4Z", JADE, 1.8), x, y, s)


def courier(x, y=197, s=1.12, **k):
    return person("man", x, y, s, **k) + _cap(x, y, s)


def _porch(x=20, w=78, y=150, num="", mat=True):
    """the flat's own front door"""
    return (rect(x, y - 122, w, 122, WOOD_D, 2) + rect(x + 7, y - 115, w - 14, 115, "#7E3B2A", 1) + rect(x + 15, y - 106, w - 30, 40, "#9A4B35", 1, 1.4) + dot(x + w - 16, y - 52, 3, SUN))


def h3_04_1():
    """您的东西到了，现在家里有人吗？ / 我现在不在家，在公司上班。"""
    left = area(-4, -4, 206, 154, "#E9E3D6") + area(-4, 150, 206, 60, "#CFC4B2") + line("M0 150H200", 1.6) + _porch(12, 70)
    return (_halves(left, _work(200, 170), 200) + courier(118, arm="phone", mood="talk") + held("man", 118) + carton(168, 197, .8) + person(NI, 280, 208, 1.12, arm="phone", bust=True) + _phone(290, 107)
            + table(212, 352, 156) + wd("电脑", 246, 157, 48) + window(214, 14, 56, 54) + at("接", 280, 116, 36, 40))


def h3_04_2():
    """东西放在哪儿比较好？ / 请把东西放在门口吧。"""
    return (room("#E9E3D6", "#CFC4B2") + _porch(24, 80) + carton(66, 192, 1.0) + arrow("M156 170H112M124 158L112 170L124 182", 7) + courier(190, arm="point", mood="talk", flip=True)
            + say(284, 50, 116, 74, 214, 92, _porch_small(250, 82) + carton(300, 82, .6)) + at("把 放", 66, 168, 44, 32))


def _porch_small(x, y):
    return rect(x - 16, y - 58, 32, 58, "#7E3B2A", 2) + dot(x + 9, y - 26, 2, SUN)


def h3_04_3():
    """东西有点儿大，门口放得下吗？ / 放得下，我家门口很大。"""
    ruler = line("M20 190H150M20 184v12M150 184v12", 2.6, SEAL)
    return (room("#E9E3D6", "#CFC4B2") + _porch(40, 88) + carton(84, 182, 1.25, "五公斤") + ruler + courier(210, arm="point", mood="worry", flip=True) + _porch(286, 66) + person("elder", 318, 190, .96, arm="wave", mood="happy")
            + at("得", own=True) + at("公斤", 84, 164, 42, 18) + at("邻居", 318, 140, 34, 58))


def h3_04_4():
    """需要我发张照片给您吗？ / 好的，请发张照片给我。"""
    shot = rect(244, 20, 88, 128, INK, 9) + rect(250, 30, 76, 104, WHITE, 3, 1) + area(251, 31, 74, 66, "#E9E3D6") + _porch_small(274, 96) + carton(302, 97, .52) + line("M258 108H318M258 118H300", 2.4, GREY)
    return (room("#E9E3D6", "#CFC4B2") + _porch(12, 70) + carton(60, 192, .8) + courier(140, arm="point", mood="happy", flip=True) + _phone(98, 100) + arrow("M184 84H232M220 72L232 84L220 96", 7) + shot
            + at("照片 发", 288, 66, 50, 46) + at("安全 收", 60, 176, 36, 28))


SM = "shiyou-m"


def h3_04_5():
    """门口有你的东西，我帮你拿进来了。 / 太谢谢你了！我现在还在公司。"""
    left = area(-4, -4, 206, 154, "#F6EBDD") + area(-4, 150, 206, 60, "#E0CBA8") + line("M0 150H200", 1.6) + rect(10, 28, 66, 124, WOOD_D, 2) + rect(17, 35, 52, 117, SUNNY, 1, 1.4)
    return (_halves(left, _work(200, 170), 200) + person(SM, 116, 197, 1.12, arm="phone", mood="happy") + held(SM, 116) + carton(160, 197, .84) + person(NI, 280, 208, 1.12, arm="phone", bust=True) + _phone(290, 107)
            + table(212, 352, 156) + wd("电脑", 246, 157, 48) + arrow("M52 170H88M78 160L88 170L78 180", 5) + at("拿", 116, 140, 70, 58))


def h3_04_6():
    """我放在哪儿？ / 请放在我的桌子上吧。"""
    return (room("#F6EBDD", "#E0CBA8") + window(26, 16, 62, 60, "afternoon") + person(SM, 116, 197, 1.12, arm="point", mood="smile") + table(176, 338, 150) + carton(236, 150, 1.0) + wd("灯", 312, 150, 34) + arrow("M160 74Q196 56 226 86M224 72L227 88L211 86", 6)
            + at("放 桌子", 236, 126, 52, 42))


def h3_04_7():
    """里面是什么？是不是礼物？ / 里面是我妈妈给我买的书。"""
    mum = unseen(lambda: person("mom", 262, 144, 1.0, arm="point", mood="happy", bust=True))
    return (room("#F6EBDD", "#E0CBA8") + person(SM, 72, 197, 1.12, arm="phone", mood="talk") + held(SM, 72) + ask(124, 48, 96, 86) + wd("书", 176, 118, 50) + carton(176, 150, 1.0, open_=True) + table(112, 240, 150)
            + rect(226, 14, 122, 84, WHITE, 12, 1.8) + mum + wc("书", 316, 56, 44))


def h3_04_8():
    """你今天晚上回来就能看了。 / 对，回来我就打开看看。"""
    return (room("#F1E3CF", "#D8C09A") + window(20, 14, 62, 60, "night") + person(SM, 86, 208, 1.12, arm="wave", mood="happy", bust=True) + rect(18, 156, 136, 50, WOOD_D, 1) + rect(12, 150, 148, 8, WOOD, 2) + wd("米饭", 40, 150, 32) + wd("鱼", 132, 150, 42)
            + carton(300, 197, 1.05, open_=True) + person(NI, 222, 197, 1.12, arm="hold", hold=wc("书", 0, 0, 36)) + at("一般", 86, 140, 60, 50))


def h3_04_p1():
    """请把信放进邮箱。"""
    box = line("M252 196V128", 7, WOOD_D) + path("M204 130V96Q204 74 226 74H288Q300 74 300 96V130Z", SEAL, 2.2) + rect(214, 92, 50, 8, INK, 2, 1) + rect(292, 58, 6, 30, SUN, 1, 1.6) + rect(292, 58, 18, 12, SUN, 1, 1.6)
    return (outside(SUNNY, GRASS) + tree(40, 156, 1.0) + person("liuxiaolu", 122, 197, 1.2, arm="point", mood="happy") + box + tr(wc("信", 0, 0, 48), 190, 88, 1, rot=-6) + at("信", 190, 88, 28, 22) + at("邮箱", 252, 102, 54, 48))


def h3_04_p2():
    """他把箱子给邻居了。"""
    return (room("#E9E3D6", "#CFC4B2") + _porch(20, 80) + _porch(262, 80) + person("suhaimi", 118, 197, 1.18, arm="point", mood="happy") + suitcase(172, 150, 1.5) + person("gma", 250, 197, 1.18, arm="point", mood="happy", flip=True)
            + at("箱子", 172, 122, 30, 36) + at("受", 250, 136, 50, 60))


def h3_04_p3():
    """她把门关上了。"""
    ajar = rect(24, 52, 60, 98, WOOD_D, 2) + rect(30, 58, 48, 92, SUNNY, 1, 1.4) + path("M30 58L56 68V160L30 150Z", "#7E3B2A", 1.8)
    return (room("#E9E3D6", "#CFC4B2") + ajar + arrow("M98 108H138M126 96L138 108L126 120", 7) + _porch(226, 104) + person("aina", 192, 197, 1.2, arm="point", mood="smile"))
