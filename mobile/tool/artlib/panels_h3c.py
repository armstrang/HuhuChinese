"""HSK 3, chapters 9 to 12 (see panels_h3a.py)"""

from .ink import (INK, WHITE, SEAL, INDIGO, JADE, OCHRE, SUN, ORANGE, PINK, PURPLE, WOOD, WOOD_D, SKYW, WATER, GREY, GREY_L, circ, ell, rect, path, line,
                  flat, dot, tr)
from .cast import person, huhu
from .panels import NI, WALK, GRASS, SKY, sign, area, arrow, suitcase, mall
from .stagekit import (at, wd, wc, room, outside, sun, moon, cloud, drops, window, board, clock, table, counter, building, tree, say, think, ask, cross, tag, unseen, book, heart, lantern)
from .panels_h1b import _halves, _notes
from .panels_h2 import SUNNY, note, ringing, _phone, HUNDRED, TWENTY, shirt
from .panels_h2b import bolt, bed, lying, _no, _then
from .panels_h3a import held, day, bars, _work, _cosy, _porch
from .panels_h3b import TICK, big_phone, cake, _office, screen

GREEN = "#4E9A66"


# ---------------------------------------------------------------- 9 HP tertinggal di taksi
def cab(cx, base, w=120, fill=GREEN, driver=False):
    """a taxi from the side, its nose to the right"""
    k = w / 120
    d = person("man", 14, 12, .62, mood="smile", bust=True) if driver else ""
    return tr(rect(-10, -72, 24, 9, SUN, 3) + path("M-34 -34L-22 -60Q-20 -64 -15 -64H18Q23 -64 27 -60L42 -34Z", "#DCE8F2", 2) + (tr(d, 0, -2) if driver else "") + line("M2 -63V-35", 2.4)
              + path("M-58 -10V-26Q-58 -35 -48 -35H44Q58 -34 60 -22V-10Z", fill, 2) + rect(-58, -24, 118, 6, WHITE, 0, 1.2) + "".join(circ(x, -9, 11, INK, 1.4) + circ(x, -9, 4.6, GREY_L, 1.2) for x in (-32, 34)), cx, base, k)


def _callcentre(x0=200):
    return (area(x0, -4, 370 - x0, 154, "#FBF0DC") + area(x0, 150, 370 - x0, 60, "#DDCBAA") + line(f"M{x0} 150H360", 1.6) + rect(x0 + 34, 12, 96, 32, SUN, 3) + sign("出租车", x0 + 82, 36, 23, INK))


def _operator(cx=282, mood="talk"):
    s = 1.12
    hd = line(f"M{cx - 14} {208 - 86 * s:.0f}Q{cx - 14} {208 - 104 * s:.0f} {cx} {208 - 104 * s:.0f}Q{cx + 14} {208 - 104 * s:.0f} {cx + 14} {208 - 86 * s:.0f}", 3) + rect(cx - 18, 106, 7, 13, INK, 3, 1) + rect(cx + 11, 106, 7, 13, INK, 3, 1)
    return person("woman", cx, 208, s, mood=mood, bust=True) + hd + table(214, 352, 156) + wd("电脑", 330, 157, 42)


def _kerb(x0=-4, w=208):
    return area(x0, -4, w, 154, SKY) + area(x0, 150, w, 60, WALK) + line(f"M{x0} 150h{w}", 1.6)


def h3_09_1():
    """请问有什么能帮您？ / 你好，我朋友的手机忘在出租车上了。"""
    return (_halves(_kerb(), _callcentre(), 200) + person("aina", 48, 197, 1.12, mood="worry") + person(NI, 132, 197, 1.12, arm="phone") + held(NI, 132) + say(100, 40, 120, 62, 128, 90, cab(84, 64, 62) + wc("手机", 138, 40, 40)) + _operator()
            + at("忘记 不见", 138, 40, 22, 28) + at("发生 刚才"))


def h3_09_2():
    """什么颜色的车？在哪儿下的车？ / 是一辆绿色的车，她在医院旁边下的车。"""
    return (outside(ground="#C9C2BB", fy=132) + building(8, 132, 116, 112, "医院") + tree(150, 134, .9) + cab(226, 164, 132) + area(-4, 172, 368, 40, WALK) + line("M0 172H360", 1.6)
            + person("aina", 122, 197, 1.0, mood="worry") + arrow("M176 118Q160 104 146 118M160 122L145 119L148 104", 5) + at("汽车", 226, 124, 74, 46) + at("路边", 122, 150, 40, 48) + at("急", 122, 104, 24, 22))


