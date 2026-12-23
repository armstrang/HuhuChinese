"""HSK 3, chapters 5 to 8 (see panels_h3a.py)"""

from .ink import (INK, WHITE, SEAL, INDIGO, JADE, OCHRE, SUN, ORANGE, PINK, PURPLE, WOOD, WOOD_D, SKYW, WATER, GREY, GREY_L, circ, ell, rect, path, line,
                  flat, dot, tr)
from .cast import person, huhu
from .panels import NI, WALK, GRASS, SKY, sign, area, arrow, suitcase, mall
from .stagekit import (at, wd, wc, room, outside, sun, moon, cloud, window, board, clock, table, counter, building, tree, say, think, ask, cross, tag, unseen, book, heart, lantern)
from .panels_h1b import _halves, _notes
from .panels_h2 import SUNNY, note, ringing, _phone, HUNDRED
from .panels_h2b import bolt, bed, lying, _no
from .panels_h3a import held, day, bars, meeting, _work, _cosy, _porch, carton

TICK = lambda x, y, s=1.0: line(f"M{x} {y}l{7 * s:g} {8 * s:g}l{13 * s:g} {-17 * s:g}", 5 * s, JADE)


# ---------------------------------------------------------------- 5 Minta bantuan rekan kerja
def _office(fy=150):
    shelf = rect(300, 20, 48, 84, WOOD_D, 2) + "".join(rect(305 + i * 9.6, 26 + r * 40 + (i % 2) * 3, 8, 32 - (i % 2) * 3, c, 1, 1.2) for r in range(2) for i, c in
                                                     enumerate((INDIGO, WHITE, SEAL, JADE) if r else (WHITE, OCHRE, INDIGO, WHITE)))
    return room("#E8EEF2", "#CFC9C0", fy) + window(16, 14, 66, 56) + shelf


def screen(x, base, w, body="", s=1.0):
    """a computer seen from the side of the learner: what it shows is what we look at"""
    h = w * .64
    return (rect(x - w / 2, base - h - 12, w, h, INK, 4) + rect(x - w / 2 + 5, base - h - 7, w - 10, h - 10, WHITE, 2, 1) + body
            + rect(x - 5, base - 12, 10, 9, GREY, 0, 1.4) + rect(x - 18, base - 4, 36, 5, GREY, 2, 1.6))


def h3_05_1():
    """看你一直在看电脑，遇到什么问题了吗？ / 这个邮件我打不开。"""
    return (_office() + person("liuxiaolu", 66, 197, 1.12, arm="point", mood="talk") + person(NI, 154, 208, 1.12, bust=True) + table(112, 330, 154)
            + screen(246, 154, 116, wc("邮件", 246, 105, 46) + cross(250, 106, 14)) + bars(182, 88, 1.0) + at("邮件", 246, 104, 50, 34) + at("遇到", 172, 104, 40, 34) + at("办公室", 180, 100, 170, 90) + at("关系"))


def h3_05_2():
    """我帮你换一个电脑打开吧。你什么时候要用？ / 今天下午两点开会要用。"""
    return (_office() + person("liuxiaolu", 110, 208, 1.12, mood="talk", bust=True) + table(10, 200, 154) + screen(48, 154, 66, wc("邮件", 48, 122, 28)) + wd("咖啡", 174, 155, 26) + person(NI, 250, 197, 1.12)
            + say(222, 42, 128, 62, 246, 92, clock(186, 42, 22, 2) + meeting(246, 48, .82)) + at("会议", 246, 42, 40, 32))


def h3_05_3():
    """打开了，我发到你电脑上了！ / 中午请你喝咖啡！"""
    opened = path("M222 92L246 74L270 92V120H222Z", "#CFE0F0", 1.8) + rect(228, 82, 36, 26, WHITE, 1, 1.4) + line("M234 89H258M234 95H258M234 101H250", 1.6, GREY) + path("M222 92L246 110L270 92V120H222Z", "#DCE8F2", 1.8)
    return (_office() + person("liuxiaolu", 62, 197, 1.12, arm="cheer", mood="happy") + person(NI, 154, 208, 1.12, bust=True) + table(112, 330, 154) + screen(246, 154, 116, opened + TICK(278, 100, .8))
            + say(146, 44, 62, 50, 152, 100, wc("咖啡", 146, 44, 36)) + at("完成 解决", 246, 98, 54, 36))


def h3_05_4():
    """下午的会在三楼还是五楼？ / 在五楼的大会议室，我们一起去吧。"""
    fl = "".join(rect(210, 22 + i * 26, 136, 26, SUN if f == "5" else WHITE, 0, 1.8) + sign(f, 224, 41 + i * 26, 16, INK) for i, f in enumerate("54321")) + sign("会议室", 296, 41, 19, INK)
    return (room("#E8EEF2", "#CFC9C0", 152) + fl + rect(238, 22, 22, 130, GREY_L, 0, 1.8) + arrow("M249 142V38M239 49L249 37L259 49", 5) + person("liuxiaolu", 66, 197, 1.12, mood="talk") + person(NI, 142, 197, 1.12, arm="point")
            + say(76, 42, 96, 44, 70, 90, sign("3", 52, 50, 24, INK) + sign("？", 76, 50, 22, SEAL) + sign("5", 100, 50, 24, INK)) + at("会议", 296, 35, 38, 17))


