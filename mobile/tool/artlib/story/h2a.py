"""HSK 2, chapters 1 to 5. The first term goes on: a holiday trip with 苏海蜜,
dinner with everyone, new clothes, the bank, the hairdresser, sport, a film, a lost bag."""

from .kit import *  # noqa: F401,F403

# ---------------------------------------------------------------- h2-01 asking the way
# Josh, 23 Dec 2026: the characters take turns, two or three in a scene, and only who the story puts there. You are on
# your way to meet 刘晓露 at the station, so she waits there; the other friends take their turn in the pattern pictures.
def h2_01_1():
    """你在找路吗？ / 请问，地铁站怎么走？"""
    sky, ground = pavement()
    return (sky + houses(((-6, 44, 62, "#E7D8C2"), (46, 46, 92, "#D9E3EC"), (100, 40, 66, "#EBD3CB"), (228, 42, 84, "#E7D8C2"),
                          (278, 40, 58, "#D9E3EC"), (326, 44, 96, "#EBD3CB")), 140) + ground + leaf_tree(24, 168, 50, LEAF)
            + person(NI, 142, 197, 1.12, arm="hold", mood="sad", hold=OPEN_MAP)
            + person("man", 226, 197, 1.12, arm="wave", mood="smile", flip=True) + bubble(100, 62)
            + at("打开", 140, 140, 36) + at("懂", 101, 62, 32) + at("路", 295, 150, 47, 16))


def h2_01_2():
    """你往前走，到商场那儿往左走。 seen from above, the learner from behind"""
    return (area(-4, -4, PW + 8, PH + 8, GRASS) + area(218, -4, 50, PH + 8, "#C9C2BB")
            + area(-4, 88, 224, 40, "#C9C2BB") + "".join(line(f"M243 {y}v12", 2.4, WHITE) for y in range(4, 78, 26))
            + "".join(line(f"M{x} 108h12", 2.4, WHITE) for x in range(8, 80, 26))
            + leaf_tree(40, 176, 40, LEAF) + leaf_tree(96, 186, 34, LEAF) + leaf_tree(300, 58, 40, LEAF)
            + metro(14, 86, .98) + mall(106, 86, 102, 80)
            + person(NI_BACK, 243, 199, .58) + arrow("M243 138V108H100M116 92L100 108L116 124")
            + person("man", 318, 190, .92, arm="point", mood="smile", flip=True)
            + at("走", 243, 166, 32))


def h2_01_3():
    """对。离这儿不远，就在商场旁边。"""
    sky, ground = pavement()
    return (sky + houses(((-8, 40, 70, "#EBD3CB"),), 140) + mall(132, 140, 120, 112) + metro(48, 140, 1.12)
            + stop(296, 140) + ground
            + person(NI, 196, 197, .86, arm="cheer", mood="happy") + person("man", 250, 197, .86, mood="smile")
            + arrow("M172 178H96M108 167L96 178L108 189", 5)
            + at("商场", 191, 84, 68, 65) + at("地铁", 88, 108, 50) + at("近 远 离", 133, 178, 47, 22) + at("站", 223, 156, 47, 43, own=True) + at("车站", 299, 96, 43))


def h2_01_4():
    """你是第一次来这儿吗？ / 是的，我第一次来这儿旅游。"""
    sky, ground = pavement()
    return (sky + houses(((90, 40, 60, "#D9E3EC"), (138, 44, 84, "#EBD3CB"), (192, 44, 62, "#E7D8C2")), 140)
            + hotel(4, 140) + metro(268, 140, 1.24) + ground + tr(W["出租车"](), 62, 108, .6)
            + person("liuxiaolu", 262, 158, .74, arm="wave", mood="happy")
            + person("man", 140, 197, .98, arm="wave", mood="happy") + person(NI, 204, 197, .98, arm="wave", mood="happy", flip=True)
            + suitcase(238, 198, .95)
            + at("酒店", 41, 88, 43, 58) + at("打车", 92, 138, 32) + at("旅游", 238, 180, 25) + at("路上", 180, 150, 72, 18) + at("别 错"))


