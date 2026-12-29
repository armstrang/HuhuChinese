"""The people, rooms and things the story pictures share, by kind. A piece more than one chapter needs lives here; one that
only its own chapter draws stays in the chapter file. (cx, cy) = the middle, base = the y it stands on, s = scale."""

import math

from ..ink import *  # noqa: F401,F403
from ..cast import person, huhu
from .base import *  # noqa: F401,F403
from .stagekit import *  # noqa: F401,F403


# ---------------------------------------------------------------- colours and ready-made pieces
SUNNY = "#D9EAF5"
HUNDRED, TWENTY = "#EFA9A0", "#E9CF8F"
BALL = circ(0, 0, 17, WHITE) + path("M0 -9L9 -2L5 8H-5L-9 -2Z", INK, 1) + line("M0 -9V-17M9 -2L16 -5M5 8L10 15M-5 8L-10 15M-9 -2L-16 -5", 1.6)
TICK = lambda x, y, s=1.0: line(f"M{x} {y}l{7 * s:g} {8 * s:g}l{13 * s:g} {-17 * s:g}", 5 * s, JADE)
GREEN = "#4E9A66"
BLK = BLACK = "#3A3432"
BLUE = "#3E6FA8"
SM = "shiyou-m"
OFF_W, OFF_F = "#E8EEF2", "#CFC9C0"


# ---------------------------------------------------------------- people
def sell(text="火车站", mood="talk", arm="down"):
    return room("#F1ECE4", "#DAD2C6") + wicket(text) + person("clerk", 96, 208, 1.12, arm=arm, mood=mood, bust=True) + counter(8, 184, 152)


def singer(k, x, s, flip=False):
    return person(k, x, 197, s, arm="hold", mood="happy", flip=flip) + line(f"M{x} {197 - 50 * s:.0f}V{197 - 68 * s:.0f}", 4.6) + \
        circ(x, 197 - 71 * s, 5.4 * s, GREY, 1.8)


def lying(k, x, y, mood="sleep", s=1.0):
    return tr(person(k, 0, 0, 1.0, mood=mood, bust=True), x + 134, y - 41, s, rot=-90)


def held(k, x, s=1.12, flip=False):
    """a phone in the raised hand of someone at x"""
    return handset(x + (-1 if flip else 1) * 12 * s - 3.5, 197 - 84 * s - 6)


def examined(x=214, mood="smile"):
    """你 on the patient's chair"""
    return person(NI, x, 200, 1.12, legs="sit") + rect(x - 32, 182, 64, 8, INDIGO, 3) + line(f"M{x - 24} 190V202M{x + 24} 190V202", 3.4)


def cap(x, y, s):
    """the courier's cap"""
    return tr(path("M-13 -89Q-13 -103 0 -103Q13 -103 13 -89Z", JADE, 1.8) + path("M4 -90H22Q22 -86 14 -86H4Z", JADE, 1.8), x, y, s)


def courier(x, y=197, s=1.12, **k):
    return person("man", x, y, s, **k) + cap(x, y, s)


def operator(cx=282, mood="talk"):
    s = 1.12
    hd = line(f"M{cx - 14} {208 - 86 * s:.0f}Q{cx - 14} {208 - 104 * s:.0f} {cx} {208 - 104 * s:.0f}Q{cx + 14} {208 - 104 * s:.0f} {cx + 14} {208 - 86 * s:.0f}", 3) + rect(cx - 18, 106, 7, 13, INK, 3, 1) + rect(cx + 11, 106, 7, 13, INK, 3, 1)
    return person("woman", cx, 208, s, mood=mood, bust=True) + hd + table(214, 352, 156) + wd("电脑", 330, 157, 42)


def apron(cx, cy, s=1.0, fill=WHITE):
    return tr(path("M-8 -26Q0 -34 8 -26", "none", 2) + path("M-9 -26H9L12 -10H18V24H-18V-10H-12Z", fill, 1.8) + rect(-9, 0, 18, 11, "none", 2, 1.3), cx, cy, s)


def folk(x, y, s=1.0, c=INDIGO):
    return tr(circ(0, -13, 6, c, 1.4) + path("M-9 6Q-9 -5 0 -5Q9 -5 9 6Z", c, 1.4), x, y, s)


def chef(x, y=197, s=1.12, **k):
    """the cooking teacher: apron and a tall hat"""
    hat = path("M-11 -96L-13 -108Q-20 -116 -10 -121Q-4 -127 0 -122Q6 -127 11 -121Q20 -116 13 -108L11 -96Z", WHITE, 1.8)
    return person("waiter", x, y, s, **k) + tr(hat, x, y, s)


def night_bed(cx, cy, w=70, k=NI):
    """someone asleep, for a bubble"""
    b, over = bed(0, 80, 176, PURPLE)
    s = w / 176
    return unseen(lambda: tr(b + lying(k, 0, 80) + over, cx - w / 2, cy - 40 * s, s))


def runner(k, x, y, s=1.0, mood="happy"):
    return line(f"M{x - 34 * s:.0f} {y - 60 * s:.0f}h-14M{x - 32 * s:.0f} {y - 44 * s:.0f}h-20M{x - 34 * s:.0f} {y - 28 * s:.0f}h-12", 2.4, GREY) + person(k, x, y, s, arm="point", legs="walk", mood=mood)


def desk(k, x=76, w=(6, 158), y=154, **kw):
    """someone behind a counter"""
    return person(k, x, 208, 1.12, bust=True, **kw) + counter(w[0], w[1], y)


def headset(cx, s=1.12, y=208):
    t = lambda v: y - v * s
    return line(f"M{cx - 14} {t(86):.0f}Q{cx - 14} {t(104):.0f} {cx} {t(104):.0f}Q{cx + 14} {t(104):.0f} {cx + 14} {t(86):.0f}", 3) + rect(cx - 18, t(92), 7, 13, INK, 3, 1) + rect(cx + 11, t(92), 7, 13, INK, 3, 1)


def lady_doctor(x, y=197, s=1.12, **k):
    """a doctor: the white coat over her own clothes"""
    return person("woman", x, y, s, **k) + tr(path("M-17 -72L-18 -36H-4L-2 -66L-8 -73ZM17 -72L18 -36H4L2 -66L8 -73Z", WHITE, 1.6) + rect(6, -56, 8, 8, WHITE, 1, 1.2), x, y, s * .95)


def officer(x, y=197, s=1.12, **k):
    return person("man", x, y, s, **k) + tr(path("M-14 -91Q-15 -104 0 -105Q15 -104 14 -91Z", INDIGO, 1.8) + path("M-14 -92H14Q14 -87 0 -87Q-14 -87 -14 -92Z", INK, 1.4) + circ(0, -97, 2.6, SUN, 1), x, y, s)


def boss(x, y=197, s=1.12, **k):
    return person("zhengximo", x, y, s, **k)


