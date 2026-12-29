"""Recorded voices for the listening part of the written papers (HSK 1–6, BCT A and B): mock-pack-v1.zip.

What it makes: one clip per spoken line of every listening page in the bank (mobile/assets/data/mock.json, made by
make_mock.py), in the voice pack beside the chapter dialogues (mobile/tool/make_voice.py, fetch_voice_pack.sh). The
sound is made exactly as theirs (`Maker`: Kokoro v1.1-zh, Opus mono 16 kbps, −18 LUFS, read back by the recogniser).

A clip is named after what it says, not where it stands: `x-<8 hex>` = FNV-1a of "<who>|<page id>|<text>" (the
question after a dialogue, 问, without the page id: the same question is one clip on every page). So a line that changes
has no clip until the pack is made again, and the app says that page with the phone's voice; an old clip can never be
heard under a new line. The app finds the name the same way (`VoicePack.paperClip`), and `paper_voice_test` holds the
bank against content/mock/clips.tsv.

Who speaks: two pairs of a man and a woman, one pair a page; the narrator reads the questions; a sentence or a talk by
one person goes to a narrator, a woman or a man by page. Speed follows the level: slow at HSK 1, natural at HSK 6.

Usage (repo root, after make_assets.py):
  python3 mobile/tool/make_mock_voice.py --list      (re)write content/mock/clips.tsv
  python3 mobile/tool/make_mock_voice.py --check     clips.tsv is what the bank says (no deps)
  nice -n 19 python3 mobile/tool/make_mock_voice.py --gen --tts <kokoro dir> --asr <zipformer dir> --out <dir>
      [--threads 2] [--part 0/4] [--verify] [--masters <dir>]    resumable like make_voice.py --gen
  python3 mobile/tool/make_mock_voice.py --zip <out dir>    <out dir>/../mock-pack-v1.zip; a clip that does not read
      back is left out, and the page it stands on is then said by the phone
"""
import argparse
import csv
import json
import os
import re
import sys
import zipfile
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_voice as mv  # noqa: E402

BANK = os.path.join(mv.ROOT, 'mobile', 'assets', 'data', 'mock.json')
CLIPS = os.path.join(mv.ROOT, 'content', 'mock', 'clips.tsv')
PACK = 'mock-pack-v1.zip'
COLS = ['clip', 'level', 'page', 'who', 'voice', 'speed', 'zh']

LISTEN = {'pq', 'pq2', 'pic', 'dq', 'dq2', 'dq4', 'mq', 'ml', 'tf'}
PER_ITEM = {'pic', 'tf'}  # each item says its own lines
TALKS = {'mq', 'ml'}      # the questions are heard after the text

# (Kokoro speaker, its natural speed): the cast's approved voices for the pairs, two others for the narrators
PAIRS = [((76, .95), (23, 1.0)), ((85, 1.0), (8, .95)), ((85, 1.0), (30, 1.0))]  # the third only through PAIR_OF
NARRATORS = [(14, 1.0), (64, 1.0)]
PACE = {'1': .82, '2': .86, '3': .92, '4': .98, '5': 1.04, '6': 1.1, '101': .88, '102': 1.0}

# where the voice above does not say it clearly (the recogniser hears another word): the page's other pair, or, for a
# line of the narrator's, another voice
PAIR_OF = {'2-pic-b2': 2, '102-dq4-b9': 0}
SAID_BY = {'发票': 76, '累': 76, '寄信': 72, '货什么时候能到？': 76}


def fnv(s):
    h = 0x811c9dc5
    for b in s.encode('utf-8'):
        h = ((h ^ b) * 0x01000193) & 0xffffffff
    return h


def clip_name(page, who, text):
    return 'x-%08x' % fnv(f'问||{text}' if who == '问' else f'{who}|{page}|{text}')


def split_lines(z):
    """paper_widgets.dart splitLines: "女：…/男：…" as [(who, text)]"""
    out = []
    for s in (x.strip() for x in z.split('/')):
        if s:
            m = re.match(r'^(男|女|问)[：:](.*)$', s)
            out.append((m.group(1), m.group(2).strip()) if m else ('', s))
    return out


def script(u):
    """every line page [u] can say, as [(who, text)] (paper.dart _script)"""
    if u['k'] in PER_ITEM:
        return [ln for q in u['qs'] for ln in split_lines(q['z'])]
    out = [(x.get('w', ''), x['z']) for x in u.get('say', [])]
    if u['k'] in TALKS:
        out += [('问', q['ask']) for q in u['qs']]
    return out


