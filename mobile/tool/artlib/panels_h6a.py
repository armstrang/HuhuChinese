"""HSK 6, chapters 1 to 5: a green city, a new market, a quarrel in the team, privacy, a copied product. Eleven pictures a
chapter: 1–4 the first dialogue, 5–8 the second, p1–p3 the pattern (sets6.py holds the pieces)."""

from .sets6 import *  # noqa: F401,F403


# ---------------------------------------------------------------- 1 Gaya hidup hijau
def _forum():
    return room("#E6EFE2", "#C9C2AE") + rect(14, 10, 108, 32, JADE, 3) + sign("绿色生活", 68, 33.5, 22)


def h6_01_1():
    """普通人每天最容易落地的环保行动是什么？ / 少用塑料袋、自己带水杯、多坐地铁。"""
    bag = path("M-15 -12H15L12 18H-12Z", "#E8F2F8", 1.8) + line("M-7 -12Q-7 -24 0 -24Q7 -24 7 -12", 2.4)
    b = tr(bag, 186, 46) + cross(186, 48, 12) + bar(214) + mug(240, 60, 26, JADE) + bar(266) + wc("地铁", 304, 46, 52)
    return _forum() + left("woman", 82) + mic(134, 197, 1.7) + ni(262) + bub(b, 256, 184, 264) + plant(326, 197, 1.3) + tr(rect(-22, -34, 44, 34, OCHRE, 2, 1.8) + recycle(0, -15, .55), 182, 197) + at("再生", 182, 180, 25, 22)


def h6_01_2():
    """有人说这是企业的问题，也有人说是消费者的问题。 / 都有责任，但要划分清楚。消费者可以用自己的选择来投票。"""
    p = panel(132, 8, 214, 84, factory(172, 74, .95) + line("M206 14V86", 3, SEAL) + "".join(folk(x, 58, 1.0, c) for x, c in ((224, SEAL), (244, INDIGO), (234, JADE))) + ar(264, 48) + ballot(314, 78, .95))
    return _forum() + p + left("woman", 82) + ni(238, "point", flip=True, s=1.0) + at("划分", 206, 50, 60, 38) + at("投票", 314, 54, 28, 32)


def h6_01_3():
    """与其单调地反复讲道理，不如让环保产品既好看又实用，变成一种时尚的生活潮流。"""
    dull = paper(170, 48, 50, 66, "", 6) + cross(170, 50, 14)
    tote = path("M-20 -12H20L17 24H-17Z", SUN, 2) + line("M-10 -12Q-10 -30 0 -30Q10 -30 10 -12", 3) + heart(0, 6, .9)
    return _forum() + panel(132, 8, 212, 84, dull + ar(206, 50) + tr(tote, 262, 52) + mug(312, 74, 34, PINK) + star(334, 24, .8) + star(292, 26, .6)) + left("woman", 82, "wave", "smile") + ni(238, "point", flip=True, s=1.0) + person("teeng", 312, 197, 1.05, arm="cheer", mood="happy") \
        + at("单调", 170, 48, 30, 36) + at("时尚 潮流", 290, 52, 52, 38) + at("与其")


def h6_01_4():
    """下个月我们社区恰好要试一项环保措施。 / 我会优先推行垃圾分类，分得好的家庭可以换小礼物。"""
    return outside(SUNNY, "#DDD5C6") + building(8, 150, 78, 112, "社区", "#F3E3C9", SEAL) + person("suhaimi", 116, 197, 1.12, arm="hold", mood="happy", hold=wd("礼物", 0, 9, 24)) + "".join(bin_(x, 156, c, 1.0, t) for x, c, t in ((230, "#4E9A66", "厨"), (276, SEAL, "害"), (322, INDIGO, "收"))) + ni(174, "point", s=1.05) \
        + day(214, 40, "下个月", 60, 48, on=True) + ar(250, 42) + wc("礼物", 304, 42, 46) + at("推行", 276, 126, 72, 36) + at("恰好", 214, 40, 34, 28)


def _road(sky=SUNNY):
    return outside(sky, "#C9C6C0") + area(-4, 160, 368, 48, "#8E8C8A") + line("M8 182H40M70 182H102M132 182H164M194 182H226M256 182H288M318 182H350", 3, WHITE)


def h6_01_5():
    """跟以往开油车比，最大的差别在哪儿？ / 日常支出显著减少了，充电一次的钱比加一次油便宜得多。"""
    smoke = cloud(150, 62, .8, GREY_L) + sign("CO", 146, 67, 14, INK) + sign("2", 160, 70, 9, INK)
    return halves(area(-4, -4, 188, 160, "#E4E0DA") + area(-4, 150, 188, 60, "#B9B4AC"), area(180, -4, 188, 160, SUNNY) + area(180, 150, 188, 60, GRASS), 180) + pump(30, 150, 1.2) + coins(66, 150, 9, 1.0) + coins(90, 150, 8, 1.0) + ecar(94, 196, 104, GREY, False) + smoke + cloud(40, 36, .8, GREY_L) \
        + charger(206, 150, 1.2) + coins(240, 150, 2, 1.0) + ecar(258, 196, 104, JADE) + ni(334, "wave", s=1.05) + sign("去年", 92, 32, 17, INK) + at("以往", 92, 110, 82, 80) + at("支出 显著", 240, 142, 18, 16) + at("二氧化碳", 151, 62, 28, 20)


