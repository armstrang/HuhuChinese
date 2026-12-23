"""HSK 4, chapters 11 to 15 (see panels_h4a.py)"""

from .sets import *  # noqa: F401,F403
from .panels_h4a import _bankhall, _flat5


# ---------------------------------------------------------------- 11 Negosiasi perpanjangan sewa
def _home(win="day"):
    return room("#F6EBDD", "#DDC9A8") + (window(18, 14, 60, 56, win) if win else "") + rect(296, 112, 80, 60, JADE, 10) + rect(284, 134, 24, 50, JADE, 8)


def h4_11_1():
    """你租房子的时间下个月就要结束了，你打算再租一年吗？ / 打算再租一年。"""
    return _home() + person("gma", 102, 197, 1.2, arm="point", mood="talk") + say(136, 42, 92, 54, 112, 88, paper(112, 42, 32, 42, "", 3) + sign("？", 154, 52, 26, SEAL)) + person(NI, 226, 197, 1.12, arm="wave") + say(262, 42, 116, 56, 236, 92, wc("房子", 230, 42, 40) + sign("一年", 288, 51, 24, SEAL)) + at("租", 262, 42, 62, 34) + at("满", own=True) + at("算", own=True)


def h4_11_2():
    """今年小区的管理费贵了，我想每个月多收两百块。 / 能不能还是原来的价钱？"""
    c = panel(94, 8, 172, 84, wc("房子", 118, 64, 28) + tag("三千五", 122, 32, 13) + arrow("M156 56L200 34M184 32L201 33L195 49", 5) + wc("房子", 232, 64, 40) + tag("三千七", 234, 28, 14))
    return _home() + c + person("gma", 72, 197, 1.15, arm="point", mood="talk") + person(NI, 238, 197, 1.0) + at("低价", 120, 48, 30, 40) + at("高价", 233, 46, 34, 42) + at("增加 增长", 180, 44, 32, 22) + at("管理 原来 保护")


def h4_11_3():
    """那我们各让一步，只加一半。 / 我同意租一年。"""
    return _home() + person("gma", 96, 197, 1.2, arm="point", mood="happy") + person(NI, 250, 197, 1.12, arm="point", flip=True) + arrow("M112 178H156M146 168L156 178L146 188", 5) + arrow("M236 178H192M202 168L192 178L202 188", 5) + tag("三千六", 174, 40, 24) + TICK(222, 42, 1.3) + at("步", 174, 178, 72, 18) + at("降价", 174, 40, 44, 26) + at("各 理解 确实")


def h4_11_4():
    """这个周末我们见个面，把事情定下来。 / 周六下午我先仔细看看条件，没有问题就写名字。"""
    p = paper(182, 60, 78, 92, "条件", 4) + line("M156 98q8 -8 12 0t14 -2", 2.6, INDIGO) + tr(wd("笔", 0, 0, 30), 214, 110)
    return _home() + p + day(262, 40, "六", 46, 46, on=True) + person("gma", 96, 197, 1.2, mood="smile") + person(NI, 258, 197, 1.05, arm="point", flip=True) + at("仔细", 182, 60, 50, 52) + at("定", 170, 97, 30, 14)


def h4_11_5():
    """我先看看房子吧。 / 我已经打扫干净了。"""
    sp = lambda x, y, s: tr(path("M0 -9L2.4 -2.4L9 0L2.4 2.4L0 9L-2.4 2.4L-9 0L-2.4 -2.4Z", SUN, 1.2), x, y, s)
    broom = line("M278 76L262 172", 4, WOOD_D) + path("M254 166L270 170L266 194L244 190Z", SUN, 1.8)
    return _home() + porch(92, 74) + person("gma", 170, 197, 1.2, arm="wave", mood="happy") + person(NI, 238, 197, 1.12, arm="point") + broom + sp(212, 40, 1.2) + sp(262, 34, 1) + sp(322, 84, 1.1) + sp(200, 184, .9)


def h4_11_6():
    """门旁边这块地方怎么这么脏？ / 这块本来就有，我搬进来的时候拍过照片。"""
    spot = path("M126 96Q138 84 150 92Q166 90 164 106Q168 120 152 122Q136 126 130 114Q120 106 126 96Z", "#B79A78", 1.6)
    ph = rect(0, 0, 40, 72, INK, 6) + rect(4, 8, 32, 54, "#F6EBDD", 1, 1) + rect(7, 20, 12, 32, "#7E3B2A", 1, 1) + path("M23 30Q30 26 32 34Q32 42 25 40Q20 36 23 30Z", "#B79A78", 1)
    return _home("") + porch(22, 78) + spot + person("gma", 196, 197, 1.2, arm="point", mood="worry", flip=True) + person(NI, 316, 197, 1.12, arm="point", flip=True) + tr(ph, 248, 48, 1.0) + at("本来", 268, 84, 30, 42)


