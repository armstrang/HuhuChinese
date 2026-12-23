"""HSK 6, chapters 6 to 10: the new metro line, paper cutting, a job in another city, the mountain village, a late call
(see panels_h6a.py)"""

from .sets6 import *  # noqa: F401,F403


# ---------------------------------------------------------------- 6 Jalur MRT baru
def _metro(t="地铁", fl="#D3D0CB"):
    return room("#E6ECF0", fl) + rect(12, 10, 78, 32, INDIGO, 3) + sign(t, 58, 34, 22) + wc("地铁", 28, 26, 20)


def _press(x=84, mood="talk"):
    """the reporter with the station's microphone"""
    return person("man", x, 197, 1.12, arm="point", mood=mood) + tr(rect(-5, -9, 10, 17, INK, 5, 1) + rect(-6, 7, 12, 8, SEAL, 1, 1.4), x + 36, 122, 1, rot=24)


def bus(cx, base, s=1.0, c=JADE):
    return tr(rect(-40, -46, 80, 38, c, 5, 2) + "".join(rect(-34 + i * 18, -40, 14, 14, SKYW, 1, 1.4) for i in range(4)) + circ(-22, -7, 8, INK, 1.4) + circ(22, -7, 8, INK, 1.4) + line("M-40 -20H40", 2, WHITE), cx, base, s)


def bike(cx, base, s=1.0, c=ORANGE):
    return tr(circ(-20, -13, 12, "none", 2.6) + circ(20, -13, 12, "none", 2.6) + line("M-20 -13L-8 -32H12L20 -13M-8 -32L2 -13H-20M2 -13L12 -32M12 -32L10 -40H18M-13 -38H-3M-8 -38V-32", 3, c), cx, base, s)


def jam(x, y, n=3):
    return "".join(ecar(x + i * 34, y + (i % 2) * 3, 34, c, False) for i, c in enumerate((SEAL, GREY, SUN)[:n]))


def h6_06_1():
    """应该修更多马路，还是优化公共交通？ / 优先发展公共交通。单纯修马路，开车的人便会越来越多。"""
    p = panel(122, 6, 222, 88, sign("1", 138, 32, 20, SEAL) + fast_train(262, 40, .3) + bus(300, 42, .62) + line("M130 50H336", 1.2, GREY) + jam(198, 84) + cross(232, 72, 12))
    return _metro() + p + _press() + ni(246, "point", flip=True, s=1.0) + at("优先 优化", 228, 32, 104, 20) + at("便捷 公", 300, 30, 30, 18) + at("单纯 机动车", 232, 72, 58, 18) + at("线", 58, 26, 40, 17)


def h6_06_2():
    """不少老人不太会用，怎么照顾他们？ / 车站应该保留人工窗口，手机页面也要简化。"""
    win = rect(120, 20, 84, 132, "#C9D6DF", 2) + rect(120, 20, 84, 22, SEAL, 2) + sign("窗口", 162, 37, 16) + rect(130, 52, 64, 56, SKYW, 2, 1.8) + unseen(lambda: person("clerk", 162, 128, .82, mood="happy", bust=True)) + rect(116, 106, 92, 9, WOOD, 2, 1.8)
    ph = big_phone(304, 52, 56, rect(284, 24, 40, 24, "#CFE8D6", 3, 1.3) + sign("大", 304, 42, 17, INK) + rect(284, 54, 40, 24, SUN, 3, 1.3) + sign("字", 304, 72, 17, INK))
    return room("#E6ECF0", "#D3D0CB") + win + person("man", 56, 197, 1.12, arm="point", mood="talk") + person("gma", 222, 197, 1.05, mood="smile") + ni(284, "wave", s=1.05) + tr(ph, 20, 0) + at("窗口", 162, 82, 42, 62) + at("人为", 162, 82, 42, 62, own=True) + at("简化 数字化 依赖", 324, 52, 28, 47)


def h6_06_3():
    """您心目中理想的城市是什么样的？ / 到处都有公园，走路安全舒服，邻居之间的氛围也很亲切。"""
    b = area(128, 60, 200, 22, GRASS) + building(152, 66, 34, 40, "", "#E3ECF5", INDIGO, door=False) + building(268, 66, 34, 34, "", "#F3E3C9", SEAL, door=False) + tree(142, 74, .6) + tree(204, 74, .6) + tree(320, 74, .6) + folk(226, 74, .8, SEAL) + folk(248, 74, .8, JADE) + heart(237, 44, .7) + sun(206, 22, 6)
    return _metro() + _press() + ni(262) + say(228, 44, 214, 76, 262, 94, b) + at("心目 样 理念", 228, 44, 104, 37) + at("中", 228, 44, 104, 37, own=True) + at("氛围", 237, 58, 24, 24) + at("城镇 都市", 212, 52, 70, 30)


def h6_06_4():
    """您最想提哪一条？ / 在地铁站附近多放一些共享单车。"""
    ex = rect(136, 56, 74, 96, "#C9D6DF", 2) + rect(136, 56, 74, 22, INDIGO, 2) + sign("地铁站", 173, 73, 16) + rect(146, 84, 54, 68, "#4C5560", 1, 1.6) + line("M150 144H196M156 134H190M162 124H184", 2, GREY_L)
    return outside(SUNNY, "#DAD6CE") + skyline(20, 150, .8) + ex + "".join(bike(x, 176 + y, 1.0, c) for x, y, c in ((322, 4, ORANGE), (326, -32, JADE))) + _press(76, "happy") + ni(244, "point") + ar(222, 34) + wc("家", 290, 34, 46) + at("打动", 76, 130, 44, 62) + at("规划 日后 往后", 285, 90, 72, 84) + at("民众 群众", 244, 130, 44, 66)