def h6_01_6():
    """你平时在哪儿充电？ / 我一般趁上班的时候，在公司楼下的公共充电站充电。"""
    up = rect(214, 26, 62, 38, SKYW, 2, 1.8) + unseen(lambda: person(NI, 238, 80, .56, bust=True)) + laptop(260, 64, 24)
    return _road() + rect(196, 6, 124, 144, "#E3ECF5", 2) + rect(196, 6, 124, 16, INDIGO, 2) + sign("公司", 258, 19, 14) + up + rect(284, 26, 28, 38, SKYW, 2, 1.4) + clock(298, 88, 14, 10) + charger(214, 150, 1.1) + ecar(270, 192, 116, JADE) + person("liuxiaolu", 78, 197, 1.12, arm="point", mood="worry") + ask(110, 40, 90, 86) + at("趁", 245, 45, 40, 26)


def h6_01_7():
    """会不会开到一半就没电了？ / 以往我也很不安，现在提前在地图上查好路上的充电站。"""
    r = line("M156 74Q186 30 214 52T284 30", 5, WHITE) + line("M156 74Q186 30 214 52T284 30", 3, INDIGO) + "".join(charger(x, y, .5) for x, y in ((184, 50), (226, 52), (262, 42))) + wc("家", 302, 36, 30)
    m = rect(136, 8, 190, 82, "#DDEBD6", 4, 2) + r
    bt = rect(24, 22, 48, 24, WHITE, 3, 2.2) + rect(73, 29, 5, 10, INK, 1, .5) + rect(28, 26, 8, 16, SEAL, 1, .5)
    return room("#F4EBDD", "#DCCBAE") + m + say(52, 36, 84, 44, 84, 92, bt) + left("liuxiaolu", 90, "down", "worry") + ni(238, "point", flip=True, s=1.02) + at("不安", 52, 36, 42, 24)


def h6_01_8():
    """政府给的补贴现在还有吗？ / 补贴还有，不过每年都在减少，建议你尽快去店里问清楚今年的政策。"""
    d = columns(134, 74, 66, 48, (1, .7, .4), (JADE, JADE, JADE)) + arrow("M146 18L196 40M184 44L197 41L193 29", 4)
    return room("#EDF1EC", "#CDC7BC") + panel(114, 8, 104, 82, d) + doc(262, 48, "补贴", 56, 72, seal=True) + ecar(302, 164, 112, INDIGO) + left("liuxiaolu", 74, "point", "talk") + ni(196, "wave", s=1.02) + at("补贴", 262, 48, 32, 40) + at("政策", 166, 50, 52, 40)


def h6_01_p1():
    """这里的湖美丽而安静。"""
    return outside(SUNNY, "#8FC4DE", 116) + mount(84, 116, 1.1) + mount(270, 116, 1.3, "#9DBE93") + line("M40 140h40M130 156h50M240 136h40M290 166h44", 2.6, WHITE) + sun(182, 30, 13) + area(-4, 172, 368, 40, GRASS) + person("aina", 176, 200, 1.0, arm="cheer", mood="happy") + tree(26, 196, 1.2) + tree(334, 196, 1.2)


def h6_01_p2():
    """他点了咖啡与蛋糕。"""
    return room("#EFE3D3", "#D8C2A0") + rect(16, 12, 72, 30, "#7A5A2E", 3) + sign("咖啡", 52, 34.5, 21) + person("suhaimi", 180, 212, 1.3, arm="cheer", mood="happy", bust=True) + table(50, 316, 156) + wd("咖啡", 104, 156, 56) + cake(262, 156, 62)


def h6_01_p3():
    """爷爷同奶奶去散步。"""
    return park() + person("gpa", 150, 197, 1.2, legs="walk", mood="happy") + person("gma", 210, 197, 1.15, legs="walk", mood="smile")


# ---------------------------------------------------------------- 2 Masuk ke pasar Indonesia
def _market():
    return room("#EAF0F2", "#CFC9C0") + window(12, 14, 50, 50)


def rupiah(cx, cy, w=54, t="Rp"):
    return rect(cx - w / 2, cy - w * .24, w, w * .48, "#D9A7B0", 2, 1.8) + circ(cx, cy, w * .17, WHITE, 1.3) + sign(t, cx, cy + w * .07, w * .18, INK)


