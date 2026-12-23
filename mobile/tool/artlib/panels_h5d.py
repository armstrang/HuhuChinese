"""HSK 5, chapters 16 to 20 (see panels_h5a.py)"""

from .sets5 import *  # noqa: F401,F403
from .panels_h5a import _night  # noqa: F401
from .panels_h5b import cert  # noqa: F401
from .panels_h5c import jar, lens  # noqa: F401


# ---------------------------------------------------------------- 16 AI dan penerjemah
def flag(x, y, c=SEAL):
    """a tour guide's flag"""
    return line(f"M{x} {y}V{y - 44}", 2.6) + path(f"M{x} {y - 44}H{x + 28}L{x + 22} {y - 35}L{x + 28} {y - 26}H{x}Z", c, 1.8)


def _river():
    return room("#EDE9E0", "#D2C8B4") + window(16, 14, 60, 56)


def h5_16_1():
    """很多简单的翻译都让机器做了，我又着急又担心。 / AI主要是代替重复的工作，让人有更多精力去做更有创造性的事。"""
    return _river() + smart(146, 82, 1.1) + say(196, 30, 58, 34, 166, 52, sign("你好", 196, 37, 18, INK)) + person("suhaimi", 82, 197, 1.12, mood="worry") + person(NI, 246, 197, 1.12, arm="wave") + panel(236, 10, 112, 64, pile(262, 66, 5, 30) + line("M288 16V68", 1.2) + bulb(320, 44, .85)) \
        + at("代替 机器", 146, 66, 30, 38) + at("重复", 262, 46, 24, 28) + at("创造 创作", 320, 42, 26, 30) + at("精力 人工")


def h5_16_2():
    """最应该培养哪些机器不容易代替的能力？ / 首先是准确判断意思和文化的能力，其次是会提问，能跟人真实地沟通。"""
    return _river() + person("suhaimi", 86, 197, 1.12, mood="talk", arm="point") + person(NI, 238, 197, 1.12, arm="wave") + say(232, 44, 186, 64, 242, 96, sign("文化", 172, 52, 22, INDIGO) + line("M202 18V70", 1.2) + sign("？", 224, 56, 32, SEAL) + line("M246 18V70", 1.2) + folk(268, 60, 1.2, SEAL) + folk(302, 60, 1.2, JADE) + say(285, 24, 26, 14, 285, 34)) \
        + at("提问", 222, 44, 20, 28) + at("沟通", 285, 44, 34, 30) + at("未来 本领")


def h5_16_3():
    """有的同事过度使用AI，连邮件都不自己写。 / 不自己思考会导致深度分析的能力变差，而且AI偶尔也会说错话，必须靠人来检查。"""
    return _river() + panel(104, 8, 86, 78, smart(128, 60, .8) + wc("邮件", 166, 46, 34)) + person("suhaimi", 84, 197, 1.12, mood="worry", arm="point") + person(NI, 246, 197, 1.12, arm="point", flip=True) + paper(222, 48, 48, 64, "", 5) + cross(214, 40, 8) + lens(232, 58, .9) + at("深度 靠", 222, 48, 36, 38)


def h5_16_4():
    """如果给我一句建议，你会怎么说？ / 别把AI当对手，主动学着用它，同时把自己的专业基础打好。"""
    return _river() + person("suhaimi", 92, 197, 1.2, mood="laugh", arm="point") + smart(172, 132, 1.5) + person(NI, 266, 197, 1.12, arm="wave") + heart(172, 66, 1.1) + wd("词典", 216, 197, 38) + at("对手", 172, 116, 36, 46) + at("果然 前途")


def _career():
    f = path("M-24 14V-4L-12 -12V-4L0 -12V-4L12 -12V14Z", GREY_L, 1.8) + rect(14, -22, 8, 36, GREY, 0, 1.8) + circ(20, -28, 4, WHITE, 1.2) + circ(27, -34, 5, WHITE, 1.2)
    auto = rect(294, 30, 58, 122, GREY, 2, 2) + rect(299, 36, 20, 116, SKYW, 0, 1.4) + rect(333, 36, 14, 116, SKYW, 0, 1.4) + arrow("M325 90H314M319 84L313 90L319 96M329 90H340M335 84L341 90L335 96", 3)
    return room("#E8EEF2", "#D2CFC8") + panel(96, 8, 62, 66, tr(f, 126, 44)), auto


def h5_16_5():
    """你的朋友现在做的是什么工作？为什么想换？ / 他现在做旅游翻译，很多简单的翻译已经被软件代替了。"""
    a, auto = _career()
    return a + auto + window(16, 14, 60, 56) + person("man", 80, 208, 1.12, mood="talk", arm="point", bust=True) + table(8, 172, 154) + laptop(136, 154, 46) + person(NI, 226, 200, 1.12, legs="sit") + rect(194, 182, 64, 8, INDIGO, 3) + say(226, 44, 118, 64, 230, 102, flag(188, 70) + arrow("M222 46H238M230 38L239 46L230 54", 3.8) + smart(262, 52, .72)) \
        + at("软件", 262, 46, 20, 28) + at("自动", 323, 92, 32, 62) + at("工业 产业", 126, 41, 34, 32) + at("事业 就业 离职")


def scales(cx, cy, s=1.0):
    return tr(line("M0 -24V20M-26 -18H26M-14 22H14", 3) + line("M-26 -18L-34 2M-26 -18L-18 2M26 -18L18 2M26 -18L34 2", 1.6) + path("M-36 2H-16Q-18 11 -26 11Q-34 11 -36 2Z", SUN, 1.8) + path("M16 2H36Q34 11 26 11Q18 11 16 2Z", SUN, 1.8), cx, cy, s)


