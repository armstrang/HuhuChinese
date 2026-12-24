#!/usr/bin/env python3
"""The story pictures' own tool (the drawings: artlib/story/; how to change one: docs/story-pictures.md).

    python3 mobile/tool/story_pics.py sheet h3-05 [h3-06 …] [-o out.png]   the chapters' pictures on one sheet, each
                                                    with its rings and words, who is in it and the line it shows
    python3 mobile/tool/story_pics.py marks [h3-05 …]   writes the `mark:` lines of content/lesson from the drawings
                                                    (all chapters without a name); run it after any at() changed
    python3 mobile/tool/story_pics.py pieces [word]     the shared pieces (kit.py) with their arguments
    python3 mobile/tool/story_pics.py check         what make_art.py --check asks of the story pictures

sheet needs cairosvg and Pillow."""
import inspect
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
ROOT = os.path.dirname(os.path.dirname(HERE))
LESSON = os.path.join(ROOT, 'content', 'lesson')

from artlib import words_food, words_things, words_world, words_people, words_do  # noqa: E402,F401 (registers)
from artlib.ink import svg, fmt  # noqa: E402
from artlib.story import PANELS, PLAIN, PW, PH, who, marks  # noqa: E402
from make_lesson import chapters, core_words, talk_line  # noqa: E402

FIXED_CAST = ('huhu', 'wangdan', 'liuxiaolu', 'suhaimi', 'zhengximo', 'aina')
MOST_PEOPLE = 3


def pics_of(cid):
    return [p for p in PANELS if p.rsplit('-', 1)[0] == cid]


