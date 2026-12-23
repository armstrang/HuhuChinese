"""HSK 5, chapters 6 to 10 (see panels_h5a.py)"""

from .sets5 import *  # noqa: F401,F403
from .panels_h5a import _night, old_town  # noqa: F401
from .panels_h4b import _dumpling  # noqa: F401


def lesson(x, base, w):
    """a teacher on a screen"""
    h = w * .64
    y = base - h - 7
    return screen(x, base, w, rect(x - w / 2 + 9, y + 3, w * .42, h * .5, "#2F4A3C", 1, 1.2) + line(f"M{x - w / 2 + 14} {y + 12}h{w * .24:.0f}M{x - w / 2 + 14} {y + 19}h{w * .16:.0f}", 1.6, WHITE) + unseen(lambda: person("teacher", x + w * .2, y + h + 5 * w / 84, .62 * w / 84, bust=True, mood="happy")))


# ---------------------------------------------------------------- 6 Belajar daring
def h5_06_1():
    """你觉得在网上上课能代替线下的课吗？ / 很难完全代替，线上方便复习，线下更有互动。"""
    cls = rect(170, 14, 44, 30, "#2F4A3C", 1, 1.6) + unseen(lambda: person("teacher", 232, 62, .42, arm="point", mood="talk")) + "".join(folk(178 + i * 22, 76, .9, c) for i, c in enumerate((SEAL, INDIGO, JADE)))
    return office() + panel(96, 8, 164, 80, lesson(130, 78, 56) + line("M162 14V82", 1.4) + cls) + person("liuxiaolu", 74, 197, 1.12, arm="point", mood="talk") + person(NI, 222, 197, 1.0, arm="wave") + at("普及", 130, 52, 32, 32) + at("互动", 210, 48, 48, 38) + at("教材")


def h5_06_2():
    """在网上上课最难的是管好自己。 / 我会关闭手机通知，边听边记笔记，每次认真学半个小时。"""
    return office() + person("liuxiaolu", 70, 197, 1.12, arm="point", mood="talk") + say(232, 42, 170, 62, 238, 94, wc("手机", 174, 42, 40) + cross(174, 44, 13) + headphones(212, 42, .8) + wc("笔记", 250, 42, 38) + clock(292, 42, 18, 12, 30)) + person(NI, 234, 208, 1.12, bust=True) + table(150, 338, 154) + laptop(296, 154, 56) + wd("本子", 178, 154, 26)


def h5_06_3():
    """你今年还想通过自学掌握什么新技能？ / 我想学数据分析、演讲和写作，提高表达能力。"""
    talk = unseen(lambda: person(NI, 214, 80, .52, arm="wave")) + rect(200, 62, 28, 20, WOOD_D, 1, 1.6)
    p = panel(112, 8, 172, 82, columns(126, 58, 44, 34, (.4, .7, .6, 1)) + line("M176 14V84M238 14V84", 1.2) + talk + wc("写", 262, 48, 38))
    return office() + p + person("liuxiaolu", 80, 197, 1.12, arm="point", mood="talk") + person(NI, 246, 197, 1.0, arm="wave") + at("分析", 148, 42, 30, 28) + at("演讲 表达", 214, 48, 28, 36) + at("写作", 262, 48, 24, 32) + at("技能 掌握", 200, 48, 88, 42)


def h5_06_4():
    """你打算怎么安排时间来学这些新技能？ / 我每天下班后学一个小时，周末再做一个小的练习项目。"""
    return office() + person("liuxiaolu", 74, 197, 1.12, mood="happy", arm="wave") + person(NI, 238, 197, 1.12, arm="point") + say(216, 42, 184, 62, 242, 94, moon(142, 30, 7) + clock(168, 44, 19, 7) + wc("读书", 206, 44, 40) + line("M230 18V66", 1.2) + day(254, 42, "周末", 38, 38) + columns(282, 60, 22, 26, (.5, 1))) + at("心态")


def _counsel(mood="talk"):
    return operator(282, mood)


def h5_06_5():
    """您之前在网上留言，想咨询我们的数据分析证书课程，对吗？ / 我一点基础都没有，能跟得上吗？"""
    pos = rect(214, 12, 62, 56, "#FBEFCB", 2, 1.8) + sign("第十届", 245, 34, 17, SEAL) + wc("足球", 245, 52, 24)
    return halves(cosy(-4, 206), svc(), 200) + pos + rect(290, 14, 58, 36, "#CFE8D6", 6, 1.8) + line("M298 26H338M298 36H324", 2.4, GREY) + operator(282) + person(NI, 78, 197, 1.12, arm="phone") + held(NI, 78) + say(96, 42, 100, 54, 84, 92, columns(62, 60, 34, 28, (.5, 1, .7)) + sign("？", 122, 52, 28, SEAL)) + at("咨询", 282, 126, 40, 42) + at("留言", 319, 32, 34, 22) + at("届", 245, 38, 34, 32)


def h5_06_6():
    """这门课每周大概要花八个小时，您能保证吗？ / 我工作日晚上能学一个小时，周末再多学几个小时。"""
    ds = "".join(rect(24 + i * 23, 20, 20, 34, "#FBE9D6" if i > 4 else WHITE, 2, 1.6) + rect(24 + i * 23, 20, 20, 8, SEAL if i > 4 else GREY, 2, 1.2) + "".join(rect(28 + i * 23, 47 - k * 6, 12, 4.4, JADE, 1, .8) for k in range(1 if i < 5 else 2 if i == 5 else 1)) for i in range(7))
    return halves(cosy(-4, 206), svc(), 200) + panel(16, 10, 172, 56, ds) + person(NI, 92, 197, 1.12, arm="phone") + held(NI, 92) + operator(282) + tag("8小时", 262, 40, 20) + at("足够", 102, 38, 84, 30)


