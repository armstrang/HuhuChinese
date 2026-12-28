#!/usr/bin/env python3
"""A small pack of recordings that take the place of others: fix-pack-v1.zip.

When a rule of voice_reading.py changes (or a word's reading), only the lines it touches are recorded again, and Josh uploads one small zip
in place of the big ones. `fetch_voice_pack.sh` unpacks it last, over the clips of the same name; `voice_seed.py` puts its clips into the working folders. When the
big packs are made again they hold these lines too: empty the list then and take the pack out of fetch_voice_pack.sh.

content/speak/fixes.tsv = pack (the working folder: ch sh mk sp sy wd), clip, zh.

  python3 mobile/tool/make_fix_voice.py --list --tts <kokoro dir> --base <commit the big packs were read with> --words <commit of the word pack>
  nice -n 19 python3 mobile/tool/make_fix_voice.py --gen --tts <kokoro dir> --asr <zipformer dir> --out <dir> [--part 0/4]     resumable
  python3 mobile/tool/make_fix_voice.py --zip <dir>
"""
import argparse
import csv
import importlib.util
import json
import os
import subprocess
import sys
import tempfile
import zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_say_voice as say  # noqa: E402
import make_shadow_voice as sv  # noqa: E402
import make_voice as mv  # noqa: E402
import voice_reading  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FIXES = os.path.join(ROOT, 'content', 'speak', 'fixes.tsv')
PACK = 'fix-pack-v1.zip'
# how each pack is encoded: container, ms a frame, kbps
CODE = {'ch': ('webm', 20, 16), 'sh': ('webm', 20, 16), 'mk': ('webm', 20, 16), 'sp': ('ogg', 60, 16), 'sy': ('ogg', 60, 12), 'wd': ('ogg', 60, 16)}
SID, SPEED = mv.voice_of, None


def tsv(path):
    return list(csv.DictReader(open(path, encoding='utf-8'), delimiter='\t'))


def lines():
    """{pack: {clip: row}}, a row = zh, sid, speed, read"""
    def cast(c, t, w, voice):
        sid, speed = voice(w)
        return {'clip': c, 'zh': t, 'sid': sid, 'speed': speed, 'read': ''}

    def of(p, col):
        return {r['clip']: {'clip': r['clip'], 'zh': r['zh'], 'src': r[col], 'sid': int(r[col].split(':')[-1]) if r[col].split(':')[-1].isdigit() else -1,
                            'speed': float(r['speed'] or 1), 'read': r.get('read', '')} for r in tsv(os.path.join(ROOT, p))}
    return {'ch': {c: cast(c, t, w, SID) for c, t, w in mv.clips(mv.load_talks(), mv.read_map())},
            'sh': {c: cast(c, t, w, sv.voice_of) for c, t, w in sv.load()[0]},
            'mk': of('content/mock/clips.tsv', 'voice'), 'sp': of('content/speak/clips.tsv', 'voice'),
            'sy': of('content/speak/say.tsv', 'src'), 'wd': of('content/speak/words.tsv', 'src')}


def changed(base, words, lexicon):
    """the clips that are said otherwise than at `base`"""
    def git(at, p):
        return subprocess.check_output(['git', 'show', f'{at}:{p}'], cwd=ROOT, text=True)
    with tempfile.NamedTemporaryFile('w', suffix='.py', encoding='utf-8') as f:
        f.write(git(base, 'mobile/tool/voice_reading.py'))
        f.flush()
        spec = importlib.util.spec_from_file_location('voice_then', f.name)
        then = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(then)
    a, b = then.Reader(lexicon), voice_reading.Reader(lexicon)
    old = {r.split('\t')[0] for r in git(words, 'content/speak/words.tsv').split('\n')}
    out = []
    for pack, rows in lines().items():
        for c, r in rows.items():
            runs = voice_reading.HAN.findall(mv.spoken(mv.SAY_AS.get(r['zh'], r['zh'])))
            if pack == 'wd':  # a word is read as its list says: only a new clip
                new = c not in old
            else:
                new = any(a.read(x) != b.read(x) for x in runs if len(x) > 1 and x not in b.lex)
            if new:
                out.append((pack, c, r['zh']))
    return out


