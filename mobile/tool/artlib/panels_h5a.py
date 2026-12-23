"""HSK 5, chapters 1 to 5: a customer of your own, the noisy hotel, dinner with customers, working from home, three tasks at
once. Eleven pictures a chapter: 1–4 the first dialogue, 5–8 the second, p1–p3 the pattern (sets5.py holds the pieces)."""

from .sets5 import *  # noqa: F401,F403


def site(x, base, w=84, badge=True):
    """the shop page the customer wants"""
    h = w * .64
    y = base - h - 7
    b = rect(x - w / 2 + 5, y, w - 10, 9, INDIGO, 0, .8) + "".join(rect(x - w / 2 + 10 + i * (w * .27), y + 14, w * .22, h - 30, SKYW, 1, 1) for i in range(3))
    return screen(x, base, w, b) + (off(x + w * .34, y + h * .34, s=w / 110) if badge else "")


# ---------------------------------------------------------------- 1 Mengatur ulang jadwal
def h5_01_1():
    """客户突然要加一个会员打折功能，可是离推出只剩三周。 / 最大的风险是测试时间不够。"""
    return (room("#E8EEF2", "#CFC9C0") + window(16, 14, 60, 56) + day(118, 40, "三周", 50, 46, on=True) + boss(66, 208, mood="talk", arm="point", bust=True) + table(4, 212, 154) + site(164, 154, 86)
            + person(NI, 268, 197, 1.12, arm="wave") + say(278, 42, 116, 58, 272, 92, warn(248, 46, 1.0) + clock(302, 42, 20, 11, 50)) + at("功能", 193, 103, 20) + at("风险", 248, 44, 26) + at("测试", 302, 42, 24))


def h5_01_2():
    """建议先集中完成主要功能，打折功能放到第二个阶段再推出。"""
    p = panel(96, 8, 182, 80, rect(106, 18, 64, 60, "#E3F0E4", 6, 1.8) + sign("一", 118, 36, 16, INK) + rect(116, 44, 44, 26, SKYW, 2, 1.4) + TICK(140, 56, .9) + arrow("M178 48H198M188 38L199 48L188 58", 4.4) + rect(206, 18, 64, 60, "#FBE9D6", 6, 1.8) + sign("二", 218, 36, 16, INK) + off(241, 54, s=.8))
    return room("#E8EEF2", "#CFC9C0") + window(14, 14, 60, 56) + p + boss(84, mood="talk", arm="point") + person(NI, 250, 197, 1.0, arm="wave") + at("阶段", 187, 48, 90, 42) + at("集中", 138, 48, 36, 34) + at("道理")


def h5_01_3():
    """明天跟客户开会以前，你能把新的时间表整理出来吗？ / 我今晚就把新的时间表整理好。"""
    rows = "".join(line(f"M{150} {40 + i * 16}H262", 1, GREY_L) + rect(154 + a, 31 + i * 16, w, 10, c, 2, 1.2) for i, (a, w, c) in enumerate(((0, 40, INDIGO), (34, 40, JADE), (70, 36, SEAL))))
    return room("#E4E3EE", "#C8C2C4") + window(16, 14, 60, 56, "night") + panel(138, 10, 136, 76, rows) + boss(94, mood="talk", arm="point") + person(NI, 238, 197, 1.05, arm="point", flip=True) + clock(318, 40, 24, 8) + at("时期")


def h5_01_4():
    """如果本月底测试还是没做完，应该推迟，还是先推出主要功能？ / 先推出主要功能，打折功能以后再加上。"""
    return (room("#E8EEF2", "#CFC9C0") + day(52, 40, "月底", 52, 48, on=True) + boss(82, 208, mood="talk", arm="point", bust=True) + table(6, 170, 154) + person(NI, 240, 197, 1.12, arm="wave")
            + say(240, 44, 186, 64, 244, 94, site(186, 72, 64, False) + TICK(200, 46, 1.1) + arrow("M230 44H250M241 35L251 44L241 53", 4.4) + off(290, 44, s=1.05)))


def h5_01_5():
    """我们老板看了你们的产品展示，整体很满意。不过他要求在首页加一个会员打折功能。"""
    return (room("#F1ECE4", "#D8CFC2") + window(16, 14, 60, 56) + person("woman", 82, 208, 1.12, arm="point", mood="talk", bust=True) + person("liuxiaolu", 268, 208, 1.12, mood="smile", bust=True) + person(NI, 324, 208, 1.12, bust=True) + table(24, 352, 154) + site(178, 154, 96, False)
            + say(112, 40, 62, 52, 92, 92, off(112, 40, s=1.05)) + at("展示", 178, 116, 52, 40) + at("整体 老板 明确") + at("范围", 112, 40, 28))


def h5_01_6():
    """会员买东西都能打折，生日那个月还能更便宜。 / 打折要和支付系统连接，至少还需要两周。"""
    link = off(196, 40, s=.86) + line("M216 40H244", 5) + line("M216 40H244", 2.2, SUN) + circ(222, 40, 3.4, SUN, 1.2) + circ(238, 40, 3.4, SUN, 1.2) + rect(246, 24, 44, 32, INDIGO, 4, 1.8) + wc("信用卡", 268, 40, 32) + day(318, 40, "两周", 40, 40)
    return (room("#F1ECE4", "#D8CFC2") + person("woman", 74, 197, 1.12, arm="point", mood="talk") + say(74, 42, 110, 56, 80, 92, cake(48, 62, 40) + tag("便宜", 100, 42, 16)) + person(NI, 252, 197, 1.12, arm="wave") + say(256, 42, 176, 60, 256, 92, link)
            + at("系统", 268, 40, 28, 24) + at("连接", 230, 40, 22, 14))


