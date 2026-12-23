"""HSK 4, chapters 16 to 20 (see panels_h4a.py)"""

from .sets import *  # noqa: F401,F403
from .panels_h4a import panda
from .panels_h4c import mug


# ---------------------------------------------------------------- 16 Reuni teman kelas memasak
def _campus(win="day"):
    return room("#F6EBDD", "#DDC9A8") + window(18, 14, 60, 56, win)


def h4_16_1():
    """这次以前一起学做菜的朋友聚会，大概有二十多个人报名了。 / 最好选离地铁近、有大包间的餐厅。"""
    lst = panel(96, 8, 104, 82, "".join(folk(110 + (i % 5) * 19, 38 + (i // 5) * 24, .8, (SEAL, INDIGO, JADE, OCHRE, PURPLE)[(i * 3 + i // 5) % 5]) for i in range(15)))
    return _campus() + lst + person("suhaimi", 74, 197, 1.12, arm="point", mood="laugh") + person(NI, 216, 197, 1.05) + person("aina", 300, 197, 1.05, mood="happy") + say(276, 42, 122, 58, 228, 98, wc("饭馆", 248, 42, 48) + rect(282, 26, 38, 32, INDIGO, 4, 1.8) + sign("地铁", 301, 48, 16)) + at("报名", 148, 48, 54, 42) + at("聚 聚会", 148, 48, 54, 42)


def h4_16_2():
    """每个人花一百五十块左右，大家自己出自己的那份，你觉得大家能接受吗？ / 提前在网上告诉大家菜单和要花的钱。"""
    return _campus() + person("suhaimi", 84, 197, 1.12, arm="point", mood="talk") + say(136, 42, 108, 54, 94, 86, folk(102, 56, 1.0, INDIGO) + tag("一百五", 148, 42, 18)) + person(NI, 226, 197, 1.05, arm="point") + big_phone(298, 86, 74, sign("菜单", 298, 62, 20, INK) + line("M274 74H322M274 86H314M274 98H322", 2.2, GREY) + wc("钱", 298, 116, 24)) + at("价钱", 148, 42, 34, 20)


def h4_16_3():
    """要不要安排个小活动，比如放一段以前的老照片？ / 大家看到以前的老照片一定会特别感动，我可以帮忙整理视频。"""
    old = rect(110, 8, 146, 98, WHITE, 3, 2) + rect(118, 16, 130, 74, "#E8D5B0", 1, 1.4) + unseen(lambda: person("suhaimi", 150, 90, .72, arm="cheer", mood="laugh", bust=True) + person("aina", 186, 90, .72, mood="happy", bust=True) + person(NI, 220, 90, .72, arm="wave", bust=True))
    return _campus() + old + person("suhaimi", 66, 197, 1.12, arm="point", mood="happy") + person("aina", 236, 197, 1.05, arm="cheer", mood="laugh") + person(NI, 304, 197, 1.05, arm="wave") + heart(284, 58, 1.0) + at("整理 视频 回忆", 183, 56, 78, 52) + at("活动") + at("感动", 236, 128, 42, 60)


def h4_16_4():
    """我负责订包间和通知老师，你负责找老照片，我们周三再见面聊一下？ / 我今天就在网上发通知。"""
    phone = big_phone(306, 86, 62, sign("通知", 306, 66, 19, SEAL) + line("M284 78H328M284 90H320", 2.2, GREY) + folk(292, 116, .8, JADE) + folk(306, 116, .8, SEAL) + folk(320, 116, .8, INDIGO))
    return _campus() + day(164, 36, "三", 46, 46, on=True) + person("suhaimi", 96, 197, 1.12, arm="phone", mood="talk") + held("suhaimi", 96) + person(NI, 234, 197, 1.12, arm="point") + phone + at("通知", 306, 74, 32, 30) + at("邀请", 306, 86, 36, 48) + at("联系", 96, 128, 44, 60)


def _party():
    return room("#F9E6DA", "#E0C3A2") + lantern(40) + lantern(320)


def h4_16_5():
    """好久不见！你一点儿都没有变，还是那么年轻！ / 你也是！我们已经两年没有见了吧，你现在在哪儿工作？"""
    return _party() + person("woman", 122, 197, 1.2, arm="cheer", mood="laugh") + person(NI, 226, 197, 1.2, arm="wave", flip=True) + table(286, 366, 156) + wd("鱼", 326, 156, 48) + star(174, 60, 1.1)


def h4_16_6():
    """我现在在一家旅游公司当经理，经常出差。你呢？还在上学吗？ / 我明年七月毕业，现在一边上学，一边在一家公司工作。"""
    cap = path("M0 -12L24 -2L0 8L-24 -2Z", INK, 1.6) + path("M-13 3V13Q0 20 13 13V3L0 8Z", "#3A3432", 1.6) + line("M24 -2V12", 2, SUN) + dot(24, 13, 2.4, SUN)
    return room("#F9E6DA", "#E0C3A2") + person("woman", 86, 197, 1.12, arm="point", mood="talk") + suitcase(130, 197, 1.3) + say(94, 42, 112, 56, 92, 92, wc("飞机", 64, 42, 40) + suitcase(94, 56, .8) + wc("办公室", 126, 42, 38)) + person(NI, 246, 197, 1.12, arm="wave") + say(258, 42, 154, 60, 250, 92, tr(cap, 218, 42) + day(270, 42, "七月", 40, 40) + building(300, 64, 30, 44, "公司", "#E3ECF5", INDIGO, door=False)) \
        + at("出差", 82, 44, 42, 30) + at("毕业", 218, 44, 28, 24) + at("当")


def h4_16_7():
    """还记得我们当时一起准备美食节，一直忙到很晚吗？ / 当时我们竟然一个晚上包了两百个饺子！"""
    dream = say(180, 52, 250, 88, 176, 106, unseen(lambda: person("woman", 90, 92, .62, arm="point", mood="laugh", bust=True) + person(NI, 270, 92, .62, arm="point", bust=True)) + rect(66, 76, 228, 6, WOOD_D, 1, 1.2) + "".join(wd("饺子", 128 + i * 27, 76, 27) for i in range(5)) + "".join(wd("饺子", 142 + i * 27, 60, 27) for i in range(4)) + moon(72, 28, 8) + sign("两百个", 178, 36, 17, SEAL))
    return room("#F9E6DA", "#E0C3A2") + dream + person("woman", 122, 197, 1.0, arm="wave", mood="laugh") + person(NI, 240, 197, 1.0, arm="cheer") + at("当时 竟然") + at("美食", 182, 60, 78, 26)


def h4_16_8():
    """真想回到那时候！那我们留个电话，以后周末常联系，好吗？ / 你下次出差来我们城市一定要找我！"""
    return _party() + person("woman", 108, 197, 1.2, arm="point", mood="happy") + person(NI, 252, 197, 1.2, arm="point", flip=True) + big_phone(166, 100, 30, folk(166, 106, .8, SEAL)) + big_phone(196, 100, 30, folk(196, 106, .8, JADE)) + ringing(222, 52) + tr(ringing(0, 0), 140, 52, 1, flip=True)


def h4_16_p1():
    """桌子上有两三个苹果。"""
    return room("#F6EBDD") + window(20, 14, 60, 56) + table(130, 340, 154) + wd("苹果", 178, 154, 42) + wd("苹果", 232, 154, 42) + unseen(lambda: '<g opacity=".38">' + wd("苹果", 288, 154, 42) + "</g>") + sign("？", 288, 96, 30, SEAL) + huhu(78, 196, 1.7)


def h4_16_p2():
    """他买了十几本书。"""
    cols = (SEAL, INDIGO, JADE, OCHRE, PURPLE, ORANGE)
    pile = lambda x, n, k: "".join(rect(x + (i * 7 % 5) - 2, 150 - (i + 1) * 13, 66, 13, cols[(i + k) % 6], 2, 1.6) for i in range(n))
    return room("#EDE6DC", "#D2C4B0") + rect(18, 10, 88, 34, INDIGO, 3) + sign("书店", 62, 36, 25) + table(170, 344, 150) + pile(184, 7, 0) + pile(264, 5, 2) + person("wangdan", 112, 197, 1.2, arm="point", mood="laugh") + at("本", 254, 104, 78, 48)


def h4_16_p3():
    """现在八点左右。"""
    return room("#F6EBDD") + clock(214, 72, 52, 7, 57) + person("mom", 96, 197, 1.2, arm="point", mood="talk") + person("boy", 300, 197, 1.5, arm="wave", mood="happy") + wd("书包", 256, 196, 40)


# ---------------------------------------------------------------- 17 Menggantikan pekerjaan
def h4_17_1():
    """小刘下个月请五天假回老家，她的工作你能帮着做吗？ / 我愿意帮她。她走以前能把工作跟我说清楚吗？"""
    pic = panel(136, 10, 108, 64, building(150, 66, 34, 32, "", "#E7D8C2", WOOD_D) + tr(tree(0, 0, .5), 232, 66) + person("liuxiaolu", 206, 70, .5, arm="wave", mood="happy"))
    return office() + tr(pic, -34, 0) + day(240, 40, "五天", 42, 42) + boss(82, 208, arm="point", mood="talk", bust=True) + table(8, 176, 154) + person(NI, 246, 200, 1.12, legs="sit") + rect(214, 182, 64, 8, INDIGO, 3) + at("老家", 156, 42, 54, 32) + at("单位", own=True) + at("责任")


def h4_17_2():
    """正好那几天有一份很重要的材料要交，你能提前做完吗？ / 我这周就开始准备，她走以前先给您看。"""
    return office() + boss(82, 208, mood="talk", arm="point", bust=True) + table(8, 176, 154) + paper(146, 130, 38, 46, "", 4) + person(NI, 244, 197, 1.12, arm="point", flip=True) + day(146, 38, "交", 44, 44) + arrow("M196 38H176M185 29L175 38L185 47", 4) + clock(228, 38, 22, 9)


def h4_17_3():
    """她休假这几天，有急事的邮件谁来看？ / 我每天上午和下午都看一次她的邮件，有急事我先打电话问她。"""
    return office() + boss(74, 197, 1.12, mood="talk", arm="point") + person(NI, 190, 208, 1.12, bust=True) + table(134, 330, 154) + screen(262, 154, 84, wc("邮件", 262, 116, 42)) + say(168, 42, 118, 56, 186, 92, sun(130, 42, 8) + wc("邮件", 158, 42, 28) + wc("邮件", 186, 42, 28) + clock(210, 42, 12, 3)) + at("打工", 190, 128, 44, 44)


def h4_17_4():
    """有电话找她的话，你也帮着接一下。 / 我会把她的工作做好。 / 辛苦你了！"""
    desk_phone = path("M-20 0L-15 -16H15L20 0Z", SEAL, 1.8) + path("M-20 -16Q-20 -28 0 -28Q20 -28 20 -16L12 -14Q12 -21 0 -21Q-12 -21 -12 -14Z", SEAL, 1.8) + circ(0, -8, 4.5, WHITE, 1.2)
    pic = rect(142, 14, 92, 62, WOOD_D, 2, 2) + rect(149, 21, 78, 48, SUNNY, 1, 1.2) + path("M149 60L170 38L186 54L204 32L227 58V69H149Z", "#A9C49A", 1.4) + circ(164, 32, 5, SUN, 1.2)
    return office() + pic + at("作品", 188, 45, 50, 36) + boss(92, 197, 1.12, mood="happy", arm="wave") + person(NI, 196, 208, 1.12, arm="point", bust=True) + table(144, 336, 154) + tr(desk_phone, 270, 154, 1.25) + ringing(306, 104) + at("辛苦", 196, 128, 46, 44)


def h4_17_5():
    """喂，您好，请问小刘在吗？我有点急事找她。 / 小刘这周休假，她的工作现在由我负责。"""
    tank = rect(282, 112, 58, 42, SKYW, 3, 2) + rect(284, 122, 54, 30, WATER, 1, .01) + wc("鱼", 310, 138, 34)
    return halves(work(-4, 146), work(140, 230), 142) + person("man", 68, 197, 1.12, arm="phone", mood="talk") + held("man", 68) + person(NI, 212, 208, 1.12, arm="phone", bust=True) + handset(222, 110) + table(164, 354, 154) + tank + say(270, 44, 120, 60, 222, 96, night_bed(246, 52, 54) + line("M262 24h9l-9 10h9M276 18h7l-7 8h7", 2.2, INDIGO) + at("着", 246, 46, 34, 24, own=True) + day(304, 44, "假", 36, 38)) + at("活", 310, 134, 34, 26, own=True)


def h4_17_6():
    """我们上周订的东西什么时候能发？说好的是这周五。 / 货已经准备好了，周五一定能发出。"""
    van = rect(228, 88, 78, 56, WHITE, 3, 2) + path("M306 106H330L346 124V144H306Z", INDIGO, 2) + path("M312 111H327L337 124H312Z", SKYW, 1.4) + circ(252, 146, 11, INK, 1) + circ(252, 146, 4, GREY_L, .8) + circ(324, 146, 11, INK, 1) + circ(324, 146, 4, GREY_L, .8)
    return halves(work(-4, 146), area(140, -4, 230, 160, "#E9EDE6") + area(140, 150, 230, 60, "#D3D2CA") + line("M140 150H360", 1.6), 142) + person("man", 68, 197, 1.12, arm="phone", mood="talk") + held("man", 68) + van + carton(252, 134, .62) + carton(286, 134, .5) + courier(310, 197, .92, mood="happy") + carton(272, 197, .8) + person(NI, 196, 197, 1.12, arm="phone") + held(NI, 196) + day(254, 38, "五", 44, 44, on=True) + at("货", 264, 120, 42, 24) + at("干活儿", 310, 152, 34, 46) + at("发出", 286, 118, 66, 44)


def h4_17_7():
    """价格方面我还有几个问题，想跟她商量，她什么时候回来？ / 她下周一回来，您的问题我可以先记下来，再告诉她。"""
    return halves(work(-4, 146), work(140, 230), 142) + person("man", 68, 197, 1.12, arm="phone", mood="talk") + held("man", 68) + say(72, 42, 88, 54, 72, 90, tag("一千", 58, 42, 17) + sign("？", 98, 52, 24, SEAL)) + person(NI, 212, 208, 1.12, arm="phone", bust=True) + handset(222, 110) + table(164, 354, 154) + paper(290, 134, 40, 34, "", 3) + tr(wd("笔", 0, 0, 28), 312, 142) + day(266, 38, "一", 44, 44, on=True) + at("价格", 58, 42, 28, 20) + at("商量")


def h4_17_8():
    """那麻烦你让她回来的第一天给我回个电话，可以吗？ / 请您留个电话号码，我保证告诉她。"""
    note_ = rect(238, 58, 92, 82, "#FBEFCB", 3, 1.8) + sign("小刘", 284, 82, 19, INK) + sign("139...", 284, 106, 17, SEAL) + wc("电话", 284, 124, 22)
    return halves(work(-4, 146), work(140, 230), 142) + person("man", 68, 197, 1.12, arm="phone", mood="happy") + held("man", 68) + person(NI, 194, 208, 1.12, arm="phone", bust=True) + handset(204, 110) + table(150, 354, 154) + note_


def h4_17_p1():
    """他看出来了，钱是假的。"""
    glass = line("M-3 14L-14 34", 7, INK) + circ(6, 0, 18, "#E3F1F8", 3.2)
    bill = rect(204, 60, 112, 58, "#F1A9A4", 3, 2.2) + rect(212, 68, 96, 42, "none", 2, 1.4) + sign("一百", 270, 97, 24, INK)
    return room("#E8EEF2", "#CFC9C0") + bill + tr(glass, 226, 88, 1.0) + cross(306, 60, 12) + person("wangdan", 116, 197, 1.2, arm="point", mood="worry") + at("假", 260, 89, 66, 40, own=True)


def h4_17_p2():
    """他爱上了中国菜。"""
    return room("#FBEEDC", "#E0CBA8") + lantern(44) + lantern(320) + person("suhaimi", 180, 212, 1.3, arm="eat", mood="laugh", bust=True) + table(60, 300, 156) + wd("饺子", 104, 156, 48) + wd("鱼", 262, 156, 50) + heart(232, 62, 1.5) + heart(260, 40, .9)


def h4_17_p3():
    """她想起来了，门没关。"""
    dr = rect(-22, -52, 44, 52, SKYW, 1, 1.6) + path("M-22 -52L-40 -44V8L-22 0Z", "#7E3B2A", 1.8) + rect(-22, -52, 44, 52, "none", 1, 2.4)
    return outside(SUNNY, "#E3DACB") + building(20, 150, 70, 78, "", "#E7D8C2", SEAL) + person("aina", 154, 197, 1.2, arm="cheer", mood="worry") + think(262, 56, 116, 92, 172, 86, tr(dr, 262, 86, 1.2)) + sign("！", 128, 74, 30, SEAL)


# ---------------------------------------------------------------- 18 Memilih film Jumat malam
def film(x, y, w, h, body, t=""):
    """a poster on the cinema wall"""
    return rect(x, y, w, h, INK, 3, 2) + rect(x + 5, y + 5, w - 10, h - 10, "#F3E3C9", 1, 1) + body + (rect(x + 5, y + h - 25, w - 10, 20, INK, 0, .01) + sign(t, x + w / 2, y + h - 9, 15, WHITE) if t else "")


def _cinema(t="电影"):
    return room("#EADFEA", "#C9BBC6") + rect(14, 10, 80, 34, PURPLE, 3) + sign(t, 54, 36, 25)


def _life(x, y, s=1.0):
    return unseen(lambda: person("dad", x - 14 * s, y, .5 * s, mood="happy") + person("girl", x + 14 * s, y, .62 * s, mood="happy"))


def h4_18_1():
    """今天晚上我们三个去看电影，哪部电影值得看？ / 一部关于普通人努力生活的电影，拍得非常感人。"""
    p1 = film(118, 6, 66, 80, wc("车", 151, 36, 42), "快车")
    p2 = film(194, 6, 66, 80, _life(227, 60, .86), "生活")
    p3 = film(270, 6, 66, 80, wc("山", 303, 36, 44), "山")
    return _cinema() + p1 + p2 + p3 + person("liuxiaolu", 84, 197, 1.12, arm="point", mood="talk") + person(NI, 198, 197, 1.0, arm="wave") + person("wangdan", 288, 197, 1.0, mood="smile") + at("部", 227, 46, 36, 42) + at("感人 普通", 227, 44, 36, 34) + at("值得")


def h4_18_2():
    """最让你感动的是故事，还是里面的人慢慢的变化？ / 我觉得是生活里的小事特别感人，让人看到普通人遇到困难时的坚持。"""
    pic = film(128, 6, 164, 92, area(134, 12, 152, 80, "#C6CFD7") + drops(142, 20, 284, 86, 16) + unseen(lambda: person("dad", 196, 90, .66, arm="point", mood="worry")) + rect(216, 62, 40, 24, WOOD, 2, 1.6) + circ(226, 88, 5, INK, 1) + circ(248, 88, 5, INK, 1) + wc("水果", 236, 54, 30))
    return _cinema() + pic + person("liuxiaolu", 90, 197, 1.12, arm="point", mood="cry") + person(NI, 240, 197, .98, arm="wave") + heart(312, 80, 1.1) + at("困难", 214, 54, 78, 44)


def h4_18_3():
    """现在很多人只看几分钟的电影介绍，你怎么看？ / 只有认真看完一整部电影，我们才会真正明白。"""
    small = panel(108, 10, 100, 76, tr(rect(0, 0, 32, 58, INK, 5) + rect(4, 7, 24, 44, SKYW, 1, 1) + path("M11 22L22 29L11 36Z", SEAL, 1.2), 120, 19) + sign("3", 172, 48, 26, INK) + sign("分钟", 178, 72, 17, INK) + cross(196, 24, 8))
    big = panel(222, 10, 126, 76, rect(230, 18, 78, 50, INK, 3) + rect(234, 22, 70, 42, SKYW, 1, 1) + _life(269, 64, .72) + clock(328, 40, 14, 2, 30) + TICK(322, 70, .9))
    return _cinema() + small + big + person("liuxiaolu", 88, 197, 1.05, mood="talk", arm="point") + person(NI, 232, 197, 1.05, arm="point") + at("整", 268, 44, 44, 32) + at("省", own=True)


def h4_18_4():
    """那我们今天就看这部吧，你去问问王丹想不想看？ / 我马上给王丹打电话，再看看几点有票。"""
    return halves(_cinema(), area(230, -4, 140, 160, "#EAF1EC") + area(230, 150, 140, 60, "#D7DDD6") + line("M230 150H360", 1.6), 230) + person("liuxiaolu", 66, 197, 1.12, arm="point", mood="happy") + person(NI, 160, 197, 1.12, arm="phone") + held(NI, 160) + say(172, 42, 86, 54, 166, 92, wc("票", 172, 42, 48)) + person("wangdan", 292, 197, 1.12, arm="phone", mood="laugh") + held("wangdan", 292)


def _ticket(**kw):
    return _cinema("售票") + desk("clerk", 74, (4, 146), **kw)


def h4_18_5():
    """今天晚上的电影都在这儿，您想看哪一部？ / 那部新的中国电影，七点那场还有票吗？"""
    ps = film(110, 6, 58, 78, wc("车", 139, 40, 42)) + film(176, 6, 58, 78, lantern(205, 14) + wc("山", 205, 56, 40)) + film(242, 6, 58, 78, _life(271, 74))
    return _ticket(mood="talk", arm="point") + ps + pick(172, 2, 66, 86) + clock(330, 38, 20, 7) + person(NI, 198, 197, 1.05, arm="wave") + person("wangdan", 278, 197, 1.05, mood="smile") + at("排", 238, 142, 76, 56, own=True) + at("场", 330, 38, 24)


def h4_18_6():
    """七点那场只剩前三排了，九点那场中间的座位还很多。 / 我们看九点那场吧，要中间的两个座位。"""
    def hall(x, h, free):
        s = rect(x + 14, 12, 72, 7, INK, 1, 1) + clock(x + 50, 78, 13, h)
        return panel(x, 6, 100, 88, s + "".join(rect(x + 12 + c * 13, 22 + r * 10, 10, 7.5, WHITE if (r, c) in free else GREY, 2, 1.1) for r in range(4) for c in range(6)))
    a = {(0, c) for c in range(6)}
    b = {(r, c) for r in range(1, 4) for c in range(1, 5)}
    picks = rect(240 + 12 + 26, 42, 23, 7.5, SEAL, 2, 1.1)
    return _ticket(mood="talk", arm="point") + hall(126, 7, a) + hall(240, 9, b) + picks + pick(235, 1, 110, 98) + person(NI, 208, 197, 1.0, arm="point") + person("liuxiaolu", 292, 197, 1.0, mood="happy") + at("座位", 290, 42, 46, 28) + at("剩", 176, 30, 46, 12)


def h4_18_7():
    """这部电影两个半小时，中间不休息。您要不要买点吃的、喝的？ / 来两份果汁和一份小吃吧。"""
    corn = path("M-14 -30H14L10 0H-10Z", WHITE, 1.8) + "".join(path(f"M{x} -30L{x * .72:.0f} 0H{x * .72 + 4:.0f}L{x + 5} -30Z", SEAL, .8) for x in (-10, 0, 9)) + "".join(circ(x, y, 5, "#FBEFCB", 1.3) for x, y in ((-10, -33), (0, -34), (10, -33), (-5, -40), (6, -40)))
    return _ticket(mood="happy", arm="wave") + clock(130, 40, 22, 2, 30) + counter(146, 230, 154) + wd("饮料", 166, 154, 24) + wd("饮料", 190, 154, 24) + tr(corn, 214, 154, .95) + person(NI, 266, 197, 1.12, arm="point", flip=True) + person("wangdan", 328, 197, 1.05, mood="laugh") + at("果汁", 178, 134, 28, 28) + at("小吃", 214, 134, 20, 26)


def h4_18_8():
    """一共一百二十块。电影九点整开始，提前一点儿就能进去。 / 我们会提前到，谢谢！"""
    dr = rect(284, 36, 66, 114, INK, 2, 2) + rect(292, 44, 50, 106, "#4A3E5E", 1, 1.2) + rect(298, 56, 38, 22, WHITE, 1, 1)
    return _ticket(mood="happy", arm="point") + wc("票", 156, 116, 42) + clock(180, 42, 26, 8, 50) + arrow("M212 42H234M224 32L235 42L224 52", 4.4) + dr + person(NI, 218, 197, 1.05, arm="point", flip=True) + person("liuxiaolu", 282, 197, 1.05, arm="point", mood="happy") + at("提前", 180, 42, 30) + at("精彩")


def h4_18_p1():
    """这是关于熊猫的书。"""
    bk = rect(178, 34, 116, 112, INDIGO, 4, 2.4) + rect(188, 34, 5, 112, "#224578", 0, .01) + sign("熊猫", 240, 62, 27, WHITE) + unseen(lambda: panda(240, 142, 1.0))
    return room("#EDE6DC", "#D2C4B0") + window(20, 14, 58, 56) + bk + person("aina", 108, 197, 1.2, arm="point", mood="laugh")


def h4_18_p2():
    """这是关于中国菜的视频。"""
    tv = rect(134, 14, 160, 104, INK, 6) + rect(142, 22, 144, 88, "#FBEEDC", 2, 1) + unseen(lambda: chef(178, 124, s=.74, arm="point", mood="happy", bust=True)) + rect(142, 98, 144, 12, WOOD_D, 0, 1) + wd("饺子", 230, 98, 40)
    return room("#E3E1EC", "#CFC4C0") + tv + rect(170, 128, 88, 24, WOOD_D, 2) + person("suhaimi", 76, 197, 1.2, arm="point", mood="laugh") + person("mom", 326, 197, 1.05, mood="happy") + circ(270, 38, 9, SEAL, 1.4) + path("M267 33L275 38L267 43Z", WHITE, .8)


def h4_18_p3():
    """这是关于大海的小说。"""
    bk = rect(200, 22, 112, 126, SKYW, 4, 2.4) + rect(200, 100, 112, 48, WATER, 0, 1.6) + line("M212 116q8 -7 16 0t16 0t16 0t16 0M222 132q8 -7 16 0t16 0t16 0", 2.4, WHITE) + sign("大海", 256, 58, 30, INDIGO) + sign("小说", 256, 82, 17, INK) + path("M236 100H276L268 110H244Z", SEAL, 1.6) + path("M256 88V99M256 88L268 98H256Z", WHITE, 1.4)
    return room("#EDE6DC", "#D2C4B0") + window(20, 14, 58, 56, "night") + bk + person("wangdan", 124, 197, 1.2, arm="point", mood="happy") + at("小说", 256, 84, 60, 68) + at("作家 作者")


# ---------------------------------------------------------------- 19 Perpanjang izin tinggal
def _hall(t="大厅"):
    return room("#EAEFF3", "#D3D2CC") + rect(14, 10, 80, 34, INDIGO, 3) + sign(t, 54, 36, 25)


def _pol(arm="down", mood="talk"):
    return officer(76, 208, 1.12, arm=arm, mood=mood, bust=True) + counter(4, 150, 154)


def h4_19_1():
    """申请签证请先给我看护照和学校的证明。 / 这是我的护照、学校的证明和住的地方的表。"""
    docs = panel(118, 8, 152, 74, wc("护照", 144, 44, 36) + paper(192, 45, 38, 52, "证明", 3) + paper(242, 45, 38, 52, "表", 3))
    return _hall() + docs + _pol("point") + person(NI, 216, 197, 1.05, arm="point", flip=True) + person("aina", 302, 197, 1.05, mood="smile") + at("签证", 144, 44, 28, 32) + at("证明", 192, 45, 26, 32) + at("表", 242, 45, 26, 32) + at("申请") + at("文件 证件 资料", 194, 45, 80, 38)


def h4_19_2():
    """你住的地方的表是上个月搬家以前的旧地址。 / 手机里有最新的表，我现在去打印一份。"""
    old = panel(108, 8, 110, 78, wc("房子", 134, 48, 38) + cross(134, 50, 11) + arrow("M156 46H172M164 38L173 46L164 54", 3.6) + wc("家", 194, 46, 38))
    return _hall() + old + _pol(mood="worry") + person(NI, 236, 197, 1.12, arm="point") + big_phone(296, 96, 54, sign("新", 296, 84, 20, SEAL) + line("M278 96H314M278 106H308M278 116H314", 2, GREY)) + at("地址", 164, 48, 58, 32) + at("打印")


def h4_19_3():
    """大厅右边就有打印机。你这次想多留一年还是半年？ / 我想多留一年，学校的证明上写的是明年七月毕业。"""
    pr = rect(272, 112, 74, 40, GREY_L, 4, 2) + rect(286, 84, 46, 30, WHITE, 1, 1.8) + line("M294 92H324M294 100H318", 1.8, GREY) + rect(284, 126, 50, 7, INK, 1, 1) + rect(288, 132, 42, 22, WHITE, 1, 1.6) + line("M296 140H322", 1.8, GREY) + circ(336, 120, 2.6, JADE, .8)
    return _hall() + arrow("M104 27H132M120 15L133 27L120 39", 6) + table(262, 356, 154) + pr + _pol("point") + person(NI, 214, 197, 1.05, arm="wave") + say(230, 42, 112, 54, 216, 92, sign("一年", 210, 50, 22, SEAL) + day(260, 42, "七月", 40, 38)) + at("打印机", 309, 120, 48, 40) + at("大厅", 54, 27, 46, 22) + at("留")


def h4_19_4():
    """要等七个工作日，护照会放在我们这儿。这张纸请收好，否则就拿不了护照。 / 我可以坐高铁和住酒店吗？"""
    return _hall() + _pol("point") + paper(140, 120, 34, 40, "日期", 3) + day(130, 36, "七天", 48, 46, on=True) + person(NI, 216, 197, 1.05, arm="point", flip=True) + person("aina", 310, 197, 1.05, mood="happy") + say(256, 42, 130, 56, 226, 92, wc("火车", 226, 42, 44) + wc("宾馆", 266, 42, 40) + sign("？", 302, 52, 24, SEAL)) + at("日期", 140, 120, 28, 30) + at("允许 否则")


def _foreign():
    return room("#EDF0EA") + board(16, 12, 92, 52, "留学生", 24)


def h4_19_5():
    """你是来问签证的吧？ / 我的签证只能用到下个月，请问要准备什么？"""
    p = rect(-24, -30, 48, 60, "#7E2E1B", 3, 2) + rect(-19, -25, 38, 50, WHITE, 2, 1.2) + sign("签证", 0, -7, 17, INK) + line("M-13 4H13M-13 13H7", 2, GREY)
    return _foreign() + tr(p, 180, 48, 1.0) + day(238, 46, "下月", 46, 46, on=True) + person("teacher", 80, 208, 1.12, mood="talk", arm="point", bust=True) + counter(6, 158, 154) + person(NI, 238, 197, 1.05, arm="wave") + person("aina", 316, 197, 1.05, mood="smile") + at("师生", 160, 130, 130, 56) + at("研究生")


def h4_19_6():
    """先带护照和两张照片来，我们给你开学校的证明。 / 照片我带来了，请问证明什么时候能拿到？"""
    ph = lambda x: rect(x - 15, 26, 30, 38, SKYW, 1, 1.8) + circ(x, 41, 7, "#E7BE98", 1.3) + path(f"M{x - 12} 64Q{x - 12} 52 {x} 52Q{x + 12} 52 {x + 12} 64Z", JADE, 1.3)
    return _foreign() + panel(122, 10, 126, 70, wc("护照", 148, 45, 34) + ph(188) + ph(226)) + person("teacher", 80, 208, 1.12, mood="happy", arm="point", bust=True) + counter(6, 158, 154) + paper(134, 130, 34, 44, "证明", 3) + person(NI, 250, 197, 1.12, arm="point", flip=True)


def h4_19_7():
    """三天以后就能拿到。你一个人去办吗？ / 我的朋友艾娜去年办过，她说陪我一起去。"""
    return _foreign() + day(144, 38, "三天", 46, 46) + arrow("M174 38H194M183 28L195 38L183 48", 4.4) + paper(222, 40, 40, 54, "证明", 3) + person("teacher", 80, 208, 1.12, mood="talk", bust=True) + counter(6, 158, 154) + person(NI, 220, 197, 1.05, arm="point") + person("aina", 288, 197, 1.12, arm="wave", mood="laugh") + at("陪", 254, 136, 76, 62)


def h4_19_8():
    """你住的地方的表也要带上，别忘了，好吗？ / 我记住了，到时候和护照一起带去。"""
    bag = path("M-34 -52H34L38 0H-38Z", INDIGO, 2.2) + path("M-16 -52Q-16 -68 0 -68Q16 -68 16 -52", "none", 3)
    return _foreign() + person("teacher", 80, 208, 1.12, mood="happy", arm="wave", bust=True) + counter(6, 158, 154) + person(NI, 214, 197, 1.12, arm="point") + paper(278, 96, 30, 44, "表", 2) + tr(wc("护照", 0, 0, 40), 306, 98) + paper(326, 100, 26, 40, "", 3) + tr(bag, 302, 170, 1.0) + TICK(302, 146, 1.4)


def h4_19_p1():
    """快跑，否则迟到了！"""
    return outside(SUNNY, "#E3DACB") + building(236, 150, 114, 112, "学校", "#F3E3C9", SEAL) + clock(166, 44, 26, 7, 57) + runner("suhaimi", 92, 197, 1.2, "worry") + runner("aina", 186, 197, 1.05, "worry")


def h4_19_p2():
    """带上伞，否则会感冒。"""
    return room("#EDE6DC", "#CFC4B2") + rect(234, 24, 92, 128, WOOD_D, 2) + area(242, 32, 76, 120, "#C6CFD7") + drops(250, 40, 316, 140, 18) + person("mom", 84, 197, 1.2, arm="point", mood="talk") + wd("伞", 150, 132, 56) + person("boy", 210, 197, 1.5, arm="point", flip=True, mood="happy") + say(116, 40, 74, 50, 92, 82, wc("感冒", 116, 40, 40))


def h4_19_p3():
    """快吃，否则菜就冷了。"""
    steam = "".join(line(f"M{x} 108q5 -7 0 -14", 2.4, GREY) for x in (230, 246, 262))
    return room("#FBEEDC", "#E0CBA8") + lantern(46) + person("gma", 96, 208, 1.2, arm="point", mood="talk", bust=True) + person("wangdan", 186, 208, 1.2, arm="phone", mood="smile", bust=True) + handset(197, 105) + table(40, 336, 154) + wd("鱼", 246, 154, 56) + wd("米饭", 298, 154, 32) + steam + flake6(306, 60)


def flake6(cx, cy, r=17):
    return line("".join(f"M{cx + r * math.cos(a):.1f} {cy + r * math.sin(a):.1f}L{cx - r * math.cos(a):.1f} {cy - r * math.sin(a):.1f}" for a in (0, math.pi / 3, 2 * math.pi / 3)), 4, WATER) + "".join(circ(cx + r * math.cos(a), cy + r * math.sin(a), 3.2, WATER, 1) for a in (i * math.pi / 3 for i in range(6)))


# ---------------------------------------------------------------- 20 Laptop kerja
def _store(ads=True):
    return room("#EAF0F5", "#D0D3D8") + rect(14, 10, 80, 34, INDIGO, 3) + sign("电脑", 54, 36, 25) + (rect(110, 62, 240, 6, WOOD_D, 1) + laptop(150, 62, 54) + laptop(230, 62, 54) + laptop(310, 62, 54) if ads else "")


def h4_20_1():
    """您买笔记本电脑主要是用来办公，还是看视频、玩游戏？ / 主要用来办公，希望轻一点。"""
    vid = path("M-7 -9L9 0L-7 9Z", SEAL, 1.4)
    return _store() + desk("clerk", 74, (4, 150), mood="talk", arm="point") + person(NI, 238, 197, 1.05, arm="wave") + tr(vid, 230, 41) + line("M136 38H164M136 46H156", 2, GREY) + pick(114, 18, 72, 50) + tr(rect(-14, -8, 28, 16, INK, 7, 1) + dot(-7, 0, 2.6, WHITE) + dot(7, 0, 2.6, SEAL), 310, 41) + laptop(306, 122, 60) + "".join(line(f"M{x} 146V132M{x - 5} 137L{x} 131L{x + 5} 137", 2.6, JADE) for x in (292, 306, 320)) \
        + at("办公 用来", 150, 42, 42, 30) + at("轻", 306, 116, 40, 34) + at("牌子", 54, 27, 46, 22)


def h4_20_2():
    """这台只有一点三公斤。您想花六千块左右，选16G还是32G的？ / 我更想选32G，用起来更快。"""
    two = laptop(186, 82, 74, sign("16G", 186, 61, 19, INK)) + laptop(296, 82, 74, sign("32G", 296, 61, 19, SEAL)) + pick(248, 22, 96, 68)
    return _store(False) + two + desk("clerk", 74, (4, 150), mood="talk", arm="point") + tag("六千", 122, 36, 17) + person(NI, 226, 197, 1.05, arm="wave") + tag("1.3公斤", 298, 116, 17) + at("适合", 296, 56, 52, 38) + at("区别 相比", 240, 56, 108, 40) + at("数字", 306, 116, 40, 20) + at("左右") + at("台", own=True)


def h4_20_3():
    """您每天看电脑的时间长吗？这台对眼睛比较好。 / 我就选对眼睛好的这台吧，在咖啡店里用也不会太累眼睛。"""
    eye = path("M-24 0Q0 -22 24 0Q0 22 -24 0Z", WHITE, 2.2) + circ(0, 0, 9, INDIGO, 1.6) + circ(0, 0, 4, INK, .5)
    return _store(False) + panel(118, 10, 104, 62, tr(eye, 154, 41) + TICK(194, 44, 1.2)) + desk("clerk", 74, (4, 150), mood="happy", arm="point") + laptop(124, 154, 50) + person(NI, 224, 197, 1.05, arm="point") + say(288, 44, 120, 64, 236, 96, laptop(268, 66, 48) + wc("咖啡", 318, 46, 36)) + at("尤其")


def h4_20_4():
    """买送一年免费修理和一个电脑包，您要不要现在开机检查一下？ / 麻烦现在开机检查一下。"""
    gift = panel(114, 8, 136, 74, wrench(144, 46, .9) + sign("免费", 212, 34, 20, SEAL) + tr(rect(-22, -13, 44, 30, "#3A3432", 4, 1.6) + path("M-9 -13Q-9 -22 0 -22Q9 -22 9 -13", "none", 2.6), 212, 58, .8))
    return _store(False) + gift + desk("clerk", 74, (4, 176), mood="happy", arm="point") + laptop(144, 154, 58, TICK(140, 128, .9)) + person(NI, 246, 197, 1.12, arm="wave") + paper(312, 60, 44, 62, "公司", 4) + at("修理", 144, 46, 28, 32) + at("免费", 212, 27, 28, 18)


def h4_20_5():
    """电脑选好了吗？你选的是哪一台？ / 我选了一点三公斤的那台，很轻，方便带出门。"""
    return office() + boss(74, 208, mood="talk", arm="point", bust=True) + table(6, 162, 154) + person(NI, 206, 197, 1.12, arm="point") + laptop(268, 112, 58) + tag("1.3公斤", 268, 132, 16)


def h4_20_6():
    """价格怎么样？比我们说好的贵吗？ / 没有贵，六千块左右，还送一年免费修理。"""
    return office() + boss(74, 208, mood="talk", bust=True) + table(6, 162, 154) + laptop(132, 154, 46) + say(130, 42, 78, 52, 88, 94, wc("钱", 118, 42, 36) + sign("？", 152, 52, 24, SEAL)) + person(NI, 236, 197, 1.12, arm="wave") + say(242, 42, 136, 58, 238, 92, tag("六千", 208, 42, 18) + TICK(244, 44, .9) + wrench(284, 44, .7))


def h4_20_7():
    """为什么选32G的？16G不够用吗？ / 电脑要用四五年，32G以后用起来更快，不用再换。"""
    fast = laptop(172, 72, 58, sign("32G", 172, 55, 14, SEAL)) + line("M132 44H112M132 54H104M132 64H116", 3, GREY)
    return office() + fast + boss(74, 208, mood="talk", bust=True) + table(6, 162, 154) + person(NI, 236, 197, 1.12, arm="point") + sign("五年", 246, 72, 26, INDIGO) + arrow("M212 32H278M266 22L279 32L266 42", 4.6) + at("速度 加快", 160, 50, 66, 32)


def h4_20_8():
    """票带回来了吗？ / 我一会儿就把票交给您。 / 下午就可以开始用新电脑了！"""
    return office() + clock(126, 42, 24, 2) + boss(86, 208, mood="happy", arm="point", bust=True) + table(6, 162, 154) + paper(158, 110, 36, 48, "公司", 3) + person(NI, 232, 197, 1.12, arm="point", flip=True) + person("liuxiaolu", 306, 197, 1.05, arm="wave", mood="happy")


def h4_20_p1():
    """他吃了三分之一。"""
    c = lambda a: (180 + 52 * math.cos(a), 78 + 52 * math.sin(a))
    x0, y0 = c(-math.pi / 2)
    x1, y1 = c(math.pi / 6)
    pie = circ(180, 78, 60, WHITE, 2) + path(f"M180 78L{x1:.1f} {y1:.1f}A52 52 0 1 1 {x0:.1f} {y0:.1f}Z", PINK, 2.2) + line(f"M180 78L{c(5 * math.pi / 6)[0]:.1f} {c(5 * math.pi / 6)[1]:.1f}", 2.2) + "".join(circ(180 + 40 * math.cos(a), 78 + 40 * math.sin(a), 5, SEAL, 1.2) for a in (math.pi / 2, 7 * math.pi / 6 + .1))
    return room("#F9E9E4", "#E0C3B2") + pie + person("suhaimi", 78, 197, 1.2, arm="eat", mood="laugh") + huhu(290, 194, 1.6)


def h4_20_p2():
    """便宜百分之五十。"""
    return room("#F4EEE4", "#D9CCB8") + rect(104, 8, 152, 48, SEAL, 5) + sign("-50%", 180, 44, 34, WHITE) + shirt(180, 106, 1.4, INDIGO) + tag("200", 256, 92, 18) + line("M238 92H274", 3, SEAL) + tag("100", 256, 122, 22) + person("mom", 92, 197, 1.2, arm="cheer", mood="laugh")


def h4_20_p3():
    """她的书是我的两倍。"""
    cols = (SEAL, INDIGO, JADE, OCHRE, PURPLE, ORANGE)
    pile = lambda x, n: "".join(rect(x + (i * 7 % 5) - 2, 152 - (i + 1) * 16, 62, 16, cols[i % 6], 2, 1.8) for i in range(n))
    return room("#EDE6DC", "#D2C4B0") + table(112, 252, 152) + pile(118, 3) + pile(186, 6) + person("wangdan", 64, 197, 1.2, mood="smile", arm="wave") + person("aina", 302, 197, 1.2, arm="point", mood="laugh", flip=True) + sign("3", 149, 92, 26, INK) + sign("6", 217, 44, 26, SEAL) + at("数量", 183, 92, 78, 66)
