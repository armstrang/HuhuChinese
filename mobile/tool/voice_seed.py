#!/usr/bin/env python3
"""Working folders of the recorded voices, rebuilt from the released packs, so a changed line is one new clip and not
all of them again.

A released zip lists only clip names. The `--gen` of make_voice.py, make_shadow_voice.py, make_mock_voice.py, make_speak_voice.py and
make_say_voice.py skips a
clip whose text and voice stand in <out>/index.json, so this writes that index with the lines as they were at --base,
the commit the packs were made from, beside the unpacked clips.

  python3 mobile/tool/voice_seed.py --base 443e889 --zips <folder with the six zips> --work <new folder>

gives <work>/ch (chapter dialogues), <work>/sh (Latihan bicara), <work>/mk (simulations), <work>/sp (HSKK, BCT speaking), <work>/sy
(sentences) and <work>/wd (words): the --out of the tools. Needs no models. Every released clip has passed its read-back, so its scores start at 0;
`--gen --verify` hears them again.
"""
import argparse
import json
import os
import subprocess
import sys
import tempfile
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PACKS = {'ch': 'voice-pack-', 'sh': 'shadow-pack-', 'mk': 'mock-pack-', 'sp': 'speak-pack-', 'sy': 'say-pack-', 'wd': 'word-pack-'}

DUMP = r'''
import csv, json, sys
sys.path.insert(0, sys.argv[1] + '/mobile/tool')
import make_voice as mv, make_shadow_voice as sv
rows = lambda p: [(r['clip'], r['zh'], r['voice'] + ':' + r['speed']) for r in csv.DictReader(open(sys.argv[1] + p, encoding='utf-8'), delimiter='\t')]
said = lambda p: [(r['clip'], r['zh'], f"{r['src']}:{r['speed']}:{r['read']}") for r in csv.DictReader(open(sys.argv[1] + p, encoding='utf-8'), delimiter='\t')]
print(json.dumps({'ch': mv.clips(mv.load_talks(), mv.read_map()), 'sh': sv.load()[0],
                  'mk': rows('/content/mock/clips.tsv'), 'sp': rows('/content/speak/clips.tsv'),
                  'sy': said('/content/speak/say.tsv'), 'wd': said('/content/speak/words.tsv')}))
'''


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', required=True, help='the commit the packs were made from')
    ap.add_argument('--zips', required=True)
    ap.add_argument('--work', required=True)
    a = ap.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        wt = os.path.join(tmp, 'base')
        subprocess.check_call(['git', 'worktree', 'add', '-q', '--detach', wt, a.base], cwd=ROOT)
        try:
            rows = json.loads(subprocess.check_output([sys.executable, '-c', DUMP, wt], cwd=wt))
        finally:
            subprocess.call(['git', 'worktree', 'remove', '--force', wt], cwd=ROOT)
    fixes = [f for f in os.listdir(a.zips) if f.startswith('fix-pack-')]  # recorded again after the packs: over them
    for d, start in PACKS.items():
        found = [f for f in os.listdir(a.zips) if f.startswith(start) and f.endswith('.zip')]
        if len(found) != 1:
            sys.exit(f'{a.zips}: one {start}*.zip expected, found {found}')
        out = os.path.join(a.work, d)
        os.makedirs(out)  # stops at a folder that is there already
        with zipfile.ZipFile(os.path.join(a.zips, found[0])) as z:
            names = json.loads(z.read('index.json'))['clips']
            files = {f.rsplit('.', 1)[0][6:]: f for f in z.namelist() if f.startswith('clips/')}
            for n in names:
                with open(os.path.join(out, os.path.basename(files[n])), 'wb') as f:
                    f.write(z.read(files[n]))
        for f in fixes:
            with zipfile.ZipFile(os.path.join(a.zips, f)) as z:
                for m in z.namelist():
                    n = m[6:].rsplit('.', 1)[0]
                    if m.startswith('clips/') and n in {r[0] for r in rows[d]}:
                        with open(os.path.join(out, os.path.basename(m)), 'wb') as w:
                            w.write(z.read(m))
                        files[n] = m
                        names = [*names, n] if n not in names else names
        # (a word whose reading changed since has a clip of another name)
        names = [n for n in names if d != 'wd' or n in {r[0] for r in rows[d]}]
        lines = {n: {'text': t, 'voice': w, 'ser': 0, 'cer': 0, 'take': 0} for n, t, w in rows[d]}
        missing = [n for n in names if n not in lines]
        if missing:
            sys.exit(f'{found[0]}: {len(missing)} clips are no line at {a.base}, e.g. {missing[:3]}: another commit?')
        index = {}
        for n in names:
            size = os.path.getsize(os.path.join(out, os.path.basename(files[n])))
            index[n] = dict(lines[n], bytes=size, ms=size // 2)  # about: 16 kbps
        with open(os.path.join(out, 'index.json'), 'w', encoding='utf-8') as f:
            json.dump(index, f, ensure_ascii=False, indent=0, sort_keys=True)
        print(f'{out}: {len(names)} clips from {found[0]}')


if __name__ == '__main__':
    main()