def h5_16_6():
    """你觉得他有哪些优势，是机器很难代替的？ / 他对法律很熟悉，而且跟客户沟通的能力也比较强。"""
    return room("#E8EEF2", "#D2CFC8") + chart(20, 12, 78, 60) + person("man", 80, 208, 1.12, mood="talk", bust=True) + table(8, 172, 154) + laptop(136, 154, 46) + person(NI, 238, 200, 1.12, legs="sit") + rect(206, 182, 64, 8, INDIGO, 3) + say(238, 46, 150, 70, 242, 104, scales(196, 46, .95) + line("M236 18V74", 1.2) + folk(262, 62, 1.3, ORANGE) + folk(296, 62, 1.3, SEAL) + say(279, 26, 28, 15, 279, 36)) \
        + at("趋势", 59, 42, 42, 34) + at("优势", 196, 46, 38, 30) + at("面临 商务")


def h5_16_7():
    """我建议他专门做法律方面的翻译，同时学习怎么检查机器翻译的结果。 / 那他需要补充学习哪些知识？"""
    return room("#E8EEF2", "#D2CFC8") + panel(100, 8, 172, 80, scales(132, 46, .8) + wc("词典", 172, 48, 40) + line("M196 14V82", 1.2) + paper(224, 48, 40, 56, "", 4) + smart(256, 58, .62) + TICK(230, 60, .8)) + person("man", 82, 197, 1.05, mood="happy", arm="point") + person(NI, 246, 197, 1.05, arm="wave") + at("医学 失业 近期")


def h5_16_8():
    """你觉得他需要多长时间准备？ / 他打算用一年的时间，每天晚上学一个半小时，争取明年拿到证书。"""
    return room("#E8EEF2", "#D2CFC8") + window(16, 14, 60, 56) + person("man", 82, 197, 1.12, mood="happy", arm="point") + person(NI, 244, 197, 1.12, arm="cheer") + say(230, 44, 186, 64, 248, 96, day(164, 44, "一年", 40, 40) + clock(208, 44, 18, 7, 30) + arrow("M232 44H248M240 36L249 44L240 52", 3.8) + cert(288, 44, 56)) + at("证书", 288, 44, 34, 26) + at("争取", 248, 130, 48, 64)


def h5_16_p1():
    """她平时很忙，偶尔也去爬山。"""
    p = panel(16, 12, 118, 82, unseen(lambda: person("liuxiaolu", 60, 114, .84, bust=True, mood="worry")) + rect(22, 78, 106, 10, WOOD, 1, 1.4) + screen(100, 79, 40))
    return outside(SUNNY, GRASS) + path("M150 150L250 40L380 170H150Z", "#8FA777", 2.2) + area(-4, 150, 368, 60, GRASS) + line("M0 150H360", 1.6) + p + person("liuxiaolu", 226, 197, 1.2, arm="cheer", mood="laugh") + sun(322, 34, 12)


def h5_16_p2():
    """他再次参加比赛，这次是第一。"""
    pod = lambda x, h, c, t, k: rect(x - 28, 197 - h, 56, h + 6, c, 1, 2) + sign(t, x, 197 - h + 20, 18, k)
    return room("#EDF0EA") + lantern(40) + lantern(320) + pod(118, 24, WOOD, "二", WHITE) + pod(174, 42, "#EBD2AE", "一", SEAL) + pod(230, 18, WOOD, "三", WHITE) + person("suhaimi", 174, 155, .98, arm="cheer", mood="laugh") + panel(256, 58, 88, 62, unseen(lambda: person("suhaimi", 300, 134, .7, mood="cry", bust=True)))


def h5_16_p3():
    """我们再次见面了！"""
    return outside(SUNNY, "#E3DACB") + building(8, 150, 86, 96, "车站", "#E7D8C2", JADE) + fast_train(360, 150, .5) + person("wangdan", 142, 197, 1.2, arm="cheer", mood="laugh") + person("aina", 230, 197, 1.2, arm="cheer", mood="laugh") + suitcase(280, 197, 1.6) + heart(186, 58, 1.2)


# ---------------------------------------------------------------- 17 Tetangga merenovasi
def hammer(cx, cy, s=1.0, rot=0):
    return tr(line("M0 0V30", 6, WOOD_D) + rect(-14, -12, 28, 14, GREY, 2, 1.8), cx, cy, s, rot=rot)


def _stairs():
    return room("#EFEAE2", "#CDC3B4")


def bang(cx, cy, s=1.0):
    return tr(line("M-20 -8l-11 -5M-20 6l-12 4M20 -8l11 -5M20 6l12 4M0 -18v-11", 3.2, SEAL), cx, cy, s)


def h5_17_1():
    """物业说我们家装修吵到你们了？ / 这几天中午十二点到两点还在敲墙，我室友在家办公，没法休息。"""
    wall = rect(16, 40, 60, 112, "#D9A98A", 1, 2) + "".join(line(f"M16 {54 + i * 14}H76", 1.4) for i in range(7)) + "".join(line(f"M{26 + (i % 2) * 14} {40 + i * 14}v14M{54 + (i % 2) * 14} {40 + i * 14}v14", 1.4) for i in range(8))
    return _stairs() + wall + hammer(96, 76, .9, 60) + bang(76, 76, .8) + person("man", 130, 197, 1.12, mood="worry") + person(NI, 238, 197, 1.12, arm="wave") + say(246, 44, 158, 64, 242, 96, clock(188, 44, 19, 12) + arrow("M212 44H226M219 36L227 44L219 52", 3.4) + clock(250, 44, 19, 2) + hammer(296, 34, .66, 30) + bang(296, 38, .5)) \
        + at("墙 装修", 46, 96, 34, 58) + at("吵 响声", 82, 74, 32) + at("物业")


def h5_17_2():
    """我跟工人说过中午要停，没想到他们为了快一点忘了。 / 要是能按小区规定的时间，我们就都能理解，否则我室友真的没法工作。"""
    pic = panel(196, 8, 146, 78, unseen(lambda: person(SM, 246, 114, .9, mood="worry", bust=True)) + rect(202, 74, 134, 8, WOOD, 1, 1.4) + laptop(296, 75, 42) + bang(246, 30, .5))
    return _stairs() + pic + person("man", 88, 197, 1.12, mood="worry", arm="point") + person(NI, 256, 197, 1.05, arm="wave") + clock(152, 42, 24, 12)


