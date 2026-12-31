#!/usr/bin/env python3
"""The one pack of recorded voices, huhu-voices-v<n>.zip (every page's clips together: Josh uploads a single file), and the way to change a part of it.

Only the lines that are said otherwise than at --base (the commit the pack was made at: HANDOVER.md, section 5) are recorded: other words, another
voice, another reading in voice_reading.py. Then the new pack is the old one with these on top, without the clips no page plays any more.

  python3 mobile/tool/make_fix_voice.py --list --base <commit> --tts <kokoro dir> --out <new dir>        writes <dir>/list.tsv: pack, clip, zh
  nice -n 19 python3 mobile/tool/make_fix_voice.py --gen --tts <kokoro dir> --asr <zipformer dir> --out <dir> [--part 0/3]     resumable
  python3 mobile/tool/make_fix_voice.py --zip huhu-voices-v2.zip --onto huhu-voices-v1.zip --out <dir>
  python3 mobile/tool/make_fix_voice.py --zip huhu-voices-v4.zip --onto huhu-voices-v1.zip huhu-voices-v3-changes.zip qwen-*.zip
      packs of make_qwen_voice.py --zip / --save laid over the old voices: only made ones are replaced, a recording by a person never

Then the new name and its SHA-256 go into fetch_voice_pack.sh. A word read by people (`h:`, `s:`, `p:` in words.tsv) is made by make_say_voice.py word --gen --cmn in a
folder from voice_seed.py.
"""
import argparse
import csv
import hashlib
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
import voice_seed  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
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


def changed(base, lexicon):
    """the clips that are said otherwise than at `base`"""
    with tempfile.NamedTemporaryFile('w', suffix='.py', encoding='utf-8') as f:
        f.write(subprocess.check_output(['git', 'show', f'{base}:mobile/tool/voice_reading.py'], cwd=ROOT, text=True))
        f.flush()
        spec = importlib.util.spec_from_file_location('voice_then', f.name)
        then = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(then)
    a, b = then.Reader(lexicon), voice_reading.Reader(lexicon)
    old, now = ({p: {n: (t, w) for n, t, w in rows} for p, rows in voice_seed.rows_at(at).items()} for at in (base, None))
    out = []
    for pack, rows in now.items():
        for c, (zh, who) in rows.items():
            runs = voice_reading.HAN.findall(mv.spoken(mv.SAY_AS.get(zh, zh)))
            if old[pack].get(c) != (zh, who) or pack != 'wd' and any(a.read(x) != b.read(x) for x in runs):
                out.append((pack, c, zh))
    return out


def fits(index, clip, want, src):
    """a clip of a make_qwen_voice.py pack that takes the old one's place: today's words, never in place of a person, a word only when it is heard as written (a little quick is fine, Josh)"""
    pack, row = want.get(clip, (None, None))
    if not row or index[clip]['text'] != row['zh'] or row.get('src', 'k')[0] in 'hsp':
        print('not taken:', src, clip, index[clip]['text'][:30])
        return False
    most = .3 if pack != 'wd' else .1 if index[clip].get('heard') == row['zh'] else 0
    if index[clip]['faults'] > most:
        print('the old one stays:', clip, index[clip]['text'][:30])
        return False
    return True