def cert(cx, cy, w=60, t="证书"):
    return rect(cx - w / 2, cy - w * .36, w, w * .72, WHITE, 2, 2) + rect(cx - w / 2 + 4, cy - w * .36 + 4, w - 8, w * .72 - 8, "none", 1, 1.2).replace(INK, OCHRE) + sign(t, cx, cy + 1, w * .24, INK) + circ(cx + w * .26, cy + w * .2, w * .1, SEAL, 1.2)


def h5_06_7():
    """学完以后考试通过就能拿到证书。学费是三千八，这个月报名可以便宜三百。 / 学到一半跟不上，学费可以退吗？"""
    return halves(cosy(-4, 206), svc(), 200) + cert(242, 38, 58) + sign("3500", 316, 58, 23, INK) + sign("3800", 316, 32, 16, GREY) + line("M294 27H338", 2.8, SEAL) + operator(282) + person(NI, 78, 197, 1.12, arm="phone") + held(NI, 78) + say(104, 42, 122, 56, 84, 92, tag("一半", 72, 42, 17) + arrow("M130 54Q142 32 116 28M126 20L114 28L123 38", 4) + sign("？", 150, 54, 24, SEAL)) + at("高级 一旦")


def h5_06_8():
    """开课七天以内可以全部退。 / 我想先听一节免费的课，看看老师讲得怎么样，再决定要不要报名。"""
    return halves(cosy(-4, 206), svc(), 200) + day(238, 38, "七天", 46, 46) + arrow("M344 52Q350 24 322 22M334 12L321 22L332 33", 4) + wc("钱", 302, 42, 40) + operator(282, "happy") + person(NI, 62, 208, 1.12, arm="wave", bust=True) + table(8, 194, 154) + lesson(144, 154, 84) + tag("免费", 144, 60, 20) + at("退", 312, 38, 40, 28)


def h5_06_p1():
    """一旦下雪，路就很滑。"""
    return outside("#C6D3DE", WHITE) + tree(40, 152, 1.0) + building(262, 150, 86, 90, "学校", "#F3E3C9", SEAL) + flakes(14, 20, 256, 140, 28) + tr(person("suhaimi", 0, 0, 1.2, arm="cheer", mood="worry"), 184, 190, 1, rot=-24) + line("M206 194h30M212 186h20", 3, GREY) + ell(170, 194, 46, 5, "#DCE8F2", 1.2)


def h5_06_p2():
    """一旦开始看手机，他就停不下来。"""
    b, over = bed(120, 186, 214, INDIGO)
    return _night(-4, 368) + panel(18, 12, 132, 56, clock(48, 40, 19, 10) + arrow("M72 40H94M84 30L95 40L84 50", 4.4) + clock(122, 40, 19, 2)) + b + lying("wangdan", 120, 186, "happy") + over + tr(wc("手机", 0, 0, 40), 206, 88, 1, rot=14) + line("M178 80l-10 -4M182 96l-12 3", 2.6, SUN)


def h5_06_p3():
    """一旦打开冰箱，猫就来了。"""
    fr = rect(168, 26, 74, 126, WHITE, 4, 2.2) + rect(176, 36, 58, 108, "#DCEBF5", 2, 1.4) + line("M176 72H234M176 108H234", 2) + rect(242, 26, 14, 126, "#E4E1DB", 2, 2) + wd("鱼", 205, 104, 42) + wd("牛奶", 192, 70, 16) + wd("水果", 218, 70, 26)
    return room("#EEF1EA", "#D5CDBD") + window(20, 14, 60, 58) + fr + person("aina", 118, 197, 1.2, arm="point", mood="laugh") + wd("猫", 286, 196, 72) + heart(286, 104, 1.0)


# ---------------------------------------------------------------- 7 Nego sewa apartemen
def _newflat():
    return room("#F6EFE3", "#D9C4A0") + window(18, 14, 78, 64)


def h5_07_1():
    """房子比一般的大一些，月租三千二。 / 三千二比我们的计划高一些，能不能商量一下？"""
    return _newflat() + rect(122, 30, 52, 122, WOOD_D, 2) + rect(129, 37, 38, 115, "#EAF1EC", 1, 1.4) + person("elder", 92, 197, 1.12, arm="point", mood="talk") + tag("三千二", 246, 32, 24) + person(NI, 232, 197, 1.12, arm="wave") + person(SM, 312, 197, 1.08, mood="smile") + at("租金", 246, 32, 44, 24)


def h5_07_2():
    """你心里能接受多少？ / 如果每月三千，我们可以一次签两年，还会按时交房租。"""
    return _newflat() + person("elder", 82, 197, 1.12, mood="talk") + person(NI, 218, 197, 1.12, arm="point", flip=True) + person(SM, 304, 197, 1.08, arm="wave", mood="happy") + say(214, 42, 156, 60, 222, 92, tag("三千", 172, 42, 20) + sign("×", 206, 49, 20, INK) + day(248, 42, "两年", 44, 42)) + at("长远", 248, 42, 28) + at("爱护")


def appliance(x, base, s=1.0):
    """a fridge, a washing machine"""
    return tr(rect(0, -78, 38, 78, WHITE, 3, 2) + line("M0 -50H38M6 -64V-56M6 -44V-30", 2) + rect(46, -46, 42, 46, WHITE, 3, 2) + circ(67, -20, 13, SKYW, 1.8) + rect(51, -42, 14, 6, GREY_L, 1, 1.1), x, base, s)


