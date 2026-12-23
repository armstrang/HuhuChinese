"""HSK 6, chapters 11 to 15: the campus paper, the leaking coffee machine, a green loan, a health app, a car in the wrong
street (see panels_h6a.py)"""

from .sets6 import *  # noqa: F401,F403


# ---------------------------------------------------------------- 11 Wawancara koran kampus
def news(cx, cy, w=48, h=58, t="校报", photo=True):
    """the campus paper"""
    return rect(cx - w / 2, cy - h / 2, w, h, WHITE, 1, 1.8) + rect(cx - w / 2, cy - h / 2, w, h * .26, SEAL, 1, 1.4) + sign(t, cx, cy - h * .31, h * .2) + (rect(cx - w * .4, cy - h * .16, w * .34, h * .3, SKYW, 1, 1.1) if photo else "") + "".join(line(f"M{cx + (.02 if i < 3 and photo else -.4) * w:.1f} {cy - h * .12 + i * h * .13:.1f}H{cx + w * .4:.1f}", 1.4, GREY) for i in range(5))


def notepen(x, y=132):
    return tr(rect(-9, -12, 18, 24, WHITE, 2, 1.6) + line("M-5 -6H5M-5 0H5M-5 6H2", 1.3, GREY) + line("M8 8L16 -6", 3.4, INDIGO), x, y)


def _press11(**k):
    """the paper's reporter on the phone, 你 at home"""
    return halves(area(-4, -4, 170, 160, "#EFE9DD") + area(-4, 150, 170, 60, "#CFC3AE") + line("M-4 150H164", 1.6), cosy(164, 204), 164) + news(36, 44, 46, 58) + person("woman", 78, 208, 1.12, bust=True, arm="phone", **k) + handset(88, 110) + table(6, 156, 154)


def _n11(**k):
    return ni(k.pop("x", 244), "phone", **k) + held(NI, 244)


def h6_11_1():
    """听说你通过了HSK六级，祝贺你！我们想采访你。 / 当然可以。不过我有点担忧会让大家失望。"""
    return _press11(mood="happy") + cert(116, 38, 62, "六级") + _n11() + say(290, 42, 96, 60, 252, 94, unseen(lambda: "".join(folk(264 + i * 18, 58, .9, c) for i, c in enumerate((SEAL, JADE, SUN)))) + sign("？", 322, 54, 26, SEAL)) + at("启发", 116, 38, 34, 25) + at("担忧", 290, 42, 46, 28) + at("母", 36, 24, 24, 10)


def h6_11_2():
    """我们会问你当初为什么学中文，还有中文给你的工作带来了什么前景。 / 请先发给我，特别是关于声调的部分。"""
    b = "".join(sign(t, 250 + i * 25, 60, 27, c) for i, (t, c) in enumerate((("ā", SEAL), ("á", SUN), ("ǎ", JADE), ("à", INDIGO))))
    return _press11(mood="talk") + paper(116, 40, 46, 56, "？", 4) + _n11(x=244) + say(288, 44, 120, 58, 252, 94, b) + at("声调", 288, 46, 54, 25) + at("当初 前景", 116, 40, 26, 31)


def h6_11_3():
    """五年里你有没有想过放弃？ / 每次看到自己有一点进步，就觉得努力有了回报。"""
    b = steps(280, 70, 84, 46, 4, SUN) + star(328, 22, .8) + arrow("M242 46L300 16M289 13L302 15L297 27", 3.6)
    return _press11(mood="talk") + sign("五年", 116, 48, 25, SEAL) + _n11() + say(288, 44, 116, 68, 252, 96, b) + at("回报", 296, 42, 44, 30)


def h6_11_4():
    """采访安排在下周三下午，你方便吗？我们还想拍一张照片。 / 我也会带上我第一年用的课本。"""
    return _press11(mood="happy") + day(116, 40, "周三", 52, 48, on=True) + _n11() + say(290, 42, 100, 60, 252, 94, wc("照相机", 266, 42, 36) + book(314, 42, 30, 40, "中文", SEAL)) + at("访谈 通讯", 82, 112, 42, 40)


def _campus11():
    return room("#EFE9DD", "#CFC3AE") + rect(12, 10, 72, 32, SEAL, 3) + sign("校报", 48, 34.5, 23)


def _asks(mood="talk", arm="wave"):
    return person("woman", 82, 200, 1.12, legs="sit", arm=arm, mood=mood) + rect(50, 184, 64, 8, SEAL, 3) + line("M58 192V200M106 192V200", 3) + notepen(124, 140) + person(NI, 262, 200, 1.12, legs="sit", arm="wave") + rect(230, 184, 64, 8, INDIGO, 3) + line("M238 192V200M286 192V200", 3)


def h6_11_5():
    """能回顾一下你当初为什么开始学中文吗？ / 当初是因为我很喜欢中国电影，想不看字幕也能听懂。"""
    b = rect(172, 10, 150, 78, INK, 4) + rect(178, 16, 138, 66, "#CFE3F2", 2, 1) + unseen(lambda: person("elder", 214, 92, .74, bust=True, arm="wave", mood="talk") + person("woman", 280, 92, .74, bust=True, mood="happy")) + rect(182, 62, 130, 17, INK, 2, .5) + sign("你好吗？", 247, 75.5, 13)
    return _campus11() + _asks() + b + circ(262, 98, 3, WHITE, 1.4) + at("字幕", 247, 70, 64, 11) + at("回顾", 247, 48, 76, 40)