def h4_11_7():
    """房租每个月五号以前转给我，可以吗？ / 可以，谢谢您的理解。"""
    return _home() + day(174, 36, "5", 48, 46, on=True) + person("gma", 96, 197, 1.2, arm="wave", mood="happy") + person(NI, 246, 197, 1.12, arm="point", flip=True) + big_phone(196, 112, 26, wc("钱", 196, 112, 18)) + arrow("M174 100Q152 84 134 98M137 84L132 99L147 102", 4)


def h4_11_8():
    """楼下的大门换了新的，这是新的钥匙。 / 我把旧的钥匙还给您。"""
    return room("#EDE6DC", "#CFC4B2") + porch(132, 96) + person("gma", 88, 197, 1.2, arm="point", mood="happy") + wc("钥匙", 146, 96, 44) + star(146, 66, .7) + person(NI, 274, 197, 1.12, arm="point", flip=True) + tr(wc("钥匙", 0, 0, 36).replace(SUN, GREY), 224, 118, 1, flip=True)


def h4_11_p1():
    """猫把杯子打破了。"""
    sh = path("M150 190L162 172L174 188Z", WHITE, 1.8) + path("M180 192L186 176L198 180L200 192Z", WHITE, 1.8) + path("M132 192L142 182L148 192Z", WHITE, 1.8) + ell(168, 192, 46, 5, "#B98B5E", .1)
    return room("#F6EBDD", "#E0CBA8") + table(200, 340, 140) + wd("猫", 268, 140, 84) + sh + line("M210 122Q186 128 176 158M166 146L175 160L187 149", 3, SEAL) + path("M196 178H216V196H196Z", WHITE, 1.8) + path("M216 181Q225 181 225 187Q225 193 216 193", "none", 2.6) + person("aina", 72, 197, 1.2, arm="cheer", mood="worry")


def h4_11_p2():
    """窗户被他打破了。"""
    w = rect(200, 24, 120, 100, WOOD_D, 3) + rect(208, 32, 104, 84, SKYW, 1, 1.4) + path("M250 58L262 66L274 56L278 72L292 78L278 86L276 100L262 92L248 100L250 84L236 78L250 72Z", "#2F3E66", 2) + line("M250 58L240 40M278 72L306 60M276 100L288 114M248 100L230 112M236 78L212 76", 1.6)
    return outside(SUNNY, GRASS) + rect(176, 8, 190, 142, "#F6EFE6", 2) + w + tr(BALL, 166, 96, .8) + line("M130 116h18M126 126h20", 2.4, GREY) + person("suhaimi", 84, 197, 1.2, arm="point", mood="worry") + at("窗户", 260, 74, 62, 52)


def h4_11_p3():
    """她的自行车让人骑走了。"""
    away = wd("自行车", 304, 150, 62) + unseen(lambda: person("man", 304, 138, .5, arm="point", mood="smile"))
    return outside(SUNNY, "#E3DACB") + building(14, 150, 92, 96, "超市", "#F6EFE6", JADE) + away + line("M252 118h-16M256 130h-22M252 142h-14", 2.4, GREY) + person("liuxiaolu", 152, 197, 1.2, arm="point", mood="worry") + ask(178, 44, 166, 82)


# ---------------------------------------------------------------- 12 Salah kirim
def mug(cx, base, w=20, fill=WHITE):
    return tr(rect(-9, -20, 18, 20, fill, 2, 1.8) + path("M9 -16Q17 -16 17 -10Q17 -4 9 -4", "none", 2.6), cx, base, w / 20)


BLK = "#3A3432"


def _svc(x0=200):
    return area(x0, -4, 370 - x0, 154, "#FBF0DC") + area(x0, 150, 370 - x0, 60, "#DDCBAA") + line(f"M{x0} 150H360", 1.6)


def h4_12_1():
    """您刚收到的东西有什么问题？ / 我订的是二十个白色的杯子，但是收到的全是黑色的。"""
    return halves(work(-4, 206), _svc(), 200) + carton(150, 196, .9, open_=True) + "".join(mug(x, y, 17, BLK) for x, y in ((128, 160), (148, 158), (168, 160))) + person(NI, 66, 197, 1.12, arm="phone") + held(NI, 66) + say(100, 42, 128, 56, 72, 92, mug(56, 56, 22) + TICK(80, 44, .7) + mug(116, 56, 22, BLK) + cross(148, 44, 9)) + operator(282) \
        + at("错误", 122, 44, 34, 28) + at("全", 148, 148, 38, 24)


