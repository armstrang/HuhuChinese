"""HSK 2, chapters 6 to 10 (see panels_h2.py)"""

from .ink import (INK, WHITE, SEAL, INDIGO, JADE, OCHRE, SUN, PURPLE, WOOD, WOOD_D, SKYW, WATER, GREY, GREY_L, circ, ell, rect, path, line,
                  flat, dot, tr)
from .cast import person
from .panels import NI, WALK, GRASS, sign, area, arrow
from .stagekit import (at, wd, wc, room, outside, sun, moon, cloud, drops, window, board, clock, table, counter, building, tree, say, think, ask,
                       heart, cross, tag, unseen)
from .panels_h1b import _notes, _singer
from .panels_h2 import SUNNY, note, TWENTY


def bolt(cx, cy, s=1.0):
    """pain"""
    return tr(path("M-3 -12L8 -12L2 -3L9 -3L-6 13L-1 1L-8 1Z", "#E2543C", 1.6), cx, cy, s)


def bed(x, y, w=200, fill=INDIGO):
    """a bed, its pillow on the left; returns (behind, over the sleeper)"""
    return (rect(x, y - 62, 14, 62, WOOD_D, 4) + rect(x + w - 6, y - 44, 12, 44, WOOD_D, 4) + rect(x + 10, y - 38, w - 12, 28, WHITE, 4)
            + ell(x + 46, y - 44, 30, 12, WHITE),
            path(f"M{x + 74} {y - 40}Q{x + 80} {y - 58} {x + 104} {y - 56}L{x + w - 20} {y - 52}Q{x + w - 8} {y - 50} {x + w - 8} {y - 10}H{x + 74}Z", fill))


def lying(k, x, y, mood="sleep", s=1.0):
    return tr(person(k, 0, 0, 1.0, mood=mood, bust=True), x + 134, y - 41, s, rot=-90)


# ---------------------------------------------------------------- 6 Membelikan obat sakit kepala
def _pharmacy(sg="药店", goods=True):
    shelf = rect(20, 92, 118, 6, WOOD_D, 1) + "".join(rect(26 + i * 18, 72 - (i % 2) * 5, 12, 20 + (i % 2) * 5, c, 2, 1.4) for i, c in
                                                     enumerate((JADE, WHITE, SEAL, SUN, INDIGO, WHITE)))
    return room("#E9F0EC", "#D7DDD6") + rect(30, 14, 92, 34, JADE, 3) + sign(sg, 76, 40, 25) + (shelf if goods else "")


def h2_06_1():
    """你哪儿不舒服？ / 不是我，是我朋友头疼。"""
    sick = unseen(lambda: person("suhaimi", 232, 104, .84, mood="worry", bust=True))
    wash = rect(306, 34, 46, 118, WOOD_D, 2) + wc("洗手间", 329, 70, 34)
    return (_pharmacy() + person("doctor", 78, 208, 1.12, mood="talk", bust=True) + counter(10, 160, 154) + wash
            + say(232, 44, 92, 76, 236, 94, sick + bolt(262, 26, .9) + bolt(202, 26, .9)) + person(NI, 236, 197, 1.12)
            + at("头 疼", 232, 36, 48, 36) + at("药店", 76, 31, 54, 24) + at("洗手间", 329, 92, 28, 64) + at("身体", 232, 44, 50, 42))


def h2_06_2():
    """他头疼多长时间了？ / 两天了，因为他太累了。"""
    b, over = bed(150, 172, 192, PURPLE)
    days = "".join(rect(x, 26, 34, 36, WHITE, 3, 1.8) + rect(x, 26, 34, 9, SEAL, 2, 1.4) + sun(x + 17, 49, 5) for x in (196, 240))
    return (room("#E3E1EC", "#D2C4B0") + window(18, 16, 58, 62) + b + lying("suhaimi", 150, 172, "worry") + over + bolt(168, 86, 1.0) + bolt(204, 90, .9)
            + person(NI, 100, 197, 1.12, arm="point") + days + at("累", 196, 124, 46, 32))


