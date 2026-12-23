"""HSK 1, chapters 6 to 10 (see panels_h1.py)"""

from .ink import (INK, WHITE, SEAL, INDIGO, JADE, OCHRE, SUN, ORANGE, PURPLE, WOOD, WOOD_D, SKYW, WATER, GREY, GREY_L, LEAF, circ, ell,
                  rect, path, line, flat, dot, tr)
from .cast import person, huhu
from .panels import NI, SKY, WALK, GRASS, ROAD, PW, sign, area, arrow, pavement
from .stagekit import (at, wd, wc, room, outside, sun, moon, cloud, drops, flakes, window, clock, table, counter, building, tree,
                       say, think, ask, heart, tag, board)

SUNNY, WET, SNOWY = "#D9EAF5", "#C6CFD7", "#DCE5EE"


# ---------------------------------------------------------------- 6 Mencari toko buku di mal
def _front(x, y, w, h, text, band, wall="#F6EFE6", goods=""):
    """a shop front in the mall"""
    k = min(18, (w - 8) / len(text))
    return (rect(x, y - h, w, h, wall, 2) + rect(x, y - h, w, k + 8, band, 2) + sign(text, x + w / 2, y - h + 4 + k * .87, k)
            + rect(x + 8, y - h + k + 16, w * .5, h - k - 26, SKYW, 1, 1.4) + rect(x + w * .5 + 14, y - h + k + 16, w * .5 - 22, h - k - 16, "#7A5A2E", 1, 1.4)
            + goods)


def h1_06_1():
    """你在找什么？ / 请问书店在哪里？"""
    desk = rect(18, 144, 116, 62, INDIGO, 3) + rect(12, 138, 128, 9, WOOD, 2) + circ(76, 174, 15, WHITE, 1.8) + \
        line("M76 172V182", 4, INDIGO) + dot(76, 166, 2.6, INDIGO)
    return (room("#EEF0F2", "#DDD8D2") + _front(286, 150, 92, 106, "商店", JADE) + person("clerk", 76, 196, 1.08, arm="wave", mood="talk", bust=True) + desk
            + person(NI, 192, 197, 1.1) + person("aina", 252, 197, 1.1, mood="smile")
            + say(166, 44, 74, 56, 184, 92, wc("书", 156, 45, 38) + sign("？", 188, 54, 24, SEAL))
            + at("找", 166, 44, 42, 32) + at("怎么") + at("书店", 166, 44, 42, 32) + at("这儿 这边 这里", 76, 158, 68, 42))


def h1_06_2():
    """书店在超市（商店）后边，你看，在那儿。"""
    return (room("#EEF0F2", "#DDD8D2", 156) + rect(120, 10, 214, 80, "#E3ECF5", 2) + rect(120, 10, 214, 28, INDIGO, 2) + sign("书店", 227, 33, 24)
            + "".join(wc("书", x, 58, 24) for x in (150, 188, 266, 304))
            + _front(112, 156, 96, 84, "超市", SEAL) + _front(248, 156, 96, 84, "商店", JADE)
            + person(NI, 32, 197, 1.0) + person("clerk", 82, 197, 1.0, arm="point", mood="happy") + arrow("M228 170V108M216 121L228 108L240 121", 6)
            + at("书店", 227, 26, 62, 22) + at("后 那儿 那里", 227, 46, 112, 38) + at("超市", 160, 112, 52, 46) + at("商店", 296, 112, 52, 46) + at("那些", 228, 112, 122, 48))


def h1_06_3():
    """你现在还要去电影院吗？ / 对，请问电影院在哪儿？"""
    return (room("#EEF0F2", "#DDD8D2") + person("clerk", 82, 197, 1.12, mood="talk") + person(NI, 238, 197, 1.12, arm="hold", hold=wc("票", 0, 2, 26))
            + say(236, 44, 112, 66, 238, 92, wc("电影院", 218, 44, 52) + sign("？", 268, 54, 26, SEAL)) + _front(-20, 150, 60, 92, "商店", JADE)
            + at("哪", 236, 44, 60, 38) + at("一点儿"))