def h5_07_3():
    """签两年的话确实稳定！每月少收两百，家电维修还是由我负责。 / 周末我们就签合同吧！"""
    return _newflat() + appliance(258, 154, 1.0) + wrench(302, 42, 1.0) + paper(176, 52, 62, 76, "合同", 4) + tr(wd("笔", 0, 0, 30), 202, 90) + person("elder", 96, 197, 1.12, arm="point", mood="happy") + person(NI, 212, 197, 1.05, arm="point", flip=True) + at("合同 签", 176, 52, 42, 46) + at("家电", 302, 114, 52, 46) + at("维修", 302, 46, 22, 28)


def h5_07_4():
    """你有什么需要我维修或者更换的东西吗？ / 厨房的水管有点漏水，麻烦您找人修一下。"""
    sink = rect(214, 100, 130, 54, WOOD, 2, 2) + rect(208, 92, 142, 10, GREY_L, 2, 2) + line("M272 92V66Q272 56 284 56Q296 56 296 66V74", 5, GREY) + rect(236, 108, 86, 42, "#6A6260", 1, 1.4) + line("M262 102V124H296V150", 7) + line("M262 102V124H296V150", 4, GREY_L) + "".join(tr(path("M0 -8Q-6 2 0 5Q6 2 0 -8Z", WATER, 1.6), x, y, 1.1) for x, y in ((280, 136), (270, 146), (286, 148))) + ell(276, 178, 44, 6, WATER, 1.4)
    return room("#EEF1EA", "#D5CDBD") + line("M20 26H128", 2.4) + "".join(line(f"M{x} 26v8", 1.6) + circ(x, 46, 12, c, 1.8) for x, c in ((36, GREY), (72, GREY_L), (108, GREY))) + sink + person("elder", 84, 197, 1.12, mood="talk", arm="point") + person(NI, 178, 197, 1.12, arm="point") + at("漏", 278, 138, 38, 40) + at("更换")


def _signing():
    return _newflat() + table(92, 250, 154)


def h5_07_5():
    """协议我已经准备好了：每月三千，一次签两年。 / 双方的权利都写清楚了吗？比如两年里您不能突然涨租金。"""
    metro = rect(28, 88, 44, 30, INDIGO, 4, 1.8) + sign("地铁", 50, 109, 17)
    return room("#F6EFE3", "#D9C4A0") + window(14, 14, 74, 60) + metro + person("elder", 120, 208, 1.12, arm="point", mood="happy", bust=True) + person(NI, 226, 208, 1.12, bust=True) + person(SM, 296, 208, 1.12, mood="smile", bust=True) + table(76, 336, 154) + paper(172, 126, 40, 52, "协议", 4) + say(256, 40, 136, 56, 234, 92, tag("三千", 220, 42, 16) + arrow("M256 58V28M246 37L256 27L266 37", 4.4) + cross(298, 42, 12)) + at("协议 权利", 172, 126, 28, 34) + at("涨 涨价", 256, 40, 24) + at("押金", own=True)


def h5_07_6():
    """水电费你们自己交，房屋的问题，由我负责维修。 / 房租每个月几号交？可以在手机上付吗？"""
    p = panel(100, 8, 172, 82, wc("水", 122, 44, 30) + bolt(150, 44, 1.2) + line("M176 14V84", 1.4) + wc("房子", 206, 46, 44) + wrench(246, 42, .9))
    return room("#F6EFE3", "#D9C4A0") + window(14, 14, 66, 60) + p + person("elder", 80, 197, 1.12, arm="point", mood="talk") + person(NI, 222, 197, 1.05, arm="wave") + person(SM, 306, 197, 1.05, mood="smile") + at("公平", 186, 48, 88, 42) + at("房屋", 206, 46, 28)


def h5_07_7():
    """每月五号以前交，手机上付就行。 / 我们搬家和简单装修期间可能有点吵，会提前跟邻居说一声。"""
    return room("#F6EFE3", "#D9C4A0") + day(50, 40, "5号", 52, 48, on=True) + big_phone(108, 60, 42, wc("钱", 108, 60, 28)) + person("elder", 76, 197, 1.05, arm="point", mood="happy") + person(NI, 192, 197, 1.12, arm="wave") + person(SM, 268, 197, 1.08, mood="happy") + say(230, 42, 142, 58, 204, 92, carton(188, 58, .5) + carton(216, 58, .5) + noise_(244, 42) + wc("邻居", 276, 42, 38)) + carton(326, 197, .95) + at("期间", 214, 44, 46, 28)


def noise_(cx, cy):
    return line(f"M{cx} {cy - 8}q6 8 0 16M{cx + 8} {cy - 12}q9 12 0 24", 3, SEAL)


def h5_07_8():
    """没有别的问题就在这儿写名字吧。 / 我们会爱护房子，按时交房租，不给您增加负担。"""
    return _newflat() + paper(176, 52, 64, 78, "协议", 3) + line("M156 78q8 -8 12 0t14 -2", 2.6, INDIGO) + tr(wd("笔", 0, 0, 30), 200, 84) + person("elder", 92, 197, 1.12, arm="point", mood="laugh") + wc("钥匙", 146, 112, 40) + person(NI, 218, 197, 1.12, arm="point", flip=True) + person(SM, 304, 197, 1.12, arm="cheer", mood="laugh") + at("负担")


def h5_07_p1():
    """今天的晚饭由爸爸来做。"""
    return room("#FBEEDC", "#E0CBA8") + window(18, 14, 62, 58, "night") + person("dad", 176, 208, 1.3, arm="point", mood="laugh", bust=True) + apron(176, 144, 1.05) + table(60, 330, 154) + wd("鱼", 238, 154, 54) + wd("米饭", 288, 154, 32) + wd("菜", 104, 154, 40)