def h2_06_3():
    """一天吃三次，每次吃两个。 / 我记得了。"""
    pill = lambda x, y: tr(rect(-9, -4.5, 9, 9, SEAL, 3, 1.4) + rect(0, -4.5, 9, 9, WHITE, 3, 1.4), x, y, 1, rot=-30)
    plan = rect(134, 10, 192, 82, WHITE, 5)
    for i, ic in enumerate((sun(166, 34, 7), sun(230, 34, 10), moon(292, 34, 10))):
        plan += ic + pill(156 + i * 64, 68) + pill(176 + i * 64, 68)
    plan += line("M198 18V84M262 18V84", 1.2)
    return (_pharmacy(goods=False) + plan + person("doctor", 82, 208, 1.12, arm="point", mood="talk", bust=True) + wd("药", 160, 153, 40)
            + counter(10, 230, 154) + person(NI, 290, 197, 1.08, arm="wave", flip=True) + at("药 拿", 160, 134, 28, 28) + at("每", 230, 52, 98, 44) + at("记得 手", 262, 110, 22))


def h2_06_4():
    """让他多喝水，多休息。 / 我告诉他。"""
    b, over = bed(140, 176, 200, PURPLE)
    return (room("#E3E1EC", "#D2C4B0") + window(278, 14, 60, 62) + b + lying("suhaimi", 140, 176, "smile") + over
            + person(NI, 60, 197, 1.12, arm="point") + rect(94, 146, 38, 6, WOOD, 1) + line("M100 152V190M126 152V190", 3) + wd("水", 104, 146, 15) + wd("药", 122, 146, 17)
            + say(126, 48, 124, 56, 78, 94, wc("水", 98, 48, 40) + wc("床", 152, 50, 46)) + at("让 告诉", 126, 48, 64, 38) + at("希望 快"))


def h2_06_p1():
    return (room("#EDE6DC") + window(24, 14, 130, 118, "rain") + person("wangdan", 226, 197, 1.2, mood="smile") + wc("伞", 306, 160, 56))


def h2_06_p2():
    b, over = bed(70, 184, 224)
    return (room("#E3E1EC", "#D2C4B0") + window(20, 14, 62, 66, "night") + b + lying("aina", 70, 184) + over + line("M196 66h14l-14 16h14M224 42h18l-18 20h18", 3, INDIGO))


def h2_06_p3():
    return (room("#F6EBDD") + person("liuxiaolu", 130, 197, 1.3, arm="phone", mood="worry") + bolt(172, 62, 1.1) + wc("眼睛", 262, 54, 72) + bolt(308, 36, 1.0)
            + wd("书", 262, 160, 60) + cross(262, 142, 12) + table(214, 310, 160) + at("眼睛", 262, 54, 46, 32))


# ---------------------------------------------------------------- 7 Potong rambut di salon
def _salon():
    mirror = rect(20, 20, 84, 104, WOOD, 40) + rect(28, 28, 68, 88, SKYW, 33, 1.6) + line("M42 62L58 44M42 84L70 52", 2.4, WHITE)
    return room("#F3E3E1", "#DCCFC4") + mirror + rect(12, 128, 100, 6, WOOD_D, 1)


def _scissors(cx, cy, s=1.0, rot=0):
    return tr(line("M-3 0L16 -14M-3 0L16 10", 3.4, GREY) + circ(-8, -5, 5, "none", 2.6) + circ(-9, 5, 5, "none", 2.6), cx, cy, s, rot=rot)


def _long_hair(x, y, s):
    """你's hair before the cut: down to the shoulders"""
    return tr(path("M-13 -88Q-15 -101 0 -101Q15 -101 13 -88L16 -54Q11 -50 8 -56L9 -78H-9L-8 -56Q-11 -50 -16 -54Z", "#2A2220", 1.6), x, y, s)