def h1_06_4():
    """电影院在那边，饭店的前边。 / 没有了，非常谢谢你！"""
    return (outside() + sun(26, 24, 9) + building(150, 128, 196, 118, "饭店", "#F6E3D3", SEAL, door=False)
            + building(212, 172, 118, 82, "电影院", "#F3E3C9", INDIGO, win=False) + wc("电影", 236, 134, 34) + wc("电影", 306, 134, 34)
            + person("clerk", 48, 197, 1.0, arm="point", mood="happy") + person(NI, 122, 197, 1.0, arm="wave")
            + at("那边", 271, 130, 66, 48) + at("外 外边 下课") + at("再见 不客气", 48, 146, 34, 54))


def h1_06_p1():
    shelf = "".join(rect(x, 24, 96, 92, WOOD_D, 2) + "".join(
        rect(x + 6 + i * 10.6, 30 + r * 42 + (i % 3) * 3, 9, 34 - (i % 3) * 3, c, 1, 1.2)
        for r in range(2) for i, c in enumerate((SEAL, INDIGO, SUN, JADE, PURPLE, OCHRE, SEAL, INDIGO))) for x in (14, 250))
    return (room("#F1E7D6") + shelf + rect(132, 18, 96, 34, INDIGO, 3) + sign("书店", 180, 43, 23)
            + person("liuxiaolu", 180, 197, 1.2, arm="hold", hold=wc("书", 0, -2, 36)) + at("正在", 180, 134, 38, 40))


def h1_06_p2():
    return (room("#F3E0CC", "#E3C9A3") + rect(132, 18, 96, 34, SEAL, 3) + sign("饭店", 180, 43, 23) + person("suhaimi", 180, 226, 1.5, arm="eat", mood="happy", bust=True)
            + table(60, 300, 154) + wd("面条儿", 246, 156, 44) + wd("饺子", 104, 156, 54))


def h1_06_p3():
    bed = rect(70, 116, 14, 72, WOOD_D, 4) + rect(290, 134, 12, 54, WOOD_D, 4) + rect(82, 146, 210, 32, WHITE, 4) + ell(122, 138, 30, 13, WHITE)
    zz = line("M196 72h14l-14 16h14M222 48h18l-18 20h18", 3, INDIGO)
    return (room("#E3E1EC", "#D2C4B0") + window(22, 16, 58, 64, "night") + bed + tr(person("wangdan", 0, 0, 1.0, mood="sleep", bust=True), 208, 143, 1.02, rot=-90)
            + path("M148 142Q152 124 178 126L286 130Q294 132 292 176H148Z", INDIGO) + zz + at("房间"))


# ---------------------------------------------------------------- 7 Tiket kereta pulang ke kampus
def _wicket(text="火车站"):
    """the ticket window: clerk behind glass"""
    return (rect(14, 16, 164, 134, "#E7EEF4", 3) + rect(14, 16, 164, 32, SEAL, 3) + sign(text, 96, 41, 24)
            + rect(34, 58, 124, 92, SKYW, 2, 1.8))


def _sell(text="火车站", mood="talk", arm="down"):
    return room("#F1ECE4", "#DAD2C6") + _wicket(text) + person("clerk", 96, 208, 1.12, arm=arm, mood=mood, bust=True) + counter(8, 184, 152)


def h1_07_1():
    """你要去哪里？ / 我要买去大学的火车票。"""
    return (_sell() + person(NI, 244, 197, 1.12, arm="point", flip=True) + person("liuxiaolu", 316, 197, 1.12, mood="smile")
            + say(274, 48, 110, 64, 250, 94, wc("学校", 250, 48, 48) + wc("票", 300, 50, 36))
            + at("大学", 250, 48, 29) + at("火车", 96, 34, 46, 20) + at("去", 274, 48, 58, 36))


