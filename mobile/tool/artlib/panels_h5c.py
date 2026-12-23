"""HSK 5, chapters 11 to 15 (see panels_h5a.py)"""

from .sets5 import *  # noqa: F401,F403
from .panels_h5a import _night, site  # noqa: F401
from .panels_h5b import cert  # noqa: F401


def lens(cx, cy, s=1.0):
    return tr(line("M8 8L20 20", 6, INK) + circ(0, 0, 12, "#E3F1F8", 3), cx, cy, s)


# ---------------------------------------------------------------- 11 Presentasi akhir tahun
def _yearend():
    w = window(16, 14, 60, 56)
    return room("#E8EEF2", "#CFC9C0") + w + flakes(24, 22, 70, 64, 14)


def h5_11_1():
    """你觉得自己最有成就感的成果是什么？ / 我负责的改进项目，让团队的效率提升了将近百分之三十。"""
    return _yearend() + boss(82, 208, mood="talk", arm="point", bust=True) + table(8, 176, 154) + person(NI, 238, 197, 1.12, arm="wave") + say(238, 44, 188, 64, 242, 96, "".join(folk(164 + i * 18, 62, .95, c) for i, c in enumerate((SEAL, INDIGO, JADE))) + columns(220, 66, 46, 38, (.5, .7, 1)) + arrow("M276 62V26M266 37L276 25L286 37", 4.6) + sign("30%", 308, 52, 19, SEAL)) \
        + at("团队", 182, 50, 34, 24) + at("提升 升", 276, 44, 16, 26) + at("成果 成就", 243, 46, 34, 28) + at("将近", 308, 45, 24, 16)


def h5_11_2():
    """你在跟别的部门合作方面还有哪些不足？ / 我有时太追求完美，导致做事和沟通都比较慢。"""
    return _yearend() + boss(82, 208, mood="talk", bust=True, arm="point") + table(8, 176, 154) + person(NI, 238, 197, 1.12, arm="point", flip=True) + say(238, 44, 164, 66, 242, 96, paper(188, 44, 36, 48, "", 4) + star(196, 34, .7) + lens(204, 52, .8) + arrow("M230 44H250M241 35L251 44L241 53", 4.2) + clock(284, 44, 20, 9, 50)) + at("完美 追求", 194, 44, 32, 30) + at("不足 导致", 284, 44, 25)


def h5_11_3():
    """明年你更希望在专业上发展，还是尝试带一个小团队？ / 我希望先尝试带两三个新人。"""
    team = unseen(lambda: person(NI, 186, 72, .52, arm="point")) + "".join(folk(x, 64, 1.1, c) for x, c in ((224, SEAL), (250, SUN), (276, JADE)))
    return _yearend() + boss(82, 208, mood="smile", bust=True, arm="point") + table(8, 176, 154) + person(NI, 238, 197, 1.12, arm="wave") + say(232, 44, 142, 66, 242, 96, team) + at("新人", 250, 52, 40, 22) + at("角色 承担", 186, 48, 24, 32) + at("挑战 尝试 难得")