def _long(x, y, s, **k):
    return _long_hair(x, y, s) + person(NI, x, y, s, **k) + tr(path("M-12 -86Q-17 -66 -15 -56Q-11 -52 -9 -58Q-11 -72 -10.5 -84ZM12 -86Q17 -66 15 -56Q11 -52 9 -58Q11 -72 10.5 -84Z", "#2A2220", 1.6), x, y, s)


def _barber(x, y=197, s=1.12, **k):
    return person("man", x, y, s, **k)


def h2_07_1():
    """你今天想做什么？ / 我的头发太长了，请你帮我做一下。"""
    basin = rect(306, 116, 44, 10, WHITE, 4) + rect(318, 126, 20, 74, GREY_L, 2) + line("M328 116V98Q328 90 318 90", 4, GREY) + line("M318 94v12", 3, WATER)
    return (_salon() + basin + _long(176, 200, 1.12, legs="sit") + rect(146, 178, 60, 8, SEAL, 3) + person("aina", 262, 197, 1.08, mood="smile")
            + _barber(76, mood="talk", arm="point") + _scissors(116, 106, 1.0) + at("长", 176, 126, 32, 38) + at("帮", 98, 128, 56, 62) + at("洗", 328, 126, 26, 44) + at("比 经常"))


def h2_07_2():
    """前面的头发也要做吗？ / 前面的不要动，后面的帮我做一下。"""
    def head(cx, back):
        s = tr(path("M-14 -92Q-15 -106 0 -106Q15 -106 14 -92L16 -52H-16Z", "#4A4440" if back else "#2A2220", 1.8 / 1.3) + "", cx, 178, 1.3)
        return s + ("" if back else circ(cx, 71, 14.5, "#E7BE98") + path(f"M{cx - 15} 68Q{cx - 14} 52 {cx} 52Q{cx + 14} 52 {cx + 15} 68Q{cx} 60 {cx - 15} 68Z", INK, 1.6))
    box = rect(126, 12, 214, 112, WHITE, 6) + line("M233 18V118", 1.4)
    return (_salon() + box + head(180, False) + head(286, True) + cross(212, 38, 9) + _scissors(312, 96, 1.1, -30)
            + tag("前面", 180, 140, 17) + tag("后面", 286, 140, 17) + _barber(66, mood="talk", arm="point") + at("前面 动", 180, 66, 48, 54) + at("过去"))


def h2_07_3():
    """做好了！你看看怎么样？ / 很好看，谢谢你！"""
    shelf = "".join(rect(22 + i * 18, 110 - (i % 2) * 6, 11, 18 + (i % 2) * 6, c, 2, 1.4) for i, c in enumerate((JADE, SEAL, SUN, PURPLE, WHITE)))
    refl = unseen(lambda: person(NI, 62, 154, .74, bust=True))
    return (_salon() + refl + rect(20, 104, 84, 21, "#F3E3E1", 0, .01) + shelf + person(NI, 152, 197, 1.12, arm="cheer") + _barber(224, mood="happy", arm="wave")
            + person("aina", 302, 197, 1.12, arm="cheer", mood="happy") + at("上面", 62, 116, 52, 22) + at("着 正"))


def h2_07_4():
    """你下次再来，可以便宜十块。 / 好啊，我下次再来。"""
    card = rect(28, 18, 132, 58, SUN, 5) + rect(34, 24, 120, 46, WHITE, 3, 1.4) + sign("便宜十块", 94, 56, 26, SEAL)
    return (room("#F3E3E1", "#DCCFC4") + card + rect(282, 34, 62, 118, WOOD_D, 2) + rect(290, 44, 46, 60, SKYW, 2, 1.4) + dot(291, 122, 3, SUN)
            + _barber(104, mood="happy", arm="wave") + person(NI, 232, 197, 1.12, arm="wave") + at("快要"))


def h2_07_p1():
    return (room("#F1E7D6") + person("wangdan", 116, 197, 1.2, arm="point", mood="happy") + wc("照片", 184, 96, 62) + person("liuxiaolu", 262, 197, 1.2, mood="happy"))