def h1_07_2():
    """你们几个人？ / 我们两个人。"""
    two = "".join(circ(x, 40, 7, INDIGO, 1.6) + path(f"M{x - 11} 62Q{x - 11} 49 {x} 49Q{x + 11} 49 {x + 11} 62Z", INDIGO, 1.6) for x in (262, 292))
    return (_sell() + tag("四块", 146, 134, 18) + person(NI, 240, 197, 1.12, arm="wave", flip=True) + person("liuxiaolu", 314, 197, 1.12, arm="wave", mood="happy")
            + say(277, 50, 72, 46, 254, 92, two) + at("四", 146, 134, 30, 18) + at("你们", 277, 146, 74, 58))


def h1_07_3():
    """这是你们的票。你知道火车几点开吗？ / 我不知道。"""
    return (_sell(arm="point", mood="happy") + wc("票", 166, 134, 32) + wc("票", 176, 124, 32) + person(NI, 256, 197, 1.12)
            + say(290, 50, 108, 58, 266, 94, wc("火车", 266, 52, 44) + clock(314, 50, 19, None))
            + at("这", 171, 130, 24) + at("知道 开", 290, 50, 58, 34))


def _train(x, y, s=1.0):
    """a train at the platform; x = the nose's right end"""
    body = (path("M-236 0V-62H-34Q-6 -62 2 -24Q4 0 -4 0Z", WHITE) + rect(-236, -22, 236, 8, SEAL, 0, 1.4)
            + "".join(rect(-226 + i * 34, -52, 22, 20, SKYW, 2, 1.4) for i in range(5)) + path("M-40 -54Q-18 -54 -12 -32H-40Z", SKYW, 1.6)
            + "".join(circ(cx, 2, 6, INK, 1) for cx in (-210, -180, -70, -40)))
    return tr(body, x, y, s)


def h1_07_4():
    """火车…点开，一个小时到大学。"""
    return (outside(ground="#D9D1C7", fy=132) + building(262, 132, 88, 100, "大学") + tree(246, 134, .7)
            + _train(244, 146, 1.0) + line("M0 153H360", 3) + area(-4, 160, 370, 50, "#E3DACB") + line("M0 160H360", 1.6)
            + wc("飞机", 70, 36, 50) + at("飞机", 70, 36, 34, 24) + arrow("M196 60H238M226 50L238 60L226 70", 6) + person(NI, 62, 198, .72, arm="cheer") + person("liuxiaolu", 106, 198, .72, arm="wave", mood="happy")
            + at("到 大学", 306, 82, 48, 54) + at("火车 开 上", 128, 116, 122, 42) + at("小时", 217, 60, 28, 18))


def _wish(who, thing, size=62, wall="#F4E9D8"):
    return room(wall) + who + think(244, 58, 150, 92, 152, 102, thing)


def h1_07_p1():
    return (_wish(person("suhaimi", 116, 197, 1.2, mood="worry"), wc("水", 244, 58, 66)) + sun(40, 36, 13))


def h1_07_p2():
    return (_wish(person("aina", 116, 197, 1.25, mood="worry"), rect(196, 34, 96, 60, WHITE, 2, 1.8) + rect(196, 26, 96, 24, SEAL, 2) + sign("医院", 244, 45, 19)
                  + circ(244, 72, 14, WHITE, 1.6) + line("M244 64V80M236 72H252", 5, SEAL))
            + at("医院", 244, 58, 56, 40))


def h1_07_p3():
    return (_wish(person("wangdan", 116, 197, 1.2, mood="smile"), rect(196, 38, 96, 56, "#F6EFE6", 2, 1.8) + rect(196, 26, 96, 24, SEAL, 2) + sign("大学", 244, 45, 19)
                  + rect(208, 58, 16, 14, SKYW, 1, 1.2) + rect(264, 58, 16, 14, SKYW, 1, 1.2) + rect(234, 66, 20, 28, "#7A5A2E", 1, 1.4))
            + at("回 大学", 244, 58, 56, 40))