def h5_17_3():
    """拆墙的阶段大概还要持续三天，我马上在门上贴个时间表，让工人遵守。"""
    dr = porch(200, 82)
    return _stairs() + dr + rect(212, 74, 52, 44, WHITE, 1, 2) + sign("12-14", 238, 92, 13, INK) + hammer(230, 98, .36, 20) + cross(248, 106, 6) + day(144, 38, "三天", 48, 46, on=True) + person("man", 142, 197, 1.12, arm="point", mood="talk") + person(NI, 316, 197, 1.12) + at("持续", 144, 38, 32) + at("遵守", 238, 96, 34, 28) + at("拆")


def h5_17_4():
    """等我们搬进来，一定请你们来家里喝茶。 / 祝您装修顺利，早一点搬进新家！"""
    return _stairs() + window(16, 14, 60, 56) + person("man", 108, 197, 1.12, arm="point", mood="laugh") + say(118, 42, 78, 56, 112, 92, wc("茶", 118, 42, 44)) + person(NI, 238, 197, 1.12, arm="wave") + say(246, 42, 90, 56, 242, 92, wc("家", 236, 42, 42) + star(270, 32, .7)) + big_phone(174, 112, 28, wc("电话", 174, 112, 18))


def h5_17_5():
    """我是住二楼的。我妈妈中午根本没法休息。 / 特别是中午。我室友在家办公，开会的时候也很吵。"""
    return _stairs() + rect(16, 12, 58, 30, INDIGO, 3) + sign("二楼", 45, 34, 20) + person("woman", 96, 197, 1.12, mood="worry", arm="point") + say(118, 44, 96, 62, 104, 94, unseen(lambda: person("gma", 104, 92, .74, mood="worry", bust=True)) + bang(142, 46, .5)) + person(NI, 246, 197, 1.12, arm="wave") + say(252, 44, 108, 62, 248, 94, person(SM, 236, 92, .74, mood="worry", bust=True) + laptop(280, 70, 34)) \
        + at("闹", 142, 46, 24)


def h5_17_6():
    """这个星期已经是第三次了。你觉得我们该怎么办？ / 我们可以请邻居们一起签名，跟物业反映。"""
    sheet = rect(156, 10, 76, 96, WHITE, 3, 2) + sign("签名", 194, 32, 17, INK) + "".join(line(f"M166 {48 + i * 14}q6 -8 11 0t11 -1t11 0", 2.2, c) for i, c in enumerate((INDIGO, SEAL, JADE, PURPLE))) + tr(wd("笔", 0, 0, 28), 226, 104)
    return _stairs() + sheet + person("woman", 100, 197, 1.12, arm="point", mood="talk") + person(NI, 278, 197, 1.12, arm="point", flip=True) + at("签名", 194, 64, 42, 52) + at("反映 市民")


def h5_17_7():
    """说话也要注意方式，毕竟以后都是邻居。 / 我们先表示理解，再说明我们的困难，好好说，不生气。"""
    return _stairs() + window(16, 14, 60, 56) + person("woman", 92, 197, 1.12, mood="happy", arm="wave") + person(NI, 238, 197, 1.12, arm="wave") + say(230, 44, 158, 64, 242, 96, smiley(180, 44, 19) + arrow("M206 44H222M214 36L223 44L214 52", 3.8) + wc("邻居", 262, 44, 62)) + at("毕竟", 262, 44, 38, 30)


def h5_17_8():
    """楼梯中间的位置放了很多装修的东西，挡住了路。 / 否则晚上回来看不见，很容易出事。"""
    st = path("M180 200V176H212V152H244V128H276V104H308V80H364V204Z", "#B9AE9C", 2.2)
    return area(-4, -4, 368, 158, "#5E5A72") + area(-4, 150, 368, 60, "#6F6A7E") + line("M0 150H360", 1.6) + rect(20, 16, 54, 50, WOOD_D, 2) + rect(25, 21, 44, 40, "#2F3E66", 1, 1.2) + moon(48, 40, 9) + st + carton(228, 152, .72) + carton(262, 128, .66) + tr(hammer(0, 0, .8, 70), 208, 160) + person("woman", 84, 197, 1.12, mood="worry", arm="point") + person(NI, 148, 197, 1.12, arm="point") + at("挡", 238, 118, 52, 46) + at("黑", 48, 42, 34, 32)


def h5_17_p1():
    """要是红灯就停，否则很危险。"""
    tl = rect(248, 20, 34, 84, INK, 6, 2) + circ(265, 36, 10, SEAL, 1.4) + circ(265, 62, 10, "#5C5450", 1.4) + circ(265, 88, 10, "#5C5450", 1.4) + line("M265 104V152", 5, GREY)
    return outside(SUNNY, "#8E8C8A") + area(-4, 150, 210, 60, WALK) + line("M206 150V204", 1.6) + "".join(rect(222 + i * 24, 158, 13, 40, WHITE, 0, .01) for i in range(6)) + tl + person("mom", 104, 197, 1.2, arm="point", mood="talk") + person("boy", 172, 197, 1.6, mood="happy") + cab(330, 152, 74, INDIGO)


def h5_17_p2():
    """要是下雨就在家玩，否则去公园。"""
    a = panel(16, 14, 150, 92, window(28, 24, 48, 44, "rain") + wc("游戏", 122, 58, 56))
    b = panel(194, 14, 150, 92, wc("公园", 268, 60, 84))
    return room("#F6EBDD") + a + b + person("dad", 142, 197, .9, arm="point", mood="talk") + person("girl", 214, 197, 1.35, arm="cheer", mood="laugh")