def h6_06_5():
    """新的地铁线对您的日常出行有什么影响？ / 以前上班要换乘两次，现在一条线就到。"""
    dots = lambda xs, y: "".join(circ(x, y, 4.6, WHITE, 1.8) for x in xs)
    p = line("M160 24H200L214 46H250L262 24H300", 6) + line("M160 24H200", 4, SEAL) + line("M200 24L214 46H250", 4, SUN) + line("M250 46L262 24H300", 4, JADE) + dots((160, 204, 254, 300), 24) + line("M160 72H300", 6) + line("M160 72H300", 4, INDIGO) + dots((160, 300), 72) + TICK(322, 48, .9)
    return _metro() + panel(134, 6, 210, 86, p) + _press() + ni(246, "point", flip=True, s=1.0) + at("线", 230, 72, 76, 12)


def h6_06_6():
    """高峰的时候车厢特别拥挤。 / 我一般提前半个小时出门，避开人最多的时候。"""
    car = rect(108, 8, 116, 74, INDIGO, 8, 2) + rect(114, 16, 104, 44, SKYW, 3, 1.4) + "".join(folk(124 + i * 14, 52 + (i % 2) * 6, 1.0, c) for i, c in enumerate((SEAL, JADE, SUN, PURPLE, ORANGE, GREY, SEAL))) + line("M114 66H218", 3, WHITE)
    return _metro() + tr(car, -4, 0) + _press() + ni(262) + say(286, 44, 122, 60, 266, 94, clock(256, 44, 20, 7) + ar(280, 44) + folk(322, 52, 1.3, "#6D8F76")) + at("拥挤 高峰", 162, 42, 56, 36) + at("避", 286, 44, 58, 28)


def h6_06_7():
    """您觉得还有什么需要改进的地方？ / 我希望地铁站和公交站之间的通道能再短一点。"""
    p = rect(120, 26, 46, 40, INDIGO, 3, 1.8) + wc("地铁", 143, 46, 26) + rect(166, 40, 104, 18, "#D8CFC2", 0, 1.8) + line("M176 49H260", 2, GREY) + bus(302, 66, .8)
    p2 = arrow("M176 74H200M191 66L201 74L191 82", 3.6) + arrow("M260 74H236M245 66L235 74L245 82", 3.6)
    return _metro() + panel(108, 6, 236, 86, p + p2) + _press() + ni(246, "point", flip=True, s=1.0) + at("通道 输送", 218, 49, 54, 16) + at("路况", 218, 49, 54, 16)


def h6_06_8():
    """未来的城市交通应该往哪个方向发展？ / 让更多人愿意放弃开车，城市才会更干净、更安静。"""
    return outside(SUNNY, "#DAD6CE") + skyline(196, 150, .9) + tree(196, 152, .9) + tree(336, 152, .9) + area(-4, 158, 368, 44, "#A9A8A6") + _press(76) + bus(286, 176, 1.3) + ni(182, "point", s=1.05) + panel(110, 8, 96, 54, ecar(138, 50, 48, GREY, False) + cross(138, 36, 10) + ar(166, 34)) + at("优先", 286, 146, 54, 34) + at("货车 运送 衣食住行")


def h6_06_p1():
    """他一到家便睡了。"""
    b, over = bed(100, 190, 190, INDIGO)
    return room("#F1E7DA", "#D9C3A0") + window(276, 16, 64, 58, "night") + porch(12, 60, 150) + b + lying("suhaimi", 100, 190) + over + sign("z", 210, 92, 22, INDIGO) + sign("z", 228, 72, 28, INDIGO) + black_bag(82, 197, .8)


def h6_06_p2():
    """按一下，门便开了。"""
    btn = rect(196, 88, 20, 32, GREY_L, 3, 1.8) + circ(206, 104, 6, SEAL, 1.4)
    return room("#E8EEF2", "#CFC9C0") + rect(236, 30, 100, 122, WOOD_D, 2) + rect(244, 38, 84, 114, "#CFE3F2", 1, 1.4) + rect(244, 38, 14, 114, GREY_L, 1, 1.6) + rect(314, 38, 14, 114, GREY_L, 1, 1.6) + arrow("M280 94H264M272 86L263 94L272 102", 4) + arrow("M292 94H308M300 86L309 94L300 102", 4) + btn + person("liuxiaolu", 156, 197, 1.2, arm="point", mood="happy")


def h6_06_p3():
    """水开了，便可以泡茶。"""
    return room("#F4EBDD", "#DCCBAE") + window(24, 18, 60, 56) + person("gpa", 176, 212, 1.3, arm="point", mood="happy", bust=True) + table(40, 330, 156) + tr(path("M-22 0Q-28 -26 0 -28Q28 -26 22 0Z", SEAL, 2) + line("M-14 -27Q0 -46 14 -27", 3) + line("M22 -14L36 -24", 5) + line("M34 -34q5 -7 0 -14M42 -32q5 -7 0 -14", 2.4, GREY), 256, 156) + wd("茶", 100, 156, 46)