def h6_11_6():
    """你遇到过最大的困难是什么？ / 声调。刚开始我经常说错，闹了不少笑话，场面特别尴尬。"""
    b = sign("mǎ", 194, 34, 20, SEAL) + wc("马", 194, 60, 36) + sign("≠", 236, 52, 24, INK) + sign("mā", 280, 34, 20, INDIGO) + wc("妈妈", 280, 60, 36)
    return _campus11() + _asks("laugh") + say(238, 48, 132, 76, 264, 104, b) + tr(path("M0 -9Q8 2 0 7Q-8 2 0 -9Z", WATER, 1.4), 298, 104) + at("场面", 238, 50, 62, 34)


def h6_11_7():
    """那你是怎么坚持下来的？ / 有好几次我都想算了，不学了。后来我每天跟着中文歌练习，还找了一个中国朋友互相学习。"""
    b = book(190, 44, 30, 38, "", GREY) + cross(190, 44, 12) + ar(214) + headphones(262, 42, 1.0) + unseen(lambda: person("wangdan", 306, 84, .66, bust=True, mood="happy"))
    return _campus11() + _asks() + say(248, 46, 162, 72, 264, 104, b) + at("算了", 190, 44, 24)


def h6_11_8():
    """你对刚开始学中文的同学有什么建议？ / 不要怕犯错，多开口说，就会越学越有动力。"""
    b = sign("×", 184, 56, 32, SEAL) + ar(196) + two_chat(250, 44, .82) + ar(284) + battery(322, 44, 1.1)
    return _campus11() + _asks("happy", "point") + say(256, 44, 172, 68, 264, 104, b) + at("动力", 322, 44, 16, 26) + at("犯", 184, 46, 17)


def h6_11_p1():
    """雨太大，算了，不去了。"""
    return room("#F1E7DA", "#D9C3A0") + window(196, 12, 140, 96, "rain") + person("wangdan", 116, 197, 1.2, arm="point", mood="worry") + tr(rect(-13, -24, 26, 30, ORANGE, 5, 2) + path("M-7 -24Q-7 -36 0 -36Q7 -36 7 -24", "none", 3), 176, 190)


def h6_11_p2():
    """太贵了，算了吧。"""
    return room("#F6E8EA", "#D9C2C6") + coat(262, 84, 1.4, SEAL) + rail(196, 336, 24) + tag("5000", 262, 140, 20) + person("aina", 132, 197, 1.25, arm="wave", mood="worry") + sign("！", 184, 80, 34, SEAL)


def h6_11_p3():
    """鱼跑了，算了，回家吧！"""
    return outside(SUNNY, "#8FC4DE", 118) + area(-4, 118, 150, 90, GRASS) + line("M146 118Q138 160 150 204", 2) + line("M190 140h30M260 162h34M210 184h26M300 132h30", 2.4, WHITE) + person("elder", 84, 197, 1.2, arm="point", mood="smile") + line("M116 104L196 66", 4, WOOD_D) + line("M196 66V104", 1.6) + arrow("M232 104Q262 76 296 100M284 101L298 102L298 88", 4) + wd("鱼", 316, 132, 44) + bin_(30, 196, SKYW, .7)


# ---------------------------------------------------------------- 12 Mesin kopi yang bocor
def coffee(cx, base, s=1.0, leak=True, c=INK):
    """our coffee machine, leaking"""
    return tr(rect(-24, -58, 48, 58, c, 4, 2) + rect(-18, -52, 36, 14, "#DCE8F2", 2, 1.2) + circ(12, -45, 3, SEAL, .8) + rect(-15, -32, 30, 26, "#6A6260", 1, 1.2) + rect(-5, -34, 10, 6, GREY, 1, 1) + tr(rect(-7, -10, 14, 10, WHITE, 2, 1.4), 0, -7) + (path("M24 -8Q34 -2 32 6Q12 12 -26 7Q-40 4 -24 -2Z", WATER, 1.6) + path("M28 -34Q35 -25 28 -21Q21 -25 28 -34Z", WATER, 1.4) if leak else ""), cx, base, s)


def h6_12_1():
    """有人说我们的新款咖啡机漏水，看过的人已经超过十万。 / 第一步是马上联系那位用户，尽快给公众一个初步的说明。"""
    ph = big_phone(140, 66, 72, coffee(140, 74, .72) + sign("100,000", 140, 97, 12, SEAL))
    b = wc("电话", 234, 44, 36) + ar(258) + doc(306, 44, "说明", 40, 50)
    return plain() + ph + boss(66, mood="worry", arm="point") + ni(256) + say(272, 44, 128, 64, 260, 94, b) + at("新款", 140, 56, 28, 28) + at("公众 初步", 306, 44, 23, 28)


