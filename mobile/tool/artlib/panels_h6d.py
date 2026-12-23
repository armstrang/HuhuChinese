"""HSK 6, chapters 16 to 20: limited sneakers, the empty lot, from office to bakery, the university lab, between two
cultures (see panels_h6a.py)"""

from .sets6 import *  # noqa: F401,F403
from .panels_h6b import design  # noqa: F401


# ---------------------------------------------------------------- 16 Sepatu edisi terbatas
def sneaker(cx, base, w=70, c=None):
    return wd("鞋", cx, base, w)


def _room16():
    return room("#F2EAE0", "#D8C4A4") + window(16, 14, 60, 56)


def h6_16_1():
    """我身边的朋友平时很省，却愿意为演唱会和旅行花很多钱，你怎么解读？ / 其实不矛盾。年轻人很看重性价比，也愿意为体验花钱。"""
    b = tag("9块", 218, 44, 16) + TICK(250, 42, .8) + bar(268) + notes(292, 40, .8) + suitcase(314, 68, .6)
    return _room16() + doc(120, 42, "报告", 46, 58) + left("suhaimi", 84, "point") + ni(248) + say(258, 46, 142, 76, 250, 98, b) + at("性价比", 218, 44, 27, 20) + at("解读 看似", 258, 46, 62, 34)