# ---------------------------------------------------------------- 7 Seni gunting kertas
def cutout(cx, cy, s=1.0, t="福", c=SEAL):
    """a red paper cutting: a flower-edged disc round a character"""
    pet = "".join(circ(20 * math.cos(a), 20 * math.sin(a), 8, c, .8) for a in (i * math.pi / 4 for i in range(8)))
    return tr(pet + circ(0, 0, 22, c, .8) + "".join(circ(20 * math.cos(a), 20 * math.sin(a), 2.6, WHITE, .1) for a in (i * math.pi / 4 for i in range(8))) + circ(0, 0, 15, WHITE, .1) + sign(t, 0, 8, 22, c), cx, cy, s)


def scissors(cx, cy, s=1.0, rot=0):
    return tr(line("M-14 -16L6 8M14 -16L-6 8", 4.6, GREY) + circ(-9, 14, 6, "none", 3) + circ(9, 14, 6, "none", 3) + dot(0, 0, 2), cx, cy, s, rot=rot)


def _craft(**k):
    """the paper-cutting stall and its old master"""
    return room("#F8EADB", "#D9BE98") + lantern(26) + rect(48, 10, 72, 32, SEAL, 3) + sign("剪纸", 84, 34.5, 24) + person("gma", 78, 208, 1.12, bust=True, **k) + table(4, 156, 154) + scissors(122, 142, .8, 80)


def h6_07_1():
    """传统文化和做生意能一起发展吗？ / 我觉得可以，前提是留住本地的老师傅，不要让老街只剩下卖同样东西的商店。"""
    same = "".join(building(170 + i * 24, 68, 21, 34, "", "#EDE6DE", GREY, door=False, win=False) for i in range(3)) + cross(205, 52, 12)
    b = same + bar(250) + old_house(258, 70, 54, 36) + unseen(lambda: person("elder", 332, 78, .5, mood="happy", bust=True))
    return _craft(mood="talk", arm="point") + ni(252) + say(256, 44, 188, 70, 254, 96, b) + person("aina", 324, 197, 1.05, mood="smile") + at("前提", 300, 46, 46, 32) + at("古人 遗产 民俗", 285, 50, 30, 24)


def h6_07_2():
    """年轻人觉得传统艺术节奏太慢了。 / 可以把传统元素融入现代设计，让剪纸走进当代生活。"""
    b = cutout(186, 44, .8) + ar(212) + shirt(262, 44, 1.0, WHITE) + tr(cutout(0, 0, .42), 262, 48) + mug(304, 60, 28, WHITE) + tr(cutout(0, 0, .26), 301, 47)
    return _craft(mood="worry") + ni(252) + say(250, 44, 176, 68, 254, 96, b) + at("融入 元素 当代", 274, 46, 52, 30) + at("传承", 186, 44, 24)


def h6_07_3():
    """数字化的视频让大家不想来现场看了。 / 网上的视频反而能激发更多人的兴趣。"""
    scr = big_phone(188, 46, 38, cutout(188, 42, .44)) + ar(216) + "".join(folk(250 + i * 18, 40 + (i % 2) * 20, .95, c) for i, c in enumerate((SEAL, INDIGO, JADE, SUN, PURPLE)))
    return _craft(mood="talk", arm="point") + ni(252) + say(250, 44, 176, 74, 254, 98, scr) + at("激发", 286, 46, 48, 32) + at("就算", 188, 46, 20, 33)


def h6_07_4():
    """下个月我们要给中学生办一次展览。 / 可以让他们自己剪一张，再拍成短视频分享给朋友。"""
    return room("#F8EADB", "#D9BE98") + rect(40, 8, 280, 60, "#F3E3C9", 3) + "".join(cutout(80 + i * 66, 38, .82, t) for i, t in enumerate("春福花鱼")) + person("gma", 60, 197, 1.05, arm="point", mood="happy") + ni(306, "point", flip=True, s=1.05) + person("teeng", 174, 208, 1.3, bust=True, arm="hold", mood="happy", hold=tr(rect(-9, -9, 18, 18, SEAL, 1, 1.6), 0, 4)) + table(112, 256, 156) + scissors(224, 146, .7, 80) + rect(126, 150, 22, 6, SEAL, 1, 1.4) \
        + at("延续 生命力", 183, 140, 66, 48) + at("文艺 文科", 180, 38, 136, 30)


def h6_07_5():
    """对剪纸感兴趣吗？ / 这些图案太精美了！请问剪一张这么复杂的要多长时间？"""
    return _craft(mood="happy", arm="point") + cutout(196, 62, 1.7, "春") + ni(268, "point", flip=True) + clock(326, 42, 20, None) + at("图案 精美", 196, 62, 52)


def h6_07_6():
    """以前过年家家户户都贴，现在年轻人会剪的越来越少了。 / 有没有想过收几个学生，让更多人继承下去？"""
    p = panel(136, 8, 96, 78, "".join(building(142 + i * 29, 78, 25, 44, "", "#F3E3C9", SEAL, door=False, win=False) + cutout(154.5 + i * 29, 62, .34) for i in range(3)))
    return _craft(mood="worry") + p + ni(262) + say(294, 42, 104, 62, 266, 94, unseen(lambda: person("gma", 266, 78, .56, mood="happy", bust=True) + person("teeng", 318, 78, .6, mood="happy", bust=True)) + cutout(292, 38, .4)) + at("家家户户", 184, 56, 48, 28) + at("继承 徒弟", 294, 44, 50, 29)