def h5_01_7():
    """我们的宣传活动已经定在下个月一号。 / 可以先按时推出，打折功能下个月十五号单独推出。"""
    p = panel(94, 8, 252, 84, line("M112 78H330", 3, GREY) + day(132, 38, "1号", 42, 36, on=True) + circ(132, 78, 5, SEAL, 1.4) + site(190, 70, 54, False) + day(250, 38, "15号", 44, 36, on=True) + circ(250, 78, 5, SEAL, 1.4) + off(306, 42, s=.95))
    return room("#F1ECE4", "#D8CFC2") + p + person("woman", 76, 197, 1.12, mood="worry") + person(NI, 238, 197, 1.0, arm="point", flip=True) + at("单独", 288, 40, 54, 34) + at("满足", 220, 46, 124, 44)


def h5_01_8():
    """以后有新的要求，请提前一周确定，用文字发给我们。 / 有新要求一定提前告诉你们。"""
    msg = rect(168, 34, 46, 26, "#CFE8D6", 4, 1.4) + line("M174 42H206M174 50H196", 2, GREY) + rect(168, 68, 46, 18, SKYW, 4, 1.4) + TICK(191, 76, .5)
    return room("#F1ECE4", "#D8CFC2") + person("woman", 88, 197, 1.12, arm="point", mood="happy") + big_phone(191, 70, 62, msg) + person(NI, 290, 197, 1.12, arm="point", flip=True) + day(306, 38, "一周", 48, 44, on=True) + at("确定", 191, 48, 32, 24) + at("程序")


def h5_01_p1():
    """他每天跑步，从而身体越来越好。"""
    old = panel(20, 12, 88, 76, unseen(lambda: person("suhaimi", 64, 108, .86, mood="worry", bust=True)))
    return park() + old + arrow("M118 50H146M134 38L147 50L134 62", 5) + runner("suhaimi", 212, 197, 1.2) + star(256, 64, 1.2)


def h5_01_p2():
    """下雨，加上修路，车开得很慢。"""
    crane = line("M296 150V46M296 52H222M296 46L250 52M232 52V74", 4, OCHRE) + rect(224, 74, 18, 14, GREY, 1, 1.6) + rect(272, 108, 72, 42, "#C9BFB0", 1, 2) + rect(278, 114, 60, 22, INDIGO, 3) + sign("地铁", 308, 131, 16)
    cone = lambda x: path(f"M{x - 9} 170H{x + 9}L{x + 2} 146H{x - 2}Z", ORANGE, 1.6) + line(f"M{x - 5} 160H{x + 5}", 2.6, WHITE)
    return outside("#BFC9D2", "#A9A8A6") + cloud(60, 32, 1.0, GREY_L) + cloud(160, 28, .9, GREY_L) + drops(14, 54, 350, 150, 24) + crane + area(-4, 164, 368, 40, "#8E8C8A") + line("M10 184H40M70 184H100M130 184H160M190 184H220", 3, WHITE) + cone(290) + cone(330) + cab(70, 194, 104, SEAL) + cab(166, 194, 84, INDIGO) + person("elder", 246, 197, .95, arm="cheer") + at("工程", 288, 100, 64, 56)


def h5_01_p3():
    """一旦手机没电，我就看不了地图。"""
    batt = rect(168, 72, 40, 20, WHITE, 3, 2.2) + rect(209, 78, 4, 8, INK, 1, .5) + rect(171, 75, 6, 14, SEAL, 1, .5)
    return old_town() + big_phone(190, 74, 70, batt + cross(190, 108, 9)) + person("aina", 108, 197, 1.2, arm="point", mood="worry") + ask(140, 34, 118, 80)


def old_town():
    return outside(SUNNY, "#E3DACB") + building(8, 150, 58, 88, "", "#F3E3C9", SEAL) + building(254, 150, 52, 100, "", "#E3ECF5", INDIGO) + building(306, 150, 54, 76, "", "#F3E3C9", JADE)


# ---------------------------------------------------------------- 2 Kamar hotel yang bising
def _roadwork(x, y, w=64, h=54):
    """what the hotel window shows at night: a digger's lamp and the broken road"""
    return rect(x, y, w, h, WOOD_D, 2, 2) + rect(x + 5, y + 5, w - 10, h - 10, "#2F3E66", 1, 1.2) + path(f"M{x + 5} {y + h - 5}V{y + h - 16}H{x + w - 5}V{y + h - 5}Z", "#6A6260", 1) + rect(x + 12, y + h - 28, 18, 13, SUN, 1, 1.4) + line(f"M{x + 28} {y + h - 24}L{x + 40} {y + 14}L{x + 50} {y + 24}V{y + h - 16}", 3, SUN) + circ(x + 16, y + h - 13, 3.4, INK, .8) + circ(x + 27, y + h - 13, 3.4, INK, .8)


def noise(cx, cy, s=1.0, flip=False):
    return tr(line("M0 -8q6 8 0 16M9 -13q10 13 0 26", 3, SEAL), cx, cy, s, flip=flip)


def ac(cx, cy, s=1.0):
    return tr(rect(-32, -11, 64, 22, WHITE, 4, 2) + line("M-26 5H26", 2) + dot(24, -4, 2, JADE), cx, cy, s)


def _front(t="服务台", x0=-4, w=150):
    return area(x0, -4, w, 156, "#F4EBDD") + area(x0, 150, w, 60, "#D8C7AC") + line(f"M{x0} 150h{w}", 1.6) + rect(x0 + 16, 10, 98, 32, SEAL, 3) + sign(t, x0 + 65, 34, 23)


def _night_room(x0=140):
    return area(x0, -4, 370 - x0, 164, "#3E4266") + area(x0, 156, 370 - x0, 60, "#59597A") + line(f"M{x0} 156H360", 1.6)