def _way(d, who):
    """a crossing from above, the way to go, and who goes it"""
    return (area(-4, -4, PW + 8, PH + 8, GRASS) + area(148, -4, 64, PH + 8, "#C9C2BB")
            + area(-4, 62, PW + 8, 60, "#C9C2BB") + leaf_tree(60, 44, 38, LEAF) + leaf_tree(300, 184, 42, LEAF)
            + leaf_tree(52, 186, 34, LEAF) + leaf_tree(292, 46, 34, LEAF) + who + arrow(d, 9))


def h2_01_p1():
    return (at("往") + _way("M180 104V22M156 46L180 22L204 46", person(NI_BACK, 180, 198, .78) + huhu(126, 197, .8)))


def h2_01_p2():
    return (at("左 左边", 130, 92, 61) + _way("M180 108V92H78M102 68L78 92L102 116",
                person("aina", 204, 198, .8, mood="happy") + person("liuxiaolu", 166, 198, .8, arm="point", flip=True)))


def h2_01_p3():
    return (at("右 右边", 230, 92, 61) + _way("M180 108V92H282M258 68L282 92L258 116",
                person("wangdan", 156, 198, .78, mood="happy") + person("suhaimi", 194, 198, .78, arm="point")))


# ---------------------------------------------------------------- 2 Membeli tiket kereta pulang kampung
def h2_02_1():
    """你要买哪天的火车票？ / 我要买明天的火车票。"""
    return (sell() + lantern(200, 0, 4) + lantern(344, 0, 4) + person(NI, 238, 197, 1.12, arm="point", flip=True) + person("suhaimi", 314, 197, 1.12, mood="happy")
            + say(272, 54, 100, 62, 244, 96, wc("票", 272, 66, 34) + sign("明天", 272, 47, 21, SEAL))
            + at("票", 272, 66, 24) + at("过年", 344, 18, 20, 24) + at("回去"))


def h2_02_2():
    """明天上午九点和下午两点都有，你要哪个？ / 我要上午九点的。"""
    b = rect(74, 8, 212, 84, "#3B3533", 4)
    for i, (t, h, c) in enumerate((("上午", 9, "#F8E3C4"), ("下午", 2, "#CFE3F2"))):
        x = 80 + i * 102
        b += rect(x, 14, 98, 72, c, 3, 1.6) + sign(t, x + 29, 58, 22, INK) + clock(x + 74, 50, 19, h)
    return (room("#F1ECE4", "#DAD2C6") + b + rect(77, 11, 104, 78, "none", 4, 4.5).replace(f'stroke="{INK}"', f'stroke="{SEAL}"')
            + person("clerk", 60, 197, 1.05, arm="wave", mood="talk") + person(NI, 306, 197, 1.05, arm="point", flip=True)
            + at("周"))


def h2_02_3():
    """你们几个人？ / 我们两个人。"""
    return (sell(mood="talk") + person(NI, 234, 197, 1.12, arm="cheer") + person("suhaimi", 310, 197, 1.12, arm="wave", mood="happy")
            + say(276, 46, 88, 40, 246, 88, text="两个人", size=23) + at("出门", 272, 146, 74, 58))


def h2_02_4():
    """两个人三百块。请你给我写一下名字和电话。"""
    form = rect(206, 118, 74, 40, WHITE, 2, 1.8) + sign("名字", 226, 134, 13, INK) + sign("电话", 226, 151, 13, INK) + line("M242 134H274M242 151H274", 1.6)
    return (sell(mood="happy", arm="point") + tag("三百块", 146, 138, 16) + counter(8, 290, 156) + form + person(NI, 318, 197, 1.12, arm="point", flip=True)
            + line("M278 120l-10 12", 4, SEAL))


