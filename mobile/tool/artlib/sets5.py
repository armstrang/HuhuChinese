"""What HSK 5 and 6 draw with: everything of sets.py, the shared sets of HSK 4, and new pieces (offices, launches, video calls)."""

from .sets import *  # noqa: F401,F403
from .panels_h4a import leather, atm, _flat5 as flat5  # noqa: F401
from .panels_h4b import barbell  # noqa: F401
from .panels_h4c import mug, _svc as svc, BLK  # noqa: F401
from .panels_h4d import film, flake6, _party as party  # noqa: F401


def bulb(cx, cy, s=1.0):
    """an idea"""
    return tr(line("M-22 -8h-7M22 -8h7M-16 -24l-5 -5M16 -24l5 -5M0 -30v-7", 2.6, SUN) + path("M-8 8Q-9 2 -13 -3A16 16 0 1 1 13 -3Q9 2 8 8Z", SUN, 2) + rect(-7, 9, 14, 8, GREY, 2, 1.6), cx, cy, s)


def warn(cx, cy, s=1.0):
    return tr(path("M0 -18L20 16H-20Z", SUN, 2.2) + line("M0 -7V5", 3.4) + dot(0, 11, 2), cx, cy, s)


def smiley(cx, cy, r=18, up=True):
    m = f"M{cx - r * .45:.1f} {cy + r * .2:.1f}Q{cx} {cy + r * (.75 if up else -.1):.1f} {cx + r * .45:.1f} {cy + r * .2:.1f}"
    return circ(cx, cy, r, SUN, 2) + dot(cx - r * .36, cy - r * .2, r * .11) + dot(cx + r * .36, cy - r * .2, r * .11) + line(m if up else f"M{cx - r * .45:.1f} {cy + r * .5:.1f}Q{cx} {cy + r * .05:.1f} {cx + r * .45:.1f} {cy + r * .5:.1f}", 2.2)


def gear(cx, cy, r=14, c=GREY):
    t = "".join(f"M{cx + (r - 2) * math.cos(a):.1f} {cy + (r - 2) * math.sin(a):.1f}L{cx + (r + 4) * math.cos(a):.1f} {cy + (r + 4) * math.sin(a):.1f}" for a in (i * math.pi / 4 for i in range(8)))
    return line(t, 7) + line(t, 4, c) + circ(cx, cy, r, c, 1.8) + circ(cx, cy, r * .38, WHITE, 1.6)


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


def off(cx, cy, t="打折", s=1.0, c=SEAL):
    """a discount seal"""
    return tr(circ(0, 0, 21, c, 2) + circ(0, 0, 17.5, "none", 1.2).replace(INK, WHITE) + sign(t, 0, 4.8, 13, WHITE), cx, cy, s)


def qr(cx, cy, w=30):
    """a QR code: three finders and a few cells"""
    eye = lambda x, y: rect(x, y, 9, 9, INK, 0, .01) + rect(x + 1.6, y + 1.6, 5.8, 5.8, WHITE, 0, .01) + rect(x + 3, y + 3, 3, 3, INK, 0, .01)
    c = "".join(rect(-12 + i * 2.4, -12 + j * 2.4, 2.4, 2.4, INK, 0, .01) for i in range(10) for j in range(10) if (i * 5 + j * 3 + i * j) % 3 == 0 and not (i < 4 and j < 4 or i > 5 and j < 4 or i < 4 and j > 5))
    return tr(rect(-15, -15, 30, 30, WHITE, 2, 1.8) + c + eye(-12, -12) + eye(3, -12) + eye(-12, 3), cx, cy, w / 30)


def stars(cx, cy, n=5, s=.8, of=5):
    return "".join(tr(path("M0 -11L3.2 -3.6L11 -3.4L5 1.6L7 9.4L0 5L-7 9.4L-5 1.6L-11 -3.4L-3.2 -3.6Z", SUN if i < n else GREY_L, 1.4), cx + (i - (of - 1) / 2) * 23 * s, cy, s) for i in range(of))


def pie(cx, cy, r=22):
    a = 2 * math.pi / 3
    p = lambda t: (cx + r * math.sin(t), cy - r * math.cos(t))
    seg = lambda t0, t1, c: path(f"M{cx} {cy}L{p(t0)[0]:.1f} {p(t0)[1]:.1f}A{r} {r} 0 {1 if t1 - t0 > math.pi else 0} 1 {p(t1)[0]:.1f} {p(t1)[1]:.1f}Z", c, 1.8)
    return seg(0, a, SEAL) + seg(a, a * 1.8, SUN) + seg(a * 1.8, 2 * math.pi, INDIGO)


def columns(x, y, w, h, vals, cols=(INDIGO, JADE, SUN, SEAL, PURPLE, ORANGE)):
    """a bar chart standing on y"""
    k = w / len(vals)
    return line(f"M{x - 4} {y - h - 4}V{y}H{x + w + 4}", 1.8) + "".join(rect(x + i * k + k * .15, y - v * h, k * .7, v * h, cols[i % len(cols)], 1, 1.4) for i, v in enumerate(vals))


def tired(k, x, y=208, s=1.12):
    """asleep on the feet over the desk"""
    return person(k, x, y, s, mood="worry", bust=True)


def pile(cx, base, n=5, w=44):
    """a pile of papers"""
    return "".join(rect(cx - w / 2 + (i * 5 % 7) - 3, base - (i + 1) * 9, w, 9, WHITE, 1, 1.6) + line(f"M{cx - w / 2 + 6} {base - i * 9 - 4.5:.1f}h{w * .5:.0f}", 1.2, GREY) for i in range(n))


def shake(cx, cy, a, b, s=1.0):
    """two hands that meet: arms in the colours a and b"""
    return tr(line("M-34 6L-6 0", 15) + line("M34 6L6 0", 15) + line("M-34 6L-8 0", 11, a) + line("M34 6L8 0", 11, b) + ell(0, 0, 11, 8, "#E8BE98", 2) + line("M-3 -4L3 4M1 -5L6 1", 1.4), cx, cy, s)


def smart(cx, cy, s=1.0):
    """the AI helper: a small round-headed robot"""
    return tr(line("M0 -19V-26", 2.4) + circ(0, -28, 3, SEAL, 1.2) + rect(-17, -19, 34, 26, WHITE, 8, 2) + circ(-7, -7, 3.4, INDIGO, 1) + circ(7, -7, 3.4, INDIGO, 1) + line("M-5 1Q0 4 5 1", 1.8) + rect(-11, 9, 22, 13, GREY_L, 4, 1.8), cx, cy, s)


_laptop = laptop  # noqa: F405


def laptop(cx, base, w=70, body=""):  # noqa: F811
    """sets.laptop, drawn to scale when it is small (its frame would swallow the screen)"""
    return _laptop(cx, base, w, body) if w >= 56 or body else tr(_laptop(0, 0, 70), cx, base, w / 70)
