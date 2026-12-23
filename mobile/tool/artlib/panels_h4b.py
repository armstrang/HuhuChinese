"""HSK 4, chapters 6 to 10 (see panels_h4a.py)"""

from .sets import *  # noqa: F401,F403


# ---------------------------------------------------------------- 6 Penerbangan tertunda
def flights(x, y, rows, w=176):
    """the airport's board: (text, colour) cells"""
    s = rect(x, y, w, 12 + 22 * len(rows), INK, 5)
    for i, r in enumerate(rows):
        for t, dx, z, c in r:
            s += sign(t, x + dx, y + 22 + i * 22, z, c)
    return s


YEL = "#F2B632"


def _gate(sign_="登机口"):
    return room("#E7EEF4", "#D3D6DA") + rect(14, 10, 104, 32, INDIGO, 3) + sign(sign_, 66, 34, 23)


def _airlady(k="woman", **kw):
    return desk(k, 70, (4, 140), **kw)


def h4_06_1():
    """由于天气的原因，航班要晚两个小时起飞。 / 我和同事明天上午还要开会。"""
    b = flights(12, 8, [[("航班", 30, 15, YEL), ("3:00", 92, 16, GREY_L), ("5:00", 146, 16, YEL)], [("晚两个小时", 88, 18, WHITE)]]) + line("M84 25H126", 2.6, SEAL)
    w = rect(200, 8, 150, 70, WOOD_D, 3) + area(206, 14, 138, 58, "#AEB9C4") + cloud(246, 30, .6, GREY_L) + cloud(310, 28, .6, GREY_L) + drops(216, 40, 340, 62, 14) + wd("飞机", 280, 70, 52)
    return (room("#E7EEF4", "#D3D6DA") + b + w + _airlady(mood="worry") + person(NI, 210, 197, 1.05, arm="wave") + person("liuxiaolu", 288, 197, 1.05, mood="worry") + suitcase(326, 197, 1.2) + suitcase(248, 197, 1.2)
            + at("航班 推迟", 100, 34, 92, 32) + at("原因 由于", 275, 40, 76, 40))