def h5_17_p3():
    """要是困了就早点睡，否则明天没精神。"""
    return room("#E4E3EE", "#C8C2C4") + window(16, 14, 60, 58, "night") + clock(124, 42, 24, 1) + person("aina", 132, 212, 1.2, mood="sleep", bust=True) + table(60, 250, 156) + screen(206, 156, 70) + line("M172 64h11l-11 12h11M188 48h14l-14 15h14", 3, INDIGO) + person("wangdan", 304, 197, 1.12, arm="wave", mood="talk", flip=True) + wd("咖啡", 90, 156, 28)


# ---------------------------------------------------------------- 18 Presentasi ke investor
def _pitch():
    return room("#EAF0F5", "#D0D3D8")


def h5_18_1():
    """网上已经有好几个大品牌在做旅游了，你们的优势在哪里？ / 我们只做本地的小团，每个团不超过八个人，带客人吃特色小吃、逛夜市。"""
    sl = rect(104, 6, 192, 90, INK, 4, 2) + rect(110, 12, 180, 78, WHITE, 1, 1) + "".join(folk(124 + i * 13, 44, .72, (SEAL, INDIGO, JADE, OCHRE)[i % 4]) for i in range(4)) + "".join(folk(124 + i * 13, 74, .72, (PURPLE, ORANGE, SEAL, INDIGO)[i % 4]) for i in range(4)) + line("M182 16V86", 1.2) + rect(190, 16, 94, 70, "#2F3E66", 2, 1.2) + "".join(tr(path("M-12 0H12L9 -9H-9Z", c, 1.4) + rect(-10, 0, 20, 12, "#FBEFCB", 0, 1.2), x, 44) for x, c in ((208, SEAL), (238, SUN), (268, JADE))) + wc("饺子", 212, 72, 22) + wc("面条", 238, 70, 20) + wc("冰激凌", 266, 70, 20)
    return _pitch() + sl + person("man", 50, 208, 1.12, mood="talk", bust=True) + table(4, 100, 154) + rect(68, 146, 22, 8, WHITE, 1, 1.4) + person(NI, 238, 197, 1.0, arm="point", flip=True) + person("suhaimi", 318, 197, 1.05, mood="happy", arm="wave") \
        + at("团 配", 144, 52, 38, 38) + at("夜市 特色", 237, 50, 52, 38) + at("甜品", 266, 70, 17) + at("本地 品质") + at("企业 品牌") + at("名片", 79, 150, 18, 12)


def h5_18_2():
    """前面大概要投入二十万，你预计多久能把成本收回来？ / 只要每个月有三百位客人，大概十个月左右就能收回来。"""
    return _pitch() + person("man", 74, 208, 1.12, mood="talk", arm="point", bust=True) + table(8, 168, 154) + tag("二十万", 74, 34, 23) + person(NI, 226, 197, 1.12, arm="wave") + person("suhaimi", 318, 197, 1.05, mood="happy") + say(230, 44, 152, 64, 230, 96, columns(168, 66, 60, 42, (.2, .4, .6, .8, 1)) + day(270, 44, "十个月", 52, 40)) + at("预计 现实", 270, 44, 34, 28)


def h5_18_3():
    """如果初期客人没有想的那么多，你们有什么应对的方案？ / 我们留了三个月的资金，同时跟附近的酒店合作。"""
    return _pitch() + person("man", 74, 208, 1.12, mood="talk", bust=True) + table(8, 168, 154) + "".join(folk(48 + i * 26, 60, 1.2, c) for i, c in enumerate((SEAL, GREY_L, GREY_L))) + sign("？", 128, 62, 26, SEAL) + person(NI, 226, 197, 1.12, arm="point", flip=True) + person("suhaimi", 318, 197, 1.05, mood="happy") + say(232, 44, 160, 66, 230, 96, jar(172, 70, .95, 6) + sign("3个月", 208, 51, 14, INK) + line("M232 18V70", 1.2) + shake(262, 50, ORANGE, INDIGO, .56) + wc("宾馆", 296, 44, 34)) \
        + at("初期", 74, 48, 44, 24) + at("应对", 234, 46, 78, 34) + at("商业 买卖")


def h5_18_4():
    """下一步我们一起去观察两个团，看看客人满不满意？ / 完全赞成！明天早上八点正好有一个小团出发！"""
    return outside(SUNNY, "#E3DACB") + building(8, 150, 70, 96, "饺子", "#F6EFE6", SEAL) + building(286, 150, 66, 82, "", "#E3ECF5", INDIGO) + clock(180, 36, 22, 8) + person("man", 112, 197, 1.12, mood="happy") + lens(142, 108, 1.0) + person("suhaimi", 214, 197, 1.12, arm="wave", mood="laugh") + flag(240, 106) + "".join(folk(270 + i * 22, 184, 1.5, c) for i, c in enumerate((SEAL, JADE, PURPLE, OCHRE))) + at("观察", 126, 112, 42, 34) + at("赞成 实现") + at("齐", 302, 172, 48, 26) \
        + at("开业 营业")