def h5_07_p2():
    """行李由他来拿。"""
    return outside(SUNNY, "#D9D1C7") + building(12, 150, 84, 96, "机场", "#E3ECF5", INDIGO) + wd("飞机", 300, 70, 74) + person("suhaimi", 178, 197, 1.25, arm="hold", mood="happy", hold=suitcase(0, 16, 1.5)) + suitcase(130, 197, 1.6) + suitcase(226, 197, 1.6) + person("gma", 292, 197, 1.15, arm="wave", mood="happy")


def h5_07_p3():
    """钱由妈妈来付。"""
    shelf = rect(20, 66, 150, 6, WOOD_D, 1) + "".join(wd(w, x, 66, k) + tag(t, x, 82, 12) for w, x, k, t in (("牛奶", 42, 18, "8"), ("水果", 92, 34, "15"), ("鸡蛋", 144, 26, "12")))
    return room("#F1F4EC", "#D9D3C4") + shelf + desk("clerk", 290, (222, 356), mood="happy") + person("mom", 170, 197, 1.2, arm="point", mood="happy") + note(214, 104, "一百", HUNDRED) + person("girl", 100, 197, 1.6, arm="wave", mood="laugh") + arrow("M186 60V22M175 34L186 21L197 34", 5) + at("售价", 92, 82, 26, 14) + at("物价", 104, 56, 92, 40)


# ---------------------------------------------------------------- 8 Festival membaca
def h5_08_1():
    """下个月的读书节大概有三百人参加，你觉得在哪儿办比较好？ / 最好选地铁站附近的地方，空间要够大，还要有电脑和投影。"""
    hall = rect(196, 16, 108, 52, "#F3E3C9", 2, 1.8) + rect(222, 22, 56, 28, WHITE, 1, 1.6) + path("M234 66L226 50H274L250 66Z", "#FBF3D8", .01) + "".join(folk(206 + i * 22, 68, .62, c) for i, c in enumerate((SEAL, INDIGO, JADE, OCHRE, PURPLE)))
    return office() + person("aina", 80, 197, 1.12, arm="point", mood="talk") + sign("300人", 121, 48, 24, SEAL) + say(256, 44, 188, 72, 224, 98, tr(hall, 28, 0) + rect(172, 26, 42, 30, INDIGO, 4, 1.8) + sign("地铁", 193, 47, 17)) + person(NI, 218, 197, 1.05, arm="wave") + at("空间", 278, 44, 62, 34) + at("便利", 193, 40, 24, 20)


def h5_08_2():
    """怎样让害羞的新人也愿意开口？ / 先让大家三四个人一组，每组准备一些简单的话题卡。"""
    grp = lambda x, c: "".join(folk(x + dx, y, .95, k) for dx, y, k in zip((-20, 0, 20), (40, 34, 40), c)) + rect(x - 14, 52, 28, 20, SUN, 2, 1.6) + sign("？", x + 2, 68, 14, INK)
    return office() + panel(100, 8, 168, 78, grp(142, (SEAL, INDIGO, JADE)) + grp(226, (OCHRE, PURPLE, ORANGE))) + person("aina", 80, 197, 1.12, arm="point", mood="talk") + person(NI, 226, 197, 1.05, arm="point", flip=True) + at("群体", 142, 46, 40, 36)


def h5_08_3():
    """宣传广告和报名表能交给你吗？ / 我这周五以前先写好，发到群里请大家提意见。"""
    ad = rect(116, 10, 62, 78, SUN, 3, 2) + sign("读书节", 147, 34, 18, SEAL) + wc("书", 147, 62, 40)
    msg = rect(278, 30, 34, 16, "#CFE8D6", 3, 1.2) + rect(278, 52, 34, 12, SKYW, 3, 1.2) + "".join(folk(284 + i * 11, 88, .6, c) for i, c in enumerate((SEAL, INDIGO, JADE)))
    return room("#E8EEF2", "#CFC9C0") + window(16, 14, 60, 56) + ad + paper(212, 48, 48, 64, "报名", 4) + big_phone(295, 56, 50, msg) + person("aina", 76, 197, 1.12, mood="happy", arm="point") + person(NI, 238, 197, 1.05, arm="point") + at("群", 295, 60, 32, 44) + at("填", 212, 50, 32, 36)


def h5_08_4():
    """活动结束以后，你觉得怎么收集大家的看法比较好？ / 可以在门口放一个二维码，让大家填一个很短的问卷。"""
    dr = rect(150, 24, 66, 128, WOOD_D, 2) + rect(158, 32, 50, 120, SUNNY, 1, 1.4)
    q = rect(228, 20, 62, 88, WHITE, 3, 2) + qr(259, 50, 42) + arrow("M259 78V94M251 87L259 95L267 87", 3.4)
    return room("#F4EEE2", "#D9CCB8") + dr + q + person("aina", 92, 197, 1.12, mood="talk", arm="point") + person(NI, 200, 197, 1.05, arm="point") + rect(302, 30, 46, 68, WHITE, 3, 2) + sign("问卷", 325, 47, 14, INK) + "".join(rect(308, 54 + i * 14, 8, 8, WHITE, 1, 1.4) + line(f"M320 {58 + i * 14}H342", 2, GREY) for i in range(3)) + TICK(312, 57, .36) + at("二维码", 259, 50, 32) + at("问卷", 325, 64, 30, 40) + at("收集", 292, 62, 66, 48)


def _fest(sg="读书节"):
    return outside(SUNNY, "#E3DACB") + rect(92, 12, 176, 34, SEAL, 4, 2) + sign(sg, 180, 38, 25) + line("M100 46V150M260 46V150", 6, WOOD_D)