def h4_06_2():
    """一个小时以后有一班还有两个空位。 / 我们的行李也会一起换过去吗？"""
    seats = panel(130, 8, 96, 76, "".join(rect(142 + (i % 4) * 20, 20 + (i // 4) * 19, 14, 14, SEAL if i in (5, 6) else GREY_L, 3, 1.2) for i in range(12)))
    return _gate("航班") + _airlady(mood="talk", arm="point") + seats + person(NI, 216, 197, 1.0) + person("liuxiaolu", 312, 197, 1.05, mood="happy") + say(268, 42, 76, 52, 226, 96, suitcase(254, 60, .9) + sign("？", 286, 51, 26, SEAL)) + suitcase(256, 197, 1.3)


def h4_06_3():
    """我们已经通知工作人员帮您换行李了。新的登机口在B12。 / 非常感谢您的及时安排！"""
    g = rect(228, 8, 118, 144, "#CFD8E0", 3, 2) + rect(238, 14, 98, 38, YEL, 3) + sign("B12", 287, 42, 26, INK) + rect(254, 62, 66, 90, SKYW, 1, 1.8) + wc("飞机", 287, 96, 46)
    sec = line("M176 152V74H212V152", 6, GREY) + circ(194, 84, 5, JADE, 1.4)
    return _gate() + g + sec + _airlady(mood="happy", arm="wave") + person(NI, 172, 197, 1.0, arm="wave") + person("liuxiaolu", 240, 197, 1.0, arm="point", mood="happy") + at("登机", 287, 32, 56, 26) + at("安检", 194, 112, 30, 48) + at("人员", 70, 126, 38, 44) + at("感谢 及时")


def h4_06_4():
    """我们为您准备了一份免费的饭，您可以在机场的餐厅吃。 / 我正好有点饿。"""
    return (_gate("餐厅") + tag("免费", 176, 30, 20) + person("woman", 70, 197, 1.12, arm="point", mood="happy") + person(NI, 176, 208, 1.12, bust=True) + person("liuxiaolu", 282, 208, 1.12, arm="eat", mood="happy", bust=True) + table(120, 336, 154) + wd("米饭", 214, 154, 34) + wd("面条", 322, 154, 32) + clock(306, 34, 22, 6) + at("正好") + at("为", own=True))


def h4_06_5():
    """您的行李没有出来吗？ / 我等了半个小时，我的箱子还是没有出来。"""
    belt = rect(150, 128, 214, 26, GREY, 10) + line("".join(f"M{x} 130V152" for x in range(170, 360, 20)), 1.4, GREY_L) + rect(300, 60, 60, 68, INK, 2)
    return (_gate("行李") + _airlady("clerk", mood="talk") + belt + clock(180, 42, 22, 5, 30) + person(NI, 236, 197, 1.05, arm="cheer") + say(276, 42, 74, 54, 246, 94, suitcase(262, 60, .9) + sign("？", 294, 51, 26, SEAL)))


def h4_06_6():
    """您的箱子是什么颜色的？ / 是一个黑色的大箱子，上面写着我的名字。"""
    blk = suitcase(0, 0, 1.9).replace(SEAL, "#3A3432") + rect(-14, -40, 28, 14, WHITE, 2, 1.4) + line("M-9 -35H9M-9 -31H4", 1.6, SEAL)
    return _gate("行李") + _airlady("clerk", mood="talk") + person(NI, 196, 197, 1.12) + say(280, 48, 108, 80, 222, 108, tr(blk, 280, 82, .82)) + at("特点", 280, 55, 30, 30)


def h4_06_7():
    """您的箱子被留在了上一个机场，今天晚上的航班会把它送过来。 / 送到我家就行。"""
    path_ = panel(126, 8, 220, 68, suitcase(150, 66, 1.0).replace(SEAL, "#3A3432") + arrow("M172 44H188M181 36L189 44L181 52", 4) + wc("飞机", 214, 42, 42) + moon(238, 24, 7) + arrow("M244 44H262M253 36L262 44L253 52", 4) + wc("家", 306, 42, 44))
    return _gate("行李") + path_ + _airlady("clerk", mood="talk", arm="point") + person(NI, 246, 197, 1.05, arm="point") + at("上门", 306, 42, 32, 32)


def h4_06_8():
    """箱子里有没有容易坏的东西？ / 有一台笔记本电脑，麻烦你们小心一点。"""
    opened = path("M196 70H300V112H196Z", "#3A3432", 2) + path("M196 70L210 34H314L300 70Z", "#5A5450", 2) + laptop(248, 106, 62) + rect(240, 112, 16, 0.1, INK)
    return _gate("行李") + _airlady("clerk", mood="talk") + tr(panel(182, 12, 146, 108, opened), 44, 0, .84) + person(NI, 246, 197, .92, arm="wave") + at("箱子", 252, 62, 56, 38)


def h4_06_p1():
    """蛋糕被吃完了。"""
    crumbs = "".join(dot(x, y, 2.2, PINK) for x, y in ((150, 148), (162, 151), (206, 150), (194, 146), (214, 147)))
    return room("#F6EBDD", "#E0CBA8") + window(20, 14, 62, 58) + table(110, 250, 152) + ell(180, 149, 42, 6, WHITE, 1.8) + crumbs + huhu(292, 194, 1.6) + dot(284, 140, 2.4, PINK) + person("aina", 62, 197, 1.2, arm="cheer", mood="worry") + say(120, 60, 46, 40, 84, 84, sign("！", 120, 71, 28, SEAL))


def h4_06_p2():
    """经理的伞被拿走了。"""
    stand = path("M150 146H190L184 196H156Z", GREY, 2) + ell(170, 146, 20, 5, INK, 1.6)
    away = unseen(lambda: person("man", 312, 156, .62)) + wd("伞", 326, 112, 44)
    return room("#E9E3D6", "#CFC4B2") + rect(268, 30, 84, 126, WOOD_D, 2) + area(276, 38, 68, 116, "#C6CFD7") + drops(282, 44, 342, 96, 18) + away + stand + boss(92, 197, 1.2, arm="point", mood="worry") + ask(120, 46, 104, 82)


def h4_06_p3():
    """比赛被取消了。"""
    pitch = area(-4, 120, 368, 90, "#9FC08F") + line("M0 120H360", 1.6) + line("M180 122V200M180 160m-30 0a30 12 0 1 0 60 0a30 12 0 1 0 -60 0", 2.4, WHITE)
    b = rect(110, 12, 140, 50, WHITE, 4, 2) + sign("比赛", 180, 46, 30, INK) + cross(180, 37, 22)
    return area(-4, -4, 368, 126, "#AEB9C4") + cloud(50, 34, 1.0, GREY_L) + cloud(306, 34, 1.0, GREY_L) + pitch + drops(12, 66, 350, 196, 26) + b + person("suhaimi", 120, 197, 1.12, mood="cry") + tr(BALL, 168, 184) + person("liuxiaolu", 254, 197, 1.1, mood="worry") + at("取消", 180, 37, 76, 32)


# ---------------------------------------------------------------- 7 Komplain pesanan makanan
def bagged(cx, base, s=1.0):
    """a delivery bag"""
    return tr(path("M-24 -48H24L28 0H-28Z", "#E9CF9B", 2) + path("M-12 -48Q-12 -62 0 -62Q12 -62 12 -48", "none", 2.6), cx, base, s)


def h4_07_1():
    """您的外卖出了什么问题？ / 少送了两份饮料。"""
    left = work(-4, 206)
    right = area(200, -4, 170, 154, "#FBF0DC") + area(200, 150, 170, 60, "#DDCBAA") + line("M200 150H360", 1.6)
    return (halves(left, right, 200) + table(6, 194, 154) + wd("米饭", 34, 154, 30) + wd("面条", 70, 154, 28) + bagged(166, 154, .8) + person(NI, 116, 208, 1.12, arm="phone", bust=True) + handset(126, 110) + say(104, 40, 108, 54, 116, 96, wd("饮料", 78, 58, 20) + wd("饮料", 102, 58, 20) + cross(134, 42, 10))
            + person("man", 278, 208, 1.12, mood="talk", bust=True) + headset(278) + table(214, 352, 156) + wd("电脑", 326, 157, 42) + at("份", 90, 40, 32, 28) + at("甚至"))


def h4_07_2():
    """您希望我们再送一次，还是直接把饮料的钱还给您？ / 不用再跑一趟了。"""
    left = work(-4, 188)
    right = area(180, -4, 190, 154, "#FBF0DC") + area(180, 150, 190, 60, "#DDCBAA") + line("M180 150H360", 1.6)
    return (halves(left, right) + person(NI, 78, 197, 1.12, arm="phone") + held(NI, 78) + say(84, 42, 84, 52, 80, 92, wc("钱", 74, 42, 42) + TICK(100, 44, 1.0)) + person("man", 268, 208, 1.12, mood="worry", bust=True) + headset(268) + table(200, 340, 156)
            + say(268, 44, 152, 60, 268, 98, unseen(lambda: courier(214, 71, .48)) + sign("？", 260, 54, 26, SEAL) + wc("钱", 308, 44, 44)) + at("趟", 214, 52, 24, 34) + at("抱歉"))


def h4_07_3():
    """钱已经还给您了，还送您一张下次可以少付十块的卡。"""
    c1 = rect(196, 18, 132, 58, SUN, 5) + rect(202, 24, 120, 46, WHITE, 3, 1.4) + sign("少付十块", 262, 56, 26, SEAL)
    return room("#E8EEF2", "#CFC9C0") + big_phone(110, 78, 74, wc("钱", 110, 62, 50) + TICK(102, 100, 1.1)) + c1 + person(NI, 246, 197, 1.05, arm="cheer") + person("liuxiaolu", 40, 197, .98, mood="happy") + at("费用", 110, 64, 36, 34)


def h4_07_4():
    """您愿意给这次的服务打个分吗？ / 办得很快，我很满意，给五分。"""
    return room("#E8EEF2", "#CFC9C0") + panel(66, 14, 228, 56, "".join(star(98 + i * 41, 42, 1.7) for i in range(5))) + person(NI, 180, 197, 1.12, arm="cheer") + person("liuxiaolu", 268, 197, 1.05, mood="happy", arm="wave") + bagged(48, 197, 1.0) + rect(82, 176, 40, 21, WHITE, 3, 1.8) + rect(79, 170, 46, 8, GREY_L, 3, 1.8) + rect(130, 180, 32, 17, WATER, 3, 1.8) + path("M138 180Q136 164 146 162Q144 170 154 168Q156 176 153 180Z", WHITE, 1.6) + at("盒子", 102, 183, 26, 16) + at("纸巾", 146, 178, 20, 20)


def _dumpling(**kw):
    return room("#F9EBDA", "#E3C9A3") + rect(20, 10, 108, 34, SEAL, 3) + sign("饺子店", 74, 35.5, 26) + desk("woman", 76, (6, 158), **kw)


def h4_07_5():
    """您想点什么？ / 我要两份饺子和一碗汤，送到公司。"""
    soup = lambda x, y, w: wd("碗", x, y, w) + line(f"M{x - 6} {y - w * .62:.0f}q4 -6 0 -11M{x + 5} {y - w * .62:.0f}q4 -6 0 -11", 2, GREY)
    left = area(-4, -4, 206, 154, "#F9EBDA") + area(-4, 150, 206, 60, "#E3C9A3") + line("M0 150H200", 1.6) + rect(12, 10, 108, 34, SEAL, 3) + sign("饺子店", 66, 35.5, 26)
    return halves(left, work(200, 170), 200) + person("woman", 76, 208, 1.12, arm="phone", mood="talk", bust=True) + handset(86, 110) + counter(4, 190, 154) + person(NI, 250, 197, 1.12, arm="phone") + held(NI, 250) + say(280, 42, 148, 60, 256, 92, wc("饺子", 232, 46, 38) + wc("饺子", 272, 46, 38) + soup(322, 64, 38)) + at("汤", 322, 48, 28, 28) + at("中餐", 252, 46, 46, 26)


def h4_07_6():
    """我们的饺子有一点辣，您能吃辣吗？ / 麻烦不要放辣的。"""
    pep = lambda x, y, s: tr(path("M0 -14Q12 -12 12 2Q10 14 -6 18Q4 6 -2 -8Z", "#D9402E", 1.6) + line("M0 -14Q0 -20 5 -22", 2.6, JADE), x, y, s)
    left = area(-4, -4, 206, 154, "#F9EBDA") + area(-4, 150, 206, 60, "#E3C9A3") + line("M0 150H200", 1.6)
    return halves(left, work(200, 170), 200) + person("woman", 76, 208, 1.12, arm="phone", mood="talk", bust=True) + handset(86, 110) + counter(4, 190, 154) + wd("饺子", 154, 154, 52) + say(100, 42, 116, 58, 82, 96, wc("饺子", 76, 46, 40) + pep(118, 44, 1.2) + sign("？", 142, 54, 26, SEAL)) + person(NI, 270, 197, 1.12, arm="phone") + held(NI, 270) + say(282, 42, 66, 56, 274, 92, pep(282, 44, 1.2) + cross(284, 44, 14)) + at("辣", 118, 44, 22, 30)


def h4_07_7():
    """送过去可能要半个多小时。 / 能不能快一点？我们一点要开会。"""
    left = area(-4, -4, 206, 154, "#F9EBDA") + area(-4, 150, 206, 60, "#E3C9A3") + line("M0 150H200", 1.6)
    return halves(left, work(200, 170), 200) + person("woman", 76, 208, 1.12, arm="phone", mood="worry", bust=True) + handset(86, 110) + counter(4, 190, 154) + say(102, 42, 136, 58, 82, 96, clock(58, 42, 20, 12) + arrow("M84 42H102M94 34L102 42L94 50", 4) + clock(130, 42, 20, 12, 40)) + person(NI, 268, 197, 1.12, arm="phone") + held(NI, 268) + say(282, 42, 118, 60, 272, 92, clock(248, 42, 20, 1) + meeting(306, 48, .8)) + at("迟", 130, 42, 26)


def h4_07_8():
    """我让厨房先做您的。请问送到哪儿？ / 送到公司楼下。"""
    kit = area(-4, -4, 206, 154, "#FBEEDC") + area(-4, 150, 206, 60, "#E0CBA8") + line("M0 150H200", 1.6) + line("M20 24H128", 2.4) + "".join(line(f"M{x} 24v8", 1.6) + circ(x, 44, 12, c, 1.8) for x, c in ((36, GREY), (72, GREY_L), (108, GREY)))
    st = area(200, -4, 170, 154, SKY) + area(200, 150, 170, 60, WALK) + line("M200 150H360", 1.6) + building(212, 150, 96, 124, "公司", "#E3ECF5", INDIGO)
    return halves(kit, st, 200) + chef(74, 208, arm="point", mood="happy", bust=True) + table(6, 194, 154) + wd("饺子", 134, 154, 54) + "".join(line(f"M{x} 112q5 -7 0 -14", 2.4, GREY) for x in (124, 136, 148)) + person(NI, 304, 197, 1.05, arm="wave") + clock(332, 40, 20, 12, 30) + at("厨房", 98, 98, 92, 78)


def h4_07_p1():
    """他很忙，甚至没吃饭。"""
    return office() + person("wangdan", 150, 212, 1.25, mood="worry", bust=True) + table(50, 300, 156) + "".join(paper(86 + i * 4, 136 - i * 8, 44, 34, "", 3) for i in range(4)) + screen(226, 156, 66) + wd("米饭", 280, 156, 32) + cross(280, 138, 11) + clock(176, 40, 24, 2)


def h4_07_p2():
    """汤太咸了，甚至猫也不喝。"""
    salt = tr(rect(-12, -22, 24, 30, WHITE, 4, 1.8) + rect(-10, -30, 20, 9, GREY, 3, 1.6) + "".join(dot(x, -26, 1.2) for x in (-4, 0, 4)) + "".join(dot(x, y, 1.6, GREY) for x, y in ((-14, 16), (-8, 22), (0, 17), (8, 23), (14, 16))), 176, 60, 1.2)
    return room("#F3E0CC", "#E3C9A3") + salt + wd("碗", 176, 194, 82) + wd("猫", 276, 194, 84) + line("M322 96l10 -8M326 108h12M322 84l4 -12", 2.6, SEAL) + person("suhaimi", 78, 197, 1.2, arm="point", mood="worry") + at("咸", 176, 58, 34, 42)


def h4_07_p3():
    """他喜欢中餐，甚至会做。"""
    return room("#FBEEDC", "#E0CBA8") + lantern(300) + person("suhaimi", 150, 212, 1.3, arm="point", mood="laugh", bust=True) + apron(150, 146, 1.1) + table(50, 330, 154) + wd("饺子", 86, 154, 52) + wd("面条", 226, 154, 44) + wd("鱼", 288, 154, 56) + star(220, 54, 1.4) + at("中餐", 254, 138, 72, 26)


# ---------------------------------------------------------------- 8 Kebiasaan sehat
def _pantry():
    return room("#EEF1EA", "#D5CDBD") + rect(296, 30, 54, 120, WHITE, 4) + line("M296 78H350", 2) + line("M304 52V68M304 88V110", 3) + rect(16, 60, 104, 6, WOOD_D, 1) + wd("杯子", 34, 60, 22) + wd("杯子", 62, 60, 22) + wd("茶", 98, 60, 32)


def h4_08_1():
    """平时是怎么让身体这么健康的？ / 我最近坚持早睡早起，每周运动三次。"""
    return _pantry() + person("liuxiaolu", 84, 197, 1.12, arm="point", mood="talk") + person(NI, 196, 197, 1.12, arm="cheer") + say(214, 42, 150, 62, 198, 92, night_bed(168, 48, 48) + clock(212, 42, 18, 6) + wc("跑步", 258, 42, 44)) + at("生命")


def h4_08_2():
    """在吃的方面，你有没有什么特别的改变？ / 我常常自己做饭，少喝甜的饮料，多吃水果。"""
    return _pantry() + panel(136, 8, 150, 80, wc("做饭", 160, 40, 38) + TICK(156, 72, .7) + wc("饮料", 210, 40, 36) + cross(212, 72, 8) + wc("水果", 258, 40, 42) + TICK(252, 72, .7)) + person("liuxiaolu", 80, 197, 1.05, mood="happy") + person(NI, 214, 197, 1.0, arm="wave") + at("改变 方面", 211, 48, 74, 42)


def h4_08_3():
    """我总是很晚睡，一直玩手机。 / 睡前半小时把手机放远一点，看几页书。"""
    b, over = bed(-6, 184, 190, PURPLE)
    b2, o2 = bed(196, 184, 200, INDIGO)
    n = lambda x, w, c, d: area(x, -4, w, 164, c) + area(x, 156, w, 60, d) + line(f"M{x} 156h{w}", 1.6)
    falling = tr(wc("手机", 0, 0, 34), 118, 94, 1, rot=24) + line("M106 60v14M118 56v14M130 62v12", 2.4, WHITE)
    return halves(n(-4, 188, "#3E3A5E", "#5A5273"), n(180, 190, "#33436C", "#52618A")) + clock(36, 38, 22, 1) + b + lying("liuxiaolu", -6, 184, "worry") + over + falling + clock(214, 38, 22, 10) + b2 + lying(NI, 196, 184) + o2 + wd("书", 324, 128, 44) + wc("手机", 338, 40, 32) + at("掉", 118, 84, 28, 42, own=True)


def h4_08_4():
    """我们周五下班一起去公园跑步吧，互相提醒。 / 好啊。"""
    return _pantry() + person("liuxiaolu", 104, 197, 1.12, arm="point", mood="happy") + person("wangdan", 176, 197, 1.05, mood="happy") + person(NI, 254, 197, 1.12, arm="wave", flip=True) + say(186, 42, 146, 60, 116, 90, day(142, 42, "五", 36, 38, on=True) + wc("公园", 212, 42, 58)) + at("互相", 178, 136, 116, 62) + at("啊", own=True)


def h4_08_5():
    """我们小区有一些人每天早上一起跑步，你要不要加入？ / 我想加入。"""
    return (park() + clock(176, 38, 24, 6, 30) + runner("elder", 120, 197, 1.05) + person(NI, 248, 197, 1.12, arm="wave", flip=True) + "".join(tr(folk(0, 0, 1.0, c), x, 156) for x, c in ((196, SEAL), (214, INDIGO), (322, JADE))) + at("加入", 248, 130, 44, 66))


def h4_08_6():
    """刚来的人一般先跑三公里。 / 我以前骑自行车上班。"""
    post = line("M176 196V104", 6, WOOD_D) + rect(140, 74, 74, 38, JADE, 4) + sign("3公里", 177, 100, 21)
    return park() + post + person("elder", 92, 197, 1.12, arm="point", mood="talk") + person(NI, 262, 197, 1.12) + say(292, 40, 78, 54, 270, 92, wc("自行车", 292, 40, 48)) + at("公里", 177, 93, 44, 26)


def h4_08_7():
    """跑步的时候出很多汗，记得多喝水，不要马上吃冰的。 / 再慢慢喝点热水。"""
    sweat = lambda x, y, s=1: tr(path("M0 -8Q-6 2 0 5Q6 2 0 -8Z", WATER, 1.6), x, y, s)
    return park() + person("elder", 86, 197, 1.12, arm="point", mood="talk") + say(150, 44, 94, 58, 100, 92, wc("水", 124, 44, 38) + TICK(134, 58, .5) + wc("冰激凌", 170, 44, 38) + cross(172, 50, 9)) + person(NI, 250, 197, 1.2, arm="hold", hold=wc("茶", 0, 0, 26)) + sweat(224, 88, 1.3) + sweat(276, 84, 1.4) + sweat(218, 108) + sweat(282, 108) + at("汗", 250, 94, 46, 34)


def h4_08_8():
    """那明天早上六点半，我们在小区大门口见。 / 一定准时到。"""
    gate = rect(110, 48, 14, 102, WOOD_D, 2) + rect(236, 48, 14, 102, WOOD_D, 2) + rect(98, 30, 164, 32, SEAL, 4) + sign("小区", 180, 55, 25)
    return outside("#F6E1C8", "#E3DACB") + sun(38, 40, 11) + building(4, 150, 70, 78, "", "#E7D8C2", WOOD_D) + building(286, 150, 70, 92, "", "#D9E3EC", INDIGO) + gate + clock(180, 98, 24, 6, 30) + person("elder", 124, 197, 1.05, arm="wave", mood="happy") + person(NI, 238, 197, 1.05, arm="wave", flip=True)


def barbell(cx, cy, w=110):
    return line(f"M{cx - w / 2} {cy}H{cx + w / 2}", 5, GREY) + "".join(rect(cx + d * w / 2 - 5, cy - h / 2, 10, h, INK, 3, 1) for d, h in ((-1, 44), (1, 44), (-.8, 32), (.8, 32)))


def h4_08_p1():
    """在健身方面，他是老师。"""
    scale = rect(292, 176, 54, 20, GREY_L, 4) + circ(319, 170, 0.1, WHITE) + rect(304, 180, 30, 10, WHITE, 2, 1.2) + sign("60", 319, 188.5, 9, INK)
    return room("#E8EEF0", "#CFC6B8") + rect(16, 10, 112, 34, INDIGO, 3) + sign("健身房", 72, 35.5, 26) + barbell(192, 82, 130) + person("suhaimi", 192, 197, 1.25, arm="cheer", mood="happy") + person("wangdan", 76, 197, 1.1, arm="wave", mood="happy") + scale + at("健身", 192, 110, 80, 80) + at("健身房", 72, 27, 60, 22) + at("体重", 319, 182, 34, 18)


def h4_08_p2():
    """在卫生方面，这家饭店很好。"""
    sp = lambda x, y, s: tr(path("M0 -9L2.4 -2.4L9 0L2.4 2.4L0 9L-2.4 2.4L-9 0L-2.4 -2.4Z", SUN, 1.2), x, y, s)
    return room("#F4F7F2", "#E3E1D6") + rect(20, 10, 90, 34, SEAL, 3) + sign("饭店", 65, 36.5, 26) + panel(270, 12, 74, 74, sign("卫生", 307, 42, 24, INK) + star(290, 66, .9) + star(308, 66, .9) + star(326, 66, .9)) + chef(148, 208, s=1.2, arm="wave", mood="happy", bust=True) + table(60, 262, 154) + wd("盘子", 96, 154, 44) + wd("碗", 214, 154, 40) + sp(96, 116, 1) + sp(230, 106, 1.2) + sp(196, 40, 1) + person("aina", 306, 197, 1.1, arm="cheer", mood="happy", flip=True) + at("卫生", 307, 49, 44, 42)


def h4_08_p3():
    """在学习方面，她很努力。"""
    return room("#EDE6F0", "#D2C4B0") + window(20, 14, 62, 60, "night") + clock(300, 42, 24, 11) + person("aina", 176, 212, 1.3, mood="smile", bust=True) + table(60, 300, 156) + wd("书", 226, 157, 48) + wd("词典", 92, 156, 30) + wd("词典", 118, 156, 30) + wd("灯", 278, 156, 36)


# ---------------------------------------------------------------- 9 Izin sakit
def h4_09_1():
    """你回来了！身体好点了吗？请坐下说。 / 昨天发烧，没有来开会。"""
    return office() + boss(84, 208, arm="point", mood="talk", bust=True) + table(10, 178, 154) + laptop(140, 154, 50) + person(NI, 230, 200, 1.12, legs="sit") + rect(198, 182, 64, 8, INDIGO, 3) + say(244, 52, 92, 66, 234, 104, day(222, 52, "昨天", 38, 44) + thermo(266, 56, .95)) + at("职业 暂时 解释")


def h4_09_2():
    """昨天的会是小刘帮你参加的。 / 小刘都写在邮件里了。"""
    return office() + boss(66, 208, mood="talk", arm="point", bust=True) + table(6, 208, 154) + screen(158, 154, 84, wc("邮件", 158, 116, 38)) + person(NI, 246, 197, 1.12, arm="wave") + person("liuxiaolu", 318, 197, 1.08, mood="happy") + say(262, 40, 98, 54, 316, 88, meeting(262, 46, .84))


def h4_09_3():
    """他们想下周再开一次会，你方便吗？ / 我会提前准备好材料。"""
    cal = panel(108, 10, 132, 82, rect(108, 10, 132, 12, SEAL, 5, 1.4) + "".join(rect(116 + (i % 7) * 17, 30 + (i // 7) * 19, 13, 14, (GREY_L, SUN)[i == 10], 2, 1) for i in range(21)))
    return office() + cal + boss(66, mood="talk", arm="point") + person(NI, 262, 197, 1.05, arm="hold", hold=paper(0, -4, 30, 38, "", 3)) + at("材料", 262, 140, 28, 32) + at("时间表", 174, 51, 72, 44)


def h4_09_4():
    """以后要注意身体，别太累了。周五以前你能跟我说一下准备的情况吗？ / 我周四下午就跟您说。"""
    return office() + boss(96, arm="wave", mood="happy") + person(NI, 246, 197, 1.12, arm="wave", flip=True) + say(206, 42, 160, 60, 244, 92, "".join(day(x, 42, t, 34, 38, on=t == "四") for x, t in zip((148, 190, 236), "三四五"))) + at("情况 日子")


def _sick(x0=180):
    b, over = bed(x0 + 14, 184, 200, INDIGO)
    return b, over


def h4_09_5():
    """喂，这么早打电话，有什么事吗？ / 我昨天晚上开始发烧，今天想请假休息一天。"""
    b, over = _sick()
    return halves(work(-4, 188), cosy(180, 190)) + clock(140, 38, 20, 7) + boss(78, arm="phone", mood="talk") + held("zhengximo", 78) + b + lying(NI, 194, 184) + over + handset(228, 112) + thermo(238, 62, 1.1) + bolt(206, 92, .9) + bolt(262, 92, .9) + window(290, 14, 50, 50, "morning") + at("打扰")


def h4_09_6():
    """既然发烧了，就先好好休息。要不要去医院看看？ / 我一会儿去医院，开好证明以后发给您。"""
    return halves(work(-4, 188), cosy(180, 190)) + boss(78, arm="phone", mood="worry") + held("zhengximo", 78) + say(78, 42, 84, 56, 80, 90, wc("医院", 78, 42, 46)) + person(NI, 262, 200, 1.12, legs="sit", arm="phone") + handset(272, 114) + rect(226, 182, 74, 8, INDIGO, 3) + say(290, 44, 104, 62, 268, 100, building(246, 74, 40, 50, "医院", door=False) + arrow("M292 44H304M298 37L305 44L298 51", 3.4) + paper(324, 44, 26, 38, "证明", 3)) + at("严重 既然")


def h4_09_7():
    """今天上午那个重要的会议怎么办？ / 小刘可以帮我参加。"""
    return halves(work(-4, 188), cosy(180, 190)) + boss(78, arm="phone", mood="worry") + held("zhengximo", 78) + say(82, 42, 110, 56, 80, 90, meeting(66, 48, .86) + sign("？", 116, 52, 28, SEAL)) + person(NI, 246, 197, 1.12, arm="phone") + held(NI, 246) + say(286, 44, 96, 70, 254, 94, unseen(lambda: person("liuxiaolu", 270, 110, .8, mood="happy", bust=True)) + wc("邮件", 308, 44, 34)) + at("部门", 60, 126, 70, 70)


def h4_09_8():
    """你明天能回来上班吗？ / 如果不再发烧，我明天就回来上班。"""
    return halves(work(-4, 188), cosy(180, 190)) + boss(78, arm="phone", mood="happy") + held("zhengximo", 78) + person(NI, 250, 197, 1.12, arm="phone") + held(NI, 250) + say(278, 42, 126, 56, 256, 92, day(242, 42, "明天", 40, 40) + arrow("M268 42H284M276 34L284 42L276 50", 4) + wc("办公室", 314, 42, 42)) + wd("药", 324, 196, 36) + wd("水", 296, 196, 20)


def h4_09_p1():
    """既然下雨，就别出去了。"""
    return room("#EDE6DC") + window(24, 14, 130, 118, "rain") + person("wangdan", 226, 197, 1.2, arm="wave", mood="smile") + rect(288, 40, 62, 112, "#7E3B2A", 2) + dot(298, 100, 3, SUN) + cross(320, 88, 16)


def h4_09_p2():
    """既然累了，就休息吧。"""
    sofa = rect(92, 104, 184, 62, JADE, 12) + rect(80, 128, 24, 54, JADE, 9) + rect(264, 128, 24, 54, JADE, 9)
    return room("#EDE6DC") + clock(56, 44, 24, 9) + window(284, 16, 56, 60, "night") + sofa + person("suhaimi", 184, 198, 1.2, legs="sit", mood="sleep") + line("M226 78h12l-12 14h12M244 58h15l-15 17h15", 3, INDIGO)


def h4_09_p3():
    """既然是假日，就出去玩吧。"""
    return outside(SUNNY, "#F1DDB0") + sun(306, 36, 13) + area(-4, 104, 368, 46, WATER) + line("M0 104H360", 1.6) + line("M30 122q7 -6 14 0t14 0M250 120q7 -6 14 0t14 0M140 134q7 -6 14 0t14 0", 2, WHITE) + day(52, 40, "假日", 60, 48, on=True) + person("dad", 128, 197, 1.05, arm="wave", mood="happy") + person("mom", 236, 197, 1.05, arm="wave", mood="happy") + person("boy", 182, 197, 1.2, arm="cheer", mood="laugh") + tr(BALL, 290, 184, .9) + at("假日 节假日", 52, 40, 40, 34) + at("家庭 度假", 182, 140, 88, 60)


# ---------------------------------------------------------------- 10 Belajar bareng untuk HSK 4
def _cafe2(win="night"):
    return room("#EFE3D3", "#DCC5A2") + rect(16, 10, 92, 34, "#7A5A2E", 3) + sign("咖啡", 62, 36.5, 25) + window(290, 14, 58, 58, win)


def h4_10_1():
    """你的汉语口语越来越好了！ / 我每天坚持听写和跟读半个小时。"""
    return _cafe2() + person("aina", 92, 208, 1.12, arm="point", mood="happy", bust=True) + person(NI, 246, 208, 1.12, bust=True) + table(30, 330, 154) + wd("咖啡", 142, 155, 28) + wd("书", 186, 155, 46) + say(226, 46, 112, 64, 246, 96, wc("耳朵", 196, 46, 34) + wc("写", 248, 46, 46)) + at("口语", 92, 128, 44, 40) + at("自习", 180, 132, 150, 44)


def h4_10_2():
    """学汉语最难的是什么？四声还是汉字？ / 多开口读整句，就自然多了。"""
    tones = panel(122, 8, 112, 58, "".join(line(d, 4.6, c) for d, c in (("M132 26H150", SEAL), ("M158 34L172 20", OCHRE), ("M180 22L188 34L198 20", JADE), ("M206 20L220 34", INDIGO))) + "".join(sign("ma", x, 56, 15, INK) for x in (141, 165, 189, 213)))
    return _cafe2("day") + tones + person("aina", 84, 208, 1.12, mood="talk", bust=True) + person(NI, 262, 208, 1.12, arm="wave", bust=True) + table(20, 340, 154) + wd("书", 160, 155, 48) + wd("花", 204, 154, 24) + tr(tree(0, 0, .5), 319, 66) + at("自然", 319, 44, 30, 32, own=True) + at("语法", 160, 138, 30, 24)


def h4_10_3():
    """接下来你打算考HSK几？ / 我的目标是今年年底通过HSK四。"""
    tgt = circ(286, 42, 32, WHITE, 2) + circ(286, 42, 22, SEAL, 1.6) + circ(286, 42, 11, WHITE, 1.4) + sign("四", 286, 48, 16, SEAL)
    return _cafe2() + person("aina", 92, 208, 1.12, mood="talk", bust=True) + person(NI, 238, 208, 1.12, arm="point", bust=True) + table(30, 330, 154) + wd("咖啡", 150, 155, 28) + panel(118, 8, 108, 62, sign("12月", 172, 48, 28, SEAL)) + rect(240, 6, 112, 72, "#EFE3D3", 0, .01) + tgt + at("目标", 286, 42, 40) + at("年底", 172, 40, 56, 32) + at("通过 继续")


def h4_10_4():
    """我们要不要每周五下班一起练习口语？ / 好主意！ / 加油！"""
    return _cafe2() + day(180, 36, "五", 48, 46, on=True) + person("aina", 116, 208, 1.12, arm="cheer", mood="laugh", bust=True) + person(NI, 244, 208, 1.12, arm="cheer", bust=True) + table(30, 330, 154) + wd("书", 180, 155, 50) + wd("咖啡", 62, 155, 26) + wd("咖啡", 300, 155, 26) + at("加油", 180, 120, 116, 46)


def _classroom(t="", **k):
    return room("#EDF0EA") + (board(16, 12, 96, 58, t, 28) if t else "")


def h4_10_5():
    """你这次的练习考试考得怎么样？ / 听力还可以，阅读部分时间不够。"""
    p = panel(134, 8, 146, 86, sign("听力", 170, 36, 19, INK) + TICK(208, 28, .9) + sign("阅读", 170, 66, 19, INK) + clock(214, 60, 13, 12) + cross(248, 60, 8) + line("M144 78H270", 1.2, GREY_L))
    return _classroom("考试") + p + person("teacher", 80, 197, 1.12, arm="point", mood="talk") + person(NI, 236, 197, 1.0) + person("aina", 318, 197, 1.05, mood="smile") + at("听力", 188, 30, 48, 18) + at("阅读 部分", 200, 60, 62, 20) + at("不够", 214, 60, 20) + at("道")


def h4_10_6():
    """你平时是怎么读文章的？ / 我一般一句一句地翻译，不认识的词就查词典。"""
    return _classroom("文章") + person("teacher", 80, 197, 1.12, mood="talk") + person(NI, 224, 208, 1.12, bust=True) + table(150, 346, 154) + paper(276, 128, 40, 50, "", 5) + wd("词典", 322, 154, 32) + say(238, 44, 122, 58, 228, 98, sign("你好", 206, 51, 20, INK) + arrow("M230 44H244M237 37L244 44L237 51", 3.4) + sign("Halo", 270, 51, 20, SEAL)) + at("文章", 276, 128, 28, 30) + at("翻译", 238, 44, 60, 32) + at("往往 研究")


def h4_10_7():
    """考试的时候先看问题，再找关键的句子，不认识的词可以先跳过。"""
    big = rect(136, 8, 130, 108, WHITE, 3, 2) + sign("？", 156, 34, 22, SEAL) + line("M172 26H252", 2.4) + "".join(line(f"M148 {50 + i * 13}H{252 - (i % 2) * 20}", 2.4, GREY_L) for i in range(5)) + rect(146, 71, 108, 11, SUN, 2, .01) + line("M148 76H250", 2.6)
    return _classroom() + big + person("teacher", 88, 197, 1.12, arm="point", mood="talk") + person(NI, 306, 197, 1.12, arm="wave", flip=True) + at("关键", 200, 77, 64, 14) + at("篇", 201, 62, 72, 62)


def h4_10_8():
    """我明天再给你一份新的练习题。 / 好的，谢谢老师，我一定按时做完。"""
    return _classroom("加油") + person("teacher", 110, 197, 1.12, arm="point", mood="happy") + paper(172, 112, 42, 54, "练习", 4) + person(NI, 232, 197, 1.12, arm="point", flip=True) + person("aina", 308, 197, 1.05, arm="wave", mood="happy") + at("就是 做法")


def h4_10_p1():
    """她通过看电影学汉语。"""
    tv = rect(172, 14, 172, 104, INK, 6) + rect(180, 22, 156, 88, SUNNY, 2, 1) + unseen(lambda: person("man", 226, 124, .84, mood="talk", bust=True) + person("woman", 294, 124, .84, bust=True)) + area(181, 100, 154, 10, INK) + sign("你好", 258, 109, 11)
    return room("#E3E1EC", "#CFC4C0") + tv + rect(200, 128, 116, 24, WOOD_D, 2) + person("aina", 92, 208, 1.25, arm="point", mood="happy", bust=True) + table(20, 164, 156) + wd("本子", 134, 156, 26)


def h4_10_p2():
    """他通过努力考了第一。"""
    pack = rect(-20, -66, 40, 40, SEAL, 8, 2) + rect(-12, -52, 24, 16, "#7E2E1B", 4, 1.6)
    return _classroom("第一") + person("wangdan", 168, 197, 1.2, arm="cheer", mood="laugh") + paper(232, 66, 54, 68, "", 3) + sign("100", 232, 94, 22, SEAL) + tr(rect(-26, -64, 22, 44, SEAL, 7, 2), 300, 197, 1.12) + person("suhaimi", 306, 197, 1.12, mood="happy") + line("M297 126V150M315 126V150", 4, SEAL) + at("背", 298, 138, 44, 54)


def h4_10_p3():
    """我们通过手机联系。"""
    return halves(cosy(-4, 188), work(180, 190)) + person("liuxiaolu", 80, 197, 1.2, arm="phone", mood="happy") + held("liuxiaolu", 80, 1.2) + person("suhaimi", 266, 197, 1.2, arm="phone", mood="laugh") + held("suhaimi", 266, 1.2) + ringing(122, 60) + tr(ringing(0, 0), 226, 60, 1, flip=True)
