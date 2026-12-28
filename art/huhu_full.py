"""Huhu the tiger cub from head to toe, for the Play Store pictures: the head is the app's own drawing, line for line
(mobile/tool/artlib/cast.py, mobile/lib/ui/huhu_cub.dart), on a chubby little body, cut out like a sticker.

How he stays soft: round tubes and pears, short arms that start under the chin. In every pose both arms are whole: the
full ink line, and a paw one can see (three toes, or the pads of an open paw). Flat colours, no 3D (Josh, 28 Dec 2026).

Units: his feet stand at (0, 0), he is about 103 tall. `huhu(pose)` gives an SVG group; POSES lists the poses.
    python3 art/huhu_full.py out.png     (all poses on one sheet)
"""
import math

INK, OR, DEEP, CREAM, EAR = '#2B211F', '#F39A3D', '#E5842B', '#FFF4E2', '#FDE6C4'
RED, BLUE, GREEN, GOLD, PAPER, PINK = '#C63A2F', '#234F8C', '#1E7C66', '#E9A63C', '#FFFDF8', '#F0978C'
W = 1.8  # the ink line


def shape(d, fill, w=W):
    return f'<path d="{d}" fill="{fill}" stroke="{INK}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"/>'


def line(d, w=W, col=INK):
    return f'<path d="{d}" fill="none" stroke="{col}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'


def ell(x, y, rx, ry, fill, w=0.0, turn=0):
    s = f' stroke="{INK}" stroke-width="{w}"' if w else ''
    t = f' transform="rotate({turn} {x} {y})"' if turn else ''
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}"{s}{t}/>'


# ---------------------------------------------------------------------------------------------------- soft shapes
def curve(pts, n=48):
    """a smooth curve through [pts] (Catmull-Rom): (x, y, normal x, normal y) at n + 1 places"""
    p = [pts[0], *pts, pts[-1]]
    out = []
    for k in range(n + 1):
        u = k / n * (len(pts) - 1)
        i = min(int(u), len(pts) - 2)
        t = u - i
        a, b, c, d = p[i:i + 4]

        def at(j):
            return .5 * (2 * b[j] + (c[j] - a[j]) * t + (2 * a[j] - 5 * b[j] + 4 * c[j] - d[j]) * t * t + (3 * b[j] - a[j] - 3 * c[j] + d[j]) * t ** 3)

        def dt(j):
            return .5 * ((c[j] - a[j]) + 2 * (2 * a[j] - 5 * b[j] + 4 * c[j] - d[j]) * t + 3 * (3 * b[j] - a[j] - 3 * c[j] + d[j]) * t * t)
        dx, dy = dt(0), dt(1)
        m = math.hypot(dx, dy) or 1
        out.append((at(0), at(1), -dy / m, dx / m))
    return out


def width(ws, t):
    u = t * (len(ws) - 1)
    i = min(int(u), len(ws) - 2)
    f = u - i
    f = f * f * (3 - 2 * f)
    return ws[i] * (1 - f) + ws[i + 1] * f


def tube(pts, ws, grow=0.0):
    """a limb along [pts], as thick as [ws] (half widths, from its start to its end), with round ends"""
    c = curve(pts)
    n = len(c) - 1
    L = [(x + a * (width(ws, k / n) + grow), y + b * (width(ws, k / n) + grow)) for k, (x, y, a, b) in enumerate(c)]
    R = [(x - a * (width(ws, k / n) + grow), y - b * (width(ws, k / n) + grow)) for k, (x, y, a, b) in enumerate(c)]
    r1, r0 = ws[-1] + grow, ws[0] + grow
    p = 'M' + 'L'.join(f'{x:.2f} {y:.2f}' for x, y in L)
    p += f'A{r1:.2f} {r1:.2f} 0 0 0 {R[-1][0]:.2f} {R[-1][1]:.2f}'
    p += 'L' + 'L'.join(f'{x:.2f} {y:.2f}' for x, y in reversed(R))
    return p + f'A{r0:.2f} {r0:.2f} 0 0 0 {L[0][0]:.2f} {L[0][1]:.2f}Z'


def fill(d, col):
    return f'<path d="{d}" fill="{col}"/>'


_n = [0]


def clip(d, inner):
    """[inner] only inside the shape [d]"""
    _n[0] += 1
    return f'<clipPath id="hk{_n[0]}"><path d="{d}"/></clipPath><g clip-path="url(#hk{_n[0]})">{inner}</g>'


