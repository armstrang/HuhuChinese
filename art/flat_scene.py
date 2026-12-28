"""The app's flat scenery as SVG for the Play Store pictures: sky, sun, two rows of hills (HSK) or the town (BCT), the
world's ground with its wave. Colours and shapes are the ones of mobile/lib/ui/flat_pal.dart (the day) and flat.dart."""
import math

SKY = ('#9CB5D8', '#C9BFD6', '#E6CBCF', '#F2D9CB')
SUN, HILL1, HILL2, HILL3 = '#FFEBD0', '#E3C4C9', '#CF9FA8', '#B9727A'
CITY1, CITY2, CITY3, WIN = '#CFC6DD', '#AEB0D3', '#7F90BF', '#FFF3DC'
CREAM = '#FFF6EA'
INK = '#2B2130'
GROUND = {'hsk': '#A8341F', 'bct': '#234F8C'}


def ridge(y0, peaks, base, w, sx, sy):
    """flat.dart `ridge`, stretched to [w]"""
    pts = [(-4 * sx, base)]
    x = -4.0
    while x <= 364:
        h = 0.0
        for c, hh, ww in peaks:
            e = hh * math.exp(-1.55 * (abs(x - c) / ww) ** 1.25)
            h += e ** 3
        pts.append((x * sx, y0 - h ** (1 / 3) * sy))
        x += 1.5
    pts.append((w + 4, base))
    return 'M' + 'L'.join(f'{a:.1f} {b:.1f}' for a, b in pts) + 'z'


def wave(y, w, bottom, a=1.0):
    """flat.dart `groundWave`; [a] = how high it swings"""
    k = w / 360
    return (f'M-2 {bottom}L-2 {y + 4 * a}C{50 * k} {y - 14 * a} {110 * k} {y - 8 * a} {170 * k} {y + 4 * a}'
            f'C{230 * k} {y + 16 * a} {290 * k} {y + 14 * a} {w + 2} {y - 6 * a}L{w + 2} {bottom}z')


# (x, width, height, roof): roof 0 flat, 1 mast, 2 slope, 3 step
FAR = [(-4, 30, 44, 0), (30, 22, 64, 1), (56, 34, 36, 3), (94, 20, 58, 2), (118, 30, 40, 0), (152, 24, 70, 1), (180, 34, 48, 3),
       (218, 24, 34, 0), (246, 30, 56, 0), (282, 26, 40, 1), (312, 30, 62, 3), (344, 24, 38, 0)]
NEAR = [(-6, 26, 30, 3), (22, 34, 44, 0), (60, 24, 28, 2), (88, 32, 38, 0), (124, 22, 52, 1), (150, 36, 30, 0), (190, 26, 42, 3),
        (222, 30, 26, 0), (258, 24, 34, 2), (290, 34, 30, 0), (330, 34, 42, 1)]