def h6_12_2():
    """对外怎么说，才不至于伤害品牌？ / 要诚实地道歉。凡是买到这批咖啡机的顾客，都可以免费换新的，还能得到补偿。"""
    b = coffee(184, 68, .7) + ar(208) + coffee(258, 70, .74, False, JADE) + sign("+", 290, 54, 22, INK) + moneybag(320, 70, .9)
    return plain() + boss(80, mood="worry", arm="point") + ni(246) + say(248, 44, 188, 70, 250, 96, b) + at("缺陷", 184, 52, 26, 32) + at("补偿", 320, 50, 22, 24) + at("凡是 不至于")


def h6_12_3():
    """评论里还混进了一些故意说假话的人。 / 把真的顾客和假消息区分开，用检测报告来说明事实。"""
    p = panel(100, 6, 124, 84, "".join(circ(114, 20 + i * 18, 6, c, 1.3) + rect(126, 13 + i * 18, 64, 14, bg, 4, 1.3) + sign(t, 206, 25 + i * 18, 15, c2) for i, (c, bg, t, c2) in enumerate(((JADE, "#CFE8D6", "真", JADE), (GREY, "#F1C9C2", "假", SEAL), (JADE, "#CFE8D6", "真", JADE), (GREY, "#F1C9C2", "假", SEAL)))))
    return plain() + p + boss(70, mood="worry", arm="point") + ni(262) + say(300, 42, 96, 60, 266, 94, doc(284, 42, "检测", 38, 48) + lens(318, 38, .9)) + at("评论 混", 162, 48, 60, 40) + at("检测", 284, 42, 23, 27) + at("危机 引发", 162, 48, 60, 40) + at("理")


def h6_12_4():
    """一个月后我们还应该做什么？ / 公开一份透明的改进报告，还可以请顾客来参观工厂，监督我们的变化。"""
    f = rect(188, 34, 90, 56, "#D9E3EA", 2, 1.8) + rect(196, 78, 74, 7, GREY, 1, 1.4) + coffee(214, 78, .5, False) + coffee(250, 78, .5, False) + folk(300, 84, 1.1, SEAL) + folk(322, 84, 1.1, JADE) + sign("工厂", 233, 27, 17, INK)
    return plain() + day(118, 40, "一个月", 58, 46, on=True) + panel(158, 6, 184, 86, f) + boss(78, mood="talk", arm="point") + ni(238, "point", flip=True, s=1.0) + at("监督 公开", 311, 78, 26, 18) + at("流程 严", 233, 62, 46, 28) + at("名气 关联 电饭锅")


def dryer(cx, cy, s=1.0, bad=True):
    return tr(rect(-22, -13, 38, 26, PURPLE, 10, 2) + rect(14, -9, 14, 18, INK, 2, 1.4) + path("M-14 11L-8 34H4L0 11Z", PURPLE, 2) + (line("M-16 -20q-6 -7 0 -14M-4 -20q-6 -7 0 -14M8 -20q-6 -7 0 -14", 3, GREY) if bad else ""), cx, cy, s)


def _angry(mood="worry", arm="point", x=84):
    return person("man", x, 197, 1.12, arm=arm, mood=mood)


def _service():
    return room("#EAF0F2", "#CFC9C0") + rect(12, 10, 78, 32, INDIGO, 3) + sign("客服", 51, 34.5, 23)


def _svc12(**k):
    return person(NI, 278, 208, 1.12, bust=True, **k) + headset(278) + counter(202, 354, 154)


def h6_12_5():
    """你们的吹风机我才用了一周就坏了！ / 非常抱歉。我是负责处理投诉的，请您详细说一下。"""
    return _service() + _angry() + dryer(150, 62, 1.1) + bang(84, 74, .8) + _svc12(arm="wave") + say(286, 42, 104, 56, 280, 98, doc(260, 42, "投诉", 36, 46) + line("M296 58L318 28", 5, INDIGO)) + at("投诉", 260, 42, 22, 26)


def h6_12_6():
    """开机五分钟就自动关了，还闻到一种奇怪的味道。 / 请先停止使用。我们马上安排上门检测，确认是不是产品本身的问题。"""
    return _service() + _angry() + clock(120, 40, 22, 0, 5) + dryer(174, 52, .9) + _svc12(arm="wave") + say(282, 42, 124, 62, 280, 98, dryer(248, 38, .62, False) + lens(262, 44, .9) + ar(282) + wc("门", 326, 42, 36)) + at("本身", 254, 42, 28, 26)


def h6_12_7():
    """我要的是退钱，而且你们必须给我一个说法。 / 我们承诺全部退钱，并且在网上公开答复您的评论。"""
    return _service() + _angry() + say(130, 52, 60, 44, 98, 92, wc("钱", 130, 52, 36)) + _svc12(arm="wave") + say(270, 42, 146, 62, 280, 98, shake(226, 44, "#6D8F76", INDIGO, .7) + bar(258, 18, 68) + chatbox(280, 36, .9, "#F1C9C2") + tr(chatbox(0, 0, .9), 312, 52, 1, flip=True)) + at("承诺", 226, 44, 28, 20) + at("答复", 298, 44, 38, 24)


def h6_12_8():
    """那检测大概要多久？ / 我们保证三个工作日内给您结果，这期间有任何情况，我会马上打电话通知您。"""
    return _service() + _angry("smile", "wave") + _svc12(arm="phone") + handset(288, 110) + "".join(day(130 + i * 44, 44, t, 38, 40, on=i == 2) for i, t in enumerate("一二三")) + TICK(218, 82, 1.0) + at("结果", 218, 54, 26, 38, own=True)


