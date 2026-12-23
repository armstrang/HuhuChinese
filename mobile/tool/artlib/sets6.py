"""What HSK 6 draws with: everything of sets5.py, the pieces HSK 5 made for one chapter that others need too, and new ones
(electric cars, data and privacy, contracts, stages, farms)."""

from .sets5 import *  # noqa: F401,F403
from .panels_h5a import noise, ac, site, round_table  # noqa: F401
from .panels_h5b import cert, sweater, lesson, lamp, appliance, brush, _live as live, _sofa as sofa  # noqa: F401
from .panels_h5c import lens, horn, jar, battery, bin_, painter  # noqa: F401
from .panels_h5d import scales, hammer, flag, bang, cup, light_ as light  # noqa: F401
from .panels_h3d import old_house, boat  # noqa: F401

OFF_W, OFF_F = "#E8EEF2", "#CFC9C0"


def ni(x=238, arm="wave", **k):
    """你 on the right"""
    return person(NI, x, 197, k.pop("s", 1.12), arm=arm, **k)


def left(k, x=84, arm="point", mood="talk", **kw):
    """the other person, on the left"""
    return person(k, x, 197, kw.pop("s", 1.12), arm=arm, mood=mood, **kw)


def bub(body, cx=238, w=160, tx=242, h=66, cy=44):
    """what someone means: a drawing in their bubble"""
    return say(cx, cy, w, h, tx, 94, body)


def ar(x, y=44, c=None, d=1):
    """a small arrow, 22 wide, from x"""
    a = arrow(f"M{x} {y}h{19 * d}M{x + 11 * d} {y - 9}l{10 * d} 9l{-10 * d} 9", 4.4)
    return a


def bar(x, y0=16, y1=74):
    return line(f"M{x} {y0}V{y1}", 1.3, GREY)


def sun_window(x=16, kind="day"):
    return window(x, 14, 60, 56, kind)


def plain(wall=OFF_W, floor=OFF_F, win="day"):
    return room(wall, floor) + (window(16, 14, 60, 56, win) if win else "")


def lock(cx, cy, s=1.0, open_=False, c=SUN):
    return tr(path("M-7 -2V-9A7 7 0 0 1 7 -9V-2" if not open_ else "M-7 -2V-10A7 7 0 0 1 6 -13", "none", 3.4) + rect(-11, -3, 22, 17, c, 3, 1.8) + dot(0, 4, 2.2) + line("M0 4V9", 2), cx, cy, s)


def shield(cx, cy, s=1.0, c=JADE, tick=True):
    return tr(path("M0 -22L18 -15V0Q17 15 0 23Q-17 15 -18 0V-15Z", c, 2) + (line("M-8 0L-2 7L9 -7", 4, WHITE) if tick else ""), cx, cy, s)


def recycle(cx, cy, s=1.0, c=JADE):
    one = line("M-9 -9L0 -20L9 -9", 6) + line("M-9 -9L0 -20L9 -9", 3.6, c) + path("M4 -8L14 -8L12 -18Z", c, 1.4)
    return tr("".join(tr(one, 0, 0, 1, rot=a) for a in (0, 120, 240)), cx, cy, s)


def factory(cx, base, s=1.0, smoke=True):
    return tr(rect(14, -52, 10, 34, "#B9A898", 1, 1.8) + path("M-30 0V-24L-14 -34V-24L2 -34V-24L18 -34V0Z", "#C9BFB0", 2) + "".join(rect(-24 + i * 14, -16, 8, 8, SUN, 1, 1.2) for i in range(3)) + (cloud(24, -60, .42, GREY_L) if smoke else ""), cx, base, s)


def charger(cx, base, s=1.0):
    """a charging post"""
    return tr(rect(-11, -52, 22, 52, WHITE, 4, 2) + rect(-7, -47, 14, 12, SKYW, 1, 1.2) + bolt(0, -22, .55) + line("M11 -26Q22 -24 20 -8Q20 2 28 -2", 2.8, JADE), cx, base, s)


def pump(cx, base, s=1.0):
    """a petrol pump"""
    return tr(rect(-12, -50, 24, 50, SEAL, 3, 2) + rect(-8, -45, 16, 13, WHITE, 1, 1.2) + line("M12 -36H20V-10Q20 -4 15 -4", 2.8) + path("M0 -26Q7 -17 0 -12Q-7 -17 0 -26Z", INK, .8), cx, base, s)


def ecar(cx, base, w=110, c=JADE, ev=True):
    """a private car, its nose to the right"""
    return tr(path("M-38 -34L-22 -58Q-19 -62 -13 -62H14Q21 -62 26 -57L44 -34Z", "#DCE8F2", 2) + line("M2 -61V-35", 2.2) + path("M-58 -10V-26Q-57 -34 -48 -35H42Q58 -33 60 -22V-10Z", c, 2) + circ(-34, -9, 10, INK, 1.6) + circ(-34, -9, 4, GREY_L, 1) + circ(36, -9, 10, INK, 1.6) + circ(36, -9, 4, GREY_L, 1) + rect(52, -27, 7, 6, SUN, 1, 1.2)
              + (bolt(-6, -22, .5) if ev else ""), cx, base, w / 118)