def h6_02_1():
    """第一步是了解当地用户的习惯和文化差异，先找二十个印尼用户聊一聊，才能精准地知道他们的需要。"""
    p = panel(92, 6, 254, 84, sign("中国", 124, 28, 16, SEAL) + wc("筷子", 122, 56, 44) + sign("≠", 158, 60, 26, INK) + sign("印尼", 194, 28, 16, SEAL) + wc("勺子", 194, 56, 44) + bar(224) + "".join(folk(240 + (i % 5) * 20, 38 + (i // 5) * 32, .9, (SEAL, INDIGO, JADE, SUN, PURPLE)[i % 5]) for i in range(10)))
    return _market() + p + left("aina", 70, "point") + person("wangdan", 150, 197, 1.0, mood="happy") + ni(262, "point", flip=True, s=1.0) + at("差异", 158, 48, 62, 40) + at("精准", 280, 48, 54, 36) + at("印", 194, 22, 20, 12, own=True)


def h6_02_2():
    """本地化不只是翻译语言，最容易被忽略的一环，是当地的支付方式和文化习惯。"""
    ring = lambda x, c: circ(x, 47, 16, "none", 9) + f'<circle cx="{x}" cy="47" r="16" fill="none" stroke="{c}" stroke-width="5.4"/>'
    p = ring(166, INDIGO) + ring(190, SEAL) + ring(214, JADE) + sign("语言", 158, 80, 13, INK) + sign("支付", 190, 22, 13, SEAL) + sign("习惯", 222, 80, 13, INK)
    return _market() + left("aina", 84) + ni(262) + say(196, 46, 150, 78, 254, 96, p) + wc("钱", 316, 44, 48) + at("环 忽略", 190, 47, 22)


def h6_02_3():
    """付款渠道要怎么改？ / 应该把电子钱包放在最前面，再用当地的货币显示价格。"""
    b = rect(156, 22, 68, 26, "#CFE8D6", 4, 1.6) + tr(rect(-9, -6, 18, 13, OCHRE, 2, 1.4) + circ(6, 0, 2, SUN, 1), 172, 35) + TICK(206, 35, .9) + rect(156, 54, 68, 20, WHITE, 4, 1.4) + rect(164, 59, 18, 11, INDIGO, 2, 1.2) + rect(156, 80, 68, 20, WHITE, 4, 1.4) + wc("钱", 173, 90, 16) + rect(156, 106, 68, 14, SUN, 3, 1.4) + sign("Rp 50.000", 190, 117, 10, INK)
    return _market() + left("aina", 74) + big_phone(190, 71, 84, b) + ni(286, "point", flip=True) + rupiah(304, 44, 74) + at("渠道", 190, 61, 40, 42) + at("货币", 304, 44, 42, 24)


def h6_02_4():
    """下周五要汇报进度，最大的风险是什么？ / 要留够三个月的运营资金，不要陷入跟别人比价格的竞争。"""
    pr = panel(68, 8, 84, 46, rect(76, 24, 68, 14, GREY_L, 4, 1.4) + rect(76, 24, 44, 14, JADE, 4, 1.4))
    hole = path("M280 78Q316 66 350 78L340 90H290Z", INK, 1) + tag("-50%", 316, 60, 15) + arrow("M316 20V42M307 34L316 44L325 34", 4.4)
    return room("#EAF0F2", "#CFC9C0") + pr + left("aina", 66) + person("zhengximo", 132, 197, 1.05, mood="smile") + ni(238, "wave") + say(218, 44, 96, 66, 240, 94, jar(196, 74, 1.05) + sign("3个月", 238, 51, 15, INK)) + hole + doc(316, 126, "法规", 42, 52) + at("进度 汇报", 110, 31, 44, 25) + at("运营", 196, 46, 20, 30) + at("陷入", 316, 56, 38, 38) + at("法规", 316, 126, 25, 30)


def _bank6(**k):
    return room("#E9EEF4", "#D2CEC8") + rect(14, 12, 74, 32, INDIGO, 3) + sign("银行", 51, 36, 23) + person("man", 76, 208, 1.12, bust=True, **k) + counter(4, 150, 154)


def h6_02_5():
    """我们推出了一款新基金，过去一年的收益达到了百分之八。 / 过去的收益未必代表将来。这款基金的风险大吗？"""
    return _bank6(mood="talk", arm="point") + chart(104, 8, 84, 60) + sign("8%", 134, 30, 17, SEAL) + ni(238, "point", flip=True) + say(276, 44, 130, 64, 246, 94, arrow("M226 60L248 44L262 50", 4) + line("M264 48L286 30M264 52L286 62", 2.6, GREY) + sign("？", 310, 54, 30, SEAL)) + doc(152, 124, "基金", 38, 46) + at("收益", 146, 38, 42, 30) + at("基金", 152, 124, 23, 27) + at("款", 152, 124, 23, 27) + at("未必", 276, 46, 60, 30)


def h6_02_6():
    """它主要投资股票，风险属于中等。 / 这笔钱两年后要用，期限太长不太合适。"""
    m = "".join(rect(108 + i * 26, 66 - h, 20, h, c, 1, 1.6) for i, (h, c) in enumerate(((16, JADE), (32, SUN), (50, SEAL)))) + pick(130, 28, 28, 42)
    st = line("M200 60L212 34L222 52L234 24L246 46L256 30", 3.4, SEAL)
    return _bank6(mood="talk", arm="wave") + panel(98, 8, 92, 66, m) + ni(262) + say(276, 44, 144, 64, 268, 94, day(240, 42, "两年", 50, 44, on=True) + ar(270, 42) + moneybag(322, 70, 1.2)) + tr(panel(192, 14, 74, 54, st), -44, 74) + at("中等", 144, 48, 18, 24) + at("股票 股市", 185, 116, 38, 28) + at("期限", 240, 42, 28, 26)


def h6_02_7():
    """还有一款期限一年的产品，收益低一些，但比较稳定。您更看重哪一点？ / 我更看重资金的安全。"""
    sh = shield(196, 46, 1.2) + sign("＞", 230, 54, 24, INK) + chart(248, 18, 60, 52)
    return _bank6(mood="talk", arm="point") + day(122, 38, "一年", 48, 46) + ni(248) + bub(sh, 246, 152, 252) + at("看重", 196, 46, 26, 30) + at("供给 供应 周期 循环")


def h6_02_8():
    """任何理财产品都不能承诺一定赚钱。 / 我想先看一下详细的产品说明，特别是费用和注意事项。"""
    d = rect(166, 14, 96, 108, WHITE, 3, 2) + sign("说明书", 214, 34, 17, INK) + "".join(sign(t, 184, 56 + i * 20, 13, SEAL) + line(f"M196 {51 + i * 20}H250", 2, GREY) for i, t in enumerate("一二三"))
    return _bank6(mood="talk", arm="point") + d + lens(248, 96, 1.2) + ni(302, "point", flip=True) + warn(124, 40, 1.2) + coins(108, 150, 3, 1.0) + at("事项", 214, 72, 52, 34) + at("理财", 108, 140, 16, 14) + at("上市 定价 房价 推销")


def h6_02_p1():
    """城市现代化了。"""
    old = old_house(20, 150, 90, 60)
    return outside(SUNNY, "#DAD3C6") + old + arrow("M126 50H162M148 36L164 50L148 64", 6) + "".join(building(180 + i * 56, 150, 48, h, "", w, b, door=False) for i, (h, w, b) in enumerate(((100, "#E3ECF5", INDIGO), (134, "#F3E3C9", SEAL), (84, "#E3F0E4", JADE)))) + person("gpa", 150, 197, 1.1, arm="point", mood="happy")


def h6_02_p2():
    """她穿着中式衣服。"""
    d = path("M-17 -72L-22 -30H22L17 -72L6 -76Q0 -70 -6 -76Z", SEAL, 2) + line("M0 -72Q8 -60 14 -56M14 -56V-32", 2, SUN) + circ(2, -66, 2, SUN, 1) + circ(12, -56, 2, SUN, 1) + circ(-8, -48, 4, SUN, 1)
    return room("#F9EDE0", "#E0C3A2") + lantern(50) + lantern(314) + person("woman", 180, 204, 1.4, arm="down", mood="happy") + tr(d, 180, 200, 1.36) + star(248, 60, 1.2) + star(112, 70, 1.0)


def h6_02_p3():
    """这个消息很重要！" 重要性 """
    return room("#EAF0F2", "#CFC9C0") + window(16, 14, 60, 56, "rain") + rect(196, 22, 120, 96, "#C9A57A", 3) + tr(rect(-34, -34, 68, 68, WHITE, 2, 1.8) + warn(0, -10, 1.1) + line("M-22 18H22M-22 26H12", 2.4, GREY), 256, 72) + person("teacher", 140, 197, 1.2, arm="point", mood="talk") + person("suhaimi", 70, 197, 1.05, arm="down", mood="worry")


# ---------------------------------------------------------------- 3 Beda pendapat di tim
def _meet(shelf=True):
    return room("#EDEBF2", "#CBC6CF") + (window(16, 14, 60, 56) if shelf else "")


def h6_03_1():
    """刘晓露想把细节做得更好，艾娜坚持按时上线。你打算怎么协调？ / 先确定共同的目标，其他的放到下一个版本再改。"""
    b = rect(164, 24, 50, 40, "#CFE8D6", 5, 1.8) + sign("1.0", 189, 51, 18, INK) + ar(220) + rect(248, 24, 50, 40, SKYW, 5, 1.8) + sign("2.0", 273, 51, 18, INK)
    return room("#EDEBF2", "#CBC6CF") + say(62, 40, 78, 56, 52, 92, lens(48, 36, 1.0) + star(80, 34, .8)) + person("liuxiaolu", 46, 197, 1.05, arm="point", mood="worry") + person("aina", 126, 197, 1.05, arm="wave", mood="worry") + clock(127, 44, 19, 9) + bolt(88, 122, .9) + ni(238, "wave") + bub(b, 232, 158, 242) + at("协调", 238, 130, 46, 66) + at("版本", 189, 44, 29, 24)


def h6_03_2():
    """她觉得自己的专业没有被尊重。 / 我会先公开认可两个人的专业，再回到用户反馈来讨论。"""
    p = panel(116, 8, 216, 82, unseen(lambda: person("liuxiaolu", 150, 112, .82, mood="happy", bust=True) + person("aina", 206, 112, .82, mood="happy", bust=True)) + star(150, 24, .7) + star(206, 24, .7) + bar(238) + stars(284, 32, 4, .7) + chatbox(284, 62, 1.0))
    return _meet() + p + boss(80, arm="point", mood="worry") + ni(250, "point", flip=True, s=1.0) + at("认可", 178, 50, 56, 38) + at("反馈", 284, 48, 40, 34)


def h6_03_3():
    """以后怎样才能避免类似的矛盾？ / 我会建立一个机制：开发以前，设计和开发一起开个会，把标准都确认清楚。"""
    p = panel(108, 8, 220, 82, meeting(156, 58, 1.0) + ar(204, 48) + gear(254, 46, 15) + gear(282, 60, 11, SUN) + TICK(302, 32, .9))
    return _meet() + p + boss(80, arm="point", mood="talk") + ni(238, "point", flip=True, s=1.0) + at("机制", 268, 50, 34, 30) + at("一向", 80, 130, 40, 60) + at("才能", 156, 50, 44, 36, own=True)


def h6_03_4():
    """如果做不完，你会怎么向上面汇报？ / 据我判断，最多还要一周。再提出两个方案，让领导决定。"""
    b = day(182, 42, "一周", 46, 44, on=True) + bar(212) + "".join(rect(x, 20, 32, 46, c, 3, 1.8) + sign(t, x + 16, 50, 19, INK) for x, c, t in ((222, "#CFE8D6", "一"), (264, "#FBE9D6", "二")))
    return office() + boss(82, 208, mood="talk", arm="point", bust=True) + table(8, 172, 154) + ni(238) + bub(b, 232, 156, 242) + at("职位 职务", 82, 124, 42, 44) + at("中旬", 182, 42, 25)


def h6_03_5():
    """你和艾娜意见不太一样，是怎么回事？ / 主要是分工不清楚，我们两个都以为数据分析是自己的职责，结果做了两遍。"""
    p = panel(104, 8, 228, 82, unseen(lambda: person(NI, 136, 112, .82, arm="point", bust=True) + person("aina", 300, 112, .82, arm="point", mood="talk", bust=True, flip=True)) + columns(178, 60, 34, 34, (.5, .7, 1)) + columns(230, 60, 34, 34, (.5, .7, 1)) + sign("＝", 221, 48, 16, SEAL))
    return _meet() + p + boss(80, arm="point", mood="talk") + ni(238, "wave", s=1.0) + at("分工 职责", 220, 44, 54, 34) + at("冲突", 220, 44, 54, 34)


def h6_03_6():
    """你们有没有当面沟通过？ / 沟通过一次，但是气氛有点尴尬，她觉得我在怀疑她的能力。"""
    drop = path("M0 -9Q8 2 0 7Q-8 2 0 -9Z", WATER, 1.4)
    return _meet(False) + window(150, 14, 60, 56, "rain") + person("aina", 100, 197, 1.2, arm="down", mood="worry", flip=True) + ni(256, "down", s=1.2, mood="worry") + tr(drop, 288, 92) + tr(drop, 70, 92) + say(98, 36, 60, 44, 100, 80, sign("……", 98, 40, 26, INK)) + say(262, 36, 60, 44, 258, 80, sign("？", 262, 47, 28, SEAL)) + at("尴尬 气氛", 178, 120, 60, 44) + at("当面", 178, 126, 122, 66)


def h6_03_7():
    """怎么做才能消除这个误会？ / 我打算主动请她喝杯咖啡，跟她解释我没有那个意思，同时纠正一下我说话的方式。"""
    b = wc("咖啡", 186, 44, 40) + bar(214) + chatbox(240, 42, 1.0, "#F1C9C2") + cross(240, 42, 10) + ar(262, 42, ) + chatbox(304, 42, 1.0)
    return _meet() + boss(78, arm="point", mood="talk") + ni(248, "wave") + bub(b, 248, 176, 252) + at("纠正", 272, 42, 52, 26) + at("消除", 240, 42, 22) + at("露", own=True)


def h6_03_8():
    """新项目的分工应该怎么定？ / 我建议开始以前先开个短会，把每个人负责的部分写清楚，再发给大家确认。"""
    rows = "".join(folk(142, 34 + i * 22, .8, c) + rect(158, 22 + i * 22, w, 13, c, 2, 1.3) for i, (c, w) in enumerate(((JADE, 70), (PURPLE, 52), (SEAL, 84))))
    return _meet() + panel(124, 8, 128, 80, rows) + big_phone(296, 56, 54, "".join(rect(278, 24 + i * 22, 36, 15, "#CFE8D6", 3, 1.2) + TICK(296, 31 + i * 22, .5) for i in range(3))) + boss(78, arm="wave", mood="happy") + ni(214, "point", flip=True, s=1.0) + at("倾听 听取", 78, 130, 42, 62) + at("立场")


def h6_03_p1():
    """据说这里有大熊猫。"""
    return outside(SUNNY, GRASS) + tree(38, 152, 1.1) + tree(330, 152, 1.2) + person("suhaimi", 112, 197, 1.15, arm="point", mood="talk") + person("liuxiaolu", 246, 197, 1.15, arm="cheer", mood="happy") + say(130, 42, 104, 62, 118, 90, wc("大熊猫", 130, 42, 50))


def h6_03_p2():
    """据新闻报道，明天会下大雪。"""
    b = "".join(flake6(x, y, 12) for x, y in ((214, 44), (256, 36), (298, 46))) + cloud(256, 66, .8, GREY_L)
    return room("#F6EBDD", "#E0CBA8") + tv(254, 104, 144, b, "新闻") + rect(180, 106, 150, 44, WOOD_D, 2) + person("wangdan", 104, 197, 1.2, arm="point", mood="talk")


def h6_03_p3():
    """据老人说，这棵树一百多岁了。"""
    big = rect(228, 74, 30, 80, "#A4714A", 2, 2.2) + circ(243, 40, 36, "#6FA56B", 2.2) + circ(212, 62, 26, "#6FA56B", 2) + circ(276, 62, 26, "#6FA56B", 2) + line("M236 90q4 16 0 30M250 100q-4 14 0 30", 1.8)
    return outside(SUNNY, GRASS) + big + tag("100+", 243, 122, 14) + person("elder", 140, 197, 1.2, arm="point", mood="talk") + person("girl", 80, 197, 1.2, arm="cheer", mood="happy")


# ---------------------------------------------------------------- 4 Privasi data
def _studio():
    return room("#E9E4F0", "#BFB6C6") + rect(12, 10, 88, 32, PURPLE, 3) + sign("节目", 56, 34.5, 24)


def _studio_talk(a="wave", m="talk", am="point"):
    return _studio() + person("man", 84, 208, 1.12, bust=True, arm=am, mood=m) + headset(84) + person(NI, 276, 208, 1.12, bust=True, arm=a) + headset(276) + table(20, 340, 154) + mic(132, 154, 1.1) + mic(228, 154, 1.1)


def h6_04_1():
    """很多应用收集用户的数据，隐私还安全吗？ / 应该只收集必要的数据，而且要先得到用户本人同意。"""
    b = big_phone(214, 46, 40, lock(214, 46, .9)) + ar(242) + rect(270, 22, 56, 26, JADE, 6, 1.8) + sign("同意", 298, 42, 19) + folk(298, 72, .9, INDIGO)
    return _studio_talk() + say(264, 44, 164, 76, 276, 98, b) + at("多媒体 新媒体", 180, 134, 58, 26) + at("隐藏", 214, 46, 22, 34)


def h6_04_2():
    """看都不看就点了“同意”。 / 应用应该把规则写得简单透明，让用户随时可以关掉，也可以删除自己的数据。"""
    page = rect(196, 14, 44, 60, "#EAF5FA", 2, 1.8) + sign("规则", 218, 32, 14, INK) + line("M204 42H232M204 52H226M204 62H230", 1.8, GREY) + line("M200 18L208 18M200 22L204 22", 1.8, WHITE)
    sw = rect(256, 22, 40, 20, GREY_L, 10, 1.8) + circ(267, 32, 9, WHITE, 1.8) + rect(266, 54, 20, 22, GREY, 2, 1.6) + line("M262 53H290M272 60V70M280 60V70", 2)
    return _studio_talk("wave") + say(260, 44, 160, 78, 276, 98, page + bar(248) + sw + TICK(314, 46, .9)) + at("透明", 218, 44, 26, 34) + at("议论 谈论 争论", 180, 134, 58, 26)


def h6_04_3():
    """您对年轻听众用手机有什么建议？ / 不要被动地消耗时间，要做手机的主人。"""
    a = big_phone(218, 46, 34, "") + unseen(lambda: person("teenb", 194, 78, .5, mood="sleep", bust=True)) + line("M206 54Q212 46 220 50", 2, SEAL) + cross(208, 46, 12)
    c = unseen(lambda: person("teenb", 294, 82, .66, arm="cheer", mood="happy", bust=True))
    return _studio_talk("wave", am="point") + say(258, 44, 158, 78, 276, 98, a + ar(240) + c) + at("被动 消耗", 208, 46, 28, 34) + at("交际", 180, 134, 58, 26)


def h6_04_4():
    """您自己每天花多少时间看手机？ / 我特意给自己规定每天最多看一个小时，让头脑保持清醒。"""
    b = big_phone(200, 44, 28, "") + clock(238, 44, 18, 1) + ar(264) + unseen(lambda: person(NI, 312, 84, .56, bust=True)) + bulb(312, 26, .42)
    return _studio_talk("wave", "happy") + say(264, 44, 162, 78, 276, 98, b) + at("特意", 222, 44, 38, 30) + at("头脑 清醒", 312, 46, 22, 32)


def _hotline(m="talk"):
    return halves(work(-4, 186), cosy(180, 188), 182) + person("man", 70, 208, 1.12, arm="phone", mood=m, bust=True) + handset(80, 110) + counter(4, 150, 154)


def h6_04_5():
    """系统发现您的账号昨晚在外地有一次异常登录，是您本人吗？ / 不是我本人。我昨晚一直在家。"""
    mp = panel(18, 8, 146, 76, line("M34 66Q70 20 110 40T150 24", 2, GREY_L) + circ(50, 58, 6, JADE, 1.6) + path("M128 54Q112 34 128 28Q144 34 128 54Z", SEAL, 1.8) + warn(100, 58, .8))
    return _hotline() + mp + ni(262, "phone") + held(NI, 262) + say(290, 40, 96, 56, 268, 92, wc("家", 274, 40, 36) + moon(314, 36, 9)) + at("异常", 114, 48, 46, 34) + at("定位", 128, 42, 16, 18)


def h6_04_6():
    """您的密码可能已经被别人知道了，我们暂时限制了账号的支付功能。 / 我现在应该怎么做？"""
    k = panel(18, 8, 146, 76, rect(32, 26, 74, 28, WHITE, 4, 1.8) + "".join(dot(44 + i * 16, 40, 4) for i in range(4)) + lock(134, 44, 1.2, c=SEAL))
    return _hotline() + k + ni(262, "phone", mood="worry") + held(NI, 262) + ask(312, 40, 272, 90) + rect(196, 26, 40, 26, INDIGO, 3, 1.8) + line("M196 34H236", 4) + cross(216, 39, 11)


def h6_04_7():
    """手机短信里的数字，任何人问您都不要透露。 / 那我最近的订单和地址会不会被看到？"""
    c =  panel(18, 8, 146, 76, rect(28, 24, 66, 38, "#CFE8D6", 6, 1.8) + sign("6294", 61, 50, 20, INK) + ar(100, 44) + folk(142, 50, 1.4, GREY) + cross(112, 44, 11))
    return _hotline() + c + ni(262, "phone", mood="worry") + held(NI, 262) + say(290, 40, 104, 60, 270, 92, carton(268, 58, .56) + paper(314, 40, 34, 44, "订单", 3)) + at("透露", 98, 44, 58, 28) + at("订单", 316, 40, 19, 24)


def h6_04_8():
    """请确认一下您的手机号码，以便我们及时通知您。 / 以后再有异常情况，请第一时间通知我。"""
    return _hotline("happy") + panel(18, 8, 146, 76, clock(52, 44, 24, 3, 30) + ar(84) + shield(134, 46, 1.2)) + ni(262, "phone") + held(NI, 262) + big_phone(320, 60, 48, wc("电话", 320, 46, 24) + sign("138…", 320, 76, 12, INK)) + at("以便", 320, 58, 26, 42)


def h6_04_p1():
    """看到礼物，她不禁笑了。"""
    return room("#F9E6DA", "#E0C3A2") + lantern(44) + person("liuxiaolu", 190, 200, 1.3, arm="hold", mood="laugh", hold=wd("礼物", 0, 12, 34)) + heart(254, 66, 1.1) + heart(128, 78, .9) + wc("花", 300, 120, 60)


def h6_04_p2():
    """他亲眼看到了大熊猫。"""
    return  outside(SUNNY, GRASS) + tree(34, 152, 1.1) + tree(336, 150, .9) + wd("大熊猫", 254, 186, 108) + person("suhaimi", 112, 197, 1.2, arm="cheer", mood="laugh") + star(160, 56, 1.0)


def h6_04_p3():
    """下雨了，妈妈特意来接我。"""
    return outside("#BFC9D2", "#B4B2AE") + cloud(60, 30, 1.0, GREY_L) + cloud(300, 28, 1.0, GREY_L) + drops(14, 50, 350, 150, 26) + building(20, 150, 88, 96, "学校", "#F3E3C9", SEAL) + person("mom", 212, 197, 1.2, arm="hold", mood="happy") + wd("伞", 236, 128, 96) + person("boy", 266, 197, 1.25, arm="cheer", mood="laugh")


# ---------------------------------------------------------------- 5 Produk kita ditiru
def app_(cx, cy, w=48, price="", c=INDIGO):
    """our product on a phone"""
    return big_phone(cx, cy, w, rect(cx - w * .32, cy - w * .5, w * .64, w * .3, c, 2, 1.2) + columns(cx - w * .24, cy + w * .3, w * .5, w * .3, (.5, .8, 1)) + (tag(price, cx, cy + w * .5, w * .2) if price else ""))


def h6_05_1():
    """那家大公司的新产品跟我们的几乎一样，价格便宜一半，要不要也降价？ / 我觉得不应该降价。"""
    return  room("#E8EEF2", "#CFC9C0") + window(12, 14, 48, 50) + app_(124, 58, 56, "100") + sign("≈", 168, 64, 28, SEAL) + app_(210, 58, 56, "50") + boss(74, mood="worry", arm="point") + ni(276, "wave") + say(296, 40, 108, 56, 282, 92, tag("100", 277, 40, 14) + arrow("M324 24V52M314 43L324 54L334 43", 4.4) + line("M308 24L340 56", 7, WHITE) + line("M308 24L340 56", 4, INK)) + at("策略", 300, 38, 48, 28)


def h6_05_2():
    """老用户会不会都去用那个模仿我们的产品？ / 核心功能别人很容易抄，但是老用户对我们的信任，他们拿不走。"""
    b = circ(192, 44, 26, SKYW, 2) + circ(192, 44, 12, SEAL, 2) + ar(224) + paper(264, 44, 34, 46, "", 4) + paper(276, 48, 34, 46, "", 4)
    h = "".join(folk(300 + i * 18, 140 + (i % 2) * 6, 1.1, c) for i, c in enumerate((SEAL, INDIGO, JADE)))
    return plain() + boss(84, mood="worry", arm="point") + ni(238) + bub(b, 236, 142, 242) + h + heart(318, 104, 1.2) + at("核心", 192, 44, 15) + at("抄 模仿", 270, 46, 28, 28)


def h6_05_3():
    """接下来应该把钱花在哪儿？ / 花在提高体验上，比如把客服做得更好。好的体验才能支撑我们长期发展。"""
    hand = rect(170, 58, 100, 9, WOOD, 2, 1.6) + "".join(rect(x, 67, 10, 22, c, 1, 1.5) for x, c in ((180, SEAL), (215, SEAL), (250, SEAL))) + building(220, 58, 34, 40, "", "#E3ECF5", INDIGO, door=False)
    return plain() + panel(108, 6, 226, 88, moneybag(136, 76, 1.1) + tr(hand, -4, 0) + unseen(lambda: person("woman", 300, 122, .86, mood="happy", bust=True)) + line("M287 40Q287 26 300 26Q313 26 313 40", 3) + rect(284, 36, 6, 10, INK, 2, 1) + rect(310, 36, 6, 10, INK, 2, 1)) + boss(76, mood="talk", arm="point") + ni(238, "point", flip=True, s=1.0) + at("支撑", 216, 72, 52, 20)


def h6_05_4():
    """应该先看哪个数字？ / 先看三十天以后还活跃的用户有多少。"""
    b = day(182, 42, "30天", 46, 44, on=True) + ar(210) + "".join(folk(248 + i * 20, 52, 1.0, c) for i, c in enumerate((SEAL, INDIGO, JADE))) + line("M240 26l-4 -7M258 24v-8M276 24v-8M298 26l4 -7", 2.6, SUN)
    return office() + boss(82, 208, mood="talk", arm="point", bust=True) + table(8, 172, 154) + ni(238) + bub(b, 236, 160, 242) + at("活跃", 268, 44, 36, 28) + at("设想 策划", 238, 44, 82, 34)


def h6_05_5():
    """看到了吧？推出了一款跟我们几乎一样的产品。 / 他们只模仿了表面，很难取代我们跟老用户的关系。"""
    return plain() + app_(128, 56, 54, "", INDIGO) + app_(192, 56, 54, "", SEAL) + sign("新", 192, 42, 13) + boss(78, mood="worry", arm="point", s=1.05) + ni(256) + say(292, 40, 108, 60, 264, 92, folk(262, 48, 1.2, JADE) + heart(290, 40, .9) + folk(318, 48, 1.2, INDIGO)) + at("取代", 192, 56, 29, 46) + at("崭新", 192, 56, 29, 46)


def h6_05_6():
    """新用户增长已经下降了，排名也掉到了第五。 / 短期内虽受影响，但我们没必要跟他们比价格，要把服务做得更好。"""
    rows = "".join(rect(206, 14 + i * 15, 92, 12, SUN if i == 4 else WHITE, 2, 1.2) + sign(str(i + 1), 214, 24 + i * 15, 10, INK) + line(f"M224 {20 + i * 15}H{290 - i * 8}", 3, SEAL if i == 4 else GREY) for i in range(5))
    return plain() + chart(98, 10, 88, 74, up=False) + panel(198, 8, 108, 84, rows) + boss(74, mood="worry", arm="point") + ni(248, "wave", s=1.02) + at("排名", 252, 80, 54, 14) + at("虽", 142, 47, 46, 38)


def h6_05_7():
    """具体打算怎么做？ / 我打算推出一个会员系列，给老用户更多福利。"""
    cards = "".join(rect(164 + i * 30, 24 + i * 6, 46, 30, c, 4, 1.8) + star(177 + i * 30, 38 + i * 6, .55) for i, c in enumerate((GREY_L, SUN, SEAL))) + ar(276) + wc("礼物", 322, 42, 34)
    return plain() + boss(78, mood="talk", arm="point") + ni(244) + say(248, 44, 192, 66, 248, 94, cards) + at("系列", 218, 44, 56, 26) + at("福利", 322, 42, 21) + at("打造")


def h6_05_8():
    """预期多久能看到效果？ / 成本主要是两个工程师三个月的工资，我预期半年以后用户数量能恢复增长。"""
    b = "".join(unseen(lambda x=x: person("man", x, 78, .54, bust=True)) + path(f"M{x - 9} 34Q{x} 20 {x + 9} 34Z", SUN, 1.6) for x in (172, 200)) + bar(220) + sign("半年", 244, 50, 18, SEAL) + chart(268, 20, 54, 48)
    return office() + boss(82, 208, mood="talk", arm="point", bust=True) + table(8, 172, 154) + ni(238) + bub(b, 240, 178, 242) + at("预期", 294, 44, 30, 27) + at("潜力", 186, 44, 32, 28)


def h6_05_p1():
    """虽很冷，但他还在跑步。"""
    return outside("#D5E0EA", WHITE) + flakes(14, 16, 350, 150, 34) + tree(40, 152, 1.0) + runner("wangdan", 190, 197, 1.3) + thermo(310, 60, 1.3) + line("M120 120H90M116 140H94", 2.8, GREY)


def h6_05_p2():
    """房子虽小，却很舒服。"""
    return room("#F6EBDD", "#E0CBA8") + window(244, 20, 60, 50, "night") + light(150) + sofa(50, 190) + person("liuxiaolu", 150, 180, 1.1, legs="sit", mood="happy", arm="hold", hold=mug(0, 6, 16)) + wd("猫", 258, 192, 54) + heart(206, 70, .9)


def h6_05_p3():
    """他虽老，但很健康。"""
    return outside(SUNNY, GRASS) + mount(210, 152, 2.2) + person("gpa", 150, 197, 1.25, arm="cheer", mood="laugh") + flag(282, 100)