def h6_07_7():
    """我女儿帮我在网上开了个账号，每周直播一次。 / 题材也可以更贴近现代生活。"""
    lv = big_phone(188, 62, 62, unseen(lambda: person("gma", 188, 112, .86, mood="happy", bust=True)) + rect(162, 22, 30, 14, SEAL, 2, 1) + sign("直播", 177, 33, 11) + cutout(202, 90, .36))
    return _craft(mood="happy", arm="wave") + lv + ni(262) + say(296, 42, 104, 60, 266, 94, wc("猫", 270, 44, 38) + wc("地铁", 318, 44, 38)) + at("题材 贴近", 296, 43, 48, 26)


def h6_07_8():
    """我教你剪一个最简单的“福”字。 / 就算是最简单的，我可能也会剪坏，您别笑话我。"""
    fold = lambda x, w, h: tr(path(f"M{-w / 2} {-h / 2}H{w / 2}V{h / 2}H{-w / 2}Z", SEAL, 1.8) + line(f"M0 {-h / 2}V{h / 2}", 1.4, WHITE), x, 48)
    p = panel(136, 8, 200, 80, fold(166, 40, 40) + ar(192, 48) + tr(path("M-10 -20H10V20H-10Z", SEAL, 1.8), 232, 48) + ar(250, 48) + cutout(304, 48, .9))
    return _craft(mood="happy", arm="point") + p + ni(238, "hold", s=1.02, hold=tr(rect(-11, -11, 22, 22, SEAL, 1, 1.8), 0, 4)) + scissors(302, 124, 1.0) + at("折", 199, 48, 54, 26)


def h6_07_p1():
    """就算下雨，他也去跑步。"""
    return outside("#BFC9D2", "#A9B7A2") + cloud(70, 30, 1.0, GREY_L) + cloud(290, 28, 1.1, GREY_L) + drops(14, 52, 350, 150, 24) + tree(330, 152, 1.0) + runner("wangdan", 186, 197, 1.3) + line("M112 120H82M108 142H86", 2.8, GREY)


def h6_07_p2():
    """就算很贵，她也想买。"""
    return mall_wall() + tr(path("M-26 -20H26L32 24H-32Z", "#8E3B5E", 2.2) + path("M-14 -20Q-14 -42 0 -42Q14 -42 14 -20", "none", 4) + rect(-6, -8, 12, 9, SUN, 1, 1.4), 254, 122) + rect(206, 148, 96, 8, WOOD, 2) + tag("9999", 254, 58, 22) + person("liuxiaolu", 130, 197, 1.25, arm="cheer", mood="happy") + heart(186, 82, 1.1)


def mall_wall():
    return room("#F6E8EA", "#D9C2C6") + rect(196, 26, 116, 126, "#FDF6F2", 3)


def h6_07_p3():
    """就算输了，我们也很开心。"""
    return outside(SUNNY, GRASS) + rect(130, 10, 100, 40, INK, 4) + sign("0 : 3", 180, 40, 28, SUN) + person("suhaimi", 108, 197, 1.2, arm="cheer", mood="laugh") + person("teenb", 238, 197, 1.2, arm="cheer", mood="laugh") + tr(BALL, 176, 186, 1.0)


# ---------------------------------------------------------------- 8 Tawaran kerja di kota lain
def _cafe8():
    return room("#F2E7DA", "#D5BD9B") + window(16, 14, 60, 56, "afternoon")


def design(cx, cy, s=1.0):
    """a design being drawn"""
    return tr(rect(-18, -20, 36, 40, WHITE, 2, 1.8) + circ(-6, -8, 6, SUN, 1.4) + path("M2 10L10 -4L16 10Z", JADE, 1.4) + rect(-13, 5, 11, 9, INDIGO, 1, 1.4) + path("M14 2L22 -16L27 -13L19 5L13 8Z", ORANGE, 1.4), cx, cy, s)


def h6_08_1():
    """你更倾向一直做设计，还是什么都学一点？ / 先在一个核心领域打好基础，再慢慢学习相关的能力。"""
    tt = rect(206, 20, 84, 14, SUN, 2, 1.8) + rect(238, 34, 20, 40, INDIGO, 2, 1.8) + sign("设", 248, 52, 14) + sign("计", 248, 69, 14)
    return _cafe8() + person("liuxiaolu", 84, 197, 1.12, arm="point", mood="worry") + say(134, 40, 100, 58, 98, 92, design(108, 40, .8) + sign("？", 138, 50, 24, SEAL) + gear(164, 40, 11)) + ni(262) + say(260, 44, 124, 72, 264, 96, tr(tt, 12, 0)) + at("倾向", 134, 40, 48, 28) + at("大师 高手 特长", 260, 46, 24, 32) + at("学问 识", 260, 27, 46, 12)


def h6_08_2():
    """突然换方向，会不会风险太大？ / 可以先通过兼职做一些小项目，验证这条路可行，再正式换工作。"""
    return _cafe8() + left("liuxiaolu", 84, "down", "worry") + ni(262) + say(246, 44, 168, 76, 264, 98, steps(236, 76, 96, 50, 3, SUN) + folk(204, 53, .9, PURPLE) + TICK(236, 32, .8) + tr(flag(0, 0), 268, 26 + 18, .6) + laptop(306, 74, 34)) + at("兼职", 306, 64, 20, 14) + at("可行 验证", 236, 40, 22, 18)