def ballot(cx, base, s=1.0):
    """a voting box"""
    return tr(rect(-20, -28, 40, 28, INDIGO, 2, 2) + rect(-23, -34, 46, 8, "#4B78AE", 2, 1.8) + line("M-10 -30H10", 3) + rect(-8, -50, 16, 18, WHITE, 1, 1.6) + TICK(0, -42, .45), cx, base, s)


def mic(cx, base, s=1.0):
    """a microphone on its stand"""
    return tr(line("M0 0V-22M-10 0H10", 2.8) + rect(-6, -44, 12, 24, INK, 6, 1) + line("M-5 -36H5M-5 -31H5", 1.2, GREY_L), cx, base, s)


def coins(cx, base, n=4, s=1.0):
    """a stack of coins"""
    return tr("".join(ell(0, -4 - i * 6, 11, 4.6, SUN, 1.5) for i in range(n)), cx, base, s)


def moneybag(cx, base, s=1.0, t="钱"):
    return tr(path("M-7 -30Q-24 -14 -20 -4Q-17 0 0 0Q17 0 20 -4Q24 -14 7 -30Z", OCHRE, 2) + path("M-8 -30L-11 -39Q0 -34 11 -39L8 -30Z", OCHRE, 1.8) + line("M-8 -30H8", 3, SEAL) + sign(t, 0, -8, 15, INK), cx, base, s)


def puzzle(cx, cy, s=1.0, c=INDIGO):
    return tr(path("M-14 -14H-4Q-7 -23 0 -23Q7 -23 4 -14H14V-4Q23 -7 23 0Q23 7 14 4V14H-14Z", c, 2), cx, cy, s)


def steps(cx, base, w=60, h=40, n=4, c=SUN):
    k = w / n
    return "".join(rect(cx - w / 2 + i * k, base - h * (i + 1) / n, k, h * (i + 1) / n, c, 1, 1.5) for i in range(n))


def doc(cx, cy, t, w=48, h=60, c=WHITE, seal=False):
    """a paper with its name; seal = signed"""
    return paper(cx, cy, w, h, t, 3, fill=c) + (circ(cx + w * .26, cy + h * .33, 6, SEAL, 1.2) if seal else "")


def chatbox(cx, cy, s=1.0, c="#CFE8D6"):
    return tr(rect(-17, -12, 34, 22, c, 6, 1.8) + path("M-8 9L-10 18L2 9", c, 1.8) + line("M-10 -4H10M-10 3H4", 2, GREY), cx, cy, s)


def two_chat(cx, cy, s=1.0):
    return tr(chatbox(-14, -6, .9, SKYW) + tr(chatbox(0, 0, .9), 14, 8, flip=True), cx, cy, s)


def plant(cx, base, s=1.0):
    return tr(line("M0 -12V-34", 3, JADE) + ell(-8, -28, 8, 4.4, JADE, 1.5) + ell(8, -36, 8, 4.4, JADE, 1.5) + path("M-11 -14H11L8 0H-8Z", SEAL, 1.8), cx, base, s)


def mount(cx, base, s=1.0, c="#A9C79B"):
    return tr(path("M-60 0L-18 -58L2 -30L18 -48L60 0Z", c, 2) + path("M-18 -58L-28 -44L-19 -48L-10 -44Z", WHITE, 1.4), cx, base, s)


def stage(t="", c=SEAL, wall="#EFE6EE", floor="#C9A57A"):
    """a stage with its curtain and a banner"""
    cur = "".join(path(f"M{x} 0H{x + 16}Q{x + 12} 80 {x + 16} 150H{x}Z", c, 1.6) for x in (-2, 12)) + "".join(path(f"M{x} 0H{x + 16}V150H{x}Q{x + 4} 80 {x} 0Z", c, 1.6) for x in (332, 346))
    return room(wall, floor) + cur + (rect(180 - len(t) * 13 - 10, 8, len(t) * 26 + 20, 34, c, 3) + sign(t, 180, 33.5, 23) if t else "")


def tv(x, base, w, body, t=""):
    """a television with what it shows"""
    h = w * .6
    return rect(x - w / 2, base - h, w, h, INK, 4) + rect(x - w / 2 + 5, base - h + 5, w - 10, h - 10, SKYW, 2, 1) + body + (rect(x - w / 2 + 5, base - 21, w - 10, 16, SEAL, 0, .8) + sign(t, x, base - 8.6, 12) if t else "")
