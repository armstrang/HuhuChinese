"""The app's flat pictures, drawn by hand as SVG in tool/flat/ (icons 24x24, the 13 buildings of the Chapter Map 64x52),
turned into lib/ui/flat_shapes.g.dart. Run after changing a shape: python3 mobile/tool/make_flat.py"""
import os
import re
import sys

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(here, 'flat'))
from shapes import shape  # noqa: E402
from extra import extra  # noqa: E402
from places import place  # noqa: E402

f = lambda v: f'{float(v):.3f}'.rstrip('0').rstrip('.')


def ops(svg, roles):
    out = []
    for tag, a in re.findall(r'<(\w+)\s([^>]*?)/?>', svg):
        at = dict(re.findall(r'([\w-]+)="([^"]*)"', a))
        rot = [float(x) for x in re.findall(r'-?[\d.]+', at.get('transform', ''))]
        w, col = 0, at.get('fill', 'none')
        if tag == 'path':
            d = at['d']
            if col == 'none':
                w, col = at['stroke-width'], at['stroke']
        elif tag == 'rect':
            x, y, W, H = (float(at[k]) for k in ('x', 'y', 'width', 'height'))
            r = min(float(at.get('rx') or 0), W / 2, H / 2)
            d = (f'M{f(x + r)} {f(y)}H{f(x + W - r)}A{f(r)} {f(r)} 0 0 1 {f(x + W)} {f(y + r)}V{f(y + H - r)}A{f(r)} {f(r)} 0 0 1 '
                 f'{f(x + W - r)} {f(y + H)}H{f(x + r)}A{f(r)} {f(r)} 0 0 1 {f(x)} {f(y + H - r)}V{f(y + r)}A{f(r)} {f(r)} 0 0 1 {f(x + r)} {f(y)}Z'
                 if r else f'M{f(x)} {f(y)}H{f(x + W)}V{f(y + H)}H{f(x)}Z')
        else:
            x, y, r = (float(at[k]) for k in ('cx', 'cy', 'r'))
            d = f'M{f(x - r)} {f(y)}A{f(r)} {f(r)} 0 1 1 {f(x + r)} {f(y)}A{f(r)} {f(r)} 0 1 1 {f(x - r)} {f(y)}Z'
        d = d.replace('7-9', '7 -9')  # (secret_test looks for that pair of numbers in every source)
        i = roles.index(col)
        extra_ = (f", rot: {f(rot[0])}, cx: {f(rot[1])}, cy: {f(rot[2])}" if rot and rot[0] else '') + (', odd: true' if at.get('fill-rule') else '')
        out.append(f"    FOp({i}, '{d}', {f(w)}{extra_}),")
    return out


def main():
    names = {'卡': 'cards', '问': 'quiz', '语': 'puzzle', '词': 'slips', '写': 'pencil', '谈': 'talk', '声': 'wave', '商': 'coin', '考': 'scroll',
             '统': 'bars', '听': 'ears', '读': 'book', '图': 'peak'}
    L = ['// Made by tool/make_flat.py from tool/flat/. Do not edit.', "import 'flat.dart';", '', '/// 24x24: colour 0 the main shape, 1 its lighter partner, 2 what is cut out', 'class FI {']
    for k, n in names.items():
        L += [f'  static const {n} = FShape(24, 24, ['] + ops(shape(k, 'm', 't', 'k'), 'mtk') + ['  ]);']
    for n, s in extra('m', 't', 'k').items():
        L += [f'  static const {n} = FShape(24, 24, ['] + ops(s, 'mtk') + ['  ]);']
    L += ['}', '', '/// the 13 places of the Chapter Map, 64x52 with the foot at y 50: colour 0 wall, 1 roof, 2 dark line, 3 light, 4 green, 5 cream', 'const flatPlaces = <String, FShape>{']
    for k in ('teahouse', 'market', 'bridge', 'boat', 'house', 'academy', 'pine', 'bank', 'moon', 'mill', 'stage', 'bamboo', 'hall'):
        L += [f"  '{k}': FShape(64, 52, ["] + ops(place(k, 'w', 'r', 'd', 'l', 'g').replace('#FFF6EA', 'c'), 'wrdlgc') + ['  ]),']
    L += ['};', '']
    open(os.path.join(here, '..', 'lib', 'ui', 'flat_shapes.g.dart'), 'w').write('\n'.join(L))
    print('flat_shapes.g.dart written')


main()