def lines_of(pid):
    """the sentences a dialogue picture shows: 1-4 the first dialogue, 5-8 the second; none for a pattern picture"""
    cid, pic = pid.rsplit('-', 1)
    if not pic.isdigit():
        return []
    k = int(pic) - 1
    talk = chapters()[cid][k // 4]
    refs = [f'{talk}:{k % 4}:zh', f'{talk}:{k % 4}:ex'] + ([f'{talk}:4:zh'] if k % 4 == 3 else [])
    return [(talk_line(r) or ('',))[0] for r in refs]


def mark_lines(cid, vocab):
    """the chapter's `mark:` lines from what its pictures say with stagekit.at(): its core words and the level's words its
    dialogue does not say (HSK 1–2 chapters get those too, syllabus.dart), in the picture of the line that says the word
    when there is one"""
    core = core_words()[chapters()[cid][0]]
    said = {p: ''.join(lines_of(p)) for p in pics_of(cid)}
    level = {w['h'] for w in vocab if str(w['l']) == cid[1]}
    out = {}
    for pid in pics_of(cid):
        for w, x, y, rx, ry, own in marks(pid):
            here = w in said[pid]
            if (w in core or w in level and not any(w in q for q in said.values())) and (w not in out or here and not out[w][0]):
                ring = '' if x is None else f' {x / PW:.3f} {y / PH:.3f} {rx / PW:.3f} {ry / PW:.3f}'
                out[w] = (here, f'mark: {w} | {pid.rsplit("-", 1)[1]}{ring}' + (' | own' if own else ''))
    return [v[1] for v in out.values()]


def lesson_marks():
    """{chapter: its mark: lines as they stand in content/lesson}"""
    out = {}
    for fn in sorted(os.listdir(LESSON)):
        cid = None
        if re.fullmatch(r'[1-6]\.txt', fn):
            with open(os.path.join(LESSON, fn), encoding='utf-8') as f:
                for raw in f:
                    m = re.match(r'## (h\d-\d\d)', raw)
                    cid = m[1] if m else cid
                    if raw.startswith('mark:'):
                        out.setdefault(cid, []).append(raw.rstrip('\n'))
    return out


def write_marks(cids, vocab):
    """puts the chapters' mark: lines into content/lesson: where they stand now, else after `patpic:` or `pair:`"""
    n = 0
    for lv in sorted({c[1] for c in cids}):
        path = os.path.join(LESSON, f'{lv}.txt')
        with open(path, encoding='utf-8') as f:
            blocks = re.split(r'(?=^## )', f.read(), flags=re.M)
        for i, b in enumerate(blocks):
            m = re.match(r'## (h\d-\d\d)', b)
            if not m or m[1] not in cids:
                continue
            ls, new = b.split('\n'), mark_lines(m[1], vocab)
            old = [j for j, x in enumerate(ls) if x.startswith('mark:')]
            if [ls[j] for j in old] == new:
                continue
            at = old[0] if old else 1 + max((j for j, x in enumerate(ls) if x.startswith(('patpic:', 'pair:'))), default=0)
            ls = [x for x in ls if not x.startswith('mark:')]
            blocks[i] = '\n'.join(ls[:at] + new + ls[at:])
            n += 1
            print('marks:', m[1])
        with open(path, 'w', encoding='utf-8') as f:
            f.write(''.join(blocks))
    print(f'marks: {n} chapters changed')


def sound(w, syls):
    s = ''.join(syls).lower()
    return s[:-2] + 'r' if w[-1] == '儿' and s.endswith('ér') else s


def misread(pid, reader, syllables):
    """words of the picture whose line says their hanzi with another sound (海 in 苏海蜜 is fine, 得 děi for de is not):
    the ring would teach the wrong word there, so at() needs own=True"""
    out = []
    for w, *_, own in marks(pid):
        if own or w not in syllables:
            continue
        heard = []
        for z in lines_of(pid):
            sy = []
            for piece, s, _ in reader.cut(z):
                sy += s if s and len(s) == len(piece) else [''.join(s or [])] + [''] * (len(piece) - 1)
            heard += [sound(w, sy[i:i + len(w)]) for i in range(len(z)) if z.startswith(w, i)]
        if heard and not any(h in syllables[w] for h in heard):
            out.append(w)
    return out


def problems(vocab, casts):
    """one to three characters in each picture, everybody of the chapter's cast: has a turn, over a finished level each of
    the fixed cast is seen (Josh, 23 Dec 2026; zhengximo, the office manager, from HSK 4); the lesson files' marks are the
    ones drawn, and no word is ringed where its line reads it another way"""
    import make_speak
    out, seen = [], {}
    reader, syllables = make_speak.Reader(vocab), {}
    for w in vocab:
        syllables.setdefault(w['h'], set()).add(sound(w['h'], w['s']))
    for pid in PANELS:
        there = who(pid)
        if not 1 <= len(there) <= MOST_PEOPLE:
            out.append(f'{pid}: {len(there)} characters, wanted 1 to {MOST_PEOPLE}')
        seen.setdefault(pid.rsplit('-', 1)[0], set()).update(there)
        out += [f'{pid}: {w} is read another way in its line (at(…, own=True))' for w in misread(pid, reader, syllables)]
    for cid, there in seen.items():
        out += [f'{cid}: {k} is in cast: but in no story picture' for k in casts.get(cid, ())
                if k not in there and not any(t.startswith(k + '-') for t in there)]
    for lv in sorted({c[1] for c in casts}):
        chs = [c for c in casts if c[1] == lv]
        if all(c in seen for c in chs):
            there = set().union(*(seen[c] for c in chs))
            out += [f'HSK {lv}: {k} is in no story picture' for k in FIXED_CAST
                    if k not in there and not (k == 'zhengximo' and int(lv) < 4)]
    now = lesson_marks()
    out += [f'{cid}: the mark: lines are not those of the pictures (story_pics.py marks {cid})' for cid in seen
            if now.get(cid, []) != mark_lines(cid, vocab)]
    return out


def sheet(cids, dst):
    """the pictures as the lesson shows them, their rings on top"""
    import io
    import cairosvg
    from PIL import Image, ImageDraw, ImageFont
    font = ImageFont.truetype(os.path.join(ROOT, 'mobile', 'assets', 'fonts', 'sans-sc-700.ttf'), 15)
    pids = [p for c in cids for p in pics_of(c)]
    if not pids:
        raise SystemExit('no such chapter: ' + ' '.join(cids))
    w, cols = 480, 4
    h, k = w * PH // PW, w / PW
    out = Image.new('RGB', (cols * (w + 8), -(-len(pids) // cols) * (h + 68)), '#4a4644')
    for i, pid in enumerate(pids):
        x0, y0 = i % cols * (w + 8), i // cols * (h + 68)
        im = Image.open(io.BytesIO(cairosvg.svg2png(bytestring=fmt(svg(PANELS[pid](), PW, PH)).encode(), output_width=w))).convert('RGB')
        d, rings, whole = ImageDraw.Draw(im), {}, []
        for word, x, y, rx, ry, own in marks(pid):
            rings.setdefault((x, y, rx, ry), []).append(word + '*' * own) if x is not None else whole.append(word + '*' * own)
        for (x, y, rx, ry), words in rings.items():
            d.ellipse(((x - rx) * k, (y - ry) * k, (x + rx) * k, (y + ry) * k), outline='#d000d0', width=2)
            d.text((max(2, (x - rx) * k), max(0, (y - ry) * k - 4)), '/'.join(words), fill='#d000d0', font=font, stroke_width=3, stroke_fill='white')
        d = ImageDraw.Draw(out)
        out.paste(im, (x0, y0 + 20))
        d.text((x0 + 4, y0), pid + '  ' + ' '.join(who(pid)), fill='white', font=font)
        d.text((x0 + 4, y0 + h + 22), ' / '.join(lines_of(pid))[:31], fill='#ddd', font=font)
        d.text((x0 + 4, y0 + h + 42), ('no ring: ' + ' '.join(whole)) if whole else '', fill='#f0c674', font=font)
    out.save(dst)
    print(f'{dst}: {len(pids)} pictures (* = read with its own example)')


def pieces(word=''):
    from artlib.story import base, props, stagekit
    for m in (base, stagekit, props):
        print('##', m.__name__.rsplit('.', 1)[1])
        for n, f in vars(m).items():
            if inspect.isfunction(f) and f.__module__ == m.__name__ and n[0] != '_' and word in n + (f.__doc__ or ''):
                print(f'  {n}{inspect.signature(f)}'.replace(' = ', '='), ('  ' + ' '.join(f.__doc__.split())[:90]) if f.__doc__ else '')


def main(argv):
    cmd, rest = (argv or ['-h'])[0], argv[1:]
    if cmd == 'pieces':
        pieces(*rest[:1])
    elif cmd == 'sheet':
        dst = rest[rest.index('-o') + 1] if '-o' in rest else 'story-sheet.png'
        sheet([c for c in rest if re.fullmatch(r'h\d-\d\d', c)], dst)
    elif cmd in ('marks', 'check'):
        from make_art import vocab, lesson_casts
        if cmd == 'marks':
            write_marks(rest or sorted({p.rsplit('-', 1)[0] for p in PANELS}), vocab())
        else:
            bad = problems(vocab(), lesson_casts())
            print('\n'.join(bad) or 'story pictures: ok')
            return 1 if bad else 0
    else:
        print(__doc__)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
