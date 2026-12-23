"""HSK 1: ten chapters in pictures (see panels.py). The story: 你's first month in a new city. 王丹 sits next to you in class,
苏海蜜 takes you to eat, 刘晓露 and 艾娜 become friends; Huhu takes a turn now and then."""

from .ink import (INK, WHITE, SEAL, INDIGO, JADE, OCHRE, SUN, ORANGE, PURPLE, WOOD, WOOD_D, SKYW, WATER, GREY_L, LEAF, PINK, circ,
                  ell, rect, path, line, flat, dot, tr)
from .cast import person, huhu, CAST
from .panels import NI, SKY, WALK, GRASS, PW, sign, area, arrow, suitcase, houses, pavement
from .stagekit import (at, unseen, wd, wc, room, outside, sun, moon, cloud, drops, flakes, window, board, clock, table, counter, building,
                       tree, say, think, ask, heart, cross, tag, lantern, chair, book)


# ---------------------------------------------------------------- 1 Perkenalan diri
def _class(text="汉字"):
    return room("#F1E7D6") + board(118, 12, 124, 56, text, 26) + window(14, 22, 42, 52) + window(304, 22, 42, 52)


def h1_01_1():
    """你叫什么名字？ / 你好，我叫…"""
    return (_class() + person("wangdan", 132, 197, 1.12, arm="wave", mood="happy")
            + person(NI, 228, 197, 1.12, arm="wave", flip=True) + say(84, 88, 62, 34, 114, 108, text="你好", size=21)
            + say(276, 88, 62, 34, 246, 108, text="你好", size=21)
            + at("汉字 中文", 180, 40, 40, 26) + at("你好", 84, 88, 36, 22) + at("新 对不起") + at("人", 180, 146, 80, 58))


def _globe(cx, cy, r=34):
    return (circ(cx, cy, r, WATER) + flat(f"M{cx - 22} {cy - 16}q10 -10 22 -5q4 8 -4 12q-2 10 -10 8q-10 -4 -8 -15Z", LEAF)
            + flat(f"M{cx + 6} {cy - 2}q12 -6 20 2q2 12 -8 20q-8 2 -9 -7q-7 -6 -3 -15Z", LEAF)
            + flat(f"M{cx - 16} {cy + 12}q8 -3 12 4q0 9 -6 11q-7 -5 -6 -15Z", LEAF)
            + path(f"M{cx + r * .75:.0f} {cy - r * .95:.0f}Q{cx + r * 1.7:.0f} {cy + r * .3:.0f} {cx} {cy + r + 7}", "none", 3)
            + rect(cx - 16, cy + r + 6, 32, 6, WOOD_D, 2))


def h1_01_2():
    """你是哪国人？ / 我是…人，你呢？"""
    return (room("#F1E7D6") + window(18, 18, 50, 56) + board(268, 16, 76, 46, "汉语", 22)
            + person("wangdan", 88, 197, 1.12, arm="down", mood="talk") + person(NI, 276, 197, 1.12, arm="point", flip=True)
            + table(136, 224, 150) + _globe(180, 104) + ask(128, 60, 104, 88)
            + at("国 哪", 180, 104, 38) + at("不"))


def h1_01_3():
    """我是中国人。你学习汉语几个月了？ / 六个月了。"""
    return (_class("学习") + person("wangdan", 112, 197, 1.1, mood="happy")
            + person(NI, 246, 197, 1.1, arm="hold", hold=book(0, -3, 34, 26, "汉语"))
            + say(62, 92, 70, 34, 94, 112, text="中国", size=22) + say(302, 88, 82, 34, 264, 110, text="六个月", size=20)
            + at("中国", 62, 92, 40, 22) + at("月", 302, 88, 46, 22) + at("年 天") + at("学习", 180, 40, 44, 26)
            + at("汉语", 246, 139, 24, 20))