def main():
    ap = argparse.ArgumentParser()
    for a in ('--list', '--gen'):
        ap.add_argument(a, action='store_true')
    for a in ('--base', '--words', '--zip', '--tts', '--asr', '--out'):
        ap.add_argument(a)
    ap.add_argument('--also', default='', help='clips to add to the list: wd:w-2aca1421,…')
    ap.add_argument('--part', default='0/1')
    ap.add_argument('--threads', type=int, default=1)
    args = ap.parse_args()
    if args.list:
        now, rows = lines(), changed(args.base, args.words, os.path.join(args.tts, 'lexicon-zh.txt'))
        rows += [(p, c, now[p][c]['zh']) for p, c in (x.split(':') for x in args.also.split(',') if x)]
        with open(FIXES, 'w', encoding='utf-8') as f:
            f.write('pack\tclip\tzh\n' + ''.join('\t'.join(r) + '\n' for r in rows))
        print(f'{FIXES}: {len(rows)} clips', {p: sum(r[0] == p for r in rows) for p in CODE})
        return
    todo = tsv(FIXES)
    if args.zip:
        idx = {}
        for f in sorted(os.listdir(args.zip)):
            if f.startswith('index') and f.endswith('.json'):
                idx.update(json.load(open(os.path.join(args.zip, f), encoding='utf-8')))
        good = [r for r in todo if (idx.get(r['clip']) or {}).get('text') == r['zh'] and idx[r['clip']]['ser'] <= mv.MAX_SER]
        for r in todo:
            if r not in good:
                print('left out:', r['clip'], r['zh'][:40], '→', (idx.get(r['clip']) or {}).get('heard'))
        path = os.path.join(os.path.dirname(os.path.abspath(args.zip)), PACK)
        with zipfile.ZipFile(path, 'w', zipfile.ZIP_STORED) as z:
            z.writestr('index.json', json.dumps({'v': 1, 'clips': sorted(r['clip'] for r in good)}, separators=(',', ':')))
            for r in sorted(good, key=lambda r: r['clip']):
                f = f"{r['clip']}.{CODE[r['pack']][0]}"
                z.write(os.path.join(args.zip, f), f'clips/{f}')
        print(f'{path}: {len(good)} of {len(todo)} clips, {os.path.getsize(path) / 1e6:.2f} MB')
        return
    os.makedirs(args.out, exist_ok=True)
    k, n = (int(x) for x in args.part.split('/'))
    path = os.path.join(args.out, f'index{k}.json')
    idx = json.load(open(path, encoding='utf-8')) if os.path.exists(path) else {}
    now = lines()
    mine = [(r['pack'], now[r['pack']][r['clip']]) for r in todo[k::n]]
    mv.voice_of = lambda who: (int(who.split(':')[0]), float(who.split(':')[1]))
    for words in (False, True):
        part = [(p, r) for p, r in mine if (p == 'wd') == words]
        left = [(p, r) for p, r in part if (idx.get(r['clip']) or {}).get('text') != r['zh']]
        if not left:
            continue
        mk = say.WordMaker(args, [r for _, r in left]) if words else mv.Maker(args.tts, args.asr, args.threads, None, [r['zh'] for _, r in left])
        for p, r in left:
            mv.EXT, mv.OPUS_FRAME, mv.OPUS_KBPS = CODE[p]
            idx[r['clip']] = mk.make(r['clip'], r['zh'], f"{r['sid']}:{r['speed']}", args.out)
            with open(path, 'w', encoding='utf-8') as f:
                json.dump(idx, f, ensure_ascii=False, indent=0)
    bad = [c for c in idx if idx[c]['ser'] > mv.MAX_SER]
    print(f'{len(idx)} clips; do not read back: {len(bad)}')
    for c in bad:
        print(' ', c, idx[c]['ser'], idx[c]['text'][:60], '→', idx[c]['heard'][:60])


if __name__ == '__main__':
    main()