def h6_16_2():
    """那些本土的小品牌，怎么才能留住年轻顾客，而不是火一阵就没了？ / 流量能带来第一次购买，让顾客再来买的，还是产品的质量。"""
    shop = building(136, 82, 54, 64, "小店", "#F3E3C9", SEAL)
    b = "".join(folk(214 + (i % 3) * 13, 34 + (i // 3) * 24, .8, GREY) for i in range(6)) + ar(252) + heart(294, 26, .8) + "".join(folk(284 + i * 18, 60, .9, c) for i, c in enumerate((SEAL, JADE)))
    return _room16() + shop + left("suhaimi", 78, "point") + ni(252) + say(262, 44, 124, 70, 254, 96, b) + at("流量 一阵", 226, 42, 24, 28) + at("本土 店铺", 163, 50, 33, 36)


def h6_16_3():
    """网上购物冲击了很多店铺，什么样的店还能让年轻人愿意去？ / 能让人动手体验、交朋友的店，手机是代替不了的。"""
    s = rect(136, 10, 104, 78, "#F3E3C9", 2, 2) + rect(136, 10, 104, 16, JADE, 2, 1.8) + sign("体验店", 188, 23, 13) + unseen(lambda: person("teeng", 164, 96, .72, bust=True, mood="happy") + person("teenb", 212, 96, .72, bust=True, mood="laugh")) + rect(146, 74, 84, 9, WOOD, 1, 1.5) + mug(188, 74, 13, SUN)
    ph = big_phone(312, 46, 42, wc("买", 312, 46, 30)) + cross(312, 46, 13)
    return _room16() + s + left("suhaimi", 84, "point") + ni(262, "point", flip=True, s=1.02) + ph + at("冲击", 312, 46, 24, 38) + at("创意 造型", 188, 50, 53, 40)


def h6_16_4():
    """你的报告最后会用哪两个词来总结？ / 我会用理性和真实。"""
    b = rect(174, 24, 62, 38, "#CFE3F2", 5, 1.8) + sign("理性", 205, 51, 22, INDIGO) + rect(246, 24, 62, 38, "#CFE8D6", 5, 1.8) + sign("真实", 277, 51, 22, JADE)
    return _room16() + left("suhaimi", 84, "wave", "happy") + doc(142, 128, "报告", 44, 54) + ni(246) + say(242, 44, 156, 64, 248, 94, b) + at("理性", 205, 43, 34, 22) + at("款式", 84, 190, 24, 12)


def _shoebox16():
    return _room16() + rect(136, 112, 78, 40, "#C9A57A", 2, 2) + rect(132, 104, 86, 11, "#E0A95A", 2, 1.8) + sneaker(175, 104, 72)


def h6_16_5():
    """这是我好不容易抢到的限量球鞋，全国只卖一千双！是不是很酷？ / 你一年在这上面的花费大概有多少？"""
    return _shoebox16() + tag("限量 1000", 175, 36, 16) + star(120, 62, .9) + star(232, 66, .9) + left("suhaimi", 78, "point", "laugh") + ni(282, "point", flip=True) + say(312, 40, 72, 52, 292, 92, wc("钱", 296, 40, 32) + sign("？", 326, 50, 24, SEAL)) + at("酷", 175, 80, 44, 30) + at("限 好不", 175, 36, 56, 15)


def h6_16_6():
    """这些鞋以后还能涨价，算是一种投资。 / 涨价不一定是真的，这样的投资风险其实不小。"""
    return _shoebox16() + say(96, 38, 96, 56, 84, 92, coins(72, 58, 2) + arrow("M88 50L112 28M101 27L114 26L113 39", 3.8) + coins(128, 58, 5)) + left("suhaimi", 78, "wave", "happy") + ni(282) + say(302, 40, 92, 58, 288, 94, warn(280, 42, .9) + chart(298, 20, 40, 40, up=False)) + at("投资 算是", 96, 38, 48, 29)


def h6_16_7():
    """我身边的朋友都在买，我不买就感觉跟不上潮流。 / 消费应该看自己的需要，而不是为了跟别人比。"""
    fr = "".join(folk(118 + i * 34, 48, 1.4, c) + wc("鞋", 118 + i * 34, 72, 26) for i, c in enumerate((INDIGO, JADE, PURPLE)))
    return _room16() + panel(96, 10, 112, 78, fr) + left("suhaimi", 78, "point", "worry") + ni(258) + say(278, 42, 126, 62, 264, 94, unseen(lambda: person("suhaimi", 238, 78, .6, bust=True)) + ar(260) + sign("要", 296, 52, 20, JADE) + TICK(320, 42, .8)) + at("青春", 152, 52, 54, 34)


def h6_16_8():
    """我应该怎么控制自己？ / 每个季度最多买一双，买新的以前先卖掉一双旧的。"""
    return _room16() + left("suhaimi", 84, "wave", "happy") + ni(248) + say(252, 44, 188, 66, 250, 94, wc("鞋", 178, 44, 36) + ar(202) + wc("钱", 242, 44, 30) + bar(262) + wc("鞋", 288, 44, 36) + sign("×1", 316, 51, 16, SEAL)) + "".join(sneaker(x, 194, 34) for x in (138, 176)) + at("装备", 157, 186, 40, 14)


def h6_16_p1():
    """他好不容易爬上来了。"""
    return outside(SUNNY, GRASS) + path("M60 210L190 78L330 210Z", "#A9C79B", 2.4) + person("wangdan", 190, 100, .92, arm="cheer", mood="laugh") + flag(222, 92) + cloud(60, 40, 1.0) + cloud(310, 44, .9) + line("M92 190Q130 176 126 158Q124 146 152 138Q176 130 172 106", 3, WHITE)


def h6_16_p2():
    """她好不容易买到了票。"""
    q = "".join(folk(214 + i * 24, 168, 1.7, c) for i, c in enumerate((GREY, INDIGO, ORANGE, JADE, PURPLE)))
    return room("#EADFEA", "#C9BBC6") + rect(224, 14, 110, 34, PURPLE, 3) + sign("售票处", 279, 39, 24) + q + person("liuxiaolu", 112, 197, 1.25, arm="wave", mood="laugh") + wc("票", 156, 74, 48) + bang(112, 80, .9)


def h6_16_p3():
    """孩子好不容易睡着了。"""
    b, over = bed(150, 190, 180, PINK)
    return room("#D9D8E8", "#BDB6C6") + window(262, 16, 64, 58, "night") + clock(206, 44, 22, 11) + b + lying("girl", 150, 190, s=1.45) + over + person("mom", 84, 197, 1.2, arm="point", mood="smile") + sign("z", 214, 104, 22, INDIGO) + sign("z", 232, 88, 28, INDIGO)


# ---------------------------------------------------------------- 17 Lahan kosong jadi taman
def _estate(sky=SUNNY, g="#DDD5C6"):
    return outside(sky, g) + building(6, 150, 62, 120, "", "#E3ECF5", INDIGO) + building(296, 150, 60, 104, "", "#F3E3C9", SEAL)


def ppark(cx, base, s=1.0):
    """a small park"""
    return tr(tree(-34, 0, .7) + tree(34, 0, .7) + rect(-14, -14, 28, 4, WOOD, 1, 1.4) + rect(-14, -22, 28, 4, WOOD, 1, 1.4) + line("M-10 -22V0M10 -22V0", 2), cx, base, s)


def psign(cx, cy, s=1.0):
    return tr(rect(-15, -15, 30, 30, INDIGO, 3, 1.8) + sign("P", 0, 8.5, 24), cx, cy, s)


def _meet17():
    return room("#EEF0E6", "#CFC6B2") + rect(12, 10, 92, 32, JADE, 3) + sign("居委会", 58, 34, 23)


def h6_17_1():
    """有人想建停车场，也有人想建小公园。您怎么看？ / 我主张建小公园。不能为了多几个车位而把公园去掉。"""
    p = panel(118, 8, 96, 74, psign(139, 44, .95) + sign("？", 168, 54, 24, SEAL) + tree(194, 66, .6))
    return _meet17() + p + left("woman", 78) + ni(258) + say(282, 42, 104, 62, 262, 94, ppark(282, 68, 1.0)) + at("主张", 282, 44, 50, 29) + at("争议 热议", 166, 45, 47, 36)


def h6_17_2():
    """如果完全不考虑停车，可能很多人会反对。 / 可以在地下建停车场，地面上建公园；否则也可以在边上留出一些规范的车位。"""
    c = area(146, 9, 190, 82, SUNNY) + rect(146, 50, 190, 41, "#B7A893", 0, .01) + line("M146 50H336", 2) + ppark(214, 50, .9) + rect(160, 58, 112, 28, "#6A6260", 2, 1.6) + "".join(ecar(182 + i * 34, 82, 30, cc, False) for i, cc in enumerate((SEAL, SUN, INDIGO))) + "".join(line(f"M{286 + i * 15} 26V50", 2.2) for i in range(4)) + psign(308, 22, .55)
    return _meet17() + rect(144, 7, 194, 86, WHITE, 6, 1.8) + c + left("woman", 78, "point", "worry") + ni(246, "point", flip=True, s=1.0) + at("规范", 308, 34, 28, 24) + at("平方 平方米", 214, 34, 50, 26)


def h6_17_3():
    """公园建好以后，最怕后期没人管理。 / 可以引入一家公益的小茶店，用它的收入补贴日常维护。"""
    shop = building(178, 72, 46, 50, "茶", "#F3E3C9", JADE, win=False)
    b = shop + ar(230, 48) + coins(268, 72, 4, 1.0) + ar(282, 48) + wrench(318, 48, .8)
    return _meet17() + left("woman", 78) + ni(252) + say(252, 46, 164, 72, 254, 98, b) + at("公益 引入", 201, 48, 28, 30) + at("维护 后期", 318, 48, 18, 24) + at("秩序 文明", 252, 46, 82, 36)


def h6_17_4():
    """下周开居民大会，您能代表大家发言吗？ / 这几天我先去问问各栋楼的邻居，把大家的意见都整理进去。"""
    return _estate() + building(238, 150, 52, 92, "", "#E3F0E4", JADE) + left("woman", 100, "wave", "happy") + ni(182, "point", s=1.05) + "".join(chatbox(x, y, .8, c) for x, y, c in ((262, 30, "#CFE8D6"), (326, 22, SKYW), (218, 36, "#FBE9D6"))) + at("栋", 326, 98, 32, 54) + at("事务", 182, 132, 40, 62)


def _lot(y=False):
    """the empty lot south of the estate, full of rubbish"""
    r = "".join(tr(rect(-9, -8, 18, 16, c, 2, 1.6), x, yy, 1, rot=a) for x, yy, c, a in ((196, 176, OCHRE, 12), (222, 182, GREY, -10), (208, 164, "#8E8C8A", 24), (240, 174, WHITE, 8))) + tr(path("M-14 10Q-18 -8 0 -12Q18 -8 14 10Z", INK, 1.8), 178, 184) + cup(256, 190, .8)
    return r


def h6_17_5():
    """小区南边那块空地，打算改成一个小公园，您有什么意见吗？ / 现在那里堆满了垃圾，改成公园以后，环境会好很多。"""
    return _estate() + path("M140 206L166 152H278L300 206Z", "#C9B896", 2) + _lot() + left("woman", 100, "point", "talk") + notepen(142, 118) + ni(318, "wave", s=1.08) + say(222, 42, 122, 62, 306, 98, ppark(222, 68, 1.0)) + at("空地", 220, 178, 62, 28)


def notepen(x, y=132):
    return tr(rect(-9, -12, 18, 24, WHITE, 2, 1.6) + line("M-5 -6H5M-5 0H5M-5 6H2", 1.3, GREY) + line("M8 8L16 -6", 3.4, INDIGO), x, y)


def h6_17_6():
    """有居民希望多放一些健身设施，也有人担心晚上跳舞的人太吵。 / 把健身的地方和跳舞的地方分开，再规定晚上九点以后不能放音乐。"""
    a = unseen(lambda: person("teenb", 150, 82, .56, arm="cheer")) + tr(barbell(0, 0, 110), 150, 30, .42)
    c = unseen(lambda: person("gma", 216, 84, .6, arm="cheer", mood="happy"))
    return _estate() + panel(114, 8, 224, 84, a + line("M182 14V86", 3, SEAL) + c + notes(244, 32, .7) + bar(262) + clock(284, 40, 16, 9) + speaker(314, 44, .75, off=True)) + left("woman", 88) + ni(250, "point", flip=True, s=1.0) + at("民间", 216, 54, 24, 32)


def h6_17_7():
    """有人建议每户每月交五块钱，您能接受吗？ / 希望钱的用途能公开透明，每个季度把花钱的情况贴出来。"""
    hs = "".join(wc("家", 128 + i * 26, 34, 24) for i in range(3)) + arrow("M154 50V66M145 58L154 67L163 58", 3.8) + tag("5块", 154, 80, 13)
    bd = rect(262, 8, 84, 76, "#C9A57A", 3) + tr(paper(0, 0, 56, 56, "公开", 3), 304, 46)
    return _estate() + panel(108, 8, 92, 84, hs) + bd + left("woman", 84) + ni(236, "point", s=1.05) + at("户", 154, 34, 44, 18)


def h6_17_8():
    """您愿不愿意参加公园的设计讨论？ / 我是做设计的，可以帮忙画一些图，提供一些专业的意见。"""
    plan = rect(130, 8, 128, 80, "#EAF1DC", 3, 2) + ppark(170, 70, .68) + path("M206 74Q226 60 216 40Q210 26 236 20", "none", 7).replace(INK, OCHRE) + circ(238, 60, 11, WATER, 1.6)
    return _meet17() + plan + tr(path("M-3 -16H3V10L0 18L-3 10Z", ORANGE, 1.6), 264, 84, 1.1, rot=30) + left("woman", 78, "wave", "happy") + ni(292, "point", flip=True) + person("aina", 186, 197, 1.0, mood="happy") + at("空地", 194, 48, 62, 38)


def h6_17_p1():
    """他为了健康而跑步。"""
    return park() + runner("gpa", 176, 197, 1.3) + heart(250, 64, 1.4) + heartbeat17(228, 96) + line("M108 128H80M104 148H84", 2.8, GREY)


def heartbeat17(x, y):
    return line(f"M{x} {y}h12l4 -10l6 20l5 -13l3 3h16", 3, SEAL)


def h6_17_p2():
    """她为了考试而学到半夜。"""
    return room("#3F4468", "#5A5A7C") + window(24, 16, 64, 58, "night") + clock(132, 44, 24, 12) + person("teeng", 190, 212, 1.5, bust=True, arm="hold", mood="smile") + table(60, 320, 156) + pile(92, 156, 5) + lamp(286, 156) + tr(rect(-26, -8, 52, 9, WHITE, 1, 1.8), 190, 156) + rect(214, 16, 100, 42, WHITE, 4, 1.8) + sign("考试", 264, 46, 26, SEAL)


def h6_17_p3():
    """他为了省钱而走路上班。"""
    return outside(SUNNY, "#DAD3C6") + building(274, 150, 74, 110, "公司", "#E3ECF5", INDIGO) + cab(60, 176, 92, SEAL) + cross(60, 146, 14) + person("suhaimi", 180, 197, 1.25, legs="walk", mood="happy") + say(188, 38, 74, 46, 184, 78, coins(188, 54, 4))


# ---------------------------------------------------------------- 18 Dari kantor ke toko roti
def _tea():
    return room("#F4EAE0", "#D6BF9C") + window(16, 14, 60, 56, "afternoon")


def _tea2(m="talk", a="point", na="wave"):
    return person("suhaimi", 86, 208, 1.12, bust=True, arm=a, mood=m) + person(NI, 266, 208, 1.12, bust=True, arm=na) + table(30, 330, 156) + mug(134, 156, 18, SUN) + mug(218, 156, 18, JADE)


def h6_18_1():
    """你事业发展得很快，可是人反而比以前更平静了。你是怎么调整心态的？ / 我不再用别人的时间表来衡量自己。"""
    ruler = rect(176, 58, 68, 12, SUN, 1, 1.6) + "".join(line(f"M{182 + i * 8} 58v{6 if i % 2 else 4}", 1.2) for i in range(8))
    b = folk(192, 48, 1.3, GREY) + folk(226, 48, 1.3, SEAL) + ruler + cross(209, 44, 14) + ar(254) + unseen(lambda: person(NI, 306, 80, .66, bust=True, mood="happy"))
    return _tea() + chart(94, 14, 52, 44) + _tea2() + say(250, 46, 166, 74, 268, 104, b) + at("衡量", 210, 54, 36, 28) + at("反思 内涵 含义")


def h6_18_2():
    """你有什么具体的急救办法？ / 我不会强迫自己马上开心，而是先去快走半个小时，或者把焦虑的事一条一条写下来。"""
    b = unseen(lambda: person(NI, 190, 78, .54, legs="walk")) + clock(222, 44, 13, 0, 30) + bar(244) + rect(258, 16, 48, 58, WHITE, 2, 1.8) + "".join(line(f"M264 {28 + i * 13}H{298 - i * 5}", 2.6, c) for i, c in enumerate((SEAL, SUN, JADE, GREY))) + line("M306 66L322 44", 4.4, ORANGE)
    return _tea() + cloud(112, 40, 1.0, GREY) + bolt(112, 62, .6) + _tea2("worry") + say(248, 46, 162, 74, 268, 104, b) + at("焦虑", 282, 45, 27, 32) + at("强迫", 112, 44, 34, 28) + at("急救", 206, 46, 36, 32)


def h6_18_3():
    """大家都说要平衡工作和生活，你怎么理解？ / 平衡不是机械地平分时间，而是动态地调节：该努力的时候专注工作，该休息的时候就彻底放下。"""
    h = circ(198, 46, 21, SUN, 2) + path("M198 25A21 21 0 0 1 198 67Z", INDIGO, 2) + cross(198, 46, 12)
    b = h + ar(224) + laptop(268, 46, 36) + sun(294, 28, 6) + night_bed(276, 68, 46) + moon(312, 66, 6)
    return _tea() + scales(122, 44, .9) + _tea2() + say(250, 46, 164, 78, 268, 106, b) + at("机械", 198, 46, 22) + at("动态 调节 专注", 284, 46, 38, 34)


def h6_18_4():
    """以后压力大的时候，我能随时约你出来走走吗？ / 累了就给我发消息，我陪你喝喝茶、散散步。"""
    b = big_phone(196, 44, 30, chatbox(196, 44, .5)) + ar(218) + wd("茶", 262, 62, 34) + tree(304, 70, .9)
    return _tea() + heart(132, 44, 1.3) + _tea2("happy", "wave") + say(250, 44, 150, 68, 268, 104, b) + at("暖", 86, 126, 44, 44) + at("欢乐 一辈子", 178, 110, 130, 60)


def bread(cx, base, s=1.0):
    return wd("面包", cx, base, 44 * s)


def _bakery18():
    return room("#F8EBD9", "#D9BE98") + rect(12, 10, 84, 32, "#8A5A2E", 3) + sign("面包店", 54, 34, 23)


def _oven(**k):
    """你 behind the counter of your own bakery, in an apron"""
    return person(NI, 272, 208, 1.12, bust=True, **k) + tr(rect(-13, -58, 26, 26, WHITE, 2, 1.6) + line("M-9 -58L-12 -72M9 -58L12 -72", 2.4, WHITE), 272, 208, 1.12) + counter(190, 354, 154) + bread(214, 150, .8) + bread(326, 150, .8)


def h6_18_5():
    """听说你从大公司辞职了，去开了一家面包店？ / 那几年工作压力太大，我意识到不能再这样下去了。"""
    b = building(204, 72, 34, 50, "公司", "#E3ECF5", INDIGO, door=False) + pile(257, 72, 5, 26) + ar(276) + bread(322, 60, .8)
    return _bakery18() + left("suhaimi", 84) + _oven(arm="wave") + say(272, 42, 158, 66, 276, 100, tr(b, 0, -2)) + at("寿命 长寿", 254, 44, 18, 28)


def h6_18_6():
    """家里人没有反对吗？ / 一开始父母觉得我太冲动，后来看到我每天都很开心，也就慢慢接受了。"""
    b = unseen(lambda: person("elder", 214, 80, .56, bust=True, mood="worry") + person("mom", 240, 80, .56, bust=True, mood="worry")) + ar(262) + unseen(lambda: person("elder", 304, 80, .56, bust=True, mood="laugh") + person("mom", 330, 80, .56, bust=True, mood="laugh"))
    return _bakery18() + left("suhaimi", 84, "point", "worry") + _oven(arm="wave") + say(272, 46, 150, 72, 276, 102, b) + at("冲动", 226, 50, 32, 30)


def h6_18_7():
    """最大的挑战是什么？会不会比上班还累？ / 每天四点就要起床，但是心里很踏实。"""
    return _bakery18() + left("suhaimi", 84) + _oven(arm="wave") + say(276, 44, 142, 62, 276, 100, clock(236, 44, 22, 4) + moon(272, 36, 9) + bar(290) + heart(318, 44, 1.4)) + at("踏实", 318, 44, 20, 22)


def h6_18_8():
    """我也常常想换一种生活，可是一直没有勇气。 / 可以先利用周末试一试。"""
    b = day(236, 42, "周末", 46, 42, on=True) + ar(264) + tr(rect(-12, -14, 24, 26, WHITE, 2, 1.6) + line("M-8 -14L-11 -26M8 -14L11 -26", 2.4, INK), 312, 50)
    return _bakery18() + left("suhaimi", 84, "wave", "happy") + think(156, 56, 76, 50, 116, 104, plant(140, 76, .8) + mount(166, 74, .36)) + _oven(arm="wave") + person("wangdan", 168, 197, .98, mood="happy") + say(276, 42, 132, 62, 276, 100, b)


def h6_18_p1():
    """吃了药，不但不好，反而更疼了。"""
    return room("#E8F0F2", "#D6DBDA") + window(24, 16, 60, 56) + person("teenb", 178, 212, 1.4, bust=True, arm="phone", mood="cry") + bang(178, 86, 1.2) + table(60, 310, 156) + wd("药", 252, 156, 44) + wd("水", 104, 156, 28)


def h6_18_p2():
    """下雨了，他不但不走，反而更高兴了。"""
    return outside("#BFC9D2", "#A9B7A2") + cloud(70, 30, 1.1, GREY_L) + cloud(296, 30, 1.1, GREY_L) + drops(14, 52, 350, 150, 24) + tree(330, 152, 1.0) + ell(180, 196, 74, 9, WATER, 1.8) + person("boy", 180, 192, 1.6, arm="cheer", mood="laugh") + line("M126 186l-10 -12M234 186l10 -12M140 180l-4 -14M220 180l4 -14", 3, INDIGO)


def h6_18_p3():
    """他不但不帮忙，反而在玩手机。"""
    return room("#F1E7DA", "#D9C3A0") + sofa(168, 176) + person("teenb", 260, 180, 1.2, legs="sit", arm="hold", mood="happy", hold=rect(-7, -12, 14, 22, INK, 2, 1) + rect(-5, -9, 10, 16, SKYW, 1, .8)) + person("gma", 84, 197, 1.2, arm="point", mood="worry") + line("M126 86L104 192", 4, WOOD_D) + path("M92 186H116L122 204H86Z", OCHRE, 1.8) + dirty(150, 186, 1.0)


# ---------------------------------------------------------------- 19 Laboratorium universitas
def _lab():
    fl = lambda x, c: tr(path("M-5 -30V-18L-15 0H15L5 -18V-30Z", WHITE, 1.8) + path("M-10 -8L-15 0H15L10 -8Z", c, 1.4) + line("M-7 -30H7", 3), x, 0)
    return room("#E6EEF0", "#CBC9C6") + rect(12, 10, 78, 32, INDIGO, 3) + sign("实验室", 51, 33, 22)


def flask(cx, base, s=1.0, c=JADE):
    return tr(path("M-5 -30V-18L-15 0H15L5 -18V-30Z", WHITE, 1.8) + path("M-10 -8L-15 0H15L10 -8Z", c, 1.4) + line("M-7 -30H7", 3), cx, base, s)


def _prof(**k):
    return person("elder", 82, 208, 1.12, bust=True, **k) + tr(path("M-17 -72L-18 -48H-4L-2 -66L-8 -73ZM17 -72L18 -48H4L2 -66L8 -73Z", WHITE, 1.6), 82, 208, 1.07) + table(8, 176, 154) + flask(130, 154, .8) + flask(156, 154, .7, SEAL)


def h6_19_1():
    """你们最想解决什么问题？ / 怎么让手机上的小设备又省电又准确，让技术真正落地。"""
    b = big_phone(196, 44, 32, line("M184 44v0M190 38v12M196 32v24M202 38v12M208 44v0", 2.8, INDIGO)) + ar(218) + battery(256, 44, 1.0) + bar(278) + circ(308, 44, 20, WHITE, 2.4) + circ(308, 44, 11, SEAL, 1.6) + circ(308, 44, 4, WHITE, .8)
    return _lab() + _prof(mood="talk", arm="point") + ni(256) + say(252, 44, 158, 68, 258, 96, b) + at("借助 落地", 196, 44, 18, 29) + at("高新技术", 252, 44, 78, 32)


def h6_19_2():
    """学校希望早点发表论文，公司更看重专利的问题，这怎么协调？ / 我们可以先一起申请专利，再发表论文。"""
    b = sign("1", 186, 52, 21, SEAL) + cert(222, 44, 48, "专利") + ar(252) + sign("2", 286, 52, 21, SEAL) + doc(314, 44, "论文", 38, 50)
    return _lab() + _prof(mood="talk", arm="wave") + ni(252) + say(256, 44, 162, 66, 254, 96, b) + at("专利", 222, 44, 28, 22) + at("课题 场景 清晰", 314, 44, 23, 28) + at("通用", 314, 44, 23, 28)


def h6_19_3():
    """我们也希望学生能参加真实的项目，贵公司能提供实习机会吗？ / 非常欢迎！还会安排有经验的工程师带学生。"""
    b = unseen(lambda: person("man", 206, 82, .64, bust=True, arm="point", mood="talk") + person("teeng", 268, 82, .7, bust=True, mood="happy") + person("teenb", 304, 82, .7, bust=True, mood="happy"))
    return _lab() + _prof(mood="talk", arm="point") + ni(256) + say(254, 46, 152, 74, 258, 98, b) + at("学位", 286, 52, 36, 28)


def h6_19_4():
    """我们先签一份为期一年的合同，分三个阶段评估进展。 / 目标清晰，双方合作起来更有效率。"""
    p = panel(108, 8, 118, 76, steps(168, 72, 84, 44, 3, SUN) + "".join(sign(t, 140 + i * 28, 68, 15, INK) for i, t in enumerate("一二三")) + sign("一年", 136, 30, 16, SEAL))
    return _lab() + p + _prof(mood="happy", arm="wave") + ni(262) + say(294, 42, 104, 60, 266, 94, shake(294, 42, "#6D8F76", WHITE, 1.0)) + at("进展", 168, 50, 46, 28) + at("为期", 136, 24, 20, 12) + at("对接 率 十足", 294, 42, 42, 24)


def _campus19():
    return room("#EFE9DD", "#CDBFA6") + rect(12, 10, 72, 32, SEAL, 3) + sign("学院", 48, 34.5, 23)


def _prof2(**k):
    return person("teacher", 82, 208, 1.12, bust=True, **k) + table(8, 172, 154)


def h6_19_5():
    """您那边能提供多少个名额？ / 今年我们能提供六个名额，主要在软件开发和数据分析两个方向。"""
    b = "".join(folk(186 + (i % 3) * 19, 36 + (i // 3) * 28, 1.0, INDIGO if i < 3 else JADE) for i in range(6)) + ar(236) + gear(284, 32, 11) + columns(272, 72, 28, 20, (.5, .8, 1)) + sign("6", 322, 54, 28, SEAL)
    return _campus19() + _prof2(mood="talk", arm="point") + ni(256) + say(256, 44, 162, 72, 258, 96, b) + at("名额", 204, 46, 34, 32)


def h6_19_6():
    """那你们会怎么选拔学生？ / 先看简历，再安排一次技术面试，重点考察学生解决问题的能力。"""
    b = doc(188, 44, "简历", 36, 48) + lens(204, 54, .7) + ar(222) + unseen(lambda: person("man", 262, 82, .6, bust=True, mood="talk", arm="point") + person("teenb", 318, 82, .68, bust=True, mood="happy"))
    return _campus19() + _prof2(mood="talk", arm="wave") + ni(256) + say(252, 44, 170, 70, 258, 96, b) + at("选拔", 194, 46, 26, 30) + at("考察", 290, 50, 42, 28)


def h6_19_7():
    """我担心他们要么只是打打字，要么就是做一些简单的杂事。 / 每个学生都有一位导师，跟着真实的项目做。"""
    a = say(134, 40, 84, 54, 98, 94, laptop(116, 54, 34) + wd("咖啡", 154, 56, 26))
    b = unseen(lambda: person("man", 222, 82, .66, bust=True, arm="point", mood="happy") + person("teeng", 268, 82, .74, bust=True, mood="happy")) + gear(306, 40, 14, SUN)
    return _campus19() + a + _prof2(mood="worry") + ni(258) + say(262, 44, 134, 70, 260, 96, b) + boss(326, 197, .98, mood="happy") + at("导师", 222, 50, 26, 28) + at("杂 要么", 134, 40, 42, 28)


def h6_19_8():
    """表现好的学生有机会留下来工作吗？ / 有的，实习结束时会有考核，成绩优秀的学生可以直接拿到工作机会。"""
    b = doc(188, 44, "考核", 36, 48) + star(202, 58, .7) + ar(216) + unseen(lambda: person("teeng", 262, 82, .74, bust=True, arm="cheer", mood="laugh")) + building(296, 72, 38, 50, "公司", "#E3ECF5", INDIGO)
    return _campus19() + _prof2(mood="happy", arm="wave") + ni(256) + say(252, 44, 170, 72, 258, 98, b) + at("考核", 188, 44, 23, 28)


def h6_19_p1():
    """他常与朋友见面。"""
    return room("#F2E7DA", "#D5BD9B") + window(150, 14, 60, 54) + person("wangdan", 100, 212, 1.25, bust=True, arm="wave", mood="laugh") + person("aina", 262, 212, 1.25, bust=True, arm="cheer", mood="laugh") + table(40, 322, 156) + wd("咖啡", 152, 156, 38) + wd("茶", 210, 156, 38)


def h6_19_p2():
    """她同妈妈一起做饭。"""
    return room("#EDF1EC", "#CDC7BC") + window(24, 16, 60, 54) + person("mom", 122, 212, 1.25, bust=True, arm="point", mood="happy") + person("teeng", 226, 212, 1.45, bust=True, arm="hold", mood="laugh") + counter(40, 330, 156) + wd("饺子", 170, 152, 62) + wd("菜", 292, 152, 44)


def h6_19_p3():
    """孩子与小老虎一起玩。"""
    return outside(SUNNY, GRASS) + tree(34, 152, 1.1) + tree(330, 152, 1.0) + huhu(238, 196, 1.15) + person("girl", 128, 197, 1.6, arm="cheer", mood="laugh") + tr(BALL, 184, 184, .8) + heart(186, 70, 1.2)


# ---------------------------------------------------------------- 20 Hidup di antara dua budaya
def _studio20():
    return room("#E9E4F0", "#BFB6C6") + rect(12, 10, 88, 32, PURPLE, 3) + sign("节目", 56, 34.5, 24)


def _talk20(m="talk", a="point", third=False):
    return _studio20() + person("woman", 78, 208, 1.12, bust=True, arm=a, mood=m) + headset(78) + person(NI, 268 if not third else 240, 208, 1.12, bust=True, arm="wave") + headset(268 if not third else 240) + (person("wangdan", 314, 208, 1.12, bust=True, mood="happy") if third else "") + table(20, 344, 154) + mic(126, 154, 1.1) + mic(204, 154, 1.1)


def h6_20_1():
    """刚开始遭遇的文化冲击里，最让你印象深刻的是什么？ / 说话方式不一样。我习惯说话客气一点，而当地同事开会时非常直接。"""
    w = line("M186 50Q196 28 206 46T230 40", 6, WHITE) + arrow("M184 52Q196 26 208 46T232 36M221 34L234 35L231 48", 4)
    b = w + sign("我", 208, 76, 14, INK) + bar(246) + arrow("M258 42H300M289 31L301 42L289 53", 5.4) + sign("同事", 280, 76, 14, INK)
    return _talk20() + say(246, 48, 150, 78, 266, 102, b) + at("遭遇", 246, 48, 74, 38) + at("回头", 78, 118, 44, 48)


def h6_20_2():
    """从一开始不习惯到后来真正融入，你是怎么做到的？ / 我不再急着判断对错，带着好奇心去了解背后的原因，主动参加社区活动。"""
    b = sign("对", 187, 53, 20, JADE) + sign("错", 209, 53, 20, SEAL) + line("M180 64L216 30", 7, WHITE) + line("M180 64L216 30", 3.4, INK) + ar(224) + lens(262, 42, 1.0) + "".join(folk(294 + i * 16, 56, .95, c) for i, c in enumerate((SEAL, JADE, SUN)))
    return _talk20("smile") + say(252, 46, 164, 70, 268, 102, b)


def bridge(cx, cy, s=1.0):
    return tr(path("M-52 14Q0 -26 52 14V22Q0 -14 -52 22Z", SEAL, 2) + line("M-34 4V-10M-17 -4V-18M0 -6V-21M17 -4V-18M34 4V-10M-44 -4Q0 -40 44 -4", 2.4, SEAL), cx, cy, s)


def h6_20_3():
    """你对自己的身份认同有过怀疑吗？ / 我成长于母语文化，又了解另一种文化，可以成为两种文化之间的桥梁。"""
    b = bridge(246, 52, .9) + circ(182, 58, 12, INDIGO, 1.8) + circ(310, 58, 12, JADE, 1.8) + folk(246, 38, .9, SEAL)
    return _talk20() + say(246, 46, 164, 74, 268, 102, b) + at("桥梁", 246, 46, 46, 26) + at("母语", 182, 58, 16) + at("多元", 310, 58, 16) + at("认同 外来") + at("待", own=True)


def h6_20_4():
    """请给正在学外语的朋友说一句话。 / 每学会一门语言，就像推开一扇新的窗户，你会看到更广阔的世界。"""
    w = rect(188, 12, 100, 70, SUNNY, 1, 2) + mount(240, 80, .66) + sun(268, 26, 6) + path("M188 12L166 4V92L188 82Z", WOOD, 2) + path("M288 12L310 4V92L288 82Z", WOOD, 2)
    return _talk20("laugh", "wave", third=True) + w + at("扇", 176, 48, 16, 44) + at("广阔", 238, 47, 48, 36) + at("学会 外交", 238, 47, 48, 36)


def _oldcity():
    return outside("#F6E7D3", "#D6C8B2") + old_street(8, 150, .9, 3)


def h6_20_5():
    """我才来一个月，什么都不习惯，你刚来的时候也这样吗？ / 当然，刚来的时候我也很孤独，听不懂方言。"""
    b = unseen(lambda: person(NI, 212, 82, .66, bust=True, mood="worry")) + chatbox(262, 34, 1.0, SKYW) + sign("？", 306, 54, 28, SEAL) + chatbox(270, 60, .8)
    return _cafe20() + left("woman", 84, "point", "worry") + ni(258) + say(258, 46, 136, 72, 260, 98, b) + at("孤独", 212, 50, 24, 30) + at("方言", 266, 46, 26, 28)


def _cafe20():
    return room("#F2E7DA", "#D5BD9B") + window(16, 14, 60, 56, "afternoon")


def h6_20_6():
    """我现在住在老城区。你是怎么慢慢融入的？ / 我参加了公司的篮球俱乐部，交了不少中国朋友，他们教了我很多当地的习俗。"""
    b = wc("篮球", 196, 44, 42) + ar(222) + "".join(folk(256 + i * 17, 54, 1.0, c) for i, c in enumerate((SEAL, INDIGO, JADE))) + lantern(318, 10, 4)
    return _cafe20() + old_house(98, 84, 58, 40) + left("woman", 84, "point", "smile") + ni(258) + say(254, 44, 158, 70, 260, 98, b) + at("俱乐部", 196, 44, 24) + at("习俗", 318, 28, 15, 20)


def h6_20_7():
    """同事给我夹菜，我说不用了，大家好像都有点尴尬。 / 在这种场合，给你夹菜是表示关心，你先接受、说声谢谢就好。"""
    tb = panel(108, 8, 104, 80, wc("菜", 138, 54, 46) + wd("碗", 188, 76, 34) + line("M196 20L160 50M202 26L163 54", 3, WOOD_D) + arrow("M150 34Q168 20 184 42M172 40L185 43L189 31", 3.6))
    return _cafe20() + tb + left("woman", 78, "point", "worry") + ni(258) + say(288, 42, 110, 58, 262, 94, heart(262, 42, 1.2) + sign("谢谢", 308, 50, 22, SEAL)) + at("夹", 172, 40, 34, 26) + at("场合", 160, 48, 51, 39)


def h6_20_8():
    """你觉得最重要的是什么？ / 保持开放的心态，多问多看，不要急着用自己的标准去判断别人。"""
    b = heart(192, 44, 1.5) + ar(214) + wc("耳朵", 256, 44, 34) + wc("眼睛", 304, 44, 42)
    return _cafe20() + left("woman", 84, "wave", "happy") + person("aina", 160, 197, 1.05, mood="happy") + ni(258) + say(250, 42, 168, 62, 260, 94, b)


def h6_20_p1():
    """爷爷生于1950年。"""
    return room("#F6EBDD", "#E0CBA8") + rect(196, 14, 116, 96, WOOD_D, 3) + rect(204, 22, 100, 80, "#EDE3D0", 1, 1.4) + unseen(lambda: person("boy", 254, 138, 1.7, bust=True, mood="happy")) + tag("1950", 254, 126, 19) + person("gpa", 112, 197, 1.25, arm="point", mood="happy")


def h6_20_p2():
    """大熊猫生活于中国。"""
    bam = "".join(line(f"M{x} 152V{y}", 6, JADE) + "".join(line(f"M{x - 5} {yy}H{x + 5}", 2) for yy in range(int(y) + 20, 150, 26)) + path(f"M{x} {y + 18}Q{x + 18} {y + 6} {x + 26} {y + 14}Q{x + 14} {y + 24} {x} {y + 18}Z", JADE, 1.2) for x, y in ((28, 20), (56, 44), (306, 30), (334, 12)))
    return outside(SUNNY, GRASS) + bam + mount(180, 150, 1.3) + person("suhaimi", 104, 197, 1.2, arm="cheer", mood="laugh") + wd("大熊猫", 224, 192, 112) + rect(200, 14, 72, 32, SEAL, 3) + sign("中国", 236, 38, 23)


def h6_20_p3():
    """这座桥建于1900年。"""
    return outside(SUNNY, "#8FC4DE", 130) + path("M20 150Q180 40 340 150V176H306Q300 118 180 116Q60 118 54 176H20Z", "#C9BFB0", 2.4) + line("M40 138Q180 46 320 138", 2, WHITE) + rect(222, 14, 104, 34, WHITE, 3, 1.8) + sign("1900年", 274, 39, 22, INK) + person("aina", 180, 92, .8, arm="wave", mood="happy") + line("M70 192h36M150 186h50M250 194h40", 2.6, WHITE)