def h5_08_5():
    """欢迎大家来当志愿者！你以前当过志愿者吗？ / 我在大学的时候参加过运动会，当时主要负责接待客人。"""
    return _fest() + tree(40, 152, .9) + person("aina", 142, 197, 1.12, arm="wave", mood="laugh") + person(NI, 232, 197, 1.12, arm="wave") + panel(272, 58, 78, 60, wc("跑步", 292, 88, 40) + folk(326, 106, 1.3, SEAL)) + at("当", 232, 138, 40, 60, own=True) + at("接待", 326, 92, 24, 26)


def h5_08_6():
    """今天你在入口帮忙，客人来了先登记名字，再发给他们一张地图。 / 如果有人没有提前报名，可以在现场登记吗？"""
    return _fest("入口") + person(NI, 84, 208, 1.12, arm="point", bust=True) + table(18, 200, 154) + paper(142, 132, 34, 42, "名字", 3) + wd("地图", 180, 154, 30) + person("woman", 238, 197, 1.05, mood="happy", arm="point", flip=True) + person("man", 304, 197, 1.05, mood="smile") + at("登记", 142, 132, 26, 28) + at("现场", 180, 110, 120, 86)


def h5_08_7():
    """万一有人受了伤或者身体不舒服，你知道该怎么办吗？ / 我会立刻打电话通知医疗点的医生。"""
    sign_ = rect(20, 30, 76, 40, WHITE, 3, 2) + rect(36, 42, 6, 18, SEAL, 0, .01) + rect(30, 48, 18, 6, SEAL, 0, .01) + sign("医疗", 70, 57, 17, INK) + line("M58 70V150", 5, WOOD_D)
    return outside(SUNNY, "#E3DACB") + sign_ + person(NI, 142, 197, 1.12, arm="phone") + held(NI, 142) + person("man", 226, 200, 1.12, legs="sit", mood="cry") + rect(196, 184, 60, 8, INDIGO, 3) + rect(231, 128, 22, 9, WHITE, 3, 1.4) + bolt(262, 112, 1.1) + bolt(190, 112, 1.1) + unseen(lambda: lady_doctor(314, 197, 1.05, arm="point", flip=True, mood="talk")) + at("伤", 242, 122, 32, 26) + at("医疗 机构", 58, 50, 46, 26) + at("立刻", 142, 126, 42, 62) + at("围")


def h5_08_8():
    """活动下午五点结束，结束以后需要大家留下来收拾一下。 / 我晚上七点以前都有时间，可以留下来帮忙。"""
    box = lambda x: rect(x - 15, 138, 30, 16, WHITE, 2, 1.8) + rect(x - 17, 133, 34, 7, SEAL, 2, 1.6)
    return _fest() + clock(48, 44, 24, 5) + person("aina", 74, 197, 1.12, arm="point", mood="happy") + person(NI, 178, 197, 1.12, arm="point", flip=True) + black_bag(214, 197, 1.0) + table(248, 354, 154) + box(276) + box(322) + tr(box(299), 0, -22) + at("盒饭", 299, 130, 48, 34) + at("大事")


def h5_08_p1():
    """雨再大，他也要去上班。"""
    return outside("#B9C5D0", "#A9ADB2") + cloud(70, 32, 1.1, GREY_L) + cloud(170, 28, 1.0, GREY_L) + building(254, 150, 92, 112, "公司", "#E3ECF5", INDIGO) + drops(10, 54, 250, 196, 16) + person("wangdan", 138, 197, 1.2, arm="point", legs="walk", mood="smile") + wd("伞", 174, 118, 72)


def h5_08_p2():
    """作业再多，也得吃饭。"""
    return room("#EDE6F0", "#D2C4B0") + window(20, 14, 62, 60, "night") + person("teeng", 174, 220, 1.6, arm="eat", mood="happy", bust=True) + table(50, 316, 156) + pile(92, 156, 9, 50) + pile(278, 156, 9, 50) + wd("米饭", 224, 156, 40)


def h5_08_p3():
    """山再高，她也要爬上去。"""
    m = path("M60 200L236 26L372 200Z", "#8FA777", 2.2) + path("M202 60L236 26L264 62L246 56L232 68L218 56Z", WHITE, 1.8)
    return outside(SUNNY, GRASS) + m + sun(50, 40, 12) + line("M236 26V4", 2.6) + path("M236 4H256L250 10L256 16H236Z", SEAL, 1.6) + tr(person("aina", 0, 0, .9, arm="cheer", mood="laugh", legs="walk"), 158, 140)


# ---------------------------------------------------------------- 9 Belanja daring
def _sofa(x=70, w=190):
    return rect(x + 8, 104, w - 16, 60, JADE, 12) + rect(x, 128, 22, 56, JADE, 9) + rect(x + w - 22, 128, 22, 56, JADE, 9)


def _evening():
    return room("#EFE6DC", "#D3BFA0") + window(18, 14, 60, 56, "night")


def lamp(cx, base):
    return wd("灯", cx, base, 40)


def h5_09_1():
    """你现在买日用品和电子产品，更习惯在网上买还是去商店？ / 日用品在网上买；贵的电子产品还是喜欢去商店体验一下。"""
    p = panel(96, 8, 184, 80, wc("牙刷", 116, 34, 28) + wc("水", 142, 34, 26) + big_phone(172, 48, 30) + line("M194 14V82", 1.4) + headphones(214, 46, .8) + building(236, 76, 38, 50, "商店", "#F6EFE6", SEAL, door=False))
    return _evening() + p + person(SM, 88, 197, 1.05, arm="point", mood="talk") + person(NI, 238, 197, 1.05, arm="wave") + table(292, 354, 156) + lamp(322, 156) + at("日用品", 130, 34, 34, 24) + at("产品 体验", 236, 48, 42, 36) + at("便利店", own=True) + at("台灯", 322, 128, 28, 34)