# ---------------------------------------------------------------- 8 Cuaca hari ini
def h1_08_1():
    """今天天气怎么样？ / 天气很好，有点儿热。"""
    sweat = path("M0 -5Q4 1 0 4Q-4 1 0 -5Z", WATER, 1.2)
    return (outside(SUNNY, GRASS) + sun(180, 40, 20) + cloud(60, 36, .9) + cloud(306, 44, .8) + tree(24, 154, 1.05) + tree(342, 154, .9)
            + person("suhaimi", 124, 197, 1.12, mood="happy", arm="wave") + person(NI, 232, 197, 1.12, arm="phone") + tr(sweat, 214, 104) + tr(sweat, 254, 112) + tr(sweat, 108, 108)
            + at("天气", 180, 40, 42) + at("早上", 180, 40, 42) + at("起床 觉得") + at("热 有点儿", 232, 118, 36, 32))


def h1_08_2():
    """下午会不会下雨？ / 会下雨，下午在家休息吧。"""
    sofa = rect(150, 112, 180, 58, JADE, 12) + rect(140, 132, 22, 52, JADE, 9) + rect(320, 132, 22, 52, JADE, 9)
    return (room("#EDE6DC") + window(24, 14, 112, 104, "rain") + sofa + person(NI, 204, 200, 1.04, legs="sit") + person("suhaimi", 276, 200, 1.0, legs="sit", mood="smile")
            + table(34, 128, 160) + wd("茶", 80, 161, 34) + at("雨 下雨 下", 80, 66, 62, 56) + at("休息 睡", 240, 140, 96, 60))


def h1_08_3():
    """你喜欢下雪吗？ / 我很喜欢下雪，很好看！"""
    man = circ(300, 166, 28, WHITE) + circ(300, 124, 19, WHITE) + dot(293, 120, 2) + dot(307, 120, 2) + path("M300 125L314 129L300 131Z", ORANGE, 1.4) + \
        line("M274 156L254 142M326 156L346 142", 2.6) + rect(284, 100, 32, 5, INK, 1) + rect(290, 82, 20, 19, INK, 2) + line("M283 142Q300 152 317 142", 5, SEAL)
    return (outside(SNOWY, WHITE) + tree(28, 154, 1.1) + flakes(12, 12, 356, 100, 30) + man + person("suhaimi", 104, 197, 1.12, mood="happy", arm="wave")
            + person(NI, 200, 197, 1.12, arm="cheer") + say(238, 48, 48, 40, 214, 90, heart(238, 48, 1.1))
            + at("雪", 300, 134, 48, 62) + at("好看", 300, 134, 48, 62) + at("爱", 238, 48, 27, 24))


def h1_08_4():
    """你要去哪儿？天气有点儿冷。 / 我去学校，我多穿一件衣服。"""
    coat = tr(person(NI, 0, 0, 1.12, arm="down"), 246, 197)
    jacket = (path("M226 118Q246 110 266 118L272 158H220Z", OCHRE) + line("M246 114V158", 1.6) + path("M226 118L214 152L223 156L231 130Z", OCHRE)
              + path("M266 118L278 152L269 156L261 130Z", OCHRE) + line("M232 114Q246 124 260 114", 6, SEAL))
    return (room("#EDE6DC") + window(20, 16, 70, 76, "snow") + rect(300, 40, 56, 112, WOOD_D, 2) + dot(309, 98, 2.6, SUN)
            + person("suhaimi", 126, 197, 1.1, mood="talk") + coat + jacket
            + say(206, 44, 76, 38, 236, 92, text="学校", size=23)
            + at("衣服 件 穿 多", 246, 134, 36, 30) + at("冷", 55, 54, 42) + at("学校", 206, 44, 44, 26))


def h1_08_p1():
    return (outside("#FBE6C6", "#EAD3A6") + sun(284, 48, 26) + person("wangdan", 150, 197, 1.3, mood="worry", arm="phone")
            + "".join(tr(path("M0 -7Q6 1 0 6Q-6 1 0 -7Z", WATER, 1.4), x, y) for x, y in ((122, 74), (116, 96), (182, 90)))
            )


