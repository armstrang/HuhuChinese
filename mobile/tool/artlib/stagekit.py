"""Pieces the story pictures share (panels.py and one panels_h<level>.py per level): rooms, windows, boards, clocks,
tables, speech and thought bubbles, price tags. 360 x 200 units; people stand with their feet near y = 197.

[at] notes where a word is seen while a picture is drawn: `make_art.py --marks h1-01` prints the chapter's `mark:` lines
for content/lesson, so the ring always sits on the thing that was drawn."""

import functools
import json
import math
import os

from .ink import (INK, WHITE, SEAL, INDIGO, OCHRE, JADE, SUN, WOOD, WOOD_D, SKYW, GREY, GREY_L, LEAF, ORANGE, circ, ell, rect,
                  path, line, flat, dot, tr)
from . import cast
from .wordbase import W
from .panels import PW, PH, SKY, sign, area

MARKS = []  # (word, x, y, rx, ry, own) of the picture being drawn


# words one can't point at: their picture is shown whole, a ring on one thing in it would teach the wrong meaning
PLAIN = set("""要求 需要 而且 注意 应该 担心 如果 刚刚 记 后来 同意 半天 好久 放心 把 安全 收 受 一般 接 遇到 突然 愿意 参加 行 明白 回答 一定 小心 发现 奇怪
    打算 出生 的话 除了 热情 过节 或者 主要 讲 帮助 关于 文化 常 急 忘记 刚 刚才 比较 决定 节 提高 水平 方便 马上 当然 只能 怎么办 可是 着急 变 变化 只要 特别 最好 只是 一直 以前
    别的 差不多 终于 听说 声 一边 最近 健康 习惯 办法 才 坚持 完成 解决 结束 大概 合适 还 为 开心 生气 地点 急
    寿命 长寿 中旬 才能 保健 古迹 打动 日后 往后 母 外交 学会 当初 前景 文科 严 层面 平方 平方米 秩序 文明 事务 恰好 一向 回头 迈 明明 畅通 至于 虽 好不 率 十足 场景 清晰 通用 即便 就算 特意 以便 设想 策划 未必""".split())


def at(word, x=None, y=None, rx=None, ry=None, own=False):
    """the word(s) is seen here; draws nothing. Without a place: the whole picture, no ring (a word one can't point at).
    own: the line only holds its hanzi inside another word (海 in 苏海蜜), so its own example is read with it"""
    for w in word.split():
        MARKS.append((w, None, None, None, None, own) if w in PLAIN else (w, x, y, rx, ry or rx, own))
    return ""


def unseen(body):
    """people inside a photo or a bubble are not characters of the scene; body = a function that draws them"""
    n = len(cast.SEEN)
    s = body()
    del cast.SEEN[n:]
    return s


BOXES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "boxes.json")


@functools.lru_cache(None)
def _boxes():
    if not os.path.isfile(BOXES):
        return {}
    with open(BOXES, encoding="utf-8") as f:
        return json.load(f)


def _box(h):
    """the ink box of a word picture in its 128 units: measured once (cairosvg + Pillow), kept in boxes.json"""
    if h not in _boxes():
        import io
        import cairosvg
        from PIL import Image
        from .ink import svg
        im = Image.open(io.BytesIO(cairosvg.svg2png(bytestring=svg(unseen(W[h]), 128, 128, bg="").encode(), output_width=512)))
        b = im.getchannel("A").point(lambda v: 255 if v > 90 else 0).getbbox()  # the soft shadow does not count
        _boxes()[h] = [round(v / 4, 1) for v in b]
        with open(BOXES, "w", encoding="utf-8") as f:
            json.dump(dict(sorted(_boxes().items())), f, ensure_ascii=False, separators=(",", ":"))
    return _boxes()[h]


def wd(h, cx, base, w):
    """a word picture standing at y = base, w units wide (its ink, not its paper)"""
    x0, y0, x1, y1 = _box(h)
    k = w / (x1 - x0)
    return unseen(lambda: tr(W[h](), cx - (x0 + x1) / 2 * k, base - y1 * k, k))