def h3_09_3():
    """找到了！手机就在车上。要让司机送过来吗？ / 请他送过来，车钱我们给。"""
    return (outside(ground="#C9C2BB", fy=132) + tree(326, 134, 1.0) + cab(214, 170, 190, driver=True) + area(-4, 184, 368, 40, WALK) + line("M0 184H360", 1.6) + wc("手机", 132, 60, 46) + arrow("M136 88L170 104M168 92L172 105L158 108", 4)
            + at("司机", 236, 84, 26, 28) + at("发现", 132, 60, 26, 30))


def h3_09_4():
    """你们现在在什么地方？ / 我们在商场门口等他。"""
    return (outside(ground="#E3DACB", fy=140) + mall(150, 140, 190, 122) + clock(82, 44, 28, 3, 30) + person("aina", 214, 197, 1.0, mood="smile") + person(NI, 276, 197, 1.0, arm="phone") + held(NI, 276, 1.0)
            + at("地方", 245, 78, 104, 66))


def h3_09_5():
    """这是你朋友的手机。 / 对，是我！太谢谢您了。"""
    return (outside(ground="#C9C2BB", fy=132) + cab(58, 160, 140) + area(-4, 168, 368, 40, WALK) + line("M0 168H360", 1.6) + person("man", 156, 197, 1.12, arm="point", mood="happy") + wc("手机", 203, 104, 28) + person(NI, 242, 197, 1.12, arm="point", flip=True) + person("aina", 312, 197, 1.12, arm="cheer", mood="happy"))


def h3_09_6():
    """你看看，是不是这个？ / 是这个，谢谢您送过来。"""
    pic = area(143, 32, 74, 88, SUNNY) + unseen(lambda: tr(person("aina", 0, 0, 1.0, mood="happy", bust=True), 180, 168)) + rect(140, 121, 80, 20, INK, 0, .1)
    return (room("#EEF0F2", "#DDD8D2") + big_phone(180, 80, 84, pic) + person("man", 78, 197, 1.12, arm="point", mood="talk") + person("aina", 286, 197, 1.12, arm="point", mood="happy", flip=True) + TICK(236, 44, 1.3))


def h3_09_7():
    """车钱一共二十块。 / 好的，这是二十块，请您拿好。"""
    wallet = path("M226 10H334Q342 10 342 18V62Q342 70 334 70H226Q218 70 218 62V18Q218 10 226 10Z", "#7A5A2E", 2.2) + wc("信用卡", 250, 40, 50) + tr(wc("信用卡", 0, 0, 50).replace(INDIGO, JADE), 308, 40) + line("M280 10V70", 1.8)
    return (outside(ground="#C9C2BB", fy=132) + cab(54, 160, 130) + area(-4, 168, 368, 40, WALK) + line("M0 168H360", 1.6) + person("man", 132, 197, 1.12, arm="point", mood="happy") + note(188, 108, "二十", TWENTY, 1.15) + wallet + person(NI, 248, 197, 1.12, arm="point", flip=True)
            + at("信用卡", 250, 40, 32, 24) + at("银行卡", 308, 40, 32, 24))


def h3_09_8():
    """你朋友是外国人吧？ / 对，她刚来中国，汉语还不太好。"""
    globe = circ(62, 48, 32, WATER, 2) + path("M40 36Q50 24 64 30Q70 40 58 46Q46 48 40 36ZM62 58Q76 48 86 58Q80 74 66 74Z", "#9CC08F", 1.6)
    return (outside(ground="#C9C2BB", fy=132) + globe + arrow("M104 44Q160 14 206 48M192 47L207 49L208 34", 5) + wc("飞机", 152, 32, 38) + cab(290, 164, 124, driver=True) * 1 + area(-4, 176, 368, 40, WALK) + line("M0 176H360", 1.6) + person("aina", 206, 197, 1.05, arm="wave", mood="happy") + person(NI, 134, 197, 1.05, arm="wave")
            + at("刚", 206, 110, 40, 70))


def h3_09_p1():
    """老师叫他回答问题。"""
    return (room("#EDF0EA") + board(126, 12, 108, 70, "？", 44) + person("teacher", 74, 197, 1.2, arm="point", mood="talk") + person("suhaimi", 278, 197, 1.2, arm="wave", mood="talk") + say(318, 44, 44, 40, 294, 78, line("M308 39H328M308 48H322", 3, SEAL)))