def town(y, rows, col, sx, k, win=None):
    o = []
    for x, w, h, roof in rows:
        X, W, H = x * sx, w * sx, h * k
        o.append(f'<path d="M{X:.1f} {y + 60 * k}V{y - H:.1f}h{W:.1f}V{y + 60 * k}z" fill="{col}"/>')
        if roof == 1:
            o.append(f'<path d="M{X + W * .47:.1f} {y - H - 12 * k:.1f}h{W * .06:.1f}v{12 * k + 1:.1f}h-{W * .06:.1f}z" fill="{col}"/>')
        elif roof == 2:
            o.append(f'<path d="M{X:.1f} {y - H + 1:.1f}L{X + W:.1f} {y - H - 8 * k:.1f}V{y - H + 1:.1f}z" fill="{col}"/>')
        elif roof == 3:
            o.append(f'<path d="M{X + W * .2:.1f} {y - H - 6 * k:.1f}h{W * .6:.1f}v{6 * k + 1:.1f}h-{W * .6:.1f}z" fill="{col}"/>')
        if win:
            s = 3.2 * k
            for r in range(int((H - 8 * k) // (9 * k))):
                for c in range(int((W - 4 * k) // (8 * k))):
                    if (x * 7 + r * 5 + c * 3) % 4 < 2:
                        o.append(f'<rect x="{X + 5 * k + c * 8 * k:.1f}" y="{y - H + 7 * k + r * 9 * k:.1f}" width="{s:.1f}" height="{s:.1f}" fill="{win}"/>')
    return ''.join(o)


def scene(w, h, ground, world='hsk', sun=None, tall=1.0, swing=1.0, repeat=1):
    """the whole picture: [ground] = where the ground begins, [sun] = (x, y, r), [tall] = the hills' height per unit,
    [repeat] = how often the row of hills is laid side by side (a wide picture)"""
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><defs>'
         f'<linearGradient id="s" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{SKY[0]}"/><stop offset=".38" stop-color="{SKY[1]}"/>'
         f'<stop offset=".72" stop-color="{SKY[2]}"/><stop offset="1" stop-color="{SKY[3]}"/></linearGradient></defs>'
         f'<rect width="{w}" height="{ground + 40}" fill="url(#s)"/>']
    if sun:
        x, y, r = sun
        o.append(f'<circle cx="{x}" cy="{y}" r="{r * 1.13:.1f}" fill="{SUN}" opacity=".35"/><circle cx="{x}" cy="{y}" r="{r}" fill="{SUN}"/>')
    sx = w / 360 / repeat
    for n in range(repeat):
        o.append(f'<g transform="translate({n * w / repeat:.1f} 0)">')
        if world == 'bct':
            o.append(town(ground - 18 * tall, FAR, CITY1, sx, tall) + town(ground - 6 * tall, NEAR, CITY2, sx, tall, WIN))
        else:
            o.append(f'<path d="{ridge(ground - 10 * tall, [(40, 52, 60), (190, 34, 50), (320, 62, 62)], h, w / repeat, sx, tall)}" fill="{HILL1}"/>')
            o.append(f'<path d="{ridge(ground + 2 * tall, [(-6, 34, 60), (118, 34, 52), (250, 40, 70), (372, 30, 40)], h, w / repeat, sx, tall)}" fill="{HILL2}"/>')
        o.append('</g>')
    o.append(f'<path d="{wave(ground - 9 * tall, w, h, -swing)}" fill="{CITY3 if world == "bct" else HILL3}"/>')
    o.append(f'<path d="{wave(ground, w, h, swing)}" fill="{GROUND[world]}"/></svg>')
    return ''.join(o)


_JS = r"""
const fs=require('fs'),{chromium}=require('playwright');
(async()=>{const d=JSON.parse(fs.readFileSync(process.argv[2]));const b=await chromium.launch();
const c=await b.newPage({viewport:{width:d.w,height:d.h}});
for(const [f,h] of d.jobs){await c.goto('file://'+h);await c.evaluate(()=>document.fonts.ready);await c.waitForTimeout(120);await c.screenshot({path:f});}
await b.close();})().catch(e=>{console.error(e);process.exit(1)});
"""


def shoot(jobs, w, h):
    """draws [jobs] = (output PNG, HTML text) through Chromium (node's Playwright), 24-bit without alpha"""
    import json
    import os
    import subprocess
    import tempfile

    from PIL import Image
    with tempfile.TemporaryDirectory() as d:
        todo = []
        for i, (_, html) in enumerate(jobs):
            open(os.path.join(d, f'{i}.html'), 'w', encoding='utf-8').write(html)
            todo.append((os.path.join(d, f'{i}.png'), os.path.join(d, f'{i}.html')))
        open(os.path.join(d, 's.js'), 'w').write(_JS)
        json.dump({'jobs': todo, 'w': w, 'h': h}, open(os.path.join(d, 'j.json'), 'w'))
        subprocess.run(['node', os.path.join(d, 's.js'), os.path.join(d, 'j.json')], check=True)
        for (out, _), (png, _) in zip(jobs, todo):
            Image.open(png).convert('RGB').save(out, optimize=True)