def h2_02_p1():
    return (outside(SUNNY) + building(12, 150, 150, 96, "机场", "#E3EBF2", INDIGO) + wc("飞机", 214, 44, 74) + cloud(300, 34, .8)
            + person("aina", 262, 197, 1.2, arm="hold", mood="happy", hold=wc("机票", 0, 0, 44)) + suitcase(308, 197, 1.1)
            + at("机场", 87, 100, 80, 54) + at("飞", 214, 44, 44, 34) + at("机票", 262, 138, 32, 26) + at("出国", 285, 146, 58, 58))


def h2_02_p2():
    gate = rect(196, 44, 12, 108, WOOD_D, 1) + rect(328, 44, 12, 108, WOOD_D, 1) + rect(184, 30, 168, 26, JADE, 4) + tree(234, 146, 1) + tree(302, 146, 1)
    return (outside(SUNNY, GRASS) + sun(40, 34, 11) + gate + person("suhaimi", 92, 197, 1.2, arm="point", mood="happy")
            + person("wangdan", 172, 197, 1.2, arm="hold", mood="happy", hold=wc("门票", 0, 0, 44)) + at("门票", 172, 137, 32, 26) + at("出去", 268, 96, 88, 62))


def h2_02_p3():
    bus = (rect(30, 60, 190, 92, JADE, 12) + rect(40, 70, 118, 14, WHITE, 3, 1.6) + sign("去学校", 99, 82, 13, INK)
           + "".join(rect(40 + i * 40, 90, 34, 28, SKYW, 3, 1.6) for i in range(3)) + rect(170, 74, 40, 72, SKYW, 3, 1.6) + line("M190 74V146", 1.4)
           + circ(70, 154, 14, INK, 1) + circ(70, 154, 5.5, GREY_L, 1) + circ(180, 154, 14, INK, 1) + circ(180, 154, 5.5, GREY_L, 1))
    return (outside("#E6EEF3", WALK, 132) + building(252, 132, 100, 96, "学校") + bus + person("liuxiaolu", 268, 197, 1.05, arm="wave", mood="happy")
            + at("公交车", 125, 112, 112, 62) + at("走路", 268, 150, 32, 52))


# ---------------------------------------------------------------- 3 Menelepon restoran


