"""The pictures of the simulations and the HSKK photos: a small coloured scene each (Josh, 27 Dec 2026: clearer, and
really beautiful in colour). A scene = a flat place drawn here (road, table, room, field…) + the thing or person asked
about, large in front. The things are Fluent Emoji Flat bodies (Microsoft, MIT; content/mock/scenes.json), people with
black hair; the places, the meeting, the glass of water, the metro and the like are drawn here.

  python3 mobile/tool/exam_pics.py            draws every picture a bank uses again → mobile/assets/scenes/<name>.webp
  python3 mobile/tool/exam_pics.py --sheet F  one contact sheet of them all (look at it)

Rules: one subject, at least two thirds of the picture; nothing else that a question could ask about (no sun, cloud,
clock, window or animal in a place); no text except ¥; when only the answer of a question would show a
person, a wrong choice shows one too (nothing may give the answer away); the corners stay calm (the letter A–F stands there); he/she in a
sentence = a man/woman in the picture. A scene without an entry in PICS stands on a plain ground, so any name in
scenes.json works. The drawing runs in Chromium through node (playwright), as art/make_badges.js does."""
import json
import math
import os
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PARTS = os.path.join(ROOT, 'content', 'mock', 'scenes.json')
OUT = os.path.join(ROOT, 'mobile', 'assets', 'scenes')
SIZE = 400

_parts = None


def parts():
    global _parts
    if _parts is None:
        _parts = json.load(open(PARTS, encoding='utf8'))
    return _parts


# ------------------------------------------------------------------------------------------------------------ pieces
def r(x, y, w, h, c, rx=0):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{c}"/>'


def o(x, y, rad, c, ry=None):
    return f'<ellipse cx="{x}" cy="{y}" rx="{rad}" ry="{ry or rad}" fill="{c}"/>'


def p(d, c, more=''):
    return f'<path d="{d}" fill="{c}" {more}/>'


def ln(d, c, w=1.5):
    return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'


def it(name, x, y, s, flip=False, rot=0):
    """a thing [s] units wide, its middle at x, y"""
    t = f'translate({x} {y})' + (f' rotate({rot})' if rot else '') + (' scale(-1 1)' if flip else '')
    return f'<g transform="{t}"><svg x="{-s / 2}" y="{-s / 2}" width="{s}" height="{s}" viewBox="0 0 32 32">{parts()[name]}</svg></g>'


# ------------------------------------------------------------------------------------------------------------ places
def road(sky='#CDEBF8'):
    return (r(0, 0, 100, 100, sky) + p('M0 58 Q22 40 46 54 T100 46 V80 H0Z', '#B5DEC0') + p('M0 66 Q30 54 60 64 T100 60 V82 H0Z', '#8CCB9C')
            + r(0, 74, 100, 26, '#7F8A9C') + ''.join(r(x, 90, 14, 2.6, '#FFFFFF', 1.3) for x in (4, 30, 56, 82)))


def rail():
    return (r(0, 0, 100, 100, '#D3ECF9') + p('M0 56 Q25 38 52 52 T100 44 V80 H0Z', '#B5DEC0') + p('M0 68 Q35 56 100 64 V100 H0Z', '#8CCB9C')
            + r(0, 86, 100, 14, '#7DBB8E'))


def air():
    return r(0, 0, 100, 100, '#8FD0F3') + o(50, 104, 46, '#B9E3F8', 20) + o(8, 100, 24, '#D8F0FB', 14) + o(92, 100, 26, '#D8F0FB', 15)


def sea():
    return r(0, 0, 100, 100, '#CDEBF8') + r(0, 60, 100, 40, '#57B4DF') + ln('M6 74h12M70 70h16M30 90h16M74 88h12', '#A9DDF3', 2)


def town(sky='#D6EEF9', sil='#B7DAEB'):
    return (r(0, 0, 100, 100, sky) + r(2, 40, 14, 44, sil) + r(18, 52, 10, 32, sil) + r(74, 48, 11, 36, sil) + r(87, 36, 12, 48, sil)
            + r(0, 80, 100, 20, '#8CCB9C') + r(0, 90, 100, 10, '#D9DDE4'))


def table(wall='#FBE6C8', top='#C98B56', edge='#A96F40'):
    return r(0, 0, 100, 100, wall) + r(0, 72, 100, 5, edge) + r(0, 77, 100, 23, top)


def room(wall='#F7DCCB', floor='#D9A777', rug='#E98A6D'):
    return (r(0, 0, 100, 100, wall) + r(0, 74, 100, 26, floor) + r(0, 72, 100, 2.4, '#FFFFFF')
            + o(50, 88, 42, rug, 8))


def grass(sky='#CDEBF8'):
    return (r(0, 0, 100, 100, sky) + o(10, 54, 13, '#86C596', 15) + o(27, 58, 10, '#9AD2A8', 11) + o(90, 53, 14, '#86C596', 16)
            + o(74, 58, 10, '#9AD2A8', 11) + r(0, 62, 100, 38, '#7CC48C') + r(0, 78, 100, 22, '#6DB87F'))