def h4_12_2():
    """请问您能把杯子的照片发给我看一下吗？ / 寄东西的钱谁出？"""
    pic = area(74, 34, 52, 62, "#F1EBDF") + mug(88, 82, 16, BLK) + mug(110, 82, 16, BLK) + mug(99, 60, 16, BLK)
    return halves(work(-4, 206), _svc(), 200) + big_phone(100, 66, 62, pic) + arrow("M142 60Q172 40 214 58M199 46L216 59L200 70", 6) + person(NI, 44, 197, 1.05, arm="point") + operator(290) + person("liuxiaolu", 156, 197, .98, mood="smile") + at("发送", 178, 52, 46, 24) + at("寄")


def h4_12_3():
    """寄东西的钱都由我们出。 / 帮我重新发白色的杯子。"""
    return halves(work(-4, 206), _svc(), 200) + person(NI, 66, 197, 1.12, arm="phone") + held(NI, 66) + say(110, 44, 140, 64, 74, 94, mug(60, 58, 24) + arrow("M94 46H110M102 38L110 46L102 54", 4) + day(142, 44, "五", 40, 42, on=True)) + operator(282) + tr(wc("钱", 0, 0, 34), 234, 44) + at("重新", 68, 48, 26) + at("由 麻烦")


def h4_12_4():
    """明天就能到。另外送您一张下次可以少付二十块的卡，作为我们的道歉。"""
    c = rect(228, 14, 122, 52, SUN, 5) + rect(233, 19, 112, 42, WHITE, 3, 1.4) + sign("少付二十块", 289, 46, 20, SEAL)
    return halves(work(-4, 206), _svc(), 200) + courier(138, arm="point", mood="happy", flip=True) + carton(82, 128, .8) + mug(82, 80, 20) + person(NI, 40, 197, 1.05, arm="wave") + c + operator(282, "smile") + at("快递", 112, 130, 62, 68) + at("道歉", 289, 40, 66, 30) + at("作为 祝 顺利")


def h4_12_5():
    """对这个杯子有什么想了解的吗？ / 我们公司要买二十个，可以便宜一点吗？"""
    return halves(work(-4, 206), _svc(), 200) + person(NI, 70, 208, 1.12, bust=True) + table(6, 194, 154) + screen(142, 154, 84, mug(124, 128, 20) + sign("×20", 163, 124, 16, SEAL)) + say(70, 40, 74, 44, 72, 92, tag("便宜？", 70, 40, 16)) + person("man", 282, 208, 1.12, mood="talk", bust=True) + headset(282) + table(214, 352, 156) + mug(330, 156, 22) + at("顾客", 70, 126, 40, 40)


def h4_12_6():
    """您要白色的还是黑色的？ / 要白色的。上面能写我们公司的名字吗？"""
    return halves(work(-4, 206), _svc(), 200) + person("man", 282, 208, 1.12, mood="talk", bust=True) + headset(282) + table(214, 352, 156) + say(282, 44, 124, 60, 282, 100, mug(242, 58, 24) + sign("？", 283, 54, 26, SEAL) + mug(318, 58, 24, BLK)) + person(NI, 60, 197, 1.12, arm="point") + mug(138, 112, 74) + sign("公司", 138, 84, 25, INDIGO)


def h4_12_7():
    """写名字要多等两天。 / 你们保证星期五以前能到吗？"""
    ds = "".join(day(x, 36, t, 36, 38, on=t == "五") for x, t in zip((36, 76, 116, 160), "二三四五"))
    return halves(work(-4, 206), _svc(), 200) + ds + person(NI, 92, 197, 1.05, arm="phone") + held(NI, 92, 1.05) + person("man", 282, 208, 1.12, mood="happy", arm="wave", bust=True) + headset(282) + table(214, 352, 156) + TICK(250, 60, 1.6) + at("保证", 256, 58, 30)


def h4_12_8():
    """如果晚了，我们把钱全部还给您。 / 那我现在就买，麻烦早点寄给我。"""
    return halves(work(-4, 206), _svc(), 200) + person("man", 282, 208, 1.12, mood="happy", bust=True) + headset(282) + table(214, 352, 156) + say(286, 44, 112, 56, 284, 100, wc("钱", 262, 44, 44) + arrow("M318 58Q330 36 304 32M316 24L303 32L311 44", 4)) + person(NI, 76, 197, 1.12, arm="point") + big_phone(140, 82, 64, mug(134, 76, 26) + TICK(130, 100, 1.1)) + at("全部", 262, 44, 30, 26)