def _live(cx, cy, w=70, t=""):
    """a shopping host on a phone"""
    return big_phone(cx, cy, w, rect(cx - w / 2 + 4, cy - w * .85 + 8, w - 8, w * 1.7 - 16, "#F6D9D2", 2, 1) + unseen(lambda: person("woman", cx, cy + w * .92, w / 62, arm="wave", mood="laugh", bust=True)) + rect(cx - w / 2 + 4, cy + w * .42, w - 8, w * .28, WHITE, 1, 1.2) + (sign(t, cx, cy + w * .63, w * .21, SEAL) if t else "") + rect(cx - w / 2 + 8, cy - w * .85 + 12, w * .4, w * .19, SEAL, 2, 1) + sign("直播", cx - w / 2 + 8 + w * .2, cy - w * .85 + 12 + w * .155, w * .14, WHITE))


def h5_09_2():
    """现在直播卖东西特别火，可是很多人一激动就买了。 / 我习惯先放进购物车，冷静两天，真的需要才买。"""
    cart = path("M-20 -16H-12L-6 8H14L20 -10H-10", "none", 3.2) + circ(-3, 15, 3.6, INK, .8) + circ(11, 15, 3.6, INK, .8) + rect(-4, -20, 14, 10, SEAL, 1, 1.4)
    return _evening() + _live(128, 60, 60) + person(SM, 66, 197, 1.12, arm="point", mood="talk") + person(NI, 240, 197, 1.12, arm="wave") + say(256, 42, 150, 58, 246, 92, tr(cart, 208, 44, .9) + arrow("M232 44H250M241 35L251 44L241 53", 4) + day(276, 42, "两天", 36, 38) + TICK(312, 44, .9)) + at("直播", 128, 60, 38, 56) + at("消费 消费者", 208, 42, 26, 24)


def h5_09_3():
    """挑选网上的店的时候，你最重视什么？销量、好评还是售后服务？ / 我最重视差评和售后服务。"""
    p = panel(94, 8, 186, 82, columns(108, 72, 34, 44, (.5, .75, 1)) + line("M152 14V84M216 14V84", 1.2) + stars(184, 34, 5, .5) + stars(184, 60, 1, .5) + tr(unseen(lambda: person("woman", 0, 0, .7, mood="happy", bust=True)) + tr(path("M-10 -58Q-10 -70 0 -70Q10 -70 10 -58", "none", 2.6), 0, 0), 248, 108))
    return _evening() + p + person(SM, 78, 197, 1.12, arm="point", mood="talk") + person(NI, 226, 197, 1.0, arm="wave") + at("销量", 125, 48, 26, 36) + at("好评", 184, 34, 32, 12) + at("客服", 248, 50, 30, 36) + at("挑选 真实", 187, 49, 94, 44) + at("评", 184, 47, 32, 26)


def sweater(cx, cy, s=1.0, fill=INDIGO):
    return shirt(cx, cy, s, fill)


def h5_09_4():
    """如果网上买的东西和描述的不一样，你一般怎么处理？ / 我会先拍照片留下证据，再联系客服申请退货。"""
    return _evening() + big_phone(124, 58, 56, shirt(124, 58, .72, INDIGO)) + line("M160 52H180M160 64H180M176 44L164 72", 3.6, SEAL) + person(SM, 72, 197, 1.05, mood="worry") + carton(214, 154, .9, open_=True) + table(182, 250, 156) + shirt(214, 88, .85, "#9BA88A") + person(NI, 290, 197, 1.12, arm="point", flip=True) + handset(252, 104) + line("M246 96l-8 -5M244 110h-9", 2.6, SUN) + at("描述", 124, 58, 34, 46) + at("证据", 252, 104, 24)


def brush(cx, cy, s=1.0):
    """an electric toothbrush"""
    return tr(rect(-6, -4, 12, 40, WHITE, 5, 2) + circ(0, 10, 3, JADE, 1.2) + rect(-2, -26, 4, 24, GREY_L, 1, 1.4) + rect(-5, -34, 10, 12, INDIGO, 3, 1.6), cx, cy, s)


def h5_09_5():
    """这个直播间的电动牙刷只要九十九块，还送一个小礼物！ / 我想先在别的平台比较一下价格。"""
    return _evening() + _live(152, 72, 78, "99块") + brush(212, 56, 1.0) + line("M224 40q6 6 0 12M228 34q10 12 0 24", 2.4, SEAL) + person(SM, 72, 197, 1.12, arm="point", mood="laugh") + person(NI, 276, 197, 1.12, arm="wave", flip=True) + at("主持", 152, 70, 40, 40) + at("电动", 214, 56, 26, 44) + at("平台")


def h5_09_6():
    """主持人说只剩最后五十件了，五分钟以后就恢复原来的价格！ / 这种说法目的就是刺激大家马上买。"""
    p = panel(118, 8, 130, 84, sign("最后50件", 183, 32, 19, SEAL) + clock(142, 62, 18, 12, 5) + sign("99", 176, 69, 19, INK) + arrow("M190 62H204M197 54L205 62L197 70", 3.4) + sign("199", 226, 69, 19, INK))
    return _evening() + p + person(SM, 88, 197, 1.12, arm="cheer", mood="talk") + person(NI, 250, 197, 1.12, arm="wave") + at("刺激", 183, 26, 60, 20) + at("恢复", 204, 62, 46, 20)