def bands(pts, ws, at, w=2.6):
    """tiger stripes across a tail"""
    c, o = curve(pts), ''
    for t in at:
        x, y, a, b = c[round(t * (len(c) - 1))]
        r = width(ws, t) + 1
        o += line(f'M{x + a * r:.2f} {y + b * r:.2f}Q{x + b * 1.4:.2f} {y - a * 1.4:.2f} {x - a * r:.2f} {y - b * r:.2f}', w)
    return o


# ---------------------------------------------------------------------------------------------------- his parts
BLUSH = ell(-17.6, 8.6, 4.4, 2.9, '#F9A08C') + ell(17.6, 8.6, 4.4, 2.9, '#F9A08C')


def head(eyes='open', mouth='smile', x=0, y=-66, turn=0, on=''):
    o = [ell(-19.5, -21, 9.5, 9.5, OR, 1.7), ell(19.5, -21, 9.5, 9.5, OR, 1.7), ell(-19, -20, 5, 5, EAR), ell(19, -20, 5, 5, EAR),
         shape('M0 -25C16 -25 27 -16 27 -3C27 1 30 3 31 6C28 6 26 5 25 6C22 16 12 23 0 23C-12 23 -22 16 -25 6'
               'C-26 5 -28 6 -31 6C-30 3 -27 1 -27 -3C-27 -16 -16 -25 0 -25Z', OR, 1.8), BLUSH,
         line('M-5 -19.5H5M-4 -15H4M-5 -10.5H5M0 -19.5V-10.5', 2.4),
         line('M-25.5 -6.5Q-21 -6 -19 -3.5M-26 -0.5Q-22 0 -20 2M-24 5.5Q-21 5.5 -19.5 7.5', 2.2),
         line('M25.5 -6.5Q21 -6 19 -3.5M26 -0.5Q22 0 20 2M24 5.5Q21 5.5 19.5 7.5', 2.2),
         ell(0, 11, 14, 9.5, CREAM), ell(-6.5, 10, 7, 7, CREAM), ell(6.5, 10, 7, 7, CREAM)]
    if eyes == 'happy':
        o.append(line('M-13.5 -0.5Q-9.5 -5.5 -5.5 -0.5M5.5 -0.5Q9.5 -5.5 13.5 -0.5', 2.3))
    elif eyes == 'closed':
        o.append(line('M-13.5 -2.5Q-9.5 1.6 -5.5 -2.5M5.5 -2.5Q9.5 1.6 13.5 -2.5', 2.2))
    else:
        dx, dy = {'open': (0, 0), 'up': (1.2, -1.2), 'down': (-.6, 1.4)}[eyes]
        o += [ell(-9.5 + dx * .6, -2 + dy * .4, 3.8, 4.4, INK), ell(9.5 + dx * .6, -2 + dy * .4, 3.8, 4.4, INK),
              ell(-8.3 + dx, -3.7 + dy, 1.5, 1.5, '#fff'), ell(10.7 + dx, -3.7 + dy, 1.5, 1.5, '#fff')]
    o.append({'smile': line('M0 8.8V10.4M0 10.4Q-2 13 -4.6 11.6M0 10.4Q2 13 4.6 11.6', 1.3),
              'open': shape('M-5 10.4Q0 12.2 5 10.4Q4.6 18.4 0 18.6Q-4.6 18.4 -5 10.4Z', '#B4483F', 1.3) + ell(0, 16.4, 2.4, 1.5, PINK)}[mouth])
    o += [shape('M-3.4 5.4Q0 4 3.4 5.4Q2.6 8.4 0 8.8Q-2.6 8.4 -3.4 5.4Z', '#E57D84', 1.1)]
    return f'<g transform="translate({x} {y}) rotate({turn}) scale(1.1)">{"".join(o)}{on}</g>'


def soft(*parts):
    """[parts] = (path, colour, what is on it) laid on each other, each with its whole ink line: no arm may melt into
    the body (Josh, 28 Dec 2026)"""
    o = ''
    for d, col, on in parts:
        o += (f'<path d="{d}" fill="{col}"/>' + (clip(d, on) if on else '')
              + f'<path d="{d}" fill="none" stroke="{INK}" stroke-width="{W}" stroke-linejoin="round"/>')
    return o