def h1_08_p2():
    scarf = line("M157 117Q176 127 196 117", 8, SEAL) + line("M190 119L194 146", 8, SEAL)
    return (outside(SNOWY, WHITE) + flakes(14, 14, 356, 140, 32) + tree(40, 154, 1.1) + person("aina", 176, 197, 1.35, mood="cry", arm="hold") + scarf
            + line("M132 104l-10 -4M132 118l-11 1M220 104l10 -4M220 118l11 1", 2.6, INDIGO) + at("生病", 176, 100, 34))


def h1_08_p3():
    shirt = path("M152 148Q182 138 212 148L262 172L250 192L228 182V203H136V182L114 192L102 172Z", INDIGO) + line("M164 146Q182 156 200 146", 2.6)
    return room("#F6EBDD") + window(20, 18, 58, 64) + rect(276, 40, 60, 112, WOOD_D, 24) + rect(283, 47, 46, 98, SKYW, 20, 1.4) + \
        huhu(182, 198, 1.75) + shirt


# ---------------------------------------------------------------- 9 Ngobrol hobi akhir pekan
def h1_09_1():
    """你星期天喜欢做什么？ / 我喜欢看电影和看书。"""
    return (room("#F1E7D6") + board(8, 12, 110, 50, "星期天", 24) + person("liuxiaolu", 90, 197, 1.12, mood="talk") + person(NI, 226, 197, 1.12)
            + say(268, 50, 136, 70, 236, 94, wc("电影", 238, 50, 48) + wc("书", 302, 50, 46))
            + at("电影 看", 238, 50, 32) + at("书 本", 302, 50, 30) + at("星期天", 63, 37, 58, 30) + at("做", 268, 50, 74, 42))


def _notes(cx, cy, s=1.0):
    return tr(line("M-14 6V-14L4 -18V2", 3) + ell(-18, 7, 5, 4, INK, 1) + ell(0, 3, 5, 4, INK, 1) + line("M18 14V-4", 2.6, SEAL)
              + ell(15, 15, 4, 3.2, SEAL, .1) + line("M18 -4q8 2 6 9", 2.4, SEAL), cx, cy, s)


def _singer(k, x, s, flip=False):
    return person(k, x, 197, s, arm="hold", mood="happy", flip=flip) + line(f"M{x} {197 - 50 * s:.0f}V{197 - 68 * s:.0f}", 4.6) + \
        circ(x, 197 - 71 * s, 5.4 * s, GREY, 1.8)


def h1_09_2():
    """你喜欢唱歌吗？ / 我也很喜欢唱歌。"""
    return (room("#E9DFF0", "#D9C8B0") + rect(138, 122, 80, 40, WOOD_D, 2) + line("M178 122V162", 1.4) + wd("电视", 178, 123, 74)
            + _singer("liuxiaolu", 96, 1.12) + _singer(NI, 260, 1.12, True)
            + _notes(54, 58) + _notes(312, 58) + at("唱 歌", 96, 110, 38, 36) + at("听", 312, 58, 32))


def h1_09_3():
    """这个星期天天气很好，你想和我去吗？ / 太好了！"""
    return (outside(SUNNY, GRASS) + sun(180, 38, 18) + cloud(52, 40, .9) + tree(26, 154, 1.05) + tree(336, 154, 1.05)
            + person("liuxiaolu", 126, 197, 1.12, arm="point", mood="happy") + person(NI, 234, 197, 1.12, arm="cheer")
            + say(296, 46, 92, 38, 250, 90, text="太好了", size=22) + at("太", 296, 46, 50, 24))


def h1_09_4():
    """上午九点，我们在学校见，好吗？ / 没问题！"""
    return (outside(SUNNY) + sun(34, 30, 11) + building(98, 150, 168, 134, "学校", win=False) + clock(182, 78, 26, 9)
            + rect(116, 66, 22, 24, SKYW, 1, 1.4) + rect(226, 66, 22, 24, SKYW, 1, 1.4) + tree(330, 152, 1.05)
            + person("liuxiaolu", 74, 197, 1.05, arm="wave", mood="happy") + person(NI, 286, 197, 1.05, arm="wave", flip=True)
            + at("九", 182, 78, 31))


