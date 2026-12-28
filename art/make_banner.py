#!/usr/bin/env python3
"""Play Store feature graphic (1024 × 500), Indonesian, English, Thai and Vietnamese.

The app's flat scenery (art/flat_scene.py), the name on the sky, one line on the red ground, and two screens of the app side
by side: HSK (red) and BCT (blue). Uses the shots in store/device/s26-<lang>/ (STORE=1 flutter test --no-pub --update-goldens
test/store_listing_test.dart), the Play icon and the app's own fonts; renders with Playwright's Chromium.
Writes store/feature-<lang>.png (24-bit, no alpha, as Play wants).

    python3 art/make_banner.py
"""
import base64
import io
import pathlib

from PIL import Image

from flat_scene import CREAM, INK, scene, shoot

ROOT = pathlib.Path(__file__).resolve().parent.parent
FONTS = ROOT / 'mobile/assets/fonts'
W, H = 1024, 500

TEXT = {
    'id': dict(
        tag='Kuasai 5.375 kata HSK 1–6,<br>sedikit demi sedikit setiap hari.',
        chips=['Kartu', 'Kuis', 'HSKK', 'Simulasi HSK', 'Bicara BCT'],
    ),
    'en': dict(
        tag='Master all 5,375 HSK 1–6 words,<br>a little every day.',
        chips=['Cards', 'Quiz', 'HSKK', 'HSK mock exam', 'Speak BCT'],
    ),
    'th': dict(
        tag='ท่องศัพท์ HSK 1–6 ครบ 5,375 คำ<br>ทีละนิดทุกวัน',
        chips=['การ์ด', 'แบบทดสอบ', 'HSKK', 'สอบจำลอง HSK', 'พูด BCT'],
    ),
    'vi': dict(
        tag='Nắm vững 5.375 từ HSK 1–6,<br>mỗi ngày một chút.',
        chips=['Thẻ', 'Trắc nghiệm', 'HSKK', 'Thi thử HSK', 'Nói BCT'],
    ),
}


def data_url(path, size=None, fmt='PNG', crop=None):
    im = Image.open(path).convert('RGB')
    if crop:
        im = im.crop(crop)
    if size:
        im = im.resize(size, Image.LANCZOS)
    b = io.BytesIO()
    im.save(b, fmt, quality=92)
    return f'data:image/{fmt.lower()};base64,' + base64.b64encode(b.getvalue()).decode()


def font(name, file, weight):
    return f"@font-face{{font-family:{name};src:url('file://{FONTS / file}');font-weight:{weight}}}"


def page(lang):
    t = TEXT[lang]
    shots = ROOT / 'store/device' / f's26-{lang}'  # made by test/store_listing_test.dart + make_device_bars.py
    app = (0, 90, 1080, 2160 - 48)  # the app alone: no status bar, no gesture bar (s26: 36 and 19 dp at 2.5)
    home = data_url(shots / '1-home.png', (540, 1011), 'JPEG', app)
    bct = data_url(shots / '6-bct.png', (540, 1011), 'JPEG', app)
    icon = data_url(ROOT / 'art/play-icon-512.png', (192, 192))
    faces = ''.join([
        font('J', 'hg-500.ttf', 500), font('J', 'hg-600.ttf', 600), font('J', 'hg-700.ttf', 700),
        font('N', 'hg-700.ttf', 500),  # titles: Hanken Grotesk since the audit of 14 Dec (Newsreader left the app)
        font('S', 'serif-sc-900.ttf', 900),
        font('T', 'thai-600.ttf', 500), font('T', 'thai-600.ttf', 600), font('T', 'thai-700.ttf', 700),
    ])
    chips = ''.join(f'<span>{c}</span>' for c in t['chips'])
    svg = scene(W, H, 292, sun=(893, 96, 74), tall=1.45, swing=1.3)
    return f'''<!doctype html><html><head><meta charset="utf-8"><style>
{faces}
*{{margin:0;padding:0;box-sizing:border-box}}
html,body{{width:{W}px;height:{H}px;overflow:hidden}}
body{{position:relative;font-family:J,T,S,sans-serif;color:{INK}}}
svg{{position:absolute;left:0;top:0;display:block}}
.brand{{position:absolute;left:52px;top:70px;display:flex;align-items:center;gap:18px}}
.brand img{{width:88px;height:88px;border-radius:23px}}
.cn{{margin-top:8px;font-family:S,J;font-weight:900;font-size:16px;letter-spacing:3.5px;color:#7E2415}}
h1{{font-family:N;font-weight:500;font-size:52px;letter-spacing:-.5px;line-height:1.02}}
.low{{position:absolute;left:52px;top:322px;width:470px;color:{CREAM}}}
.tag{{font-weight:600;font-size:27px;line-height:1.32}}
.chips{{margin-top:18px;font-weight:600;font-size:16px;line-height:1.4;opacity:1}}
.chips span+span::before{{content:'·';margin:0 7px}}
.phone{{position:absolute;width:236px;height:500px;border-radius:26px;overflow:hidden;background:{CREAM};border:4px solid {CREAM}}}
.phone img{{width:100%;display:block;border-radius:21px 21px 0 0}}
.p1{{left:530px;top:54px}}
.p2{{left:782px;top:104px;width:222px}}
</style></head><body>{svg}
<div class="phone p1"><img src="{home}"></div>
<div class="phone p2"><img src="{bct}"></div>
<div class="brand"><img src="{icon}"><div><h1>Huhu Chinese</h1><div class="cn">学词 · MANDARIN &amp; HSK</div></div></div>
<div class="low"><div class="tag">{t['tag']}</div><div class="chips">{chips}</div></div>
</body></html>'''


def main():
    shoot([(str(ROOT / f'store/feature-{lang}.png'), page(lang)) for lang in TEXT], W, H)


if __name__ == '__main__':
    main()