def court(c='#F2A65E', d='#E08F45', wall='#FCE7CF'):
    return r(0, 0, 100, 100, wall) + r(0, 66, 100, 34, c) + ln('M0 80h100M50 66v34', '#FFFFFF', 1.6) + r(0, 64, 100, 3, d)


def halo(bg='#FCE3B8', c='#FFF3D9'):
    return r(0, 0, 100, 100, bg) + o(50, 50, 42, c)


def desk(wall='#D5E8F4', top='#C98B56'):
    return r(0, 0, 100, 100, wall) + r(0, 74, 100, 5, '#A96F40') + r(0, 79, 100, 21, top)


def office(wall='#DCE6F3'):
    return (r(0, 0, 100, 100, wall) + r(10, 14, 16, 50, '#C6D5E8', 2) + r(74, 14, 16, 50, '#C6D5E8', 2) + r(0, 78, 100, 22, '#A8B9D2'))


def night():
    return r(0, 0, 100, 100, '#3B3F73') + r(0, 78, 100, 22, '#565A96') + r(0, 76, 100, 2.4, '#7075B4')


def wet():
    return r(0, 0, 100, 100, '#A9C4DA') + r(0, 78, 100, 22, '#8AA9C4') + o(28, 90, 16, '#C4DBEB', 3.4) + o(74, 94, 13, '#C4DBEB', 2.8)


def snowy():
    return r(0, 0, 100, 100, '#8DB9DD') + p('M0 82 Q26 70 52 80 T100 76 V100 H0Z', '#F4FAFF')


def stage(bg='#59458F'):
    return (r(0, 0, 100, 100, bg) + p('M22 0 L4 84 H40 L30 0Z', '#7A65B5') + p('M70 0 L60 84 H96 L78 0Z', '#7A65B5')
            + o(50, 90, 46, '#8E78CC', 11))


def kitchen():
    return (r(0, 0, 100, 100, '#FDEBCF') + ''.join(r(x, 8, 15, 15, '#F9DDB2', 1.5) for x in (3, 82)) + r(0, 74, 100, 26, '#7FB7B0')
            + r(0, 71, 100, 5, '#E9F2F1'))


# ----------------------------------------------------------------------------------------------- things drawn here
def plate(y=78, w=36, c='#FFFFFF', d='#DDE3EA'):
    return o(50, y + 1.6, w, d, w * .22) + o(50, y, w, c, w * .22)


def bust(who, shirt, x=50, y=36, s=48):
    """a person down to the waist: the head [s] units wide at x, y"""
    k = s / 48
    return (f'<g transform="translate({x} {y}) scale({k})">' + p('M-33 66 Q-33 28 0 28 T33 66Z', shirt) + r(-7, 18, 14, 14, '#F5C3AD', 5) + it(who, 0, 0, 48) + '</g>')


def at_table(who, shirt, thing, wall='#FBE6C8', x=50):
    """a person behind a table, what they are doing on it"""
    return r(0, 0, 100, 100, wall) + bust(who, shirt, x) + r(0, 74, 100, 5, '#A96F40') + r(0, 79, 100, 21, '#C98B56') + thing


def billboard():
    """a big board over the street that sells shoes at a discount: nothing on it to read but a percent sign"""
    burst = ' '.join(f'{"M" if k == 0 else "L"}{68 + (13 if k % 2 == 0 else 10) * math.cos(k * math.pi / 12):.1f} {27 + (13 if k % 2 == 0 else 10) * math.sin(k * math.pi / 12):.1f}'
                     for k in range(24)) + 'Z'
    return (town() + r(30, 60, 5, 32, '#6B7587') + r(65, 60, 5, 32, '#6B7587') + r(8, 12, 84, 52, '#4C5566', 4) + r(11, 15, 78, 46, '#FFD25E', 2)
            + it('running-shoe', 37, 41, 42) + p(burst, '#D8483A') + ln('M63 32 L73 22', '#FFFFFF', 2.2) + o(64.5, 24, 2.6, '#FFFFFF') + o(71.5, 30, 2.6, '#FFFFFF')
            + ln('M20 8v6M50 8v6M80 8v6', '#4C5566', 2.4))


def call(who, shirt, wall, c):
    """a person with a receiver at the ear, the sound of it beside"""
    return (r(0, 0, 100, 100, wall) + o(48, 50, 44, c) + bust(who, shirt, 44, 42, 56) + p('M60 100 L80 74 Q86 70 88 78 L82 100Z', shirt)
            + it('telephone-receiver', 71, 50, 42, flip=True, rot=-42) + o(80, 66, 6.4, '#F5C3AD') + ln('M88 34q5 8 0 16M94 29q8 13 0 26', '#E8513F', 2.6))


def water_glass():
    return (p('M32 22 H68 L63.5 82 Q63 86 59 86 H41 Q37 86 36.5 82Z', '#E3F5FD') + p('M34 40 Q42 36 50 40 T66 40 L63.5 82 Q63 86 59 86 H41 Q37 86 36.5 82Z', '#5BC0EE')
            + ln('M32 22 H68 L63.5 82 Q63 86 59 86 H41 Q37 86 36.5 82Z', '#8BB8CF', 2.2) + ln('M41 48 l2 26', '#C9ECFB', 3))