def h6_08_3():
    """工资、发展机会和团队氛围，哪个最重要？ / 我会优先看发展机会，其次是团队氛围。"""
    p = panel(120, 6, 220, 88, sign("1", 136, 38, 19, SEAL) + chart(148, 14, 54, 44) + sign("2", 220, 38, 19, SEAL) + "".join(folk(242 + i * 16, 42, .9, c) for i, c in enumerate((SEAL, INDIGO, JADE))) + sign("3", 300, 38, 19, SEAL) + coins(322, 58, 5, .9) + sign("机会", 175, 82, 15, INK) + sign("团队", 258, 82, 15, INK) + sign("工资", 316, 82, 15, INK))
    return _cafe8() + p + left("liuxiaolu", 84) + ni(238, "point", flip=True, s=1.0) + at("技巧 技艺")


def h6_08_4():
    """下周我就要回复他们了，该怎么决定？ / 先把收获和代价都写下来，再跟家人商量。"""
    b = scales(184, 48, .74) + ar(216) + paper(266, 44, 36, 50, "", 4) + wc("家人", 308, 44, 42)
    return _cafe8() + left("liuxiaolu", 84, "point", "worry") + ni(252) + say(244, 44, 176, 70, 256, 96, b) + bulb(120, 48, .8) + at("代价", 188, 48, 34, 26) + at("步骤", 262, 44, 66, 30) + at("思路", 120, 44, 20, 26)


def _interv(**k):
    return office() + person("man", 82, 208, 1.12, bust=True, **k) + table(8, 172, 154)


def h6_08_5():
    """她原本做设计，为什么想转做产品经理？ / 后来发现自己更喜欢从用户的角度去思考整个产品。"""
    a = unseen(lambda: person("liuxiaolu", 180, 82, .62, bust=True)) + design(212, 34, .6) + ar(222) + unseen(lambda: person("liuxiaolu", 268, 82, .62, bust=True, mood="happy", arm="cheer")) + gear(300, 36, 11) + bulb(300, 66, .4)
    return _interv(mood="talk", arm="point") + ni(238) + say(240, 44, 168, 72, 242, 96, a) + at("原本", 190, 48, 32, 32)


def h6_08_6():
    """她之前有过这方面的经验吗？ / 去年她负责过一个项目，需要跟技术、市场和客服频繁沟通。"""
    c = unseen(lambda: person("liuxiaolu", 232, 96, .7, bust=True, mood="talk")) + "".join(rect(x, y, 40, 19, col, 4, 1.4) + sign(t, x + 20, y + 14, 13) for x, y, t, col in ((166, 16, "技术", INDIGO), (260, 16, "市场", JADE), (268, 48, "客服", SEAL))) + "".join(arrow(d, 3) for d in ("M208 30L218 36M212 38L219 37L217 29", "M258 30L246 36M247 29L245 37L252 38", "M266 58H250M256 52L249 58L256 64"))
    return _interv(mood="talk", arm="point") + ni(238) + say(236, 46, 156, 78, 242, 100, c) + at("频繁", 232, 44, 72, 34) + at("同行")


def h6_08_7():
    """至于她做设计的背景，在新岗位上有什么优势？ / 她很了解用户，跟设计部门沟通的时候也很少产生误会。"""
    b = lens(186, 40, 1.0) + folk(184, 44, .7, JADE) + bar(216) + folk(238, 50, 1.1, PURPLE) + shake(268, 56, PURPLE, INDIGO, .55) + folk(298, 50, 1.1, INDIGO)
    return _interv(mood="happy", arm="point") + ni(238) + bub(b, 242, 158, 242) + at("至于", 268, 46, 44, 24)


def h6_08_8():
    """前三个月她最应该先做什么？ / 先花时间了解现有的用户和数据，找出最需要改进的地方，再制定下一步的计划。"""
    b = columns(168, 66, 34, 34, (.5, .7, 1)) + ar(212) + lens(252, 40, 1.0) + ar(272) + doc(318, 44, "计划", 36, 48)
    return office() + day(116, 40, "三个月", 58, 46, on=True) + person("man", 78, 197, 1.12, arm="wave", mood="happy") + ni(246) + say(250, 44, 184, 66, 250, 94, b) + at("畅通", 78, 130, 42, 62)


def h6_08_p1():
    """爸爸喝茶，至于我，喝牛奶。"""
    return room("#F6EBDD", "#E0CBA8") + window(150, 16, 60, 54) + person("dad", 104, 210, 1.25, bust=True, mood="happy") + person("girl", 256, 210, 1.5, bust=True, arm="cheer", mood="laugh") + table(30, 330, 156) + wd("茶", 150, 156, 38) + wd("牛奶", 202, 156, 24)


def h6_08_p2():
    """衣服买好了，至于鞋，明天再买。"""
    return room("#F6E8EA", "#D9C2C6") + sweater(94, 70, 1.4) + TICK(136, 44, 1.2) + person("mom", 180, 197, 1.2, arm="point", mood="talk") + day(294, 40, "明天", 52, 46, on=True) + wd("鞋", 292, 128, 70)


def h6_08_p3():
    """我会做饭，至于洗碗，你来吧！"""
    return room("#EDF1EC", "#CDC7BC") + person("aina", 116, 197, 1.2, arm="point", mood="laugh") + person("suhaimi", 312, 208, 1.12, bust=True, mood="worry") + counter(196, 350, 146) + "".join(wd("碗", 236 + i * 6, 142 - i * 13, 44) for i in range(4))


# ---------------------------------------------------------------- 9 Desa pegunungan
def _village(sky=SUNNY):
    return outside(sky, GRASS) + mount(110, 150, 1.9) + mount(300, 150, 1.5, "#9DBE93")


def vhouse(x, y=150, w=74, h=52):
    return old_house(x, y, w, h)