def h5_18_5():
    """你想做一个二手书的网上平台。你的用户是谁？ / 我们的用户主要是二十五到三十五岁的年轻人。"""
    shop = rect(134, 38, 52, 60, "#FBEFCB", 2, 1.2) + "".join(rect(140 + (i % 2) * 22, 44 + (i // 2) * 26, 17, 20, c, 1, 1.4) for i, c in enumerate((SEAL, INDIGO, JADE, OCHRE)))
    return _pitch() + big_phone(160, 66, 62, shop) + person("man", 78, 208, 1.12, mood="talk", arm="point", bust=True) + table(8, 128, 154) + person(NI, 246, 197, 1.12, arm="wave") + say(268, 42, 122, 60, 250, 94, folk(234, 54, 1.3, SEAL) + folk(262, 54, 1.3, INDIGO) + sign("25-35", 304, 50, 14, INK)) + at("二手", 160, 68, 32, 36) + at("用户", 248, 42, 30, 26) + at("创业 用品")


def h5_18_6():
    """市场上已经有不少类似的平台了，有什么不同？ / 我们只做本地市场，最快两个小时送到。"""
    sc = path("M-24 6H12L20 -16H28M-24 6Q-26 -8 -10 -8H4", "none", 3.4) + circ(-18, 12, 7, INK, 1) + circ(18, 12, 7, INK, 1) + rect(-26, -26, 20, 18, SEAL, 2, 1.8)
    ph = lambda x: rect(x - 12, 20, 24, 42, INK, 4, 1.4) + rect(x - 9, 25, 18, 32, SKYW, 1, 1)
    return _pitch() + ph(48) + ph(80) + ph(112) + person("man", 78, 208, 1.12, mood="talk", bust=True) + table(8, 160, 154) + person(NI, 238, 197, 1.12, arm="wave") + say(240, 44, 142, 64, 242, 96, tr(sc, 206, 48, .95) + clock(262, 44, 19, 2) + wc("书", 296, 46, 24)) + at("类似", 80, 41, 52, 28)


def h5_18_7():
    """你需要多少钱？打算怎么用？ / 我们需要五十万，一半用来开发系统，剩下的用来做推广和请人。"""
    r = circ(212, 46, 30, INDIGO, 2) + path("M212 46V16A30 30 0 0 1 212 76Z", SUN, 1.8) + path("M212 46L212 76A30 30 0 0 0 238 61Z", SEAL, 1.8) + gear(197, 46, 8)
    hn = tr(path("M-14 -6L12 -18V18L-14 6Z", SEAL, 2) + rect(-24, -6, 10, 12, WHITE, 2, 1.8), 270, 34, .8) + folk(270, 70, 1.0, JADE)
    return _pitch() + tag("五十万", 78, 36, 24) + person("man", 78, 208, 1.12, mood="talk", arm="point", bust=True) + table(8, 160, 154) + panel(166, 8, 132, 80, r + hn) + person(NI, 236, 197, 1.0, arm="wave") + at("开发", 197, 46, 20, 30) + at("推广", 268, 34, 22, 20)


def h5_18_8():
    """如果一年以后还没有赚钱，你打算怎么办？ / 先找出哪个环节出了问题，及时调整方向，同时控制成本。"""
    ln = "".join(rect(176 + i * 30, 34, 24, 18, WHITE if i != 2 else SEAL, 9, 3) for i in range(4)) + cross(248, 43, 9)
    return _pitch() + person("man", 78, 208, 1.12, mood="talk", bust=True) + table(8, 160, 154) + chart(36, 12, 84, 60, False) + person(NI, 236, 197, 1.12, arm="point", flip=True) + say(236, 44, 152, 66, 240, 96, ln) + lens(248, 60, .75) + at("环节", 236, 43, 64, 18) + at("调整 成本 生存")


def h5_18_p1():
    """跟大狗相比，这只狗很小。"""
    return outside(SUNNY, GRASS) + tree(34, 152, 1.0) + wd("狗", 262, 197, 128) + wd("狗", 180, 197, 46) + person("girl", 108, 197, 1.7, arm="point", mood="laugh") + at("宠物", 180, 174, 32, 30)


def h5_18_p2():
    """跟昨天相比，今天冷多了。"""
    a = area(-4, -4, 188, 154, SUNNY) + area(-4, 150, 188, 60, GRASS) + line("M0 150H180", 1.6) + day(42, 36, "昨天", 46, 42) + sun(142, 38, 12)
    b = area(180, -4, 190, 154, "#C6D3DE") + area(180, 150, 190, 60, WHITE) + line("M180 150H360", 1.6) + day(222, 36, "今天", 46, 42, on=True) + flakes(262, 20, 350, 140, 22)
    return halves(a, b) + person("teenb", 98, 197, 1.3, arm="cheer", mood="laugh") + person("teenb", 278, 197, 1.3, mood="worry", arm="hold") + tr(path("M-15 -4Q0 6 15 -4L13 5Q0 13 -13 5Z", SEAL, 1.8) + rect(4, 2, 8, 22, SEAL, 2, 1.8), 278, 126)


def h5_18_p3():
    """跟飞机相比，火车便宜多了。"""
    return outside(SUNNY, "#D9D1C7") + wd("飞机", 96, 80, 92) + tag("1200", 96, 104, 20) + fast_train(352, 104, .66) + tag("300", 262, 126, 22) + person("wangdan", 166, 197, 1.12, arm="point", mood="happy") + suitcase(208, 197, 1.5)


# ---------------------------------------------------------------- 19 Kantor hemat energi
def cup(cx, base, s=1.0, straw=True):
    return tr((line("M3 -22L8 -38", 2.8, SEAL) if straw else "") + path("M-10 -24H10L7 0H-7Z", "#E8F2F8", 1.8) + rect(-12, -27, 24, 5, WHITE, 1, 1.5), cx, base, s)


def _pantry5():
    return room("#EEF1EA", "#D5CDBD") + rect(14, 10, 72, 30, JADE, 3) + sign("茶水间", 50, 32, 19)


def h5_19_1():
    """茶水间每天要用掉几百个一次性塑料杯和吸管。 / 可以给每位员工发一个自己的杯子，逐步减少一次性杯子。"""
    heap = "".join(cup(x, y, .95) for x, y in ((140, 154), (164, 154), (188, 154), (152, 126), (176, 126)))
    return _pantry5() + boss(72, 197, 1.05, arm="point", mood="worry") + heap + table(116, 214, 154) + person(NI, 252, 197, 1.12, arm="wave") + say(266, 42, 112, 58, 254, 92, cup(230, 60, .9, False) + arrow("M246 44H262M254 36L263 44L254 52", 3.8) + mug(286, 60, 26, "#CFE8D6")) + at("一次性", 164, 134, 44, 38) + at("吸管", 184, 104, 16, 18) + at("员工 推动 逐步")


def h5_19_2():
    """外卖的包装和筷子浪费，有什么好办法？ / 可以配一个小型的洗碗设施，鼓励大家用自己的筷子。"""
    ds = rect(166, 96, 62, 58, WHITE, 3, 2.2) + rect(172, 102, 50, 9, GREY_L, 2, 1.4) + circ(197, 132, 16, SKYW, 2) + wc("碗", 197, 133, 20)
    pack = tr(path("M-24 -20H24L18 0H-18Z", WHITE, 2) + rect(-27, -26, 54, 8, GREY_L, 2, 1.8), 126, 60, .9) + line("M150 60L176 36M156 64L182 40", 3, WOOD_D) + cross(150, 48, 15)
    return _pantry5() + pack + boss(78, 197, 1.05, mood="talk", arm="point") + ds + person(NI, 272, 197, 1.12, arm="point", flip=True) + say(278, 42, 80, 56, 276, 92, wc("筷子", 278, 42, 44) + TICK(302, 54, .7)) + at("设施 小型", 197, 124, 38, 36) + at("包装", 126, 48, 32, 22)


def h5_19_3():
    """怎么让大家坚持下去？ / 每个月在电梯口公布公司少用了多少个塑料杯，让大家看到自己的行动带来的成果。"""
    lf = rect(216, 30, 78, 122, GREY, 2, 2) + rect(222, 36, 32, 116, "#DAD6D0", 0, 1.6) + rect(256, 36, 32, 116, "#DAD6D0", 0, 1.6) + rect(236, 14, 38, 13, INK, 2, 1) + sign("8", 255, 25, 11, "#F2B632")
    bd = rect(122, 22, 78, 72, "#FBEFCB", 3, 2) + cup(142, 58, .8) + arrow("M160 34V54M152 46L160 55L168 46", 3.6) + sign("-300", 161, 84, 20, SEAL)
    return room("#E8EEF2", "#CFC9C0") + lf + bd + boss(80, 197, 1.12, mood="talk", arm="point") + person(NI, 316, 197, 1.12, arm="point", flip=True) + at("公布 行动", 161, 58, 48, 46)


def h5_19_4():
    """你愿意加入负责的小组吗？ / 当然愿意，我也想为环保出一份力，随时拉我进群就行！"""
    grp = "".join(folk(140 + i * 13, 62, .72, c) for i, c in enumerate((SEAL, INDIGO, JADE))) + sign("+", 153, 88, 20, SEAL)
    return room("#E8EEF2", "#CFC9C0") + window(16, 14, 60, 56) + big_phone(153, 68, 54, grp) + boss(94, 197, 1.12, arm="point", mood="laugh") + person("liuxiaolu", 212, 197, 1.05, arm="wave", mood="happy") + person(NI, 290, 197, 1.12, arm="cheer") + at("力")


def light_(cx, y=0, on=True):
    return line(f"M{cx} {y}V{y + 16}", 2.4) + path(f"M{cx - 15} {y + 30}Q{cx - 13} {y + 16} {cx} {y + 16}Q{cx + 13} {y + 16} {cx + 15} {y + 30}Z", INK, 1.6) + circ(cx, y + 31, 6, SUN if on else GREY_L, 1.4) + (line(f"M{cx - 16} {y + 38}l-6 7M{cx} {y + 41}v9M{cx + 16} {y + 38}l6 7", 2.4, SUN) if on else "")


def h5_19_5():
    """这个月公司的电费比上个月多了三千块。 / 很多人下班以后不关电脑和空调，这样浪费了很多电。"""
    return room("#D9DCEA", "#BFBCC4") + window(16, 14, 60, 58, "night") + bolt(110, 40, 1.8) + sign("+3000", 154, 50, 22, SEAL) + light_(228) + light_(322) + ac(278, 78, .8) + boss(86, 197, 1.12, mood="worry", arm="point") + person(NI, 186, 197, 1.12, arm="point") + table(232, 354, 156) + screen(268, 156, 52) + screen(326, 156, 52)


def ac(cx, cy, s=1.0):
    return tr(rect(-32, -11, 64, 22, WHITE, 4, 2) + line("M-26 5H26", 2) + dot(24, -4, 2, JADE) + line("M-16 16q4 6 0 12M0 16q4 6 0 12M16 16q4 6 0 12", 2, WATER), cx, cy, s)


def h5_19_6():
    """我们怎么让大家养成随手关电的习惯？ / 可以在每个门口贴一张纸提醒大家。"""
    dr = rect(208, 30, 70, 122, WOOD_D, 2) + rect(215, 37, 56, 115, "#F4EBDD", 1, 1.4)
    return room("#E8EEF2", "#CFC9C0") + window(16, 14, 60, 56) + dr + rect(158, 46, 40, 56, SUN, 1, 2) + tr(light_(0, 0, False), 178, 50, .9) + cross(178, 78, 9) + rect(292, 78, 16, 26, WHITE, 2, 1.8) + rect(296, 84, 8, 13, GREY_L, 1, 1.2) + boss(96, 197, 1.12, mood="talk", arm="point") + person(NI, 248, 197, 1.12, arm="point") + at("贴", 178, 74, 28, 36) + at("随手", 296, 92, 22, 22)


def h5_19_7():
    """夏天空调开得太低，有人觉得冷，有人觉得热，怎么办？ / 我建议把空调统一设置在二十六度。"""
    return room("#E8EEF2", "#CFC9C0") + ac(66, 30, 1.2) + boss(74, 197, 1.05, mood="talk", arm="point") + panel(116, 10, 92, 64, thermo(136, 42, .72) + sign("26度", 178, 50, 22, INDIGO)) + person(NI, 206, 197, 1.05, arm="wave") + person("liuxiaolu", 296, 197, 1.12, mood="happy", arm="point") + wd("大衣", 336, 122, 34) + at("度 统一", 178, 43, 32, 20)


def h5_19_8():
    """月底比较一下电费。你愿意帮忙统计数据吗？ / 我每周记录一次用电情况，月底做一个对比。"""
    return room("#E8EEF2", "#CFC9C0") + window(16, 14, 60, 56) + panel(100, 8, 176, 80, columns(114, 74, 62, 50, (1, .9, .95), (GREY,)) + line("M188 14V82", 1.2) + columns(200, 74, 62, 50, (.7, .6, .5), (JADE,)) + bolt(146, 22, .6) + bolt(252, 26, .6)) + boss(82, 197, 1.05, arm="point", mood="happy") + person(NI, 236, 197, 1.05, arm="point", flip=True) + at("对比 统计", 188, 48, 90, 42) + at("执行 措施")


def h5_19_p1():
    """看到小猫，他们笑起来了。"""
    return room("#F6EBDD", "#E0CBA8") + window(18, 14, 60, 58) + table(138, 224, 156) + wd("猫", 180, 156, 62) + tr(path("M-11 0L0 -16L11 0Z", SEAL, 1.6), 180, 98) + person("wangdan", 84, 197, 1.2, mood="laugh", arm="point") + person("aina", 280, 197, 1.2, mood="laugh", arm="cheer")


def h5_19_p2():
    """天慢慢黑下来了。"""
    g = area(-4, -4, 126, 158, "#F6D7A8") + area(120, -4, 122, 158, "#C98E7C") + area(240, -4, 130, 158, "#2F3E66")
    return g + area(-4, 150, 368, 60, "#7E8A78") + line("M0 150H360", 1.6) + sun(58, 44, 13) + circ(180, 118, 20, ORANGE, 1.8) + area(121, 126, 118, 25, "#B27B6E") + line("M121 126H239", 1.2) + moon(300, 44, 13) + "".join(circ(x, y, 1.8, WHITE, .01) for x, y in ((262, 34), (336, 70), (270, 88), (326, 24))) + building(10, 150, 60, 60, "", "#F3E3C9", SEAL) + building(286, 150, 60, 60, "", "#4C5A80", INDIGO) + person("gpa", 118, 197, 1.15, mood="smile", arm="point")


def h5_19_p3():
    """再难，也要坚持下去！"""
    st = path("M120 204V178H164V152H208V126H252V100H296V74H364V204Z", "#C9BFB0", 2.2)
    return outside(SUNNY, GRASS) + st + line("M332 74V32", 3) + path("M332 32H356L349 41L356 50H332Z", SEAL, 1.8) + tr(person("suhaimi", 0, 0, 1.12, legs="walk", arm="point", mood="worry"), 186, 152) + "".join(tr(path("M0 -8Q-6 2 0 5Q6 2 0 -8Z", WATER, 1.6), x, y, 1.2) for x, y in ((154, 46), (144, 62), (218, 50))) + person("liuxiaolu", 70, 197, 1.12, arm="cheer", mood="laugh")


# ---------------------------------------------------------------- 20 Kelas dua bahasa
def _bilingual():
    return room("#F4EFE2", "#DCCBA8") + board(16, 10, 96, 56, "", 20) + sign("你好", 42, 46, 18, WHITE) + sign("Hi", 88, 45, 21, SUN)


def h5_20_1():
    """这么小学两种语言，孩子会不会弄错？ / 刚开始偶尔会搞错一两个词，这很正常。"""
    return _bilingual() + person("aina", 92, 197, 1.12, mood="talk", arm="point") + person("boy", 170, 197, 1.6, mood="talk", arm="wave") + say(176, 60, 76, 50, 172, 98, wc("狗", 160, 60, 32) + sign("猫？", 194, 67, 17, SEAL)) + person(NI, 268, 197, 1.12, arm="wave") + at("搞 对象", 176, 60, 40, 26) + at("词汇 发音", 62, 40, 50, 28)


def h5_20_2():
    """在家怎么给孩子创造语言环境最有效？ / 每天睡前陪孩子读一会儿双语的书、听听儿歌。"""
    pic = say(240, 48, 180, 82, 262, 104, rect(158, 14, 164, 68, "#3E4266", 6, 1.2) + moon(308, 28, 6) + unseen(lambda: person("mom", 196, 96, .82, mood="happy", bust=True) + person("girl", 262, 94, 1.1, mood="happy", bust=True)) + wd("书", 228, 74, 30) + rect(158, 72, 164, 10, PURPLE, 2, 1.2) + notes(290, 46, .5))
    return _bilingual() + person("aina", 92, 197, 1.12, mood="talk", arm="point") + person(NI, 262, 197, 1.05, arm="wave") + pic + at("儿女 子女", 262, 56, 26, 30) + at("进步")


def h5_20_3():
    """如果孩子过一段时间觉得难，不想开口了，家长应该怎么办？ / 千万不要让孩子硬背单词，可以把学习变成游戏。"""
    cards = "".join(tr(rect(-13, -17, 26, 34, WHITE, 3, 1.8) + b, x, y, 1, rot=a) for x, y, a, b in ((196, 152 - 14, -8, wc("狗", 0, 0, 20)), (222, 138, 2, wc("鱼", 0, 0, 20)), (248, 140, 9, wc("苹果", 0, 0, 18))))
    return _bilingual() + panel(130, 8, 132, 66, pile(156, 64, 6, 32) + cross(156, 38, 15) + arrow("M184 40H202M193 31L203 40L193 49", 4) + wc("电视", 234, 40, 48) + wc("猫", 234, 38, 18)) + person("aina", 88, 197, 1.05, mood="talk", arm="point") + person("girl", 158, 197, 1.5, mood="laugh", arm="cheer") + table(174, 270, 156) + cards + person(NI, 306, 197, 1.12, arm="point", flip=True) \
        + at("动画", 234, 40, 28) + at("硬", 156, 40, 24, 28) + at("好奇", 158, 160, 34, 40)


def h5_20_4():
    """周末能不能把你常读的几本书带来，借给家长们看看？ / 我把书单也整理好，周末带几本最受欢迎的过来。"""
    cols = (SEAL, INDIGO, JADE, OCHRE)
    pl = "".join(rect(176 + (i * 5 % 6) - 3, 154 - (i + 1) * 13, 58, 13, c, 2, 1.8) for i, c in enumerate(cols))
    return _bilingual() + day(146, 38, "周末", 48, 44, on=True) + person("aina", 100, 197, 1.12, mood="laugh", arm="wave") + table(162, 250, 154) + pl + paper(232, 52, 46, 62, "书单", 4) + person(NI, 296, 197, 1.12, arm="point", flip=True) + at("单", 232, 52, 32, 36)


def _kinder():
    s = "".join(circ(28 + i * 26, 16, 8, c, 1.6) for i, c in enumerate((SEAL, SUN, JADE, INDIGO)))
    return room("#FBF0DC", "#DDCBAA") + rect(12, 30, 96, 32, ORANGE, 4) + sign("幼儿园", 60, 53, 22) + s


def h5_20_5():
    """孩子来幼儿园一个月了，他在家有什么变化吗？ / 他回家会唱幼儿园教的歌，不过最近早上总是不愿意来，一到门口就哭。"""
    return _kinder() + person("teacher", 84, 197, 1.12, mood="talk", arm="point") + person(NI, 232, 197, 1.12, arm="wave") + say(232, 44, 154, 66, 236, 96, notes(180, 42, .9) + arrow("M202 44H216M208 36L217 44L208 52", 3.6) + rect(230, 18, 34, 54, WOOD_D, 1, 1.6) + rect(234, 22, 26, 50, "#FBF0DC", 0, 1) + unseen(lambda: person("boy", 284, 74, .74, mood="cry"))) + at("幼儿园", 60, 46, 54, 20)


def h5_20_6():
    """他就是不太愿意跟别的小朋友一起玩。 / 他可能还不习惯和别人分享玩具。"""
    toy = rect(150, 178, 18, 18, SEAL, 2, 1.8) + rect(170, 178, 18, 18, INDIGO, 2, 1.8) + rect(160, 159, 18, 18, SUN, 2, 1.8)
    return _kinder() + person("teacher", 62, 197, 1.05, mood="talk", arm="point") + person("boy", 126, 197, 1.5, mood="worry") + toy + "".join(folk(224 + i * 26, 142, 1.3, c) for i, c in enumerate((PINK, SKYW, "#CFE3C2"))) + person(NI, 318, 197, 1.12, arm="point", flip=True) + at("玩具", 169, 178, 26, 26) + at("分享", 146, 164, 48, 38)


def h5_20_7():
    """在家多带他去公园，跟别的孩子接触。 / 我会转告他爸爸，周末多带他去公园。"""
    return _kinder() + person("teacher", 84, 197, 1.12, mood="happy", arm="point") + person(NI, 240, 197, 1.12, arm="wave") + say(230, 48, 194, 78, 244, 104, tr(tree(0, 0, .72), 156, 80) + unseen(lambda: person("boy", 190, 82, .82, mood="laugh", arm="wave") + person("girl", 222, 82, .82, mood="laugh", arm="wave", flip=True)) + tr(BALL, 206, 78, .42) + line("M246 18V78", 1.2) + unseen(lambda: person("zhengximo", 286, 104, .88, mood="happy", bust=True))) \
        + at("接触", 206, 58, 36, 30) + at("转告", 286, 54, 28, 34)


def h5_20_8():
    """下个月幼儿园有运动会，需要家长参加，他爸爸有时间吗？ / 我回去就问他爸爸。请提前告诉我们具体时间。"""
    return halves(area(-4, -4, 230, 158, "#FBF0DC") + area(-4, 150, 230, 60, "#DDCBAA") + line("M0 150H220", 1.6), work(218, 150), 220) + rect(12, 12, 96, 34, ORANGE, 4) + sign("运动会", 60, 37, 24) + wc("跑步", 142, 34, 48) + person("teacher", 68, 197, 1.12, mood="happy", arm="point") + person(NI, 168, 197, 1.12, arm="phone") + held(NI, 168) + person("zhengximo", 288, 197, 1.12, arm="phone", mood="laugh") + held("zhengximo", 288) + day(256, 36, "?日", 44, 42) + at("具体", 256, 36, 30)


def h5_20_p1():
    """他终于爬上这座山了！"""
    m = path("M-20 204L180 92L380 204Z", "#8FA777", 2.2)
    return outside("#CFE3F1", "#B9CBA4") + path("M200 150L290 66L372 150Z", "#A9B98A", 1.8) + cloud(66, 50, 1.0) + cloud(300, 36, .9) + m + line("M222 116V56", 3) + path("M222 56H250L242 66L250 76H222Z", SEAL, 1.8) + person("wangdan", 176, 118, .98, arm="cheer", mood="laugh")


def h5_20_p2():
    """千万别碰，很热！"""
    stove = rect(206, 104, 120, 50, GREY_L, 3, 2) + rect(218, 116, 96, 30, INK, 2, 1.4) + path("M238 98Q238 74 266 74Q294 74 294 98V104H238Z", SEAL, 2) + line("M294 84Q308 80 310 92", 4.4) + rect(260, 68, 12, 7, INK, 2, 1) + "".join(line(f"M{x} 62q7 -9 0 -18", 3, GREY) for x in (252, 268, 284))
    return room("#FBEEDC", "#E0CBA8") + window(18, 14, 58, 56) + stove + person("mom", 98, 197, 1.2, arm="wave", mood="worry") + person("boy", 172, 197, 1.6, arm="point", mood="happy") + forbid(196, 78, 15)


def h5_20_p3():
    """下雨了，我们只好在家玩。"""
    return room("#F6EBDD", "#E0CBA8") + window(26, 14, 120, 84, "rain") + person("aina", 196, 208, 1.2, mood="happy", arm="point", bust=True) + person("suhaimi", 298, 208, 1.2, mood="laugh", bust=True) + table(150, 344, 156) + rect(222, 138, 52, 18, "#FBEFCB", 2, 2) + "".join(circ(232 + i * 11, 134, 4.4, c, 1.3) for i, c in enumerate((SEAL, INDIGO, JADE, SUN))) + huhu(84, 196, 1.5)