def tail(side=1, up=0):
    """a tail that swings up beside him, dark at its tip"""
    pts = [(side * x, y + up) for x, y in ((8, -9), (24, -5), (35, -11), (36, -23), (30, -32), (35, -41))]
    ws = [3.4, 4.3, 4.7, 4.7, 4.6, 4.2]
    c = curve(pts)
    k = [(x, y) for x, y, _, _ in c[41:]]
    tip = fill(tube([k[0], k[len(k) // 2], (k[-1][0] * 1.001, k[-1][1])], [6, 6, 6]), INK)
    return tube(pts, ws), OR, bands(pts, ws, (.34, .49, .64)) + tip


PEAR = 'M0 -50C10 -50 13.500 -44 16 -36C19 -27 22 -21 22 -13.500C22 -4 13 -.5 0 -.5C-13 -.5 -22 -4 -22 -13.500C-22 -21 -19 -27 -16 -36C-13.500 -44 -10 -50 0 -50Z'
BELLY = ell(0, -14.500, 13.500, 14, CREAM) + line('M-24 -25.500Q-19 -26.500 -15.600 -24.600M-25 -18.500Q-20.500 -19.600 -17.200 -17.700M24 -25.500Q19 -26.500 15.600 -24.600M25 -18.500Q20.500 -19.600 17.200 -17.700', 2.3)
CHIN = f'<path d="M-24 -52H24V-37Q0 -28 -24 -37Z" fill="{DEEP}" opacity=".5"/>'


def torso(coat=None):
    return PEAR, coat or OR, (BELLY if not coat else '') + (CHIN if not coat else '')


def arm(*pts, col=OR, thin=False):
    """a short arm from under the chin; it grows into a round paw"""
    ws = [6.4, 6.3, 6.6, 7.4] if not thin else [6.4, 6, 5.6, 5.4]
    return tube(list(pts), ws), col, ''


def rest(side=-1):
    """the arm that has nothing to do: it hangs at his side, over the body, the paw in sight"""
    s = side
    return (soft(arm((s * 11, -42), (s * 18, -36), (s * 25, -28), (s * 30, -19)))
            + f'<g transform="translate({s * 30.5} -18.500) rotate({-s * 30})">{line("M-2.400 6v-2.700M2.400 6v-2.700", 1.4)}</g>')


def pads(x, y, turn=0, k=1.0):
    """the pink of an open paw"""
    return (f'<g transform="translate({x} {y}) rotate({turn}) scale({k})">' + shape('M0 -.6C2.400 -.6 3.800 1.200 3.600 2.800C3.400 4.400 1.600 4.200 0 4.200C-1.600 4.200 -3.400 4.400 -3.600 2.800C-3.800 1.200 -2.400 -.6 0 -.6Z', PINK, 0)
            + ell(-3.900, -1.900, 1.350, 1.650, PINK, turn=-28) + ell(0, -3.600, 1.400, 1.750, PINK) + ell(3.900, -1.900, 1.350, 1.650, PINK, turn=28) + '</g>')


# how far each pose reaches to his left, in units (the words on the picture keep clear of it)
REACH = {'wave': 53, 'walk': 45, 'read': 40, 'think': 45, 'calm': 57, 'exam': 63, 'work': 55, 'talk': 45}


def paw(x, y, turn=0, r=7):
    """a round paw over the thing it holds"""
    return f'<g transform="translate({x} {y}) rotate({turn})">{ell(0, 0, r, r * .92, OR, W)}{line(f"M-2.400 {r * .84:.2f}v-2.700M2.400 {r * .84:.2f}v-2.700", 1.4)}</g>'


def feet(l=(-11, 0, 0), r=(11, 0, 0)):
    """he stands: two plump feet"""
    return ''.join(f'<g transform="translate({x} {y - 5.4}) rotate({t})">{ell(0, 0, 10, 6.4, OR, W)}{line("M-2.700 6v-2.900M2.700 6v-2.900", 1.3)}</g>' for x, y, t in (l, r))


def soles(l=(-16, -7.5, -16), r=(16, -7.5, 16)):
    """he sits: the soles of his feet look at you"""
    return ''.join(f'<g transform="translate({x} {y}) rotate({t})">{ell(0, 0, 9.4, 10, OR, W)}{pads(0, 1, 0, 1.45)}</g>' for x, y, t in (l, r))


def spark(x, y, r, c=GOLD):
    k = r * .28
    return f'<path d="M{x} {y - r}Q{x + k * .6} {y - k * .6} {x + r} {y}Q{x + k * .6} {y + k * .6} {x} {y + r}Q{x - k * .6} {y + k * .6} {x - r} {y}Q{x - k * .6} {y - k * .6} {x} {y - r}Z" fill="{c}"/>'


SCARF = (shape('M-17 -45Q0 -33.500 17 -45Q20.500 -41 18 -36.500Q0 -25 -18 -36.500Q-20.500 -41 -17 -45Z', RED))


def book(x, y, turn, k=1.0):
    return (f'<g transform="translate({x} {y}) rotate({turn}) scale({k})">{shape("M-11 -14H9.500Q12 -14 12 -11.500V14H-9Q-11 14 -11 12Z", BLUE)}{shape("M-11 12Q-11 10 -9 10H12V14H-9Q-11 14 -11 12Z", PAPER, 1.4)}'
            f'<text x=".6" y="3.600" text-anchor="middle" font-family="S" font-size="14" fill="{CREAM}">学</text></g>')


def p_wave():
    """the poster: a jump for joy, the book in the air, come along!"""
    end = shape('M-4 -33L7 -32Q9 -23 4.500 -15.500Q-1 -14 -6 -17Q-2 -25 -4 -33Z', RED)
    b = soft(tail(-1, -3), arm((-10, -39), (-24, -37), (-35, -43), (-44, -56)), arm((10, -39), (24, -37), (35, -43), (44, -56)), torso())
    return (f'<g transform="translate(0 -9)">{b}{soles((-17, -4, -30), (17, -4, 30))}{pads(-44.300, -56.500, -32, 1.15)}{end}{SCARF}{head("happy", "open", y=-67, turn=-4)}'
            f'{book(49, -74, 10)}{paw(45, -58, 196, 7.6)}</g>')


def p_walk():
    """Home: off to school with a satchel, a flag for today's stop"""
    strap = line('M-12 -43Q-1 -36 13 -17', 4.4) + line('M-12 -43Q-1 -36 13 -17', 2.1, '#6F90C4')
    bag = (f'<g transform="translate(14 -14) rotate(-5)">{shape("M-9.500 -8H9.500Q12 -8 12 -5.500V5Q12 8.500 8.500 8.500H-8.500Q-12 8.500 -12 5V-5.500Q-12 -8 -9.500 -8Z", BLUE)}'
           f'{shape("M-9.500 -8H9.500Q12 -8 12 -5.500V-1Q6 3 0 3Q-6 3 -12 -1V-5.500Q-12 -8 -9.500 -8Z", "#2F63A8", 1.5)}{ell(0, 2.600, 1.900, 1.900, GOLD, 1.2)}</g>')
    flag = line('M41 -6V-100', 5) + line('M41 -6V-100', 2.1, '#A9774A') + shape('M41 -99Q49 -104 55 -98Q60 -94 66 -97Q63 -89 65 -83Q59 -80 53 -84Q47 -88 41 -83Z', RED)
    return (soft(tail(-1, 1), arm((10, -40), (21, -36), (31, -34), (40, -37)), torso()) + strap + bag + rest() + feet((-12, 0, 6), (11, 0, 0)) + head('open', 'open', y=-66, turn=4) + flag + paw(41, -37))


def p_read():
    """a chapter in pictures: lost in a picture book"""
    bk = (shape('M0 -11Q-13 -18 -28 -13.500V-36Q-13 -41 0 -34Q13 -41 28 -36V-13.500Q13 -18 0 -11Z', RED)
          + shape('M0 -14.500Q-12 -20.500 -25 -16.800V-37.500Q-12 -42 0 -36Q12 -42 25 -37.500V-16.800Q12 -20.500 0 -14.500Z', PAPER, 1.4) + line('M0 -36V-15', 1.3)
          + ell(-17, -33, 3, 3, GOLD) + f'<path d="M-23 -20Q-18 -30 -13.500 -24Q-9 -29.500 -3.500 -19.800Q-12 -22.800 -23 -20Z" fill="{GREEN}"/>'
          + line('M6.500 -31Q13 -33.500 20 -32M6.500 -26Q13 -28.500 20 -27M6.500 -21.300Q11 -23.200 15 -22.900', 1.7, '#A39A93'))
    return (soft(tail(1), arm((-10, -41), (-20, -38), (-27, -33), (-29, -25)), arm((10, -41), (20, -38), (27, -33), (29, -25)), torso()) + head('down', 'open', y=-66, turn=3)
            + bk + paw(-28, -24, 20) + paw(28, -24, -20) + soles((-13, -5.5, -14), (13, -5.5, 14)))


def p_think():
    """a quiz: hm, which one is it?"""
    q = f'<g transform="translate(49 -82) rotate(12)">' + line('M-6 -7Q-5.600 -14 .6 -14Q7.300 -13.600 6.800 -7.300Q6.200 -2.600 .6 -.4V3', 7.6, CREAM) + line('M-6 -7Q-5.600 -14 .6 -14Q7.300 -13.600 6.800 -7.300Q6.200 -2.600 .6 -.4V3', 4.4, RED) + ell(.6, 10.500, 2.8, 2.8, RED) + '</g>'
    return (q + soft(tail(-1, 2), arm((10, -38), (21, -31), (31, -32), (37, -41), (34, -52)), torso()) + rest() + soles()
            + head('up', 'smile', x=-1, y=-66, turn=-8) + paw(31.500, -52.500, 165, 7.6))


def p_calm():
    """the Soul Sea: sitting still, his words in a ring around him"""
    ring = f'<circle cx="0" cy="-48" r="50" fill="#FFEBD0"/><circle cx="0" cy="-48" r="50" fill="none" stroke="#D2A878" stroke-width="1.1"/>'
    for i in range(24):
        a = math.pi * (.95 + 1.1 * i / 23)
        r = 1.4 + (i * 7 % 3) * .8
        ring += ell(round(50 * math.cos(a), 2), round(-48 + 50 * math.sin(a), 2), r, r, '#B9813A')
    lap = 'M0 -11C-11 -17 -27 -17 -31 -8C-33 0 -22 2 0 2C22 2 33 0 31 -8C27 -17 11 -17 0 -11Z'
    toes = ''.join(f'<g transform="translate({x} -3) rotate({t})">{ell(0, 0, 9.4, 5.4, OR, W)}{line(f"M{q * 8.900} -1.700h{-q * 2.700}M{q * 9} 1.500h{-q * 2.700}", 1.3)}</g>' for x, t, q in ((8.500, 6, 1), (-8.500, -6, -1)))
    return (ring + soft(torso(), arm((-12, -42), (-19, -36), (-25, -27), (-28, -16)), arm((12, -42), (19, -36), (25, -27), (28, -16)), (lap, OR, '')) + toes + head('closed', 'smile', y=-66)
            + paw(-27.500, -14.500, 12) + paw(27.500, -14.500, -12))


def p_exam():
    """a mock exam: headband on, pencil ready, you can do this!"""
    pencil = (f'<g transform="translate(43 -46) rotate(5)">{shape("M-6 -42H6V27L1.200 41Q0 43 -1.200 41L-6 27Z", GOLD)}{shape("M-6 27Q-3 24.500 0 27Q3 24.500 6 27L1.200 41Q0 43 -1.200 41Z", "#FBE3BE", 1.5)}'
              f'{ell(0, 39.500, 1.500, 2.500, INK)}{shape("M-6 -42V-46Q-6 -51.500 0 -51.500Q6 -51.500 6 -46V-42Z", "#E57D84")}{line("M-2 -37V21", 1.6, "#F6CF86")}</g>')
    band = (shape('M23 -14Q33 -20 37 -12Q33 -10 30 -9.500Q36 -5 33 1Q26 -2 23 -9Z', RED, 1.6)
            + shape('M-22.500 -14.500Q-12 -23.500 0 -24.500Q12 -23.500 22.500 -14.500L25.300 -9.500Q13 -18.500 0 -19Q-13 -18.500 -25.300 -9.500Z', RED, 1.7))
    fist = paw(-41, -49.500, 172, 7.8)
    return (soft(tail(-1, 2), arm((-10, -41), (-24, -34), (-36, -36), (-41, -48)), arm((10, -41), (22, -36), (33, -35), (42, -39)), torso()) + feet() + fist + head('open', 'open', y=-66, turn=-4, on=band)
            + pencil + paw(42, -39) + line('M-52 -58L-56.500 -62M-45 -63.500L-46.500 -69.500', 2.3, RED))


def p_work():
    """BCT: a jacket, a tie and a case, a friendly greeting"""
    navy = '#1B3F72'
    suit = (shape('M-10 -52L0 -20L10 -52Z', PAPER, 1.6) + line('M0 -20V2', 1.6) + shape('M-17 -52L-9.500 -52L0 -20Q-11 -28 -17 -42ZM17 -52L9.500 -52L0 -20Q11 -28 17 -42Z', navy, 1.6)
            + shape('M-2.600 -44H2.600L1.900 -37L3.500 -28L0 -23L-3.500 -28L-1.900 -37Z', RED, 1.4) + ell(5, -14, 1.5, 1.5, GOLD) + ell(5, -8, 1.5, 1.5, GOLD))
    case = (line('M27 -19V-21Q27 -25.500 31.500 -25.500H38.500Q43 -25.500 43 -21V-19', 5) + line('M27 -19V-21Q27 -25.500 31.500 -25.500H38.500Q43 -25.500 43 -21V-19', 2, '#A9774A')
            + shape('M18 -15.500Q18 -19.500 22 -19.500H48Q52 -19.500 52 -15.500V-3.500Q52 .500 48 .500H22Q18 .500 18 -3.500Z', '#9A6431') + line('M18 -10.500Q35 -7 52 -10.500', 1.6) + shape('M31.500 -12H38.500V-5.500H31.500Z', GOLD, 1.4))
    coat = soft(tail(-1), arm((-10, -41), (-24, -38), (-35, -43), (-42, -54), col=BLUE), arm((10, -41), (22, -39), (31, -34), (35, -28), col=BLUE, thin=True), (PEAR, BLUE, suit))
    return (coat + feet() + ell(-42.500, -55.500, 7.8, 7.8, OR, W) + pads(-42.700, -56, -28, 1.15) + case + paw(35, -26) + head('open', 'open', y=-66, turn=4))


def p_talk():
    """the client on the line: a headset, and good words"""
    hs = (line('M-27 -5Q-30 -31.500 0 -31.500Q30 -31.500 27 -5', 5.4) + line('M-27 -5Q-30 -31.500 0 -31.500Q30 -31.500 27 -5', 2.4, '#6F90C4')
          + shape('M-25 -8Q-34 -9 -34 0Q-34 8 -25 8Z', BLUE) + shape('M25 -8Q34 -9 34 0Q34 8 25 8Z', BLUE) + line('M-30 7.500Q-27 20 -12 19', 1.9) + ell(-10.500, 18.700, 2.9, 2.2, INK))
    bubble = (shape('M41 -108H56Q62 -108 62 -102V-92Q62 -86 56 -86H49Q45 -86 40 -79Q41.500 -85 40 -86.500Q35 -88 35 -92V-102Q35 -108 41 -108Z', PAPER, 1.7) + line('M42 -100.500H55M42 -93.500H50', 2.6, BLUE))
    return (soft(tail(-1, 2), arm((10, -40), (24, -37), (35, -42), (44, -53)), torso()) + pads(44.300, -53.500, 30, 1.15) + rest() + soles() + head('happy', 'open', y=-66, turn=4, on=hs) + bubble)


POSES = {'wave': p_wave, 'walk': p_walk, 'read': p_read, 'think': p_think, 'calm': p_calm, 'exam': p_exam, 'work': p_work, 'talk': p_talk}


def huhu(pose, x, y, h, shadow='rgba(60,20,20,.18)', rim='#FFFDF8'):
    """[pose] with his feet at ([x], [y]) and a height of [h], cut out like a sticker with a [rim]"""
    k = h / 103
    s = ell(0, 0, 27, 3.2, shadow) if shadow else ''
    f = (f'<filter id="rim{pose}" filterUnits="userSpaceOnUse" x="-90" y="-130" width="180" height="145" color-interpolation-filters="sRGB">'
         f'<feGaussianBlur in="SourceAlpha" stdDeviation="2.7"/>'
         f'<feComponentTransfer result="a"><feFuncA type="linear" slope="{13 * k:.1f}" intercept="{.5 - .075 * 13 * k:.2f}"/></feComponentTransfer><feFlood flood-color="{rim}"/><feComposite in2="a" operator="in"/>'
         f'<feMerge><feMergeNode/><feMergeNode in="SourceGraphic"/></feMerge></filter>')
    return f'<g transform="translate({x} {y}) scale({k:.4f})">{f}{s}<g filter="url(#rim{pose})">{POSES[pose]()}</g></g>'


if __name__ == '__main__':
    import sys

    from flat_scene import shoot
    sheet = ''.join(huhu(p, 200 + 400 * (i % 4), 430 + 480 * (i // 4), 350) for i, p in enumerate(POSES))
    shoot([(sys.argv[1], f'<body style="margin:0;background:#E6CBCF"><svg width="1600" height="960">{sheet}</svg></body>')], 1600, 960)