def h6_09_1():
    """热门景点每到节假日人就特别多，应该怎么治理？ / 可以实行网上预约，限制每天的人数，同时介绍周边人少的景点，引导游客分开去。"""
    crowd = "".join(folk(140 + i * 13, 40 + (i % 3) * 9, .85, c) for i, c in enumerate((SEAL, INDIGO, JADE, SUN, PURPLE, ORANGE)))
    b = crowd + ar(222, 36) + tree(262, 40, .5) + folk(278, 38, .8, SEAL) + ar(222, 66) + mount(270, 74, .42) + folk(302, 72, .8, JADE)
    return _village() + left("woman", 84) + ni(258, "wave") + say(228, 44, 214, 78, 260, 98, b) + at("热门", 172, 44, 44, 24) + at("周边 引导 名胜", 278, 48, 40, 36) + at("治理 生态")


def h6_09_2():
    """有人提倡慢旅游。 / 比起一天跑好几个景点打卡，慢下来才能真正体会当地人的生活。"""
    b = "".join(film(x, 20, 30, 40, tree(x + 15, 54, .4), "") for x in (134, 168)) + cross(166, 42, 13) + bar(212) + wd("茶", 246, 66, 32) + unseen(lambda: person("elder", 296, 80, .62, mood="happy", bust=True))
    return _village() + left("woman", 84, "wave", "happy") + ni(258) + say(228, 44, 202, 72, 260, 96, b) + person("wangdan", 324, 197, 1.05, mood="happy") + at("打卡", 166, 42, 36, 24) + at("地方", 270, 50, 46, 30, own=True) + at("观光", 166, 42, 36, 24)


def h6_09_3():
    """作为游客，我们能做什么？ / 尊重当地的风俗，不乱扔垃圾，优先去本地人开的小店吃饭买东西。"""
    shop = old_house(164, 150, 100, 66) + rect(188, 88, 52, 20, SEAL, 2, 1.8) + sign("小店", 214, 103, 15)
    return _village() + shop + bin_(338, 156, JADE, .9) + left("woman", 62, "wave", "happy") + person("suhaimi", 130, 197, 1.05, mood="happy") + ni(284, "point", s=1.08) + tr(rect(-7, -5, 14, 10, WHITE, 1, 1.4), 322, 70, 1, rot=20) + arrow("M328 74Q338 78 338 94M329 86L338 96L346 85", 3.4) + at("地方", 214, 116, 56, 38, own=True) + at("古迹", 214, 116, 56, 38)


def h6_09_4():
    """每天最多三百人，你作为客人怎么看？ / 我支持。预约麻烦一点，但游客能避开高峰，村里人的生活也不会被打扰。"""
    bd = line("M176 152V60", 5, WOOD_D) + rect(128, 18, 96, 56, "#F3E3C9", 3) + sign("每天", 176, 40, 16, INK) + sign("300人", 176, 63, 20, SEAL)
    return _village() + bd + left("woman", 78) + ni(262, "wave") + big_phone(318, 74, 48, rect(300, 48, 36, 18, JADE, 3, 1.3) + sign("预约", 318, 62, 14) + TICK(318, 88, .9)) + at("游人", 176, 46, 50, 30)


def _inn():
    return room("#F1E6D4", "#CDB48C")


def h6_09_5():
    """昨晚睡得怎么样？ / 早上醒来听到鸟叫，推开窗户就是山，风光太美了。"""
    w = rect(150, 12, 130, 92, WOOD_D, 3) + rect(156, 18, 118, 80, SUNNY, 1, 1.4) + mount(214, 96, .92) + sun(258, 32, 8) + wc("鸟", 172, 34, 22)
    return _inn() + w + left("woman", 84, "wave", "happy") + ni(306, "point", flip=True) + at("风光 景观", 215, 58, 62, 44)


def h6_09_6():
    """村里的游客越来越多，会不会影响这里的环境？ / 游客一多，垃圾也会跟着增加，很容易破坏这里原始的风景。"""
    litter = tr(rect(-8, -5, 16, 10, WHITE, 1, 1.5), 140, 180, 1, rot=18) + tr(rect(-4, -10, 8, 20, SKYW, 2, 1.5), 236, 186, 1, rot=70) + cup(172, 194, .7) + tr(path("M-9 -6L8 -8L10 7L-7 8Z", OCHRE, 1.5), 206, 176)
    return _village() + tree(196, 152, 1.0) + tree(342, 152, .9) + "".join(folk(160 + i * 16, 138 + (i % 2) * 5, 1.0, c) for i, c in enumerate((SEAL, SUN, PURPLE, JADE, ORANGE, INDIGO))) + litter + left("woman", 84, "point", "worry") + ni(296, "wave", mood="worry") + at("原始", 232, 78, 106, 66)


def h6_09_7():
    """你作为客人怎么看？ / 提前预约可能麻烦一点，但能让游客和这里的人的生活保持和谐。"""
    b = unseen(lambda: person(NI, 176, 80, .62, bust=True, mood="happy") + person("elder", 292, 80, .62, bust=True, mood="happy")) + heart(234, 42, 1.4)
    return _inn() + window(16, 14, 60, 56) + left("woman", 84) + ni(244) + say(234, 44, 168, 70, 248, 96, b) + at("和谐", 234, 44, 80, 32)