def h6_12_p1():
    """凡是学生，都可以免费看。"""
    return room("#EADFEA", "#C9BBC6") + rect(196, 14, 134, 40, PURPLE, 3) + sign("学生免费", 263, 42, 26) + desk("clerk", 284, (214, 350), arm="wave", mood="happy") + person("teenb", 150, 197, 1.2, mood="happy") + person("teeng", 78, 197, 1.2, arm="cheer", mood="laugh")


def h6_12_p2():
    """凡是甜的，他都爱吃。"""
    return room("#FBEEDC", "#E0CBA8") + lantern(44) + person("suhaimi", 180, 212, 1.3, bust=True, arm="cheer", mood="laugh") + table(28, 332, 156) + cake(76, 156, 60, candle=False) + wd("冰激凌", 128, 156, 26) + wd("奶茶", 238, 156, 28) + wd("香蕉", 290, 156, 48) + heart(254, 62, 1.1)


def h6_12_p3():
    """凡是下雪天，孩子们都很开心。"""
    return outside("#D5E0EA", WHITE) + flakes(14, 14, 350, 150, 30) + tree(40, 152, 1.0) + person("boy", 118, 197, 1.5, arm="cheer", mood="laugh") + person("girl", 188, 197, 1.5, arm="cheer", mood="laugh") + circ(276, 172, 26, WHITE, 2) + circ(276, 128, 20, WHITE, 2) + dot(269, 124, 2.2) + dot(283, 124, 2.2) + path("M276 128L296 132L276 135Z", ORANGE, 1.4) + rect(260, 100, 32, 8, INK, 1, 1) + rect(266, 82, 20, 20, INK, 1, 1)


# ---------------------------------------------------------------- 13 Forum ekonomi hijau
def _forum13():
    return stage("绿色发展", JADE, "#EAF0E6")


def _panel13(m="talk", a="point", **k):
    return person("man", 92, 200, 1.05, legs="sit", arm=a, mood=m) + rect(62, 184, 60, 8, INK, 3) + mic(140, 197, 1.3) + person(NI, 262, 200, 1.05, legs="sit", arm="wave") + rect(232, 184, 60, 8, INK, 3)


def h6_13_1():
    """您怎么看待环保和经济增长的关系？ / 短期内确实要花钱，但从长期来看，绿色技术恰恰能带来新的产业和机遇。"""
    b = coins(168, 96, 5, 1.0) + arrow("M182 84H200M191 76L201 84L191 92", 3.8) + factory(236, 102, .8, False) + plant(270, 102, .8) + arrow("M286 100L312 66M299 66L313 64L314 78", 4)
    return _forum13() + _panel13() + say(238, 82, 170, 56, 262, 118, b) + at("前期 伴随 看待", 168, 82, 16, 20) + at("机遇 恰恰 业", 272, 82, 46, 24) + at("论坛", 180, 25, 60, 18)


def h6_13_2():
    """政府只给补贴，企业就有动力吗？ / 还要建立激励机制，比如低利息的绿色金融贷款，政府采购时也优先选择做得好的企业。"""
    b = building(158, 106, 36, 42, "银行", "#E3ECF5", INDIGO, door=False) + arrow("M198 84H216M207 76L217 84L207 92", 3.8) + moneybag(240, 104, .95, "贷") + arrow("M260 84H278M269 76L279 84L269 92", 3.8) + factory(306, 106, .72, False)
    return _forum13() + _panel13() + say(238, 82, 180, 56, 262, 118, b) + at("贷款 金融", 240, 86, 22) + at("激励 采购 利息", 238, 84, 84, 26)


def h6_13_3():
    """怎么让低碳生活变成大家的习惯？ / 不能纯靠道德宣传，要把公共交通和充电站建好。"""
    b = horn(182, 82, .75) + cross(182, 84, 12) + arrow("M208 84H226M217 76L227 84L217 92", 3.8) + tr(rect(-40, -46, 80, 38, JADE, 5, 2) + "".join(rect(-34 + i * 18, -40, 14, 14, SKYW, 1, 1.4) for i in range(4)) + circ(-22, -7, 8, INK, 1.4) + circ(22, -7, 8, INK, 1.4), 262, 104, .68) + charger(310, 104, .8)
    return _forum13() + _panel13() + say(240, 82, 180, 56, 262, 118, b) + at("道德 纯", 182, 84, 26, 22) + at("低碳 层面", 280, 86, 50, 24)


def h6_13_4():
    """未来五年最值得期待的突破是什么？ / 我最看好老房子的节能改造，既能大幅节省能源，又能让居民住得更舒服。"""
    sol = tr(path("M-18 0L-10 -14H18L12 0Z", INDIGO, 1.6) + line("M-4 -14L-10 0M6 -14L1 0M-14 -7H15", 1.1, WHITE), 266, 72)
    b = wc("房子", 184, 84, 44) + arrow("M214 86H232M223 78L233 86L223 94", 3.8) + wc("房子", 266, 84, 46) + tr(sol, 0, 3) + bolt(316, 84, .8) + arrow("M330 74V96M323 88L330 97L337 88", 3)
    return _forum13() + _panel13("happy") + say(246, 84, 190, 56, 262, 120, b) + at("改造 节能", 266, 88, 30, 24) + at("能源 能量 大幅 新能源", 322, 86, 18, 20) + at("太阳能", 266, 66, 22, 12) + at("突破 看好", 250, 86, 84, 26)


