"""Everything the story pictures from HSK 4 on draw with, in one import: the ink, the people, stagekit's pieces and the
sets built for HSK 1–3 (offices, shops, phones, beds, trains …), under plain names."""

import math  # noqa: F401

from .ink import (INK, WHITE, SEAL, INDIGO, JADE, OCHRE, SUN, ORANGE, PINK, PURPLE, WOOD, WOOD_D, SKYW, WATER, GREY, GREY_L, circ, ell, rect, path, line,  # noqa: F401
                  flat, dot, tr)
from .cast import person, huhu  # noqa: F401
from .panels import NI, WALK, GRASS, SKY, sign, area, arrow, suitcase, mall, stop  # noqa: F401
from .stagekit import (at, wd, wc, room, outside, sun, moon, cloud, drops, flakes, window, board, clock, table, counter, building, tree, say, think, ask, heart,  # noqa: F401
                       cross, tag, lantern, chair, book, unseen)
from .panels_h1b import _halves as halves, _notes as notes  # noqa: F401
from .panels_h2 import SUNNY, note, ringing, _phone as handset, HUNDRED, TWENTY, shirt, _rail as rail  # noqa: F401
from .panels_h2b import bolt, bed, lying, _no as forbid, _then as then, BALL, _pool as pool, black_bag  # noqa: F401
from .panels_h3a import held, day, bars, meeting, _work as work, _cosy as cosy, _porch as porch, carton, thermo, _examined as examined, _clinic as clinic, courier, _lift as lift  # noqa: F401
from .panels_h3b import TICK, screen, big_phone, _office as office, cake, skyline  # noqa: F401
from .panels_h3c import cab, _operator as operator, apron, folk, chef, _airport as airport, dirty  # noqa: F401
from .panels_h3d import old_street, fast_train, fall_tree, toolbox, wrench, coat, night_bed, _park as park, _run as runner  # noqa: F401

SM = "shiyou-m"


def desk(k, x=76, w=(6, 158), y=154, **kw):
    """someone behind a counter"""
    return person(k, x, 208, 1.12, bust=True, **kw) + counter(w[0], w[1], y)


def headset(cx, s=1.12, y=208):
    t = lambda v: y - v * s
    return line(f"M{cx - 14} {t(86):.0f}Q{cx - 14} {t(104):.0f} {cx} {t(104):.0f}Q{cx + 14} {t(104):.0f} {cx + 14} {t(86):.0f}", 3) + rect(cx - 18, t(92), 7, 13, INK, 3, 1) + rect(cx + 11, t(92), 7, 13, INK, 3, 1)


def paper(cx, cy, w=40, h=52, title="", lines=4, ink=GREY, fill=WHITE):
    """a sheet of paper"""
    n = "".join(line(f"M{cx - w * .36:.1f} {cy - h * .5 + (h * .32 if title else h * .18) + i * h * .16:.1f}h{w * (.72 if i % 2 == 0 else .5):.1f}", 1.8, ink) for i in range(lines))
    return rect(cx - w / 2, cy - h / 2, w, h, fill, 2, 1.8) + (sign(title, cx, cy - h * .5 + h * .25, min(h * .22, w * .9 / len(title)), INK) if title else "") + n


def signal(cx, cy, s=1.0, n=3, bad=False):
    """phone reception: n of 4 bars"""
    b = "".join(rect(-18 + i * 10, 12 - (i + 1) * 7, 7, (i + 1) * 7, (SEAL if bad else JADE) if i < n else GREY_L, 1, 1.2) for i in range(4))
    return tr(b, cx, cy, s)


def shoe_box(cx, base, w=60):
    return rect(cx - w / 2, base - 26, w, 26, OCHRE, 2, 1.8) + rect(cx - w / 2 - 3, base - 33, w + 6, 9, "#E0A95A", 2, 1.8)


def lady_doctor(x, y=197, s=1.12, **k):
    """a doctor: the white coat over her own clothes"""
    return person("woman", x, y, s, **k) + tr(path("M-17 -72L-18 -36H-4L-2 -66L-8 -73ZM17 -72L18 -36H4L2 -66L8 -73Z", WHITE, 1.6) + rect(6, -56, 8, 8, WHITE, 1, 1.2), x, y, s * .95)


def officer(x, y=197, s=1.12, **k):
    return person("man", x, y, s, **k) + tr(path("M-14 -91Q-15 -104 0 -105Q15 -104 14 -91Z", INDIGO, 1.8) + path("M-14 -92H14Q14 -87 0 -87Q-14 -87 -14 -92Z", INK, 1.4) + circ(0, -97, 2.6, SUN, 1), x, y, s)


def boss(x, y=197, s=1.12, **k):
    return person("zhengximo", x, y, s, **k)


def panel(x, y, w, h, body="", fill=WHITE):
    """a card on the wall that shows one thing"""
    return rect(x, y, w, h, fill, 8, 1.8) + body


def pick(x, y, w, h):
    """the one that is chosen"""
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="none" stroke="{SEAL}" stroke-width="3.8"/>'


def star(cx, cy, s=1.0):
    return tr(path("M0 -11L3.2 -3.6L11 -3.4L5 1.6L7 9.4L0 5L-7 9.4L-5 1.6L-11 -3.4L-3.2 -3.6Z", SUN, 1.4), cx, cy, s)


def chart(x, y, w, h, up=True):
    """a line that goes up (or down)"""
    a, b = (y + h - 10, y + 12) if up else (y + 12, y + h - 10)
    return panel(x, y, w, h) + line(f"M{x + 10} {y + 8}V{y + h - 6}H{x + w - 8}", 1.6) + arrow(f"M{x + 18} {a}L{x + w * .45:.0f} {(a + b) / 2 + (6 if up else -6):.0f}L{x + w - 16} {b}", 4)


def laptop(cx, base, w=70, body=""):
    h = w * .62
    return rect(cx - w / 2 + 5, base - h - 6, w - 10, h, INK, 3, 1.8) + rect(cx - w / 2 + 9, base - h - 2, w - 18, h - 8, WHITE, 1, 1) + body + path(f"M{cx - w / 2 + 4} {base - 6}H{cx + w / 2 - 4}L{cx + w / 2 + 3} {base}H{cx - w / 2 - 3}Z", GREY, 1.6)