def h2_07_p2():
    phones = line("M190 86Q190 62 212 62Q234 62 234 86", 4) + rect(185, 84, 10, 16, SEAL, 4, 1.6) + rect(229, 84, 10, 16, SEAL, 4, 1.6)
    return (room("#E9DFF0") + person("suhaimi", 104, 197, 1.2, arm="point", mood="talk") + person("aina", 212, 197, 1.3, mood="happy") + phones + _notes(292, 58, 1.2) + _notes(48, 52, 1.0))


def h2_07_p3():
    sofa = rect(92, 104, 184, 62, JADE, 12) + rect(80, 128, 24, 54, JADE, 9) + rect(264, 128, 24, 54, JADE, 9)
    return (room("#EDE6DC") + clock(56, 44, 24, 3) + window(284, 16, 56, 60) + sofa + person("suhaimi", 184, 198, 1.2, legs="sit", mood="sleep") + rect(300, 146, 46, 6, WOOD, 1)
            + line("M306 152V192M340 152V192", 3) + wd("茶", 323, 146, 28) + at("一会儿", 56, 44, 30))


# ---------------------------------------------------------------- 8 Mendaftar gym / olahraga
def _gym(sg="运动"):
    return room("#E8EEF0", "#CFC6B8") + rect(20, 14, 92, 34, INDIGO, 3) + sign(sg, 66, 40, 25)


def h2_08_1():
    """你喜欢什么运动？ / 我喜欢跑步，我也会游泳。"""
    run = unseen(lambda: tr(person(NI, 0, 0, .62, arm="cheer"), 214, 80)) + line("M186 44h10M184 54h10M187 64h9", 2.4, GREY)
    return (_gym() + person("clerk", 72, 208, 1.12, mood="talk", bust=True) + counter(10, 142, 154) + person(NI, 210, 197, 1.12) + person("suhaimi", 296, 197, 1.12, mood="happy", arm="wave")
            + say(248, 46, 150, 78, 216, 94, run + wc("游泳", 284, 48, 62)) + at("跑步 跑", 208, 46, 34, 36) + at("游泳 游", 284, 48, 38, 32) + at("运动", 66, 31, 54, 24))