def wc(h, cx, cy, size):
    """a word picture centred on (cx, cy), its longer side = size (in a bubble, on a poster)"""
    x0, y0, x1, y1 = _box(h)
    k = size / max(x1 - x0, y1 - y0)
    return unseen(lambda: tr(W[h](), cx - (x0 + x1) / 2 * k, cy - (y0 + y1) / 2 * k, k))


# ---------------------------------------------------------------- rooms
def room(wall="#F4E9D8", floor="#E6D3B5", fy=150):
    return area(-4, -4, PW + 8, fy + 4, wall) + area(-4, fy, PW + 8, PH - fy + 8, floor) + line(f"M0 {fy}H{PW}", 1.6)


def outside(sky=SKY, ground="#E3DACB", fy=150):
    return area(-4, -4, PW + 8, fy + 4, sky) + area(-4, fy, PW + 8, PH - fy + 8, ground) + line(f"M0 {fy}H{PW}", 1.6)


def sun(cx, cy, r=11):
    rays = "".join(f"M{cx + math.cos(a) * (r * 1.35):.1f} {cy + math.sin(a) * (r * 1.35):.1f}"
                   f"L{cx + math.cos(a) * (r * 1.8):.1f} {cy + math.sin(a) * (r * 1.8):.1f}" for a in
                   (i * math.pi / 4 for i in range(8)))
    return circ(cx, cy, r, SUN, 1.8) + line(rays, max(1.2, r * .18))


def moon(cx, cy, r=11):
    return path(f"M{cx + r * .3:.1f} {cy - r}A{r} {r} 0 1 0 {cx + r} {cy + r * .35:.1f}A{r * .8:.1f} {r * .8:.1f} 0 0 1 "
                f"{cx + r * .3:.1f} {cy - r}Z", "#F3D98A", 1.8)


def cloud(cx, cy, s=1.0, fill=WHITE):
    return tr(path("M-22 10Q-32 9 -30 0Q-28 -8 -19 -6Q-16 -18 -3 -17Q8 -16 10 -7Q22 -10 25 0Q26 10 16 10Z", fill, 1.8), cx, cy, s)


