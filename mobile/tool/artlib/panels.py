"""Story pictures (Josh, 23 Dec 2026: "maksimalkan di silabus"): every chapter of a level has the same set, or none is
shown (make_lesson.py writes the levels that are complete).

    <chapter>-1 … -4   one picture per exchange of the first dialogue: what is said can be seen in it
    <chapter>-p1 … -p3 three pictures side by side that show what the chapter's pattern means

360 x 200 units, the action in the middle band so a wider box may cut the top and the bottom a little. Signs hold
hanzi of the chapter only, drawn as outlines ([sign]): the picture is the same in every language. 你 looks out of the
picture as the ink figure from behind where the way matters (left is the learner's left), else as the first look."""

import functools
import json
import os

from .ink import (INK, WHITE, SEAL, INDIGO, SKYW, GREY_L, LEAF, circ, ell, rect, path, line, flat, shadow, tr)
from . import cast
from .cast import person, huhu, NI_BACK
from .wordbase import W, leaf_tree

PW, PH = 360, 200
NI = "ni-m0"
SKY, WALK, ROAD, GRASS = "#E6EEF3", "#E3DACB", "#B9B2AC", "#DDE8D2"
FONT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "assets", "fonts",
                    "sans-sc-700.ttf")


GLYPHS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "glyphs.json")


@functools.lru_cache(None)
def _glyphs():
    """{hanzi: [[command, numbers…]]} the outlines already cut from the app's font (committed, so drawing needs no
    fontTools), in 1/1000 of the size"""
    if not os.path.isfile(GLYPHS):
        return {}
    with open(GLYPHS, encoding="utf-8") as f:
        return json.load(f)


def _cut(ch):
    """cuts a new hanzi from the app's font (needs fontTools) and keeps it in glyphs.json"""
    from fontTools.ttLib import TTFont
    from fontTools.pens.recordingPen import DecomposingRecordingPen
    f = TTFont(FONT)
    em, glyphs = f["head"].unitsPerEm, f.getGlyphSet()
    pen = DecomposingRecordingPen(glyphs)
    glyphs[f.getBestCmap()[ord(ch)]].draw(pen)
    out = []
    for op, pts in pen.value:
        p = [(round(x * 1000 / em), round(y * 1000 / em)) for x, y in pts]
        if op == "moveTo":
            out.append(["M", *p[0]])
        elif op == "lineTo":
            out.append(["L", *p[0]])
        elif op == "curveTo":
            out.append(["C", *[v for q in p for v in q]])
        elif op == "qCurveTo":  # a TrueType run: the points between two controls are their middles
            for k, c in enumerate(p[:-1]):
                e = p[-1] if k == len(p) - 2 else ((c[0] + p[k + 1][0]) / 2, (c[1] + p[k + 1][1]) / 2)
                out.append(["Q", *c, *e])
        else:
            out.append(["Z"])
    _glyphs()[ch] = out
    with open(GLYPHS, "w", encoding="utf-8") as g:
        json.dump(dict(sorted(_glyphs().items())), g, ensure_ascii=False, separators=(",", ":"))
    return out


def sign(text, cx, y, size, fill=WHITE):
    """hanzi on a sign as outlines (no <text>, no font needed to show it), centred on cx with its foot at y"""
    k = size / 1000
    wide = lambda ch: .3 if ch in "il.:!" else .9 if ch in "mw" else .72 if ch == "H" else .58 if ch.isascii() else 1  # figures stand closer than hanzi
    out, x = "", cx - size * sum(map(wide, text)) / 2
    for ch in text:
        d = ""
        for op, *n in _glyphs().get(ch) or _cut(ch):
            d += op + " ".join(f"{x + v * k:.1f}" if i % 2 == 0 else f"{y - v * k:.1f}" for i, v in enumerate(n))
        out += flat(d, fill)
        x += size * wide(ch)
    return out


def area(x, y, w, h, fill):
    """ground without an ink edge"""
    return flat(f"M{x:g} {y:g}h{w:g}v{h:g}h{-w:g}Z", fill)


def arrow(d, w=7):
    """the way to go: a red line on a white one (its head is part of the path)"""
    return line(d, w + 5, WHITE) + line(d, w, SEAL)


def bubble(cx, cy, mark="?", left=True):
    """a thought over someone's head"""
    s = -1 if left else 1
    return (path(f"M{cx - 26} {cy}Q{cx - 26} {cy - 18} {cx} {cy - 18}Q{cx + 26} {cy - 18} {cx + 26} {cy}"
                 f"Q{cx + 26} {cy + 17} {cx + 4} {cy + 18}L{cx - s * 12} {cy + 30}L{cx - 8} {cy + 18}"
                 f"Q{cx - 26} {cy + 16} {cx - 26} {cy}Z", WHITE)
            + (path(f"M{cx - 6} {cy - 5}Q{cx - 5} {cy - 11} {cx + 1} {cy - 11}Q{cx + 7} {cy - 11} {cx + 7} {cy - 5}"
                    f"Q{cx + 7} {cy} {cx + 1} {cy + 2}V{cy + 5}", "none", 3.6).replace(INK, SEAL)
               + f'<circle cx="{cx + 1}" cy="{cy + 11}" r="2.4" fill="{SEAL}"/>' if mark == "?" else mark))