def h3_05_5():
    """你现在忙不忙？我有件事想请你帮忙。 / 不忙，你说吧。"""
    return (_office() + person("liuxiaolu", 252, 197, 1.12, arm="phone", mood="worry") + held("liuxiaolu", 252) + person(NI, 112, 208, 1.12, arm="wave", bust=True) + table(10, 206, 154) + wd("电脑", 46, 155, 50) + wd("书", 176, 155, 40)
            + say(200, 44, 56, 44, 236, 86, sign("！", 200, 55, 30, SEAL)) + at("同事", 252, 132, 44, 64))


def h3_05_6():
    """我妈妈突然生病了，我得请假回家看她。 / 我愿意帮你参加。"""
    sick = rect(204, 12, 144, 84, WHITE, 14, 1.8) + unseen(lambda: tr(bed(0, 80, 176)[0] + lying("mom", 0, 80, "worry") + bed(0, 80, 176)[1], 216, 26, .7))
    return (room("#E8EEF2", "#CFC9C0") + window(16, 14, 66, 56) + sick + circ(214, 104, 5, WHITE, 1.6) + circ(206, 112, 3, WHITE, 1.6) + person("liuxiaolu", 176, 197, 1.12, mood="cry")
            + person(NI, 82, 197, 1.12, arm="wave") + wd("包", 250, 197, 44) + arrow("M282 170H336M324 158L336 170L324 182", 7)
            + at("突然", 276, 54, 72, 42) + at("请假", 256, 172, 82, 26) + at("愿意 参加", 82, 130, 48, 66))


def h3_05_7():
    """第二页我不太明白，这几个问题应该怎么回答？"""
    page = lambda x, n, on: rect(x, 14, 62, 82, WHITE, 2, 2.2 if on else 1.6) + sign(n, x + 31, 90, 11, SEAL if on else GREY) + "".join(line(f"M{x + 9} {28 + i * 11}h{44 - (i % 2) * 12}", 2.2, INK if on else GREY_L) for i in range(4))
    ring = f'<rect x="188" y="8" width="74" height="94" rx="6" fill="none" stroke="{SEAL}" stroke-width="3.6"/>'
    return (room("#E8EEF2", "#CFC9C0") + page(122, "1", False) + page(194, "2", True) + page(266, "3", False) + ring + person("liuxiaolu", 78, 197, 1.12, mood="smile") + person(NI, 236, 208, 1.12, arm="point", flip=True, bust=True) + table(150, 340, 156)
            + wd("电脑", 300, 157, 50) + sign("？", 225, 74, 46, SEAL) + at("页", 225, 55, 42, 50) + at("明白 回答", 225, 55, 42, 50))


def h3_05_8():
    """会开完以后，你能给我打个电话吗？ / 会一结束我就给你打电话。"""
    door = rect(16, 26, 84, 126, WOOD_D, 2) + rect(23, 33, 70, 119, "#7E3B2A", 1) + rect(30, 40, 56, 26, WHITE, 2, 1.4) + sign("会议室", 58, 59, 16, INK)
    return (_halves(_work(-4, 188) + door + clock(134, 38, 22, 3), _cosy(180, 190)) + person(NI, 136, 197, 1.05, arm="phone") + held(NI, 136, 1.05) + window(198, 14, 50, 54) + person("liuxiaolu", 274, 197, 1.12, arm="phone", mood="happy") + held("liuxiaolu", 274)
            + person("mom", 328, 197, .98, arm="hold", mood="smile", hold=wc("茶", 0, 0, 26)) + at("结束", 58, 92, 46, 62) + at("行", 274, 120, 38, 50))


def h3_05_p1():
    """门打不开。"""
    return (room("#E9E3D6", "#CFC4B2") + _porch(176, 104) + person("wangdan", 142, 197, 1.2, arm="point", mood="worry") + bars(254, 92, 1.3) + rect(258, 104, 16, 14, SUN, 2, 1.8) + line("M261 104V98Q266 92 271 98V104", 2.6))


def h3_05_p2():
    """她看得见山。"""
    mt = path("M90 132L170 30L214 92L250 50L330 132Z", "#8DAE8F", 2.2) + path("M152 53L170 30L188 55L176 50L168 58L162 50Z", WHITE, 1.6) + path("M237 65L250 50L264 66L254 62L246 70Z", WHITE, 1.6)
    return (room("#F1EBDF", "#DDD0BA") + rect(64, 10, 286, 134, WOOD_D, 3) + rect(72, 18, 270, 118, SUNNY, 1, 1.4) + mt + line("M207 18V136", 3, WOOD_D) + person("aina", 116, 197, 1.2, arm="point", mood="happy") + sun(310, 38, 9))