def h3_09_p2():
    """朋友请我喝咖啡。"""
    return (room("#EFE3D3", "#DCC5A2") + rect(18, 14, 92, 34, "#7A5A2E", 3) + sign("咖啡", 64, 40, 25) + person("liuxiaolu", 104, 208, 1.2, arm="point", mood="happy", bust=True) + person(NI, 262, 208, 1.2, arm="wave", bust=True) + table(30, 332, 154) + wd("咖啡", 164, 155, 42) + wd("咖啡", 212, 155, 42))


def h3_09_p3():
    """他让别人先走。"""
    x = "".join(rect(118 + i * 22, 136, 12, 66, WHITE, 0, .01) for i in range(6))
    light = line("M44 196V60", 5) + rect(32, 18, 24, 50, INK, 5) + circ(44, 32, 7, GREY, 1) + circ(44, 53, 7, "#6CC081", 1)
    return (area(-4, -4, 368, 140, SKY) + building(230, 118, 110, 90, "超市", "#F6EFE6", JADE) + tree(92, 120, .8) + area(-4, 118, 368, 90, "#B9B2AC") + line("M0 118H360", 1.6) + x + light + person("suhaimi", 92, 197, 1.1, arm="point", mood="smile") + person("gma", 182, 190, 1.05, mood="happy")
            + arrow("M222 158H290M276 145L290 158L276 171", 7) + at("别人", 182, 130, 34, 62) + at("路口", 170, 166, 130, 34))


# ---------------------------------------------------------------- 10 Kelas masak akhir pekan
def apron(cx, cy, s=1.0, fill=WHITE):
    return tr(path("M-8 -26Q0 -34 8 -26", "none", 2) + path("M-9 -26H9L12 -10H18V24H-18V-10H-12Z", fill, 1.8) + rect(-9, 0, 18, 11, "none", 2, 1.3), cx, cy, s)


def _kitchen(sg="中国菜"):
    pans = line("M20 60H128", 2.4) + "".join(line(f"M{x} 60v8", 1.6) + circ(x, 80, 12, c, 1.8) for x, c in ((36, GREY), (72, GREY_L), (108, GREY)))
    return room("#FBEEDC", "#E0CBA8") + rect(20, 10, 108, 34, SEAL, 3) + sign(sg, 74, 35.5, 25) + pans


def h3_10_1():
    """你们想学做中国菜吗？ / 对，我和朋友想学做中国菜。"""
    return (_kitchen() + person("teacher", 78, 197, 1.12, arm="wave", mood="talk") + person(NI, 210, 197, 1.12) + person("suhaimi", 290, 197, 1.12, arm="wave", mood="happy") + say(230, 42, 124, 58, 216, 92, wc("饺子", 200, 44, 44) + wc("做饭", 256, 42, 48)))


def h3_10_2():
    """我们有平时晚上的班和周末班，你们想上哪个？ / 周末班吧。"""
    a = rect(136, 8, 92, 82, "#33436C", 5) + moon(154, 26, 8) + sign("平时", 192, 35, 20) + "".join(rect(141 + i * 17, 50, 15, 30, WHITE, 2, 1.2) + sign(t, 148.5 + i * 17, 70, 12, INK) for i, t in enumerate("一二三四五"))
    b = rect(242, 8, 104, 82, "#F8E3C4", 5) + sun(262, 27, 7) + sign("周末", 306, 35, 21, INK) + "".join(rect(262 + i * 34, 48, 30, 34, WHITE, 2, 1.4) + rect(262 + i * 34, 48, 30, 8, SEAL, 2, 1.2) + sign(t, 277 + i * 34, 76, 17, INK) for i, t in enumerate("六日"))
    return (_kitchen() + a + b + person("teacher", 78, 197, 1.12, arm="point", mood="talk") + person(NI, 216, 197, 1.05) + person("suhaimi", 296, 197, .94, arm="wave", mood="happy") + at("平时", 182, 49, 50, 44) + at("周末 比较", 294, 49, 56, 44))


def folk(x, y, s=1.0, c=INDIGO):
    return tr(circ(0, -13, 6, c, 1.4) + path("M-9 6Q-9 -5 0 -5Q9 -5 9 6Z", c, 1.4), x, y, s)