# ---------------------------------------------------------------- the street and its buildings
def houses(xs, y):
    """plain houses: (x, width, height, colour)"""
    out = ""
    for x, w, h, c in xs:
        out += rect(x, y - h, w, h, c, 1, 1.6)
        for r in range(int((h - 10) // 20)):
            out += rect(x + 8, y - h + 9 + r * 20, 9, 9, WHITE, 1, 1.1) + rect(x + w - 17, y - h + 9 + r * 20, 9, 9, WHITE, 1, 1.1)
    return out


def pavement(y=140):
    """sky, a road along the houses, the pavement people stand on"""
    return (area(-4, -4, PW + 8, y + 4, SKY), area(-4, y, PW + 8, 20, ROAD) + line(f"M0 {y}H{PW}", 1.6)
            + "".join(line(f"M{x} {y + 10}h18", 2, WHITE) for x in range(8, PW, 42))
            + area(-4, y + 20, PW + 8, PH, WALK) + line(f"M0 {y + 20}H{PW}", 1.6))


def mall(x, y, w, h):
    n, gap = 3, 8
    ww = (w - gap * (n + 1)) / n
    return (rect(x, y - h, w, h, "#F6EFE6", 2) + rect(x, y - h, w, 20, SEAL, 2) + sign("商场", x + w / 2, y - h + 15.5, 15)
            + "".join(rect(x + gap + i * (ww + gap), y - h + 28, ww, (h - 28) * .32, SKYW, 1, 1.4) for i in range(n))
            + rect(x + w / 2 - 15, y - (h - 28) * .46, 30, (h - 28) * .46, SKYW, 1, 1.6)
            + line(f"M{x + w / 2} {y - (h - 28) * .46}V{y}", 1.4))


def metro(x, y, s=1.0):
    """the way down to the subway; x = its left edge, y = the ground"""
    return tr(path("M0 0V-48Q0 -60 12 -60H60Q72 -60 72 -48V0Z", INDIGO) + path("M10 0V-34H62V0Z", "#3B3533", 1.6)
              + line("M27 -23H45M22 -15H50M16 -7H56", 2.4, GREY_L) + sign("地铁站", 36, -41, 14), x, y, s)


def hotel(x, y, w=74, h=104):
    out = rect(x, y - h, w, h, "#F3E3C9", 2) + rect(x, y - h, w, 19, "#7A5A2E", 2) + sign("酒店", x + w / 2, y - h + 14.5, 14)
    for r in range(3):
        for c in range(3):
            out += rect(x + 9 + c * 20, y - h + 26 + r * 17, 14, 11, SKYW, 1, 1.2)
    return out + rect(x + w / 2 - 11, y - 22, 22, 22, "#7A5A2E", 1, 1.6) + circ(x + w / 2 + 6, y - 11, 1.2, WHITE, .6)


def stop(x, y):
    """a bus stop: a post with its sign and a bench under a roof"""
    return (line(f"M{x} {y}V{y - 62}", 3.4) + rect(x - 21, y - 78, 42, 19, "#3E9B5F", 3) + sign("车站", x, y - 63.6, 14)
            + rect(x + 8, y - 12, 34, 5, "#D9A766", 1, 1.6) + line(f"M{x + 13} {y - 7}V{y}M{x + 37} {y - 7}V{y}", 2))


def suitcase(x, y, s=1.0):
    return tr(line("M-5 -28V-40H5V-28", 2) + rect(-12, -29, 24, 26, SEAL, 3) + line("M-6 -22V-10M0 -22V-10M6 -22V-10", 1.2)
              + circ(-7, -1, 2.4, INK, 1) + circ(7, -1, 2.4, INK, 1), x, y, s)


OPEN_MAP = (path("M-17 -10L-6 -13L6 -10L17 -13V9L6 12L-6 9L-17 12Z", "#FBF3E6", 1.6) + line("M-6 -13V9M6 -10V12", 1.1)
            + line("M-12 5Q-3 -7 3 0T13 -6", 1.6, SEAL))


# ---------------------------------------------------------------- h2-01 asking the way
# Josh, 23 Dec 2026: the characters take turns, two or three in a scene, and only who the story puts there. You are on
# your way to meet 刘晓露 at the station, so she waits there; the other friends take their turn in the pattern pictures.
def h2_01_1():
    """你在找路吗？ / 请问，地铁站怎么走？"""
    sky, ground = pavement()
    return (sky + houses(((-6, 44, 62, "#E7D8C2"), (46, 46, 92, "#D9E3EC"), (100, 40, 66, "#EBD3CB"), (228, 42, 84, "#E7D8C2"),
                          (278, 40, 58, "#D9E3EC"), (326, 44, 96, "#EBD3CB")), 140) + ground + leaf_tree(24, 168, 50, LEAF)
            + person(NI, 142, 197, 1.12, arm="hold", mood="sad", hold=OPEN_MAP)
            + person("man", 226, 197, 1.12, arm="wave", mood="smile", flip=True) + bubble(100, 62))


def h2_01_2():
    """你往前走，到商场那儿往左走。 seen from above, the learner from behind"""
    return (area(-4, -4, PW + 8, PH + 8, GRASS) + area(218, -4, 50, PH + 8, "#C9C2BB")
            + area(-4, 88, 224, 40, "#C9C2BB") + "".join(line(f"M243 {y}v12", 2.4, WHITE) for y in range(4, 78, 26))
            + "".join(line(f"M{x} 108h12", 2.4, WHITE) for x in range(8, 80, 26))
            + leaf_tree(40, 176, 40, LEAF) + leaf_tree(96, 186, 34, LEAF) + leaf_tree(300, 58, 40, LEAF)
            + metro(14, 86, .98) + mall(106, 86, 102, 80)
            + person(NI_BACK, 243, 199, .58) + arrow("M243 138V108H100M116 92L100 108L116 124")
            + person("man", 318, 190, .92, arm="point", mood="smile", flip=True))


def h2_01_3():
    """对。离这儿不远，就在商场旁边。"""
    sky, ground = pavement()
    return (sky + houses(((-8, 40, 70, "#EBD3CB"),), 140) + mall(132, 140, 120, 112) + metro(48, 140, 1.12)
            + stop(296, 140) + ground
            + person(NI, 196, 197, .86, arm="cheer", mood="happy") + person("man", 250, 197, .86, mood="smile")
            + arrow("M172 178H96M108 167L96 178L108 189", 5))


def h2_01_4():
    """你是第一次来这儿吗？ / 是的，我第一次来这儿旅游。"""
    sky, ground = pavement()
    return (sky + houses(((90, 40, 60, "#D9E3EC"), (138, 44, 84, "#EBD3CB"), (192, 44, 62, "#E7D8C2")), 140)
            + hotel(4, 140) + metro(268, 140, 1.24) + ground + tr(W["出租车"](), 62, 108, .6)
            + person("liuxiaolu", 262, 158, .74, arm="wave", mood="happy")
            + person("man", 140, 197, .98, arm="wave", mood="happy") + person(NI, 204, 197, .98, arm="wave", mood="happy", flip=True)
            + suitcase(238, 198, .95))


def _way(d, who):
    """a crossing from above, the way to go, and who goes it"""
    return (area(-4, -4, PW + 8, PH + 8, GRASS) + area(148, -4, 64, PH + 8, "#C9C2BB")
            + area(-4, 62, PW + 8, 60, "#C9C2BB") + leaf_tree(60, 44, 38, LEAF) + leaf_tree(300, 184, 42, LEAF)
            + leaf_tree(52, 186, 34, LEAF) + leaf_tree(292, 46, 34, LEAF) + who + arrow(d, 9))


def h2_01_p1():
    return _way("M180 104V22M156 46L180 22L204 46", person(NI_BACK, 180, 198, .78) + huhu(126, 197, .8))


def h2_01_p2():
    return _way("M180 108V92H78M102 68L78 92L102 116",
                person("aina", 204, 198, .8, mood="happy") + person("liuxiaolu", 166, 198, .8, arm="point", flip=True))


def h2_01_p3():
    return _way("M180 108V92H282M258 68L282 92L258 116",
                person("wangdan", 156, 198, .78, mood="happy") + person("suhaimi", 194, 198, .78, arm="point"))


def who(pid):
    """the characters in a picture (make_art.py: one to three, and everybody of the chapter's cast has a turn)"""
    cast.SEEN.clear()
    PANELS[pid]()
    return list(cast.SEEN)


def marks(pid):
    """where the picture's words are seen: [(word, x, y, rx, ry)] in units"""
    stagekit.MARKS.clear()
    PANELS[pid]()
    return list(stagekit.MARKS)


from . import stagekit, panels_h1, panels_h2, panels_h2b, panels_h3a, panels_h3b, panels_h3c, panels_h3d, panels_h4a, panels_h4b, panels_h4c, panels_h4d, panels_h5a, panels_h5b, panels_h5c, panels_h5d, panels_h6a, panels_h6b, panels_h6c, panels_h6d  # noqa: E402  (they use the helpers above)

PANELS = {k.replace("_", "-"): f for m in (vars(panels_h1), vars(panels_h1.panels_h1b), dict(globals()), vars(panels_h2), vars(panels_h2b), vars(panels_h3a), vars(panels_h3b), vars(panels_h3c), vars(panels_h3d), vars(panels_h4a), vars(panels_h4b), vars(panels_h4c), vars(panels_h4d), vars(panels_h5a), vars(panels_h5b), vars(panels_h5c), vars(panels_h5d), vars(panels_h6a), vars(panels_h6b), vars(panels_h6c), vars(panels_h6d))
          for k, f in m.items() if k[0] == "h" and k[1:2].isdigit() and k[2:3] == "_"}