def h1_01_4():
    """我去学校学习汉语，你也去吗？ / 好，我也去！"""
    return (outside() + tree(24, 152, 1.1) + building(196, 150, 140, 118, "学校") + tree(352, 152, 1)
            + person("wangdan", 82, 197, .98, arm="point", mood="happy") + person(NI, 138, 197, .98, arm="cheer")
            + arrow("M176 178H262M248 166L262 178L248 190", 6)
            + at("学校", 266, 88, 76, 66) + at("去", 220, 178, 50, 18) + at("来") + at("朋友", 110, 150, 58, 50) + at("高兴", 138, 148, 32, 54) + at("谢谢"))


def _study(text, who, w=150):
    return outside() + tree(30, 152, 1) + building(180 - w / 2, 150, w, 112, text) + tree(330, 152, 1) + who


def h1_01_p1():
    return _study("小学", person("boy", 180, 197, 1.3, arm="wave", mood="happy")
                  + at("小学", 180, 50, 50, 18) + at("小学生", 180, 158, 34, 44), 120)


def h1_01_p2():
    return _study("中学", person("teenb", 180, 197, 1.2, arm="wave", mood="smile") + at("中学生", 180, 146, 34, 54), 140)


def h1_01_p3():
    return _study("大学", person("aina", 150, 197, 1.1, arm="wave", mood="happy", flip=True)
                  + person("liuxiaolu", 210, 197, 1.1, mood="happy") + at("大学生", 180, 145, 64, 56), 190)


# ---------------------------------------------------------------- 2 Pesan makanan & minuman
def _diner():
    return room("#F3E0CC", "#E3C9A3") + lantern(30) + lantern(330)


def _notepad():
    return rect(-9, -8, 18, 22, WHITE, 1, 1.6) + line("M-5 -2H5M-5 3H5M-5 8H2", 1.2)


def h1_02_1():
    """您想吃什么？ / 我想吃面条儿。"""
    return (_diner() + person("suhaimi", 84, 208, 1.12, bust=True) + person(NI, 168, 208, 1.12, bust=True)
            + table(30, 222, 152) + wd("杯子", 126, 153, 22) + wd("杯子", 208, 153, 22)
            + person("waiter", 292, 197, 1.12, arm="hold", mood="talk", hold=_notepad()) + say(192, 48, 84, 66, 176, 94, wc("面条儿", 192, 48, 52))
            + at("面条儿 吃", 192, 48, 46, 36) + at("晚饭") + at("杯子", 126, 142, 20))


def h1_02_2():
    """您想喝什么？ / 请给我一些茶。"""
    return (_diner() + rect(64, 72, 110, 6, WOOD_D, 1) + wd("水", 84, 72, 18) + wd("牛奶", 119, 72, 20) + wd("杯子", 154, 72, 26)
            + person("waiter", 118, 197, 1.12, arm="hold", mood="talk", hold=_notepad())
            + person(NI, 238, 208, 1.12, bust=True) + table(190, 330, 152) + say(292, 56, 76, 60, 256, 98, wc("茶", 292, 56, 48))
            + at("茶 喝", 292, 56, 42, 34) + at("水", 84, 50, 19, 24) + at("牛奶", 119, 50, 19, 24))


def _ice(cx, cy, s=1.0):
    return tr(path("M-13 -20H13L10 20H-10Z", "#CFE6F2", 2) + rect(-9, -10, 9, 9, WHITE, 1, 1.3) + rect(1, -3, 8, 8, WHITE, 1, 1.3)
              + rect(-6, 3, 8, 8, WHITE, 1, 1.3) + line("M4 -20L9 -34", 2.4, SEAL), cx, cy, s)


def h1_02_3():
    """茶要热的吗？ / 我要热的，谢谢。"""
    return (_diner() + person("waiter", 72, 208, 1.12, arm="point", mood="talk", bust=True)
            + person(NI, 294, 208, 1.12, arm="point", flip=True, bust=True)
            + table(14, 346, 154) + wd("茶", 206, 156, 66) + _ice(140, 134, 1.0)
            + say(286, 62, 52, 40, 288, 100, text="热", size=26, ink=SEAL) + at("热 要", 206, 130, 42, 36) + at("谢谢", 294, 150, 32, 40))