def svc(x0=200):
    return area(x0, -4, 370 - x0, 154, "#FBF0DC") + area(x0, 150, 370 - x0, 60, "#DDCBAA") + line(f"M{x0} 150H360", 1.6)


def tired(k, x, y=208, s=1.12):
    """asleep on the feet over the desk"""
    return person(k, x, y, s, mood="worry", bust=True)


def ni(x=238, arm="wave", **k):
    """你 on the right"""
    return person(NI, x, 197, k.pop("s", 1.12), arm=arm, **k)


def left(k, x=84, arm="point", mood="talk", **kw):
    """the other person, on the left"""
    return person(k, x, 197, kw.pop("s", 1.12), arm=arm, mood=mood, **kw)


# ---------------------------------------------------------------- rooms, streets and halves of a picture
def halves(a, b, x=180):
    """two places at once (a phone call): a on the left, b on the right"""
    return a + area(x, -4, PW - x + 4, 210, WHITE) + b + line(f"M{x} -4V204", 5, WHITE) + line(f"M{x - 3} -4V204M{x + 3} -4V204", 1.4)


def rail(x0, x1, y=34):
    return line(f"M{x0} {y}H{x1}M{x0 + 6} {y}V152M{x1 - 6} {y}V152", 4, WOOD_D)


def bed(x, y, w=200, fill=INDIGO):
    """a bed, its pillow on the left; returns (behind, over the sleeper)"""
    return (rect(x, y - 62, 14, 62, WOOD_D, 4) + rect(x + w - 6, y - 44, 12, 44, WOOD_D, 4) + rect(x + 10, y - 38, w - 12, 28, WHITE, 4)
            + ell(x + 46, y - 44, 30, 12, WHITE),
            path(f"M{x + 74} {y - 40}Q{x + 80} {y - 58} {x + 104} {y - 56}L{x + w - 20} {y - 52}Q{x + w - 8} {y - 50} {x + w - 8} {y - 10}H{x + 74}Z", fill))


def pharmacy(sg="药店", goods=True):
    shelf = rect(20, 92, 118, 6, WOOD_D, 1) + "".join(rect(26 + i * 18, 72 - (i % 2) * 5, 12, 20 + (i % 2) * 5, c, 2, 1.4) for i, c in
                                                     enumerate((JADE, WHITE, SEAL, SUN, INDIGO, WHITE)))
    return room("#E9F0EC", "#D7DDD6") + rect(30, 14, 92, 34, JADE, 3) + sign(sg, 76, 40, 25) + (shelf if goods else "")