def h3_05_p3():
    """他看不见经理。"""
    return (room("#E8EEF2", "#CFC9C0") + window(16, 14, 66, 56) + person("suhaimi", 122, 208, 1.2, mood="sleep", bust=True) + table(50, 226, 156) + screen(192, 156, 60) + line("M150 62h12l-12 14h12M170 44h14l-14 16h14", 2.8, INDIGO)
            + person("zhengximo", 296, 197, 1.2, mood="worry") + at("经理", 296, 128, 44, 70))


# ---------------------------------------------------------------- 6 Memperbaiki layar HP
def big_phone(cx, cy, w=56, body="", broken=False):
    h = w * 1.7
    s = rect(cx - w / 2, cy - h / 2, w, h, INK, 8) + rect(cx - w / 2 + 4, cy - h / 2 + 8, w - 8, h - 16, "#B9C3CC" if broken else "#DCE8F2", 2, 1) + body
    if broken:
        s += tr(line("M-8 -8L-22 -32M-8 -8L20 -34M-8 -8L22 6M-8 -8L6 34M-8 -8L-22 14M4 -22L16 -4M-18 2L-2 16", 1.8), cx, cy, w / 56)
    return s


def _repair(sg="手机"):
    shelf = rect(20, 88, 118, 6, WOOD_D, 1) + "".join(rect(28 + i * 21, 58, 15, 29, INK, 3, 1.4) + rect(30 + i * 21, 62, 11, 20, c, 1, .8) for i, c in enumerate((SKYW, "#F8E3C4", SKYW, "#E3F0E4", SKYW)))
    return room("#EAF0EE", "#D3D0C6") + rect(24, 12, 104, 34, INDIGO, 3) + sign(sg, 76, 38, 26) + shelf


def h3_06_1():
    """您的手机出了什么问题？ / 我下班的时候不小心，手机坏了，看不清楚。"""
    return (_repair() + person("man", 78, 208, 1.12, mood="talk", bust=True) + counter(8, 160, 154) + big_phone(186, 74, 58, broken=True) + person(NI, 238, 197, 1.12, arm="point", flip=True) + person("wangdan", 310, 197, 1.12, mood="worry")
            + at("清楚 小心", 186, 74, 40, 56))


def h3_06_2():
    """要换一个新的，大概四百块。您要修吗？ / 要多长时间？"""
    return (_repair() + person("man", 90, 208, 1.12, arm="point", mood="talk", bust=True) + wd("电脑", 38, 151, 48) + counter(8, 196, 154) + tag("四百块", 200, 30, 23) + big_phone(160, 116, 32, broken=True) + big_phone(206, 116, 32) + tr(path("M0 -9L2.4 -2.4L9 0L2.4 2.4L0 9L-2.4 2.4L-9 0L-2.4 -2.4Z", SUN, 1.2), 226, 90)
            + person(NI, 272, 197, 1.12) + say(300, 44, 60, 52, 278, 92, clock(300, 44, 20, None)) + at("网站", 38, 132, 32, 28))


def h3_06_3():
    """一个小时就好，里面的照片不会有问题。 / 我一个小时以后过来拿。"""
    pic = unseen(lambda: tr(person("mom", -15, 0, .72, mood="happy", bust=True) + person("dad", 16, 0, .72, mood="happy", bust=True), 184, 122))
    return (_repair() + person("man", 74, 208, 1.12, arm="point", mood="happy", bust=True) + counter(8, 140, 154) + big_phone(184, 74, 78, area(150, 40, 68, 48, "#E3F0E4") + pic + area(150, 90, 68, 32, "#DCE8F2")) + person(NI, 254, 197, 1.05, arm="wave")
            + clock(272, 40, 21, 6) + arrow("M298 40H314M308 33L315 40L308 47", 4) + clock(337, 40, 19, 7) + at("以后", 304, 40, 54, 30))


def h3_06_4():
    """您朋友也需要看一下手机吗？ / 不用了，他的手机没问题。"""
    return (_repair() + person("man", 78, 208, 1.12, arm="point", mood="talk", bust=True) + counter(8, 160, 154) + person(NI, 212, 197, 1.12, arm="wave") + person("wangdan", 298, 197, 1.12, arm="wave", mood="happy") + big_phone(330, 74, 26, TICK(320, 74, .7)))


def h3_06_5():
    """手机已经修好了，你看看。 / 现在看得很清楚！"""
    kid = unseen(lambda: person("boy", 217, 104, .62, mood="happy") + person("boy", 251, 104, 1.0, arm="wave", mood="happy"))
    pic = area(199, 34, 74, 72, SUNNY) + area(199, 96, 74, 14, "#A9C79B") + kid + arrow("M226 62L240 42M229 45L241 41L243 53", 3.4)
    return (_repair() + person("man", 84, 208, 1.12, arm="wave", mood="happy", bust=True) + counter(8, 160, 154) + big_phone(140, 126, 22, broken=True) + big_phone(236, 74, 82, pic) + "".join(tr(path("M0 -9L2.4 -2.4L9 0L2.4 2.4L0 9L-2.4 2.4L-9 0L-2.4 -2.4Z", SUN, 1.2), x, y) for x, y in ((184, 30), (290, 38), (182, 104)))
            + person(NI, 322, 197, 1.12, arm="point", flip=True) + at("清楚", 236, 72, 46, 52) + at("旧", 140, 126, 22, 28) + at("长", 236, 72, 40, 42, own=True))


