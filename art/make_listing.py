#!/usr/bin/env python3
"""Play listing screenshots as designed pages (Josh, 28 Dec 2026). The first is a poster: Huhu from head to toe, "come and
learn with me", FREE. The others: a caption on the app's own flat scenery (art/flat_scene.py), Huhu standing on the app's
screen with the thing it is about (art/huhu_full.py), the screen as a rounded card that runs off the bottom edge. Red ground
for HSK, blue for BCT, as in the app. Play takes eight pictures a device, so HSKK (its caption is with the exams) has none.

Google advises against price words such as "free" in store pictures (it can keep an app out of its promotions), so
the same poster without the word is written too: store/listing/<device>-<lang>/1-poster-plain.png (use one of the two).

Uses the raw shots in store/device/<device>-<lang>/ (STORE=1 flutter test --no-pub --update-goldens
test/store_listing_test.dart); renders with Playwright's Chromium. Writes store/listing/<device>-<lang>/<n>.png (24-bit, no alpha).

    python3 art/make_listing.py [device ...]
"""
import base64
import io
import pathlib
import sys

from PIL import Image

from flat_scene import CREAM, INK, scene, shoot
from huhu_full import REACH, huhu

ROOT = pathlib.Path(__file__).resolve().parent.parent
FONTS = ROOT / 'mobile/assets/fonts'

# device: (width, height, dpr of the raw shot, status bar dp, gesture bar dp)
DEV = {
    's26': (1080, 2160, 2.5, 36, 19),
    'galaxytab': (1600, 2560, 2.0, 28, 18),
    'oppopadmini': (1680, 2520, 2.1, 28, 18),
}

BCT = {'6-bct', '8-talk'}  # the blue world
# (the raw shot, the caption's number, Huhu's pose), in the order of the Play page after the poster
SHOTS = [('1-home', 0, 'walk'), ('2-story', 1, 'read'), ('3-quiz', 2, 'think'), ('4-soul', 3, 'calm'), ('5-exam', 4, 'exam'), ('6-bct', 5, 'work'),
         ('8-talk', 6, 'talk')]

# the poster: the invitation, one line under it, FREE
POSTER = {
    'id': ('Ayo belajar<br>bersamaku!', 'Dari 你好 pertamamu sampai HSK 6 dan BCT', 'FREE'),
    'en': ('Come learn<br>with me!', 'From your first 你好 to HSK 6 and BCT', 'FREE'),
    'th': ('มาเรียน<br>ด้วยกันนะ!', 'ตั้งแต่ 你好 คำแรก ถึง HSK 6 และ BCT', 'ฟรี'),
    'vi': ('Học cùng<br>tớ nhé!', 'Từ câu 你好 đầu tiên đến HSK 6 và BCT', 'MIỄN<br>PHÍ'),
}