def rows():
    out, errs = {}, []
    for lv, units in json.load(open(BANK, encoding='utf-8')).items():
        for u in units:
            if u['k'] not in LISTEN:
                continue
            seed = zlib.crc32(u['id'].encode())
            man, woman = PAIRS[PAIR_OF.get(u['id'], seed % 2)]
            for who, text in script(u):
                sid, base = {'男': man, '女': woman, '问': NARRATORS[0]}.get(who, NARRATORS[seed // 2 % 2])
                if who in ('', '问') and text in SAID_BY:
                    sid, base = SAID_BY[text], 1.0
                name = clip_name(u['id'], who, text)
                row = dict(clip=name, level=lv, page='' if who == '问' else u['id'], who=who, voice=str(sid),
                           speed='%.3f' % (base * PACE[lv]), zh=text)
                old = out.get(name)
                if old is None:
                    out[name] = row
                elif old['zh'] != text or old['who'] != who:
                    errs.append(f'{name}: two lines share one name: {old["zh"]} / {text}')
    return list(out.values()), errs


def generate(args, todo):
    os.makedirs(args.out, exist_ok=True)
    k, n = (int(x) for x in args.part.split('/'))
    idx_name = f'index{k}.json' if n > 1 else 'index.json'
    idx_path = os.path.join(args.out, idx_name)
    index = json.load(open(idx_path, encoding='utf-8')) if os.path.exists(idx_path) else {}
    def save_part():
        if n > 1:
            tmp = idx_path + '.tmp'
            with open(tmp, 'w', encoding='utf-8') as f:
                json.dump(index, f, ensure_ascii=False, indent=0, sort_keys=True)
            os.replace(tmp, idx_path)
        else:
            mv.save_index(args.out, index)
    mk = mv.Maker(args.tts, args.asr, args.threads, args.masters, [r['zh'] for r in todo])
    mv.voice_of = lambda who: (int(who.split(':')[0]), float(who.split(':')[1]))
    done = 0
    for r in todo[k::n]:
        who, old = f"{r['voice']}:{r['speed']}", index.get(r['clip'])
        if old and old['text'] == r['zh'] and old['voice'] == who \
                and os.path.exists(os.path.join(args.out, r['clip'] + '.' + mv.EXT)) \
                and not (args.verify and old.get('ser', 0) > mv.MAX_SER and not old.get('remade')):
            continue
        made = mk.make(r['clip'], r['zh'], who, args.out)
        index[r['clip']] = dict(made, **({'remade': 1} if old and args.verify else {}))
        done += 1
        if done % 20 == 0:
            save_part()
            print(f'{done} made, last {r["clip"]} ser {made["ser"]}', flush=True)
    save_part()
    mv.report(index)


def make_zip(out, todo, credit=None):
    index = {}
    for f in sorted(os.listdir(out)):
        if f.startswith('index') and f.endswith('.json'):
            index.update(json.load(open(os.path.join(out, f), encoding='utf-8')))
    names, bad = [], []
    for r in todo:
        c = index.get(r['clip'])
        if c and c['text'] == r['zh'] and os.path.exists(os.path.join(out, r['clip'] + '.' + mv.EXT)):
            (bad if c.get('ser', 0) > mv.MAX_SER else names).append(r['clip'])
    for n in bad:
        print(f'left out (does not read back): {n} {index[n]["text"]} → {index[n].get("heard", "")}')
    names.sort()
    path = os.path.join(os.path.dirname(os.path.abspath(out)), PACK)
    with zipfile.ZipFile(path, 'w', zipfile.ZIP_STORED) as z:
        z.writestr('index.json', json.dumps({'v': 1, 'clips': names}, separators=(',', ':')))
        for n in names:
            z.write(os.path.join(out, f'{n}.{mv.EXT}'), f'clips/{n}.{mv.EXT}')
        if credit:
            z.writestr('CREDITS.txt', credit)
    print(f'{path}: {len(names)} of {len(todo)} clips, {os.path.getsize(path) / 1e6:.1f} MB')


def main():
    ap = argparse.ArgumentParser()
    for a in ('--list', '--check', '--gen', '--verify'):
        ap.add_argument(a, action='store_true')
    for a in ('--zip', '--tts', '--asr', '--out', '--masters'):
        ap.add_argument(a)
    ap.add_argument('--part', default='0/1')
    ap.add_argument('--threads', type=int, default=2)
    args = ap.parse_args()
    todo, errs = rows()
    if errs:
        print('\n'.join(errs))
        sys.exit(1)
    if args.list:
        with open(CLIPS, 'w', encoding='utf-8', newline='') as f:
            w = csv.DictWriter(f, COLS, delimiter='\t', lineterminator='\n')
            w.writeheader()
            w.writerows(todo)
        print(f'clips.tsv: {len(todo)} clips')
        return
    have = list(csv.DictReader(open(CLIPS, encoding='utf-8'), delimiter='\t')) if os.path.exists(CLIPS) else []
    if have != todo:
        print('content/mock/clips.tsv is not what the bank says: run make_mock_voice.py --list, then make the pack again')
        sys.exit(1)
    if args.zip:
        make_zip(args.zip, todo)
    elif args.gen:
        generate(args, todo)
    else:
        print(f'paper voices ok: {len(todo)} clips to make')


if __name__ == '__main__':
    main()