def h5_09_7():
    """你怎么判断一个东西值不值得买？ / 我会参考买过的人的评价，特别是不好的评价。"""
    row = lambda y, n, c: folk(204, y + 8, .8, c) + stars(250, y, n, .55) + line(f"M282 {y}H306", 2.4, GREY)
    return _evening() + person(SM, 88, 197, 1.12, mood="talk", arm="point") + headphones(134, 62, 1.0) + TICK(162, 60, .8) + person(NI, 250, 197, 1.12, arm="point", flip=True) + say(252, 44, 136, 72, 252, 98, row(24, 5, SEAL) + row(44, 1, INDIGO) + row(64, 2, JADE)) + at("参考 评价", 252, 44, 66, 34) + at("呀")


def h5_09_8():
    """好几个人说用了一个月就坏了。你平时会限制自己买东西花的钱吗？ / 我每个月限制自己网购不能超过五百块。"""
    return _evening() + brush(128, 50, .95) + cross(128, 52, 20) + person(SM, 82, 197, 1.12, mood="worry", arm="point") + person(NI, 240, 197, 1.12, arm="point") + tag("500", 264, 34, 26) + line("M220 58H330", 5, SEAL) + at("限制", 274, 46, 62, 24) + at("品", own=True)


def h5_09_p1():
    """尽管下着雨，但是大家很开心。"""
    return outside("#C6CFD7", "#B9C8B0") + cloud(80, 32, 1.1, GREY_L) + cloud(270, 30, 1.1, GREY_L) + drops(12, 58, 350, 190, 24) + person("wangdan", 128, 197, 1.2, arm="cheer", mood="laugh") + person("liuxiaolu", 222, 197, 1.2, arm="cheer", mood="laugh") + notes(176, 60, 1.1) + ell(176, 196, 80, 5, WATER, 1.2)


def h5_09_p2():
    """尽管很便宜，但是质量不好。"""
    sh = tr(path("M-26 0V-14Q-24 -22 -12 -20L-4 -12L18 -7Q26 -5 26 0Z", SEAL, 1.8), 236, 120, 2.0) + path("M186 122H292L286 132H204L200 128L194 133Z", INK, 1.4) + line("M212 128V140M236 128V142M262 128V138", 2, GREY)
    return room("#F4EEE4", "#D9CCB8") + rect(20, 12, 110, 40, SUN, 4, 2) + sign("20块", 75, 41, 26, SEAL) + sh + person("aina", 126, 197, 1.2, arm="point", mood="worry") + line("M176 100l-12 -8M178 118h-14", 3, SEAL) + table(170, 320, 154)


def h5_09_p3():
    """尽管很晚了，但是快递还是送来了。"""
    return area(-4, -4, 368, 158, "#2F3E66") + area(-4, 150, 368, 60, "#4C5A80") + line("M0 150H360", 1.6) + moon(60, 40, 13) + clock(124, 42, 24, 11) + rect(262, 26, 86, 126, WOOD_D, 2) + rect(270, 34, 70, 118, "#F8E7C6", 1, 1.4) + person("gpa", 306, 197, 1.12, arm="wave", mood="happy") + courier(178, 197, 1.2, arm="point", mood="happy") + carton(222, 128, .9) + at("配送", 196, 130, 62, 68)


# ---------------------------------------------------------------- 10 Stres & keseimbangan
def h5_10_1():
    """这段时间你几乎每天加班到十点，你平时怎么放松？ / 下班后我会去户外散步、听音乐，让自己彻底换一个环境。"""
    out = tr(tree(0, 0, .62), 196, 72) + unseen(lambda: person(NI, 226, 72, .46, legs="walk")) + notes(262, 42, .9) + moon(290, 30, 7)
    return room("#E4E3EE", "#C8C2C4") + window(16, 14, 60, 58, "night") + clock(112, 42, 24, 10) + boss(80, 197, 1.12, mood="worry", arm="point") + person(NI, 236, 197, 1.12, arm="wave") + say(242, 44, 136, 70, 242, 98, out) + at("户外", 214, 46, 40, 34) + at("彻底")


def h5_10_2():
    """你觉得下班以后还应该回工作消息吗？ / 除非是真正紧急的事情，否则最好留到第二天上班的时候处理。"""
    return room("#E4E3EE", "#C8C2C4") + window(16, 14, 60, 58, "night") + big_phone(116, 58, 46, rect(98, 34, 36, 18, "#CFE8D6", 3, 1.2) + rect(98, 58, 36, 18, SKYW, 3, 1.2)) + boss(74, 197, 1.05, mood="talk") + person(NI, 240, 197, 1.12, arm="wave") + say(244, 44, 156, 66, 244, 96, warn(192, 42, .8) + TICK(212, 58, .7) + line("M226 18V70", 1.2) + wc("邮件", 250, 42, 28) + arrow("M268 42H280M273 34L281 42L273 50", 3.6) + day(302, 42, "明天", 32, 36)) + at("紧急", 192, 40, 22) + at("处理", 270, 42, 46, 26) + at("不然")


def h5_10_3():
    """如果同事最近情绪很不好，你会怎么安慰他？ / 少讲道理，多听他说，多陪伴他，一起吃顿饭或者出去走走。"""
    pic = panel(118, 8, 164, 88, unseen(lambda: person("wangdan", 166, 124, .92, mood="cry", bust=True) + person(NI, 232, 124, .92, arm="point", flip=True, bust=True)) + rect(122, 78, 156, 14, WOOD, 1, 1.4) + wd("面条", 200, 78, 24))
    return office() + pic + boss(74, 197, 1.12, mood="talk", arm="point") + person(NI, 250, 197, 1.0, arm="wave") + at("情绪", 166, 52, 32, 36) + at("安慰 陪伴", 200, 52, 72, 42)