def one_pack(path, onto, out):
    """the old pack(s), a later one over an earlier one, with the clips of `out` on top; only the lines of today"""
    want = {c: (p, r) for p, rows in lines().items() for c, r in rows.items()}
    clips, credit = {}, ''
    for src in onto:
        z = zipfile.ZipFile(src)
        index = json.loads(z.read('index.json'))
        for c in index.get('gone', []):
            clips.pop(c, None)
        for m in z.namelist():
            if m.startswith('clips/') and ('clips' in index or fits(index, m[6:].rsplit('.', 1)[0], want, src)):
                clips[m[6:].rsplit('.', 1)[0]] = (m, z)
            elif m == 'CREDITS.txt':
                credit = z.read(m).decode()
    idx = {}
    for f in sorted(os.listdir(out)) if out else []:
        if f.startswith('index') and f.endswith('.json'):
            idx.update(json.load(open(os.path.join(out, f), encoding='utf-8')))
    fresh = 0
    for r in tsv(os.path.join(out, 'list.tsv')) if out else []:
        c, made = r['clip'], idx.get(r['clip'])
        if made and made['text'] == r['zh'] and made['ser'] <= mv.MAX_SER:
            name = f"{c}.{CODE[r['pack']][0]}"
            clips[c] = (f'clips/{name}', os.path.join(out, name))
            fresh += 1
        else:  # an old clip under other words is worse than none
            print('left out:', c, r['zh'][:40], '→', (made or {}).get('heard'))
            clips.pop(c, None)
    gone, silent = sorted(set(clips) - set(want)), sorted(set(want) - set(clips))
    names = sorted(set(clips) & set(want))
    with zipfile.ZipFile(path, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        def put(name, data):
            z.writestr(zipfile.ZipInfo(name, (2026, 1, 1, 0, 0, 0)), data, zipfile.ZIP_DEFLATED, 9)
        put('index.json', json.dumps({'v': 1, 'clips': names}, separators=(',', ':')))
        for n in names:
            m, src = clips[n]
            put(m, src.read(m) if isinstance(src, zipfile.ZipFile) else open(src, 'rb').read())
        put('CREDITS.txt', credit or say.CREDIT)
    print(f'{path}: {len(names)} clips, {fresh} new, {len(gone)} no longer played, {len(silent)} lines without one {silent[:5]}')
    print(f'{os.path.getsize(path):,} bytes, SHA-256 {hashlib.sha256(open(path, "rb").read()).hexdigest()}')


def main():
    ap = argparse.ArgumentParser()
    for a in ('--list', '--gen'):
        ap.add_argument(a, action='store_true')
    for a in ('--base', '--zip', '--tts', '--asr', '--out'):
        ap.add_argument(a)
    ap.add_argument('--onto', nargs='+', default=[])
    ap.add_argument('--part', default='0/1')
    ap.add_argument('--threads', type=int, default=1)
    args = ap.parse_args()
    if args.zip:
        return one_pack(args.zip, args.onto, args.out)
    os.makedirs(args.out, exist_ok=True)
    path = os.path.join(args.out, 'list.tsv')
    if args.list:
        rows = changed(args.base, os.path.join(args.tts, 'lexicon-zh.txt'))
        with open(path, 'w', encoding='utf-8') as f:
            f.write('pack\tclip\tzh\n' + ''.join('\t'.join(r) + '\n' for r in rows))
        print(f'{path}: {len(rows)} clips', {p: sum(r[0] == p for r in rows) for p in CODE})
        return
    todo = tsv(path)
    k, n = (int(x) for x in args.part.split('/'))
    path = os.path.join(args.out, f'index{k}.json')
    idx = json.load(open(path, encoding='utf-8')) if os.path.exists(path) else {}
    now = lines()
    mine = [(r['pack'], now[r['pack']][r['clip']]) for r in todo[k::n]]
    people = [r['clip'] for p, r in mine if r['sid'] < 0]
    if people:
        sys.exit(f'read by people, see the docstring: {people}')
    mv.voice_of = lambda who: (int(who.split(':')[0]), float(who.split(':')[1]))
    for words in (False, True):
        part = [(p, r) for p, r in mine if (p == 'wd') == words]
        left = [(p, r) for p, r in part if (idx.get(r['clip']) or {}).get('text') != r['zh']]
        if not left:
            continue
        turns = []
        if words:
            rest = list(left)
            while rest:
                seen, turn, nxt = set(), [], []
                for item in rest:
                    zh = item[1]['zh']
                    (nxt if zh in seen else turn).append(item)
                    seen.add(zh)
                turns.append(turn)
                rest = nxt
        else:
            turns.append(left)
        for turn in turns:
            mk = say.WordMaker(args, [r for _, r in turn]) if words else mv.Maker(args.tts, args.asr, args.threads, None, [r['zh'] for _, r in turn])
            for p, r in turn:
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
