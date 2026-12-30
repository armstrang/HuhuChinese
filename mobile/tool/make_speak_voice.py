"""Recorded voices for the speaking pages: HSKK and Bicara BCT (Josh, 28 Dec 2026): speak-pack-v1.zip.

What it makes: one clip per sentence the app says there: the HSKK bank (assets/data/speak.json: repeats, heard questions,
retells, questions, and the model answers about pictures; read-aloud texts are the learner's), the BCT sentences to
shadow (content/bct/bct.json) and what the clients of Bicara BCT say with the report's model sentences
(lib/app/talk/voice_lines.dart, listed by `dart run tool/talk_lines.dart`). The extra repeats of Menengah
and Lanjutan are the grammar book's sentences (make_say_voice.py).

A clip is named after its words, like the simulations' (make_mock_voice.py): `k-<8 hex>` = FNV-1a of "<who>|<text>", who =
m / f for a client, empty for the narrators. A line that changes has no clip until the pack is made again and is
silent till then. The app finds the name the same way (`VoicePack.lineClip`); `speak_voice_test` holds content/speak/clips.tsv
against the banks. The sound is made as the dialogues' (make_voice.py `Maker`).

Usage (repo root, after make_assets.py; `dart` on the PATH for --list and --check):
  python3 mobile/tool/make_speak_voice.py --list | --check
  nice -n 19 python3 mobile/tool/make_speak_voice.py --gen --tts <kokoro dir> --asr <zipformer dir> --out <dir>
      [--threads 1] [--part 0/4] [--verify] [--masters <dir>]     resumable; the same options as make_mock_voice.py
  python3 mobile/tool/make_speak_voice.py --zip <out dir>
"""
import argparse
import csv
import json
import os
import subprocess
import sys
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_mock_voice as mm  # noqa: E402
import make_voice as mv  # noqa: E402

CLIPS = os.path.join(mv.ROOT, 'content', 'speak', 'clips.tsv')
mm.PACK = 'speak-pack-v1.zip'
mv.EXT, mv.OPUS_FRAME = 'ogg', 60
COLS = ['clip', 'from', 'who', 'voice', 'speed', 'zh']
KINDS = ('r', 'a', 's', 'q', 'p', 'g')  # t is read by the learner, x stays with the phone

NARRATORS = [(14, 1.0), (64, 1.0)]                  # as in the simulations
CLIENT = {'m': (94, 1.0), 'f': (30, .95)}
PACE = {'hskk1': .9, 'hskk2': .97, 'hskk3': 1.03, 'bcta': .92, 'bctb': 1.0, 'talk101': .94, 'talk102': 1.0}
# another voice for a line the first one does not say clearly
SAID_BY = {'请您再说一遍，好吗？': (76, .95)}


def clip_name(who, text):
    return 'k-%08x' % mm.fnv(f'{who}|{text}')


def lines():
    """(from, who, text) of every line"""
    data = os.path.join(mv.ROOT, 'mobile', 'assets', 'data')
    vocab = json.load(open(os.path.join(mv.ROOT, 'content', 'vocab.json'), encoding='utf-8'))
    words = {f'{w["l"]}:{w["h"]}': w for w in vocab}
    for lv, kinds in enumerate(json.load(open(os.path.join(data, 'speak.json'), encoding='utf-8'))['L'], 1):
        for k in KINDS:
            for x in kinds.get(k, []):
                yield f'hskk{lv}', '', x['zh'] if 'zh' in x else words[x['w']]['z']
    bct = json.load(open(os.path.join(mv.ROOT, 'content', 'bct', 'bct.json'), encoding='utf-8'))
    for book in ('a', 'b'):
        for s in bct[book]:
            if s['z'].strip() and not s.get('q'):
                yield f'bct{book}', '', s['z'].strip()
    said = subprocess.check_output(['dart', 'run', 'tool/talk_lines.dart'], cwd=os.path.join(mv.ROOT, 'mobile'), text=True)
    for who, lv, zh in json.loads(said.strip().splitlines()[-1]):
        yield f'talk{lv}', who, zh


def rows():
    out = {}
    for src, who, text in lines():
        name = clip_name(who, text)
        if name in out:
            if (out[name]['who'], out[name]['zh']) != (who, text):
                sys.exit(f'{name}: two lines share one name: {out[name]["zh"]} / {text}')
            continue
        sid, base = SAID_BY.get(text) or CLIENT.get(who) or NARRATORS[zlib.crc32(text.encode()) % 2]
        out[name] = {'clip': name, 'from': src, 'who': who, 'voice': str(sid), 'speed': '%.3f' % (base * PACE[src]), 'zh': text}
    return list(out.values())


def main():
    ap = argparse.ArgumentParser()
    for a in ('--list', '--check', '--gen', '--verify'):
        ap.add_argument(a, action='store_true')
    for a in ('--zip', '--tts', '--asr', '--out', '--masters'):
        ap.add_argument(a)
    ap.add_argument('--part', default='0/1')
    ap.add_argument('--threads', type=int, default=2)
    args = ap.parse_args()
    if args.list:
        todo = rows()
        with open(CLIPS, 'w', encoding='utf-8', newline='') as f:
            w = csv.DictWriter(f, COLS, delimiter='\t', lineterminator='\n')
            w.writeheader()
            w.writerows(todo)
        print(f'clips.tsv: {len(todo)} clips, {sum(len(r["zh"]) for r in todo)} characters')
        return
    have = list(csv.DictReader(open(CLIPS, encoding='utf-8'), delimiter='\t'))
    if args.check and have != rows():
        sys.exit('content/speak/clips.tsv is not what the banks say: run make_speak_voice.py --list, then make the pack again')
    if args.zip:
        mm.make_zip(args.zip, have)
    elif args.gen:
        mm.generate(args, have)
    else:
        print(f'speaking voices ok: {len(have)} clips to make')


if __name__ == '__main__':
    main()