def h4_12_p1():
    """作为爸爸，他每天做饭。"""
    return room("#FBEEDC", "#E0CBA8") + window(20, 14, 58, 56) + person("dad", 128, 208, 1.25, arm="point", mood="happy", bust=True) + apron(128, 146, 1.0) + table(50, 330, 154) + wd("鱼", 188, 154, 52) + wd("米饭", 236, 154, 32) + tr(person("girl", 0, 0, 1.6, arm="wave", mood="laugh", bust=True), 296, 200)


def h4_12_p2():
    """作为学生，她认真学习。"""
    return room("#EDF0EA") + board(120, 12, 120, 62, "汉字", 34) + person("aina", 180, 212, 1.25, mood="smile", bust=True) + table(70, 290, 156) + wd("书", 238, 157, 52) + wd("本子", 118, 156, 28) + wd("笔", 142, 154, 28)


def h4_12_p3():
    """作为朋友，我帮你。"""
    return room("#E9E3D6", "#CFC4B2") + person("liuxiaolu", 98, 197, 1.2, arm="point", mood="happy") + carton(160, 160, 1.0) + carton(160, 116, .8) + person("wangdan", 224, 197, 1.2, arm="point", mood="happy", flip=True) + rect(286, 30, 64, 122, WOOD_D, 2) + rect(293, 37, 50, 115, SUNNY, 1, 1.4) + heart(160, 54, 1.0)


# ---------------------------------------------------------------- 13 Pindah ke bagian pemasaran
def h4_13_1():
    """请先介绍一下你的专业和经历。 / 我学的是电脑专业，以前参加过两次比赛。"""
    cup = path("M-12 -18H12Q12 0 0 4Q-12 0 -12 -18Z", SUN, 1.8) + path("M-12 -14Q-22 -14 -18 -4Q-14 2 -8 0M12 -14Q22 -14 18 -4Q14 2 8 0", "none", 2.2) + rect(-2.5, 4, 5, 8, SUN, 0, 1.4) + rect(-10, 12, 20, 6, WOOD_D, 1, 1.6)
    return office() + boss(76, 208, mood="talk", bust=True) + table(6, 172, 154) + paper(134, 142, 34, 20, "", 2) + person(NI, 232, 200, 1.12, legs="sit") + rect(200, 182, 64, 8, INDIGO, 3) + say(222, 48, 136, 72, 236, 104, laptop(192, 70, 56) + tr(cup, 250, 48, 1.0) + sign("2", 276, 58, 20, SEAL)) + at("专业 科技", 192, 52, 34, 26) + at("队", 256, 50, 30, 28)


def h4_13_2():
    """你为什么想换到我们市场部？ / 我希望在市场部学习真正的工作。"""
    a = panel(122, 10, 76, 46, sign("技术部", 160, 40, 20, INDIGO)) + panel(238, 10, 76, 46, sign("市场部", 276, 40, 20, SEAL))
    return room("#E8EEF2", "#CFC9C0") + window(16, 14, 66, 56) + a + arrow("M204 33H230M221 24L231 33L221 42", 5) + boss(84, 208, mood="smile", bust=True) + table(10, 178, 154) + person(NI, 250, 197, 1.12, arm="wave") + chart(286, 74, 64, 48) + at("市场", 276, 33, 44, 28) + at("真正")


def h4_13_3():
    """大家的意见不一样，你一般怎么办？ / 我会先认真听大家的想法，再根据目标来讨论。"""
    return office() + boss(74, 208, mood="talk", bust=True) + table(6, 168, 154) + person(NI, 200, 197, 1.05) + panel(150, 6, 144, 82, "".join(folk(x, 76, 1.2, c) for x, c in ((176, SEAL), (222, INDIGO), (268, JADE))) + say(176, 30, 34, 26, 176, 50, TICK(170, 31, .6)) + say(222, 30, 34, 26, 222, 50, cross(222, 30, 6)) + say(268, 30, 34, 26, 268, 50, text="？", size=17, ink=SEAL)) + person("liuxiaolu", 268, 197, 1.0, mood="smile") \
        + at("意见 想法 讨论", 222, 46, 72, 42) + at("并")


def h4_13_4():
    """你每周可以来几天？ / 我每周可以来四天。刚开始会有人带我吗？"""
    ds = "".join(day(x, 34, t, 36, 38, on=i < 4) for i, (x, t) in enumerate(zip((128, 172, 216, 260, 304), "一二三四五")))
    return room("#E8EEF2", "#CFC9C0") + window(16, 14, 66, 56) + ds + boss(80, 208, mood="happy", arm="point", bust=True) + table(6, 178, 154) + person(NI, 236, 197, 1.12, arm="wave") + person("liuxiaolu", 314, 197, 1.08, arm="wave", mood="happy", flip=True)