def h1_02_4():
    """您还要吃什么吗？ / 不要了，谢谢。"""
    poster = rect(128, 10, 116, 86, WHITE, 3) + rect(128, 10, 116, 8, SEAL, 2)
    foods = "".join(wc(h, x, y, 32) for h, x, y in (("饺子", 150, 38), ("包子", 186, 38), ("米饭", 222, 38), ("鸡蛋", 150, 75), ("菜", 186, 75), ("面包", 222, 76)))
    return (_diner() + poster + foods + person("waiter", 78, 197, 1.1, arm="point", mood="talk")
            + person(NI, 226, 210, 1.05, arm="wave", bust=True) + person("suhaimi", 296, 210, 1.05, arm="eat", mood="happy", bust=True)
            + table(176, 346, 156) + wd("面条儿", 296, 158, 30) + wd("茶", 256, 158, 22)
            + at("饺子", 150, 39, 20, 16) + at("包子", 186, 39, 20, 16) + at("米饭", 222, 40, 18, 18) + at("鸡蛋", 150, 75, 18, 16) + at("面包", 222, 76, 19, 16) + at("午饭")
            + at("菜 这些", 186, 75, 18, 18) + at("不要", 236, 128, 34, 40) + at("还"))


def h1_02_p1():
    return (_diner() + person(NI, 44, 197, 1.12) + person("waiter", 122, 197, 1.12, arm="point", mood="happy") + table(232, 346, 146) + chair(208, 197, 1.05)
            + wd("茶", 292, 147, 34) + rect(84, 14, 76, 60, WOOD_D, 3) + rect(88, 18, 68, 52, WHITE, 1, 1.4) + wc("做饭", 122, 44, 46)
            + at("做饭", 122, 44, 42, 34) + at("椅子", 210, 166, 26, 38) + at("桌子", 289, 168, 62, 36))


def h1_02_p2():
    return (_diner() + person("suhaimi", 92, 226, 1.5, arm="point", mood="happy", bust=True) + wd("茶", 192, 156, 50)
            + person(NI, 274, 226, 1.5, bust=True) + table(24, 336, 154))


def h1_02_p3():
    return (_diner() + person("liuxiaolu", 96, 226, 1.5, arm="point", mood="happy", bust=True)
            + person("aina", 278, 226, 1.5, mood="happy", bust=True) + table(24, 336, 154) + wd("包子", 188, 156, 62) + at("早饭", 188, 134, 38, 32))


# ---------------------------------------------------------------- 3 Belanja & tanya harga
def _apple(cx, cy, w=30):
    return wc("苹果", cx, cy, w * .8)


def _shop(text="水果"):
    aw = "".join(path(f"M{x} 0H{x + 30}V16Q{x + 15} 26 {x} 16Z", SEAL if i % 2 == 0 else WHITE, 1.6) for i, x in enumerate(range(0, 360, 30)))
    return room("#F4E7D3") + aw + (rect(140, 30, 80, 30, JADE, 4) + sign(text, 180, 52.5, 21) if text else "")


def _crate(x, y, w, body):
    return body + rect(x, y, w, 24, WOOD, 2) + line(f"M{x} {y + 12}H{x + w}", 1.4)


def _apples(x, y, n, w=30, gap=24):
    return "".join(_apple(x + i * gap, y, w) for i in range(n))


def h1_03_1():
    """你想买什么水果？ / 我想买苹果。"""
    return (_shop() + person("clerk", 96, 206, 1.12, arm="wave", mood="talk", bust=True) + counter(14, 226, 152)
            + wd("水果", 178, 150, 54) + wd("香蕉", 38, 149, 34) + person(NI, 270, 197, 1.12)
            + say(310, 62, 62, 54, 284, 94, _apple(310, 62, 48))
            + at("水果", 178, 124, 34, 32) + at("苹果 买", 310, 62, 34, 30) + at("卖", 96, 128, 34, 42) + at("东西", 116, 134, 100, 26))