def tea(x, y, k):
    """a white cup of tea on its saucer, with steam"""
    return (f'<g transform="translate({x} {y}) scale({k})">' + o(0, 27, 36, '#DDE3EA', 6) + o(0, 25, 36, '#FFFFFF', 6)
            + ln('M24 -8 q17 -1 14 11 t-20 11', '#FFFFFF', 5) + p('M-28 -14 H28 Q27 24 8 25 H-8 Q-27 24 -28 -14Z', '#FFFFFF')
            + o(0, -14, 28, '#E9EDF2', 6) + o(0, -13.4, 24.6, '#C96A2B', 4.6) + ln('M-14 -12 Q-20 -2 -15 5', '#7F8A9C', 1.4) + r(-20, 5, 10, 12, '#6DB87F', 1.5)
            + ln('M-10 -26q-5-5 0-9t0-8M3 -28q-5-5 0-9t0-8M15 -26q-5-5 0-9t0-8', '#FFFFFF', 3) + '</g>')


def sing(who, shirt):
    return (stage() + bust(who, shirt, 46, 42, 54)
            + it('microphone', 70, 66, 42, flip=True) + it('musical-note', 84, 26, 18) + it('musical-note', 13, 34, 14))


def mountain():
    return (r(0, 0, 100, 100, '#CDEBF8') + p('M44 80 L74 34 L104 80Z', '#A9BFD0') + p('M-6 82 L38 16 L82 82Z', '#8A6B5A') + p('M38 16 L82 82 H44Z', '#74574A')
            + p('M38 16 L52 37 L45 34 L39 42 L32 34 L24 37Z', '#FFFFFF') + p('M0 76 Q26 64 54 74 T100 70 V100 H0Z', '#7CC48C') + p('M0 88 Q36 78 100 88 V100 H0Z', '#6DB87F'))


def meeting():
    chart = r(33, 8, 34, 24, '#FFFFFF', 2) + ln('M37 26 l8 -7 7 4 10 -10', '#E8513F', 2.4) + ln('M33 8h34v24h-34z', '#9FB0C8', 1.4)
    return (r(0, 0, 100, 100, '#DCE6F3') + chart + it('woman-office-worker-light', 21, 52, 40) + it('man-office-worker-light', 50, 55, 42)
            + it('man-light', 79, 48, 26) + p('M62 78 Q63 61 79 61 T96 78Z', '#2E9C8F')
            + p('M4 72 H96 L100 92 H0Z', '#B97E4C') + r(0, 91, 100, 9, '#8F5C33')
            + ''.join(f'<g transform="rotate({a} {x} 80)">{r(x - 6, 76, 12, 8, "#FFFFFF", 1)}{ln(f"M{x - 4} 79h8M{x - 4} 81.4h5", "#A9B6C9", .9)}</g>' for x, a in ((22, -8), (50, 0), (78, 8))))


def library():
    cols = ('#D8483A', '#2F6FB5', '#F0A83C', '#2E9C8F', '#8E78CC', '#F6D27A')
    out = r(0, 0, 100, 100, '#FBE6C8') + r(4, 4, 92, 70, '#A96F40', 2)
    for k, y in enumerate((8, 30, 52)):
        out += r(7, y, 86, 18, '#7A4B28')
        x, i = 8.5, k * 2
        while x < 88:
            w, h = (5, 6, 4.4)[i % 3], (15, 13, 16, 14)[i % 4]
            out += r(x, y + 18 - h, w, h, cols[(i * 5 + k) % 6], .6) + r(x, y + 20 - h, w, 1.2, '#FFFFFF')
            x, i = x + w + .7, i + 1
    return out + bust('woman-light', '#B83A56', 50, 50, 38) + r(0, 82, 100, 4, '#8F5C33') + r(0, 86, 100, 14, '#C98B56') + it('open-book', 50, 84, 38)


def dining():
    return (r(0, 0, 100, 100, '#F9D9BF') + p('M0 0H100V9 Q92 18 83 9 Q75 18 67 9 Q58 18 50 9 Q42 18 33 9 Q25 18 17 9 Q8 18 0 9Z', '#D8483A')
            + it('woman-light', 24, 45, 34) + p('M4 78 Q5 60 24 60 T44 78Z', '#F0A83C') + it('man-light', 76, 45, 34)
            + p('M56 78 Q57 60 76 60 T96 78Z', '#3E86C9') + r(0, 74, 100, 5, '#A96F40') + r(0, 79, 100, 21, '#C98B56')
            + it('steaming-bowl', 50, 65, 32) + o(22, 84, 10, '#FFFFFF', 3.6) + o(78, 84, 10, '#FFFFFF', 3.6)
            + ln('M35 82v7M37.6 82v7M62.4 82v7M65 82v7', '#8E2F27', 1.4))