def h5_02_1():
    """您的房间有什么问题吗？ / 房间的空调声音特别大，窗外好像还在修路，我们根本睡不着。"""
    b, over = bed(226, 190, 160, INDIGO)
    return (halves(_front(), _night_room(), 142) + person("woman", 66, 208, 1.12, arm="phone", mood="talk", bust=True) + handset(76, 110) + counter(4, 132, 154)
            + ac(206, 28, .95) + noise(244, 28, .8) + _roadwork(282, 12) + noise(278, 40, .8, True) + b + lying("suhaimi", 226, 190, "worry") + over + person(NI, 190, 197, 1.05, arm="phone") + held(NI, 190, 1.05) + at("根本", 300, 146, 60, 46))


def h5_02_2():
    """实在抱歉。空调是我们的失误，马上派人来看。 / 如果修不好，就给我们换一个安静的房间。"""
    a = ac(196, 32, .8) + wrench(196, 62, .6)
    return (halves(_front(), _night_room(), 142) + person("woman", 66, 208, 1.12, arm="phone", mood="worry", bust=True) + handset(76, 110) + counter(4, 132, 154) + person(NI, 238, 197, 1.12, arm="phone") + held(NI, 238)
            + say(252, 46, 172, 72, 244, 94, a + sign("？", 234, 56, 26, SEAL) + rect(258, 22, 60, 46, "#2F3E66", 3, 1.8) + night_bed(286, 52, 42) + moon(306, 32, 6)) + at("失误", 196, 42, 34, 32) + at("派", 66, 126, 44, 44))


def h5_02_3():
    """我亲自安排，师傅五分钟以内到达，修不好马上给您换房间。"""
    dr = rect(206, 28, 86, 124, WOOD_D, 2) + rect(214, 36, 70, 116, "#F4EBDD", 1, 1.4)
    return (_night_room(-4) + ac(70, 28, 1.0) + noise(110, 28, .8) + dr + person("elder", 248, 197, 1.12, arm="wave", mood="happy") + toolbox(296, 197, 1.1) + clock(166, 40, 24, 11, 5) + person(NI, 84, 197, 1.12, arm="point") + person("suhaimi", 146, 197, 1.05, mood="smile")
            + at("到达", 250, 118, 52, 74) + at("高效", 166, 40, 28) + at("合理 亲自"))


def h5_02_4():
    """晚上如果还有问题，您希望我们怎么联系您？ / 最好先打房间的电话，没人接的话再发短信给我。"""
    steps = wc("电话", 184, 44, 34) + noise(206, 38, .6) + arrow("M219 44H238M228 34L239 44L228 54", 4.4) + rect(249, 27, 58, 34, "#CFE8D6", 6, 1.6) + line("M257 39H298M257 49H286", 2.4, GREY)
    return halves(_front(), _night_room(), 142) + person("woman", 66, 208, 1.12, arm="phone", mood="talk", bust=True) + handset(76, 110) + counter(4, 132, 154) + person(NI, 242, 197, 1.12, arm="phone") + held(NI, 242) + say(240, 44, 164, 66, 246, 94, steps) + at("避免")


def _lobby(**kw):
    return room("#F4EBDD", "#D8C7AC") + rect(14, 10, 72, 32, SEAL, 3) + sign("宾馆", 50, 34, 22) + desk("woman", 72, (4, 146), **kw)


def h5_02_5():
    """能具体说说是什么情况吗？ / 房间的空调声音很大，窗户外面还在修路，因而我根本没法休息。"""
    return _lobby(mood="worry") + person(NI, 222, 197, 1.12, arm="cheer") + person("suhaimi", 308, 197, 1.05, mood="worry") + say(212, 44, 176, 68, 226, 94, ac(168, 36, .8) + noise(200, 36, .7) + tr(_roadwork(0, 0), 226, 18, .9)) + at("抱怨", 222, 130, 46, 66) + at("因而")