def _bank13(**k):
    return room("#E9EEF4", "#D2CEC8") + rect(14, 12, 74, 32, INDIGO, 3) + sign("银行", 51, 36, 23) + person("woman", 76, 208, 1.12, bust=True, **k) + counter(4, 150, 154)


def h6_13_5():
    """您的工厂打算更换生产设备，具体是什么样的改造计划？ / 把旧机器换成节能设备，用电能减少三成左右。"""
    b = gear(204, 44, 15, GREY) + ar(224) + gear(268, 44, 15, JADE) + bolt(298, 34, .7) + sign("-30%", 308, 66, 14, SEAL)
    return _bank13(mood="talk", arm="point") + ni(258) + say(258, 44, 156, 66, 260, 94, b) + at("成", 308, 48, 22, 24) + at("改造", 232, 44, 58, 26)


def h6_13_6():
    """整个改造大概需要多少资金？ / 一共需要两百万，我们自己能拿出八十万，剩下的希望向银行贷款。"""
    b = rect(172, 30, 60, 26, JADE, 2, 1.8) + rect(232, 30, 86, 26, GREY_L, 2, 1.8) + sign("80万", 202, 48, 14) + sign("银行", 275, 49, 15, INK) + sign("200万", 245, 78, 12, SEAL) + line("M172 60V64H318V60", 1.6)
    return _bank13(mood="talk", arm="point") + ni(248) + say(246, 46, 170, 70, 250, 96, b) + at("贷款", 275, 43, 45, 16) + at("突破 活力")


def h6_13_7():
    """我们对绿色项目有利息上的优惠，期限最长五年。你们预计多久能收回成本？ / 三年左右就能收回成本。"""
    b = coins(180, 66, 3, 1.0) + ar(196) + day(248, 42, "三年", 44, 42, on=True) + ar(277) + jar(322, 68, 1.0)
    return _bank13(mood="happy", arm="point") + day(122, 40, "五年", 48, 46) + ni(252) + say(254, 44, 176, 66, 254, 94, b) + at("利息", 122, 40, 27)


def h6_13_8():
    """贷款以前，我们所需要的是您工厂最近三年的财务报告。 / 我让财务部门这周整理好，周五以前发到您的邮箱。"""
    b = "".join(doc(196 + i * 13, 42 + i * 3, "财务" if i == 2 else "", 40, 50) for i in range(3)) + ar(242) + wc("邮件", 292, 42, 40)
    return _bank13(mood="happy", arm="wave") + ni(250) + say(246, 44, 154, 66, 252, 94, b) + person("liuxiaolu", 326, 197, 1.0, mood="smile") + at("财务", 214, 48, 24, 28)


def h6_13_p1():
    """这就是我所喜欢的城市。"""
    return outside("#F9E3CF", "#CFC3AE") + skyline(150, 150, 1.4) + sun(306, 46, 15) + tree(330, 152, .9) + person("aina", 92, 197, 1.25, arm="cheer", mood="happy") + heart(150, 58, 1.1)


def h6_13_p2():
    """老师所说的，她都记下来了。"""
    return room("#EFE9DD", "#CDBFA6") + board(150, 14, 176, 78, "一二三", 30) + person("teacher", 262, 197, 1.12, arm="point", mood="talk", flip=True) + person("liuxiaolu", 82, 208, 1.12, bust=True, arm="point", mood="smile") + table(20, 164, 156) + tr(rect(-22, -14, 44, 14, WHITE, 1, 1.8) + line("M-16 -9H10M-16 -5H4", 1.6, GREY), 118, 156)


def h6_13_p3():
    """我所需要的，只是睡一觉。"""
    return office() + tired("zhengximo", 160) + table(40, 290, 154) + pile(80, 154, 7) + pile(246, 154, 8) + think(212, 40, 104, 54, 182, 98, night_bed(212, 40, 66))


# ---------------------------------------------------------------- 14 Privasi aplikasi kesehatan
def heartbeat(x, y, w=60, c=SEAL):
    return line(f"M{x} {y}h{w * .28:.0f}l{w * .08:.0f} -12l{w * .12:.0f} 24l{w * .1:.0f} -16l{w * .06:.0f} 4h{w * .3:.0f}", 3, c)


def happ(cx, cy, w=54, extra=""):
    """the health app"""
    return big_phone(cx, cy, w, heart(cx, cy - w * .4, w / 52) + heartbeat(cx - w * .34, cy + w * .16, w * .68) + extra)


def _ask14(mood="talk", arm="point"):
    return person("woman", 80, 197, 1.12, arm=arm, mood=mood) + notepen(122, 118) if arm == "point" else person("woman", 80, 197, 1.12, arm=arm, mood=mood)