def h3_06_6():
    """照片都在，没有问题。一共四百块。 / 我用手机给你钱吧。"""
    qr = rect(142, 100, 38, 46, WHITE, 3, 1.8) + "".join(rect(147 + x * 9, 106 + y * 9, 7, 7, INK if (x + y * 2) % 3 != 1 else WHITE, 0, .6) for x in range(3) for y in range(3)) + line("M161 146V154", 3)
    return (_repair() + person("man", 78, 208, 1.12, mood="happy", bust=True) + counter(8, 196, 154) + qr + big_phone(216, 112, 24) + person(NI, 262, 197, 1.12, arm="point", flip=True) + tag("四百块", 232, 34, 26)
            + at("一共", 232, 34, 54, 22))


def h3_06_7():
    """三个月里手机再坏了，可以拿来，不要钱。 / 那太好了，我一定记得。"""
    card = rect(146, 14, 128, 66, SUN, 5) + rect(152, 20, 116, 54, WHITE, 3, 1.4) + sign("三个月", 210, 45, 23, INK) + sign("不要钱", 210, 68, 18, SEAL)
    return (_repair() + card + person("man", 84, 208, 1.12, arm="point", mood="talk", bust=True) + counter(8, 160, 154) + person(NI, 218, 197, 1.05, arm="cheer") + person("wangdan", 306, 197, 1.12, arm="cheer", mood="happy") + at("一定", 210, 46, 68, 38))


def h3_06_8():
    """以后下班路上要小心！ / 好的，我会小心的。"""
    return (area(-4, -4, 368, 154, "#F3D9C3") + area(-4, 150, 368, 60, "#D9CDBF") + line("M0 150H360", 1.6) + sun(320, 118, 15) + building(8, 150, 110, 104, "手机", "#F6EFE6", INDIGO) + building(262, 150, 84, 56, "车站", "#E7D8C2", JADE, win=False)
            + person("man", 92, 197, 1.0, arm="wave", mood="happy") + person(NI, 200, 197, 1.05, arm="hold", hold=wc("手机", 0, 0, 26)) + line("M176 176h-14M178 186h-20M180 164h-10", 2.6, GREY) + at("小心", 200, 144, 30, 28))


def h3_06_p1():
    """洗衣机坏了，需要修。"""
    return (room("#E6EEF0", "#CFC9C0") + window(20, 14, 58, 56) + wd("洗衣机", 226, 186, 96) + path("M170 186Q180 174 200 180Q230 170 262 180Q292 176 296 190Q240 200 170 186Z", WATER, 1.6) + bars(226, 66, 1.6) + person("suhaimi", 116, 197, 1.2, arm="point", mood="worry")
            + at("洗衣机", 226, 126, 60, 68))


def h3_06_p2():
    """他的相机丢了，需要找一找。"""
    bag = path("M194 194L202 150H262L270 194Z", INDIGO, 2) + ell(232, 150, 30, 8, "#1E3F68", 1.8) + path("M214 146Q216 128 232 128Q248 128 250 146", "none", 3)
    return (outside(SUNNY, GRASS) + tree(38, 156, 1.0) + tree(330, 158, .9) + bag + person("suhaimi", 150, 197, 1.2, arm="point", mood="worry") + think(236, 50, 116, 66, 172, 92, wc("照相机", 214, 50, 54) + sign("？", 270, 62, 34, SEAL))
            + at("相机", 214, 50, 34, 30) + at("丢 发现 奇怪", 232, 160, 48, 38))


def h3_06_p3():
    """上课需要关机。"""
    power = f'<path d="M172 52A17 17 0 1 0 188 52" fill="none" stroke="{SEAL}" stroke-width="6" stroke-linecap="round"/>' + line("M180 44V62", 6, SEAL)
    return (room("#EDF0EA") + board(16, 14, 92, 58, "上课", 32) + person("teacher", 74, 197, 1.2, arm="point", mood="talk") + big_phone(180, 66, 64, power) + person("liuxiaolu", 256, 208, 1.2, mood="smile", bust=True) + table(200, 346, 156) + wd("书", 316, 157, 40) + at("关机", 180, 66, 44, 60))


# ---------------------------------------------------------------- 7 Ulang tahun & beli hadiah
def tea_box(cx, base, s=1.0, fill=JADE):
    return tr(rect(-17, -40, 34, 40, fill, 3) + rect(-19, -46, 38, 8, fill, 2) + circ(0, -19, 12, WHITE, 1.4) + sign("茶", 0, -13, 17, INK), cx, base, s)