def h6_09_8():
    """要不要我给你推荐一条爬山的路线？ / 我更喜欢人少一点的地方，最好能体验一下当地人的生活。"""
    m = rect(130, 8, 132, 82, "#EAF1DC", 3, 2) + mount(196, 74, .74) + line("M144 80Q160 60 176 66T214 44", 3, SEAL) + path("M214 44Q204 30 214 26Q224 30 214 44Z", SEAL, 1.6) + tree(246, 80, .5)
    return _inn() + m + left("woman", 84, "point", "happy") + ni(246, "point", flip=True, s=1.02) + say(312, 44, 76, 60, 262, 98, wc("茶", 312, 44, 40)) + at("地方", 312, 44, 34, 26, own=True)


def h6_09_p1():
    """天亮了，她醒过来了。"""
    b, over = bed(90, 190, 200, PINK)
    return room("#F9EBDC", "#DCC6A6") + window(258, 16, 80, 64, "morning") + b + person("aina", 142, 188, 1.15, bust=True, arm="cheer", mood="happy") + over + clock(214, 44, 22, 6) + line("M96 70l-8 -8M118 58v-11M78 92h-11", 3, SUN)


def h6_09_p2():
    """灯一关，房间暗下来了。"""
    return halves(area(-4, -4, 188, 160, "#F6EBDD") + area(-4, 150, 188, 60, "#DCCBAE") + light(90) + line("M-4 150H180", 1.6), area(180, -4, 188, 160, "#353B57") + area(180, 150, 188, 60, "#4A4F6A") + light(270, on=False) + line("M180 150H364", 1.6), 180) + person("wangdan", 90, 197, 1.15, arm="point", mood="smile") + rect(140, 92, 16, 24, WHITE, 2, 1.8) + rect(145, 98, 6, 11, GREY_L, 1, 1.2) + person("wangdan", 270, 197, 1.15, mood="sleep")


def h6_09_p3():
    """它吃太多，胖起来了。"""
    fat = lambda x, w: tr(wd("猫", 0, 0, 60), x, 180, w)
    return room("#F4EBDD", "#DCCBAE") + window(110, 14, 60, 56) + person("teeng", 46, 197, 1.3, arm="point", mood="laugh") + wd("猫", 122, 188, 46) + arrow("M154 130H190M176 116L192 130L176 144", 6) + unseen(lambda: tr(f'<g transform="scale(1.7 1)">{wd("猫", 0, 0, 74)}</g>', 270, 186)) + wd("鱼", 206, 196, 30)


# ---------------------------------------------------------------- 10 Telepon larut malam
def _nightcall():
    """刘晓露 awake in her bed, 你 at home: both on the phone at night"""
    return halves(area(-4, -4, 184, 160, "#3A3F60") + area(-4, 150, 184, 60, "#55557A") + line("M-4 150H176", 1.6), area(176, -4, 190, 160, "#F6EBDD") + area(176, 150, 190, 60, "#E0CBA8") + line("M176 150H364", 1.6), 178)


def _xl(mood="worry"):
    b, over = bed(6, 190, 164, PURPLE)
    return b + person("liuxiaolu", 82, 192, 1.12, bust=True, arm="phone", mood=mood) + handset(92, 94) + over


def _nn(**k):
    return ni(248, "phone", **k) + held(NI, 248)


def h6_10_1():
    """换了新岗位以后，我已经三个月没睡好了，明明很累，到了深夜却舍不得睡。 / 你白天的时间都被工作占满了，所以舍不得睡。"""
    b = sun(272, 32, 8) + laptop(272, 72, 36) + bar(298) + moon(322, 32, 9) + folk(322, 68, 1.0, PURPLE)
    return _nightcall() + moon(24, 30, 12) + clock(66, 38, 22, 1, 30) + sign("三个月", 128, 40, 17, SUN) + _xl() + _nn() + say(296, 44, 98, 72, 254, 96, b) + at("深夜", 66, 38, 26) + at("明明", 82, 112, 44, 48) + at("岗位", 272, 60, 22, 16)


def h6_10_2():
    """总觉得休息就是浪费时间。 / 睡不好，第二天做事效率更低，休息好了反而做得更快。"""
    b = rect(224, 22, 44, 20, WHITE, 3, 2) + rect(227, 25, 8, 14, SEAL, 1, .5) + chart(284, 12, 44, 34, up=False) + rect(224, 60, 44, 20, WHITE, 3, 2) + rect(227, 63, 38, 14, JADE, 1, .5) + chart(284, 50, 44, 34)
    return _nightcall() + moon(24, 30, 12) + think(108, 38, 92, 54, 92, 92, pile(86, 60, 4, 34) + sign("！", 124, 50, 26, SEAL)) + _xl() + _nn() + say(276, 46, 124, 82, 252, 102, b) + at("歇", 246, 70, 26, 14) + at("灰心", 82, 112, 44, 48)


def h6_10_3():
    """明天的报告很急，我今天一定要写完。 / 先区分一下哪些事真的急。你先睡觉，明天早上头脑清楚，一个小时就能写好。"""
    b = rect(218, 14, 44, 26, "#F1C9C2", 3, 1.6) + sign("急", 240, 34, 18, SEAL) + rect(218, 48, 44, 26, "#CFE8D6", 3, 1.6) + sign("不急", 240, 67, 16, JADE) + bar(272) + sun(302, 26, 8) + laptop(302, 74, 36)
    return _nightcall() + moon(24, 30, 12) + doc(112, 44, "报告", 40, 52) + clock(66, 38, 20, 0, 30) + _xl() + _nn() + say(270, 44, 122, 76, 252, 98, b) + at("区分", 240, 44, 28, 34)