def _menu(x, y, hs, w=92):
    s = rect(x, y, w, 8 + 34 * ((len(hs) + 2) // 3), WHITE, 3) + rect(x, y, w, 6, SEAL, 2)
    return s + "".join(wc(h, x + 16 + (i % 3) * 30, y + 24 + (i // 3) * 33, 25) for i, h in enumerate(hs))


def h2_03_1():
    """喂，你好！这里是学校饭馆。 / 我们今天晚上想来吃饭。"""
    left = area(-4, -4, 184, 154, "#F3E0CC") + area(-4, 150, 184, 60, "#E3C9A3") + line("M0 150H180", 1.6) + rect(16, 14, 92, 34, SEAL, 3) + sign("饭馆", 62, 40, 25)
    right = area(180, -4, 184, 154, "#F6EBDD") + area(180, 150, 184, 60, "#E6D3B5") + line("M180 150H360", 1.6) + window(294, 14, 50, 56, "night")
    return (halves(left, right) + person("clerk", 84, 208, 1.12, arm="phone", mood="talk", bust=True) + handset(95, 108) + counter(14, 166, 154)
            + person(NI, 262, 197, 1.12, arm="phone") + handset(273, 93) + ringing(292, 88) + say(148, 86, 46, 34, 116, 106, text="喂", size=23)
            + at("饭馆", 62, 31, 54, 24))


def h2_03_2():
    """你们几个人？几点来？ / 我们四个人，晚上七点到。"""
    four = "".join(circ(x, 40, 6.5, INDIGO, 1.5) + path(f"M{x - 9} 61Q{x - 9} 49 {x} 49Q{x + 9} 49 {x + 9} 61Z", INDIGO, 1.5) for x in (168, 190, 212, 234))
    return (room("#F6EBDD") + window(14, 16, 54, 60, "night") + person("wangdan", 78, 197, 1.12, mood="happy") + person(NI, 180, 197, 1.12, arm="phone")
            + handset(191, 93) + person("liuxiaolu", 292, 197, 1.12, mood="happy") + say(230, 48, 152, 58, 196, 92, four + clock(276, 48, 22, 7))
            + at("位", 201, 50, 50, 28))


def h2_03_3():
    """你们来过我们饭馆吗？ / 没来过，朋友说这儿的鱼很好吃。"""
    return (room("#F6EBDD") + person("suhaimi", 92, 197, 1.15, arm="point", mood="happy") + person(NI, 266, 197, 1.12, arm="phone") + handset(277, 93)
            + say(190, 46, 104, 62, 122, 84, wc("鱼", 190, 46, 56)) + at("鱼 介绍", 190, 46, 58, 38))


def h2_03_4():
    """我们的鱼非常好吃！请问你叫什么名字？"""
    note = rect(206, 116, 74, 34, WHITE, 2, 1.8) + sign("姓名", 230, 138, 17, INK) + line("M252 138H274", 1.6)
    return (room("#F3E0CC", "#E3C9A3") + rect(20, 14, 92, 34, SEAL, 3) + sign("饭馆", 66, 40, 25) + _menu(232, 10, ["鱼", "肉", "面条", "绿茶", "红茶", "奶茶"], 100)
            + person("clerk", 140, 208, 1.2, arm="phone", mood="happy", bust=True) + handset(152, 100) + counter(20, 340, 156) + wd("鱼", 60, 151, 54) + note
            + at("肉", 278, 34, 17) + at("面", 308, 34, 17) + at("绿茶", 248, 67, 16) + at("红茶", 278, 67, 16)
            + at("姓", 243, 133, 44, 24) + at("准备", 140, 140, 118, 34))


def h2_03_p1():
    bones = ell(210, 148, 48, 9, WHITE, 1.8) + line("M182 146H234", 2.4) + line("M192 141v10M202 140v12M212 140v12M222 141v10", 1.8) + path("M234 146l12 -7v14Z", WHITE, 1.8)
    return (room("#F3E0CC", "#E3C9A3") + rect(18, 14, 92, 34, SEAL, 3) + sign("饭馆", 64, 40, 25) + person("wangdan", 112, 226, 1.5, mood="happy", bust=True)
            + table(24, 336, 154) + bones + say(210, 50, 76, 56, 158, 90, wc("鱼", 210, 50, 50)))


def h2_03_p2():
    return (room("#F3E0CC", "#E3C9A3") + window(270, 16, 66, 62) + person("aina", 130, 197, 1.3, arm="hold", mood="happy", hold=wc("奶茶", 0, -2, 36))
            + say(206, 60, 72, 62, 158, 84, wc("奶茶", 206, 60, 48)) + at("奶茶", 206, 60, 40, 34))


def h2_03_p3():
    return (room("#F3E0CC", "#E3C9A3") + person("liuxiaolu", 112, 226, 1.5, mood="worry", bust=True) + table(24, 336, 154) + wd("咖啡", 230, 156, 60)
            + cross(290, 100, 11) + at("咖啡", 230, 130, 42, 36))


# ---------------------------------------------------------------- 4 Belanja baju & ukuran
RED, PINE = "#C6412C", "#2E8B57"


def _hung(cx, y, fill, s=1.0):
    return line(f"M{cx} {y}v10", 1.8) + shirt(cx, y + 10 + 20 * s, s, fill)


def h2_04_1():
    """你想买什么衣服？ / 我想买那件白色的衣服。"""
    return (room("#F2E6E0") + rail(26, 204) + _hung(64, 34, RED, 1.05) + _hung(116, 34, WHITE, 1.05) + _hung(168, 34, PINE, 1.05)
            + person("clerk", 58, 197, 1.05, mood="talk") + person(NI, 246, 197, 1.12, arm="point", flip=True) + person("liuxiaolu", 320, 197, 1.12, mood="smile")
            + at("白色", 116, 64, 32, 28) + at("红色", 64, 64, 32, 28) + at("绿色", 168, 64, 32, 28))


def h2_04_2():
    """你穿大的还是小的？ / 我穿小的。"""
    return (room("#F2E6E0") + line("M52 20H312", 4, WOOD_D) + _hung(112, 20, WHITE, 1.75) + _hung(252, 20, WHITE, .95)
            + sign("大", 112, 78, 27, INK) + sign("小", 252, 58, 16, INK) + person("clerk", 186, 197, 1.12, arm="wave", mood="talk") + person(NI, 304, 197, 1.12, arm="point", flip=True) + person("liuxiaolu", 62, 197, 1.12)
            + at("还是"))


def h2_04_3():
    """你觉得怎么样？ / 很好看，也很舒服，我就要这件。"""
    mirror = rect(20, 22, 76, 132, WOOD, 34) + rect(28, 30, 60, 116, SKYW, 28, 1.6) + line("M42 60L56 44M42 82L66 54", 2.4, WHITE)
    door = rect(284, 30, 62, 122, WOOD_D, 2) + rect(292, 40, 46, 24, WHITE, 2, 1.6) + sign("房间", 315, 58, 17, INK) + dot(292, 100, 3, SUN)
    return (room("#F2E6E0") + mirror + door + person(NI, 150, 197, 1.2, arm="wave") + shirt(150, 134, 1.02)
            + person("liuxiaolu", 236, 197, 1.12, arm="cheer", mood="happy") + at("舒服 不错", 150, 132, 38, 34) + at("就", 150, 132, 38, 34))


def h2_04_4():
    """便宜二十块。你还想看看裤子吗？ / 今天就买这件。"""
    return (room("#F2E6E0") + rect(18, 14, 118, 32, SEAL, 4) + sign("便宜二十块", 77, 37, 20) + person("clerk", 100, 197, 1.12, arm="hold", mood="happy", hold=wc("裤子", 0, 8, 48))
            + rect(180, 92, 70, 6, WOOD_D, 1) + wd("手表", 200, 92, 20) + wd("手表", 230, 92, 20)
            + person(NI, 286, 197, 1.12, arm="wave", flip=True) + tr(path("M-14 -16H14L17 18H-17Z", WHITE, 1.8) + path("M-7 -16Q0 -30 7 -16", "none", 1.8) + shirt(0, 2, .36), 314, 170)
            + at("裤子 条", 100, 148, 26, 32) + at("手表", 215, 72, 36, 26) + at("外面"))


def h2_04_p1():
    return (room("#F2E6E0") + person("aina", 118, 197, 1.2, arm="point", mood="talk") + _hung(182, 74, RED, 1.15) + person("wangdan", 282, 197, 1.2, mood="smile")
            + ask(96, 40, 112, 66))


def h2_04_p2():
    return (outside(SUNNY) + building(256, 150, 94, 104, "饭馆", "#F6E3D3") + person("suhaimi", 96, 197, 1.28, arm="point", mood="talk") + person("wangdan", 190, 197, 1.1, mood="happy")
            + say(158, 40, 88, 52, 112, 66, wc("米饭", 142, 40, 38) + sign("？", 180, 50, 27, SEAL)) + at("高 个子", 96, 134, 38, 64))


def h2_04_p3():
    return (room("#F2E6E0") + person("liuxiaolu", 112, 197, 1.2, arm="hold", mood="talk", hold=shirt(0, 6, .85, PINE)) + person("clerk", 270, 197, 1.2, mood="happy")
            + ask(160, 50, 128, 82))


# ---------------------------------------------------------------- 5 Menukar uang di bank


def _bank(sg="换钱"):
    """a bank counter with glass; the building's stairs outside the window"""
    return (room("#E9EEF2", "#D5D2CB") + rect(16, 14, 92, 34, INDIGO, 3) + sign(sg, 62, 40, 25))


def _glass(x0, x1):
    return rect(x0, 62, x1 - x0, 92, "#DCE8F2", 2, 1.8)


def h2_05_1():
    """你要做什么？ / 这儿可以换钱吗？"""
    door = rect(306, 34, 46, 118, "#7A5A2E", 2) + rect(312, 42, 34, 60, SKYW, 1, 1.4) + "".join(rect(318 + i * 13, 58, 9, 44, "#E7D8C2", 1, 1.2) for i in range(2))
    return (_bank() + _glass(22, 150) + person("teacher", 86, 208, 1.12, mood="talk", bust=True) + counter(8, 172, 152) + door
            + person(NI, 212, 197, 1.12) + person("aina", 270, 197, 1.12, mood="smile") + say(220, 46, 100, 56, 214, 92, wc("钱", 202, 46, 42) + sign("？", 246, 57, 28, SEAL))
            + at("进来", 329, 94, 28, 62) + at("楼", 329, 74, 26, 34) + at("帮忙 从 不好意思"))


def h2_05_2():
    """你想换多少？ / 我想换三百块。"""
    return (_bank() + _glass(22, 150) + person("teacher", 86, 208, 1.12, mood="talk", bust=True) + counter(8, 256, 152) + ask(130, 88, 104, 108)
            + "".join(note(206 - i * 7, 138 - i * 9, "一百", HUNDRED, .95) for i in range(3)) + person(NI, 296, 197, 1.12, arm="point", flip=True)
            + say(292, 46, 92, 38, 294, 90, text="三百块", size=23))


def h2_05_3():
    """你要一百块的，还是二十块的？ / 请给我二十块的。"""
    return (_bank() + person("teacher", 60, 208, 1.12, arm="wave", mood="talk", bust=True) + note(136, 126, "一百", HUNDRED, 1.35)
            + "".join(note(222 + i * 6, 134 - i * 10, "二十", TWENTY, 1.15) for i in range(4)) + counter(8, 292, 152)
            + person(NI, 320, 197, 1.12, arm="point", flip=True) + at("最 有时") + at("万"))


def h2_05_4():
    """请你在这儿写一下名字，再看看钱对不对。"""
    form = rect(120, 100, 92, 50, WHITE, 2, 1.8) + sign("姓名", 142, 122, 17, INK) + line("M166 122H204M130 138H204", 1.6)
    return (_bank() + person("teacher", 62, 208, 1.12, arm="point", mood="happy", bust=True) + form + "".join(note(248 + i * 5, 140 - i * 8, "二十", TWENTY, .8) for i in range(4))
            + counter(8, 288, 152) + person(NI, 318, 197, 1.12, arm="point", flip=True) + wc("笔", 208, 106, 30)
            + at("姓名 名", 144, 116, 28, 20) + at("完 慢"))


def h2_05_p1():
    return (room("#F6EBDD") + window(22, 18, 58, 62) + person("mom", 116, 197, 1.2, arm="point", mood="happy") + note(184, 104, "一百", HUNDRED, 1.05)
            + person("teeng", 254, 197, 1.35, arm="point", mood="happy", flip=True))


def h2_05_p2():
    return (room("#F6EBDD") + window(276, 18, 58, 62) + person("wangdan", 112, 197, 1.2, arm="point", mood="happy") + wc("花", 180, 100, 62)
            + person("mom", 254, 197, 1.2, arm="cheer", mood="happy") + at("花", 180, 100, 30, 38))


def h2_05_p3():
    return (room("#F1E7D6") + board(128, 10, 104, 46, "汉语", 26) + person("aina", 112, 197, 1.2, arm="wave", mood="talk") + person("teacher", 262, 197, 1.2, mood="smile")
            + ask(72, 54, 98, 80))