def h1_03_2():
    """苹果很好吃！ / 苹果多少钱一个？"""
    return (_shop() + person("clerk", 80, 206, 1.12, arm="point", mood="happy", bust=True) + counter(14, 236, 156)
            + _crate(128, 134, 96, _apples(142, 122, 4, 40, 23)) + person(NI, 284, 197, 1.12, arm="point", flip=True)
            + ask(262, 58, 276, 88) + at("好吃 苹果 这个", 176, 128, 52, 28) + at("多少", 262, 58, 26, 24))


def h1_03_3():
    """一个两块钱。你要买几个？ / 我要五个。"""
    return (_shop() + person("clerk", 58, 206, 1.12, mood="happy", bust=True) + counter(8, 262, 156)
            + _apples(122, 134, 5, 42, 28) + rect(108, 78, 124, 30, WHITE, 4, 1.8) + sign("一个两块钱", 170, 98.5, 20, SEAL)
            + person(NI, 306, 197, 1.12, arm="wave", flip=True) + at("五 几 个", 178, 134, 76, 22) + at("钱 块 两", 170, 93, 68, 20)
            + at("一", 122, 134, 18))


def h1_03_4():
    """这个水果也很好吃，你要吗？ / 今天不要了，明天再买。"""
    bag = path("M-12 -14H12L15 16H-15Z", WHITE, 1.8) + path("M-6 -14Q0 -26 6 -14", "none", 1.8) + flat("M-6 0h12v8h-12Z", SEAL)
    cal = rect(24, 34, 52, 52, WHITE, 3) + rect(24, 34, 52, 13, SEAL, 3) + sign("六号", 50, 73, 21, INK)
    return (_shop() + cal + person("clerk", 122, 206, 1.12, arm="point", mood="happy", bust=True)
            + counter(20, 216, 156) + wd("水果", 52, 153, 46) + wd("香蕉", 186, 153, 46) + person(NI, 270, 197, 1.12, arm="wave", flip=True)
            + tr(bag, 296, 168, 1.05) + say(306, 66, 66, 34, 284, 94, text="明天", size=21)
            + at("六 号", 50, 60, 32) + at("那个", 50, 134, 30) + at("再"))


def h1_03_p1():
    shelf = rect(196, 100, 150, 6, WOOD_D, 1) + wd("书包", 222, 100, 34) + wd("衣服", 272, 98, 46) + wd("杯子", 320, 100, 30)
    return room() + shelf + person("aina", 118, 197, 1.2, arm="down", mood="talk") + ask(166, 48, 136, 80)


def h1_03_p2():
    return (_shop("") + person("clerk", 84, 206, 1.15, arm="point", mood="talk", bust=True) + counter(16, 344, 156)
            + person("suhaimi", 300, 206, 1.1, mood="happy", bust=True) + _apples(150, 132, 4, 44, 28) + ask(136, 62, 104, 90)
            )


def h1_03_p3():
    def bag(cx, c, t):
        return (path(f"M{cx - 26} 96H{cx + 26}L{cx + 30} 138H{cx - 30}Z", c) + path(f"M{cx - 12} 96Q{cx} 70 {cx + 12} 96", "none", 2.4)
                + rect(cx - 6, 104, 12, 8, SUN, 1, 1.4) + tag(t, cx, 158, 15))
    return (room() + rect(18, 138, 220, 7, WOOD_D, 1) + bag(66, INDIGO, "六百零五元") + bag(180, SEAL, "二千元")
            + person("wangdan", 296, 197, 1.18, mood="talk") + ask(252, 52, 282, 80)
            + at("便宜 百 六 元 哪个 零", 66, 158, 50, 16) + at("贵 二 千", 180, 158, 36, 16) + at("哪些", 122, 118, 100, 42))


# ---------------------------------------------------------------- 4 Tanya waktu & jadwal
def h1_04_1():
    """现在几点了？ / 现在上午十点半。"""
    return (room("#F1E7D6") + window(18, 22, 54, 60) + clock(180, 54, 42, 10, 30)
            + person("liuxiaolu", 104, 197, 1.12, mood="talk") + person(NI, 262, 197, 1.12, arm="point", flip=True)
            + ask(108, 58, 104, 88)
            + at("点 半 分 十 现在 时间 时候 分钟", 180, 54, 46) + at("上午", 45, 52, 32, 34) + at("上课"))