def pool(x, y, w, h):
    return rect(x, y, w, h, WATER, 6) + "".join(line(f"M{x + 10 + (r % 2) * 10} {y + 14 + r * 14}q8 -6 16 0t16 0t16 0" + ("t16 0t16 0" if w > 120 else ""), 1.8, WHITE) for r in range(int((h - 10) // 14)))


def then(a, b, who):
    """first a, then b"""
    return room("#F6EBDD") + rect(14, 12, 134, 92, WHITE, 8) + a + rect(212, 12, 134, 92, WHITE, 8) + b + arrow("M156 58H200M188 44L202 58L188 72", 7) + who


def bedroom(x0, x1, y, fill=INDIGO):
    """a made hotel bed seen from the side"""
    return (rect(x0, y - 58, 12, 58, WOOD_D, 3) + rect(x0 + 8, y - 32, x1 - x0 - 8, 26, WHITE, 4) + ell(x0 + 32, y - 37, 20, 9, WHITE) + rect(x0 + 62, y - 36, x1 - x0 - 62, 28, fill, 4)
            + line(f"M{x0 + 16} {y - 6}V{y}M{x1 - 8} {y - 6}V{y}", 4))


def clinic(eye=True):
    return (room("#E8F0F2", "#D6DBDA") + rect(16, 14, 56, 34, WHITE, 3) + line("M44 20V42M33 31H55", 8, SEAL)
            + (rect(300, 26, 46, 70, WHITE, 2) + wc("牙", 323, 60, 30) if eye else ""))


def work(x0=-4, w=190):
    """你's office side of a phone call"""
    return area(x0, -4, w, 154, "#E8EEF2") + area(x0, 150, w, 60, "#CFC9C0") + line(f"M{x0} 150h{w}", 1.6)


def cosy(x0=180, w=190):
    return area(x0, -4, w, 154, "#F6EBDD") + area(x0, 150, w, 60, "#E6D3B5") + line(f"M{x0} 150h{w}", 1.6)


def meeting(cx, cy, s=1.0):
    """people round a table, the board behind them"""
    head = lambda x, c: circ(x, -8, 6, "#E7BE98", 1.6) + path(f"M{x - 9} 10Q{x - 9} -1 {x} -1Q{x + 9} -1 {x + 9} 10Z", c, 1.6)
    return tr(rect(-22, -32, 44, 20, WHITE, 2, 1.6) + line("M-15 -18L-4 -25L4 -20L15 -28", 2, SEAL) + head(-26, INDIGO) + head(0, SEAL) + head(26, JADE) + rect(-40, 8, 80, 8, WOOD, 3, 1.8), cx, cy, s)


def porch(x=20, w=78, y=150, num="", mat=True):
    """the flat's own front door"""
    return (rect(x, y - 122, w, 122, WOOD_D, 2) + rect(x + 7, y - 115, w - 14, 115, "#7E3B2A", 1) + rect(x + 15, y - 106, w - 30, 40, "#9A4B35", 1, 1.4) + dot(x + w - 16, y - 52, 3, SUN))


def office(fy=150):
    shelf = rect(300, 20, 48, 84, WOOD_D, 2) + "".join(rect(305 + i * 9.6, 26 + r * 40 + (i % 2) * 3, 8, 32 - (i % 2) * 3, c, 1, 1.2) for r in range(2) for i, c in
                                                     enumerate((INDIGO, WHITE, SEAL, JADE) if r else (WHITE, OCHRE, INDIGO, WHITE)))
    return room("#E8EEF2", "#CFC9C0", fy) + window(16, 14, 66, 56) + shelf


def skyline(x, y, s=1.0):
    return tr("".join(rect(a, -h, w, h, c, 1, 1.6) + "".join(rect(a + 4 + i * 8, -h + 6 + r * 10, 4, 5, SUN, 0, .6) for i in range(int((w - 4) // 8)) for r in range(int((h - 8) // 10))) for a, w, h, c in
                      ((0, 20, 40, INDIGO), (20, 24, 62, "#4A5F86"), (44, 18, 48, INDIGO), (62, 24, 74, "#4A5F86"), (86, 20, 36, INDIGO))), x, y, s)


def room_at_home(win="day"):
    """the flat 你 shares with a flatmate"""
    return room("#F6EBDD", "#E0CBA8") + (window(20, 14, 62, 58, win) if win else "")


def airport(sg="机场"):
    return room("#E7EEF4", "#D3D6DA") + rect(16, 12, 96, 34, INDIGO, 3) + sign(sg, 64, 38, 25)


def old_house(x, y, w, h, fill="#F6E3B8", lamp=True):
    """a house of the old street: a curved tile roof, red lanterns"""
    c = x + w / 2
    return (rect(x, y - h, w, h, fill, 1, 1.8) + path(f"M{x - 9} {y - h + 4}Q{x + 4} {y - h - 4} {x + 8} {y - h - 18}H{x + w - 8}Q{x + w - 4} {y - h - 4} {x + w + 9} {y - h + 4}Z", "#5E6A78", 1.8)
            + rect(c - 9, y - 30, 18, 30, "#7E3B2A", 1, 1.6) + rect(x + 6, y - h + 14, 13, 14, WHITE, 1, 1.2) + rect(x + w - 19, y - h + 14, 13, 14, WHITE, 1, 1.2)
            + (ell(x + 5, y - h + 40, 5, 6, SEAL, 1.4) + ell(x + w - 5, y - h + 40, 5, 6, SEAL, 1.4) if lamp else ""))


def old_street(x, y, s=1.0, n=3):
    return tr("".join(old_house(i * 62, 0, 50, 58 + (i % 2) * 14, ("#F6E3B8", "#F1EBDF", "#F3D9C3")[i % 3]) for i in range(n)), x, y, s)


def park():
    return outside(SUNNY, GRASS, 146) + tree(34, 148, 1.1) + tree(84, 146, .8) + tree(330, 148, 1.1) + sun(278, 30, 10) + rect(226, 126, 50, 6, WOOD, 1, 1.8) + rect(226, 112, 50, 6, WOOD, 1, 1.8) + line("M234 112V146M268 112V146", 2.6)


def bankhall():
    return room("#E9EEF2", "#D5D2CB") + rect(16, 10, 92, 34, INDIGO, 3) + sign("银行", 62, 36.5, 25)


def flat5(win="day"):
    return room("#F6EBDD", "#E0CBA8") + window(20, 14, 62, 58, win)


def party():
    return room("#F9E6DA", "#E0C3A2") + lantern(40) + lantern(320)


def old_town():
    return outside(SUNNY, "#E3DACB") + building(8, 150, 58, 88, "", "#F3E3C9", SEAL) + building(254, 150, 52, 100, "", "#E3ECF5", INDIGO) + building(306, 150, 54, 76, "", "#F3E3C9", JADE)


def round_table(cx, cy, r=36, me=2):
    """a dinner table from above, its door on the right: the host faces it, the first guest at the host's right hand"""
    s = circ(cx, cy, r * .62, "#F3DCC0", 2) + circ(cx, cy, r * .28, WHITE, 1.4)
    cols = (SEAL, SUN, "#6F8F78", GREY_L, GREY_L, GREY_L)
    for i, c in enumerate(cols):
        a = math.pi - i * math.pi / 3
        s += circ(cx + r * math.cos(a), cy + r * math.sin(a), 8.4, c, 1.8)
    return s


def night(x, w):
    return area(x, -4, w, 164, "#3E3A5E") + area(x, 156, w, 60, "#5A5273") + line(f"M{x} 156h{w}", 1.6)


def sofa(x=70, w=190):
    return rect(x + 8, 104, w - 16, 60, JADE, 12) + rect(x, 128, 22, 56, JADE, 9) + rect(x + w - 22, 128, 22, 56, JADE, 9)


def plain(wall=OFF_W, floor=OFF_F, win="day"):
    return room(wall, floor) + (window(16, 14, 60, 56, win) if win else "")


def factory(cx, base, s=1.0, smoke=True):
    return tr(rect(14, -52, 10, 34, "#B9A898", 1, 1.8) + path("M-30 0V-24L-14 -34V-24L2 -34V-24L18 -34V0Z", "#C9BFB0", 2) + "".join(rect(-24 + i * 14, -16, 8, 8, SUN, 1, 1.2) for i in range(3)) + (cloud(24, -60, .42, GREY_L) if smoke else ""), cx, base, s)


def mount(cx, base, s=1.0, c="#A9C79B"):
    return tr(path("M-60 0L-18 -58L2 -30L18 -48L60 0Z", c, 2) + path("M-18 -58L-28 -44L-19 -48L-10 -44Z", WHITE, 1.4), cx, base, s)


def stage(t="", c=SEAL, wall="#EFE6EE", floor="#C9A57A"):
    """a stage with its curtain and a banner"""
    cur = "".join(path(f"M{x} 0H{x + 16}Q{x + 12} 80 {x + 16} 150H{x}Z", c, 1.6) for x in (-2, 12)) + "".join(path(f"M{x} 0H{x + 16}V150H{x}Q{x + 4} 80 {x} 0Z", c, 1.6) for x in (332, 346))
    return room(wall, floor) + cur + (rect(180 - len(t) * 13 - 10, 8, len(t) * 26 + 20, 34, c, 3) + sign(t, 180, 33.5, 23) if t else "")


# ---------------------------------------------------------------- screens and phones
def ringing(x, y):
    return line(f"M{x} {y}q8 8 0 18M{x + 8} {y - 6}q12 14 0 30", 2.6, SEAL)


def handset(x, y):
    return rect(x, y, 7, 13, INK, 2, 1)


def screen(x, base, w, body="", s=1.0):
    """a computer seen from the side of the learner: what it shows is what we look at"""
    h = w * .64
    return (rect(x - w / 2, base - h - 12, w, h, INK, 4) + rect(x - w / 2 + 5, base - h - 7, w - 10, h - 10, WHITE, 2, 1) + body
            + rect(x - 5, base - 12, 10, 9, GREY, 0, 1.4) + rect(x - 18, base - 4, 36, 5, GREY, 2, 1.6))


def big_phone(cx, cy, w=56, body="", broken=False):
    h = w * 1.7
    s = rect(cx - w / 2, cy - h / 2, w, h, INK, 8) + rect(cx - w / 2 + 4, cy - h / 2 + 8, w - 8, h - 16, "#B9C3CC" if broken else "#DCE8F2", 2, 1) + body
    if broken:
        s += tr(line("M-8 -8L-22 -32M-8 -8L20 -34M-8 -8L22 6M-8 -8L6 34M-8 -8L-22 14M4 -22L16 -4M-18 2L-2 16", 1.8), cx, cy, w / 56)
    return s


def signal(cx, cy, s=1.0, n=3, bad=False):
    """phone reception: n of 4 bars"""
    b = "".join(rect(-18 + i * 10, 12 - (i + 1) * 7, 7, (i + 1) * 7, (SEAL if bad else JADE) if i < n else GREY_L, 1, 1.2) for i in range(4))
    return tr(b, cx, cy, s)


def chart(x, y, w, h, up=True):
    """a line that goes up (or down)"""
    a, b = (y + h - 10, y + 12) if up else (y + 12, y + h - 10)
    return panel(x, y, w, h) + line(f"M{x + 10} {y + 8}V{y + h - 6}H{x + w - 8}", 1.6) + arrow(f"M{x + 18} {a}L{x + w * .45:.0f} {(a + b) / 2 + (6 if up else -6):.0f}L{x + w - 16} {b}", 4)


def film(x, y, w, h, body, t=""):
    """a poster on the cinema wall"""
    return rect(x, y, w, h, INK, 3, 2) + rect(x + 5, y + 5, w - 10, h - 10, "#F3E3C9", 1, 1) + body + (rect(x + 5, y + h - 25, w - 10, 20, INK, 0, .01) + sign(t, x + w / 2, y + h - 9, 15, WHITE) if t else "")


def headphones(cx, cy, s=1.0):
    return tr(path("M-16 6V-2A16 16 0 0 1 16 -2V6", "none", 4) + rect(-20, 0, 9, 16, INK, 3, 1) + rect(11, 0, 9, 16, INK, 3, 1), cx, cy, s)


def speaker(cx, cy, s=1.0, off=False):
    b = path("M-12 -5H-5L4 -13V13L-5 5H-12Z", INK, 1.4)
    return tr(b + (line("M9 -7L20 7M20 -7L9 7", 3.4, SEAL) if off else line("M9 -6Q13 0 9 6M14 -10Q21 0 14 10", 2.6)), cx, cy, s)


def camera(cx, cy, s=1.0, off=False):
    return tr(rect(-16, -9, 21, 18, INK, 3, 1.4) + path("M7 -3L17 -9V9L7 3Z", INK, 1.4) + (line("M-18 13L18 -13", 5, WHITE) + line("M-18 13L18 -13", 3, SEAL) if off else ""), cx, cy, s)


def wifi(cx, cy, s=1.0, bad=False):
    p = "".join(f'<path d="M{-r} {-r * .5:.0f}Q0 {-r * 1.2:.0f} {r} {-r * .5:.0f}" fill="none" stroke="{INDIGO if not bad or r == 9 else GREY_L}" stroke-width="4.6" stroke-linecap="round"/>' for r in (9, 18, 27))
    return tr(p + circ(0, 3, 3.6, INDIGO, .8), cx, cy, s)


def qr(cx, cy, w=30):
    """a QR code: three finders and a few cells"""
    eye = lambda x, y: rect(x, y, 9, 9, INK, 0, .01) + rect(x + 1.6, y + 1.6, 5.8, 5.8, WHITE, 0, .01) + rect(x + 3, y + 3, 3, 3, INK, 0, .01)
    c = "".join(rect(-12 + i * 2.4, -12 + j * 2.4, 2.4, 2.4, INK, 0, .01) for i in range(10) for j in range(10) if (i * 5 + j * 3 + i * j) % 3 == 0 and not (i < 4 and j < 4 or i > 5 and j < 4 or i < 4 and j > 5))
    return tr(rect(-15, -15, 30, 30, WHITE, 2, 1.8) + c + eye(-12, -12) + eye(3, -12) + eye(-12, 3), cx, cy, w / 30)


def pie(cx, cy, r=22):
    a = 2 * math.pi / 3
    p = lambda t: (cx + r * math.sin(t), cy - r * math.cos(t))
    seg = lambda t0, t1, c: path(f"M{cx} {cy}L{p(t0)[0]:.1f} {p(t0)[1]:.1f}A{r} {r} 0 {1 if t1 - t0 > math.pi else 0} 1 {p(t1)[0]:.1f} {p(t1)[1]:.1f}Z", c, 1.8)
    return seg(0, a, SEAL) + seg(a, a * 1.8, SUN) + seg(a * 1.8, 2 * math.pi, INDIGO)


def columns(x, y, w, h, vals, cols=(INDIGO, JADE, SUN, SEAL, PURPLE, ORANGE)):
    """a bar chart standing on y"""
    k = w / len(vals)
    return line(f"M{x - 4} {y - h - 4}V{y}H{x + w + 4}", 1.8) + "".join(rect(x + i * k + k * .15, y - v * h, k * .7, v * h, cols[i % len(cols)], 1, 1.4) for i, v in enumerate(vals))


def smart(cx, cy, s=1.0):
    """the AI helper: a small round-headed robot"""
    return tr(line("M0 -19V-26", 2.4) + circ(0, -28, 3, SEAL, 1.2) + rect(-17, -19, 34, 26, WHITE, 8, 2) + circ(-7, -7, 3.4, INDIGO, 1) + circ(7, -7, 3.4, INDIGO, 1) + line("M-5 1Q0 4 5 1", 1.8) + rect(-11, 9, 22, 13, GREY_L, 4, 1.8), cx, cy, s)


def laptop(cx, base, w=70, body=""):
    """an open laptop; a small one is drawn to scale, else its frame would swallow the screen"""
    if w < 56 and not body:
        return tr(laptop(0, 0), cx, base, w / 70)
    h = w * .62
    return (rect(cx - w / 2 + 5, base - h - 6, w - 10, h, INK, 3, 1.8) + rect(cx - w / 2 + 9, base - h - 2, w - 18, h - 8, WHITE, 1, 1) + body
            + path(f"M{cx - w / 2 + 4} {base - 6}H{cx + w / 2 - 4}L{cx + w / 2 + 3} {base}H{cx - w / 2 - 3}Z", GREY, 1.6))


def site(x, base, w=84, badge=True):
    """the shop page the customer wants"""
    h = w * .64
    y = base - h - 7
    b = rect(x - w / 2 + 5, y, w - 10, 9, INDIGO, 0, .8) + "".join(rect(x - w / 2 + 10 + i * (w * .27), y + 14, w * .22, h - 30, SKYW, 1, 1) for i in range(3))
    return screen(x, base, w, b) + (off(x + w * .34, y + h * .34, s=w / 110) if badge else "")


def lesson(x, base, w):
    """a teacher on a screen"""
    h = w * .64
    y = base - h - 7
    return screen(x, base, w, rect(x - w / 2 + 9, y + 3, w * .42, h * .5, "#2F4A3C", 1, 1.2) + line(f"M{x - w / 2 + 14} {y + 12}h{w * .24:.0f}M{x - w / 2 + 14} {y + 19}h{w * .16:.0f}", 1.6, WHITE) + unseen(lambda: person("teacher", x + w * .2, y + h + 5 * w / 84, .62 * w / 84, bust=True, mood="happy")))


def cert(cx, cy, w=60, t="证书"):
    return rect(cx - w / 2, cy - w * .36, w, w * .72, WHITE, 2, 2) + rect(cx - w / 2 + 4, cy - w * .36 + 4, w - 8, w * .72 - 8, "none", 1, 1.2).replace(INK, OCHRE) + sign(t, cx, cy + 1, w * .24, INK) + circ(cx + w * .26, cy + w * .2, w * .1, SEAL, 1.2)


def live(cx, cy, w=70, t=""):
    """a shopping host on a phone"""
    return big_phone(cx, cy, w, rect(cx - w / 2 + 4, cy - w * .85 + 8, w - 8, w * 1.7 - 16, "#F6D9D2", 2, 1) + unseen(lambda: person("woman", cx, cy + w * .92, w / 62, arm="wave", mood="laugh", bust=True)) + rect(cx - w / 2 + 4, cy + w * .42, w - 8, w * .28, WHITE, 1, 1.2) + (sign(t, cx, cy + w * .63, w * .21, SEAL) if t else "") + rect(cx - w / 2 + 8, cy - w * .85 + 12, w * .4, w * .19, SEAL, 2, 1) + sign("直播", cx - w / 2 + 8 + w * .2, cy - w * .85 + 12 + w * .155, w * .14, WHITE))


def mic(cx, base, s=1.0):
    """a microphone on its stand"""
    return tr(line("M0 0V-22M-10 0H10", 2.8) + rect(-6, -44, 12, 24, INK, 6, 1) + line("M-5 -36H5M-5 -31H5", 1.2, GREY_L), cx, base, s)


def chatbox(cx, cy, s=1.0, c="#CFE8D6"):
    return tr(rect(-17, -12, 34, 22, c, 6, 1.8) + path("M-8 9L-10 18L2 9", c, 1.8) + line("M-10 -4H10M-10 3H4", 2, GREY), cx, cy, s)


def two_chat(cx, cy, s=1.0):
    return tr(chatbox(-14, -6, .9, SKYW) + tr(chatbox(0, 0, .9), 14, 8, flip=True), cx, cy, s)


def tv(x, base, w, body, t=""):
    """a television with what it shows"""
    h = w * .6
    return rect(x - w / 2, base - h, w, h, INK, 4) + rect(x - w / 2 + 5, base - h + 5, w - 10, h - 10, SKYW, 2, 1) + body + (rect(x - w / 2 + 5, base - 21, w - 10, 16, SEAL, 0, .8) + sign(t, x, base - 8.6, 12) if t else "")


def design(cx, cy, s=1.0):
    """a design being drawn"""
    return tr(rect(-18, -20, 36, 40, WHITE, 2, 1.8) + circ(-6, -8, 6, SUN, 1.4) + path("M2 10L10 -4L16 10Z", JADE, 1.4) + rect(-13, 5, 11, 9, INDIGO, 1, 1.4) + path("M14 2L22 -16L27 -13L19 5L13 8Z", ORANGE, 1.4), cx, cy, s)


# ---------------------------------------------------------------- papers, money and signs
def notes(cx, cy, s=1.0):
    return tr(line("M-14 6V-14L4 -18V2", 3) + ell(-18, 7, 5, 4, INK, 1) + ell(0, 3, 5, 4, INK, 1) + line("M18 14V-4", 2.6, SEAL)
              + ell(15, 15, 4, 3.2, SEAL, .1) + line("M18 -4q8 2 6 9", 2.4, SEAL), cx, cy, s)


def note(cx, cy, text, fill, s=1.0):
    """a bank note with its value in hanzi"""
    return tr(rect(-26, -14, 52, 28, fill, 2, 1.8 / s) + circ(-17, 0, 5.4, WHITE, 1.2 / s) + sign(text, 7, 5.2 if len(text) < 3 else 3.8, 14 if len(text) < 3 else 11, INK), cx, cy, s)


def bolt(cx, cy, s=1.0):
    """pain"""
    return tr(path("M-3 -12L8 -12L2 -3L9 -3L-6 13L-1 1L-8 1Z", "#E2543C", 1.6), cx, cy, s)


def forbid(cx, cy, r=24):
    return circ(cx, cy, r, "none", 0.1) + f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="none" stroke="{SEAL}" stroke-width="5.4"/>' + line(f"M{cx - r * .7:.0f} {cy - r * .7:.0f}L{cx + r * .7:.0f} {cy + r * .7:.0f}", 5.4, SEAL)


def day(cx, cy, text, w=46, h=46, on=False, body=""):
    """a calendar leaf: its day, a red frame when it is the one"""
    s = rect(cx - w / 2, cy - h / 2, w, h, WHITE, 3, 1.8) + rect(cx - w / 2, cy - h / 2, w, 9, SEAL if on else GREY, 2, 1.4)
    k = min(20, (w - 6) / max(1, len(text)))
    s += (sign(text, cx, cy + (4 if not body else -h * .02) + k * .4, k, INK) if text else "") + body
    return s + (f'<rect x="{cx - w / 2 - 4}" y="{cy - h / 2 - 4}" width="{w + 8}" height="{h + 8}" rx="6" fill="none" stroke="{SEAL}" stroke-width="3.4"/>' if on else "")


def bars(x, y, s=1.0):
    """something is wrong here"""
    return tr(line("M0 -9L-3 -17M9 -5L16 -11M-9 -5L-16 -11", 2.6, SEAL), x, y, s)


def thermo(cx, cy, s=1.0):
    return tr(rect(-4.5, -24, 9, 38, WHITE, 4.5, 1.8) + rect(-1.6, -14, 3.2, 28, SEAL, 1.5, .01) + circ(0, 18, 7.5, SEAL, 1.8) + line("M7 -18h5M7 -10h5M7 -2h5", 1.4), cx, cy, s)


def paper(cx, cy, w=40, h=52, title="", lines=4, ink=GREY, fill=WHITE):
    """a sheet of paper"""
    n = "".join(line(f"M{cx - w * .36:.1f} {cy - h * .5 + (h * .32 if title else h * .18) + i * h * .16:.1f}h{w * (.72 if i % 2 == 0 else .5):.1f}", 1.8, ink) for i in range(lines))
    return rect(cx - w / 2, cy - h / 2, w, h, fill, 2, 1.8) + (sign(title, cx, cy - h * .5 + h * .25, min(h * .22, w * .9 / len(title)), INK) if title else "") + n


def panel(x, y, w, h, body="", fill=WHITE):
    """a card on the wall that shows one thing"""
    return rect(x, y, w, h, fill, 8, 1.8) + body


def pick(x, y, w, h):
    """the one that is chosen"""
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="none" stroke="{SEAL}" stroke-width="3.8"/>'


def star(cx, cy, s=1.0):
    return tr(path("M0 -11L3.2 -3.6L11 -3.4L5 1.6L7 9.4L0 5L-7 9.4L-5 1.6L-11 -3.4L-3.2 -3.6Z", SUN, 1.4), cx, cy, s)


def flake6(cx, cy, r=17):
    return line("".join(f"M{cx + r * math.cos(a):.1f} {cy + r * math.sin(a):.1f}L{cx - r * math.cos(a):.1f} {cy - r * math.sin(a):.1f}" for a in (0, math.pi / 3, 2 * math.pi / 3)), 4, WATER) + "".join(circ(cx + r * math.cos(a), cy + r * math.sin(a), 3.2, WATER, 1) for a in (i * math.pi / 3 for i in range(6)))


def bulb(cx, cy, s=1.0):
    """an idea"""
    return tr(line("M-22 -8h-7M22 -8h7M-16 -24l-5 -5M16 -24l5 -5M0 -30v-7", 2.6, SUN) + path("M-8 8Q-9 2 -13 -3A16 16 0 1 1 13 -3Q9 2 8 8Z", SUN, 2) + rect(-7, 9, 14, 8, GREY, 2, 1.6), cx, cy, s)


def warn(cx, cy, s=1.0):
    return tr(path("M0 -18L20 16H-20Z", SUN, 2.2) + line("M0 -7V5", 3.4) + dot(0, 11, 2), cx, cy, s)


def smiley(cx, cy, r=18, up=True):
    m = f"M{cx - r * .45:.1f} {cy + r * .2:.1f}Q{cx} {cy + r * (.75 if up else -.1):.1f} {cx + r * .45:.1f} {cy + r * .2:.1f}"
    return circ(cx, cy, r, SUN, 2) + dot(cx - r * .36, cy - r * .2, r * .11) + dot(cx + r * .36, cy - r * .2, r * .11) + line(m if up else f"M{cx - r * .45:.1f} {cy + r * .5:.1f}Q{cx} {cy + r * .05:.1f} {cx + r * .45:.1f} {cy + r * .5:.1f}", 2.2)


def off(cx, cy, t="打折", s=1.0, c=SEAL):
    """a discount seal"""
    return tr(circ(0, 0, 21, c, 2) + circ(0, 0, 17.5, "none", 1.2).replace(INK, WHITE) + sign(t, 0, 4.8, 13, WHITE), cx, cy, s)


def stars(cx, cy, n=5, s=.8, of=5):
    return "".join(tr(path("M0 -11L3.2 -3.6L11 -3.4L5 1.6L7 9.4L0 5L-7 9.4L-5 1.6L-11 -3.4L-3.2 -3.6Z", SUN if i < n else GREY_L, 1.4), cx + (i - (of - 1) / 2) * 23 * s, cy, s) for i in range(of))


def pile(cx, base, n=5, w=44):
    """a pile of papers"""
    return "".join(rect(cx - w / 2 + (i * 5 % 7) - 3, base - (i + 1) * 9, w, 9, WHITE, 1, 1.6) + line(f"M{cx - w / 2 + 6} {base - i * 9 - 4.5:.1f}h{w * .5:.0f}", 1.2, GREY) for i in range(n))


def noise(cx, cy, s=1.0, flip=False):
    return tr(line("M0 -8q6 8 0 16M9 -13q10 13 0 26", 3, SEAL), cx, cy, s, flip=flip)


def horn(cx, cy, s=1.0):
    """a megaphone"""
    return tr(path("M-14 -6L12 -18V18L-14 6Z", SEAL, 2) + rect(-24, -6, 10, 12, WHITE, 2, 1.8) + line("M-12 7L-8 20", 5) + line("M20 -10l8 -5M22 0h9M20 10l8 5", 2.6, SEAL), cx, cy, s)


def flag(x, y, c=SEAL):
    """a tour guide's flag"""
    return line(f"M{x} {y}V{y - 44}", 2.6) + path(f"M{x} {y - 44}H{x + 28}L{x + 22} {y - 35}L{x + 28} {y - 26}H{x}Z", c, 1.8)


def scales(cx, cy, s=1.0):
    return tr(line("M0 -24V20M-26 -18H26M-14 22H14", 3) + line("M-26 -18L-34 2M-26 -18L-18 2M26 -18L18 2M26 -18L34 2", 1.6) + path("M-36 2H-16Q-18 11 -26 11Q-34 11 -36 2Z", SUN, 1.8) + path("M16 2H36Q34 11 26 11Q18 11 16 2Z", SUN, 1.8), cx, cy, s)


def bang(cx, cy, s=1.0):
    return tr(line("M-20 -8l-11 -5M-20 6l-12 4M20 -8l11 -5M20 6l12 4M0 -18v-11", 3.2, SEAL), cx, cy, s)


def bub(body, cx=238, w=160, tx=242, h=66, cy=44):
    """what someone means: a drawing in their bubble"""
    return say(cx, cy, w, h, tx, 94, body)


def ar(x, y=44, c=None, d=1):
    """a small arrow, 22 wide, from x"""
    a = arrow(f"M{x} {y}h{19 * d}M{x + 11 * d} {y - 9}l{10 * d} 9l{-10 * d} 9", 4.4)
    return a


def bar(x, y0=16, y1=74):
    return line(f"M{x} {y0}V{y1}", 1.3, GREY)


def lock(cx, cy, s=1.0, open_=False, c=SUN):
    return tr(path("M-7 -2V-9A7 7 0 0 1 7 -9V-2" if not open_ else "M-7 -2V-10A7 7 0 0 1 6 -13", "none", 3.4) + rect(-11, -3, 22, 17, c, 3, 1.8) + dot(0, 4, 2.2) + line("M0 4V9", 2), cx, cy, s)


def shield(cx, cy, s=1.0, c=JADE, tick=True):
    return tr(path("M0 -22L18 -15V0Q17 15 0 23Q-17 15 -18 0V-15Z", c, 2) + (line("M-8 0L-2 7L9 -7", 4, WHITE) if tick else ""), cx, cy, s)


def recycle(cx, cy, s=1.0, c=JADE):
    one = line("M-9 -9L0 -20L9 -9", 6) + line("M-9 -9L0 -20L9 -9", 3.6, c) + path("M4 -8L14 -8L12 -18Z", c, 1.4)
    return tr("".join(tr(one, 0, 0, 1, rot=a) for a in (0, 120, 240)), cx, cy, s)


def coins(cx, base, n=4, s=1.0):
    """a stack of coins"""
    return tr("".join(ell(0, -4 - i * 6, 11, 4.6, SUN, 1.5) for i in range(n)), cx, base, s)


def moneybag(cx, base, s=1.0, t="钱"):
    return tr(path("M-7 -30Q-24 -14 -20 -4Q-17 0 0 0Q17 0 20 -4Q24 -14 7 -30Z", OCHRE, 2) + path("M-8 -30L-11 -39Q0 -34 11 -39L8 -30Z", OCHRE, 1.8) + line("M-8 -30H8", 3, SEAL) + sign(t, 0, -8, 15, INK), cx, base, s)


def notepen(x, y=132):
    """a notepad and a pen"""
    return tr(rect(-9, -12, 18, 24, WHITE, 2, 1.6) + line("M-5 -6H5M-5 0H5M-5 6H2", 1.3, GREY) + line("M8 8L16 -6", 3.4, INDIGO), x, y)


def doc(cx, cy, t, w=48, h=60, c=WHITE, seal=False):
    """a paper with its name; seal = signed"""
    return paper(cx, cy, w, h, t, 3, fill=c) + (circ(cx + w * .26, cy + h * .33, 6, SEAL, 1.2) if seal else "")


# ---------------------------------------------------------------- on wheels
def cab(cx, base, w=120, fill=GREEN, driver=False):
    """a taxi from the side, its nose to the right"""
    k = w / 120
    d = person("man", 14, 12, .62, mood="smile", bust=True) if driver else ""
    return tr(rect(-10, -72, 24, 9, SUN, 3) + path("M-34 -34L-22 -60Q-20 -64 -15 -64H18Q23 -64 27 -60L42 -34Z", "#DCE8F2", 2) + (tr(d, 0, -2) if driver else "") + line("M2 -63V-35", 2.4)
              + path("M-58 -10V-26Q-58 -35 -48 -35H44Q58 -34 60 -22V-10Z", fill, 2) + rect(-58, -24, 118, 6, WHITE, 0, 1.2) + "".join(circ(x, -9, 11, INK, 1.4) + circ(x, -9, 4.6, GREY_L, 1.2) for x in (-32, 34)), cx, base, k)


def fast_train(x, y, s=1.0):
    """a high-speed train, its nose to the right at x"""
    return tr(path("M-250 0V-54H-60Q-22 -50 4 -14Q8 0 -4 0Z", WHITE, 2) + path("M-250 -16H2Q8 -4 -4 0H-250Z", INDIGO, 1.6) + "".join(rect(-240 + i * 26, -44, 18, 14, SKYW, 2, 1.3) for i in range(7)) + path("M-52 -48Q-28 -44 -14 -28H-40Z", INK, 1.4) + line("M-250 4H10", 3, GREY), x, y, s)


def boat(cx, y, w=130, riders=""):
    k = w / 130
    return riders + tr(path("M-65 -22Q-58 10 -30 12H30Q58 10 65 -22Q40 -10 0 -10Q-40 -10 -65 -22Z", WOOD_D, 2.2), cx, y, k)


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


# ---------------------------------------------------------------- things
def wicket(text="火车站"):
    """the ticket window: clerk behind glass"""
    return (rect(14, 16, 164, 134, "#E7EEF4", 3) + rect(14, 16, 164, 32, SEAL, 3) + sign(text, 96, 41, 24)
            + rect(34, 58, 124, 92, SKYW, 2, 1.8))


def shirt(cx, cy, s=1.0, fill=WHITE):
    """a plain shirt on nothing, centred"""
    return tr(path("M-13 -20Q0 -13 13 -20L30 -8L23 6L16 2V22H-16V2L-23 6L-30 -8Z", fill, 1.8 / s) + line("M-8 -18Q0 -12 8 -18", 1.4 / s), cx, cy, s)


def black_bag(cx, base, s=1.0):
    return tr(path("M-11 -34Q-11 -50 0 -50Q11 -50 11 -34", "none", 3.4 / s) + path("M-26 -36H26L23 0H-23Z", "#3A3432", 2 / s) + rect(-7, -26, 14, 9, SUN, 2, 1.4 / s), cx, base, s)


def carton(cx, base, s=1.0, text="", open_=False):
    """a cardboard parcel"""
    b = rect(-34, -44, 68, 44, "#D9B27C", 2) + rect(-7, -44, 14, 44 if not text else 14, "#EBCF9F", 0, 1.4)
    if open_:
        b = path("M-34 -44L-52 -58L-14 -58L0 -46Z", "#E6C796", 1.8) + path("M34 -44L52 -58L14 -58L0 -46Z", "#E6C796", 1.8) + rect(-34, -44, 68, 44, "#D9B27C", 2)
    return tr(b + (sign(text, 0, -10, min(20, 60 / len(text)), INK) if text else ""), cx, base, s)


def cake(cx, base, w=60, candle=True, body=""):
    """a birthday cake, two layers"""
    k = w / 60
    c = "".join(line(f"M{x} -40v-10", 2.6, INDIGO) + ell(x, -54, 2.2, 3.4, SUN, 1) for x in (-10, 0, 10)) if candle else ""
    return tr(ell(0, 0, 38, 6, WHITE, 1.8) + path("M-30 -2V-20Q0 -13 30 -20V-2Q0 6 -30 -2Z", "#F6D9C8", 1.8) + ell(0, -20, 30, 6, WHITE, 1.8) + path("M-20 -20V-36Q0 -30 20 -36V-20Q0 -14 -20 -20Z", PINK, 1.8) + ell(0, -37, 20, 5, WHITE, 1.8) + c + body, cx, base, k)


def dirty(x, y, s=1.0):
    """spots and a fly's track: not washed"""
    return tr(dot(-10, 0, 2.4, "#8C5A33") + dot(4, 3, 3, "#8C5A33") + dot(12, -2, 2, "#8C5A33") + line("M-14 -22q4 -5 0 -10M0 -24q4 -5 0 -10M14 -22q4 -5 0 -10", 2, "#8A9A5B"), x, y, s)


def fall_tree(cx, base, s=1.0, c=ORANGE):
    return tree(cx, base, s).replace("#5E9E6E", c)


def toolbox(cx, base, s=1.0):
    return tr(path("M-12 -26V-34H12V-26", "none", 3) + rect(-26, -26, 52, 26, SEAL, 3) + line("M-26 -15H26", 1.8) + rect(-5, -19, 10, 8, SUN, 1, 1.4), cx, base, s)


def wrench(cx, cy, s=1.0, rot=0):
    return tr(line("M0 -4V26", 6, GREY) + path("M-8 -16V-6Q-8 0 0 0Q8 0 8 -6V-16L3 -10H-3Z", GREY, 1.6), cx, cy, s, rot=rot)


def coat(cx, cy, s=1.0, fill=BLACK):
    """a long winter coat"""
    return tr(path("M-14 -40L-24 -34L-38 14L-26 18L-22 4V42H22V4L26 18L38 14L24 -34L14 -40L0 -26Z", fill, 2 / s) + line("M0 -26V42", 1.6 / s, GREY_L if fill == BLACK else INK) + "".join(circ(5, y, 2, SUN, .8) for y in (-10, 6, 22)) + path("M-14 -40L0 -26L14 -40L18 -28L4 -14L0 -20L-4 -14L-18 -28Z", fill, 1.4 / s), cx, cy, s)


def shoe_box(cx, base, w=60):
    return rect(cx - w / 2, base - 26, w, 26, OCHRE, 2, 1.8) + rect(cx - w / 2 - 3, base - 33, w + 6, 9, "#E0A95A", 2, 1.8)


def leather(cx, base, w=44):
    """the black leather shoes of the story"""
    return tr(wd("鞋", 0, 0, w).replace(SEAL, "#4A3F3A"), cx, base)


def atm(x, y=150):
    return rect(x, y - 96, 56, 96, GREY_L, 4) + rect(x + 8, y - 86, 40, 28, SKYW, 2, 1.6) + rect(x + 14, y - 50, 28, 14, WHITE, 1, 1.4) + "".join(dot(x + 19 + (i % 3) * 9, y - 46 + (i // 3) * 6, 1.4) for i in range(6)) + rect(x + 10, y - 28, 36, 6, INK, 1, 1)


def panda(cx, base, s=1.0):
    return tr(wd("大熊猫", 0, 0, 60), cx, base, s)


def barbell(cx, cy, w=110):
    return line(f"M{cx - w / 2} {cy}H{cx + w / 2}", 5, GREY) + "".join(rect(cx + d * w / 2 - 5, cy - h / 2, 10, h, INK, 3, 1) for d, h in ((-1, 44), (1, 44), (-.8, 32), (.8, 32)))


def mug(cx, base, w=20, fill=WHITE):
    return tr(rect(-9, -20, 18, 20, fill, 2, 1.8) + path("M9 -16Q17 -16 17 -10Q17 -4 9 -4", "none", 2.6), cx, base, w / 20)


def gear(cx, cy, r=14, c=GREY):
    t = "".join(f"M{cx + (r - 2) * math.cos(a):.1f} {cy + (r - 2) * math.sin(a):.1f}L{cx + (r + 4) * math.cos(a):.1f} {cy + (r + 4) * math.sin(a):.1f}" for a in (i * math.pi / 4 for i in range(8)))
    return line(t, 7) + line(t, 4, c) + circ(cx, cy, r, c, 1.8) + circ(cx, cy, r * .38, WHITE, 1.6)


def shake(cx, cy, a, b, s=1.0):
    """two hands that meet: arms in the colours a and b"""
    return tr(line("M-34 6L-6 0", 15) + line("M34 6L6 0", 15) + line("M-34 6L-8 0", 11, a) + line("M34 6L8 0", 11, b) + ell(0, 0, 11, 8, "#E8BE98", 2) + line("M-3 -4L3 4M1 -5L6 1", 1.4), cx, cy, s)


def ac(cx, cy, s=1.0):
    return tr(rect(-32, -11, 64, 22, WHITE, 4, 2) + line("M-26 5H26", 2) + dot(24, -4, 2, JADE), cx, cy, s)


def appliance(x, base, s=1.0):
    """a fridge, a washing machine"""
    return tr(rect(0, -78, 38, 78, WHITE, 3, 2) + line("M0 -50H38M6 -64V-56M6 -44V-30", 2) + rect(46, -46, 42, 46, WHITE, 3, 2) + circ(67, -20, 13, SKYW, 1.8) + rect(51, -42, 14, 6, GREY_L, 1, 1.1), x, base, s)


def lamp(cx, base):
    return wd("灯", cx, base, 40)


def sweater(cx, cy, s=1.0, fill=INDIGO):
    return shirt(cx, cy, s, fill)


def brush(cx, cy, s=1.0):
    """an electric toothbrush"""
    return tr(rect(-6, -4, 12, 40, WHITE, 5, 2) + circ(0, 10, 3, JADE, 1.2) + rect(-2, -26, 4, 24, GREY_L, 1, 1.4) + rect(-5, -34, 10, 12, INDIGO, 3, 1.6), cx, cy, s)


def lens(cx, cy, s=1.0):
    return tr(line("M8 8L20 20", 6, INK) + circ(0, 0, 12, "#E3F1F8", 3), cx, cy, s)


def jar(cx, base, s=1.0, n=6):
    """savings in a jar"""
    c = "".join(circ(-9 + (i % 3) * 9, -7 - (i // 3) * 8, 5.4, SUN, 1.2) for i in range(n))
    return tr(rect(-17, -40, 34, 40, "#E8F2F8", 6, 2) + c + rect(-14, -47, 28, 8, GREY, 2, 1.6), cx, base, s)


def bin_(x, base, c, s=1.0, t="", open_=False):
    return tr(rect(-17, -48, 34, 48, c, 3, 2) + (tr(rect(-20, -8, 40, 8, c, 2, 2), -4, -52, 1, rot=-28) if open_ else rect(-20, -55, 40, 8, c, 2, 2)) + (circ(0, -26, 11, WHITE, 1.4) + sign(t, 0, -21, 13, c) if t else ""), x, base, s)


def battery(cx, cy, s=1.0):
    return tr(rect(-9, -16, 18, 34, SUN, 2, 1.8) + rect(-9, 2, 18, 16, INK, 1, 1) + rect(-4, -21, 8, 6, GREY, 1, 1.4) + sign("+", 0, -1, 13, INK), cx, cy, s)


def hammer(cx, cy, s=1.0, rot=0):
    return tr(line("M0 0V30", 6, WOOD_D) + rect(-14, -12, 28, 14, GREY, 2, 1.8), cx, cy, s, rot=rot)


def cup(cx, base, s=1.0, straw=True):
    return tr((line("M3 -22L8 -38", 2.8, SEAL) if straw else "") + path("M-10 -24H10L7 0H-7Z", "#E8F2F8", 1.8) + rect(-12, -27, 24, 5, WHITE, 1, 1.5), cx, base, s)


def light(cx, y=0, on=True):
    return line(f"M{cx} {y}V{y + 16}", 2.4) + path(f"M{cx - 15} {y + 30}Q{cx - 13} {y + 16} {cx} {y + 16}Q{cx + 13} {y + 16} {cx + 15} {y + 30}Z", INK, 1.6) + circ(cx, y + 31, 6, SUN if on else GREY_L, 1.4) + (line(f"M{cx - 16} {y + 38}l-6 7M{cx} {y + 41}v9M{cx + 16} {y + 38}l6 7", 2.4, SUN) if on else "")


def ballot(cx, base, s=1.0):
    """a voting box"""
    return tr(rect(-20, -28, 40, 28, INDIGO, 2, 2) + rect(-23, -34, 46, 8, "#4B78AE", 2, 1.8) + line("M-10 -30H10", 3) + rect(-8, -50, 16, 18, WHITE, 1, 1.6) + TICK(0, -42, .45), cx, base, s)


def steps(cx, base, w=60, h=40, n=4, c=SUN):
    k = w / n
    return "".join(rect(cx - w / 2 + i * k, base - h * (i + 1) / n, k, h * (i + 1) / n, c, 1, 1.5) for i in range(n))


def plant(cx, base, s=1.0):
    return tr(line("M0 -12V-34", 3, JADE) + ell(-8, -28, 8, 4.4, JADE, 1.5) + ell(8, -36, 8, 4.4, JADE, 1.5) + path("M-11 -14H11L8 0H-8Z", SEAL, 1.8), cx, base, s)