def cake(cx, base, w=60, candle=True, body=""):
    """a birthday cake, two layers"""
    k = w / 60
    c = "".join(line(f"M{x} -40v-10", 2.6, INDIGO) + ell(x, -54, 2.2, 3.4, SUN, 1) for x in (-10, 0, 10)) if candle else ""
    return tr(ell(0, 0, 38, 6, WHITE, 1.8) + path("M-30 -2V-20Q0 -13 30 -20V-2Q0 6 -30 -2Z", "#F6D9C8", 1.8) + ell(0, -20, 30, 6, WHITE, 1.8) + path("M-20 -20V-36Q0 -30 20 -36V-20Q0 -14 -20 -20Z", PINK, 1.8) + ell(0, -37, 20, 5, WHITE, 1.8) + c + body, cx, base, k)


def party_boy(x, y, s=1.0):
    """苏海蜜 with a party hat, in a bubble"""
    return unseen(lambda: person("suhaimi", x, y, s, mood="happy", bust=True))


def _gifts(sg="礼物"):
    shelf = rect(24, 84, 106, 6, WOOD_D, 1) + wd("礼物", 46, 84, 28) + wd("花", 78, 84, 20) + tea_box(108, 84, .62)
    return room("#F6E9E2", "#DFC9B4") + rect(24, 10, 104, 34, SEAL, 3) + sign(sg, 76, 36, 25) + shelf


def h3_07_1():
    """下周是苏海蜜的生日，你打算送他什么礼物？ / 他很喜欢喝茶，送茶怎么样？"""
    return (_gifts() + person("aina", 172, 197, 1.12, arm="point", mood="talk", flip=True) + say(188, 42, 104, 66, 180, 92, party_boy(166, 106, .76) + cake(212, 66, 34)) + person(NI, 284, 197, 1.12) + say(302, 42, 72, 58, 290, 92, wc("茶", 302, 42, 44))
            + at("礼物", 46, 72, 20) + at("打算", 302, 42, 40, 34) + at("出生", 188, 42, 56, 38))


def h3_07_2():
    """你想花多少钱？ / 两百块吧，太贵的我买不了。"""
    s = rect(116, 100, 128, 6, WOOD_D, 1) + tea_box(150, 100, 1.15) + tea_box(212, 100, 1.15, PURPLE) + tag("二百", 150, 118, 15) + tag("二千", 212, 118, 15) + cross(212, 72, 15)
    return (room("#F6E9E2", "#DFC9B4") + s + person("aina", 62, 197, 1.12, mood="talk") + person(NI, 296, 197, 1.12, arm="point", flip=True) + f'<rect x="122" y="40" width="56" height="92" rx="8" fill="none" stroke="{JADE}" stroke-width="3.6"/>'
            + at("选 选择", 150, 84, 36, 50))


def h3_07_3():
    """要不要周六一起去商场看看？ / 周六上午我们一起去！"""
    return (outside(ground="#E3DACB", fy=140) + day(52, 40, "周六", 54, 50, on=True) + sun(108, 36, 9) + mall(176, 140, 160, 118) + person("aina", 84, 197, 1.0, arm="point", mood="happy") + person(NI, 150, 197, 1.0, arm="wave"))


def h3_07_4():
    """除了茶，我们要不要再写一张生日卡？ / 我们一起写几句生日快乐的话。"""
    card = rect(118, 12, 124, 76, WHITE, 4, 2.2) + rect(124, 18, 112, 64, "#FBEFCB", 2, 1.2) + sign("生日快乐", 180, 48, 23, SEAL) + line("M142 60H218M142 70H200", 2.2, GREY)
    return (room("#F6E9E2", "#DFC9B4") + card + person("aina", 84, 208, 1.12, arm="point", mood="happy", bust=True) + person(NI, 276, 208, 1.12, arm="point", flip=True, bust=True) + table(30, 330, 154) + tea_box(180, 154, .95) + wd("笔", 232, 142, 30)
            + at("卡", 180, 50, 66, 42) + at("句", 180, 42, 54, 18) + at("除了", 180, 134, 26, 28) + at("的话", 180, 50, 66, 42, own=True))


def _bakery():
    shelf = rect(18, 88, 124, 6, WOOD_D, 1) + wd("面包", 42, 88, 34) + cake(82, 87, 30) + wd("包子", 122, 88, 32)
    return room("#FBEBDD", "#E3C9A3") + rect(26, 10, 104, 34, "#7A5A2E", 3) + sign("蛋糕", 78, 36, 26) + shelf


def fruit_cake(cx, base, w):
    return cake(cx, base, w, False, circ(-9, -43, 5, SEAL, 1.4) + circ(2, -44, 5, SUN, 1.4) + circ(12, -42, 4.6, JADE, 1.4))


