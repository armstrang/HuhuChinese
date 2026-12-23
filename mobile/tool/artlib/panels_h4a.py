"""HSK 4, chapters 1 to 5: eleven pictures a chapter (see panels_h3a.py; the pieces are in sets.py)"""

from .sets import *  # noqa: F401,F403


# ---------------------------------------------------------------- 1 Tukar atau retur barang
def _shoes():
    sh = "".join(rect(20, y, 116, 6, WOOD_D, 1) for y in (74, 104)) + "".join(wd("鞋", 42 + i * 36, 74, 30) for i in range(3)) + "".join(tr(wd("鞋", 0, 0, 30).replace(SEAL, c), 42 + i * 36, 104) for i, c in enumerate((INDIGO, OCHRE, JADE)))
    return room("#F1EAE0", "#D9CDBB") + rect(26, 8, 104, 34, SEAL, 3) + sign("鞋店", 78, 34.5, 26) + sh


def leather(cx, base, w=44):
    """the black leather shoes of the story"""
    return tr(wd("鞋", 0, 0, w).replace(SEAL, "#4A3F3A"), cx, base)


def h4_01_1():
    """这双鞋有什么问题吗？ / 这双鞋有点小，我想换大一号的。"""
    return (_shoes() + desk("woman", mood="talk") + leather(128, 151, 40) + person(NI, 212, 197, 1.12, arm="point", flip=True) + person("liuxiaolu", 326, 197, 1.05, mood="smile")
            + say(248, 42, 124, 58, 218, 92, leather(212, 56, 30) + arrow("M234 44H254M247 36L255 44L247 52", 4) + leather(284, 60, 46)) + at("商品", 78, 86, 66, 36))


def h4_01_2():
    """您带购物小票了吗？ / 小票带来了。"""
    return (_shoes() + desk("woman", arm="point", mood="talk") + paper(166, 112, 34, 52, "", 4) + person(NI, 214, 197, 1.12, arm="point", flip=True) + person("liuxiaolu", 300, 197, 1.12, mood="happy") + leather(128, 151, 36)
            + at("购物", 166, 112, 26, 34))


def h4_01_3():
    """店里正好还有一双大一号的，您现在试一下，还是直接拿走？ / 我先试穿一下。"""
    return (_shoes() + person("woman", 172, 197, 1.12, arm="point", mood="happy") + shoe_box(226, 197, 58) + leather(226, 164, 46) + person(NI, 300, 200, 1.12, legs="sit") + rect(266, 182, 70, 8, INDIGO, 3) + line("M274 190V202M328 190V202", 3.4) + at("直接", 226, 160, 40))


def h4_01_4():
    """钱三个工作日以内会回到您的卡上。 / 如果不合适，我就把钱拿回来。"""
    ds = "".join(day(x, 34, t, 40, 40) for x, t in ((168, "1"), (212, "2"), (256, "3")))
    return (_shoes() + ds + arrow("M282 34H300M293 26L301 34L293 42", 4) + wc("信用卡", 330, 34, 40) + desk("woman", mood="talk", arm="point") + person(NI, 214, 197, 1.05, arm="wave") + person("liuxiaolu", 304, 197, 1.05, mood="happy") + at("以内", 212, 34, 74, 28) + at("复杂"))


def h4_01_5():
    """今天穿的时候鞋底突然坏了。"""
    left = area(-4, -4, 206, 154, "#E8EDF2") + area(-4, 150, 206, 60, WALK) + line("M0 150H200", 1.6)
    right = area(200, -4, 170, 154, "#F1EAE0") + area(200, 150, 170, 60, "#D9CDBB") + line("M200 150H360", 1.6) + rect(238, 10, 92, 32, SEAL, 3) + sign("鞋店", 284, 34, 24)
    sole = path("M22 96L30 108L86 104L88 94Z", "#2A2220", 1.6)
    return (halves(left, right, 200) + panel(10, 14, 96, 104, tr(wd("鞋", 0, 0, 68).replace(SEAL, "#4A3F3A"), 58, 78) + tr(sole, 2, -2) + bars(86, 52, .9)) + person(NI, 146, 197, 1.12, arm="phone") + held(NI, 146) + person("woman", 284, 208, 1.12, arm="phone", mood="talk", bust=True) + handset(294, 110) + counter(212, 366, 154)
            + at("质量", 58, 70, 48, 50) + at("底", 58, 98, 40, 16) + at("后悔", 146, 120, 40, 60))