# Huhu talks to the learner, the way a friend would; every line is something the screen under it really does
CAP = {
    'id': [
        ('Buka, langsung belajar', 'Pelajaran dan kata buat hari ini sudah kusiapkan.'),
        ('Kamu tokoh utamanya', 'Tersesat, tanya jalan, ketemu teman baru. Tiap bab HSK ada ceritanya.'),
        ('Yakin sudah<br>hafal?', 'Kutanya artinya, nadanya, tulisannya, sampai kalimatnya.'),
        ('Makin ingat, makin terang', 'Satu titik, satu kata. Yang mulai kamu lupa akan meredup.'),
        ('Gugupnya<br>di sini dulu', 'Simulasi HSK dan HSKK pakai waktu, lalu kuberi saran.'),
        ('Mandarin buat di kantor', '98 topik BCT, dari perkenalan sampai urusan kontrak.'),
        ('Klien marah?<br>Kamu bisa!', 'Minta maaf, cari solusi, bikin dia puas lagi. Pakai suaramu.'),
    ],
    'en': [
        ('Open it, start learning', "Today's lesson and words are ready for you."),
        ("You're in the story", 'Get lost, ask the way, make a friend. Every HSK chapter has its story.'),
        ('Know it, or just think so?', "I'll ask the meaning, the tone, the characters and the sentence."),
        ('Remember it, and it glows', 'One dot, one word. The ones you start to forget go dim.'),
        ('Get nervous here first', 'HSK and HSKK mock exams on the clock, then my advice.'),
        ('Mandarin for the office', '98 BCT topics, from first hellos to contracts.'),
        ('Client upset?<br>You can do it!', 'Say sorry, fix it, win them back. Out loud.'),
    ],
    'th': [
        ('เปิดปุ๊บ<br>เรียนได้เลย', 'บทเรียนและคำศัพท์ของวันนี้ เตรียมไว้ให้แล้วนะ'),
        ('คุณคือตัวเอก<br>ของเรื่อง', 'หลงทาง ถามทาง ได้เพื่อนใหม่ <span>ทุกบท</span> HSK มีเรื่องเล่า'),
        ('จำได้จริง<br>หรือแค่คุ้น ๆ?', 'ถามทั้งความหมาย วรรณยุกต์ <span>ตัวอักษร</span> และประโยค'),
        ('ยิ่งจำได้<br>ยิ่งสว่าง', 'หนึ่งจุดคือหนึ่งคำ คำที่เริ่มลืมจะค่อย ๆ หรี่ลง'),
        ('มาตื่นเต้น<br>ที่นี่ก่อน', 'สอบจำลอง HSK และ HSKK แบบจับเวลา จบแล้วมีคำแนะนำ'),
        ('ภาษาจีน<br>ไว้ใช้ที่ทำงาน', '98 หัวข้อ BCT ตั้งแต่ทักทายจนถึงทำสัญญา'),
        ('ลูกค้าโกรธ?<br>คุณทำได้!', 'ขอโทษ หาทางแก้ ให้เขาพอใจ<span>อีกครั้ง</span> ด้วยเสียงของคุณเอง'),
    ],
    'vi': [
        ('Mở ra là<br>học luôn', 'Bài học và từ vựng hôm nay, tớ chuẩn bị sẵn rồi.'),
        ('Bạn là<br>nhân vật chính', 'Lạc đường, hỏi đường, có bạn mới. Bài HSK nào cũng có chuyện.'),
        ('Nhớ thật, hay<br>chỉ thấy quen?', 'Tớ hỏi cả nghĩa, thanh điệu, chữ viết lẫn câu.'),
        ('Càng nhớ, càng sáng', 'Mỗi chấm là một từ. Từ nào sắp quên sẽ mờ dần.'),
        ('Cứ hồi hộp<br>ở đây trước', 'Thi thử HSK và HSKK có tính giờ, xong có lời khuyên.'),
        ('Tiếng Trung cho công sở', '98 chủ đề BCT, từ chào hỏi đến hợp đồng.'),
        ('Khách giận?<br>Bạn làm được!', 'Xin lỗi, tìm cách xử lý, làm khách hài lòng. Bằng giọng của bạn.'),
    ],
}


def data_url(im, fmt='JPEG'):
    b = io.BytesIO()
    im.convert('RGB').save(b, fmt, quality=92)
    return f'data:image/{fmt.lower()};base64,' + base64.b64encode(b.getvalue()).decode()


def font(name, file, weight):
    return f"@font-face{{font-family:{name};src:url('file://{FONTS / file}');font-weight:{weight}}}"


FACES = ''.join([
    font('J', 'hg-500.ttf', 500), font('J', 'hg-600.ttf', 600),
    font('N', 'hg-700.ttf', 500),  # titles: Hanken Grotesk since the audit of 14 Dec (Newsreader left the app)
    font('S', 'serif-sc-900.ttf', 900),
    font('T', 'thai-600.ttf', 500), font('T', 'thai-600.ttf', 600), font('T', 'thai-700.ttf', 700),
])


def page(dev, lang, i, shot):
    W, H, dpr, top, bottom = DEV[dev]
    name, c, pose = SHOTS[i]
    title, sub = CAP[lang][c]
    raw = Image.open(shot)
    # the app without the phone: no status bar, no gesture bar
    raw = raw.crop((0, round(top * dpr), raw.width, raw.height - round(bottom * dpr)))
    tablet = dev != 's26'
    s = W / 1080  # type scale
    cw = round(W * (.8 if tablet else .86))  # the card's width
    left = (W - cw) // 2
    card_top = round((560 if tablet else 640) * s)
    tall = round((395 if tablet else 430) * s)  # Huhu's height
    title_px, sub_px = round((64 if tablet else 72) * s), round((33 if tablet else 38) * s)
    x = left + cw - round((222 if tablet else 224) * s)  # where he stands
    text = x - left - round(tall * REACH[pose] / 103) - round(14 * s)
    svg = scene(W, H, round(H * (.54 if tablet else .58)), 'bct' if name in BCT else 'hsk', tall=2.6 * s, swing=2.4 * s)
    foot = card_top + round(9 * s)
    return f'''<!doctype html><html lang="{lang}"><head><meta charset="utf-8"><style>
{FACES}
*{{margin:0;padding:0;box-sizing:border-box}}
html,body{{width:{W}px;height:{H}px;overflow:hidden}}
body{{position:relative;font-family:J,T,S,sans-serif;color:{INK}}}
svg{{position:absolute;left:0;top:0;display:block}}
.cap{{position:absolute;left:{left}px;width:{text}px;top:0;height:{card_top}px;padding-top:{round(20 * s)}px;display:flex;flex-direction:column;justify-content:center}}
h1{{font-family:N,T,serif;font-weight:500;font-size:{title_px}px;line-height:1.12;letter-spacing:-.5px;text-wrap:balance}}
h1 span,p span{{white-space:nowrap}}
p{{margin-top:{round(20 * s)}px;font-weight:600;font-size:{sub_px}px;line-height:1.36;text-wrap:pretty}}
.card{{position:absolute;left:{left}px;top:{card_top}px;width:{cw}px;height:{H}px;border-radius:{round(58 * s)}px;overflow:hidden;
  background:{CREAM};border:{round(9 * s)}px solid {CREAM}}}
.card img{{display:block;width:100%;border-radius:{round(48 * s)}px {round(48 * s)}px 0 0}}
</style></head><body>{svg}
<div class="cap"><h1>{title}</h1><p>{sub}</p></div>
<div class="card"><img src="{data_url(raw)}"></div>
<svg width="{W}" height="{H}">{huhu(pose, x, foot, tall)}</svg>
</body></html>'''