def h6_14_1():
    """它要一直采集身体数据。您觉得设计上的原则是什么？ / 能在用户手机上处理的，就优先在手机上处理，不上传到网上。"""
    b = big_phone(224, 44, 34, heart(224, 44, .7)) + TICK(246, 58, .7) + bar(262) + cloud(304, 48, 1.1, SKYW) + cross(304, 46, 13)
    return plain() + happ(162, 58, 54) + _ask14() + ni(258) + say(266, 44, 138, 70, 262, 96, b) + at("采集", 162, 58, 28, 47) + at("血压", 162, 67, 24, 13)


def h6_14_2():
    """怎样才算用户真的知道？ / 把最重要的内容写成三句话，数据要分级，每种单独开关。"""
    sw = lambda y, on: rect(246, y - 8, 32, 16, JADE if on else GREY_L, 8, 1.6) + circ(270 if on else 254, y, 7, WHITE, 1.6)
    rows = "".join(sign(t, 172, 32 + i * 24, 17, SEAL) + line(f"M186 {27 + i * 24}H234", 5, c) + sw(27 + i * 24, on) for i, (t, c, on) in enumerate((("一", JADE, True), ("二", SUN, True), ("三", SEAL, False))))
    return plain() + panel(154, 8, 136, 84, rows) + _ask14() + ni(246, "point", flip=True, s=1.0) + person("liuxiaolu", 324, 197, 1.0, mood="smile") + at("分级", 200, 50, 40, 36) + at("开关", 262, 51, 22, 34)


def h6_14_3():
    """有一家保险公司想买去掉名字的统计数据。 / 应该坚决拒绝。健康数据即便去掉名字，也有可能被识别出来。"""
    b = folk(204, 54, 1.4, GREY) + lens(208, 40, 1.1) + ar(230) + unseen(lambda: person("aina", 276, 82, .7, bust=True)) + warn(312, 44, .8)
    return plain() + building(102, 74, 42, 58, "保险", "#E3ECF5", INDIGO, door=False) + moneybag(163, 74, .85) + _ask14() + ni(252) + boss(326, 197, 1.0, mood="worry") + say(258, 44, 142, 70, 256, 96, b) + at("识别", 208, 44, 24, 28) + at("即便 决策 坚决", 252, 130, 44, 66)


def h6_14_4():
    """坚持这么高的标准，会不会拖慢产品的发展？ / 恰恰相反。信任是最核心的资本。"""
    return plain() + clock(120, 40, 22, 10) + _ask14() + ni(246) + say(240, 44, 156, 68, 250, 96, shield(188, 44, 1.1) + ar(212) + "".join(folk(250 + i * 19, 58, 1.0, c) for i, c in enumerate((SEAL, INDIGO, JADE))) + heart(269, 30, .75)) + at("资本", 188, 44, 22, 26) + at("拖", 120, 40, 25)


def _doc14(arm="point", mood="talk"):
    return room("#E8F0F2", "#D6DBDA") + rect(16, 14, 56, 34, WHITE, 3) + line("M44 20V42M33 31H55", 8, SEAL) + person("man", 84, 208, 1.12, bust=True, arm=arm, mood=mood) + tr(path("M-17 -72L-18 -48H-4L-2 -66L-8 -73ZM17 -72L18 -48H4L2 -66L8 -73Z", WHITE, 1.6), 84, 208, 1.07) + table(8, 176, 154)


def h6_14_5():
    """您的检查结果出来了，一切正常。我们医院正在做一项关于睡眠的研究。 / 研究具体涉及哪些内容？"""
    return _doc14() + doc(122, 44, "结果", 48, 58) + TICK(136, 60, .9) + night_bed(200, 38, 62) + ni(262) + say(306, 40, 90, 54, 268, 92, sign("？", 290, 52, 28, SEAL) + paper(318, 40, 30, 40, "", 4)) + at("涉及", 306, 40, 43, 26) + at("患者", 262, 132, 44, 64)


def h6_14_6():
    """再请您每个月填一份简单的问卷，一共持续半年。 / 我的名字和电话会被别人看到吗？"""
    q = paper(134, 42, 46, 60, "问卷", 0) + "".join(rect(116, 36 + i * 12, 7, 7, WHITE, 1, 1.2) + line(f"M128 {39.5 + i * 12}H150", 1.6, GREY) for i in range(3))
    b = rect(236, 24, 58, 38, "#CFE8D6", 4, 1.8) + folk(250, 48, .8, JADE) + line("M264 36H286M264 46H282", 2, GREY) + wc("眼睛", 320, 44, 34)
    return _doc14() + q + sign("半年", 188, 50, 20, SEAL) + ni(256, mood="worry") + say(286, 44, 112, 62, 262, 94, b) + at("隐私", 265, 43, 32, 22) + at("档案", 134, 42, 25, 32)


def h6_14_7():
    """所有数据都要去掉名字，只用一个号码代替。 / 那如果我参加到一半不想参加了，可以退出并撤回自己的数据吗？"""
    p = panel(108, 8, 104, 66, folk(130, 50, 1.3, INDIGO) + ar(146, 42) + sign("027", 190, 50, 20, INK))
    b = doc(254, 44, "", 36, 46) + arrow("M320 60Q326 28 292 30M300 21L290 30L301 39", 4.2)
    return _doc14() + p + ni(262) + say(288, 44, 104, 62, 266, 94, b) + at("撤回", 306, 44, 24, 24) + at("录像 录制")