def h4_01_6():
    """一个月以内都可以免费修理。 / 是上周一购买的，小票我还留着。"""
    cal = panel(16, 10, 112, 86, "".join(rect(24 + (i % 7) * 14, 26 + (i // 7) * 16, 11, 12, SUN if i == 8 else GREY_L, 2, 1) for i in range(28)) + rect(16, 10, 112, 11, SEAL, 4, 1.4))
    return (halves(work(-4, 188), cosy(180, 190)) + cal + person(NI, 98, 200, .96, arm="hold", hold=paper(0, 0, 22, 30, "", 3)) + person("woman", 270, 208, 1.12, arm="phone", mood="happy", bust=True) + handset(280, 110) + counter(200, 366, 154) + say(276, 44, 76, 56, 272, 98, wrench(262, 42, .9, 30) + wc("鞋", 294, 46, 34)) + at("修", 276, 44, 40, 34) + at("购买", 82, 56, 60, 46))


def h4_01_7():
    """您明天下午能把鞋送到店里来吗？师傅那天就能修好。"""
    return (_shoes() + person("elder", 178, 208, 1.12, arm="point", mood="smile", bust=True) + table(140, 268, 154) + tr(wd("鞋", 0, 0, 56).replace(SEAL, "#4A3F3A"), 232, 153) + wrench(222, 102, .9, -40) + person(NI, 322, 197, 1.12, arm="wave", flip=True) + day(268, 36, "明天", 48, 44, on=True) + at("师傅", 178, 126, 36, 44))


def h4_01_8():
    """您还有什么想问的吗？ / 下周一我要穿它去面试。"""
    intv = unseen(lambda: person("zhengximo", 296, 88, .62, mood="smile", bust=True)) + rect(270, 74, 54, 6, WOOD, 1, 1.4)
    return (halves(cosy(-4, 188), work(180, 190)) + person("woman", 76, 208, 1.12, arm="phone", mood="happy", bust=True) + handset(86, 110) + counter(4, 172, 154) + leather(136, 151, 38) + TICK(134, 112, 1.0) + person(NI, 236, 197, 1.12, arm="phone") + held(NI, 236) + say(282, 48, 118, 70, 244, 94, day(248, 46, "一", 36, 40, on=True) + intv) + at("面试", 296, 48, 38, 34) + at("实在"))


def h4_01_p1():
    """在老师的帮助下，他考试合格了。"""
    return (room("#EDF0EA") + board(16, 14, 96, 60, "考试", 30) + person("teacher", 88, 197, 1.2, arm="wave", mood="happy") + person("suhaimi", 220, 197, 1.2, arm="cheer", mood="laugh") + panel(262, 22, 82, 92, paper(303, 62, 56, 64, "", 3)) + tr(rect(-26, -13, 52, 26, "none", 3, 2).replace(INK, SEAL) + sign("合格", 0, 7, 20, SEAL), 304, 94, 1, rot=-8) + at("合格", 304, 76, 40, 40))


def h4_01_p2():
    """在交流中学汉语。"""
    return (room("#F6EBDD") + person("aina", 104, 197, 1.2, arm="point", mood="talk") + person("wangdan", 262, 197, 1.2, arm="wave", mood="happy") + say(116, 42, 84, 48, 110, 84, text="你好", size=24) + say(256, 42, 84, 48, 262, 84, text="你好", size=24) + at("交流", 184, 42, 124, 34))


def h4_01_p3():
    """在工作上，她很努力。"""
    return (office() + person("liuxiaolu", 150, 208, 1.2, mood="smile", bust=True) + table(60, 286, 156) + screen(228, 156, 74, line("M210 116H246M210 124H246M210 132H232", 2, GREY)) + "".join(paper(98 + i * 5, 138 - i * 3, 40, 34, "", 3) for i in range(3)) + star(190, 60, 1.6) + at("老是"))


# ---------------------------------------------------------------- 2 Wawancara magang
def _bossroom(shelf=True):
    row = lambda y, cs: "".join(rect(117 + i * 11, y + (i % 2) * 3, 9, 28 - (i % 2) * 3, c, 1, 1.1) for i, c in enumerate(cs))
    return room("#E9EDF1", "#CBC6BE") + window(14, 12, 74, 60) + (rect(112, 12, 54, 74, WOOD_D, 2) + row(18, (INDIGO, SEAL, WHITE, JADE)) + row(52, (OCHRE, WHITE, INDIGO, SEAL)) if shelf else "")


def _interview(mood="talk", arm="down", shelf=True):
    return _bossroom(shelf) + boss(92, 208, mood=mood, arm=arm, bust=True) + table(20, 208, 154) + paper(142, 142, 34, 20, "", 2)


def h4_02_1():
    """请先介绍一下你自己和以前的工作经历。 / 我在饭店工作过一年，负责服务客人。"""
    me = unseen(lambda: person(NI, 236, 86, .66, arm="point")) + wd("面条", 266, 48, 26) + unseen(lambda: person("elder", 290, 100, .66, bust=True, mood="happy")) + rect(258, 72, 58, 5, WOOD, 1, 1.4)
    return (_interview(shelf=False) + rect(112, 14, 76, 32, SEAL, 3) + sign("招聘", 150, 38, 23) + person(NI, 244, 200, 1.12, legs="sit") + rect(212, 182, 64, 8, INDIGO, 3) + say(264, 52, 112, 82, 248, 106, me) + at("招聘", 150, 30, 44, 22) + at("经历 经验 负责", 264, 52, 58, 44) + at("应聘"))


def h4_02_2():
    """你为什么想来我们公司工作？ / 我会说三种语言。"""
    langs = "".join(say(x, 34, 48, 34, x, 58, text=t, size=17) for x, t in ((206, "你好"), (262, "Hi"), (318, "Halo")))
    pot = path("M322 150L326 130H350L354 150Z", SEAL, 1.8) + line("M338 130V104", 2.6, JADE) + ell(330, 112, 7, 4, "#5E9E6E", 1.4) + ell(346, 106, 7, 4, "#5E9E6E", 1.4) + circ(338, 98, 6, SUN, 1.4)
    return (room("#E9EDF1", "#CBC6BE") + window(14, 12, 74, 60) + chart(100, 12, 74, 56) + boss(92, 208, mood="smile", bust=True) + table(20, 208, 154) + langs + person(NI, 262, 200, 1.12, legs="sit", arm="wave") + rect(230, 182, 64, 8, INDIGO, 3) + pot + laptop(150, 154, 54) + at("种", 338, 122, 24, 34, own=True) + at("技术", 150, 136, 34, 26))


def h4_02_3():
    """公司会教新同事吗？我们组大概有多少人？"""
    grp = "".join(folk(222 + (i % 6) * 21, 38 + (i // 6) * 28, 1.0, (INDIGO, SEAL, JADE)[i % 3]) for i in range(12))
    return (_interview("smile", "point") + person(NI, 252, 200, 1.12, legs="sit") + rect(220, 182, 64, 8, INDIGO, 3) + say(276, 46, 146, 76, 256, 104, grp) + at("组", 276, 46, 74, 40))


def h4_02_4():
    """你最快什么时候可以来上班？ / 下周一就可以来上班。 / 三天以内通知你结果！"""
    return (_interview() + person(NI, 246, 197, 1.12, arm="wave") + say(276, 42, 120, 58, 254, 92, day(246, 42, "一", 40, 42, on=True) + wc("办公室", 304, 42, 46)) + at("结果"))


def h4_02_5():
    """你通过了面试，我们想正式请你来公司上班。 / 太好了，谢谢您！"""
    return (halves(work(-4, 188), cosy(180, 190)) + boss(82, arm="phone", mood="happy") + held("zhengximo", 82) + say(82, 42, 104, 54, 84, 88, paper(58, 42, 34, 42, "", 3) + TICK(88, 46, 1.3)) + person(NI, 266, 197, 1.12, arm="cheer") + star(308, 60, 1.2) + star(226, 56, .9) + at("正式", 82, 42, 54, 32))


def h4_02_6():
    """你需要带护照和学生证来公司。前三个月每月三千。 / 希望至少能有三千五。"""
    return (halves(work(-4, 188), cosy(180, 190)) + boss(82, arm="phone", mood="talk") + held("zhengximo", 82) + say(88, 42, 156, 58, 86, 88, wc("护照", 30, 42, 36) + rect(52, 26, 46, 32, SKYW, 3, 1.6) + circ(63, 38, 5, "#E7BE98", 1.2) + sign("学生证", 76, 55, 12, INK) + tag("三千", 134, 42, 18)) + person(NI, 266, 197, 1.12, arm="phone") + held(NI, 266) + say(276, 42, 92, 50, 268, 92, tag("三千五", 276, 42, 19))
            + at("证", 75, 42, 28, 24) + at("收入", 134, 42, 28, 20) + at("至少", 276, 42, 46, 24) + at("考虑 首先"))


def h4_02_7():
    """我们可以给你三千二，三个月以后再根据你的表现提高工资。 / 可以接受。"""
    return (halves(work(-4, 188), cosy(180, 190)) + boss(82, arm="phone", mood="smile") + held("zhengximo", 82) + chart(16, 12, 88, 58) + tag("三千二", 142, 42, 17) + person(NI, 266, 197, 1.12, arm="phone") + held(NI, 266) + say(276, 42, 64, 48, 268, 92, TICK(268, 44, 1.3)) + at("表现", 60, 40, 50, 34) + at("接受", 276, 42, 38, 28) + at("适应"))


def h4_02_8():
    """那你下周一能来公司吗？ / 我下周一一定准时到。"""
    return (outside("#F3E6D2", "#D9D1C7") + sun(40, 40, 12) + building(118, 150, 138, 138, "公司", "#E3ECF5", INDIGO) + clock(300, 46, 26, 9) + boss(224, s=1.0, arm="wave", mood="happy") + person(NI, 84, 197, 1.05, arm="wave") + black_bag(52, 190, .6) + at("好好"))


def h4_02_p1():
    """根据天气，她带了伞。"""
    return (outside("#C6CFD7", "#B9B8B4") + cloud(66, 34, 1.0, GREY_L) + cloud(300, 30, 1.0, GREY_L) + drops(20, 56, 340, 146, 24) + big_phone(80, 104, 52, wc("下雨", 80, 104, 38)) + person("aina", 216, 197, 1.2, arm="point", mood="smile") + wd("伞", 262, 112, 88))


def h4_02_p2():
    """根据地图，我们往左走。"""
    return (outside(SUNNY, "#E3DACB") + building(256, 150, 90, 92, "银行", "#E3ECF5", INDIGO) + tree(40, 154, 1.0) + wc("地图", 176, 46, 74) + person("suhaimi", 206, 197, 1.15, arm="point", mood="happy", flip=True) + person("liuxiaolu", 272, 197, 1.12, mood="smile") + arrow("M150 172H84M98 160L84 172L98 184", 7))


def h4_02_p3():
    """根据成绩，他是第一。"""
    pod = rect(140, 156, 80, 46, WOOD, 2) + sign("一", 180, 190, 30, SEAL) + rect(60, 172, 80, 30, WOOD_D, 2) + sign("二", 100, 196, 22) + rect(220, 180, 80, 24, WOOD_D, 2) + sign("三", 260, 199, 20)
    return (room("#EDF0EA") + lantern(40) + lantern(320) + pod + person("wangdan", 180, 156, 1.12, arm="cheer", mood="laugh") + person("aina", 100, 172, 1.0, mood="happy") + person("suhaimi", 262, 180, .98, arm="wave", mood="happy"))


# ---------------------------------------------------------------- 3 Sewa apartemen
def _flat_pic(x, y, s=1.0):
    """a living room for rent: sofa, lamp, window"""
    return tr(rect(0, 0, 120, 70, "#F6EBDD", 3, 1.8) + rect(12, 10, 28, 24, SKYW, 1, 1.4) + rect(46, 34, 52, 18, JADE, 5, 1.6) + rect(42, 40, 10, 18, JADE, 3, 1.4) + rect(92, 40, 10, 18, JADE, 3, 1.4) + line("M110 60V24", 2) + path("M103 26L106 14H114L117 26Z", SUN, 1.4) + line("M0 60H120", 1.4), x, y, s)


def _agency(ads=True):
    return room("#EEF1EC", "#D6D0C2") + rect(16, 10, 108, 34, INDIGO, 3) + sign("出租", 70, 36.5, 26) + "".join(panel(20 + i * 36, 54, 32, 34, wc(h, 36 + i * 36, 71, 24)) for i, h in enumerate(("房子", "楼", "家") if ads else ()))


def h4_03_1():
    """您想租哪种房子？ / 我想找地铁站附近的房子，一个房间加一个客厅。"""
    m = rect(300, 40, 26, 26, INDIGO, 3, 1.6) + sign("地铁", 313, 58, 12)
    return (_agency() + desk("man", mood="talk") + person(NI, 222, 197, 1.12) + say(248, 44, 172, 74, 228, 94, _flat_pic(168, 12, .92) + m) + at("客厅", 222, 44, 56, 34) + at("交通", 313, 52, 22) + at("出租", 70, 27, 60, 22) + at("目前"))


def h4_03_2():
    """这个房子每月三千五，家具都有。 / 房租里有没有水电费？"""
    big = rect(118, 8, 170, 92, "#F6EBDD", 4, 2) + window(128, 16, 40, 40) + rect(190, 52, 66, 22, JADE, 6) + rect(184, 60, 12, 22, JADE, 4) + rect(250, 60, 12, 22, JADE, 4) + rect(128, 68, 40, 5, WOOD, 1, 1.6) + line("M134 73V92M162 73V92", 2.4) + line("M118 92H288", 1.4)
    return (_agency(False) + tr(big, 14, 0) + tag("三千五", 332, 26, 15) + desk("man", arm="point", mood="talk") + person(NI, 244, 197, .94) + say(312, 86, 74, 40, 264, 118, wc("水", 294, 86, 26) + bolt(324, 86, .9)) + at("家具", 238, 66, 48, 24) + at("房租", 332, 26, 32, 18) + at("费", 312, 86, 40, 24) + at("窗户", 162, 36, 24, 26) + at("另外"))


def h4_03_3():
    """先交一个月的房租，另外再交一个月的钱放在房东那儿。 / 我明天下午三点有空。"""
    land = unseen(lambda: person("gma", 186, 132, .78, mood="smile", bust=True))
    return (_agency() + desk("man", arm="point", mood="talk") + panel(136, 8, 88, 92, note(186, 28, "三千五", HUNDRED, .8) + arrow("M186 42V52M180 47L186 53L192 47", 3) + land) + person(NI, 262, 197, 1.12, arm="wave") + say(296, 42, 104, 54, 270, 92, day(270, 42, "明天", 40, 40) + clock(320, 42, 19, 3)) + at("房东", 186, 80, 28, 26) + at("交", 186, 28, 28, 18) + at("空", 296, 42, 54, 32, own=True))


def h4_03_4():
    """来看房子的时候请带上护照。 / 也想先仔细看看上面写的条件。"""
    return (_agency() + desk("man", arm="point", mood="happy") + wd("护照", 146, 152, 24) + person(NI, 226, 197, 1.12) + say(270, 46, 128, 76, 234, 94, paper(250, 46, 48, 60, "条件", 3) + f'<circle cx="292" cy="42" r="17" fill="{SKYW}" stroke="{INK}" stroke-width="3.4"/>' + line("M304 55L316 68", 5, WOOD_D)) + at("条件", 250, 46, 32, 38))


def h4_03_5():
    """欢迎入住！这是两把钥匙，一大一小。 / 谢谢，门能打开。"""
    return (room("#EDE6DC", "#CFC4B2") + porch(254, 88) + person("gma", 94, 197, 1.2, arm="point", mood="happy") + wc("钥匙", 158, 84, 48) + wc("钥匙", 154, 116, 28) + person(NI, 222, 197, 1.12, arm="point") + suitcase(186, 197, 1.2) + at("钥匙", 157, 96, 36, 36) + at("入住", 258, 130, 70, 66))


def h4_03_6():
    """房间里的家具我们一起检查一下。 / 沙发这儿有点破，我拍张照片。"""
    sofa = rect(150, 112, 152, 60, JADE, 12) + rect(136, 132, 26, 54, JADE, 9) + rect(290, 132, 26, 54, JADE, 9) + line("M226 116V170", 1.8) + path("M252 130L258 138L250 142L262 148L254 156", "none", 3.4) + ell(258, 146, 9, 5, "#F3E3C9", 1.4)
    return (room("#F6EBDD", "#DDC9A8") + window(20, 14, 62, 58) + sofa + person("gma", 80, 197, 1.12, mood="worry") + person(NI, 330, 197, 1.05, arm="point", flip=True) + handset(292, 108) + line("M284 100l-10 -6M282 112h-12", 2.6, SUN) + at("破", 256, 143, 24, 22) + at("拍", 300, 112, 26))


def h4_03_7():
    """垃圾每天晚上八点以前扔到楼下。 / 我会按规定扔垃圾。"""
    bin_ = path("M56 130H112L106 196H62Z", GREY, 2.2) + rect(50, 122, 68, 9, GREY_L, 3) + line("M72 142L75 186M84 142V186M96 142L93 186", 1.6)
    bag = path("M-15 0Q-20 -24 -4 -30L0 -38L4 -30Q20 -24 15 0Z", "#3A3432", 2)
    btn = rect(322, 60, 26, 50, GREY_L, 3) + circ(335, 74, 7, SUN, 1.8) + circ(335, 95, 7, WHITE, 1.8)
    return (area(-4, -4, 368, 154, "#33436C") + area(-4, 150, 368, 60, "#A79F9B") + line("M0 150H360", 1.6) + moon(36, 34, 10) + clock(96, 44, 26, 8) + rect(238, 20, 122, 130, "#B9B2C4", 2) + rect(252, 44, 56, 106, "#7E3B2A", 2) + btn + bin_ + tr(bag, 152, 146) + person(NI, 196, 197, 1.12, arm="point", flip=True) + person("gma", 280, 197, 1.12, mood="smile")
            + at("垃圾", 152, 128, 24, 28) + at("扔", 118, 142, 66, 56) + at("按", 335, 84, 20, 30, own=True) + at("规定", 96, 44, 32))


def h4_03_8():
    """房租每个月五号以前交，你习惯用手机付还是用银行卡？ / 我习惯用手机付，付好以后给您发个消息。"""
    msg = big_phone(210, 64, 56, rect(186, 28, 48, 18, "#CFE8D6", 5, 1.2) + TICK(204, 36, .5) + rect(186, 52, 38, 16, SKYW, 5, 1.2) + rect(186, 74, 48, 18, "#CFE8D6", 5, 1.2))
    return (room("#F6EBDD", "#DDC9A8") + day(48, 40, "5", 50, 50, on=True) + person("gma", 104, 197, 1.12, arm="point", mood="talk") + msg + person(NI, 272, 197, 1.12, arm="point", flip=True) + note(318, 64, "三千五", HUNDRED, .95) + at("付", 318, 64, 32, 22) + at("消息", 210, 64, 34, 50))


def h4_03_p1():
    """他们一问一答。"""
    return (room("#EDF0EA") + person("teacher", 100, 197, 1.2, arm="point", mood="talk") + ask(124, 44, 112, 82) + person("suhaimi", 256, 197, 1.2, arm="wave", mood="happy") + say(256, 40, 62, 44, 258, 72, line("M238 34H274M238 44H262", 3, SEAL)))


def h4_03_p2():
    """一大一小两个箱子。"""
    return room("#F4E9D8") + suitcase(128, 194, 3.0) + suitcase(228, 194, 1.7) + person("aina", 300, 197, 1.15, arm="cheer", mood="happy")


def h4_03_p3():
    """他们一前一后走。"""
    return (outside(SUNNY, GRASS) + tree(40, 154, 1.0) + tree(326, 156, 1.1) + person("liuxiaolu", 236, 197, 1.15, arm="point", mood="happy") + person("wangdan", 128, 197, 1.15, arm="wave", legs="walk", mood="smile") + arrow("M268 172H316M303 160L316 172L303 184", 7))


# ---------------------------------------------------------------- 4 Layanan bank
def _bankhall():
    return room("#E9EEF2", "#D5D2CB") + rect(16, 10, 92, 34, INDIGO, 3) + sign("银行", 62, 36.5, 25)


def atm(x, y=150):
    return rect(x, y - 96, 56, 96, GREY_L, 4) + rect(x + 8, y - 86, 40, 28, SKYW, 2, 1.6) + rect(x + 14, y - 50, 28, 14, WHITE, 1, 1.4) + "".join(dot(x + 19 + (i % 3) * 9, y - 46 + (i // 3) * 6, 1.4) for i in range(6)) + rect(x + 10, y - 28, 36, 6, INK, 1, 1)


def h4_04_1():
    """请问今天要办什么？ / 我想办一张这儿的银行卡，方便用手机付钱。"""
    return (_bankhall() + desk("woman", mood="talk") + atm(300) + person(NI, 208, 197, 1.12) + person("liuxiaolu", 268, 197, 1.05, mood="smile") + say(218, 42, 132, 58, 212, 92, wc("信用卡", 184, 42, 46) + arrow("M214 42H228M222 35L229 42L222 49", 3.4) + big_phone(256, 42, 26, wc("超市", 256, 42, 18)))
            + at("取 存", 328, 102, 34, 54) + at("网购 线上", 256, 42, 22, 28))


def h4_04_2():
    """请提供您的护照、手机号和地址。 / 请帮我把手机银行和短信提醒一起办好。"""
    three = panel(120, 8, 132, 66, wc("护照", 144, 41, 38) + wc("手机", 186, 41, 42) + wc("家", 228, 41, 38))
    return _bankhall() + desk("woman", mood="talk", arm="point") + three + person(NI, 240, 197, 1.05, arm="wave") + person("liuxiaolu", 312, 197, 1.05, mood="happy") + at("提供", 186, 41, 68, 36)


def h4_04_3():
    """请在这里按一个六位数的密码。 / 谢谢您的耐心办理！"""
    pad = rect(150, 12, 92, 96, INK, 6) + rect(158, 20, 76, 20, WHITE, 2, 1) + sign("＊＊＊＊＊＊", 196, 36, 11, INK) + "".join(rect(160 + (i % 3) * 25, 46 + (i // 3) * 19, 21, 15, GREY_L, 2, 1.2) + sign(str(i + 1), 170.5 + (i % 3) * 25, 58 + (i // 3) * 19, 12, INK) for i in range(9))
    return _bankhall() + desk("woman", mood="happy") + pad + person(NI, 282, 197, 1.12, arm="point", flip=True) + wc("信用卡", 316, 40, 50) + at("密码", 196, 60, 52, 54) + at("办理 够 完全 耐心")


def h4_04_4():
    """接到这种电话一定要小心。 / 我已经把密码改了。"""
    bad = unseen(lambda: person("man", 188, 96, .8, arm="phone", bust=True)) + rect(178, 23, 20, 7, INK, 3, 1)
    return (_bankhall() + desk("woman", mood="worry", arm="point") + panel(140, 8, 106, 84, bad + sign("密码？", 222, 58, 0.1, SEAL)) + forbid(192, 50, 38) + person(NI, 266, 197, 1.12, arm="phone") + held(NI, 266) + cross(318, 90, 12) + at("改 任何"))


def _till(sg="超市"):
    goods = "".join(wd(h, x, 86, w) for h, x, w in (("牛奶", 40, 18), ("苹果", 68, 20), ("水", 94, 14), ("面包", 120, 24)))
    return room("#F1EEE6", "#D5CDBF") + rect(22, 10, 92, 34, JADE, 3) + sign(sg, 68, 36.5, 25) + rect(18, 86, 124, 6, WOOD_D, 1) + goods


def h4_04_5():
    """一共三百二十六块。您是扫码还是刷卡？ / 手机怎么没有信号了？"""
    qr = rect(128, 116, 32, 36, WHITE, 3, 1.6) + "".join(rect(133 + x * 8, 121 + y * 8, 6, 6, INK if (x + y * 2) % 3 != 1 else WHITE, 0, .6) for x in range(3) for y in range(3))
    return (_till() + desk("woman", mood="talk", w=(6, 176)) + qr + tag("三百二十六", 206, 26, 18) + big_phone(222, 92, 46, signal(222, 88, .8, 1, True) + cross(226, 114, 7)) + person(NI, 284, 197, 1.12, arm="point", flip=True) + at("扫码", 144, 134, 24, 26) + at("信号 低", 222, 90, 28, 30) + at("支付 结账", 180, 110, 70, 50))


def h4_04_6():
    """您可以连我们店里的WiFi。 / 付钱的时候又失败了。"""
    wifi = "".join(f'<path d="M{150 - r} {46 - r * .45:.0f}Q150 {46 - r * 1.25:.0f} {150 + r} {46 - r * .45:.0f}" fill="none" stroke="{INDIGO}" stroke-width="5" stroke-linecap="round"/>' for r in (12, 22, 32)) + circ(150, 54, 4.6, INDIGO, 1)
    return (_till() + tr(panel(114, 6, 72, 60, wifi), 160, 0) + desk("woman", mood="smile", arm="point") + big_phone(222, 84, 50, cross(222, 84, 14)) + person(NI, 290, 197, 1.12, arm="point", flip=True) + at("失败", 222, 84, 32, 46) + at("连", own=True))


def h4_04_7():
    """只能用现金。 / 我只带了三百块，还差二十六块。"""
    return (_till() + desk("woman", mood="worry") + rect(128, 130, 32, 22, INK, 3) + cross(144, 124, 10) + person(NI, 262, 197, 1.12, arm="point", flip=True) + "".join(note(202 + i * 8, 104 - i * 9, "一百", HUNDRED, 1.0) for i in range(3)) + say(298, 40, 108, 50, 272, 92, tag("二十六", 282, 40, 16) + sign("？", 334, 50, 24, SEAL)) + at("现金", 212, 94, 44, 34))


def h4_04_8():
    """出门左转就有一家银行。 / 五分钟就回来，我马上去。"""
    return (outside(ground="#E3DACB", fy=140) + sun(180, 26, 9) + building(16, 140, 96, 108, "银行", "#E3ECF5", INDIGO) + building(246, 140, 100, 100, "超市", "#F6EFE6", JADE) + person("woman", 322, 197, .98, arm="wave", mood="happy") + person(NI, 218, 197, 1.0, arm="wave", legs="walk") + arrow("M190 172H112M126 160L112 172L126 184", 7) + clock(180, 74, 22, 8) + at("转", 152, 172, 52, 24) + at("要是"))


def h4_04_p1():
    """她把钱存进银行了。"""
    return _bankhall() + desk("man", mood="happy", arm="point") + person("liuxiaolu", 236, 197, 1.2, arm="point", mood="happy", flip=True) + note(176, 110, "一百", HUNDRED, 1.1) + note(184, 100, "一百", HUNDRED, 1.1) + arrow("M214 62H160M173 51L160 62L173 73", 6) + at("存", 180, 105, 40, 30)


def h4_04_p2():
    """请把身份证给我看看。"""
    idc = rect(168, 84, 66, 42, "#CFE3F2", 4, 2) + circ(184, 100, 7, "#E7BE98", 1.4) + path("M174 118Q174 108 184 108Q194 108 194 118Z", INDIGO, 1.4) + line("M202 98H226M202 107H226M202 116H218", 2, GREY)
    ch = panel(196, 6, 150, 56, wc("飞机", 222, 34, 38) + arrow("M246 34H282M273 25L283 34L273 43", 4) + wc("飞机", 312, 34, 38))
    return airport() + officer(96, arm="point", mood="talk", s=1.2) + idc + ch + person("suhaimi", 286, 197, 1.12, arm="point", mood="smile", flip=True) + suitcase(336, 197, 1.3) + at("身份证", 201, 105, 40, 28) + at("转机", 271, 34, 76, 30)


def h4_04_p3():
    """她把学费交了。"""
    return room("#EDF0EA", "#D6D0C2") + rect(16, 10, 108, 34, SEAL, 3) + sign("学费", 70, 36.5, 26) + desk("teacher", mood="happy") + person("aina", 230, 197, 1.2, arm="point", mood="happy", flip=True) + note(172, 112, "五千", HUNDRED, 1.1) + paper(306, 70, 54, 68, "", 4) + TICK(296, 78, 1.0) + at("学费", 70, 27, 60, 22) + at("收费", 172, 112, 34, 22)


# ---------------------------------------------------------------- 5 Merencanakan liburan
def panda(cx, base, s=1.0):
    return tr(wd("大熊猫", 0, 0, 60), cx, base, s)


def h4_05_1():
    """你最想去哪个地方旅游？ / 我很想去成都，既能看熊猫，又能吃很辣的菜。"""
    pep = path("M0 -14Q12 -12 12 2Q10 14 -6 18Q4 6 -2 -8Z", "#D9402E", 1.6) + line("M0 -14Q0 -20 5 -22", 2.6, JADE)
    return (_flat5("night") + person("liuxiaolu", 92, 208, 1.12, arm="point", mood="talk", bust=True) + person("wangdan", 170, 208, 1.12, mood="happy", bust=True) + person(NI, 266, 208, 1.12, arm="wave", bust=True) + table(30, 330, 154) + wd("地图", 216, 154, 40) + say(268, 46, 140, 70, 268, 102, wc("大熊猫", 232, 46, 54) + wc("面条", 290, 48, 40) + tr(pep, 320, 44, 1.0)) + at("既", 268, 46, 72, 40) + at("旅行"))


def _flat5(win="day"):
    return room("#F6EBDD", "#E0CBA8") + window(20, 14, 62, 58, win)


def h4_05_2():
    """成都很棒！你是想跟导游一起走，还是我们自己安排？ / 我更喜欢自己安排。"""
    guide = unseen(lambda: person("woman", 122, 92, .72, arm="wave", mood="talk", bust=True)) + line("M140 26V52", 2) + path("M140 26H158L152 33L158 40H140Z", SEAL, 1.4)
    route = rect(236, 12, 108, 74, "#FBF3E6", 3, 1.8) + line("M250 74Q264 34 290 52T326 30", 3.4, SEAL) + circ(250, 74, 4, INDIGO, 1.2) + path("M326 30Q316 16 326 12Q336 16 326 30Z", SEAL, 1.4)
    return (_flat5("night") + panel(98, 12, 76, 74, guide) + sign("？", 206, 62, 34, SEAL) + route + person("liuxiaolu", 134, 197, .98, arm="point", mood="talk") + person(NI, 264, 197, .98, arm="wave") + at("导游", 134, 50, 36, 40) + at("安排", 290, 48, 58, 40) + at("目的地", 326, 24, 18) + at("棒"))


def h4_05_3():
    """我们提前订机票和酒店吧。 / 放假前一天晚上出发最好。"""
    return (_flat5("night") + laptop(180, 88, 120, wc("机票", 156, 50, 42) + wc("酒店", 206, 50, 36)) + person("liuxiaolu", 70, 197, 1.05, arm="point", mood="talk") + person("wangdan", 180, 208, 1.0, mood="smile", bust=True) + table(116, 244, 160) + person(NI, 294, 197, 1.05, arm="wave") + day(306, 38, "五", 44, 44, on=True) + moon(342, 38, 8) + at("订", 180, 50, 62, 44) + at("出行", 306, 38, 34, 30))


def h4_05_4():
    """你负责机票，我来订酒店，怎么样？ / 好。"""
    return (_flat5("night") + person("liuxiaolu", 120, 197, 1.12, arm="point", mood="happy") + say(130, 42, 66, 52, 124, 90, wc("酒店", 130, 42, 42)) + person(NI, 262, 197, 1.12, arm="wave") + say(276, 42, 72, 52, 266, 92, wc("机票", 276, 42, 48)) + at("计划", 204, 42, 118, 36))


def h4_05_5():
    """我是你们这几天的导游。今天先去森林公园。 / 听说那里的植物和动物特别多。"""
    flag = line("M118 66V116", 3) + path("M118 66H148L139 77L148 88H118Z", SEAL, 1.8)
    return (outside(SUNNY, GRASS) + "".join(tree(x, 152, s) for x, s in ((150, 1.5), (196, 1.2), (238, 1.5), (284, 1.2), (330, 1.5), (24, 1.2))) + person("woman", 86, 197, 1.12, arm="wave", mood="happy") + tr(flag, -4, 0) + panda(306, 192, .9) + wd("花", 262, 194, 22) + wd("花", 238, 196, 18) + person(NI, 180, 197, 1.05) + at("森林", 240, 104, 112, 60) + at("植物", 250, 180, 34, 24) + at("参观 游玩"))


def h4_05_6():
    """山里气候变化快，您带伞或者外套了吗？ / 带了一件外套，伞忘在酒店了。"""
    mt = path("M-10 152L70 56L130 116L190 44L290 152Z", "#A9B98A", 2.2)
    return (outside("#CBD5DC", GRASS) + mt + cloud(84, 34, 1.0, GREY_L) + drops(60, 50, 120, 86, 16) + sun(190, 24, 8) + person("woman", 84, 197, 1.12, arm="point", mood="talk") + person(NI, 212, 197, 1.12) + tr(coat(0, 0, .5, OCHRE), 172, 146) + say(280, 44, 112, 58, 222, 92, wc("伞", 256, 44, 38) + wc("酒店", 306, 44, 38)) + at("外套", 172, 146, 28, 30) + at("气候", 126, 46, 86, 38) + at("不过"))


def h4_05_7():
    """我们下午四点在大门口见，请一定准时。 / 我会准时回来。"""
    gate = rect(118, 42, 14, 108, WOOD_D, 2) + rect(228, 42, 14, 108, WOOD_D, 2) + rect(104, 22, 152, 34, JADE, 4) + sign("森林公园", 180, 47.5, 27)
    return (outside(SUNNY, "#E3DACB") + tree(30, 154, 1.2) + tree(330, 154, 1.2) + gate + clock(180, 92, 26, 4) + person("woman", 100, 197, 1.05, arm="point", mood="happy") + person(NI, 262, 197, 1.05, arm="wave", flip=True) + at("准时", 180, 92, 34))


def h4_05_8():
    """山上有的地方很危险，拍照的时候一定要注意安全。 / 请问山上有餐厅吗？"""
    cliff = path("M-10 200V86H96L112 104L104 130L120 160L112 200Z", "#B9A78C", 2.4)
    warn = path("M150 24L176 68H124Z", SUN, 2.4) + line("M150 38V52", 4.4) + dot(150, 60, 2.6)
    wcs = rect(300, 28, 46, 24, INDIGO, 3) + sign("厕所", 323, 46, 17) + line("M323 52V150", 3.4)
    return (area(-4, -4, 368, 210, SUNNY) + area(120, 150, 250, 60, GRASS) + line("M116 150H360", 1.6) + cliff + warn + line("M150 68V150", 4) + wcs + person("woman", 186, 197, 1.05, arm="point", mood="worry", flip=True) + person(NI, 264, 197, 1.05) + say(260, 60, 60, 44, 262, 98, wc("米饭", 260, 60, 32)) + at("危险", 150, 48, 34, 32) + at("厕所", 323, 40, 30, 18) + at("餐厅 味道", 260, 60, 38, 28))


def h4_05_p1():
    """这家旅馆既干净又便宜。"""
    return (outside(SUNNY, "#E3DACB") + building(110, 150, 130, 130, "旅馆", "#F3E3C9", SEAL) + star(76, 60, 1.2) + tag("五十块", 300, 40, 19) + person("aina", 66, 197, 1.12, arm="point", mood="happy") + person("wangdan", 280, 197, 1.12, arm="cheer", mood="happy") + at("旅馆", 175, 86, 74, 72))


def h4_05_p2():
    """他既会唱歌又会跳舞。"""
    return (room("#E9DFF0") + person("suhaimi", 180, 197, 1.3, arm="cheer", mood="laugh") + notes(70, 60, 1.4) + notes(292, 52, 1.2) + person("liuxiaolu", 62, 254, 1.15, mood="happy", bust=True) + person("aina", 304, 254, 1.15, mood="happy", bust=True))


def h4_05_p3():
    """她既累又饿。"""
    return (room("#F6EBDD") + clock(296, 46, 26, 9) + person("liuxiaolu", 150, 212, 1.4, mood="worry", bust=True) + table(50, 290, 156) + wd("书", 232, 157, 60) + think(222, 52, 84, 64, 176, 92, wc("米饭", 222, 52, 46)) + line("M86 84h11l-11 12h11M66 66h13l-13 14h13", 2.6, INDIGO))