def h3_07_5():
    """你想要什么生日蛋糕？ / 我想要一个水果蛋糕，不要太大。"""
    return (_bakery() + person("woman", 80, 208, 1.12, mood="talk", bust=True) + counter(8, 160, 154) + person(NI, 246, 197, 1.12) + say(262, 44, 100, 70, 250, 92, fruit_cake(262, 72, 64)) + at("蛋糕", 262, 48, 48, 34))


def h3_07_6():
    """大概几个人吃？ / 大概六个人吃，请少放一点糖，别太甜。"""
    six = "".join(circ(x, 30, 5.6, INDIGO, 1.4) + path(f"M{x - 8} 48Q{x - 8} 38 {x} 38Q{x + 8} 38 {x + 8} 48Z", INDIGO, 1.4) for x in range(170, 276, 20))
    jar = tr(path("M-16 -26H16L20 -20V14H-20V-20Z", WHITE, 1.8) + rect(-14, -34, 28, 9, SEAL, 2) + sign("糖", 0, 5, 20, SEAL), 300, 40, .9)
    return (_bakery() + person("woman", 80, 208, 1.12, mood="talk", bust=True) + counter(8, 160, 154) + person(NI, 246, 197, 1.12, arm="wave", flip=True) + say(248, 42, 188, 62, 250, 92, six + jar) + cross(326, 50, 9)
            + at("大概", 226, 40, 66, 26) + at("糖 甜", 302, 42, 30, 32))


def h3_07_7():
    """蛋糕上要写什么话？ / 请写“苏海蜜生日快乐”。"""
    top = circ(232, 84, 70, WHITE, 2.4) + circ(232, 84, 58, "#F9D9D2", 1.8) + "".join(circ(232 + 64 * __import__("math").cos(i * .7854), 84 + 64 * __import__("math").sin(i * .7854), 5, (SEAL, SUN, JADE)[i % 3], 1.4) for i in range(8)) + \
        sign("苏海蜜", 232, 80, 27, SEAL) + sign("生日快乐", 232, 108, 21, INK)
    return _bakery() + person("woman", 84, 197, 1.12, arm="point", mood="happy") + top


def h3_07_8():
    """您打算明天几点来拿？ / 我明天下午四点自己来拿。 / 我们会放进冰箱。"""
    fr = rect(24, 24, 84, 170, WHITE, 5, 2.2) + rect(30, 30, 72, 158, SKYW, 3, 1.4) + line("M30 108H102", 2.4) + fruit_cake(66, 106, 54) + wd("牛奶", 48, 186, 22) + wd("水果", 80, 186, 34) + path("M108 24L132 34V186L108 194Z", GREY_L, 2)
    return (room("#FBEBDD", "#E3C9A3") + fr + person("woman", 168, 197, 1.12, arm="point", mood="happy", flip=True) + person(NI, 270, 197, 1.12, arm="wave") + say(268, 44, 92, 54, 270, 92, day(246, 44, "明天", 38, 38) + clock(290, 44, 19, 4)))


def h3_07_p1():
    """我们走到海边了。"""
    sea = area(-4, 78, 368, 52, WATER) + line("M0 78H360", 1.6) + "".join(line(f"M{x} {y}q7 -6 14 0t14 0t14 0", 2, WHITE) for x, y in ((20, 96), (120, 90), (250, 100), (70, 114), (190, 116), (300, 116))) + wc("船", 286, 66, 48)
    return (area(-4, -4, 368, 84, SUNNY) + sun(60, 34, 11) + sea + area(-4, 128, 368, 80, "#F1DDB0") + line("M0 130Q90 122 180 130T360 128", 2) + "".join(ell(x, y, 5, 3, "#D9BF88", .8) for x, y in ((30, 178), (52, 190), (78, 180)))
            + huhu(82, 194, 1.05, "wave") + person("wangdan", 146, 197, 1.1, arm="cheer", mood="happy") + person("liuxiaolu", 224, 197, 1.1, arm="wave", mood="happy") + at("海", 180, 100, 160, 28))


def h3_07_p2():
    """朋友来到他家了。"""
    door = rect(16, 28, 84, 124, WOOD_D, 2) + rect(24, 36, 68, 116, "#33436C", 1, 1.4) + moon(44, 56, 8)
    return (room("#FBE6D8", "#E3C9A3") + lantern(196, 0, 8) + lantern(312, 0, 8) + door + person("wangdan", 92, 197, 1.12, arm="point", mood="happy") + wd("礼物", 148, 128, 38) + person("suhaimi", 222, 197, 1.2, arm="cheer", mood="laugh") + table(262, 346, 154) + cake(304, 152, 50)
            + at("做客", 92, 130, 46, 66) + at("热情", 222, 128, 50, 70) + at("晚会 过节", 304, 120, 44, 42))


def h3_07_p3():
    """小猫拿走了鱼。"""
    return (room("#F6EBDD", "#E0CBA8") + table(18, 142, 140) + wd("盘子", 80, 141, 56) + line("M150 176h20M146 186h26M154 166h14", 2.8, GREY) + wd("猫", 238, 194, 92) + wd("鱼", 190, 152, 58) + person("aina", 318, 197, 1.15, arm="cheer", mood="laugh")
            + at("可爱", 238, 148, 54, 50))


