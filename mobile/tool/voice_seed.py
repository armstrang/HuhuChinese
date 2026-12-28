#!/usr/bin/env python3
"""Working folders of the recorded voices, rebuilt from the released packs, so a changed line is one new clip and not
all of them again.

A released zip lists only clip names. The `--gen` of make_voice.py, make_shadow_voice.py, make_mock_voice.py, make_speak_voice.py and
make_say_voice.py skips a
clip whose text and voice stand in <out>/index.json, so this writes that index with the lines as they were at --base,
the commit the packs were made from, beside the unpacked clips.

  python3 mobile/tool/voice_seed.py --base <commit in HANDOVER.md, section 5> --zip huhu-voices-v1.zip --work <new folder>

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


def rows_at(commit):
    """{pack: [clip, words, voice]} as they were at that commit (None = now)"""
    if commit is None:
        return json.loads(subprocess.check_output([sys.executable, '-c', DUMP, ROOT], cwd=ROOT))
    with tempfile.TemporaryDirectory() as tmp:
        wt = os.path.join(tmp, 'base')
        subprocess.check_call(['git', 'worktree', 'add', '-q', '--detach', wt, commit], cwd=ROOT)
        try:
            return json.loads(subprocess.check_output([sys.executable, '-c', DUMP, wt], cwd=wt))
        finally:
            subprocess.call(['git', 'worktree', 'remove', '--force', wt], cwd=ROOT)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', required=True, help='the commit the pack was made at')
    ap.add_argument('--zip', required=True)
    ap.add_argument('--work', required=True)
    a = ap.parse_args()
    with zipfile.ZipFile(a.zip) as z:
        files = {f[6:].rsplit('.', 1)[0]: f for f in z.namelist() if f.startswith('clips/')}
        for d, rows in rows_at(a.base).items():
            out, index = os.path.join(a.work, d), {}
            os.makedirs(out)  # stops at a folder that is there already
            for n, t, w in rows:
                if n not in files:
                    print(f'{d}: no clip {n}')
                    continue
                data = z.read(files.pop(n))
                with open(os.path.join(out, os.path.basename(f'{n}.{"webm" if d in ("ch", "sh", "mk") else "ogg"}')), 'wb') as f:
                    f.write(data)
                index[n] = {'text': t, 'voice': w, 'ser': 0, 'cer': 0, 'take': 0, 'bytes': len(data), 'ms': len(data) // 2}  # about: 16 kbps
            with open(os.path.join(out, 'index.json'), 'w', encoding='utf-8') as f:
                json.dump(index, f, ensure_ascii=False, indent=0, sort_keys=True)
            print(f'{out}: {len(index)} clips')
    if files:
        sys.exit(f'{len(files)} clips are no line at {a.base}, e.g. {list(files)[:3]}: another commit?')


if __name__ == '__main__':
    main()