def _week():
    out = rect(76, 10, 208, 78, WHITE, 3) + rect(76, 10, 208, 9, SEAL, 2)
    for i, (d, n) in enumerate((("昨天", "一"), ("今天", "二"), ("明天", "三"))):
        x = 76 + i * 69.3
        if i == 2:
            out += rect(x + 3, 23, 63, 62, "#FBE3B8", 4, 2)
        out += sign(d, x + 34.7, 46, 20, SEAL if i == 2 else INK) + sign("星期" + n, x + 34.7, 73, 17, INK)
    return out + line("M145.3 24V84M214.6 24V84", 1)


def h1_04_2():
    """明天星期几？ / 明天星期三。"""
    return (room("#F1E7D6") + _week() + person("liuxiaolu", 74, 197, 1.06, mood="talk") + person(NI, 286, 197, 1.06, arm="point", flip=True)
            + at("明天 三 星期", 249, 54, 36, 34) + at("今天", 180, 54, 34, 32) + at("昨天", 111, 54, 34, 32)
            + at("今年 去年 明年 日", 180, 48, 108, 44) + at("岁"))


def h1_04_3():
    """明天下午你忙不忙？我们几点去看电影？ / 下午三点去吧。"""
    return (room("#F1E7D6") + window(150, 14, 60, 62, "afternoon") + person("liuxiaolu", 112, 197, 1.1, mood="happy")
            + person(NI, 248, 197, 1.1, arm="wave", flip=True) + say(62, 62, 84, 62, 98, 104, wc("电影", 62, 62, 60))
            + say(306, 60, 72, 66, 264, 104, clock(306, 60, 27, 3)) + at("下午", 180, 45, 36, 36)
            + at("三 点", 306, 60, 32))


def h1_04_4():
    """我们在电影院见。"""
    return (outside() + sun(28, 26, 10) + building(76, 150, 208, 134, "电影院", "#F3E3C9", INDIGO, door=False, win=False)
            + wc("电影", 124, 82, 58) + clock(236, 82, 25, 3) + rect(150, 116, 60, 34, "#3B3533", 1)
            + person("liuxiaolu", 66, 197, .98, arm="wave", mood="happy") + person("wangdan", 180, 197, .98, mood="happy")
            + person(NI, 296, 197, .98, arm="wave", flip=True) + at("电影院", 180, 28, 70, 22) + at("见", 180, 150, 140, 52))


def _hour(kind, hh, who, wall="#F4E9D8"):
    return room(wall) + window(20, 20, 92, 96, kind) + clock(300, 62, 40, hh) + who


def h1_04_p1():
    return _hour("morning", 8, person("wangdan", 200, 197, 1.2, arm="wave", mood="happy") + wd("书包", 256, 196, 36)
                 + at("早 八", 300, 62, 44) + at("上学", 214, 142, 64, 58))


def h1_04_p2():
    return _hour("afternoon", 3, person("aina", 200, 197, 1.25, arm="hold", hold=book(0, -2, 34, 26), mood="smile") + at("白天", 66, 68, 50))


def h1_04_p3():
    return _hour("night", 7, person("suhaimi", 196, 212, 1.16, arm="eat", mood="happy", bust=True) + table(120, 280, 158)
                 + wd("面条儿", 246, 160, 34) + at("晚上", 66, 68, 50) + at("七", 300, 62, 44), "#E9DCC9")


# ---------------------------------------------------------------- 5 Keluarga & pekerjaan
def _photo(x, y, w, h):
    k = h / 118
    def folk():
        return "".join(tr(person(p, 0, 0, 1, mood="happy"), cx, y + h - 7, .84 * k)
                       for p, cx in (("dad", x + w * .16), ("mom", x + w * .39), ("teeng", x + w * .62), (NI, x + w * .84)))
    return rect(x, y, w, h, WOOD_D, 3) + rect(x + 5, y + 5, w - 10, h - 10, "#EAF1EC", 1, 1.4) + unseen(folk)