def h4_13_5():
    """今天我先带你熟悉一下环境。 / 我有点紧张。"""
    sg = rect(180, 12, 104, 34, SEAL, 3) + sign("市场部", 232, 37.5, 25)
    return office() + sg + boss(108, arm="point", mood="happy") + person(NI, 178, 197, 1.05) + table(232, 366, 156) + laptop(316, 156, 48) + person("liuxiaolu", 270, 208, 1.0, arm="wave", mood="happy", bust=True) + tr(path("M0 -8Q-6 2 0 5Q6 2 0 -8Z", WATER, 1.6), 200, 96, 1.2) + at("熟悉", 260, 120, 96, 60) + at("紧张", 178, 108, 34, 34)


def h4_13_6():
    """大家都很友好。这是你的电脑，密码在这张纸上。 / 好像连不上WiFi。"""
    wf = lambda c: "".join(f'<path d="M{236 - r} {118 - r * .5:.0f}Q236 {118 - r * 1.2:.0f} {236 + r} {118 - r * .5:.0f}" fill="none" stroke="{c}" stroke-width="4" stroke-linecap="round"/>' for r in (9, 17, 25)) + circ(236, 122, 3.6, INDIGO, .8)
    return office() + boss(80, arm="point", mood="talk") + person(NI, 162, 208, 1.12, bust=True) + table(116, 330, 154) + screen(236, 154, 104, wf(INDIGO) + cross(266, 120, 8)) + paper(302, 142, 28, 22, "密码", 1) + at("互联网", 236, 106, 38, 28) + at("友好", 80, 106, 34, 34)


def h4_13_7():
    """我帮你弄一下……好了。这周你的任务是看懂说明。 / 我会仔细看说明。"""
    return office() + boss(94, 208, arm="point", mood="happy", bust=True) + person(NI, 246, 208, 1.12, bust=True) + table(30, 320, 154) + screen(166, 154, 80, TICK(156, 116, 1.6)) + paper(292, 126, 42, 54, "说明", 4) + at("任务 说明", 292, 126, 30, 32) + at("弄", 160, 116, 44, 34)


def h4_13_8():
    """我们组每周一上午开会，我会给大家介绍你。 / 正好可以认识大家。 / 去食堂吃饭"""
    return office() + day(114, 36, "一", 42, 42, on=True) + clock(162, 36, 20, 9) + boss(80, arm="point", mood="talk") + person(NI, 156, 197, 1.08, arm="wave") + person("liuxiaolu", 262, 208, 1.08, arm="wave", mood="happy", bust=True) + table(206, 366, 156) + wd("书", 316, 157, 34) + say(238, 44, 78, 52, 180, 100, wc("饭馆", 238, 44, 42)) + at("食堂", 238, 44, 40, 30)


def h4_13_p1():
    """都十点了，他才起床。"""
    b, over = bed(120, 180, 214, INDIGO)
    return room("#E9EEF4", "#D2C4B0") + window(20, 14, 62, 58) + sun(118, 40, 11) + clock(180, 46, 28, 10) + b + person("suhaimi", 184, 190, 1.05, arm="cheer", mood="sleep", bust=True) + over + line("M214 74h11l-11 12h11", 2.6, INDIGO)


def h4_13_p2():
    """她六点就起床了。"""
    b, over = bed(-20, 186, 170, PURPLE)
    return room("#F8EBD6", "#D8C6A8") + window(20, 14, 62, 58, "morning") + clock(180, 46, 28, 6) + b + over + person("liuxiaolu", 214, 197, 1.2, arm="cheer", mood="happy") + star(270, 60, 1.2)


def h4_13_p3():
    """他到的时候，正好开始下雨。"""
    return outside("#C6CFD7", "#B9B8B4") + cloud(60, 32, 1.0, GREY_L) + cloud(160, 28, .9, GREY_L) + drops(10, 54, 210, 196, 22) + building(214, 150, 134, 120, "咖啡", "#F3E3C9", "#7A5A2E", win=True) + person("wangdan", 240, 197, 1.15, arm="cheer", mood="happy")


# ---------------------------------------------------------------- 14 Kartu bank hilang
def h4_14_1():
    """我的银行卡丢了，昨天已经打电话停了，今天想办一张新卡。"""
    return _bankhall() + desk("man", mood="talk") + person(NI, 214, 197, 1.12, arm="point", flip=True) + wd("护照", 166, 124, 26) + say(268, 44, 140, 62, 224, 92, wc("信用卡", 226, 44, 40) + cross(226, 46, 12) + arrow("M252 44H270M261 36L270 44L261 52", 4) + wc("信用卡", 302, 44, 44) + star(326, 26, .6)) + at("停", 226, 44, 32, 26) + at("线下", 76, 130, 72, 60)