def h5_02_6():
    """我们可以马上给您换到十二楼的安静房间。 / 麻烦您立即安排。需要有人帮忙搬一下。"""
    tower = rect(112, 8, 74, 84, "#E3ECF5", 2, 2) + "".join(rect(122 + (i % 3) * 20, 34 + (i // 3) * 14, 12, 9, SKYW, 1, 1.2) for i in range(12)) + rect(118, 13, 62, 17, SUN, 2, 1.8) + sign("12楼", 149, 27, 14, INK) + moon(206, 24, 9)
    return _lobby(mood="talk", arm="point") + tower + person(NI, 214, 197, 1.05, arm="wave") + person("waiter", 310, 197, 1.05, mood="happy", arm="point", flip=True) + suitcase(256, 197, 1.5) + suitcase(286, 197, 1.2) + at("立即", 292, 140, 50, 58)


def h5_02_7():
    """今晚的房费我们只收一半。 / 明天早上我要前往机场，能帮我预订一辆车吗？"""
    return (_lobby(mood="happy", arm="point") + tag("一半", 126, 26, 20) + person(NI, 240, 197, 1.12, arm="wave") + person("suhaimi", 316, 197, 1.05, mood="happy") + say(244, 42, 184, 62, 246, 94, clock(176, 42, 18, 6) + cab(228, 56, 58, SEAL) + arrow("M262 44H278M271 36L279 44L271 52", 4) + wc("飞机", 304, 42, 42))
            + at("预订", 228, 44, 36, 24) + at("前往", 286, 43, 40, 24))


def h5_02_8():
    """您最希望我们在哪方面改进？ / 希望你们在客人预订的时候就明确告诉大家附近在修路。"""
    note_ = rect(112, 8, 104, 74, WHITE, 3, 2) + sign("附近", 142, 32, 19, INK) + sign("修路", 186, 32, 19, SEAL) + tr(_roadwork(0, 0, 58, 38), 134, 40, .98)
    return _lobby(mood="happy") + note_ + person(NI, 224, 197, 1.12, arm="point", flip=True) + suitcase(262, 197, 1.4) + person("suhaimi", 314, 197, 1.12, arm="wave", mood="happy") + at("改进", 164, 45, 58, 42) + at("平安 一路")


def h5_02_p1():
    """他起晚了，因而没赶上火车。"""
    return outside("#F6E1C8", "#D9D1C7") + rect(12, 12, 78, 32, INDIGO, 3) + sign("车站", 51, 36.5, 23) + clock(130, 40, 24, 9, 5) + fast_train(420, 150, .8) + line("M176 122h20M170 134h22", 3, GREY) + runner("suhaimi", 108, 197, 1.2, "worry")


def h5_02_p2():
    """她打破了杯子，因而要赔钱。"""
    sh = path("M206 190L218 172L230 188Z", WHITE, 1.8) + path("M236 192L242 176L254 180L256 192Z", WHITE, 1.8) + path("M188 192L198 182L204 192Z", WHITE, 1.8)
    return room("#EFE3D3", "#DCC5A2") + rect(16, 10, 72, 32, "#7A5A2E", 3) + sign("咖啡", 52, 34, 22) + desk("clerk", 292, (222, 356), mood="worry") + sh + person("aina", 128, 197, 1.2, arm="point", mood="worry") + note(188, 98, "二十", "#F1A9A4") + at("赔", 188, 98, 32, 24)


def h5_02_p3():
    """下大雪了，因而航班都停了。"""
    b = rect(206, 14, 138, 84, INK, 5) + "".join(sign(t, 236, 40 + i * 24, 15, "#F2B632") + cross(312, 34 + i * 24, 8) for i, t in enumerate(("北京", "上海", "成都")))
    return room("#E7EEF4", "#D3D6DA") + rect(16, 14, 126, 92, WOOD_D, 3) + area(24, 22, 110, 76, "#B9C5D0") + flakes(30, 30, 130, 94, 16) + wd("飞机", 80, 92, 66) + b + person("wangdan", 184, 197, 1.12, mood="worry") + suitcase(222, 197, 1.5)


# ---------------------------------------------------------------- 3 Budaya kerja & makan malam bisnis
def h5_03_1():
    """艾娜来实习以后，常说中外职场不一样。你觉得最大的不同是什么？ / 有的地方更直接，有的地方比较客气。"""
    p = panel(92, 8, 164, 80, line("M174 14V82", 1.4) + sign("中", 110, 32, 19, SEAL) + sign("外", 192, 32, 19, INDIGO) + arrow("M108 66Q122 40 134 60T160 56M150 48L161 56L152 66", 4.4) + arrow("M190 60H240M229 49L241 60L229 71", 4.4))
    return office() + p + person("wangdan", 74, 197, 1.12, arm="point", mood="talk") + person("aina", 316, 197, 1.05, mood="smile") + person(NI, 210, 197, 1.0, arm="wave") + at("中外 差别", 174, 48, 84, 42) + at("实习", 316, 138, 36, 60) + at("职场")


def h5_03_2():
    """遇到误会的时候，你通常怎么解决？ / 我会先耐心听对方的想法，再用简单的文字把重点确认一遍。"""
    q = say(134, 34, 42, 36, 128, 62, text="？", size=24, ink=SEAL) + say(182, 34, 42, 36, 188, 62, text="！", size=24, ink=SEAL)
    return office() + q + arrow("M212 40H232M223 30L233 40L223 50", 4.4) + paper(260, 42, 42, 58, "", 4) + TICK(268, 58, .8) + person("wangdan", 104, 197, 1.12, arm="point", mood="talk") + person(NI, 226, 197, 1.12, arm="point") + at("确认", 262, 44, 28, 34) + at("行", 258, 33, 24, 9, own=True) + at("通常")


def h5_03_3():
    """跟不同文化的人合作，最大的收获是什么？ / 能看到不同的思维方式，更容易创新，自己也成长得很快。"""
    p = panel(96, 8, 168, 78, tr(rect(-9, -5, 18, 15, SEAL, 2, 1.6) + line("M0 -5V-26", 3, JADE) + ell(-8, -20, 8, 4, JADE, 1.4) + ell(8, -28, 8, 4, JADE, 1.4), 234, 66) + bulb(180, 46, .95) + shake(130, 48, INDIGO, JADE, .72))
    return office() + p + person("wangdan", 76, 197, 1.12, mood="talk", arm="point") + person(NI, 218, 197, 1.0, arm="wave") + person("aina", 304, 197, 1.05, mood="happy") + at("合作", 130, 48, 30, 18) + at("思维 创新", 180, 40, 28, 30) + at("成长 收获", 234, 48, 24, 32) + at("背景")


def h5_03_4():
    """明天艾娜第一次跟客户吃饭，你会给她什么建议？ / 多问多听，遇到不懂的习惯就直接请教。"""
    return office() + day(118, 38, "明天", 48, 46) + person("wangdan", 74, 197, 1.12, mood="talk", arm="point") + person("aina", 176, 197, 1.12, mood="smile") + person(NI, 262, 197, 1.12, arm="wave", flip=True) + say(252, 42, 122, 60, 256, 92, sign("？", 216, 54, 30, SEAL) + wc("耳朵", 252, 42, 34) + TICK(290, 44, 1.2)) + at("请教", 234, 42, 42, 30) + at("期待", 176, 134, 40, 62)


def round_table(cx, cy, r=36, me=2):
    """a dinner table from above, its door on the right: the host faces it"""
    s = circ(cx, cy, r * .62, "#F3DCC0", 2) + circ(cx, cy, r * .28, WHITE, 1.4)
    cols = (SEAL, SUN, "#6F8F78", GREY_L, GREY_L, GREY_L)
    for i, c in enumerate(cols):
        a = math.pi + i * math.pi / 3
        s += circ(cx + r * math.cos(a), cy + r * math.sin(a), 8.4, c, 1.8)
    return s


def h5_03_5():
    """这是你第一次跟中国客户一起吃饭吧？ / 我想知道座位有什么讲究，我坐在哪个位置比较合适？"""
    return office() + person("wangdan", 88, 197, 1.12, arm="point", mood="talk") + person(NI, 232, 197, 1.12, arm="wave") + say(210, 46, 156, 78, 236, 98, round_table(180, 46, 29) + sign("？", 244, 58, 34, SEAL)) + at("位置", 180, 46, 42) + at("讲究")


def h5_03_6():
    """主人坐在正对着门的位置，最重要的客人坐在主人右边。 / 即使大家干杯，我也想用茶代替，可以吗？"""
    plan = panel(16, 8, 176, 88, round_table(76, 52, 30) + rect(172, 32, 10, 40, WOOD_D, 1, 1.8) + arrow("M150 52H130M139 43L129 52L139 61", 3.6) + sign("主", 46, 57, 11, WHITE) + sign("客", 61, 31, 11, INK))
    return office() + rect(14, 6, 180, 92, "#E8EEF2", 0, .01) + plan + person("wangdan", 122, 197, 1.0, mood="talk", arm="point") + person(NI, 260, 197, 1.12, arm="wave") + say(272, 42, 118, 60, 264, 92, wc("茶", 244, 44, 38) + TICK(258, 60, .6) + wc("酒", 300, 42, 40) + cross(302, 46, 11)) + at("主人", 46, 52, 14) + at("尊敬")


def h5_03_7():
    """别人跟你说话的时候，最好主动回答，这样显得有礼貌。 / 我会多微笑、主动交流。"""
    return office() + person("wangdan", 82, 197, 1.12, mood="happy", arm="wave") + person(NI, 226, 197, 1.12, arm="point") + say(222, 44, 140, 64, 232, 94, smiley(184, 44, 20) + say(236, 36, 44, 28, 230, 58, "", "") + line("M222 32H250M222 40H242", 2.4, GREY)) + at("微笑", 184, 44, 26) + at("显得")


def h5_03_8():
    """不要问收入、年龄这些私人问题。 / 我会把客人送到门口，感谢他们光临。"""
    top = panel(14, 8, 140, 66, wc("钱", 40, 40, 34) + cake(76, 56, 26) + cross(58, 40, 14) + line("M96 14V68", 1.2) + wc("飞机", 126, 40, 38) + TICK(134, 58, .6))
    dr = rect(214, 22, 78, 130, WOOD_D, 2) + rect(221, 29, 64, 123, "#2F3E66", 1, 1.4) + moon(270, 46, 7) + rect(214, 4, 78, 18, SEAL, 2) + sign("光临", 253, 18, 14)
    return room("#F6E3CF", "#D9BFA0") + top + dr + person("wangdan", 104, 197, 1.05, mood="happy", arm="wave") + person(NI, 176, 197, 1.12, arm="wave") + person("man", 256, 197, 1.05, arm="wave", mood="happy", flip=True) + lantern(320) + at("话题", 126, 40, 26) + at("私人", 58, 40, 40, 28) + at("光临", 253, 13, 42, 14) + at("告别 双方", 218, 138, 74, 62)


def h5_03_p1():
    """即使下大雪，孩子们也在外面玩。"""
    man = circ(286, 166, 28, WHITE, 2.2) + circ(286, 122, 19, WHITE, 2.2) + dot(280, 118, 2) + dot(292, 118, 2) + path("M286 122L300 126L286 128Z", ORANGE, 1.2) + dot(286, 156, 2.2) + dot(286, 168, 2.2)
    return outside("#C6D3DE", WHITE) + tree(34, 152, .9) + man + person("boy", 116, 197, 1.7, arm="cheer", mood="laugh") + person("girl", 206, 197, 1.7, arm="wave", mood="laugh") + flakes(16, 20, 350, 140, 30)


def h5_03_p2():
    """即使过春节，他也要上班。"""
    w = rect(18, 14, 116, 86, WOOD_D, 3) + rect(26, 22, 100, 70, "#2F3E66", 1, 1.4) + "".join(line(f"M{x} {y}l{8 * math.cos(a):.1f} {8 * math.sin(a):.1f}", 2.4, c) for x, y, c in ((52, 44, SUN), (98, 50, PINK)) for a in (i * math.pi / 4 for i in range(8))) + line("M76 22V30", 1.6) + ell(76, 38, 8, 9, SEAL, 1.6)
    return room("#EDE3E0", "#CFC0B8") + w + tr(lantern(0, 0, 8), 320, 0) + person("suhaimi", 210, 212, 1.25, mood="smile", bust=True) + table(120, 340, 156) + screen(286, 156, 70) + wd("饺子", 152, 156, 44) + at("风俗", 76, 58, 60, 48)


def h5_03_p3():
    """即使很累，她也笑着工作。"""
    return room("#EFE3D3", "#DCC5A2") + rect(16, 10, 72, 32, "#7A5A2E", 3) + sign("咖啡", 52, 34, 22) + clock(320, 42, 26, 9, 50) + person("liuxiaolu", 176, 212, 1.3, arm="wave", mood="laugh", bust=True) + tr(path("M0 -8Q-6 2 0 5Q6 2 0 -8Z", WATER, 1.6), 144, 92, 1.4) + counter(60, 300, 156) + "".join(wd("咖啡", x, 156, 30) for x in (92, 238, 272))


# ---------------------------------------------------------------- 4 Kerja dari rumah
def h5_04_1():
    """你平时工作的时候会用AI这样的智能工具吗？ / 我会用它整理资料和练口语，效率提高了不少。"""
    return (halves(work(-4, 146), cosy(140, 230), 142) + person("liuxiaolu", 68, 197, 1.12, arm="phone", mood="talk") + held("liuxiaolu", 68) + person(NI, 200, 208, 1.12, arm="phone", bust=True) + handset(210, 110) + table(150, 354, 154) + screen(286, 154, 100, smart(286, 117, 1.0))
            + chart(270, 10, 66, 44) + at("智能 工具", 286, 116, 44, 32) + at("效率", 303, 32, 38, 26) + at("在线"))


def h5_04_2():
    """有人担心过度使用AI会让人变懒。 / 关键是把它当工具，不能放弃独立思考。"""
    b, over = bed(20, 92, 104, PURPLE)
    lazy = panel(12, 8, 124, 84, unseen(lambda: night_bed(52, 60, 60) + smart(108, 58, .9)))
    return halves(work(-4, 146), cosy(140, 230), 142) + lazy + person("liuxiaolu", 74, 197, 1.0, arm="phone", mood="worry") + held("liuxiaolu", 74, 1.0) + person(NI, 214, 208, 1.12, bust=True) + think(256, 42, 74, 60, 226, 86, bulb(256, 46, .85)) + table(150, 354, 154) + laptop(284, 154, 60) + wd("本子", 334, 154, 24) + at("过度", 74, 50, 58, 38) + at("思考 独立", 256, 42, 40, 32)


def h5_04_3():
    """在家办公比较灵活，去办公室方便沟通，你更喜欢哪一种？ / 我更喜欢两种结合。"""
    mix = wc("家", 190, 42, 44) + sign("+", 226, 51, 26, SEAL) + building(246, 64, 40, 46, "公司", "#E3ECF5", INDIGO, door=False) + TICK(312, 44, 1.2)
    return halves(work(-4, 146), cosy(140, 230), 142) + person("liuxiaolu", 68, 197, 1.12, arm="phone", mood="talk") + held("liuxiaolu", 68) + person(NI, 240, 197, 1.12, arm="phone") + held(NI, 240) + say(246, 43, 178, 62, 246, 94, mix) + at("结合", 228, 43, 66, 30) + at("灵活", 190, 42, 28) + at("保持")


def h5_04_4():
    """在家的时候，你怎么保证工作效率？ / 我会固定上班时间，准备一个安静的地方，每天列好任务。"""
    lst = rect(238, 10, 60, 78, WHITE, 3, 2) + "".join(rect(246, 20 + i * 21, 11, 11, WHITE, 1, 1.6) + (TICK(251, 25 + i * 21, .42) if i < 2 else "") + line(f"M264 {26 + i * 21}H290", 2.4, GREY) for i in range(3))
    return cosy(-4, 370) + clock(180, 44, 28, 9) + lst + person(NI, 150, 208, 1.12, arm="point", bust=True) + table(60, 336, 154) + screen(252, 154, 72) + wd("茶", 98, 154, 30) + window(20, 14, 62, 58) + at("固定", 180, 44, 32) + at("制作")


def _call(x, base, w, bad=False, mute=False, frozen=False):
    """a video call on a screen: you, and the others"""
    h = w * .64
    y = base - h - 7
    b = rect(x - w / 2 + 8, y + 3, w * .5, h - 16, "#DCE8F2", 2, 1.2) + unseen(lambda: person(NI, x - w / 2 + 8 + w * .25, y + h - 13 + 30, .66, bust=True)) \
        + "".join(rect(x + w * .1, y + 3 + i * (h - 14) / 2, w * .32, (h - 20) / 2, c, 2, 1.2) + folk(x + w * .26, y + 1 + (i + 1) * (h - 14) / 2, w / 130, k) for i, (c, k) in enumerate((("#F3E3C9", SEAL), ("#E3F0E4", INDIGO))))
    return screen(x, base, w, b)


def h5_04_5():
    """你刚才开视频会议的时候出了问题，具体是什么情况？ / 别人能看到我，但是听不到我的声音，画面也经常卡住。"""
    return (halves(cosy(-4, 236), work(228, 140), 230) + person(NI, 56, 208, 1.12, arm="phone", bust=True) + handset(66, 110) + table(6, 222, 154) + _call(154, 154, 124) + speaker(150, 30, 1.2, True) + person("wangdan", 296, 197, 1.12, arm="phone", mood="talk") + held("wangdan", 296)
            + at("屏幕 画面", 154, 106, 64, 46) + at("工程师", 296, 140, 40, 60))


def h5_04_6():
    """你用的是电脑上原来的声音设备，还是耳机？ / 我用的是耳机，可是对方还是听不到。"""
    return halves(cosy(-4, 236), work(228, 140), 230) + person(NI, 56, 208, 1.12, arm="phone", bust=True) + handset(66, 110) + table(6, 222, 154) + screen(168, 154, 82, TICK(168, 118, 1.2)) + headphones(108, 138, 1.0) + say(84, 42, 118, 56, 66, 92, headphones(58, 42, .95) + speaker(112, 42, 1.0, True)) + person("wangdan", 296, 197, 1.12, arm="phone", mood="talk") + held("wangdan", 296) + at("设备", 108, 138, 28, 24) + at("显示", 168, 118, 40, 30)


def h5_04_7():
    """打开设置，看看输入设备选的是哪一个。 / 选的是电脑原来的，我现在马上改过来。"""
    s = rect(94, 28, 124, 78, INK, 5) + rect(100, 34, 112, 66, WHITE, 2, 1) + gear(116, 48, 7) + line("M130 48H168", 2.6, GREY) + "".join(rect(108, 60 + i * 19, 96, 15, "#E3F0E4" if i else WHITE, 3, 1.3) for i in range(2)) + sign("电脑", 128, 72, 12, INK) + sign("耳机", 128, 91, 12, INK) + cross(192, 67, 5) + TICK(192, 85, .5) + rect(150, 106, 12, 48, GREY, 0, 1.6) + rect(134, 148, 44, 6, GREY, 2, 1.6)
    return halves(cosy(-4, 236), work(228, 140), 230) + person(NI, 52, 208, 1.12, arm="point", bust=True) + table(6, 222, 154) + s + person("wangdan", 296, 197, 1.12, arm="phone", mood="happy") + held("wangdan", 296) + at("设置", 140, 48, 34, 14) + at("输入", 156, 75, 56, 22) + at("更新 操作", 156, 68, 66, 44)


def h5_04_8():
    """可能是网络不稳定，要是解决不了，可以先关闭视频，只用声音。 / 下次我会提前五分钟进入会议。"""
    top = panel(14, 8, 130, 64, wifi(44, 46, .8, True) + arrow("M72 40H86M79 32L87 40L79 48", 3.6) + camera(114, 28, .8, True) + speaker(112, 54, .8))
    return halves(cosy(-4, 236), work(228, 140), 230) + top + person(NI, 60, 197, 1.05, arm="wave") + clock(188, 42, 24, 9, 55) + table(108, 224, 154) + _call(166, 154, 78) + person("wangdan", 296, 197, 1.12, arm="phone", mood="happy") + held("wangdan", 296) + at("网络", 44, 36, 28, 22) + at("关闭", 114, 28, 18) + at("确保", 188, 42, 28) + at("大会 高科技")


def h5_04_p1():
    """箱子太重了，他搬不了。"""
    return room("#E9E3D6", "#CFC4B2") + rect(16, 34, 74, 118, WOOD_D, 2) + rect(24, 42, 58, 110, SUNNY, 1, 1.4) + carton(230, 197, 1.9) + person("suhaimi", 146, 197, 1.2, arm="point", mood="worry") + tr(path("M0 -8Q-6 2 0 5Q6 2 0 -8Z", WATER, 1.6), 118, 82, 1.4) + tr(path("M0 -8Q-6 2 0 5Q6 2 0 -8Z", WATER, 1.6), 108, 96, 1.1)


def h5_04_p2():
    """这条鱼坏了，吃不得。"""
    smell = "".join(line(f"M{x} 92q6 -9 0 -18t0 -18", 3, "#7F9A56") for x in (164, 186, 208))
    return room("#FBEEDC", "#E0CBA8") + lantern(320) + person("aina", 84, 197, 1.2, arm="wave", mood="worry") + table(130, 330, 154) + wd("盘子", 188, 154, 104) + tr(wd("鱼", 0, 0, 76).replace(WATER, "#9BA88A"), 188, 146) + smell + wd("猫", 292, 196, 62) + cross(188, 126, 20)


def h5_04_p3():
    """雨太大了，今天去不了公园。"""
    return room("#EDE6DC") + window(30, 14, 156, 118, "rain") + think(268, 48, 118, 78, 222, 92, wc("公园", 268, 50, 66)) + person("wangdan", 196, 197, 1.12, mood="worry") + person("boy", 262, 197, 1.7, mood="cry") + tr(BALL, 306, 184) + at("制作")


# ---------------------------------------------------------------- 5 Tiga tugas sekaligus
def h5_05_1():
    """这周同时来了三个任务，你一个人恐怕忙不过来。 / 我们按交的日期和紧急程度排一下顺序吧。"""
    p = panel(112, 8, 166, 80, "".join(paper(140 + i * 52, 44, 38, 50, "", 3) + circ(140 + i * 52 - 17, 20, 9, c, 1.6) + sign(n, 140 + i * 52 - 17, 24.5, 12, WHITE) for i, (n, c) in enumerate((("一", SEAL), ("二", ORANGE), ("三", JADE)))) + arrow("M122 80H268M258 72L269 80L258 87", 3))
    return office() + p + boss(74, 197, 1.12, mood="talk", arm="point") + person(NI, 238, 197, 1.05, arm="wave") + at("程度 先后", 195, 46, 80, 42) + at("轻重", 140, 42, 30, 34) + at("紧")


def h5_05_2():
    """客户的报告明天中午要交，内部的季度总结后天交。 / 我来负责季度总结，客户的报告请小刘专心做好。"""
    a = paper(116, 40, 58, 62, "季度", 4)
    b = paper(284, 40, 58, 62, "报告", 4)
    return room("#E8EEF2", "#CFC9C0") + a + b + boss(56, 197, 1.05, mood="talk", arm="point") + person(NI, 158, 197, 1.12, arm="point", flip=True) + person("liuxiaolu", 246, 197, 1.12, arm="point", mood="smile") + arrow("M150 76L134 66M146 60L133 66L139 79", 4) + arrow("M250 76L262 66M250 63L263 66L259 79", 4) + at("季度 内部", 116, 40, 36, 38) + at("报告 客户", 284, 40, 36, 38) + at("分配", 200, 90, 116, 80) + at("专心")


def h5_05_3():
    """明天下午我们一起检查一下，确保两边的数据一致，好吗？ / 明天下午三点我们一起检查数据。"""
    t = lambda x: rect(x, 12, 78, 72, WHITE, 3, 2) + columns(x + 12, 56, 54, 34, (.4, .7, 1, .6)) + sign("326", x + 39, 77, 15, INK)
    return room("#E8EEF2", "#CFC9C0") + t(100) + t(200) + sign("=", 189, 56, 26, SEAL) + clock(322, 44, 26, 3) + window(16, 14, 60, 56) + boss(84, 197, 1.05, arm="point", mood="talk") + person(NI, 208, 197, 1.05, arm="wave") + person("liuxiaolu", 276, 197, 1.0, mood="happy") + at("数据", 139, 48, 44, 40) + at("一致", 189, 48, 98, 44)


def h5_05_4():
    """如果客户本月底突然又加了新需求，我们怎么处理？ / 先算一下要多少时间，再把新需求放到下一个阶段。"""
    q = rect(152, 24, 48, 36, SUN, 4, 1.8) + sign("需求", 176, 49, 17, INK) + arrow("M206 42H226M217 32L227 42L217 52", 4.4) + rect(234, 18, 90, 50, "#E3F0E4", 6, 1.8) + sign("二", 246, 36, 14, INK) + rect(256, 30, 48, 30, WHITE, 3, 1.4) + sign("需求", 280, 51, 16, INK)
    return office() + rect(14, 12, 72, 62, "#E8EEF2", 0, .01) + day(48, 42, "月底", 52, 48, on=True) + boss(84, 208, mood="talk", bust=True, arm="point") + table(8, 172, 154) + person(NI, 238, 197, 1.05, arm="wave") + say(238, 44, 192, 66, 242, 96, q) + at("需求", 176, 42, 32, 24) + at("事先 充分")


def h5_05_5():
    """客户要我们明天中午以前交一份市场分析报告，你现在手上的工作能先停一下吗？ / 总结可能要推迟一天。"""
    return office() + say(154, 42, 126, 60, 104, 94, clock(120, 42, 20, 12) + columns(154, 62, 52, 34, (.5, .8, .6, 1))) + boss(88, 197, 1.12, mood="talk", arm="point") + person(NI, 238, 208, 1.12, arm="wave", bust=True) + table(176, 344, 154) + pile(300, 154, 6, 50)


def h5_05_6():
    """这份东西需要哪些资料，你清楚吗？ / 需要最近半年的销售数据，我会先确认数据的来源。"""
    return office() + panel(94, 8, 180, 82, columns(112, 72, 100, 48, (.35, .5, .45, .7, .8, 1)) + sign("半年", 244, 38, 19, INK) + tag("一百万", 242, 66, 14)) + boss(74, 197, 1.05, mood="talk", arm="point") + person(NI, 232, 197, 1.05, arm="point", flip=True) + at("销售", 162, 48, 62, 38) + at("来源", 162, 48, 62, 38)


def h5_05_7():
    """时间这么紧，你一个人来得及吗？ / 今晚恐怕难以完成。如果能有一位同事配合我做表格，应该能完成大部分。"""
    return (room("#E4E3EE", "#C8C2C4") + window(16, 14, 62, 58, "night") + clock(116, 42, 24, 9) + boss(84, 197, 1.12, mood="worry", arm="point") + person(NI, 214, 208, 1.12, bust=True) + table(152, 346, 154) + screen(296, 154, 66) + pile(172, 154, 7, 34)
            + say(240, 42, 124, 60, 222, 92, folk(208, 58, 1.2, "#6F8F78") + sign("+", 238, 51, 22, SEAL) + folk(270, 58, 1.2, INDIGO)) + at("配合", 240, 42, 52, 30) + at("难以", 172, 124, 26, 36))


def h5_05_8():
    """你先把写好的部分发给我看看，有问题我们还来得及修改。 / 重点部分我会写在最前面。"""
    p = rect(122, 8, 92, 86, WHITE, 3, 2) + rect(130, 16, 76, 15, SUN, 2, .01) + line("M134 24H202", 3) + "".join(line(f"M134 {42 + i * 11}H{200 - (i % 2) * 16}", 2.2, GREY) for i in range(4)) + line("M150 53H186", 3, SEAL) + tr(wd("笔", 0, 0, 30), 208, 88)
    return office() + p + clock(256, 40, 22, 10) + boss(76, 197, 1.12, arm="point", mood="happy") + person(NI, 226, 208, 1.12, bust=True) + person("wangdan", 298, 208, 1.12, arm="wave", mood="happy", bust=True) + table(180, 348, 154) + laptop(262, 154, 44) + at("修改", 170, 54, 34, 20)


def h5_05_p1():
    """天太黑，难以找到路。"""
    return area(-4, -4, 368, 158, "#1F2742") + area(-4, 150, 368, 60, "#2E3654") + line("M0 150H360", 1.6) + unseen(lambda: tree(40, 152, 1.0) + tree(320, 152, 1.1)).replace(JADE, "#26403A") + path("M176 104L330 74V176L176 120Z", "#F2DFA0", .01) + person("wangdan", 126, 197, 1.2, arm="point", mood="worry") + rect(160, 104, 18, 9, GREY, 2, 1.6) + sign("？", 268, 142, 44, "#1F2742") + moon(80, 36, 8)


def h5_05_p2():
    """音乐太大，他难以睡着。"""
    b, over = bed(16, 190, 176, INDIGO)
    return halves(_night(-4, 210), room_party(200), 202) + clock(40, 40, 22, 12) + b + lying("suhaimi", 16, 190, "worry") + over + noise(180, 80, 1.3, True) + person("teenb", 280, 197, 1.2, arm="cheer", mood="laugh") + notes(246, 50, 1.2) + notes(318, 44, 1.0)


def _night(x, w):
    return area(x, -4, w, 164, "#3E3A5E") + area(x, 156, w, 60, "#5A5273") + line(f"M{x} 156h{w}", 1.6)


def room_party(x):
    return area(x, -4, 370 - x, 160, "#F6D9D2") + area(x, 150, 370 - x, 60, "#D9AFA2") + line(f"M{x} 150H360", 1.6)


def h5_05_p3():
    """作业太多了，她难以做完。"""
    return room("#EDE6F0", "#D2C4B0") + window(20, 14, 62, 60, "night") + clock(310, 42, 26, 10, 50) + person("aina", 176, 212, 1.25, mood="worry", bust=True) + table(50, 316, 156) + pile(96, 156, 9, 50) + pile(246, 156, 10, 50) + wd("笔", 140, 154, 26)