def drops(x0, y0, x1, y1, step=18):
    out = ""
    for r, y in enumerate(range(int(y0), int(y1), step)):
        for x in range(int(x0) + (r % 2) * step // 2, int(x1), step):
            out += f"M{x} {y}l-3 8"
    return line(out, 1.8, INDIGO)


def flakes(x0, y0, x1, y1, step=24):
    out = ""
    for r, y in enumerate(range(int(y0), int(y1), step)):
        for x in range(int(x0) + (r % 2) * step // 2, int(x1), step):
            out += circ(x + (x * 7 + y * 5) % 11 - 5, y + (x * 5 + y * 3) % 13 - 6, 2.3, WHITE, 1)
    return out


def window(x, y, w, h, kind="day"):
    """a window with its weather or hour: day, morning, afternoon, night, rain, snow"""
    fill = {"morning": "#F8E3C4", "afternoon": "#CFE3F2", "night": "#2F3E66", "rain": "#C3CCD4", "snow": "#D5E0EA"}.get(kind, SKYW)
    s = rect(x, y, w, h, WOOD_D, 2) + rect(x + 4, y + 4, w - 8, h - 8, fill, 1, 1.4)
    cx, cy = x + w / 2, y + h / 2
    if kind == "morning":
        g = h * .28
        s += sun(cx, y + h - g - 1, min(w, h) * .14) + area(x + 4.8, y + h - g, w - 9.6, g - 4.8, "#A9C79B") + line(f"M{x + 4} {y + h - g}H{x + w - 4}", 1.4)
    elif kind in ("day", "afternoon"):
        s += sun(x + w * .7, y + h * .3, min(w, h) * .1)
    elif kind == "night":
        s += moon(cx - 2, cy, min(w, h) * .19) + dot(x + 12, y + 14, 1.2, SUN) + dot(x + w - 12, y + h - 14, 1.2, SUN)
    elif kind == "rain":
        s += cloud(cx, y + 16, .55, GREY_L) + drops(x + 13, y + 26, x + w - 6, y + h - 12, 12)
    elif kind == "snow":
        s += flakes(x + 12, y + 12, x + w - 6, y + h - 6, 13)
    return s + (line(f"M{cx} {y + 4}V{y + h - 4}M{x + 4} {cy}H{x + w - 4}", 1.6) if kind not in ("morning", "night") else "")


def board(x, y, w, h, text="", size=20, fill="#2F4A3C"):
    return (rect(x, y, w, h, WOOD_D, 3) + rect(x + 4, y + 4, w - 8, h - 8, fill, 1, 1.4)
            + (sign(text, x + w / 2, y + h / 2 + size * .37, size) if text else ""))


def clock(cx, cy, r, hh, mm=0):
    """hh None = a clock without hands: what time?"""
    s = circ(cx, cy, r, WHITE, 2.4)
    for i in range(12):
        a = i * math.pi / 6
        s += line(f"M{cx + math.sin(a) * r * .8:.1f} {cy - math.cos(a) * r * .8:.1f}L{cx + math.sin(a) * r * .9:.1f} "
                  f"{cy - math.cos(a) * r * .9:.1f}", 2.2 if i % 3 == 0 else 1.1)
    if hh is None:
        return s + sign("？", cx, cy + r * .42, r * 1.1, SEAL)
    a, b = (hh % 12 + mm / 60) * math.pi / 6, mm * math.pi / 30
    return (s + line(f"M{cx} {cy}L{cx + math.sin(a) * r * .46:.1f} {cy - math.cos(a) * r * .46:.1f}", max(2.4, r * .13))
            + line(f"M{cx} {cy}L{cx + math.sin(b) * r * .7:.1f} {cy - math.cos(b) * r * .7:.1f}", max(1.8, r * .08), SEAL)
            + dot(cx, cy, max(1.6, r * .08)))


def table(x0, x1, y, fill=WOOD, legs=True):
    s = line(f"M{x0 + 12} {y + 6}V200M{x1 - 12} {y + 6}V200", 4) if legs else ""
    return s + rect(x0 + 5, y + 6, x1 - x0 - 10, 16, WOOD_D, 1) * legs + rect(x0, y, x1 - x0, 8, fill, 2)


def counter(x0, x1, y, fill=WOOD_D):
    return rect(x0 + 4, y, x1 - x0 - 8, 206 - y, fill, 1) + rect(x0, y - 4, x1 - x0, 8, WOOD, 2)


def building(x, y, w, h, text, wall="#F6EFE6", band=SEAL, door=True, win=True):
    """a building with its name on a band; x = left, y = the ground"""
    k = min(18, (w - 8) / max(1, len(text)))
    n = max(2, int(w // 34))
    gap = (w - n * 16) / (n + 1)
    s = rect(x, y - h, w, h, wall, 2) + rect(x, y - h, w, k + 8, band, 2) + sign(text, x + w / 2, y - h + 4 + k * .87, k)
    top = y - h + k + 8
    for r in range((max(0, int((y - 34 - top) // 22)) or (1 if y - 30 - top > 14 else 0)) if win else 0):
        for c in range(n):
            s += rect(x + gap + c * (16 + gap), top + 8 + r * 22, 16, 13, SKYW, 1, 1.2)
    return s + (rect(x + w / 2 - 11, y - 27, 22, 27, "#7A5A2E", 1, 1.6) + dot(x + w / 2 + 6, y - 13, 1.4, SUN) if door else "")


def tree(cx, base, s=1.0):
    return tr(rect(-4, -20, 8, 20, "#A4714A", 1, 1.8) + circ(0, -46, 17, LEAF, 1.8) + circ(-12, -30, 12, LEAF, 1.8)
              + circ(12, -30, 12, LEAF, 1.8), cx, base, s)


# ---------------------------------------------------------------- what is said and thought
def say(cx, cy, w, h, tx, ty, body="", text="", size=17, fill=WHITE, ink=INK):
    """a speech bubble with its tail towards (tx, ty): a drawing, or hanzi of the dialogue"""
    bx = max(cx - w / 2 + 15, min(cx + w / 2 - 15, tx))
    e, d = (cy + h / 2, -1) if ty > cy else (cy - h / 2, 1)
    s = rect(cx - w / 2, cy - h / 2, w, h, fill, min(14, h / 2), 1.8)
    s += path(f"M{bx - 7:g} {e:g}L{tx:g} {ty:g}L{bx + 7:g} {e:g}", fill, 1.8)
    s += flat(f"M{bx - 7:g} {e + d * 3:g}H{bx + 7:g}V{e - d * .4:g}H{bx - 7:g}Z", fill)
    return s + body + (sign(text, cx, cy + size * .37, size, ink) if text else "")


def think(cx, cy, w, h, tx, ty, body=""):
    """a thought: what someone wants"""
    dx, dy = tx - cx, ty - cy
    n = math.hypot(dx, dy) or 1
    ux, uy = dx / n, dy / n
    return (circ(tx, ty, 3, WHITE, 1.6) + circ(tx - ux * 10, ty - uy * 10, 5, WHITE, 1.6)
            + rect(cx - w / 2, cy - h / 2, w, h, WHITE, min(w, h) * .42, 1.8) + body)


def ask(cx, cy, tx, ty):
    """the bubble of a question"""
    q = (path(f"M{cx - 6} {cy - 6}Q{cx - 5} {cy - 12} {cx + .5} {cy - 12}Q{cx + 7} {cy - 12} {cx + 7} {cy - 5.5}"
              f"Q{cx + 7} {cy - .5} {cx + .5} {cy + 1.5}V{cy + 5}", "none", 3.6).replace(INK, SEAL)
         + f'<circle cx="{cx + .5}" cy="{cy + 11}" r="2.4" fill="{SEAL}"/>')
    return say(cx, cy, 44, 38, tx, ty, q)


def heart(cx, cy, s=1.0):
    return tr(path("M0 11C-15 2 -14 -10 -6 -10Q-1 -10 0 -5Q1 -10 6 -10C14 -10 15 2 0 11Z", "#D9534F", 1.8), cx, cy, s)


def cross(cx, cy, r=9):
    return line(f"M{cx - r} {cy - r}L{cx + r} {cy + r}M{cx + r} {cy - r}L{cx - r} {cy + r}", 8, WHITE) + \
        line(f"M{cx - r} {cy - r}L{cx + r} {cy + r}M{cx + r} {cy - r}L{cx - r} {cy + r}", 4.4, SEAL)


def tag(text, cx, cy, size=13, fill="#FBEFCB"):
    """a price tag"""
    w = size * len(text) + 14
    return rect(cx - w / 2, cy - size * .75, w, size * 1.5, fill, 3, 1.6) + sign(text, cx, cy + size * .37, size, INK)


def lantern(cx, y=0, drop=12):
    return (line(f"M{cx} {y}V{y + drop}", 1.6) + ell(cx, y + drop + 11, 11, 12, SEAL, 1.8)
            + line(f"M{cx - 5} {y + drop}V{y + drop + 22}M{cx + 5} {y + drop}V{y + drop + 22}", 1, SUN)
            + line(f"M{cx} {y + drop + 23}V{y + drop + 30}", 1.6))


def chair(x, base, s=1.0, flip=False):
    return tr(rect(-14, -62, 7, 60, WOOD_D, 2, 1.8) + rect(-14, -32, 34, 7, WOOD, 2, 1.8) + rect(13, -26, 6, 24, WOOD_D, 2, 1.8),
              x, base, s, flip=flip)


def book(cx, cy, w, h, text="", fill=INDIGO):
    k = min(h * .4, (w - 6) / max(1, len(text)))
    return (rect(cx - w / 2, cy - h / 2, w, h, fill, 2, 1.8) + line(f"M{cx - w / 2 + 4} {cy - h / 2}V{cy + h / 2}", 1.2)
            + (sign(text, cx + 2, cy + k * .37, k) if text else ""))