def h4_14_2():
    """请写一下这张表。新卡还是用来发工资吗？ / 公司每个月把工资发到这张卡上。"""
    return _bankhall() + desk("man", arm="point", mood="talk") + paper(142, 138, 36, 28, "", 3) + person(NI, 210, 197, 1.12) + say(264, 44, 164, 62, 218, 92, building(196, 70, 40, 46, "公司", "#E3ECF5", INDIGO, door=False) + arrow("M242 46H256M249 39L256 46L249 53", 3.4) + wc("钱", 280, 46, 34) + arrow("M300 46H312M305 39L312 46L305 53", 3.4) + wc("信用卡", 328, 46, 26)) + at("工资", 280, 46, 24) + at("现有")


def h4_14_3():
    """我帮您把手机银行和短信提醒一起办好吧，这样每次花钱都能马上看到。"""
    msg = rect(166, 34, 64, 24, "#CFE8D6", 5, 1.4) + sign("—50", 198, 51, 0.1, INK) + wc("钱", 182, 46, 18) + sign("50", 208, 52, 15, SEAL) + rect(166, 66, 64, 24, SKYW, 5, 1.4) + wc("钱", 182, 78, 18) + sign("20", 208, 84, 15, SEAL)
    return _bankhall() + big_phone(198, 74, 78, msg) + desk("man", mood="happy", arm="point") + person(NI, 290, 197, 1.12, arm="point", flip=True) + at("短信 提醒", 198, 62, 42, 40) + at("获取 转发")