# ---------------------------------------------------------------- 8 Membahas film & buku
def _library():
    row = lambda x, y, n: "".join(rect(x + i * 10.4, y + (i % 3) * 3, 9, 34 - (i % 3) * 3, c, 1, 1.2) for i, c in zip(range(n), (SEAL, INDIGO, SUN, JADE, PURPLE, OCHRE, WHITE, SEAL, INDIGO, JADE)))
    return room("#F1E9DA", "#D8C4A0") + rect(14, 50, 110, 92, WOOD_D, 2) + row(18, 56, 10) + line("M14 94H124", 2.4) + row(18, 102, 10) + rect(14, 10, 110, 32, INDIGO, 3) + sign("图书馆", 69, 34, 24)


def skyline(x, y, s=1.0):
    return tr("".join(rect(a, -h, w, h, c, 1, 1.6) + "".join(rect(a + 4 + i * 8, -h + 6 + r * 10, 4, 5, SUN, 0, .6) for i in range(int((w - 4) // 8)) for r in range(int((h - 8) // 10))) for a, w, h, c in
                      ((0, 20, 40, INDIGO), (20, 24, 62, "#4A5F86"), (44, 18, 48, INDIGO), (62, 24, 74, "#4A5F86"), (86, 20, 36, INDIGO))), x, y, s)


def h3_08_1():
    """你最近有没有看过什么好看的电影或者书？ / 我昨天晚上看了一个中国电影。"""
    return (_library() + person("liuxiaolu", 164, 197, 1.12, mood="talk") + say(186, 40, 104, 56, 172, 92, wc("电影", 160, 40, 40) + sign("？", 188, 50, 24, SEAL) + wc("书", 216, 40, 34)) + person(NI, 278, 197, 1.12) + say(300, 40, 96, 56, 284, 92, moon(270, 40, 9) + wc("电影", 312, 40, 46))
            + at("或者", 186, 40, 56, 34))


def h3_08_2():
    """主要讲的是什么？ / 主要讲一个年轻人去大城市工作的故事。"""
    hero = unseen(lambda: person("teenb", 162, 118, .84, arm="wave", mood="happy"))
    film = rect(120, 8, 228, 122, INK, 6) + rect(128, 16, 212, 106, "#F3D9C3", 2, 1) + area(128, 106, 212, 16, "#B9A48C") + skyline(214, 108, 1.1) + hero + suitcase(192, 118, .8)
    return (room("#E3E1EC", "#CFC4C0") + film + person(NI, 82, 197, 1.12, arm="point")
            + at("年轻", 162, 78, 30, 46) + at("城市", 272, 66, 66, 50) + at("主要 讲 故事", 234, 69, 116, 64))


def h3_08_3():
    """看中国电影对学汉语是不是很有帮助？ / 听中国人说话对我很有帮助。"""
    tvs = unseen(lambda: person("man", 226, 104, .72, mood="talk", bust=True) + person("woman", 290, 104, .72, mood="smile", bust=True))
    tv = rect(176, 8, 166, 100, INK, 6) + rect(183, 15, 152, 86, SUNNY, 2, 1) + tvs + say(258, 32, 46, 24, 236, 48, text="你好", size=15) + area(184, 98, 150, 3, SUNNY)
    return (room("#E3E1EC", "#CFC4C0") + tv + rect(200, 118, 118, 34, WOOD_D, 2) + rect(252, 108, 14, 10, INK, 0, 1.4) + person(NI, 128, 197, 1.12) + person("liuxiaolu", 58, 197, 1.12, arm="point", mood="talk") + line("M166 34q-10 14 0 30M156 26q-15 22 0 46", 2.8, SEAL)
            + at("帮助", 128, 130, 40, 60))


def h3_08_4():
    """这个电影在哪儿能看到？ / 网上就能看，下面还有中文字。"""
    scr = area(180, 29, 134, 76, "#F3D9C3") + skyline(224, 82, .78) + rect(180, 82, 134, 23, INK, 0, .01) + sign("你好", 247, 100, 18, WHITE) + path("M200 40L216 49L200 58Z", WHITE, 1.6)
    tab = rect(84, 118, 34, 40, INK, 4) + rect(88, 123, 26, 30, WHITE, 1, 1) + line("M92 130H110M92 136H110M92 142H104", 1.6, GREY)
    return (room("#F1E9DA", "#D8C4A0") + rect(170, 18, 154, 98, INK, 6) + scr + path("M156 146H338L326 118H168Z", GREY, 2) + person("liuxiaolu", 58, 208, 1.12, mood="happy", bust=True) + tab + person(NI, 134, 208, 1.12, arm="point", bust=True) + table(8, 352, 154)
            + at("电子书", 101, 138, 24, 28))


def _lender(**k):
    return _library() + person("clerk", 70, 208, 1.12, bust=True, **k) + counter(4, 150, 154)


def h3_08_5():
    """你想借什么书？ / 我想借一本关于中国历史的书，最好简单一点。"""
    pag = tr(path("M-34 0Q-26 -12 0 -20Q26 -12 34 0Z", SEAL, 1.8) + rect(-24, 0, 48, 14, "#F6E3B8", 1, 1.6) + path("M-42 26Q-32 14 0 12Q32 14 42 26Z", SEAL, 1.8) + rect(-30, 26, 60, 16, "#F6E3B8", 1, 1.6) + rect(-7, 28, 14, 14, SEAL, 1, 1.2), 0, 0)
    return (_lender(mood="talk") + person(NI, 226, 197, 1.12) + say(250, 44, 176, 70, 232, 94, book(196, 44, 44, 54, "历史", SEAL) + tr(pag, 286, 34, .72)) + at("历史 关于", 196, 44, 30, 36) + at("借", 250, 44, 88, 38) + at("图书馆", 69, 26, 60, 20))


def h3_08_6():
    """你对哪段历史最感兴趣？ / 我对中国文化很感兴趣，特别是关于节日的故事。"""
    fest = lantern(208, 10, 4) + lantern(240, 10, 4) + wc("饺子", 286, 34, 42) + line("M196 10H256", 1.6)
    return (_lender(arm="point", mood="talk") + book(126, 124, 34, 44, "历史", SEAL) + person(NI, 224, 197, 1.12) + say(252, 40, 132, 68, 232, 94, fest) + person("wangdan", 306, 197, 1.05, arm="hold", mood="smile", hold=wc("书", 0, 0, 34))
            + at("节日 文化", 252, 40, 68, 38) + at("兴趣 感兴趣 段 难"))


def h3_08_7():
    """再借一本词典，看不懂的字可以查。 / 我借这本书和一本词典。"""
    gls = f'<circle cx="286" cy="50" r="24" fill="{WHITE}" stroke="{INK}" stroke-width="4"/>' + sign("字", 286, 62, 32, INK) + line("M304 67L322 86", 7, WOOD_D)
    return (_lender(arm="point", mood="happy") + book(120, 124, 34, 46, "历史", SEAL) + person(NI, 236, 197, 1.12, arm="point", flip=True) + book(188, 116, 42, 56, "词典", INDIGO) + gls
            + at("词典 字典", 188, 116, 28, 36) + at("查", 290, 56, 42, 38))


def h3_08_8():
    """这两本要在下周五以前还，我们用手机还是用邮件告诉你？ / 用手机吧，我不常看邮件。"""
    return (_lender(mood="talk") + say(186, 42, 104, 52, 100, 96, wc("手机", 158, 42, 38) + sign("？", 184, 51, 24, SEAL) + wc("邮件", 214, 42, 34)) + person(NI, 246, 197, 1.12) + say(292, 42, 90, 52, 256, 92, wc("手机", 278, 42, 38) + TICK(296, 44, .9)) + book(114, 126, 32, 42, "历史", SEAL) + book(140, 128, 28, 38, "词典", INDIGO)
            + day(326, 120, "周五", 44, 44, on=True) + at("常", 292, 42, 48, 32))


def h3_08_p1():
    """这是我借的书。"""
    st = "".join(rect(214 + (i % 2) * 6, 134 - i * 15, 74, 15, c, 2) + line(f"M{222 + (i % 2) * 6} {134 - i * 15}v15", 1.4) for i, c in enumerate((SEAL, INDIGO, SUN, JADE)))
    return _library() + person("wangdan", 170, 197, 1.2, arm="point", mood="happy") + st + table(196, 316, 150)


def h3_08_p2():
    """妈妈做的菜很好吃。"""
    return (room("#F3E0CC", "#E3C9A3") + person("mom", 96, 197, 1.2, arm="point", mood="happy") + person("suhaimi", 280, 208, 1.2, arm="eat", mood="laugh", bust=True) + table(150, 348, 154) + wd("鱼", 186, 154, 52) + wd("饺子", 238, 154, 46) + wd("米饭", 326, 154, 32) + heart(320, 60, 1.2))


def h3_08_p3():
    """坐在门口的人是我朋友。"""
    return (outside(ground="#E3DACB", fy=140) + rect(8, 22, 200, 118, "#F6EFE6", 2) + rect(30, 46, 66, 94, WOOD_D, 2) + rect(37, 53, 52, 87, "#7E3B2A", 1) + dot(80, 98, 3, SUN) + rect(124, 52, 58, 44, SKYW, 2) + line("M153 52V96M124 74H182", 1.4)
            + person("suhaimi", 100, 200, 1.05, legs="sit", mood="happy", arm="wave") + rect(66, 180, 68, 8, WOOD, 2) + line("M72 188V202M128 188V202", 3.4) + person("aina", 244, 197, 1.15, arm="point", mood="happy", flip=True) + person("liuxiaolu", 312, 197, 1.12, mood="smile"))