def h5_11_4():
    """在培训或者资源方面，你还需要什么支持？ / 希望多一些参加培训和行业交流的机会，也希望您定期给我提意见。"""
    cls = rect(170, 18, 50, 32, "#2F4A3C", 1, 1.6) + line("M178 28H204M178 36H196", 2, WHITE) + "".join(folk(178 + i * 17, 72, .8, c) for i, c in enumerate((SEAL, INDIGO, JADE)))
    cal = "".join(rect(240 + (i % 4) * 18, 20 + (i // 4) * 18, 14, 14, SUN if i % 4 == 1 else GREY_L, 2, 1.1) for i in range(12))
    return _yearend() + boss(82, 208, mood="happy", bust=True, arm="wave") + table(8, 176, 154) + tr(rect(-9, -5, 18, 15, SEAL, 2, 1.6) + line("M0 -5V-26", 3, JADE) + ell(-8, -20, 8, 4, JADE, 1.4) + ell(8, -28, 8, 4, JADE, 1.4), 146, 144) + person(NI, 238, 197, 1.12, arm="wave") + say(240, 46, 160, 72, 242, 100, cls + cal) \
        + at("培训", 195, 46, 34, 32) + at("定期", 274, 46, 40, 30) + at("培养", 146, 130, 20, 26) + at("资源 行业")


def _slide(x, y, w, h, body):
    return rect(x, y, w, h, INK, 3, 1.8) + rect(x + 5, y + 5, w - 10, h - 10, WHITE, 1, 1) + body


def h5_11_5():
    """你觉得我讲得怎么样？请直接说。 / 整体结构很清楚，最开始那个例子特别吸引人。"""
    b = rect(172, 20, 44, 14, SEAL, 2, 1.4) + line("M194 34V44M150 56V44H238V56M194 44V56", 2) + "".join(rect(x, 56, 32, 14, c, 2, 1.4) for x, c in ((134, SUN), (178, SKYW), (222, "#CFE8D6")))
    return room("#EFE9F0", "#CBC1CC") + _slide(122, 8, 144, 76, b) + person("liuxiaolu", 92, 197, 1.12, arm="point", mood="talk") + person(NI, 254, 197, 1.05, arm="cheer") + star(302, 60, 1.2) + at("结构", 194, 46, 62, 34)


def h5_11_6():
    """那有没有不太好的地方？ / 有几张表大家还没看清楚，你就翻过去了。"""
    t = lambda x, a=0: tr(rect(-26, -30, 52, 60, WHITE, 2, 1.8) + "".join(line(f"M-20 {-18 + i * 12}H20", 1.4, GREY) for i in range(4)) + line("M-6 -24V24M8 -24V24", 1.4, GREY), x, 46, 1, rot=a)
    return room("#EFE9F0", "#CBC1CC") + tr(t(146, -10) + t(190, 4) + t(234, 14), 0, 10) + arrow("M126 20Q190 -2 256 20M242 9L257 21L240 27", 3.6) + person("liuxiaolu", 88, 197, 1.12, mood="worry") + person(NI, 246, 197, 1.12, arm="point", flip=True) + sign("？", 306, 86, 36, SEAL) + at("翻", 190, 46, 80, 42)


def h5_11_7():
    """你觉得我回答问题的时候表现怎么样？ / 王经理的那个问题还没说完整，可以会后补充一下。"""
    half = circ(182, 44, 22, WHITE, 2) + path("M182 44V22A22 22 0 1 1 160 44Z", SUN, 1.8) + arrow("M210 44H228M219 35L229 44L219 53", 4) + circ(258, 44, 22, SUN, 2)
    return room("#EFE9F0", "#CBC1CC") + window(16, 14, 60, 56) + person("liuxiaolu", 88, 197, 1.12, mood="talk", arm="point") + person(NI, 244, 197, 1.12, arm="point") + say(220, 44, 136, 64, 246, 94, half) + wc("邮件", 318, 40, 44) + at("补充", 182, 44, 28) + at("完整", 258, 44, 28)


def h5_11_8():
    """下个月我还要在全公司面前讲一次，你有什么建议？ / 控制好时间，每张表只强调一个重点。"""
    p = panel(112, 8, 160, 82, clock(142, 48, 24, 10, 20) + rect(180, 18, 78, 62, WHITE, 2, 1.8) + "".join(line(f"M188 {30 + i * 14}H250", 2, GREY_L) for i in range(4)) + rect(186, 37, 66, 14, SUN, 2, 1.4) + line("M192 44H246", 3))
    return room("#EFE9F0", "#CBC1CC") + window(16, 14, 60, 56) + p + person("liuxiaolu", 88, 197, 1.12, mood="happy", arm="wave") + person(NI, 246, 197, 1.05, arm="point", flip=True) + at("控制", 142, 48, 29) + at("强调", 219, 44, 40, 14)


def h5_11_p1():
    """他笑得肚子疼。"""
    return room("#F9E6DA", "#E0C3A2") + rect(216, 26, 110, 74, INK, 5) + rect(223, 33, 96, 56, SKYW, 2, 1) + wd("猫", 270, 88, 46) + tr(path("M-12 0L0 -14L12 0Z", SEAL, 1.6), 270, 46) + rect(204, 128, 134, 24, WOOD_D, 2) + person("suhaimi", 122, 197, 1.3, arm="hold", mood="laugh") + line("M78 74l-10 -8M74 92h-14M166 74l10 -8", 3, SEAL)


def h5_11_p2():
    """她饿得吃了三碗饭。"""
    return room("#FBEEDC", "#E0CBA8") + lantern(44) + lantern(320) + person("aina", 176, 212, 1.3, arm="eat", mood="happy", bust=True) + table(50, 316, 156) + "".join(wd("碗", 246, 156 - i * 15, 50) for i in range(2)) + wd("米饭", 112, 156, 46)


def h5_11_p3():
    """他高兴得跳了起来。"""
    return outside(SUNNY, GRASS) + tree(40, 152, 1.0) + tree(324, 152, 1.1) + person("wangdan", 180, 176, 1.25, arm="cheer", mood="laugh") + ell(180, 194, 34, 5, "#A9BF9A", .1) + line("M150 188v-8M210 188v-8M180 192v-6", 2.8, GREY) + cert(262, 74, 58)


# ---------------------------------------------------------------- 12 Mengajukan kerja dari rumah
def h5_12_1():
    """公司在讨论要不要实行每周两天在家办公，你个人更支持哪一种？ / 我更支持两种结合。"""
    mix = wc("家", 186, 44, 42) + sign("2", 216, 40, 17, SEAL) + sign("+", 234, 52, 24, INK) + building(254, 66, 38, 46, "公司", "#E3ECF5", INDIGO, door=False) + sign("3", 304, 40, 17, SEAL)
    return office() + boss(82, 208, mood="talk", arm="point", bust=True) + table(8, 172, 154) + person(NI, 238, 197, 1.12, arm="wave") + say(242, 44, 156, 64, 242, 96, mix) + at("保留 实行", 242, 44, 72, 30) + at("个人", 238, 132, 44, 64)


def h5_12_2():
    """在家办公看不出大家投入了多少，你怎么看？ / 应该看工作结果，而不是坐在办公室的时间。"""
    return office() + boss(82, 208, mood="worry", bust=True, arm="point") + table(8, 172, 154) + person(NI, 238, 197, 1.12, arm="point", flip=True) + say(238, 44, 152, 66, 242, 96, clock(188, 44, 22, 5) + cross(188, 46, 14) + line("M218 20V68", 1.2) + columns(236, 64, 46, 38, (.4, .7, 1)) + TICK(296, 44, 1.0)) + at("投入", 188, 44, 27) + at("信任")


def h5_12_3():
    """对刚来的新人呢？ / 可以规定每周两天大家都来公司，一起讨论，老同事带新人。"""
    pic = panel(114, 8, 178, 84, person("liuxiaolu", 162, 110, .84, arm="point", mood="happy", bust=True) + unseen(lambda: person("teenb", 240, 116, 1.0, mood="smile", bust=True)) + rect(122, 74, 162, 12, WOOD, 1, 1.4) + laptop(204, 76, 36))
    return room("#E8EEF2", "#CFC9C0") + window(16, 14, 60, 56) + pic + boss(78, 197, 1.05, mood="talk", arm="point") + person(NI, 238, 197, 1.0, arm="wave") + at("制度")


def h5_12_4():
    """如果真的实行了，你会怎么安排在家的那几天？ / 在家集中处理需要专心的工作，开会尽量放到去办公室的日子。"""
    p = panel(100, 8, 196, 82, wc("家", 122, 30, 26) + unseen(lambda: person(NI, 148, 92, .58, bust=True)) + rect(118, 72, 66, 8, WOOD, 1, 1.4) + laptop(170, 73, 24) + line("M198 14V84", 1.4) + sign("公司", 222, 30, 14, INDIGO) + meeting(248, 58, .8))
    return room("#E8EEF2", "#CFC9C0") + window(16, 14, 60, 56) + p + boss(78, 197, 1.05, mood="happy", arm="point") + person(NI, 236, 197, 1.0, arm="wave") + at("尽量", 248, 48, 44, 38)


def h5_12_5():
    """你说有事想跟我商量，是什么事？ / 我家距离公司很远，路上一共要将近四个小时。"""
    r = wc("家", 170, 50, 34) + line("M190 56Q214 30 236 52T278 48", 3.4, SEAL) + building(286, 66, 32, 42, "公司", "#E3ECF5", INDIGO, door=False) + sign("4小时", 232, 32, 15, SEAL)
    return office() + boss(82, 208, mood="talk", bust=True, arm="point") + table(8, 172, 154) + person(NI, 238, 197, 1.12, arm="wave") + say(238, 44, 176, 66, 242, 96, r) + at("调研")


def h5_12_6():
    """在家办公，你怎么保证效率和及时沟通？ / 我每天九点准时开始工作，下班前再发一份这一天的工作记录。"""
    return office() + boss(82, 208, mood="talk", bust=True, arm="point") + table(8, 172, 154) + person(NI, 238, 197, 1.12, arm="wave") + say(238, 44, 176, 66, 242, 96, clock(174, 44, 21, 9) + big_phone(218, 44, 30, rect(208, 32, 20, 9, "#CFE8D6", 2, 1) + rect(208, 46, 20, 9, SKYW, 2, 1)) + arrow("M242 44H258M250 36L259 44L250 52", 3.8) + paper(288, 44, 40, 50, "记录", 3)) + at("记录", 288, 44, 26, 30)


def h5_12_7():
    """那团队开会和讨论怎么办？ / 我可以把在家的时间安排在周二和周四，团队会议都放在其他三天。"""
    ds = "".join(day(x, 34, t, 36, 36, on=t in "二四") + (wc("家", x, 72, 24) if t in "二四" else folk(x - 7, 82, .8, INDIGO) + folk(x + 7, 82, .8, SEAL)) for x, t in zip((108, 152, 196, 240, 284), "一二三四五"))
    return room("#E8EEF2", "#CFC9C0") + window(12, 14, 56, 56) + panel(84, 6, 224, 86, ds) + boss(78, 197, 1.05, mood="talk", arm="point") + person(NI, 210, 197, 1.0, arm="wave") + person("liuxiaolu", 300, 197, 1.0, mood="smile") + at("彼此")


def h5_12_8():
    """可以先试一个月，看看效果。 / 一个月以后，您可以依据我的工作结果，决定要不要继续。"""
    return office() + day(122, 40, "一个月", 58, 48, on=True) + arrow("M158 40H182M172 30L183 40L172 50", 4.6) + columns(200, 66, 58, 46, (.4, .6, .8, 1)) + boss(80, 197, 1.12, arm="point", mood="happy") + person(NI, 236, 197, 1.12, arm="point", flip=True) + at("依据", 228, 46, 42, 34) + at("领导", 80, 132, 44, 64)


def h5_12_p1():
    """依据规定，这儿不能停车。"""
    p = line("M250 150V70", 5, GREY) + circ(250, 54, 24, INDIGO, 2) + sign("P", 250, 64, 28, WHITE) + forbid(250, 54, 25)
    return outside(SUNNY, "#C9C6C0") + building(20, 150, 74, 84, "", "#F3E3C9", SEAL) + p + cab(296, 194, 116, INDIGO) + person("wangdan", 170, 197, 1.2, arm="point", mood="talk")


def h5_12_p2():
    """依据检查结果，他得休息。"""
    return clinic(False) + paper(196, 52, 70, 80, "", 5) + thermo(220, 56, .8) + lady_doctor(108, arm="point", mood="talk") + person("suhaimi", 284, 200, 1.12, legs="sit", mood="worry") + rect(252, 184, 64, 8, INDIGO, 3)


def h5_12_p3():
    """依据身高，她不用买票。"""
    m = rect(222, 60, 18, 92, "#FBEFCB", 1, 1.8) + "".join(line(f"M222 {70 + i * 12}h{10 if i % 2 else 6}", 1.6) for i in range(7)) + line("M196 96H240", 3.4, SEAL)
    return room("#EADFEA", "#C9BBC6") + rect(22, 12, 104, 34, PURPLE, 3) + sign("动物园", 74, 37.5, 24) + m + person("clerk", 296, 197, 1.12, arm="point", flip=True, mood="happy") + person("girl", 196, 197, 1.55, mood="laugh") + person("mom", 116, 197, 1.12, arm="point", mood="happy") + wc("票", 278, 44, 44) + cross(278, 46, 13)


# ---------------------------------------------------------------- 13 Dua tim
def horn(cx, cy, s=1.0):
    """a megaphone"""
    return tr(path("M-14 -6L12 -18V18L-14 6Z", SEAL, 2) + rect(-24, -6, 10, 12, WHITE, 2, 1.8) + line("M-12 7L-8 20", 5) + line("M20 -10l8 -5M22 0h9M20 10l8 5", 2.6, SEAL), cx, cy, s)


def h5_13_1():
    """我们市场部打算下周五推出大型优惠活动。 / 测试至少要五天，如果所有功能同时推出，质量确实没法保证。"""
    ad = rect(108, 10, 82, 74, SUN, 3, 2) + sign("优惠", 149, 38, 27, SEAL) + off(149, 62, s=.86)
    return office() + ad + person("liuxiaolu", 82, 197, 1.12, arm="point", mood="talk") + person(NI, 248, 197, 1.12, arm="wave") + say(246, 40, 80, 56, 250, 92, day(228, 40, "五天", 36, 38) + warn(264, 42, .7)) + at("优惠 大型", 149, 47, 48, 42) + at("研发", 248, 134, 44, 62)


def h5_13_2():
    """推迟的话损失太大，能不能想想别的办法？ / 我们可以分两次推出。"""
    two = rect(170, 24, 44, 40, "#E3F0E4", 5, 1.8) + sign("一", 192, 52, 24, INK) + arrow("M220 44H238M229 35L239 44L229 53", 4.2) + rect(246, 24, 44, 40, "#FBE9D6", 5, 1.8) + sign("二", 268, 52, 24, INK)
    return office() + person("liuxiaolu", 82, 197, 1.12, mood="worry", arm="point") + say(108, 40, 64, 50, 92, 90, wc("钱", 98, 42, 30) + arrow("M126 28V52M118 44L126 53L134 44", 3.6)) + person(NI, 236, 197, 1.12, arm="wave") + say(230, 44, 146, 62, 240, 96, two) + at("损失", 108, 40, 34, 26) + at("方")


def h5_13_3():
    """我们市场部今天要确认哪些细节，以后就不用再改了？ / 麻烦你们今天把活动规则和打折的办法彻底定下来。"""
    lock = tr(line("M-7 0V-7A7 7 0 0 1 7 -7V0", 3.4, GREY) + rect(-11, 0, 22, 17, SUN, 3, 1.8) + dot(0, 8, 2.4), 218, 74)
    return office() + paper(184, 50, 76, 84, "规则", 4) + lock + clock(258, 40, 21, 5) + person("liuxiaolu", 92, 197, 1.12, arm="point", mood="happy") + person(NI, 264, 197, 1.12, arm="point", flip=True) + at("规则 细节", 184, 52, 50, 48) + at("逻辑 临时")


def h5_13_4():
    """以后每天我们开一个短会，你看行吗？ / 每天保持沟通能把风险降到最低。"""
    return office() + person("liuxiaolu", 82, 197, 1.12, mood="happy", arm="wave") + person(NI, 238, 197, 1.12, arm="wave") + say(108, 42, 104, 58, 92, 92, clock(82, 42, 19, 9, 10) + meeting(130, 48, .74)) + say(240, 42, 84, 58, 242, 92, warn(222, 42, .75) + arrow("M256 26V56M246 46L256 57L266 46", 4.4)) + at("时刻", 82, 42, 24)


def painter(cx, base, s=1.0):
    """the designer at a drawing screen"""
    return folk(cx, base, s, ORANGE)


def h5_13_5():
    """想请你们的设计师小张帮忙做宣传图片，可以吗？ / 小张这周正在做我们的项目，时间很满。"""
    pic = panel(104, 8, 118, 82, rect(114, 18, 58, 44, WHITE, 2, 1.8) + path("M116 60L134 38L148 52L160 34L170 60Z", "#A9C49A", 1.2) + circ(126, 30, 5, SUN, 1.1) + unseen(lambda: person("teenb", 194, 104, .84, arm="point", flip=True, bust=True)) + rect(108, 76, 110, 10, WOOD, 1, 1.4))
    return office() + pic + person("liuxiaolu", 72, 197, 1.05, arm="point", mood="talk") + person(NI, 246, 197, 1.12, arm="wave") + at("设计 宣传", 143, 40, 38, 32)


def h5_13_6():
    """我们的东西不复杂，大概需要他两天。 / 我们的项目周三完成，最早周四和周五他可以去你们那边帮忙。"""
    ds = "".join(day(x, 36, t, 38, 38, on=t in "四五") + (TICK(x, 74, .7) if t == "三" else "") for x, t in zip((120, 164, 208, 252, 296), "一二三四五"))
    return room("#E8EEF2", "#CFC9C0") + window(14, 14, 62, 56) + panel(94, 8, 228, 82, ds) + person("liuxiaolu", 82, 197, 1.05, mood="talk", arm="point") + person(NI, 238, 197, 1.05, arm="point") + at("项目", 208, 48, 30, 38) + at("抽", 274, 36, 48, 28)


def h5_13_7():
    """为了不让小张太累，我们怎么安排比较好？ / 你们先提供所有的文字和图片，这样可以节省不少时间。"""
    q = paper(172, 40, 30, 42, "", 4) + rect(192, 26, 34, 28, SKYW, 2, 1.6) + path("M193 53L204 38L212 47L225 53Z", "#A9C49A", 1) + arrow("M234 42H250M242 34L251 42L242 50", 3.8) + folk(272, 58, 1.35, ORANGE) + clock(304, 42, 15, 3)
    return office() + person("liuxiaolu", 82, 197, 1.12, mood="talk", arm="point") + person(NI, 236, 197, 1.12, arm="point", flip=True) + say(238, 42, 180, 62, 240, 94, q) + at("节省", 304, 42, 19)


def h5_13_8():
    """以后两个组同时需要他的时候，我们怎么决定先做谁的？ / 我们每周一碰一下，双方有矛盾就请经理决定。"""
    v = folk(166, 40, 1.1, PURPLE) + folk(166, 70, 1.1, "#6F8F78") + bolt(188, 46, .9) + arrow("M204 46H224M215 37L225 46L215 55", 4) + unseen(lambda: person("zhengximo", 252, 92, .8, bust=True))
    return office() + day(108, 34, "一", 44, 42, on=True) + person("liuxiaolu", 82, 197, 1.05, mood="happy", arm="wave") + person(NI, 226, 197, 1.05, arm="wave") + say(214, 46, 130, 74, 230, 100, v) + at("矛盾", 178, 46, 28, 32) + at("碰", own=True) + at("系")


def h5_13_p1():
    """路很近，用不着坐车。"""
    bus = tr(rect(-46, -48, 92, 42, JADE, 6, 2) + rect(-38, -41, 76, 16, SKYW, 2, 1.4) + line("M-12 -41V-25M14 -41V-25", 1.6) + circ(-26, -5, 8, INK, 1) + circ(26, -5, 8, INK, 1), 60, 152, 1.0)
    q = "".join(folk(118 + i * 19, 152, 1.2, c) for i, c in enumerate((SEAL, INDIGO, OCHRE, PURPLE)))
    return outside(SUNNY, "#D9D1C7") + bus + q + building(286, 150, 66, 80, "超市", "#F6EFE6", JADE) + person("wangdan", 226, 197, 1.2, legs="walk", arm="point", mood="happy") + at("队伍", 146, 138, 44, 20)


def h5_13_p2():
    """修好了，用不着买新的。"""
    return room("#EDE6DC", "#D2C4B0") + window(18, 14, 60, 58) + table(196, 340, 154) + rect(216, 104, 74, 50, SEAL, 5, 2.2) + circ(240, 130, 14, "#FBEFCB", 2) + rect(262, 114, 20, 8, WHITE, 1, 1.4) + rect(262, 128, 20, 5, WHITE, 1, 1.2) + line("M272 104V84L288 74", 2.6) + notes(312, 84, 1.0) + person("elder", 126, 197, 1.2, arm="point", mood="happy") + wrench(172, 92, .9) + TICK(236, 74, 1.6) + at("业余")


def h5_13_p3():
    """用不着着急，还有时间。"""
    return outside(SUNNY, "#D9D1C7") + rect(14, 12, 78, 32, INDIGO, 3) + sign("车站", 53, 36.5, 23) + clock(180, 44, 28, 8) + fast_train(360, 150, .62) + person("suhaimi", 98, 197, 1.2, arm="cheer", mood="worry") + person("aina", 206, 197, 1.2, arm="wave", mood="smile", flip=True) + suitcase(150, 197, 1.5)


# ---------------------------------------------------------------- 14 Menabung di bank
def _bank5(**kw):
    return room("#E8EEF2", "#D2CFC8") + rect(16, 10, 72, 34, INDIGO, 3) + sign("银行", 52, 36, 24) + desk("woman", 74, (4, 150), **kw)


def jar(cx, base, s=1.0, n=6):
    """savings in a jar"""
    c = "".join(circ(-9 + (i % 3) * 9, -7 - (i // 3) * 8, 5.4, SUN, 1.2) for i in range(n))
    return tr(rect(-17, -40, 34, 40, "#E8F2F8", 6, 2) + c + rect(-14, -47, 28, 8, GREY, 2, 1.6), cx, base, s)


def h5_14_1():
    """请问您能承受多大程度的风险？ / 我是第一次存钱，更喜欢风险较小的办法。"""
    g = panel(106, 8, 128, 74, "".join(rect(118 + i * 36, 60 - i * 16, 28, 14 + i * 16, c, 1, 1.6) for i, c in enumerate((JADE, SUN, SEAL))) + pick(113, 40, 38, 40))
    return _bank5(mood="talk", arm="point") + g + person(NI, 232, 197, 1.12, arm="point", flip=True) + jar(296, 197, 1.2) + at("承受", 170, 46, 58, 34) + at("较", 132, 60, 24, 24) + at("资金", 296, 172, 26, 34)


def h5_14_2():
    """先留出六个月的生活费，以防万一，其余的资金再安排。 / 生活费我已经留好了，剩下的钱打算长期存。"""
    p = panel(104, 8, 164, 78, jar(132, 72, .95, 3) + sign("6个月", 170, 34, 15, INK) + line("M196 14V80", 1.2) + jar(222, 72, .95, 9) + sign("5年", 252, 34, 15, SEAL))
    return _bank5(mood="talk", arm="point") + p + person(NI, 232, 197, 1.05, arm="wave") + at("短期", 146, 48, 40, 34) + at("长期 其余", 234, 48, 36, 34) + at("万一 以 防")


def h5_14_3():
    """大部分钱存三年，小部分放在随时能取的账户里。 / 希望至少有一半能随时取出来。"""
    r = circ(136, 48, 32, INDIGO, 2) + path("M136 48V16A32 32 0 0 1 163.7 64Z", SUN, 2) + sign("3年", 124, 60, 14, WHITE)
    return _bank5(mood="happy", arm="point") + panel(94, 8, 176, 82, r + arrow("M174 36H194M184 27L195 36L184 45", 4) + wc("钱", 226, 34, 36) + clock(252, 66, 14, 10)) + person(NI, 236, 197, 1.0, arm="wave") + at("组合 采用", 136, 48, 36) + at("随时 账户", 226, 40, 40, 34)


def h5_14_4():
    """不要相信“赚得特别多”的说法，买任何产品之前一定要仔细看说明书。 / 我回去仔细研究一下再决定。"""
    return _bank5(mood="talk", arm="point") + rect(112, 14, 62, 62, SUN, 3, 2) + wc("钱", 143, 34, 30) + arrow("M126 68L160 50M148 49L161 49L157 62", 3.6) + cross(143, 44, 20) + paper(236, 60, 62, 78, "说明书", 4) + lens(258, 84, 1.0) + person(NI, 296, 197, 1.12, arm="point", flip=True) + at("利润 利益", 143, 45, 38) + at("保存 投")


def h5_14_5():
    """您想买车，是打算一次把钱付完，还是向银行借一部分？ / 我在考虑向银行借一部分。"""
    return _bank5(mood="talk", arm="point") + rect(116, 14, 92, 56, WHITE, 3, 2) + cab(162, 62, 72, SEAL) + person(NI, 238, 197, 1.12, arm="wave") + say(270, 42, 104, 58, 246, 92, jar(244, 62, .8, 3) + sign("+", 266, 52, 22, INK) + building(280, 62, 32, 38, "银行", "#E3ECF5", INDIGO, door=False)) + at("存款", 244, 46, 20, 24)


def h5_14_6():
    """最长可以分三年还。您每个月的收入稳定吗？ / 每个月还三千块左右，压力不太大。"""
    return _bank5(mood="talk", arm="point") + day(130, 38, "三年", 50, 46, on=True) + person(NI, 236, 197, 1.12, arm="wave") + say(244, 42, 140, 60, 240, 92, columns(186, 64, 60, 32, (.8, .8, .8, .8), (JADE,)) + tag("三千", 284, 42, 17)) + at("稳定", 216, 46, 38, 26)


def h5_14_7():
    """先付一半，剩下的向银行借。 / 这样手里还能留一些存款，万一发生意外也不怕。"""
    return _bank5(mood="talk", arm="point") + tag("一半", 128, 34, 24) + person(NI, 230, 197, 1.12, arm="wave") + jar(290, 197, 1.3) + say(252, 42, 120, 60, 236, 92, cab(222, 60, 40, SEAL) + bolt(248, 36, .9) + cab(276, 60, 40, INDIGO)) + at("意外", 249, 44, 50, 28)


def h5_14_8():
    """买车以后还有保险、停车和加油的费用。 / 我回去把这些费用都计算一下。"""
    sh = tr(path("M0 -20Q12 -14 18 -14V2Q16 16 0 22Q-16 16 -18 2V-14Q-12 -14 0 -20Z", JADE, 2) + line("M-7 1L-1 7L9 -6", 3.2, WHITE), 126, 42)
    pk = rect(154, 24, 34, 36, INDIGO, 4, 2) + sign("P", 171, 51, 25, WHITE)
    fuel = rect(202, 24, 24, 36, SEAL, 2, 2) + rect(206, 29, 16, 11, WHITE, 1, 1.2) + line("M226 34H232V54", 3)
    calc = rect(-22, -30, 44, 60, INK, 5, 1.8) + rect(-16, -24, 32, 13, "#CFE8D6", 2, 1) + "".join(rect(-15 + (i % 3) * 11, -6 + (i // 3) * 11, 8, 8, GREY_L if i < 8 else SEAL, 1, 1) for i in range(9))
    return _bank5(mood="happy", arm="point") + panel(98, 10, 144, 66, sh + pk + fuel) + tr(calc, 294, 72, 1.1) + person(NI, 238, 197, 1.12, arm="point") + at("保险", 126, 42, 25) + at("计算", 294, 72, 30, 38)


def h5_14_p1():
    """她把手机一放就睡着了。"""
    b, over = bed(110, 186, 226, PURPLE)
    return _night(-4, 368) + moon(50, 42, 13) + clock(110, 42, 24, 11) + rect(52, 134, 54, 52, WOOD_D, 2, 2) + wd("手机", 78, 134, 20) + b + lying("liuxiaolu", 110, 186, "sleep") + over + line("M214 74h13l-13 14h13M232 56h16l-16 17h16", 3, WHITE)


def h5_14_p2():
    """他把这句话翻译了一下。"""
    return room("#EDF0EA") + say(108, 46, 96, 52, 132, 92, sign("Halo", 108, 55, 27, INDIGO)) + arrow("M164 46H194M182 35L195 46L182 57", 5) + say(252, 46, 96, 52, 206, 92, sign("你好", 252, 55, 27, SEAL)) + person("suhaimi", 168, 208, 1.2, mood="happy", bust=True) + table(80, 290, 154) + wd("词典", 116, 154, 32) + wd("本子", 236, 154, 28)


def h5_14_p3():
    """奶奶把压岁钱给了孩子。"""
    env = tr(rect(-13, -18, 26, 36, SEAL, 2, 2) + path("M-13 -8Q0 2 13 -8", "none", 1.6) + circ(0, 2, 5, SUN, 1.2), 186, 102, 1.2)
    return room("#F9E6DA", "#E0C3A2") + lantern(40) + lantern(320) + person("gma", 124, 197, 1.25, arm="point", mood="laugh") + env + person("boy", 244, 197, 1.75, arm="point", flip=True, mood="laugh") + at("压岁钱", 186, 102, 26, 30)


# ---------------------------------------------------------------- 15 Memilah sampah
GREENB, REDB, BLUEB, GREYB = "#3F8A5B", "#B23A2A", "#2F5D93", "#7B7570"


def bin_(x, base, c, s=1.0, t="", open_=False):
    return tr(rect(-17, -48, 34, 48, c, 3, 2) + (tr(rect(-20, -8, 40, 8, c, 2, 2), -4, -52, 1, rot=-28) if open_ else rect(-20, -55, 40, 8, c, 2, 2)) + (circ(0, -26, 11, WHITE, 1.4) + sign(t, 0, -21, 13, c) if t else ""), x, base, s)


def _bins(x=214, base=154, s=1.0, d=44):
    return "".join(bin_(x + i * d, base, c, s, t) for i, (c, t) in enumerate(((GREENB, "厨"), (REDB, "害"), (BLUEB, "收"))))


def _yard():
    return outside(SUNNY, "#DDD5C8") + building(8, 150, 62, 88, "", "#F3E3C9", SEAL)


def h5_15_1():
    """社区发起了垃圾分类活动，可是很多居民还不会分。 / 我们可以在垃圾桶旁边指导大家，再做一些简单的说明卡。"""
    return _yard() + _bins(244, 154, .95, 42) + person("aina", 104, 197, 1.12, arm="point", mood="talk") + person(NI, 196, 197, 1.12, arm="point") + rect(236, 32, 106, 38, WHITE, 4, 2) + "".join(circ(254 + i * 35, 51, 11, c, 1.6) for i, c in enumerate((GREENB, REDB, BLUEB))) + at("分类", 286, 126, 66, 38) + at("志愿者", 150, 130, 84, 66) + at("社区 居民", 39, 106, 36, 48) + at("指导 发起")


def h5_15_2():
    """怎么才可以吸引不同年龄的人都参与进来？ / 大家可以用回收的物品交换蔬菜或者日用品，孩子们还可以参加手工课。"""
    p = panel(90, 8, 208, 82, wc("瓶子", 112, 40, 38) + arrow("M130 34H156M147 26L157 34L147 42M156 52H130M139 44L129 52L139 60", 3.6) + wc("菜", 180, 42, 42) + line("M208 14V84", 1.4) + unseen(lambda: person("girl", 236, 92, 1.1, arm="point", mood="laugh", bust=True)) + tr(path("M-12 0L0 -14L12 0L0 14Z", PINK, 1.8) + line("M0 14q5 6 0 12", 1.6), 272, 38))
    return _yard() + p + person("aina", 104, 197, 1.0, arm="point", mood="happy") + person(NI, 236, 197, 1.0, arm="wave") + at("交换", 143, 43, 22, 22) + at("回收 物品", 112, 40, 18, 26) + at("蔬菜", 180, 42, 26) + at("手工", 256, 46, 40, 36) + at("奖励 参与")


def h5_15_3():
    """可是成本和志愿者从哪儿来？ / 附近大学的学生很热心，附近的商家也愿意送环保袋。"""
    bag = tr(path("M-15 -14H15L18 18H-18Z", "#CFE3C2", 2) + path("M-7 -14Q-7 -24 0 -24Q7 -24 7 -14", "none", 2.4) + ell(0, 3, 7, 4.4, JADE, 1.2), 0, 0)
    return _yard() + building(84, 150, 92, 98, "中心", "#E3ECF5", INDIGO) + person("aina", 116, 197, 1.05, mood="talk", arm="point") + person(NI, 214, 197, 1.05, arm="wave") + say(262, 46, 140, 70, 220, 98, folk(212, 66, 1.3, SEAL) + folk(234, 66, 1.3, SUN) + heart(223, 26, .7) + line("M254 20V74", 1.2) + building(262, 68, 30, 38, "店", "#F6EFE6", SEAL, door=False) + tr(bag, 312, 52, .9)) \
        + at("中心", 130, 66, 46, 20) + at("热心", 223, 46, 28, 34) + at("商家", 277, 50, 20, 26) + at("保", 312, 48, 18, 26)


def h5_15_4():
    """我们先写一份项目方案，下周在小区的群里开始报名？ / 我明天就把方案写好发给你看。"""
    return _yard() + paper(172, 58, 62, 78, "方案", 4) + big_phone(238, 58, 44, "".join(folk(226 + i * 12, 60, .7, c) for i, c in enumerate((SEAL, INDIGO, JADE))) + rect(222, 66, 32, 12, "#CFE8D6", 2, 1.1)) + person("aina", 112, 197, 1.12, arm="point", mood="laugh") + person(NI, 292, 197, 1.12, arm="point", flip=True) + at("方案", 172, 58, 42, 46) + at("组织", 238, 58, 30, 44)


def h5_15_5():
    """这些剩饭剩菜应该扔进哪个桶？ / 剩饭剩菜属于厨房垃圾，要扔进绿色的桶。"""
    return _yard() + bin_(238, 166, GREENB, 1.35, "厨", True) + bin_(296, 160, REDB, .95, "害") + bin_(336, 160, BLUEB, .95, "收") + person("woman", 96, 197, 1.12, arm="point", mood="talk") + wd("鱼", 142, 108, 36) + arrow("M166 76Q200 50 226 76M228 62L227 77L213 74", 4.4) + person(NI, 180, 197, 1.0, arm="point") + at("属于", 238, 124, 34, 46)


def battery(cx, cy, s=1.0):
    return tr(rect(-9, -16, 18, 34, SUN, 2, 1.8) + rect(-9, 2, 18, 16, INK, 1, 1) + rect(-4, -21, 8, 6, GREY, 1, 1.4) + sign("+", 0, -1, 13, INK), cx, cy, s)


def h5_15_6():
    """那旧电池和过期的药呢？ / 电池和过期的药都属于有害垃圾，要扔进红色的桶。"""
    return _yard() + bin_(258, 166, REDB, 1.45, "害", True) + person("woman", 100, 197, 1.12, mood="talk", arm="point") + person(NI, 184, 197, 1.05, arm="point") + battery(146, 44, 1.1) + wc("药", 196, 42, 46) + cross(212, 26, 8) + arrow("M226 42Q250 40 252 76M242 66L252 78L262 66", 4.4) + warn(320, 60, 1.1) + at("电池", 146, 42, 22, 28) + at("过期", 198, 40, 28) + at("有害 危害", 320, 60, 28)


def h5_15_7():
    """分得这么细，老年人可能记不住，你们有什么好办法吗？ / 每个桶上都有标志和图片。"""
    b = bin_(238, 168, GREENB, 1.6) + rect(217, 96, 42, 38, WHITE, 3, 1.8) + wc("鱼", 238, 114, 32) + bin_(318, 168, BLUEB, 1.6) + rect(297, 96, 42, 38, WHITE, 3, 1.8) + wc("瓶子", 318, 115, 32)
    return _yard() + b + person("woman", 84, 197, 1.12, mood="talk") + think(110, 42, 72, 60, 90, 84, unseen(lambda: person("gma", 104, 92, .72, mood="worry", bust=True)) + sign("？", 132, 50, 20, SEAL)) + person(NI, 172, 197, 1.12, arm="point") + at("标志", 238, 115, 30, 28)


def h5_15_8():
    """你们每天几点在这里？ / 我们每天早上七点到九点都在这里。"""
    return outside("#F6E1C8", "#DDD5C8") + building(8, 150, 62, 88, "", "#F3E3C9", SEAL) + clock(142, 42, 24, 7) + arrow("M172 42H196M186 32L197 42L186 52", 4.4) + clock(228, 42, 24, 9) + person("woman", 110, 197, 1.12, arm="wave", mood="happy") + person(NI, 206, 197, 1.12, arm="wave") + _bins(262, 154, .8, 36) + sun(320, 36, 11)


def h5_15_p1():
    """随着天气变冷，树叶都黄了。"""
    leaf = "".join(path(f"M{x} {y}q7 -8 14 0q-7 8 -14 0Z", c, 1.4) for x, y, c in ((90, 116, SUN), (150, 168, ORANGE), (240, 180, SUN), (300, 170, ORANGE), (206, 108, SUN), (262, 128, ORANGE)))
    return outside("#DCE6EC", "#E9DDB8") + fall_tree(44, 160, 1.5, SUN) + fall_tree(320, 158, 1.4, ORANGE) + leaf + thermo(180, 52, 1.1) + arrow("M210 30V72M200 60L210 73L220 60", 4.4) + person("liuxiaolu", 176, 197, 1.12, arm="wave", mood="happy")


def h5_15_p2():
    """随着音乐，大家跳起舞来。"""
    return outside("#F2DCC8", "#D8CDBF") + rect(14, 12, 78, 32, SEAL, 3) + sign("广场", 53, 36.5, 24) + "".join(tr(notes(0, 0), x, y, s) for x, y, s in ((140, 44, 1.2), (240, 40, 1.2), (320, 60, .9))) + person("gma", 84, 197, 1.2, arm="cheer", mood="laugh", legs="walk") + person("elder", 182, 197, 1.2, arm="cheer", mood="laugh", legs="walk") + person("mom", 280, 197, 1.2, arm="cheer", mood="laugh", legs="walk") + at("广场", 53, 28, 46, 22)


def h5_15_p3():
    """随着时间过去，他越长越高。"""
    m = rect(300, 20, 22, 132, "#FBEFCB", 1, 1.8) + "".join(line(f"M300 {30 + i * 14}h{12 if i % 2 else 7}", 1.6) for i in range(9))
    return room("#EDE6DC", "#D2C4B0") + m + arrow("M36 60Q130 40 260 26M246 16L262 26L249 38", 4.6) + person("boy", 60, 197, 1.2, mood="happy") + person("teenb", 146, 197, 1.12, mood="happy") + person("wangdan", 240, 197, 1.3, mood="laugh", arm="wave")