def _duo(who, wall="#F6EBDD"):
    return room(wall) + who


def h1_09_p1():
    return (_duo(window(22, 18, 58, 62, "night") + person("mom", 116, 226, 1.4, mood="happy", bust=True) + person("girl", 232, 200, 1.7, mood="happy", bust=True)
                 + table(40, 280, 154) + wd("书", 176, 156, 52)) + huhu(318, 197, .9, "sleep") + line("M326 124h9l-9 11h9M340 104h11l-11 13h11", 2.4, INDIGO)
            + at("睡觉", 318, 168, 34, 40) + at("晚", 51, 49, 38) + at("读书 读", 176, 134, 42, 26))


def h1_09_p2():
    return (_duo(_singer("wangdan", 116, 1.2) + _singer("liuxiaolu", 236, 1.2, True), "#E9DFF0")
            + _notes(58, 56, 1.1) + _notes(300, 56, 1.1) + _notes(178, 40, 1.1))


def h1_09_p3():
    ball = circ(180, 178, 17, WHITE) + path("M180 169L189 176L185 186H175L171 176Z", INK, 1) + line("M180 169V161M189 176L196 173M185 186L190 193M175 186L170 193M171 176L164 173", 1.6)
    return (outside(SUNNY, GRASS) + cloud(60, 36, .9) + tree(326, 154, 1.1) + person("suhaimi", 106, 197, 1.2, arm="cheer", mood="happy", legs="stand")
            + person("boy", 256, 197, 1.5, arm="cheer", mood="happy") + ball + at("玩", 180, 160, 104, 48))


# ---------------------------------------------------------------- 10 Bertemu teman di telepon
def _halves(a, b, x=180):
    """two places at once (a phone call): a on the left, b on the right"""
    return a + area(x, -4, PW - x + 4, 210, WHITE) + b + line(f"M{x} -4V204", 5, WHITE) + line(f"M{x - 3} -4V204M{x + 3} -4V204", 1.4)


def h1_10_1():
    """喂，你现在在哪儿呢？ / 我在家呢，你有什么事？"""
    left = area(-4, -4, 184, 154, "#33436C") + area(-4, 150, 184, 60, WALK) + line("M0 150H180", 1.6) + moon(40, 32, 11) + building(98, 150, 74, 96, "学校", door=False)
    right = area(180, -4, 184, 154, "#F6EBDD") + area(180, 150, 184, 60, "#E6D3B5") + line("M180 150H360", 1.6) + window(200, 14, 50, 56, "night") + wd("猫", 334, 196, 36)
    return (_halves(left, right) + person("aina", 74, 197, 1.12, arm="phone", mood="talk") + rect(84, 98, 7, 13, INK, 2, 1)
            + person(NI, 270, 197, 1.12, arm="phone") + rect(281, 93, 7, 13, INK, 2, 1) + line("M300 84q8 8 0 18M308 78q12 14 0 30", 2.6, SEAL)
            + say(34, 76, 48, 36, 56, 96, text="喂", size=24)
            + rect(188, 142, 56, 6, WOOD, 1) + line("M194 148V178M238 148V178", 3) + wd("电脑", 216, 143, 38)
            + at("电脑", 216, 128, 26, 24) + at("电话", 285, 99, 17) + at("听见", 296, 96, 32, 26) + at("打电话", 74, 118, 40, 40) + at("手机", 285, 99, 17) + at("家", 270, 100, 84, 90) + at("喂", 34, 76, 28, 22))