def h3_10_3():
    """一个班最多八个人。你们可以先上一节课，再决定。"""
    eight = rect(136, 8, 88, 82, WHITE, 5) + "".join(folk(150 + (i % 4) * 20, 42 + (i // 4) * 32) for i in range(8))
    step = rect(236, 8, 114, 82, WHITE, 5) + wc("做饭", 262, 46, 38) + arrow("M286 48H304M297 41L304 48L297 55", 4) + sign("？", 330, 60, 34, SEAL)
    return (_kitchen() + eight + step + person("teacher", 78, 197, 1.12, arm="point", mood="talk") + person(NI, 216, 197, 1.05) + person("suhaimi", 296, 197, .94, mood="happy") + at("决定 节", 293, 49, 60, 44) + at("班级", 180, 49, 48, 44))


def h3_10_4():
    """这个星期六上午十点，可以吗？ / 可以。"""
    return (_kitchen() + day(176, 42, "六", 58, 56, on=True) + clock(256, 42, 30, 10) + sun(312, 42, 11) + person("teacher", 78, 197, 1.12, mood="happy", arm="wave") + person(NI, 212, 197, 1.12, arm="wave") + person("suhaimi", 294, 197, 1.12, arm="cheer", mood="happy"))


def chef(x, y=197, s=1.12, **k):
    """the cooking teacher: apron and a tall hat"""
    hat = path("M-11 -96L-13 -108Q-20 -116 -10 -121Q-4 -127 0 -122Q6 -127 11 -121Q20 -116 13 -108L11 -96Z", WHITE, 1.8)
    return person("waiter", x, y, s, **k) + tr(hat, x, y, s)


def h3_10_5():
    """你们平时自己做饭吗？ / 我会做一点简单的菜。"""
    return (_kitchen() + chef(78, arm="wave", mood="talk") + person(NI, 208, 197, 1.12) + person("suhaimi", 294, 197, 1.12, mood="smile") + say(234, 40, 100, 56, 216, 92, wc("鸡蛋", 210, 40, 34) + wc("面条", 258, 40, 38)) + at("简单", 234, 40, 52, 34))


def h3_10_6():
    """今天我们学做饺子，一节课两个小时。"""
    dough = ell(180, 150, 24, 6, WHITE, 1.8) + rect(150, 143, 60, 7, WOOD_D, 3, 1.8)
    return (_kitchen() + clock(210, 38, 24, 10) + arrow("M242 38H270M260 29L270 38L260 47", 5) + clock(304, 38, 24, 12) + chef(74, 208, arm="point", mood="talk", bust=True) + person(NI, 210, 208, 1.12, arm="hold", bust=True) + person("suhaimi", 298, 208, 1.12, arm="hold", mood="happy", bust=True)
            + table(10, 350, 154) + wd("饺子", 142, 154, 56) + wd("饺子", 254, 154, 42) + at("练习 提高 水平", 142, 140, 34, 22))


def h3_10_7():
    """做完菜，大家可以一起吃，也可以带回家。 / 我们做完就在这儿吃吧！"""
    box = path("M268 116H316L310 148H274Z", WHITE, 1.8) + rect(264, 110, 56, 8, SEAL, 2) + path("M278 110Q292 92 306 110", "none", 2.4)
    return (_kitchen() + chef(76, 208, arm="wave", mood="happy", bust=True) + person(NI, 150, 208, 1.12, arm="eat", bust=True) + person("suhaimi", 232, 208, 1.12, arm="eat", mood="laugh", bust=True) + table(10, 350, 154) + wd("饺子", 190, 155, 44) + tr(box, 0, 5) + wc("家", 292, 60, 46)
            + arrow("M330 128Q348 100 326 76M340 80L325 75L322 90", 5) + at("带", 292, 134, 34, 28))


def h3_10_8():
    """做饭穿的衣服我们这里都有，不用自己带。 / 那太方便了，谢谢老师！"""
    rail = line("M146 22H346", 4, WOOD_D) + "".join(line(f"M{x} 22v10", 1.6) + apron(x, 66, 1.0, c) for x, c in ((172, WHITE), (224, "#F6E3B8"), (276, WHITE), (326, "#F6E3B8")))
    return (_kitchen() + rail + chef(84, arm="point", mood="happy") + person(NI, 200, 197, 1.05, arm="cheer") + person("suhaimi", 286, 197, 1.05, arm="wave", mood="happy") + at("方便 衣服", 248, 60, 100, 40))


def h3_10_p1():
    """先洗手，再做菜。"""
    tap = line("M60 22V34H88V44", 5, GREY) + drops(82, 46, 98, 70, 10) + wc("手", 88, 80, 40)
    return _then(tap, wc("做饭", 279, 58, 82), person("wangdan", 180, 198, .92, arm="wave", mood="happy"))


def h3_10_p2():
    """先练习，再考试。"""
    quiz = rect(250, 18, 58, 80, WHITE, 2, 1.8) + "".join(line(f"M258 {30 + i * 11}h26", 2, GREY) + line(f"M290 {29 + i * 11}l3 4l6 -8", 2, JADE) for i in range(4)) + sign("100", 279, 91, 20, SEAL)
    return _then(wc("写", 81, 58, 88), quiz, person("teeng", 180, 198, 1.12, arm="cheer", mood="happy") + rect(244, 120, 84, 28, INDIGO, 3) + sign("三年级", 286, 141, 21)
                 + at("练习", 81, 58, 60, 44) + at("成绩 得分", 279, 82, 28, 18) + at("年级", 286, 134, 46, 20))


def h3_10_p3():
    """孩子先上车，大人再上车。"""
    bus = rect(120, 20, 250, 136, JADE, 10, 2.4) + "".join(rect(210 + i * 54, 38, 44, 40, SKYW, 4, 1.8) for i in range(3)) + rect(142, 36, 52, 120, "#F3E3C9", 3) + line("M168 36V60", 2) + circ(250, 158, 18, INK) + circ(250, 158, 7, GREY_L, 1.4) + circ(330, 158, 18, INK) + circ(330, 158, 7, GREY_L, 1.4)
    return (outside(ground="#CFC8C0", fy=160) + bus + person("boy", 166, 156, 1.15, arm="wave", mood="happy") + person("dad", 74, 197, 1.12, arm="point", mood="smile") + arrow("M112 150L138 128M124 126L139 127L136 142", 5) + at("大人", 74, 128, 40, 70))


# ---------------------------------------------------------------- 11 Mangkuk kotor di meja
SM = "shiyou-m"


def _flat(win="day"):
    return room("#F6EBDD", "#E0CBA8") + (window(20, 14, 62, 58, win) if win else "")


def dirty(x, y, s=1.0):
    """spots and a fly's track: not washed"""
    return tr(dot(-10, 0, 2.4, "#8C5A33") + dot(4, 3, 3, "#8C5A33") + dot(12, -2, 2, "#8C5A33") + line("M-14 -22q4 -5 0 -10M0 -24q4 -5 0 -10M14 -22q4 -5 0 -10", 2, "#8A9A5B"), x, y, s)


def h3_11_1():
    """桌子上的碗是你昨天用的吧？ / 对不起，昨天太累了，我现在就洗。"""
    return (_flat("night") + person(SM, 76, 197, 1.12, arm="point", mood="talk") + table(122, 282, 150) + wd("盘子", 152, 151, 46) + dirty(152, 146, .8) + wd("碗", 200, 150, 40) + dirty(200, 136, .9) + tr(wd("筷子", 0, 0, 34), 240, 149) + tr(wd("勺子", 0, 0, 26), 264, 149)
            + person(NI, 318, 197, 1.12, arm="wave", flip=True) + at("碗 脏", 200, 130, 28, 28) + at("盘子", 152, 142, 28, 16) + at("筷子", 240, 134, 18, 20) + at("勺子", 264, 136, 16, 18))


def h3_11_2():
    """我没生气。谁做饭谁洗碗，对吧？ / 以后我吃完饭马上洗。"""
    sink = rect(216, 148, 140, 58, WHITE, 2) + rect(210, 142, 150, 9, GREY_L, 2) + line("M268 142V112Q268 100 282 100V110", 4.6, GREY) + drops(276, 114, 290, 128, 9) + wd("碗", 284, 146, 36) + wd("碗", 330, 142, 30) + wd("碗", 330, 132, 30)
    return (_flat() + person(SM, 82, 197, 1.12, mood="happy", arm="wave") + person(NI, 196, 197, 1.12, arm="point") + sink + say(148, 42, 118, 52, 100, 90, wc("做饭", 118, 42, 38) + arrow("M140 42H156M149 35L156 42L149 49", 3.6) + wc("碗", 182, 44, 32))
            + at("马上", 284, 126, 40, 34) + at("生气", 82, 104, 26, 24))


def h3_11_3():
    """你能帮我一个忙吗？ / 当然可以，什么事？"""
    return (_flat() + person(SM, 110, 197, 1.12, arm="point", mood="talk") + ask(146, 46, 122, 82) + person(NI, 250, 197, 1.12, arm="wave") + say(280, 42, 60, 46, 260, 90, TICK(271, 44, 1.2)) + at("当然", 250, 110, 50, 80))


def h3_11_4():
    """这个星期六我想请几个朋友来家里玩。 / 可以啊，我也想认识你的朋友。"""
    sofa = rect(112, 118, 200, 56, JADE, 12) + rect(98, 138, 26, 50, JADE, 9) + rect(300, 138, 26, 50, JADE, 9) + line("M212 122V172", 1.8)
    return (_flat() + day(116, 40, "六", 46, 46, on=True) + sofa + person(SM, 164, 198, 1.12, legs="sit", mood="talk") + person(NI, 258, 198, 1.12, legs="sit", arm="wave") + say(208, 40, 112, 58, 174, 94, "".join(folk(x, 48, 1.4, c) for x, c in ((178, PURPLE), (208, ORANGE), (238, JADE)))) + at("沙发", 212, 146, 118, 46))


def h3_11_5():
    """你能帮我买点东西吗？ / 当然可以，你要买什么？"""
    return (_flat() + person(SM, 96, 197, 1.12, mood="talk", arm="point") + say(148, 42, 116, 60, 108, 92, wc("水果", 122, 42, 44) + wc("饮料", 174, 42, 40)) + person(NI, 262, 197, 1.12, arm="wave") + say(292, 46, 48, 40, 272, 92, text="？", size=26, ink=SEAL))


def h3_11_6():
    """买点水果和饮料就行。 / 我下班就去超市买。"""
    cart = tr(line("M-44 -58H-32L-22 -18H30", 3.4) + path("M-32 -52H40L30 -24H-24Z", WHITE, 2) + line("M-14 -52L-10 -24M6 -52L6 -24M24 -52L20 -24M-28 -38H35", 1.4) + circ(-14, -6, 6, INK) + circ(24, -6, 6, INK), 270, 196, 1.15)
    shelf = "".join(rect(136, y, 214, 6, WOOD_D, 1) for y in (56, 104)) + "".join(wd(h, x, 56, w) for h, x, w in (("苹果", 158, 24), ("香蕉", 194, 32), ("水果", 234, 38), ("牛奶", 274, 22), ("饮料", 306, 20), ("饮料", 332, 20)))
    return (room("#EAF1EC", "#D7DDD6") + rect(16, 12, 92, 34, JADE, 3) + sign("超市", 62, 38, 25) + shelf + "".join(wd(h, x, 104, 22) for h, x in (("饮料", 160), ("饮料", 186), ("牛奶", 316), ("水", 340))) + person(NI, 196, 197, 1.12, arm="point") + wd("水果", 258, 144, 44) + wd("饮料", 290, 142, 18) + cart)


def h3_11_7():
    """这个周六是我的生日。 / 生日快乐！我也给你准备一个礼物。"""
    hat = tr(path("M94 78L108 44L122 78Q108 84 94 78Z", SUN, 1.8) + circ(108, 43, 5, SEAL, 1.6) + line("M99 66L117 60M97 74L120 69", 2, SEAL), 0, 12)
    return (_flat() + day(182, 40, "六", 46, 46, on=True) + person(SM, 108, 197, 1.12, arm="cheer", mood="laugh") + hat + person(NI, 266, 197, 1.12, arm="point", flip=True) + wd("礼物", 214, 128, 44) + say(302, 42, 64, 52, 278, 92, cake(302, 60, 38)))


def h3_11_8():
    """买完把东西放进冰箱就行。 / 没问题，回来我就放进去。"""
    fr = rect(204, 14, 92, 182, WHITE, 5, 2.2) + rect(210, 20, 80, 170, SKYW, 3, 1.4) + line("M210 74H290M210 130H290", 2.4) + path("M296 14L330 26V186L296 196Z", GREY_L, 2) + wd("牛奶", 230, 73, 22) + wd("鸡蛋", 268, 73, 28) + wd("水果", 238, 129, 40) + wd("饮料", 274, 129, 18) + wd("鱼", 250, 176, 46)
    return (_flat() + person(SM, 62, 197, 1.12, arm="wave", mood="happy") + fr + person(NI, 150, 197, 1.12, arm="point") + wd("饮料", 194, 116, 18) + at("冰箱", 256, 104, 64, 94))


def h3_11_p1():
    """我想洗个澡。"""
    door = rect(190, 28, 92, 124, WOOD_D, 2) + rect(198, 36, 76, 116, "#DCE8F2", 1, 1.4) + line("M236 48V60M222 62H250L246 70H226Z", 3, GREY) + drops(224, 74, 252, 100, 11) + path("M206 122H268V136Q268 146 258 146H216Q206 146 206 136Z", WHITE, 1.8)
    return (_flat(None) + rect(206, 6, 60, 20, INDIGO, 3) + sign("卫生间", 236, 21.5, 17) + door + person("wangdan", 116, 197, 1.2, arm="point", mood="happy") + at("卫生间", 236, 84, 54, 78))


def h3_11_p2():
    """我们在小区见过面。"""
    gate = rect(110, 36, 16, 114, WOOD_D, 2) + rect(234, 36, 16, 114, WOOD_D, 2) + rect(98, 20, 164, 32, SEAL, 4) + sign("小区", 180, 45, 25)
    return (outside(SUNNY, "#E3DACB") + building(8, 150, 72, 108, "", "#E7D8C2", WOOD_D) + building(282, 150, 72, 122, "", "#D9E3EC", INDIGO) + gate + tree(180, 150, .9) + person("elder", 130, 197, 1.12, arm="wave", mood="happy") + person("aina", 232, 197, 1.12, arm="wave", mood="happy", flip=True)
            + at("小区", 180, 84, 90, 72))


def h3_11_p3():
    """他帮了我的忙。"""
    broom = line("M176 76L150 172", 4.4, WOOD_D) + path("M140 166L159 171L154 197L128 192Z", SUN, 1.8)
    return (_flat() + broom + person("suhaimi", 210, 197, 1.2, arm="point", mood="happy", flip=True) + "".join(dot(x, y, 2, GREY) for x, y in ((104, 190), (112, 180), (118, 192), (96, 182))) + person("liuxiaolu", 296, 197, 1.2, arm="cheer", mood="happy") + heart(256, 54, 1.0)
            + at("扫", 154, 140, 44, 60))


# ---------------------------------------------------------------- 12 Ubah jadwal tiket pesawat
def _airport(sg="机场"):
    return room("#E7EEF4", "#D3D6DA") + rect(16, 12, 96, 34, INDIGO, 3) + sign(sg, 64, 38, 25)


def _airdesk(**k):
    return person("woman", 76, 208, 1.12, bust=True, **k) + counter(6, 156, 154) + wd("飞机", 76, 190, 44)


def h3_12_1():
    """您好，请问有什么需要帮忙的？ / 我今天有事，想把今天的机票换到明天。"""
    return (_airport("出发") + _airdesk(mood="talk") + person(NI, 214, 197, 1.12) + say(250, 42, 188, 66, 222, 92, day(188, 42, "今天", 42, 42) + cross(188, 48, 11) + arrow("M216 42H236M228 34L236 42L228 50", 4) + day(266, 42, "明天", 42, 42, on=True) + wc("机票", 318, 42, 34))
            + at("出发", 64, 29, 54, 22) + at("机票", 318, 42, 22))


def h3_12_2():
    """明天上午九点和下午三点都有飞机。 / 我要明天上午九点的。"""
    b = rect(128, 8, 218, 80, INK, 5) + "".join(rect(136 + i * 106, 16, 98, 64, c, 4, 1.2) for i, c in enumerate(("#F8E3C4", "#CFE3F2"))) + sun(154, 34, 6) + clock(202, 48, 24, 9) + wc("飞机", 154, 62, 28) + sun(260, 32, 8) + clock(308, 48, 24, 3) + wc("飞机", 260, 62, 28)
    ring = f'<rect x="133" y="13" width="104" height="70" rx="6" fill="none" stroke="{SEAL}" stroke-width="4.4"/>'
    return _airport("明天") + b + ring + _airdesk(mood="talk", arm="point") + person(NI, 246, 197, 1.05, arm="wave", flip=True)


def h3_12_3():
    """一共两百块。您想坐前面还是后面？ / 我想坐前面。"""
    pl = path("M330 26Q352 50 330 74H150Q132 50 150 26Z", WHITE, 2.2) + "".join(rect(312 - c * 20, 32 + r * 21 + (3 if r else 0), 13, 13, SEAL if c == 0 and r == 0 else GREY_L, 3, 1.2) for c in range(8) for r in range(2)) + sign("前", 330, 96, 17, SEAL) + sign("后", 160, 96, 17, INK)
    return _airport() + pl + tag("二百块", 246, 92, 16) + _airdesk(mood="talk") + person(NI, 246, 197, .95, arm="point")


def h3_12_4():
    """已经为您换好了，新的时间发到您手机上了。 / 收到了，时间都对。"""
    pic = area(189, 26, 62, 82, WHITE) + day(204, 46, "明天", 26, 28) + clock(236, 46, 12, 9) + wc("飞机", 220, 82, 36)
    return (_airport() + _airdesk(mood="happy", arm="wave") + big_phone(220, 68, 70, pic) + person(NI, 306, 197, 1.12, arm="point", flip=True) + arrow("M130 74Q152 54 176 62M163 51L178 62L163 72", 5) + at("收到", 220, 68, 42, 60) + at("变化 为"))


def h3_12_5():
    """因为天气不好，这班飞机要晚两个小时起飞。 / 晚两个小时怎么办？"""
    b = rect(16, 8, 172, 64, INK, 5) + sign("起飞", 50, 30, 16, "#F2B632") + sign("3:00", 106, 30, 17, GREY_L) + line("M88 24H124", 3, SEAL) + sign("5:00", 158, 30, 17, "#F2B632") + sign("晚两个小时", 102, 60, 20, WHITE)
    w = rect(204, 6, 148, 78, WOOD_D, 3) + area(210, 12, 136, 66, "#AEB9C4") + cloud(246, 30, .6, GREY_L) + cloud(312, 28, .6, GREY_L) + drops(222, 40, 342, 66, 14) + wd("飞机", 290, 76, 56)
    return (room("#E7EEF4", "#D3D6DA") + b + w + person("clerk", 92, 197, 1.05, arm="point", mood="worry") + person(NI, 214, 197, 1.05, arm="cheer") + suitcase(252, 197, 1.2)
            + at("起飞", 290, 60, 38, 22) + at("晚点", 102, 40, 90, 36) + at("怎么办 可是", 214, 126, 38, 66) + at("地点", 280, 44, 78, 42))


def h3_12_6():
    """如果您着急，只能换坐四点的高铁。 / 那我还是等飞机吧，我先给公司打个电话。"""
    return (_airport() + person("clerk", 82, 197, 1.12, mood="talk", arm="point") + say(178, 42, 116, 60, 96, 92, wc("高铁", 154, 44, 54) + clock(208, 42, 21, 4)) + person(NI, 256, 197, 1.12, arm="phone") + held(NI, 256) + say(310, 42, 76, 56, 264, 92, wc("办公室", 310, 42, 46)) + suitcase(312, 197, 1.3)
            + at("着急", 256, 110, 40, 60) + at("只能", 178, 42, 62, 36))


def h3_12_7():
    """我们给每个客人准备了晚饭。您现在饿不饿？ / 我不太饿，但是有点渴。"""
    return (_airport("二楼") + table(12, 176, 150) + wd("米饭", 40, 150, 34) + wd("鱼", 88, 150, 48) + wd("面条", 142, 150, 34) + person("clerk", 208, 197, 1.12, arm="point", mood="happy", flip=True) + person(NI, 300, 197, 1.12) + say(284, 42, 96, 58, 296, 92, wc("水", 260, 42, 40) + sign("！", 304, 54, 32, SEAL))
            + at("饿", 88, 134, 74, 30) + at("渴", 260, 42, 24, 30) + at("客人", 300, 132, 42, 64))


def h3_12_8():
    """您的手机号码没有变吧？ / 对，没变，还是那个号码。"""
    pic = area(156, 27, 48, 70, WHITE) + "".join(circ(168 + (i % 3) * 12, 52 + (i // 3) * 12, 4, SKYW, 1) for i in range(12)) + sign("138", 180, 42, 14, INK)
    return (_airport() + big_phone(180, 64, 56, pic) + person("clerk", 92, 197, 1.12, arm="phone", mood="talk") + held("clerk", 92, 1.12 * .97) + person(NI, 268, 197, 1.12, arm="point", flip=True) + suitcase(320, 197, 1.3) + ringing(212, 50) + at("号码 变", 180, 60, 36, 50))


def h3_12_p1():
    """妈妈为我们做饭。"""
    return (room("#F3E0CC", "#E3C9A3") + window(20, 14, 58, 56) + person("mom", 104, 197, 1.2, arm="point", mood="happy") + apron(104, 146, .86) + person("boy", 310, 212, 1.6, arm="wave", mood="laugh", bust=True) + table(156, 346, 154) + wd("鱼", 200, 154, 54) + wd("米饭", 252, 154, 34)
            + heart(200, 60, 1.2))


def h3_12_p2():
    """他为朋友买了礼物。"""
    return (_flat() + person("suhaimi", 110, 197, 1.2, arm="point", mood="happy") + wd("礼物", 174, 128, 52) + person("aina", 252, 197, 1.2, arm="cheer", mood="happy"))


def h3_12_p3():
    """她为外地的朋友准备了房间。"""
    bedr = rect(226, 120, 12, 66, WOOD_D, 3) + rect(232, 148, 140, 28, WHITE, 4) + ell(258, 142, 20, 9, WHITE) + rect(288, 142, 90, 32, JADE, 4)
    return (room("#F1EBDF", "#DDD0BA") + window(284, 16, 58, 58) + bedr + person("wangdan", 66, 197, 1.12, arm="wave", mood="happy") + suitcase(26, 197, 1.3) + person("liuxiaolu", 158, 197, 1.12, arm="point", mood="happy") + at("外地", 48, 136, 48, 64))