def _pool(x, y, w, h):
    return rect(x, y, w, h, WATER, 6) + "".join(line(f"M{x + 10 + (r % 2) * 10} {y + 14 + r * 14}q8 -6 16 0t16 0t16 0" + ("t16 0t16 0" if w > 120 else ""), 1.8, WHITE) for r in range(int((h - 10) // 14)))


def h2_08_2():
    """这儿可以跑步，也可以游泳。一个月两百块。 / 不贵。"""
    mill = rect(30, 162, 92, 10, INK, 4) + line("M112 162L122 96H98", 4.4) + rect(90, 88, 26, 12, SKYW, 2, 1.6)
    return (_gym() + tag("一个月两百块", 252, 32, 20) + mill + person("suhaimi", 66, 164, .92, arm="wave", mood="happy") + _pool(152, 104, 194, 64)
            + person("wangdan", 214, 195, .94, arm="wave", mood="happy", bust=True) + rect(156, 134, 186, 30, WATER, 0, .01) + line("M166 146q8 -6 16 0t16 0t16 0t16 0t16 0t16 0t16 0t16 0M176 158q8 -6 16 0t16 0t16 0t16 0t16 0t16 0", 1.8, WHITE)
            + at("等"))


def h2_08_3():
    """早上七点到晚上十点。你今天想游泳吗？ / 我明天可能来。"""
    b = rect(120, 8, 222, 82, WHITE, 4) + rect(126, 14, 98, 70, "#F8E3C4", 3, 1.4) + rect(238, 14, 98, 70, "#33436C", 3, 1.4) + sun(148, 48, 9) + clock(192, 48, 24, 7) + moon(262, 48, 11) + \
        clock(306, 48, 24, 10) + line("M226 48h10", 3, SEAL)
    return (_gym() + b + rect(152, 98, 48, 53, WOOD_D, 2) + rect(157, 103, 38, 48, INK, 1, 1) + path("M157 103L176 108V157L157 151Z", "#E2C08C", 1.6) + person("clerk", 86, 197, 1.1, arm="point", mood="talk")
            + person(NI, 268, 197, 1.05) + at("门", 176, 126, 32, 34))


def h2_08_4():
    """可以游一次，不要钱。 / 太好了，我会来的！"""
    tk = rect(112, 96, 70, 36, "#CFE3F2", 3, 1.8) + wc("游泳", 147, 114, 40)
    return (_gym() + person("clerk", 72, 197, 1.12, arm="point", mood="happy") + tk + person(NI, 226, 197, 1.12, arm="cheer") + person("wangdan", 304, 197, 1.12, arm="cheer", mood="happy")
            + say(272, 44, 92, 38, 238, 86, text="太好了", size=23))


BALL = circ(0, 0, 17, WHITE) + path("M0 -9L9 -2L5 8H-5L-9 -2Z", INK, 1) + line("M0 -9V-17M9 -2L16 -5M5 8L10 15M-5 8L-10 15M-9 -2L-16 -5", 1.6)


def _no(cx, cy, r=24):
    return circ(cx, cy, r, "none", 0.1) + f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="none" stroke="{SEAL}" stroke-width="5.4"/>' + line(f"M{cx - r * .7:.0f} {cy - r * .7:.0f}L{cx + r * .7:.0f} {cy + r * .7:.0f}", 5.4, SEAL)


def h2_08_p1():
    goal = line("M250 152V84H350V152", 4.4, WHITE) + line("M250 152V84H350V152", 1.4) + line("M266 84V152M282 84V152M298 84V152M314 84V152M330 84V152M250 100H350M250 118H350M250 136H350", .8, GREY)
    return (outside(SUNNY, GRASS) + sun(40, 34, 11) + goal + person("kid", 210, 197, 1.5, arm="cheer", mood="happy") + person("suhaimi", 92, 197, 1.2, arm="cheer", mood="happy") + tr(BALL, 154, 180)
            + at("足球 球", 154, 180, 24) + at("踢", 128, 150, 68, 54))


def h2_08_p2():
    return (outside() + building(200, 150, 150, 116, "医院") + wc("篮球", 120, 176, 32) + person("teeng", 78, 197, 1.35, arm="hold", mood="worry")
            + rect(130, 32, 60, 60, WHITE, 6) + wc("篮球", 160, 62, 34) + _no(160, 62, 24) + line("M160 92V152", 4, GREY) + at("篮球 打", 160, 62, 34))


def h2_08_p3():
    return (outside("#DCE5EC", GRASS) + person("liuxiaolu", 116, 197, 1.2, mood="worry", arm="point") + think(246, 58, 160, 92, 152, 100, sign("明天", 208, 68, 24, INK) + cloud(266, 44, .85, GREY_L)
            + drops(250, 60, 290, 92, 14) + sign("？", 308, 70, 26, SEAL)))


# ---------------------------------------------------------------- 9 Janjian nonton film
def h2_09_1():
    """电影院有新的…电影，你想去看吗？ / 好啊，我很想看！"""
    poster = rect(24, 12, 88, 100, INDIGO, 3) + rect(31, 19, 74, 62, "#F6E3B8", 1, 1.4) + unseen(lambda: person("man", 54, 118, .74, bust=True, mood="laugh") + person("woman", 84, 118, .74, bust=True, mood="laugh")) + \
        rect(31, 82, 74, 24, WHITE, 1, 1.4) + sign("新电影", 68, 100.5, 18, SEAL)
    return (room("#F1E7D6") + poster + person("liuxiaolu", 162, 197, 1.12, arm="point", mood="talk", flip=True) + person(NI, 272, 197, 1.12, arm="cheer")
            + at("外国 意思"))


def h2_09_2():
    """星期六晚上七点，怎么样？ / 可以，我不忙。"""
    cal = rect(120, 12, 72, 72, WHITE, 3) + rect(120, 12, 72, 14, SEAL, 3) + sign("星期六", 156, 63, 21, INK)
    return (room("#F1E7D6") + cal + rect(200, 12, 122, 72, "#33436C", 4) + moon(226, 48, 13) + clock(284, 48, 27, 7) + person("liuxiaolu", 86, 197, 1.1, arm="point", mood="talk")
            + person(NI, 282, 197, 1.05, arm="wave", flip=True))


def h2_09_3():
    """我在网上买票。你想坐前面还是后面？ / 坐后面吧。"""
    seats = rect(150, 6, 196, 92, WHITE, 5) + rect(186, 12, 124, 9, INDIGO, 2, 1.4) + "".join(
        rect(180 + c * 23, 28 + r * 16, 17, 11, SEAL if r == 3 and c in (2, 3) else GREY_L, 3, 1.3) for r in range(4) for c in range(6)) + \
        sign("前", 166, 40, 15, INK) + sign("后", 166, 88, 15, SEAL)
    lap = wd("电脑", 104, 153, 54)
    return (room("#F6EBDD") + seats + person("liuxiaolu", 44, 210, 1.12, arm="point", mood="talk", bust=True) + table(10, 176, 154) + lap + person(NI, 246, 197, .98, arm="wave")
            + at("后面", 240, 82, 76, 17) + at("网上", 104, 132, 38, 34) + at("得", 240, 82, 76, 17))


def h2_09_4():
    """我们一起吃晚饭，好吗？ / 五点半在门口见吧。"""
    return (outside("#F6DDC4") + building(70, 150, 220, 136, "电影院", "#F3E3C9", INDIGO, door=False, win=False) + wc("电影", 122, 76, 50) + clock(236, 76, 27, 5, 30)
            + rect(150, 100, 60, 50, "#3B3533", 1) + line("M180 100V150", 2, WOOD_D) + person("liuxiaolu", 62, 197, 1.0, arm="wave", mood="happy") + person("wangdan", 180, 197, 1.0, mood="happy")
            + person(NI, 304, 197, 1.0, arm="wave", flip=True) + at("门口", 180, 126, 40, 36) + at("一起", 180, 148, 150, 56) + at("出来"))


def _or(a, b, k):
    """this or that: someone, two things in the bubble"""
    return room("#F6EBDD") + person(k, 86, 197, 1.2, mood="talk", arm="point") + say(228, 50, 206, 82, 118, 106, wc(a, 176, 50, 60) + wc(b, 282, 50, 60) + sign("？", 229, 65, 38, SEAL))


def h2_09_p1():
    return _or("茶", "咖啡", "wangdan")


def h2_09_p2():
    return (room("#F1E7D6") + line("M180 8V150", 2, WOOD_D) + person("suhaimi", 92, 197, 1.2, arm="hold", mood="laugh", hold=wc("书", 0, -2, 36)) + person("aina", 268, 197, 1.25, arm="hold", mood="sleep", hold=wc("书", 0, -2, 36))
            + line("M44 74l-10 -6M42 92h-12M140 74l10 -6M142 92h12", 3, SUN) + line("M312 64h12l-12 14h12", 2.8, INDIGO)
            + at("有意思 笑", 92, 128, 56, 70) + at("没意思", 268, 128, 52, 70))


def h2_09_p3():
    return _or("唱歌", "跳舞", "wangdan") + at("跳舞", 282, 50, 40, 38)


# ---------------------------------------------------------------- 10 Tas tertinggal di kafe
def black_bag(cx, base, s=1.0):
    return tr(path("M-11 -34Q-11 -50 0 -50Q11 -50 11 -34", "none", 3.4 / s) + path("M-26 -36H26L23 0H-23Z", "#3A3432", 2 / s) + rect(-7, -26, 14, 9, SUN, 2, 1.4 / s), cx, base, s)


def _cafe():
    return (room("#EFE3D3", "#DCC5A2") + rect(18, 14, 92, 34, "#7A5A2E", 3) + sign("咖啡", 64, 40, 25) + rect(304, 34, 46, 118, WOOD_D, 2) + rect(310, 42, 34, 54, SKYW, 2, 1.4)
            + dot(310, 116, 2.8, SUN))


def h2_10_1():
    """你在找东西吗？ / 我的包忘在这儿了。"""
    return (_cafe() + person("clerk", 78, 208, 1.12, mood="talk", bust=True) + counter(10, 150, 154) + wd("咖啡", 124, 151, 26) + person(NI, 214, 197, 1.12) + person("aina", 274, 197, 1.05, mood="worry")
            + say(222, 46, 96, 62, 216, 92, tr(black_bag(0, 0), 204, 66, .84) + sign("？", 250, 58, 28, SEAL)) + at("忘", 204, 48, 28) + at("回来 自己"))


def h2_10_2():
    """你是坐在哪儿的？是什么颜色的？ / 我坐在门口旁边，是黑色的。"""
    pal = "".join(circ(x, 30, 8, c, 1.6) for x, c in ((184, SEAL), (206, INDIGO), (228, JADE), (250, "#2E2927")))
    ring = f'<circle cx="250" cy="30" r="12.5" fill="none" stroke="{SEAL}" stroke-width="3"/>'
    return (_cafe() + sign("门口", 327, 27, 19, INK) + rect(166, 12, 104, 36, WHITE, 6) + pal + ring + person("clerk", 62, 197, 1.08, mood="talk") + person(NI, 148, 197, 1.08, arm="point")
            + rect(212, 140, 68, 7, WOOD, 2) + line("M222 147V194M270 147V194", 3.4) + wd("咖啡", 246, 140, 26)
            + at("黑色", 250, 30, 17) + at("颜色", 218, 30, 56, 22) + at("旁边", 246, 160, 42, 40) + at("下面", 246, 172, 30, 26))


def h2_10_3():
    """你看，是不是这个？ / 对，是这个！太好了！"""
    return (_cafe() + person("clerk", 100, 197, 1.12, arm="cheer", mood="happy") + black_bag(162, 128, 1.25) + person(NI, 240, 197, 1.12, arm="cheer")
            + at("包", 162, 98, 42, 46) + at("已经"))


def h2_10_4():
    """里面的东西都在吗？ / 都在，太谢谢你了！"""
    bag = path("M130 116Q180 98 230 116L224 154H136Z", "#3A3432", 2.2) + ell(180, 116, 50, 11, "#5A5450", 2) + rect(172, 128, 16, 10, SUN, 2, 1.4)
    return (_cafe() + wd("本子", 152, 114, 26) + wd("笔", 182, 110, 30) + wd("手机", 210, 114, 15) + bag + table(96, 264, 154) + person(NI, 60, 197, 1.12, arm="cheer")
            + person("aina", 292, 197, 1.08, arm="wave", mood="happy", flip=True) + at("里面", 180, 114, 58, 30) + at("本子", 152, 92, 21, 24) + at("笔", 182, 88, 21, 24))


def _then(a, b, who):
    """first a, then b"""
    return room("#F6EBDD") + rect(14, 12, 134, 92, WHITE, 8) + a + rect(212, 12, 134, 92, WHITE, 8) + b + arrow("M156 58H200M188 44L202 58L188 72", 7) + who


def h2_10_p1():
    return _then(building(34, 94, 94, 72, "学校"), wc("家", 279, 58, 72), person("wangdan", 180, 198, .92, arm="wave", mood="happy") + wd("书包", 226, 196, 28)
                 + at("书包", 226, 178, 24))


def h2_10_p2():
    return _then(wc("碗", 81, 58, 76), wc("睡觉", 279, 58, 88), person("suhaimi", 180, 198, .88, mood="sleep"))


def h2_10_p3():
    return _then(wc("家", 81, 58, 72), wc("手机", 268, 58, 64) + line("M294 36q9 22 0 44M304 28q14 30 0 60", 3, SEAL), person("aina", 180, 198, .92, arm="phone", mood="talk"))