def hoop():
    return (r(62, 12, 5, 56, '#8A95A8') + r(48, 8, 40, 26, '#FFFFFF', 2) + ln('M48 8h40v26h-40z', '#E8513F', 2) + ln('M60 18h16v12h-16z', '#E8513F', 1.6)
            + ln('M57 35h22', '#E8513F', 3) + ln('M59 37l3 12h12l3-12M64 37l3 12M72 37l-3 12', '#B9C2CF', 1.2))


def goal():
    return (ln('M' + 'M'.join(f'{x} 30v36' for x in range(20, 88, 8)), '#EAF6EE', .9) + ln('M' + 'M'.join(f'14 {y}h72' for y in range(36, 66, 7)), '#EAF6EE', .9)
            + ln('M12 68V28H88V68', '#FFFFFF', 3.6))


def tee(c, d):
    return p('M35 22 L18 32 L25 48 L33 44 V82 H67 V44 L75 48 L82 32 L65 22 Q58 31 50 31 T35 22Z', c, f'stroke="{d}" stroke-width="1.8" stroke-linejoin="round"') + ln('M33 44v-6M67 44v-6', d, 1.6)


def metro():
    return (r(0, 0, 100, 100, '#E4E9F1') + r(0, 0, 100, 20, '#C9D3E2') + r(0, 78, 100, 22, '#A5B1C4') + r(0, 78, 100, 4, '#F5C445')
            + p('M22 78 V34 Q22 20 36 20 H64 Q78 20 78 34 V78Z', '#F4F7FB') + p('M22 60H78V78H22Z', '#D8483A') + r(28, 30, 44, 24, '#4B5B78', 5)
            + r(31, 33, 17, 18, '#8FD0F3', 3) + r(52, 33, 17, 18, '#8FD0F3', 3) + o(32, 68, 4, '#FFF2B8') + o(68, 68, 4, '#FFF2B8') + r(42, 65, 16, 6, '#B93428', 3)
            + r(38, 23, 24, 5, '#2F3B53', 2.5))


def id_card():
    return (desk('#D5E8F4') + f'<g transform="rotate(-5 50 48)">{r(14, 26, 72, 44, "#FFFFFF", 4)}{r(14, 26, 72, 8, "#2F6FB5", 4)}{r(14, 30, 72, 4, "#2F6FB5")}'
            + o(31, 47, 6, '#F2B98F') + p('M20 64 Q21 54 31 54 T42 64Z', '#2F6FB5') + ln('M49 44h28', '#33415C', 3) + ln('M49 52h20M49 59h24', '#A9B6C9', 2.2) + '</g>')


def signing():
    return (desk('#D5E8F4') + r(20, 14, 52, 68, '#FFFFFF', 3) + ln('M28 26h36M28 34h36M28 42h26', '#B7C3D4', 2.4) + ln('M28 70h34', '#7F8A9C', 1.6)
            + ln('M30 65 q4 -9 7 -1 t7 -2 t6 0', '#2456A5', 2.4) + it('fountain-pen', 68, 49, 40))


def tickets():
    return desk('#CDEBF8') + r(16, 20, 38, 54, '#A8341F', 4) + o(35, 42, 10, '#F0C25A') + o(35, 42, 6.4, '#A8341F') + r(25, 60, 20, 3.4, '#F0C25A', 1.7) + it('ticket', 61, 56, 58, rot=-14)