def poster(dev, lang, free=True):
    W, H = DEV[dev][:2]
    tablet = dev != 's26'
    s = W / 1080 * (.86 if tablet else 1)
    title, sub, word = POSTER[lang]
    tall = round(H * (.45 if tablet else .395))
    foot = round(H * (.915 if tablet else .895))
    ground = round(H * .7)
    svg = scene(W, H, ground, 'hsk', sun=(W // 2, foot - round(tall * .62), round(tall * .56)), tall=3.2 * s, swing=2.6 * s)
    r = round(118 * s)
    badge = f'<div class="free">{word}</div>' if free else ''
    small = '<br>' in word
    return f'''<!doctype html><html lang="{lang}"><head><meta charset="utf-8"><style>
{FACES}
*{{margin:0;padding:0;box-sizing:border-box}}
html,body{{width:{W}px;height:{H}px;overflow:hidden}}
body{{position:relative;font-family:J,T,S,sans-serif;color:{INK};text-align:center}}
svg{{position:absolute;left:0;top:0;display:block}}
.top{{position:absolute;left:0;right:0;top:{round((150 if tablet else 176) * s)}px}}
.name{{font-family:N;font-weight:500;font-size:{round(50 * s)}px;color:#7E2415}}
h1{{margin-top:{round(24 * s)}px;font-family:N,T;font-weight:500;font-size:{round(134 * s)}px;line-height:1.06;letter-spacing:-1.5px}}
.sub{{position:absolute;left:0;right:0;bottom:{round((58 if tablet else 74) * s)}px;font-weight:600;font-size:{round(48 * s)}px;color:{CREAM}}}
.hi{{position:absolute;left:{round(W / 2 + tall * .2)}px;top:{round(foot - tall * 1.2)}px;padding:{round(18 * s)}px {round(10 * s)}px {round(24 * s)}px {round(38 * s)}px;border-radius:{round(48 * s)}px;border-bottom-left-radius:{round(8 * s)}px;
  background:#FFFDF8;border:{round(13 * s)}px solid {INK};font-family:S;font-weight:900;font-size:{round(76 * s)}px;line-height:1.15;color:#A8341F;transform:rotate(5deg)}}
.free{{position:absolute;left:{round(W / 2 - tall * .56)}px;top:{round(foot - tall * 1.19)}px;width:{2 * r}px;height:{2 * r}px;border-radius:50%;background:{CREAM};color:#A8341F;
  border:{round(9 * s)}px solid #A8341F;outline:{round(9 * s)}px solid {CREAM};display:flex;align-items:center;justify-content:center;transform:rotate(-9deg);
  font-family:N,T;font-weight:700;font-size:{round((66 if small else 80) * s)}px;line-height:1.05}}
</style></head><body>{svg}
<svg width="{W}" height="{H}">{huhu('wave', W // 2 - round(tall * .055), foot, tall)}</svg>
<div class="top"><div class="name">Huhu Chinese</div><h1>{title}</h1></div>
<div class="hi">你好！</div>
{badge}<div class="sub">{sub}</div>
</body></html>'''


def main():
    for dev in sys.argv[1:] or list(DEV):
        jobs = []
        for lang in CAP:
            out = ROOT / 'store/listing' / f'{dev}-{lang}'
            out.mkdir(parents=True, exist_ok=True)
            jobs += [(str(out / '1-poster.png'), poster(dev, lang)), (str(out / '1-poster-plain.png'), poster(dev, lang, free=False))]
            for i, (name, _, _) in enumerate(SHOTS):
                jobs.append((str(out / f'{i + 2}-{name[2:]}.png'), page(dev, lang, i, ROOT / 'store/device' / f'{dev}-{lang}' / f'{name}.png')))
        shoot(jobs, *DEV[dev][:2])
        print(dev, len(jobs))


if __name__ == '__main__':
    main()