def h6_14_8():
    """这是同意书，您可以带回家仔细看看。 / 我回去仔细读一遍，下周来的时候交给您。"""
    return _doc14("point", "happy") + doc(160, 116, "同意书", 52, 62, seal=False) + ni(258, "point", flip=True) + say(300, 42, 100, 58, 266, 92, wc("家", 272, 42, 38) + paper(306, 42, 26, 36, "", 3) + lens(326, 38, .7)) + day(210, 38, "下周", 48, 44)


def h6_14_p1():
    """灯是红的，就是说不能走。"""
    lamp_ = rect(228, 12, 36, 86, INK, 5) + circ(246, 28, 11, SEAL, 1.4) + circ(246, 54, 11, "#5A524E", 1.2) + circ(246, 80, 11, "#5A524E", 1.2) + line("M246 98V152", 5, GREY)
    return outside(SUNNY, "#DAD3C6") + area(184, 152, 190, 56, "#8E8C8A") + "".join(rect(196 + i * 26, 156, 14, 48, WHITE, 0, .01) for i in range(6)) + lamp_ + person("suhaimi", 108, 197, 1.2, arm="wave", mood="smile") + cab(320, 150, 70, INDIGO)


def h6_14_p2():
    """窗户黑了，就是说他睡了。"""
    return outside("#39405F", "#4E5470") + moon(112, 44, 15) + "".join(dot(x, y, 1.6, SUN) for x, y in ((40, 24), (176, 20), (240, 44), (338, 90))) + rect(186, 44, 120, 108, "#C9A57A", 2) + path("M176 46L246 8L316 46Z", SEAL, 2.2) + rect(204, 66, 32, 30, "#22263C", 1, 2) + rect(256, 66, 32, 30, "#22263C", 1, 2) + rect(234, 108, 24, 44, "#7E3B2A", 1, 1.8) + person("liuxiaolu", 96, 197, 1.2, arm="point", mood="smile")


def h6_14_p3():
    """她在笑，就是说考得很好。"""
    return room("#EFE9DD", "#CDBFA6") + window(16, 14, 60, 56) + tr(paper(0, 0, 60, 74, "", 0) + sign("98", 0, -8, 27, SEAL) + line("M-20 6H20M-20 16H12M-20 26H20", 1.8, GREY), 262, 62) + person("teeng", 180, 197, 1.4, arm="cheer", mood="laugh") + person("dad", 84, 197, 1.15, arm="point", mood="happy")


# ---------------------------------------------------------------- 15 Biaya kemacetan
def _hearing():
    return room("#EBEEF0", "#CBC8C2") + rect(12, 10, 92, 32, INDIGO, 3) + sign("听证会", 58, 34, 23)


def _hear(m="talk", a="point"):
    return person("woman", 80, 208, 1.12, bust=True, arm=a, mood=m) + table(8, 164, 154) + mic(130, 154, .9)


def h6_15_1():
    """市里正在征求关于在市中心收费的意见。 / 我有条件地支持，前提是先把地铁、公交这些配套做好。"""
    return _hearing() + _hear() + ni(258) + say(262, 44, 158, 66, 262, 94, sign("1", 196, 52, 22, SEAL) + wc("地铁", 226, 44, 38) + wc("公交车", 270, 44, 42) + bar(294) + sign("2", 304, 40, 15, INK) + tag("20", 319, 58, 12)) + at("配套", 248, 44, 46, 28) + at("征求", 80, 124, 44, 46) + at("于")


def h6_15_2():
    """家里有老人孩子，必须开车，这样公平吗？ / 可以只在早晚高峰收取费用，而对老人、病人给予例外。"""
    b = clock(200, 36, 15, 8) + clock(200, 70, 13, 18) + tag("20", 237, 52, 13) + bar(258) + unseen(lambda: person("gma", 284, 84, .62, bust=True)) + sign("0", 320, 58, 28, JADE)
    return _hearing() + _hear("worry") + ni(258) + say(262, 48, 164, 76, 262, 100, b) + at("收取", 212, 50, 38, 32) + at("例外 给予 人士", 300, 50, 36, 32)


def h6_15_3():
    """收来的钱用在哪里，市民最关心。 / 这笔钱要专用于公共交通，而且每个季度都要向市民公开。"""
    b = moneybag(206, 68, .95) + ar(224) + wc("公交车", 272, 44, 46) + TICK(306, 46, .8)
    return _hearing() + _hear() + ni(258) + say(256, 44, 148, 66, 262, 94, b) + person("suhaimi", 326, 197, 1.0, mood="happy") + at("专用", 236, 44, 62, 28)


def h6_15_4():
    """正式开始以前，要不要先在一个地区试半年？ / 先试半年，评估一下车速、坐公交的人数和商店的生意。"""
    rows = "".join(wc(t, 178, 24 + i * 25, 22) + rect(196, 19 + i * 25, 60, 10, GREY_L, 3, 1.2) + rect(196, 19 + i * 25, w, 10, JADE, 3, 1.2) for i, (t, w) in enumerate((("汽车", 44), ("公交车", 52), ("商店", 32))))
    return _hearing() + _hear("happy") + day(136, 40, "半年", 48, 46, on=True) + tr(panel(162, 6, 106, 86, rows), 10, 0) + person("liuxiaolu", 206, 197, 1.0, mood="smile") + ni(300, "point", flip=True) + at("评估", 225, 49, 53, 42)