def h4_14_4():
    """请在这里按一个六位数的密码，不要用生日。 / 以后我会把卡和密码分开放。"""
    pad = rect(134, 12, 78, 78, INK, 6) + rect(141, 19, 64, 15, WHITE, 2, 1) + sign("＊＊＊＊＊＊", 173, 31, 9, INK) + "".join(rect(143 + (i % 3) * 21, 39 + (i // 3) * 16, 17, 12, GREY_L, 2, 1.1) for i in range(9))
    return _bankhall() + pad + desk("man", mood="smile") + person(NI, 226, 197, 1.05, arm="wave") + say(286, 42, 116, 58, 238, 98, wc("信用卡", 258, 42, 36) + line("M286 20V64", 1.6, GREY) + paper(314, 42, 28, 36, "密码", 2))


def h4_14_5():
    """我的银行卡丢了。不管有没有人用过，我都想马上把它停了。"""
    left = area(-4, -4, 206, 154, "#EAF1EC") + area(-4, 150, 206, 60, "#D7DDD6") + line("M0 150H200", 1.6) + rect(12, 10, 84, 32, JADE, 3) + sign("超市", 54, 34.5, 23)
    return halves(left, _svc(), 200) + person(NI, 92, 197, 1.12, arm="phone") + held(NI, 92) + say(148, 46, 78, 56, 104, 92, wc("信用卡", 136, 46, 38) + sign("？", 168, 55, 24, SEAL)) + wd("水果", 160, 196, 40) + bars(66, 96, 1.0) + person("man", 282, 208, 1.12, mood="worry", bust=True) + headset(282) + table(214, 352, 156) + at("不管 不便")


def h4_14_6():
    """请告诉我护照号码的最后四位。 / 三二五八。"""
    return halves(area(-4, -4, 206, 154, "#EAF1EC") + area(-4, 150, 206, 60, "#D7DDD6") + line("M0 150H200", 1.6), _svc(), 200) + person(NI, 54, 197, 1.12, arm="phone") + held(NI, 54) + tr(rect(90, 34, 96, 66, "#7E2E1B", 4, 2) + rect(96, 40, 84, 54, WHITE, 2, 1.2) + circ(114, 58, 9, "#E7BE98", 1.4) + path("M100 82Q100 70 114 70Q128 70 128 82Z", INDIGO, 1.4) + line("M136 54H172M136 64H166", 2, GREY) + rect(133, 74, 42, 16, SUN, 2, .01) + sign("3258", 154, 87, 15, INK), 0, 0) + person("man", 282, 208, 1.12, mood="talk", bust=True) + headset(282) + table(214, 352, 156)


def h4_14_7():
    """卡已经停了，请放心。您要重新办一张新卡吗？ / 需要。"""
    return halves(area(-4, -4, 206, 154, "#EAF1EC") + area(-4, 150, 206, 60, "#D7DDD6") + line("M0 150H200", 1.6), _svc(), 200) + person("man", 282, 208, 1.12, mood="happy", bust=True) + headset(282) + table(214, 352, 156) + say(282, 44, 124, 58, 282, 100, wc("信用卡", 254, 44, 40) + forbid(254, 44, 20) + TICK(302, 46, 1.3)) + person(NI, 80, 197, 1.12, arm="phone") + held(NI, 80) + say(116, 44, 88, 56, 88, 92, wc("信用卡", 106, 46, 44) + star(140, 32, .8))


def h4_14_8():
    """带上护照去我们任何一家银行都可以办，马上就能拿到。 / 祝您生活愉快！"""
    return outside(ground="#E3DACB", fy=140) + sun(64, 26, 10) + building(18, 140, 90, 86, "银行", "#E3ECF5", INDIGO) + building(236, 140, 104, 116, "银行", "#E3ECF5", INDIGO) + clock(178, 44, 26, 3) + person(NI, 168, 197, 1.0, arm="point") + wd("护照", 208, 128, 24) + person("liuxiaolu", 112, 197, 1.0, mood="happy") + at("愉快", 140, 140, 66, 58) + at("能否 顺便")


def h4_14_p1():
    """不管下不下雨，他都跑步。"""
    l = area(-4, -4, 188, 154, SUNNY) + area(-4, 150, 188, 60, GRASS) + line("M0 150H180", 1.6) + sun(36, 34, 11)
    r = area(180, -4, 190, 154, "#C6CFD7") + area(180, 150, 190, 60, "#B9C8B0") + line("M180 150H360", 1.6) + cloud(230, 30, .9, GREY_L) + cloud(320, 34, .9, GREY_L) + drops(192, 54, 352, 196, 24)
    return halves(l, r) + runner("suhaimi", 100, 197, 1.2, "happy") + runner("suhaimi", 280, 197, 1.2, "happy")


def h4_14_p2():
    """不管多忙，她都吃早饭。"""
    return room("#F8EBD6", "#D8C6A8") + window(20, 14, 62, 58, "morning") + clock(296, 44, 26, 7, 50) + person("aina", 170, 212, 1.3, arm="eat", mood="happy", bust=True) + table(60, 300, 156) + wd("早饭", 224, 156, 54) + "".join(paper(94 + i * 4, 140 - i * 5, 38, 28, "", 3) for i in range(3))


def h4_14_p3():
    """不管去哪儿，他都带着书。"""
    return outside(SUNNY, "#D9D1C7") + building(18, 150, 84, 92, "车站", "#E7D8C2", JADE) + fast_train(360, 150, .56) + person("wangdan", 180, 197, 1.25, arm="hold", mood="happy", hold=wc("书", 0, 0, 34)) + suitcase(226, 197, 1.4)


# ---------------------------------------------------------------- 15 Sakit perut
def h4_15_1():
    """最近感觉身体哪儿不舒服？ / 最近我的肚子经常不舒服。"""
    return clinic(False) + lady_doctor(94, arm="point", mood="talk") + examined(216) + bolt(184, 148, 1.1) + bolt(250, 148, 1.1) + person("liuxiaolu", 318, 197, 1.05, mood="worry") + at("肚子", 216, 152, 34, 26) + at("感觉", 216, 140, 50, 50) + at("大夫", 94, 128, 42, 66)


def h4_15_2():
    """你平时一天三顿饭按时吃吗？ / 早上经常来不及吃早饭，白天还会喝三次咖啡。"""
    return clinic(False) + panel(88, 8, 94, 60, wc("早饭", 106, 40, 26) + wc("午饭", 135, 40, 26) + wc("晚饭", 164, 40, 26)) + lady_doctor(90, mood="talk") + examined(236) + say(262, 44, 144, 60, 242, 104, wc("早饭", 214, 44, 34) + cross(214, 46, 11) + "".join(wc("咖啡", 258 + i * 28, 44, 24) for i in range(3))) + at("顿", 135, 38, 48, 26) + at("来不及", 214, 44, 26) + at("按时")


def h4_15_3():
    """下午三点以后别再喝咖啡，饭菜吃得简单一点、热一点。"""
    return clinic(False) + panel(130, 8, 214, 80, clock(158, 48, 20, 3) + wc("咖啡", 214, 48, 38) + forbid(214, 48, 24) + line("M250 14V82", 1.2) + wc("面条", 296, 46, 50) + TICK(318, 72, .8)) + lady_doctor(84, arm="point", mood="talk") + examined(236)


def h4_15_4():
    """我再开点药，吃一周看看。 / 请问这个药是饭前吃还是饭后吃？ / 饭前半小时"""
    return clinic(False) + panel(126, 10, 124, 60, wc("药", 154, 40, 36) + arrow("M178 40H196M187 32L196 40L187 48", 4) + wc("米饭", 222, 40, 36)) + lady_doctor(84, arm="point", mood="happy") + wd("药", 146, 151, 36) + table(118, 178, 152) + person(NI, 236, 197, 1.05, arm="wave") + person("liuxiaolu", 312, 197, 1.05, mood="happy") + at("放松 心情")


def h4_15_5():
    """是不是工作压力太大了？ / 最近天天加班，晚上也睡不好。"""
    return office() + rect(16, 14, 66, 56, WOOD_D, 2) + rect(20, 18, 58, 48, "#2F3E66", 1, 1.4) + moon(48, 42, 11) + clock(120, 40, 24, 10) + person("liuxiaolu", 74, 197, 1.12, arm="point", mood="worry") + person(NI, 180, 208, 1.12, bust=True) + table(130, 330, 154) + screen(252, 154, 70) + "".join(paper(312, 142 - i * 9, 38, 24, "", 2) for i in range(3)) + tr(path("M0 -20Q26 -18 22 2Q26 16 4 14Q-20 18 -22 2Q-28 -16 0 -20Z", "#6A6260", 1.8) + line("M-10 0L-2 -8L6 4L14 -6", 2, WHITE), 182, 68, .8) + at("加班", 230, 118, 104, 66) + at("压力", 182, 66, 26, 24)


def h4_15_6():
    """你下班以后一般做什么放松自己？ / 我一般躺在床上刷手机，可是越刷越累。"""
    b, over = bed(110, 184, 230, INDIGO)
    return area(-4, -4, 368, 160, "#3E3A5E") + area(-4, 156, 368, 60, "#5A5273") + line("M0 156H360", 1.6) + moon(46, 40, 13) + clock(306, 42, 24, 12) + b + lying(NI, 110, 184) + over + tr(wc("手机", 0, 0, 40), 196, 86, 1, rot=16) + line("M168 80l-10 -4M172 94l-12 4", 2.6, SUN) + at("躺", 200, 146, 100, 46)


def h4_15_7():
    """你可以试试散步或者听听音乐，别老看手机。 / 好主意。"""
    return _flat5() + person("liuxiaolu", 100, 197, 1.12, arm="point", mood="happy") + say(172, 42, 156, 62, 112, 92, tr(tree(0, 0, .56), 116, 70) + unseen(lambda: person(NI, 142, 70, .44, legs="walk")) + notes(180, 44, .9) + wc("手机", 226, 42, 36) + cross(226, 44, 11)) + person(NI, 280, 197, 1.12, arm="wave") + at("散步", 132, 46, 36, 30) + at("主意", 172, 42, 80, 36) + at("好处")


def h4_15_8():
    """这个周六早上八点我来接你，记得穿双舒服的鞋。 / 好的，再带点水和水果。"""
    return _flat5() + day(122, 40, "六", 44, 44, on=True) + clock(180, 40, 22, 8) + person("liuxiaolu", 104, 197, 1.12, arm="wave", mood="happy") + person(NI, 226, 197, 1.12, arm="wave") + table(276, 354, 156) + wd("水", 292, 156, 18) + wd("水果", 326, 156, 34) + wd("鞋", 176, 197, 36) + wc("山", 296, 44, 66)


def h4_15_p1():
    """她喜欢水果，特别是苹果。"""
    return room("#F6EBDD") + table(150, 344, 154) + wd("香蕉", 182, 154, 40) + wd("水果", 234, 154, 54) + wd("苹果", 302, 154, 46) + pick(272, 102, 60, 56) + person("aina", 92, 197, 1.2, arm="point", mood="laugh") + heart(302, 82, 1.0)


def h4_15_p2():
    """他喜欢运动，特别是足球。"""
    return outside(SUNNY, GRASS) + panel(196, 14, 144, 64, wc("游泳", 230, 46, 44) + wc("篮球", 276, 46, 34) + wc("网球", 316, 46, 34)) + person("suhaimi", 116, 197, 1.2, arm="cheer", mood="laugh") + tr(BALL, 214, 172, 1.5) + heart(250, 140, 1.0)


def h4_15_p3():
    """这儿很美，特别是秋天。"""
    return outside(SUNNY, "#E9DDB8") + path("M-10 152L90 60L170 128L260 40L380 152Z", "#A9B98A", 2.2) + "".join(fall_tree(x, y, s, c) for x, y, s, c in ((36, 160, 1.2, ORANGE), (90, 152, .9, SUN), (290, 152, .9, SEAL), (330, 162, 1.3, ORANGE))) + person("wangdan", 160, 197, 1.12, arm="cheer", mood="happy") + person("liuxiaolu", 232, 197, 1.12, arm="point", mood="happy")