def h1_05_1():
    """你家有几口人？ / 我家有四口人。"""
    return (room("#F6EBDD") + _photo(88, 8, 184, 112) + person("suhaimi", 58, 197, 1.05, mood="talk")
            + person(NI, 304, 197, 1.05, arm="point", flip=True)
            + at("爸爸", 117, 74, 21, 42) + at("妈妈", 160, 76, 21, 42) + at("妹妹 女儿", 202, 80, 19, 38) + at("儿子", 243, 74, 21, 42)
            + at("家人 口 四 家 和", 180, 64, 96, 58))


def h1_05_2():
    """你现在是学生吗？ / 我在大学学习汉语。"""
    return (outside() + tree(26, 152, 1) + building(96, 150, 168, 128, "大学") + tree(336, 152, 1)
            + person("suhaimi", 96, 197, 1.02, mood="talk") + person(NI, 226, 197, 1.02, arm="hold", hold=book(0, -3, 34, 26, "汉语"))
            + ask(56, 74, 82, 100) + at("学生", 226, 146, 34, 52))


def h1_05_3():
    """你喜欢现在的学校吗？ / 我很喜欢，同学都很好。"""
    return (room("#F1E7D6") + board(74, 12, 130, 60, "你好", 30) + window(306, 20, 42, 52)
            + person("teacher", 50, 197, 1.08, arm="point", mood="happy") + person(NI, 208, 197, 1.08, arm="cheer")
            + person("wangdan", 284, 197, 1.08, arm="wave", mood="happy", flip=True) + say(256, 46, 48, 40, 224, 92, heart(256, 46, 1.1))
            + at("老师", 50, 142, 34, 56) + at("同学 都 大家", 250, 146, 68, 54) + at("男朋友"))


def h1_05_4():
    """你星期天和家人做什么？ / 吃饭、看电视。"""
    sofa = rect(120, 116, 210, 56, PURPLE, 12) + rect(108, 134, 24, 50, PURPLE, 9) + rect(318, 134, 24, 50, PURPLE, 9)
    return (room("#F6EBDD") + window(196, 12, 60, 58) + wd("电视", 50, 133, 76) + rect(14, 132, 72, 40, WOOD_D, 2) + line("M50 132V172", 1.4)
            + sofa + person("dad", 164, 200, .98, legs="sit", mood="happy") + person(NI, 226, 200, .98, legs="sit")
            + person("mom", 286, 200, .98, legs="sit", mood="happy") + table(152, 300, 184, legs=False) + wd("米饭", 194, 185, 26) + wd("饺子", 256, 185, 38)
            + at("电视", 50, 90, 46) + at("饭", 222, 172, 62, 20) + at("好玩儿"))


def h1_05_p1():
    return (room("#E9F0EE", "#D7DDD6") + rect(228, 18, 90, 34, SEAL, 4) + sign("医院", 273, 44, 24) + window(26, 24, 48, 56)
            + person("suhaimi", 116, 197, 1.18, arm="point", mood="happy") + person("doctor", 236, 197, 1.18, arm="wave", mood="happy", flip=True)
            + at("哥哥 医生 先生 工作 上班", 236, 140, 38, 60) + at("下班"))


def h1_05_p2():
    return (room("#F6EBDD") + window(20, 20, 56, 60) + person("wangdan", 98, 197, 1.18, arm="point", mood="happy")
            + person("woman", 206, 197, 1.18, mood="happy") + person("girl", 282, 197, 1.3, arm="wave", mood="happy")
            + at("姐姐", 206, 142, 34, 58) + at("孩子 小朋友", 282, 158, 34, 44))


def h1_05_p3():
    ghost = ('<g opacity=".55"><path d="M250 118a17 17 0 1 0 .1 0M232 196V170Q232 152 250 152Q268 152 268 170V196" fill="none" '
             f'stroke="{INK}" stroke-width="2.4" stroke-dasharray="5 6"/></g>')
    return (room("#F6EBDD") + window(20, 20, 56, 60) + person("aina", 130, 197, 1.25, arm="down", mood="worry") + ghost + cross(286, 116, 10)
            + at("弟弟", 250, 156, 30, 44))


from . import panels_h1b  # noqa: E402,F401