def h1_10_2():
    """我们去吃饭吧。 / 去学校前边的饭店吧。"""
    return (area(-4, -4, 370, 144, "#33436C") + area(-4, 138, 370, 70, WALK) + line("M0 138H360", 1.6) + moon(34, 32, 12)
            + building(96, 138, 210, 124, "学校", door=False) + building(150, 176, 104, 80, "饭店", "#F6E3D3", INDIGO, win=False)
            + wc("面条儿", 172, 142, 28) + wc("饺子", 232, 144, 28)
            + person("aina", 60, 197, .98, arm="point", mood="happy") + person(NI, 304, 197, .98, arm="point", flip=True)
            + at("饭店 店", 202, 132, 58, 46) + at("前", 202, 132, 58, 46))


def h1_10_3():
    """你怎么去？ / 我坐出租车去，半个小时到。"""
    sky, ground = pavement(120)
    up = path("M-54 -38L-34 -68H30L56 -38Z", SUN) + path("M-42 -40L-28 -62H-4V-40Z", SKYW, 1.8) + path("M4 -62H26L42 -40H4Z", SKYW, 1.8)
    folk = person("man", 17, -13, .46, mood="smile", bust=True) + person(NI, -18, -13, .46, bust=True)
    low = (path("M-92 0V-26Q-92 -34 -82 -36L-54 -40H56L84 -34Q92 -32 92 -22V0Z", SUN) + line("M0 -38V-3M-14 -30h8M14 -30h8", 1.6)
           + rect(-88, -20, 176, 5, INK, 0, .1) + circ(-52, 2, 15, INK, 1) + circ(-52, 2, 6, GREY_L, 1.2) + circ(52, 2, 15, INK, 1)
           + circ(52, 2, 6, GREY_L, 1.2) + rect(84, -30, 8, 7, WHITE, 2, 1.2))
    cab = rect(-30, -84, 60, 17, WHITE, 3, 1.8) + sign("出租车", 0, -70, 16, SEAL) + up + folk + low
    return (sky + building(14, 120, 90, 98, "公司", "#E3EBF2", INDIGO) + building(252, 120, 94, 88, "饭店", "#F6E3D3", SEAL) + ground
            + tr(cab, 164, 178, 1.3) + arrow("M296 184H346M334 173L346 184L334 195", 6)
            + at("出租车 坐 车", 164, 130, 118, 66) + at("开车", 186, 112, 26, 24) + at("公司", 59, 34, 50, 22))


def h1_10_4():
    """我们几点见？ / 六点见。"""
    return (room("#F3E0CC", "#E3C9A3") + rect(20, 16, 84, 34, SEAL, 3) + sign("饭店", 62, 41, 23) + window(292, 16, 50, 58, "night") + clock(180, 46, 36, 6)
            + person("aina", 84, 197, 1.12, arm="wave", mood="happy") + person("wangdan", 180, 197, 1.05, mood="happy", arm="wave")
            + person(NI, 276, 197, 1.1, arm="wave", flip=True))


def h1_10_p1():
    return (room("#F6EBDD") + person("liuxiaolu", 100, 197, 1.2, mood="talk", arm="point") + person("wangdan", 244, 197, 1.2, mood="smile")
            + say(164, 46, 104, 60, 116, 88, wc("茶", 146, 46, 42) + sign("？", 190, 57, 30, SEAL)) + at("说话", 172, 140, 110, 60))


def h1_10_p2():
    return (outside(SUNNY, GRASS) + cloud(60, 34, .9) + tree(28, 154, 1) + building(262, 150, 90, 92, "饭店", "#F6E3D3", SEAL)
            + person("suhaimi", 104, 197, 1.12, arm="point", mood="happy") + person("aina", 172, 197, 1.12, arm="cheer", mood="happy")
            + arrow("M206 182H262M250 170L262 182L250 194", 7))


def h1_10_p3():
    return (room("#F6EBDD") + person("suhaimi", 104, 226, 1.4, mood="talk", arm="eat", bust=True)
            + person("liuxiaolu", 262, 226, 1.4, mood="smile", bust=True) + table(24, 336, 154) + wd("面条儿", 160, 156, 46)
           + ask(184, 48, 140, 84))