PICS = {
    # going somewhere
    'airplane': lambda: air() + it('airplane', 50, 46, 82),
    'automobile': lambda: road() + it('automobile', 50, 57, 78),
    'taxi': lambda: road('#FDEBC3') + it('taxi', 50, 57, 78),
    'bus': lambda: road() + it('bus', 50, 53, 82),
    'delivery-truck': lambda: road('#FBE6C8') + it('delivery-truck', 50, 55, 82),
    'bicycle': lambda: road('#D9F0E0') + it('bicycle', 50, 56, 78),
    'person-biking': lambda: road('#D9F0E0') + it('person-biking-light', 50, 49, 84),
    'high-speed-train': lambda: rail() + it('high-speed-train', 50, 53, 86),
    'station': metro,
    'ship': lambda: sea() + it('ship', 50, 46, 78),
    'luggage': lambda: r(0, 0, 100, 100, '#FDEBC3') + r(0, 78, 100, 22, '#E3BC7C') + it('luggage', 50, 50, 76),
    # buildings
    'bank': lambda: town() + it('bank', 50, 47, 80) + o(50, 25, 8, '#F5C445') + ln('M46.6 20.6l3.4 4.4 3.4-4.4M50 25v5M46.8 25.6h6.4M46.8 28h6.4', '#8A5A12', 1.5),
    'hospital': lambda: town() + it('hospital', 50, 47, 80),
    'hotel': lambda: town('#FBE3D0', '#EFCBB4') + it('hotel', 50, 47, 80),
    'school': lambda: town() + it('school', 50, 47, 82),
    'post-office': lambda: town('#D9F0E0', '#BCDDC6') + it('post-office', 50, 48, 80),
    'factory': lambda: town('#E8E4F2', '#D0CAE3') + it('factory', 50, 48, 80),
    'office-building': lambda: town() + it('office-building', 50, 48, 80),
    'department-store': lambda: town('#FBE3D0', '#EFCBB4') + it('department-store', 50, 47, 80),
    'house': lambda: town('#CDEBF8', '#B5DEC0') + it('house', 50, 47, 80),
    'stadium': lambda: town() + it('stadium', 50, 49, 80),
    # weather
    'sun': lambda: r(0, 0, 100, 100, '#7CCBF2') + p('M0 82 Q30 68 60 80 T100 76 V100H0Z', '#7CC48C') + it('sun', 50, 42, 68),
    'cloud-with-rain': lambda: wet() + it('cloud-with-rain', 50, 44, 78),
    'cloud-with-snow': lambda: snowy() + it('cloud-with-snow', 50, 42, 78),
    'sun-behind-cloud': lambda: r(0, 0, 100, 100, '#A5D8F2') + p('M0 84 Q30 72 60 82 T100 78 V100H0Z', '#8CCB9C') + it('sun-behind-cloud', 50, 44, 76),
    'umbrella-with-rain-drops': lambda: wet() + it('umbrella-with-rain-drops', 50, 48, 80),
    'rainbow': lambda: r(0, 0, 100, 100, '#CDEBF8') + p('M0 78 Q30 66 60 76 T100 72 V100H0Z', '#7CC48C') + it('rainbow', 50, 44, 74),
    'snowman': lambda: snowy() + it('snowman', 50, 47, 80),
    'mountain': mountain,
    'deciduous-tree': lambda: grass() + it('deciduous-tree', 50, 46, 80),
    'sunflower': lambda: grass('#FDEBC3') + it('sunflower', 50, 47, 82),
    # food and drink: on a table
    **{n: (lambda n=n, w=w, y=y, s=s: table(w) + plate(80) + it(n, 50, y, s)) for n, w, y, s in (
        ('red-apple', '#D9F0E0', 48, 64), ('banana', '#CDEBF8', 49, 66), ('strawberry', '#D9F0E0', 49, 62), ('grapes', '#FDEBC3', 47, 66),
        ('watermelon', '#CDEBF8', 49, 68), ('bread', '#D5E8F4', 51, 66), ('hamburger', '#D5E8F4', 53, 66), ('pizza', '#D9F0E0', 49, 66),
        ('birthday-cake', '#FBDCE2', 48, 70), ('dumpling', '#F9D5C5', 54, 64), ('cooked-rice', '#FDEBC3', 53, 66))},
    'steaming-bowl': lambda: table('#FDEBC3') + it('steaming-bowl', 50, 48, 76),
    'hot-beverage': lambda: table('#EFD9C3') + it('hot-beverage', 50, 58, 58) + ln('M38 31q-5-5 0-9t0-8M50 28q-5-5 0-9t0-8M62 31q-5-5 0-9t0-8', '#FFFFFF', 3),
    'teacup-without-handle': lambda: table('#D9F0E0') + tea(50, 58, 1),
    'glass-of-milk': lambda: table('#CDE4F6') + it('glass-of-milk', 50, 49, 72),
    'cup-with-straw': lambda: table('#FBDCE2') + it('cup-with-straw', 50, 48, 74),
    'water-glass': lambda: table('#FDEFD3') + water_glass(),
    'beer-mug': lambda: table('#D5E8F4') + it('beer-mug', 51, 49, 70),
    'clinking-glasses': lambda: halo('#59458F', '#7A65B5') + it('clinking-glasses', 50, 50, 70),
    'fish': lambda: r(0, 0, 100, 100, '#D3F1EC') + r(0, 84, 100, 16, '#F0D6A0') + o(20, 22, 3, '#FFFFFF') + o(26, 13, 2, '#FFFFFF') + it('fish', 50, 50, 72),
    'fish-dish': lambda: table('#FDEBC3') + plate(66, 44) + it('fish', 50, 58, 52) + it('herb', 82, 60, 16),
    'fork-and-knife': dining,
    'chopsticks': lambda: table('#FDEBC3') + it('chopsticks', 50, 48, 70),
    'pill': lambda: halo('#CDEBF8', '#E8F7FD') + it('pill', 40, 44, 52) + it('pill', 68, 68, 34, rot=60),
    # at home
    'bed': lambda: room('#D5E8F4', '#D9A777', '#7FB7E0') + it('bed', 50, 56, 84),
    'chair': lambda: room('#D9F0E0', '#D9A777', '#8CCB9C') + it('chair', 50, 50, 78),
    'couch-and-lamp': lambda: room() + it('couch-and-lamp', 50, 50, 84),
    'door': lambda: r(0, 0, 100, 100, '#CFE3EF') + r(0, 84, 100, 16, '#D9A777') + it('door', 50, 48, 84),
    'window': lambda: r(0, 0, 100, 100, '#FBE6C8') + it('window', 50, 50, 78),
    'television': lambda: room('#DCE6F3', '#A8B9D2', '#C2CFE2') + it('television', 50, 48, 72),
    'alarm-clock': lambda: table('#FBDCE2') + it('alarm-clock', 50, 45, 72),
    'mantelpiece-clock': lambda: table('#D9F0E0') + it('mantelpiece-clock', 50, 46, 70),
    'elevator': lambda: r(0, 0, 100, 100, '#E4E9F1') + r(0, 88, 100, 12, '#A5B1C4') + it('elevator', 50, 47, 78),
    # things
    **{n: (lambda n=n, w=w, y=y, s=s: desk(w) + it(n, 50, y, s)) for n, w, y, s in (
        ('books', '#FDEBC3', 48, 72), ('open-book', '#FBE6C8', 52, 80), ('notebook', '#FDEBC3', 48, 70), ('newspaper', '#D9F0E0', 49, 74),
        ('desktop-computer', '#FDEBC3', 47, 76), ('laptop', '#FBE6C8', 49, 76), ('printer', '#FDEBC3', 47, 74), ('calendar', '#FBDCE2', 47, 68),
        ('tear-off-calendar', '#FBDCE2', 47, 68), ('page-facing-up', '#C9DDF0', 46, 74), ('memo', '#FDEBC3', 47, 72), ('receipt', '#D9F0E0', 46, 74),
        ('envelope', '#F9CFC0', 50, 74), ('briefcase', '#D5E8F4', 49, 72), ('package', '#D5E8F4', 48, 74), ('card-index', '#FDEBC3', 47, 72),
        ('camera', '#FDEBC3', 50, 72), ('glasses', '#FDEBC3', 50, 78), ('mobile-phone', '#D9F0E0', 46, 74), ('trophy', '#CDEBF8', 46, 74),
        ('bar-chart', '#FDEBC3', 46, 70), ('backpack', '#D9F0E0', 47, 76))},
    'card-index': id_card,
    'fountain-pen': signing,
    'telephone-receiver': lambda: halo('#FDEBC3', '#FFF6DF') + it('telephone-receiver', 48, 52, 66) + ln('M76 22q7 8 2 18M85 15q11 13 3 30', '#E8513F', 3.2),
    'dollar-banknote': lambda: halo('#D9F0E0', '#EEF9F1') + it('yen-banknote', 50, 50, 76),
    'coin': lambda: halo('#D9F0E0', '#EEF9F1') + it('coin', 50, 50, 66),
    'credit-card': lambda: halo('#FDEBC3', '#FFF6DF') + it('credit-card', 50, 50, 78, rot=-8),
    'ticket': tickets,
    'key': lambda: halo('#CDEBF8', '#E8F7FD') + it('key', 50, 50, 70),
    'watch': lambda: halo('#FDEBC3', '#FFF6DF') + it('watch', 50, 50, 74),
    'headphone': lambda: halo('#FBDCE2', '#FFF1F3') + it('headphone', 50, 52, 70),
    'world-map': lambda: r(0, 0, 100, 100, '#FDEBC3') + it('world-map', 50, 50, 86),
    'shopping-bags': lambda: r(0, 0, 100, 100, '#FBDCE2') + r(0, 80, 100, 20, '#F0B9C4') + it('shopping-bags', 50, 51, 76),
    'shopping-cart': lambda: (r(0, 0, 100, 100, '#D9F0E0') + r(0, 84, 100, 16, '#A9D8B8') + it('bread', 50, 27, 27)
                              + it('red-apple', 33, 32, 24) + it('grapes', 66, 28, 24) + it('shopping-cart', 50, 56, 78)),
    'coat': lambda: r(0, 0, 100, 100, '#CFE3EF') + ln('M50 8v8M24 30 L50 14 L76 30', '#7F8A9C', 2.4) + it('coat', 50, 54, 76),
    't-shirt': lambda: r(0, 0, 100, 100, '#7FB7E0') + ln('M50 8v8M30 26 L50 14 L70 26', '#EAF4FB', 2.4) + tee('#FFFFFF', '#C6D5E8'),
    'womans-hat': lambda: halo('#CDEBF8', '#E8F7FD') + it('womans-hat', 50, 50, 76),
    'running-shoe': lambda: halo('#D9F0E0', '#EEF9F1') + it('running-shoe', 50, 50, 74),
    # animals
    'cat': lambda: room('#FDEBC3', '#D9A777', '#8CCB9C') + it('cat', 50, 50, 78),
    'dog': lambda: grass() + it('dog', 50, 52, 80),
    # sport
    'basketball': lambda: court() + hoop() + it('basketball', 34, 68, 46),
    'soccer-ball': lambda: grass() + goal() + it('soccer-ball', 50, 70, 44),
    'badminton': lambda: court('#6DB87F', '#4F9F66', '#D9F0E0') + it('badminton', 50, 47, 78),
    'tennis': lambda: court('#5B9BD0', '#4384BC', '#D5E8F4') + it('tennis', 50, 47, 78),
    'ping-pong': lambda: r(0, 0, 100, 100, '#D5E8F4') + r(0, 74, 100, 26, '#2F7F9E') + r(0, 74, 100, 3, '#FFFFFF') + it('ping-pong', 50, 45, 72),
    'man-running': lambda: grass() + p('M0 84H100V100H0Z', '#D98A5F') + ln('M0 92h100', '#FFFFFF', 1.4) + it('man-running-light', 50, 50, 80),
    'woman-running': lambda: grass() + p('M0 84H100V100H0Z', '#D98A5F') + ln('M0 92h100', '#FFFFFF', 1.4) + it('woman-running-light', 50, 50, 80),
    'man-walking': lambda: grass() + p('M0 84H100V100H0Z', '#E7D3AE') + it('man-walking-light', 50, 49, 80),
    'person-walking': lambda: town() + it('person-walking-light', 50, 50, 80),
    'man-swimming': lambda: r(0, 0, 100, 100, '#CDEBF8') + it('man-swimming-light', 50, 42, 112) + r(0, 82, 100, 18, '#0084CE') + ln('M8 88h14M76 90h14M40 94h16', '#8FD0F3', 2.2),
    'person-climbing': lambda: r(0, 0, 100, 100, '#CDEBF8') + it('person-climbing-light', 50, 50, 100),
    'person-lifting-weights': lambda: r(0, 0, 100, 100, '#E4DDF3') + r(0, 84, 100, 16, '#8E78CC') + it('woman-lifting-weights-light', 50, 48, 82),
    # music
    'microphone': lambda: sing('man-light', '#2E9C8F'),
    'guitar': lambda: stage('#8C3B2E').replace('#7A65B5', '#A9523F').replace('#8E78CC', '#C56A52') + it('guitar', 50, 49, 78),
    'woman-dancing': lambda: stage() + it('woman-dancing-light', 50, 49, 82),
    # people
    **{n: (lambda b=b, q=q, c=c, y=y, s=s: halo(b, c) + it(q, 50, y, s)) for n, q, b, c, y, s in (
        ('man', 'man-light', '#CDEBF8', '#E8F7FD', 51, 66), ('woman', 'woman-light', '#FBDCE2', '#FFF1F3', 51, 66),
        ('boy', 'boy-light', '#D9F0E0', '#EEF9F1', 51, 66), ('girl', 'girl-light', '#FDEBC3', '#FFF6DF', 51, 66),
        ('old-man', 'old-man-light', '#D9F0E0', '#EEF9F1', 51, 66), ('old-woman', 'old-woman-light', '#FDEBC3', '#FFF6DF', 51, 66),
        ('baby', 'baby-light', '#CDEBF8', '#E8F7FD', 52, 66), ('crying-face', 'crying-face', '#CDE0F0', '#E6F1F9', 50, 70),
        ('smiling-face-with-smiling-eyes', 'smiling-face-with-smiling-eyes', '#D9F0E0', '#EEF9F1', 50, 70),
        ('tired-face', 'tired-face', '#CDE0F0', '#E6F1F9', 50, 70), ('face-with-thermometer', 'face-with-thermometer', '#CDE0F0', '#E6F1F9', 50, 70),
        ('waving-hand', 'waving-hand-light', '#CDEBF8', '#E8F7FD', 50, 70), ('person-bowing', 'person-bowing-light', '#FDEBC3', '#FFF6DF', 54, 76))},
    'people-hugging': lambda: halo('#FDEBC3', '#FFF6DF') + bust('man-light', '#2F6FB5', 68, 42, 42) + bust('woman-light', '#D8483A', 33, 45, 42),
    'handshake': lambda: office() + it('man-light', 22, 32, 28) + p('M2 100 V62 Q4 48 22 48 T44 66 V100Z', '#2F4F8F') + it('woman-light', 78, 32, 28)
                 + p('M98 100 V62 Q96 48 78 48 T56 66 V100Z', '#B83A56') + it('handshake', 50, 71, 40),
    'health-worker': lambda: r(0, 0, 100, 100, '#CFECE7') + p('M80 12h6v7h7v6h-7v7h-6v-7h-7v-6h7z', '#E8513F') + it('woman-health-worker-light', 46, 55, 88),
    'man-teacher': lambda: r(0, 0, 100, 100, '#FDEBC3') + it('man-teacher-light', 50, 51, 92),
    'teacher': lambda: r(0, 0, 100, 100, '#FDEBC3') + it('woman-teacher-light', 50, 51, 92),
    'woman-teacher': lambda: r(0, 0, 100, 100, '#FDEBC3') + it('woman-teacher-light', 50, 51, 92),
    # plain ground: in an office he would answer "where do you work" too
    'man-office-worker': lambda: r(0, 0, 100, 100, '#FDEBC3') + it('man-office-worker-light', 50, 55, 88),
    'student-man': lambda: r(0, 0, 100, 100, '#CDEBF8') + it('man-student-light', 50, 53, 88),
    'student': lambda: r(0, 0, 100, 100, '#CDEBF8') + it('woman-student-light', 50, 53, 88),
    'person-raising-hand': lambda: r(0, 0, 100, 100, '#FDEBC3') + it('person-raising-hand-light', 50, 55, 88),
    **{n: (lambda q=q: office() + it(q, 50, 55, 88)) for n, q in (
        ('woman-office-worker', 'woman-office-worker-light'), ('office-worker', 'man-office-worker-light'))},
    **{n: (lambda q=q: kitchen() + it(q, 40, 50, 72) + r(0, 82, 100, 18, '#7FB7B0') + r(0, 79, 100, 4, '#E9F2F1') + it('cooking', 73, 66, 38)) for n, q in (
        ('cook', 'woman-cook-light'), ('woman-cook', 'woman-cook-light'), ('man-cook', 'man-cook-light'))},
    'person-getting-haircut': lambda: r(0, 0, 100, 100, '#CFECE7') + it('woman-getting-haircut-light', 50, 54, 86),
    'person-in-bed': lambda: r(0, 0, 100, 100, '#A9B8E8') + r(0, 78, 100, 22, '#8493CC') + r(0, 76, 100, 2.4, '#DDE4FA') + it('person-in-bed-light', 50, 53, 88),
    'sleeping-face': lambda: r(0, 0, 100, 100, '#3B3F73') + o(50, 50, 42, '#4C5190') + it('sleeping-face', 50, 51, 72),
    # someone doing something (he / she in the sentence)
    'call-woman': lambda: call('woman-light', '#D8483A', '#FBDCE2', '#FFF1F3'),
    'call-man': lambda: call('man-light', '#2F6FB5', '#CDEBF8', '#E8F7FD'),
    'tea-woman': lambda: at_table('woman-light', '#B83A56', tea(50, 77, .52), '#D9F0E0'),
    'milk-woman': lambda: at_table('girl-light', '#F0A83C', it('glass-of-milk', 74, 70, 36), '#CDE4F6', x=40),
    'sing-woman': lambda: sing('woman-light', '#D8483A'),
    'rice-woman': lambda: at_table('woman-light', '#B83A56', it('cooked-rice', 50, 77, 34), '#FDEBC3'),
    'water-woman': lambda: at_table('girl-light', '#F0A83C', f'<g transform="translate(54 47) scale(.42)">{water_glass()}</g>', '#D9F0E0', x=40),
    'read-woman': lambda: at_table('woman-light', '#8A5BB0', it('open-book', 50, 77, 50), '#D9EFE6'),
    'billboard': lambda: billboard(),
    'read-man': lambda: at_table('man-light', '#2E9C8F', it('open-book', 50, 77, 50), '#FDEBC3'),
    'computer-man': lambda: at_table('man-light', '#2F6FB5', it('desktop-computer', 69, 62, 54), '#FDEBC3', x=29),
    'meeting': meeting,
    'library': library,
}