def h6_10_4():
    """这个周末我想好好休息一下，你有什么建议？ / 把工作消息关掉，去海边住几天，按自己的节奏看看书、散散步。"""
    b = big_phone(214, 44, 28, "") + cross(214, 44, 11) + ar(236) + rect(264, 16, 70, 56, SUNNY, 3, 1.4) + area(265, 50, 68, 21, WATER) + sun(318, 30, 6) + line("M272 58h16M296 64h18", 2, WHITE) + folk(284, 62, .8, PURPLE)
    return _nightcall() + moon(24, 30, 12) + _xl("happy") + _nn() + say(270, 44, 148, 72, 252, 96, b) + day(100, 40, "周末", 52, 46, on=True) + at("当下 节奏 减压", 299, 44, 37, 30) + at("迈", 82, 112, 44, 48) + at("身心 心灵", 299, 44, 37, 30) + at("散", 299, 44, 37, 30, own=True)


def _council():
    return room("#EEF0E6", "#CFC6B2") + window(16, 14, 60, 56, "afternoon") + plant(28, 197, 1.6)


def _advis(**k):
    return person("teacher", 92, 200, 1.12, legs="sit", **k) + rect(60, 184, 64, 8, SEAL, 3) + person(NI, 262, 200, 1.12, legs="sit", arm="wave") + rect(230, 184, 64, 8, INDIGO, 3) + rect(152, 160, 50, 6, WOOD, 2) + line("M160 166V198M194 166V198", 3.4) + mug(177, 160, 16)


def h6_10_5():
    """她最近怎么了？ / 我的朋友最近三个月一直失眠，白天特别疲劳，这些症状越来越严重了。"""
    b = rect(164, 12, 58, 62, "#3A3F60", 3, 1.4) + moon(208, 26, 7) + unseen(lambda: person("liuxiaolu", 188, 88, .62, bust=True, mood="worry")) + ar(228) + sun(306, 24, 7) + unseen(lambda: person("liuxiaolu", 276, 88, .62, bust=True, mood="sleep")) + sign("z", 298, 48, 15, INDIGO)
    return _council() + _advis(mood="talk", arm="point") + say(240, 44, 176, 74, 264, 104, b) + at("症状 疲劳", 276, 48, 30, 32) + at("保健", 92, 134, 40, 60)


def h6_10_6():
    """这些情况是从什么时候开始的？ / 大概是从她换了新岗位开始的，任务多、要求高。"""
    b = sign("新", 184, 32, 18, SEAL) + rect(168, 40, 32, 24, INK, 2, 1.6) + rect(172, 44, 24, 16, SKYW, 1, 1) + ar(208) + pile(250, 74, 6, 34) + pile(292, 74, 5, 34) + unseen(lambda: person("liuxiaolu", 271, 96, .6, bust=True, mood="worry"))
    return _council() + _advis(mood="talk", arm="point") + say(240, 44, 164, 74, 264, 104, b) + at("岗位", 184, 42, 24, 28)


def h6_10_7():
    """她平时有什么方法让自己放松吗？ / 以前她常去游泳放松，但现在回家只想躺着看手机。"""
    b = wc("游泳", 188, 46, 48) + cross(188, 46, 12) + ar(220) + rect(248, 46, 74, 20, PURPLE, 6, 1.8) + unseen(lambda: person("liuxiaolu", 266, 80, .58, bust=True)) + rect(244, 60, 82, 10, PURPLE, 4, 1.6) + big_phone(302, 38, 18)
    return _council() + _advis(mood="smile") + say(242, 44, 172, 72, 264, 104, b)


def h6_10_8():
    """先从小事开始改变，睡前一小时不看手机。 / 我会陪她试试，慢慢摆脱这个习惯。"""
    b = clock(186, 44, 21, 10) + big_phone(228, 44, 28) + cross(228, 44, 12) + ar(248) + night_bed(304, 46, 56)
    return _council() + _advis(mood="happy", arm="point") + say(246, 44, 176, 72, 264, 104, b) + at("摆脱", 228, 44, 22, 28)


def h6_10_p1():
    """要下雨了，非带伞不可。"""
    return outside("#C7CDD4", "#B9B7B2") + "".join(cloud(x, 34, 1.3, "#9AA3AC") for x in (70, 180, 296)) + building(12, 150, 78, 74, "", "#F3E3C9", SEAL) + person("mom", 160, 197, 1.2, arm="point", mood="talk") + person("boy", 262, 197, 1.5, arm="hold", mood="worry") + tr(rect(-3, -46, 6, 46, INDIGO, 3, 1.8) + path("M-7 -44L0 -58L7 -44L3 -10H-3Z", INDIGO, 1.8) + line("M0 0V8Q0 14 7 12", 3), 212, 156)


def h6_10_p2():
    """牙太疼了，非看医生不可。"""
    return clinic() + person("suhaimi", 112, 197, 1.2, arm="phone", mood="cry") + bang(112, 96, .9) + lady_doctor(236, arm="point", mood="talk")


def h6_10_p3():
    """他非买这双鞋不可！"""
    return room("#EEF0F4", "#CDC8C0") + rect(206, 100, 124, 52, "#D9C6A5", 3) + wd("鞋", 268, 100, 76) + star(320, 44, 1.0) + star(222, 40, .8) + person("teenb", 132, 197, 1.35, arm="cheer", mood="happy") + heart(190, 60, 1.0) + rect(20, 14, 70, 30, SEAL, 3) + sign("鞋店", 55, 36, 21)
