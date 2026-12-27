"""Shadowing voices (Latihan bicara, HSK 1–3) for their own pack, shadow-pack-v2.zip (docs/shadow-voice-pack.md).

What it makes: one clip per line of every talk in content/shadow/shadow.json, both speakers (the learner shadows every
line): <clip>.webm, the line's `clip` name (sh1-01-00 …). Text, Kokoro speaker id and speed come from
content/shadow/clips.tsv, so nothing is mapped here. The sound is made exactly as the chapter pack's
(mobile/tool/make_voice.py `Maker`: Kokoro v1.1-zh, each sentence on its own, Opus mono 16 kbps WebM, −18 LUFS,
never pitch-shifted, read back by the offline zipformer, a clip that does not read back made again in other ways).
The speakers are unnamed people (a mum, a shopkeeper, friends); children and teenagers use the same adult voices,
since Kokoro has no child voice (as noted in docs/shadow-voice-pack.md).

Usage (repo root):
  python3 mobile/tool/make_shadow_voice.py --check      shadow.json and clips.tsv agree (no deps)
  nice -n 19 python3 mobile/tool/make_shadow_voice.py --gen --tts <kokoro dir> --asr <zipformer dir> --out <dir>
      [--threads 2] [--only sh1-01,sh1-02] [--verify] [--masters <dir>]    resumable like make_voice.py --gen
  python3 mobile/tool/make_shadow_voice.py --zip <out dir>   <out dir>/../shadow-pack-v2.zip (index.json + clips/);
      a clip that still fails its read-back is left out (the phone's voice says that line)
"""
import argparse
import csv
import json
import os
import sys
import zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_voice as mv  # noqa: E402

ROOT = mv.ROOT
SHADOW = os.path.join(ROOT, 'content', 'shadow', 'shadow.json')
CLIPS = os.path.join(ROOT, 'content', 'shadow', 'clips.tsv')
PACK = 'shadow-pack-v2.zip'


def load():
    """[(clip, text, 'kokoro:<sid>:<speed>')] in shadow.json order, plus a list of problems"""
    talks = json.load(open(SHADOW, encoding='utf-8'))['talks']
    rows = {r['clip']: r for r in csv.DictReader(open(CLIPS, encoding='utf-8'), delimiter='\t')}
    out, errs = [], []
    for t in talks:
        voices = {}
        for ln in t['lines']:
            r = rows.get(ln.get('clip'))
            if not r:
                errs.append(f"{t['id']}: line without a clips.tsv row: {ln.get('zh')}")
                continue
            if r['zh'] != ln['zh']:
                errs.append(f"{r['clip']}: clips.tsv says {r['zh']}, shadow.json {ln['zh']}")
            if mv.ME_TOKEN.search(ln['zh']) or mv.SLOT.search(ln['zh']):
                errs.append(f"{r['clip']}: a token in a voiced line: {ln['zh']}")
            who = f"kokoro:{int(r['voice'])}:{float(r['speed'])}"
            voices.setdefault(ln['by'], who)
            if voices[ln['by']] != who:
                errs.append(f"{r['clip']}: speaker {ln['by']} changes voice inside {t['id']}")
            out.append((r['clip'], ln['zh'], who))
        if len(set(voices.values())) < len(voices):
            errs.append(f"{t['id']}: both speakers share a voice")
    if len(out) != len(rows):
        errs.append(f'clips.tsv has {len(rows)} rows, shadow.json {len(out)} lines')
    return out, errs


def voice_of(who):
    if who.startswith('kokoro:'):
        _, sid, speed = who.split(':')
        return int(sid), float(speed)
    return _cast_voice(who)


_cast_voice = mv.voice_of
mv.voice_of = voice_of  # Maker.make looks the voice up through the module


def generate(args, todo):
    os.makedirs(args.out, exist_ok=True)
    idx_path = os.path.join(args.out, 'index.json')
    index = json.load(open(idx_path, encoding='utf-8')) if os.path.exists(idx_path) else {}
    if args.only:
        keep = set(args.only.split(','))
        todo = [c for c in todo if c[0].rsplit('-', 1)[0] in keep]
    mk = mv.Maker(args.tts, args.asr, args.threads, args.masters, [t for _, t, _ in todo])
    done = 0
    for name, text, who in todo:
        old = index.get(name)
        path = os.path.join(args.out, name + '.webm')
        if old and old['text'] == text and old['voice'] == who and os.path.exists(path) \
                and not (args.verify and old.get('ser', 0) > mv.MAX_SER and not old.get('remade')):
            continue
        index[name] = dict(mk.make(name, text, who, args.out), **({'remade': 1} if old and args.verify else {}))
        done += 1
        if done % 20 == 0:
            mv.save_index(args.out, index)
            print(f'{done} made, last {name} ser {index[name]["ser"]}', flush=True)
    mv.save_index(args.out, index)
    mv.report(index)


def make_zip(out, todo):
    index = json.load(open(os.path.join(out, 'index.json'), encoding='utf-8'))
    want = {n: (t, w) for n, t, w in todo}
    names = sorted(n for n, c in index.items() if n in want and (c['text'], c['voice']) == want[n]
                   and os.path.exists(os.path.join(out, n + '.webm')))
    bad = [n for n in names if index[n].get('ser', 0) > mv.MAX_SER]  # still fails its read-back: left out (phone voice)
    names = [n for n in names if n not in bad]
    for n in bad:
        print(f'left out (does not read back): {n} {index[n]["text"]} → {index[n].get("heard", "")}')
    path = os.path.join(os.path.dirname(os.path.abspath(out)), PACK)
    with zipfile.ZipFile(path, 'w', zipfile.ZIP_STORED) as z:
        z.writestr('index.json', json.dumps({'v': 1, 'clips': names}, separators=(',', ':')))
        for n in names:
            z.write(os.path.join(out, n + '.webm'), f'clips/{n}.webm')
    print(f'{path}: {len(names)} of {len(want)} clips, {os.path.getsize(path) / 1e6:.1f} MB')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--gen', action='store_true')
    ap.add_argument('--verify', action='store_true')
    ap.add_argument('--zip')
    ap.add_argument('--tts')
    ap.add_argument('--asr')
    ap.add_argument('--out')
    ap.add_argument('--masters')
    ap.add_argument('--only')
    ap.add_argument('--threads', type=int, default=2)
    args = ap.parse_args()
    todo, errs = load()
    if errs:
        print('\n'.join(errs))
        sys.exit(1)
    if args.zip:
        make_zip(args.zip, todo)
    elif args.gen:
        generate(args, todo)
    else:
        print(f'shadow voices ok: {len(todo)} clips to make')


if __name__ == '__main__':
    main()