def h5_10_4():
    """你自己压力大的时候，会主动找人聊吗？ / 我觉得说出来心里会轻松很多，不然一个人容易想太多。"""
    storm = path("M0 -16Q18 -16 16 0Q20 14 4 12Q-14 16 -16 2Q-22 -12 0 -16Z", "#6A6260", 1.8) + line("M-8 -2L-2 -7L4 3L9 -3", 1.8, WHITE)
    return office() + boss(82, 197, 1.12, mood="happy", arm="point") + person(NI, 214, 197, 1.12, arm="point") + person("wangdan", 296, 197, 1.12, mood="smile", arm="wave", flip=True) + say(214, 42, 128, 60, 222, 94, tr(storm, 176, 42, 1.0) + arrow("M200 42H218M209 33L219 42L209 51", 4) + smiley(248, 42, 17)) + at("主动", 252, 134, 80, 62) + at("平衡")


def h5_10_5():
    """我看你这个月几乎每天都加班到晚上十点，身体还好吗？ / 说真的有点累，晚上常常睡不着，白天也没精神。"""
    return room("#E4E3EE", "#C8C2C4") + window(16, 14, 60, 58, "night") + clock(112, 42, 24, 10) + boss(82, 197, 1.12, mood="worry", arm="point") + person(NI, 222, 208, 1.12, bust=True) + table(154, 346, 154) + screen(292, 154, 64) + pile(176, 154, 5, 34) + say(248, 42, 132, 60, 232, 92, night_bed(220, 50, 64) + cross(218, 46, 12) + wc("咖啡", 286, 44, 34)) + at("精神", 222, 126, 40, 44) + at("量", 176, 132, 26, 26)


def h5_10_6():
    """你觉得主要是工作量太大，还是有些事情可以安排得更好？ / 我习惯什么事都自己做，不太会把任务分给别人。"""
    one = folk(198, 50, 1.3, "#6F8F78") + "".join(paper(x, y, 18, 22, "", 2) for x, y in ((166, 30), (166, 58), (230, 30), (230, 58))) + arrow("M178 34L186 38M222 34L212 38M178 58L186 54M222 58L212 54", 3)
    return office() + boss(82, 197, 1.12, mood="talk", arm="point") + person(NI, 234, 197, 1.12, arm="wave") + say(198, 44, 104, 72, 230, 98, one) + at("业务", 198, 44, 48, 34) + at("动手 劳动") + at("各行各业 酸甜苦辣")


def h5_10_7():
    """你把现在手上的任务都列出来，我们一起看看哪些可以交给新同事。 / 我会把任务按紧急程度排列好。"""
    lst = rect(118, 8, 84, 84, WHITE, 3, 2) + "".join(circ(132, 24 + i * 18, 6, c, 1.4) + line(f"M144 {24 + i * 18}H192", 3, GREY) for i, c in enumerate((SEAL, ORANGE, SUN, JADE)))
    return office() + lst + arrow("M206 70H236M225 60L237 70L225 80", 4.4) + folk(260, 78, 1.6, PURPLE) + boss(76, 197, 1.12, arm="point", mood="happy") + person(NI, 212, 197, 1.05, arm="point", flip=True) + at("排列", 160, 50, 46, 44)


def h5_10_8():
    """加班的时间以后可以用来休息，你打算什么时候休息一下？ / 我想请三天假，带父母去海边好好享受一下。"""
    sea = rect(172, 14, 164, 74, SKYW, 8, 1.8) + rect(172, 44, 164, 26, WATER, 0, 1.2) + path("M172 70H336V80Q336 88 328 88H180Q172 88 172 80Z", "#F1DDB0", 1.4) + sun(312, 30, 7) + unseen(lambda: person("gpa", 220, 86, .46, mood="happy") + person(NI, 252, 86, .5, arm="wave") + person("gma", 284, 86, .46, mood="happy"))
    return room("#E8EEF2", "#CFC9C0") + window(16, 14, 60, 56) + sea + boss(92, 197, 1.12, arm="point", mood="happy") + day(128, 40, "三天", 44, 44) + person(NI, 226, 197, 1.05, arm="point") + at("享受 休闲", 254, 51, 82, 40) + at("亲人 亲情", 252, 66, 52, 26)


def h5_10_p1():
    """除非下大雨，否则他每天都跑步。"""
    return park() + panel(20, 12, 104, 74, area(24, 16, 96, 66, "#B9C5D0") + drops(32, 24, 116, 80, 15) + unseen(lambda: person("suhaimi", 72, 104, .72, mood="worry", bust=True)) + cross(106, 32, 9)) + runner("suhaimi", 206, 197, 1.25) + "".join(rect(150 + i * 22, 16, 19, 22, WHITE, 2, 1.6) + TICK(159 + i * 22, 28, .55) for i in range(4))


def h5_10_p2():
    """除非有票，否则不能进去。"""
    return room("#EADFEA", "#C9BBC6") + rect(22, 12, 84, 34, PURPLE, 3) + sign("电影", 64, 38, 25) + rect(276, 36, 74, 116, "#4A3E5E", 2, 2) + line("M214 160V112M268 160V112", 5, OCHRE) + line("M214 118Q241 138 268 118", 4, SEAL) + person("clerk", 240, 197, 1.12, arm="wave", mood="talk") + person("aina", 132, 197, 1.2, mood="worry", arm="point") + ask(156, 48, 142, 88)


def h5_10_p3():
    """除非多穿衣服，否则会感冒。"""
    return outside("#C6D3DE", WHITE) + tree(40, 152, .9) + flakes(16, 20, 350, 140, 30) + person("gma", 126, 197, 1.2, arm="point", mood="talk") + person("teenb", 224, 197, 1.3, mood="worry") + wd("大衣", 176, 150, 44) + say(126, 34, 76, 52, 126, 70, wc("感冒", 126, 34, 42))