def names():
    return set(PICS) | set(parts())


def svg(name):
    body = PICS[name]() if name in PICS else halo() + it(name, 50, 50, 72)
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}" viewBox="0 0 100 100">{body}</svg>'


_JS = """
const fs=require('fs'),{chromium}=require('playwright');
(async()=>{const d=JSON.parse(fs.readFileSync(process.argv[2]));const b=await chromium.launch();
const g=await b.newPage({viewport:{width:d.w,height:d.h}});
for(const [f,h] of d.jobs){await g.setContent('<body style="margin:0;background:#fff">'+h+'</body>');await g.screenshot({path:f,fullPage:!!d.full});}
await b.close();})().catch(e=>{console.error(e);process.exit(1)});
"""


def _shoot(jobs, w, h, full=False):
    with tempfile.TemporaryDirectory() as d:
        js, data = os.path.join(d, 'shoot.js'), os.path.join(d, 'jobs.json')
        open(js, 'w').write(_JS)
        json.dump({'jobs': jobs, 'w': w, 'h': h, 'full': full}, open(data, 'w'))
        subprocess.run(['node', js, data], check=True)


def render(todo):
    """draws [todo] into assets/scenes (WebP, opaque: the app rounds the corners)"""
    if not todo:
        return 0  # (a build finds every picture drawn: it needs no Pillow and no browser, and CI has no Pillow)
    from PIL import Image
    os.makedirs(OUT, exist_ok=True)
    with tempfile.TemporaryDirectory() as d:
        _shoot([(os.path.join(d, n + '.png'), svg(n)) for n in todo], SIZE, SIZE)
        for n in todo:
            Image.open(os.path.join(d, n + '.png')).convert('RGB').save(os.path.join(OUT, n + '.webp'), quality=88, method=6)
    return len(todo)


if __name__ == '__main__':
    args = sys.argv[1:]
    sheet_out = None
    if '--sheet' in args:
        i = args.index('--sheet')
        sheet_out = args[i + 1]
        args = args[:i] + args[i + 2:]
    have = args or sorted(f[:-5] for f in os.listdir(OUT) if f.endswith('.webp'))
    if sheet_out:
        cells = ''.join(f'<div style="display:inline-block;width:150px;margin:4px;font:11px sans-serif;text-align:center">'
                        f'<div style="width:150px;height:150px;border-radius:16px;overflow:hidden">{svg(n).replace(str(SIZE), "150", 2)}</div>{n}</div>' for n in have)
        _shoot([(sheet_out, cells)], 1610, 900, True)
    else:
        print('pictures drawn:', render(have))