def _street(jamx=True):
    return outside(SUNNY, "#CFCBC4") + skyline(196, 128, .7) + area(-4, 146, 368, 62, "#8E8C8A") + line("M8 176H40M70 176H102M132 176H164M194 176H226M256 176H288M318 176H350", 3, WHITE)


def pcar(cx, base, w=118):
    """你's own car, stopped"""
    return ecar(cx, base, w, ORANGE, False)


def h6_15_5():
    """根据新规定，工作日早上七点到九点，外地车不能进入市中心。 / 不知道有这个规定，手机地图也没提醒我。"""
    sg = line("M156 150V62", 5, GREY) + circ(156, 34, 22, WHITE, 2) + circ(156, 34, 20, "none", 7).replace(INK, SEAL) + ecar(156, 42, 26, INK, False) + rect(120, 62, 72, 22, WHITE, 2, 1.8) + sign("7点到9点", 156, 78, 14, INK)
    return _street() + sg + officer(82, 197, 1.12, arm="wave", mood="talk") + pcar(276, 194, 130) + ni(212, "point", s=1.0, mood="worry") + say(292, 44, 84, 58, 232, 104, big_phone(276, 44, 28) + sign("？", 308, 55, 26, SEAL)) + at("规定", 156, 48, 40, 38)


def h6_15_6():
    """这个规定上个月就发布公告了。请把您的驾驶证给我看一下。 / 请问这种情况一般会怎么处罚？"""
    lic = rect(-18, -12, 36, 24, "#CFE3F2", 3, 1.8) + circ(-9, -2, 4, "#E7BE98", 1.2) + path("M-15 9Q-15 3 -9 3Q-3 3 -3 9Z", INDIGO, 1.2) + line("M2 -4H13M2 3H11", 1.8, GREY)
    return _street() + doc(150, 48, "公告", 56, 68) + line("M150 82V150", 4, GREY) + officer(82, 197, 1.12, arm="point", mood="talk") + pcar(296, 194, 124) + ni(218, "point", flip=True, s=1.05) + tr(lic, 162, 122) + say(290, 42, 72, 52, 234, 100, tag("￥？", 290, 42, 18)) + at("公告", 150, 48, 31, 37) + at("处罚", 290, 42, 34, 25)


def h6_15_7():
    """按规定要罚款两百元。这次只给您警告，不罚款。 / 我以后开车以前一定先查清楚。"""
    p = panel(112, 8, 124, 66, tag("200", 146, 40, 16) + line("M122 52L170 28", 8, WHITE) + line("M122 52L170 28", 4.6, SEAL) + ar(174, 40) + warn(215, 42, .95))
    return _street() + p + officer(82, 197, 1.12, arm="point", mood="happy") + pcar(300, 194, 116) + ni(222, "wave", s=1.05) + at("警告", 212, 42, 22) + at("罚款", 142, 40, 26, 20)


def h6_15_8():
    """请您从前面路口右转，那边可以停车，再坐地铁进城。 / 我从右边绕过去，把车停好，再换地铁。"""
    p = panel(112, 8, 226, 68, arrow("M136 66V42Q136 34 146 34H160M150 25L161 34L150 43", 6) + ar(172, 40) + rect(204, 22, 34, 34, INDIGO, 3, 1.8) + sign("P", 221, 48, 25) + ar(246, 40) + wc("地铁", 304, 40, 44))
    return _street() + p + officer(82, 197, 1.12, arm="point", mood="happy") + pcar(262, 194, 136) + ni(184, "wave", s=1.0) + at("转", 146, 48, 24, 28, own=True)


def h6_15_p1():
    """快点儿，要不然会迟到。"""
    return outside(SUNNY, "#DAD3C6") + building(246, 150, 96, 104, "学校", "#F3E3C9", SEAL) + clock(210, 40, 24, 7, 58) + person("mom", 78, 197, 1.2, arm="point", mood="talk") + runner("boy", 172, 197, 1.5, mood="worry") + line("M126 140H106M124 160H108", 2.8, GREY)


def h6_15_p2():
    """多穿点儿，要不然会感冒。"""
    return outside("#D5E0EA", WHITE) + flakes(14, 14, 350, 150, 32) + person("gma", 100, 197, 1.2, arm="point", mood="talk") + coat(174, 118, .95, INDIGO) + person("teenb", 266, 197, 1.3, mood="worry") + line("M232 100q-8 6 0 12M300 100q8 6 0 12", 2.8, INDIGO)


def h6_15_p3():
    """快吃吧，要不然就凉了。"""
    return room("#FBEEDC", "#E0CBA8") + lantern(44) + lantern(320) + person("mom", 78, 197, 1.15, arm="point", mood="talk") + person("suhaimi", 256, 212, 1.3, bust=True, arm="hold", mood="smile", hold=rect(-7, -12, 14, 22, INK, 2, 1) + rect(-5, -9, 10, 16, SKYW, 1, .8)) + table(130, 340, 156) + wd("面条儿", 178, 156, 60)
