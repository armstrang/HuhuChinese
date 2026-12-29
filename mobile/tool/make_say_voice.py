"""Recorded voices for everything the phone's own voice used to say (Josh, 28 Dec 2026: no phone voice any more):
word-pack-v1.zip (every word of HSK 1–6 and BCT, and of the band past them) and say-pack-v1.zip (the sentences of the
grammar book, the graded readings, the lessons' small messages, 你's model answers, the parts of a dictation).

Words are read by people where they exist: audio-cmn (https://github.com/hugolpz/audio-cmn, CC BY-SA 4.0; words by Yue
Tan, syllables by Chen Wang). A character with several readings takes the syllable of its pinyin, so 长 zhǎng and 长
cháng are two clips. The rest, mostly newer words, is Kokoro (make_voice.py `Maker`), told the reading of the word list.
Example sentences of the word lists are not recorded: the learner reads them (Josh), the microphone listens.

Clip names: a word `w-<8 hex>` = FNV-1a of "<pinyin>|<hanzi>" (the pinyin in small letters without spaces, apostrophes
and hyphens), a syllable `s-zhang3`, a sentence `k-<8 hex>` as in make_speak_voice.py. The app finds them the same way (`VoicePack.wordClip`,
`VoicePack.lineClip`); `say_voice_test` holds content/speak/words.tsv and say.tsv against the content. Ogg Opus with
frames of 60 ms: words at 16 kbps, sentences at 12 kbps (Josh).

Usage (repo root, after make_assets.py, with pypinyin, sherpa-onnx, soundfile and ffmpeg):
  python3 mobile/tool/make_say_voice.py word|say --list [--cmn <audio-cmn clone>] | --check
  nice -n 19 python3 mobile/tool/make_say_voice.py word|say --gen --cmn <clone> --tts <kokoro> --asr <zipformer> --out <dir>
      [--part 0/4] [--threads 1]        resumable
  python3 mobile/tool/make_say_voice.py word|say --zip <out dir>
"""
import argparse
import collections
import csv
import itertools
import json
import os
import re
import subprocess
import sys
import tempfile
import unicodedata
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_mock_voice as mm  # noqa: E402
import make_speak_voice as sv  # noqa: E402
import make_voice as mv  # noqa: E402

SPEAK = os.path.join(mv.ROOT, 'content', 'speak')
DATA = os.path.join(mv.ROOT, 'mobile', 'assets', 'data')
COLS = ['clip', 'from', 'src', 'speed', 'read', 'zh']
CREDIT = ('Words: Audio-CMN (https://github.com/hugolpz/audio-cmn), CC BY-SA 4.0, 2015, Chen Wang, Yue Tan, Nicolas Vion, '
          'Hugo Pierre Lopez; cut, levelled and encoded again, shared alike under CC BY-SA 4.0. Clips marked k: in '
          'content/speak/words.tsv are made with Kokoro-82M v1.1-zh (Apache 2.0).\n')
WORD_VOICE = (14, .9)
# words the model does not say clearly on their own (two recognizers heard something else, 28 Dec 2026): put together from the
# syllables read by people, `p:` in words.tsv
SPLICE = frozenset('抛光 网红 退化 谎话 寓意 商贾 无故 价差 寡头 红冲 好评率 嗜好 遗弃 议题 有偿 私事 晚安 药厂 稀奇 下滑 焕发 一期 蜡染 '
                   '启迪 木偶 完好 哗然 还盘 履约 欣喜 逾期 卡通 访华 换发 呵护 发薪 调薪 行规 马后炮 '
                   '审批 追究 曲线 工地 背包 尽量 因为 基因 握手 不知不觉 发光 心底 易于 '
                   '挂账 长单 一体 发怒 火爆 家禽 喧哗 寻觅 淤泥 壁垒 打岔 股民 画册 华裔 可耻 隐性 调休 慰劳 迭起'.split())
# words the person reads as another word or in another tone: 正当 zhèngdāng (just when) for zhèngdàng (proper), 撇 piē
# for piě, 因为 yínwéi; the last two are cut off in the source
OTHER = frozenset('正当 撇 因为 背包 尽量 地道 工地 人家 追究 曲线 审批 应付 大意 掏 夹 唉 咳 拧 苗 哪 握手 不知不觉'.split())
PACE = {'1': .84, '2': .88, '3': .93, '4': .98, '5': 1.02, '6': 1.05, 'x': 1.0}
HAN = re.compile(r'[\u4e00-\u9fff]')
TONES = {'\u0304': '1', '\u0301': '2', '\u030c': '3', '\u0300': '4'}


def norm(p):
    """a pinyin as it stands in a clip's name"""
    return re.sub(r"[\s'’\-·]", '', unicodedata.normalize('NFC', p.lower()))


def word_clip(h, p):
    return 'w-%08x' % mm.fnv(f'{norm(p)}|{h}')


def num(s):
    """zhǎng → zhang3, lǜ → lv4, de → de5"""
    tone, out = '5', ''
    for c in unicodedata.normalize('NFD', s.lower()):
        if c in TONES:
            tone = TONES[c]
        elif c == '\u0308':
            out = out[:-1] + 'v'
        elif c.isalpha():
            out += c
    return out + tone


# --- what is said -------------------------------------------------------------------------------------------------
def vocab():
    return json.load(open(os.path.join(mv.ROOT, 'content', 'vocab.json'), encoding='utf-8'))


def bct_words():
    return json.load(open(os.path.join(mv.ROOT, 'content', 'bct', 'words.json'), encoding='utf-8'))


def syllables(h, p):
    """the word's syllables, numbered, cut out of its pinyin; None when they do not fit the hanzi"""
    from pypinyin.constants import PINYIN_DICT
    known = syllables.known
    if known is None:
        known = syllables.known = {num(x) for v in PINYIN_DICT.values() for x in v.split(',')} | {'r5'}
        syllables.bare = {x[:-1] for x in known}
    def cuts(part, i=0):
        if i == len(part):
            yield []
        for n in range(min(7, len(part) - i), 0, -1):
            s = num(part[i:i + n])
            if s[:-1] in syllables.bare and sum(c in TONES for c in unicodedata.normalize('NFD', part[i:i + n])) <= 1:
                for rest in cuts(part, i + n):
                    yield [s] + rest
    parts = [unicodedata.normalize('NFC', x) for x in re.split(r"[\s'’\-·]+", p.lower()) if x]
    ways = [sum(w, []) for w in itertools.product(*[list(cuts(x)) for x in parts])]
    if not ways:
        return None
    # bàngōngshì is bàn gōng shì: as many syllables as hanzi, else (zhèr) the fewest
    han = HAN.findall(h)
    fit = [w for w in ways if len(w) == len(han)]
    if not fit:
        return min(ways, key=len)
    own = [{num(x)[:-1] for x in PINYIN_DICT.get(ord(c), '').split(',')} for c in han]
    return max(fit, key=lambda w: sum(s[:-1] in o for s, o in zip(w, own)))


syllables.known = None


def word_rows(cmn):
    people = os.path.join(cmn, '96k', 'hsk'), os.path.join(cmn, '64k', 'syllabs')
    out, reads, per = {}, collections.defaultdict(set), collections.defaultdict(set)
    V, B = vocab(), bct_words()
    for w in V:
        hs = HAN.findall(w['h'])
        if len(hs) == len(w['s']) == len(w['h']):
            for c, s in zip(hs, w['s']):
                if num(s)[-1] != '5':
                    reads[c].add(num(s))
    todo = [(str(w['l']) if w['l'] <= 6 else 'x', w['h'], w['p']) for w in V] + [('bct', w['h'], w['p']) for w in B]
    for _, h, p in todo:
        per[h].add(norm(p))
    for src, h, p in todo:
        name = word_clip(h, p)
        if name in out:
            continue
        syl = syllables(h, p)
        how = None
        if len(h) == 1 and syl and len(syl) == 1:
            if h not in OTHER and len(reads[h] | set(syl)) == 1 and os.path.exists(os.path.join(people[0], f'cmn-{h}.mp3')):
                how = 'h:' + h
            elif syl[0][-1] != '5' and os.path.exists(os.path.join(people[1], f'cmn-{syl[0]}.mp3')):
                how = 's:' + syl[0]
        elif h not in OTHER and len(per[h]) == 1 and os.path.exists(os.path.join(people[0], f'cmn-{h}.mp3')):
            how = 'h:' + h
        if how is None and h in SPLICE:
            how = 'p:' + '+'.join(sandhi(syl))
        sp = '%.3f' % WORD_VOICE[1] if how is None else ''
        out[name] = {'clip': name, 'from': src, 'src': how or f'k:{WORD_VOICE[0]}', 'speed': sp, 'read': ' '.join(syl or []), 'zh': h}
    # every syllable in its tone: a character on its own (writing practice, a tap on one hanzi of a line)
    for f in sorted(os.listdir(people[1])):
        m = re.fullmatch(r'cmn-([a-z]+[1-4])\.mp3', f)
        if m:
            out['s-' + m[1]] = {'clip': 's-' + m[1], 'from': 'syl', 'src': 's:' + m[1], 'speed': '', 'read': m[1], 'zh': m[1]}
    return sorted(out.values(), key=lambda r: r['from'] == 'x')  # the band past HSK 6 is made last


def say_lines():
    """(from, level, text) of every sentence"""
    def load(n):
        return json.load(open(os.path.join(DATA, n), encoding='utf-8'))
    g = json.loads(zlib.decompress(open(os.path.join(DATA, 'grammar.bin'), 'rb').read()))
    for p in g['pts']:
        for o in p.get('own') or []:
            yield 'grammar', str(p['l']), (o.get('z') or o.get('zh')) if isinstance(o, dict) else o[0]
        # (an example that is also a word's sentence is not among a point's own: the book reads it out all the same)
        for e in p.get('eg') or []:
            yield 'grammar', str(p['l']), e['z']
    for cid, c in load('lesson.json')['ch'].items():
        lv = cid[1] if cid[0] == 'h' else {'a': '3', 'b': '5'}[cid[1]]
        for k in ('try', 'msg', 'reply', 'new', 'nreply'):
            if c.get(k):
                yield 'lesson', lv, c[k]['zh']
        for x in c.get('pickpic') or []:
            if not x.get('clip'):
                yield 'lesson', lv, x['zh']
        for x in c.get('pick') or []:
            yield 'lesson', lv, x['say']['zh']
    for cid, s in load('story.json').items():
        if isinstance(s, dict) and s.get('zh'):
            yield 'story', cid[1], s['zh']
    for t in json.load(open(os.path.join(SPEAK, 'daily_talk.json'), encoding='utf-8')):
        lv = str(t.get('lv') or 3)
        for u in t['turns']:
            for v in (t.get('vars') or [{}]) if '{' in u['ex'] else [{}]:
                yield 'answer', lv, re.sub(r'\{(\w+)\}', lambda m: v.get(m[1], {}).get('zh', m[0]), u['ex'])
    for x in load('dikte.json')['l']:
        parts = [p.strip() for p in re.findall(r'[^。！？!?]+[。！？!?]+|[^。！？!?]+$', x[3])]
        if len(parts) > 1:
            for p in parts:
                yield 'dictation', str(x[2]), p
    src = open(os.path.join(mv.ROOT, 'mobile', 'lib', 'app', 'daily_talk.dart'), encoding='utf-8').read()
    for z in re.findall(r"zh: '([^']*[！。])',", src):
        yield 'bridge', '3', z


def plain(z):
    """the words without the learner's own name in front; None when it cannot be left out"""
    z = re.sub(r'^\{ME\}[，,！!]\s*', '', z.strip())
    return None if '{' in z or not HAN.search(z) else z


def say_rows():
    have = {r['clip'] for r in csv.DictReader(open(sv.CLIPS, encoding='utf-8'), delimiter='\t')}
    out = {}
    for src, lv, raw in say_lines():
        z = plain(raw)
        if z is None:
            continue
        name = sv.clip_name('', z)
        if name in have or name in out:
            continue
        sid, base = sv.SAID_BY.get(z) or sv.NARRATORS[zlib.crc32(z.encode()) % 2]
        out[name] = {'clip': name, 'from': src, 'src': f'k:{sid}', 'speed': '%.3f' % (base * PACE.get(lv, 1)), 'read': '', 'zh': z}
    return list(out.values())


# --- making the sound ---------------------------------------------------------------------------------------------
PEOPLE_AF = ('silenceremove=start_periods=1:start_threshold=-48dB:start_silence=0.03,areverse,'
             'silenceremove=start_periods=1:start_threshold=-48dB:start_silence=0.08,areverse,'
             f'highpass=f={mv.HIGHPASS_HZ},loudnorm=I={mv.LUFS}:TP=-1.5:LRA=11')


def symbols(lexicon):
    """numbered syllable → Kokoro's symbols, from the characters that have one reading only"""
    from pypinyin import Style, pinyin
    out, any_tone = {}, {}
    for line in open(lexicon, encoding='utf-8'):
        w, *syms = line.split()
        if len(w) != 1 or not HAN.match(w) or syms.count(syms[-1]) != 1 or syms[-1] not in '12345':
            continue
        r = pinyin(w, style=Style.TONE3, heteronym=True, neutral_tone_with_five=True)[0]
        if len(r) != 1:
            continue
        s = r[0].replace('ü', 'v')
        if s[-1] == syms[-1]:
            out.setdefault(s, syms)
            any_tone.setdefault(s[:-1], syms[:-1])
    for line in open(lexicon, encoding='utf-8'):  # néng, gěi: only characters with a second, rare reading have it
        w, *syms = line.split()
        if len(w) == 1 and HAN.match(w) and syms[-1] in '12345':
            s = num(pinyin(w)[0][0])
            if s[-1] == syms[-1]:
                any_tone.setdefault(s[:-1], syms[:-1])
    out['dei3'] = ['ㄉ', 'ㄟ', '3']
    for s, syms in any_tone.items():
        for t in '12345':
            out.setdefault(s + t, syms + [t])
    return out


def read_as(sym, zh, read):
    """the symbols of a word read as `read` (zhe4 er5 → zhèr), with the tones 一 and 不 take in it"""
    han, syl = HAN.findall(zh), read.split()
    if len(syl) == len(han):
        for i, c in enumerate(han[:-1]):
            if c in '一不' and syl[i][-1] in '14' and syl[i][:-1] in ('yi', 'bu'):
                nxt = syl[i + 1][-1]
                if c == '不' and nxt == '4':
                    syl[i] = 'bu2'
                elif c == '一' and syl[i] == 'yi1' and i == 0 and han[1] not in '一二三四五六七八九十月号':
                    syl[i] = 'yi2' if nxt == '4' else 'yi4'
    out = []
    for s in syl:
        r = s[:-2] + s[-1] if s[:-1] not in sym_bare(sym) and s[-2] == 'r' else None
        got = sym.get(s) or (sym[r][:-1] + ['R', r[-1]] if r and r in sym else None)
        if s in ('er5', 'r5') and out:
            out[-1] = out[-1][:-1] + ['R', out[-1][-1]]
            continue
        if got is None:
            return None
        out.append(got)
    return ' '.join(x for s in out for x in s)


def sym_bare(sym):
    if not hasattr(sym_bare, 'v'):
        sym_bare.v = {s[:-1] for s in sym}
    return sym_bare.v


class WordMaker(mv.Maker):
    """a Maker whose lexicon reads each word as the word list does"""
    def __init__(self, args, rows):
        lex, base = os.path.join(args.tts, 'lexicon-zh.txt'), tempfile.mkdtemp()
        sym, mine, self.unread = symbols(lex), {}, []
        for r in rows:
            got = read_as(sym, r['zh'], r['read']) if r['read'] else None
            if got is None:
                self.unread.append(r['zh'])
            else:
                mine[''.join(HAN.findall(r['zh']))] = got
        for f in os.listdir(args.tts):
            if f != 'lexicon-zh.txt':
                os.symlink(os.path.join(os.path.abspath(args.tts), f), os.path.join(base, f))
        with open(os.path.join(base, 'lexicon-zh.txt'), 'w', encoding='utf-8') as f:
            f.writelines(ln for ln in open(lex, encoding='utf-8') if ln.split(' ', 1)[0] not in mine)
            f.writelines(f'{w} {s}\n' for w, s in mine.items())
        super().__init__(base, args.asr, args.threads, None, [])


def sandhi(syl):
    """a third tone before a third tone is said as a second one"""
    out = list(syl)
    for i in range(len(out) - 2, -1, -1):
        if out[i][-1] == '3' and out[i + 1][-1] == '3':
            out[i] = out[i][:-1] + '2'
    return out


def splice(cmn, src, path):
    """a word out of the people's syllables, each without its silence"""
    import numpy as np
    import soundfile as sf
    out = []
    for name in src[2:].split('+'):
        raw = subprocess.run(['ffmpeg', '-v', 'error', '-threads', '1', '-i', people(cmn, 's:' + name), '-ar', str(mv.SR), '-ac', '1', '-af',
                              'highpass=f=90', '-f', 'f32le', '-'], check=True, capture_output=True).stdout
        a = np.frombuffer(raw, np.float32).copy()
        a /= np.abs(a).max()
        on = np.where(np.abs(a) > .03)[0]
        a = a[max(0, on[0] - 240):on[-1] + 480]
        a[:120] *= np.linspace(0, 1, 120)
        a[-360:] *= np.linspace(1, 0, 360)
        out.append(a)
    x = np.concatenate(out)
    with tempfile.NamedTemporaryFile(suffix='.wav') as w:
        sf.write(w.name, x / np.abs(x).max() * mv.PEAK, mv.SR)
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-threads', '1', '-i', w.name, '-af', f'highpass=f={mv.HIGHPASS_HZ},loudnorm=I={mv.LUFS}:TP=-1.5:LRA=11',
                        '-ar', str(mv.SR), '-ac', '1', '-c:a', 'libopus', '-b:a', f'{mv.OPUS_KBPS}k', '-frame_duration', '60',
                        '-application', 'audio', '-f', 'ogg', path], check=True)


def people(cmn, src):
    kind, name = src.split(':')
    return os.path.join(cmn, '96k/hsk' if kind == 'h' else '64k/syllabs', f'cmn-{name}.mp3')


def generate(args, todo):
    os.makedirs(args.out, exist_ok=True)
    k, n = (int(x) for x in args.part.split('/'))
    idx = os.path.join(args.out, f'index{k}.json' if n > 1 else 'index.json')
    index = json.load(open(idx, encoding='utf-8')) if os.path.exists(idx) else {}

    def save_part():
        if n > 1:
            tmp = idx + '.tmp'
            with open(tmp, 'w', encoding='utf-8') as f:
                json.dump(index, f, ensure_ascii=False, indent=0, sort_keys=True)
            os.replace(tmp, idx)
        else:
            mv.save_index(args.out, index)

    def key(r):
        return f"{r['src']}:{r['speed']}:{r['read']}"
    left = [r for r in todo[k::n] if (index.get(r['clip']) or {}).get('voice') != key(r)
            or not os.path.exists(os.path.join(args.out, r['clip'] + '.ogg'))]
    done = 0

    def keep(r, made):
        nonlocal done
        index[r['clip']] = dict(made, voice=key(r))
        done += 1
        if done % 25 == 0:
            save_part()
            print(f'{done} of {len(left)}, last {r["zh"][:20]} ser {made["ser"]}', flush=True)
    for r in left:
        path = os.path.join(args.out, r['clip'] + '.ogg')
        if r['src'][0] == 'p':
            splice(args.cmn, r['src'], path)
            keep(r, {'text': r['zh'], 'ser': 0, 'cer': 0, 'take': 0, 'bytes': os.path.getsize(path), 'ms': os.path.getsize(path) // 2})
        elif r['src'][0] in 'hs':
            subprocess.run(['ffmpeg', '-v', 'error', '-y', '-threads', '1', '-i', people(args.cmn, r['src']), '-af', PEOPLE_AF, '-ar',
                            str(mv.SR), '-ac', '1', '-c:a', 'libopus', '-b:a', f'{mv.OPUS_KBPS}k', '-frame_duration', '60',
                            '-application', 'audio', '-f', 'ogg', path], check=True)
            keep(r, {'text': r['zh'], 'ser': 0, 'cer': 0, 'take': 0, 'bytes': os.path.getsize(path), 'ms': os.path.getsize(path) // 2})
    rest = [r for r in left if r['src'][0] == 'k']
    mv.voice_of = lambda w: (int(w.split(':')[0]), float(w.split(':')[1]))
    seen = collections.Counter()
    turns = collections.defaultdict(list)  # a word with two readings: one lexicon each
    for r in rest:
        turns[seen[r['zh']] if args.pack == 'word' else 0].append(r)
        seen[r['zh']] += 1
    for t in sorted(turns):
        mk = WordMaker(args, turns[t]) if args.pack == 'word' else mv.Maker(args.tts, args.asr, args.threads, None, [r['zh'] for r in turns[t]])
        if getattr(mk, 'unread', None):
            print('read by the lexicon alone:', mk.unread, flush=True)
        for r in turns[t]:
            keep(r, mk.make(r['clip'], r['zh'], f"{r['src'][2:]}:{r['speed']}", args.out))
    save_part()
    mv.report(index)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('pack', choices=['word', 'say'])
    for a in ('--list', '--check', '--gen'):
        ap.add_argument(a, action='store_true')
    for a in ('--zip', '--tts', '--asr', '--out', '--cmn'):
        ap.add_argument(a)
    ap.add_argument('--part', default='0/1')
    ap.add_argument('--threads', type=int, default=1)
    args = ap.parse_args()
    word = args.pack == 'word'
    path = os.path.join(SPEAK, 'words.tsv' if word else 'say.tsv')
    mv.EXT, mv.OPUS_FRAME, mv.OPUS_KBPS = 'ogg', 60, 16 if word else 12
    mm.PACK = f'{args.pack}-pack-v1.zip'
    if args.list or args.check:
        todo = word_rows(args.cmn) if word else say_rows()
        if args.list:
            with open(path, 'w', encoding='utf-8', newline='') as f:
                w = csv.DictWriter(f, COLS, delimiter='\t', lineterminator='\n')
                w.writeheader()
                w.writerows(todo)
            print(f'{path}: {len(todo)} clips', collections.Counter((r['from'], r['src'][0]) for r in todo).most_common())
        elif todo != list(csv.DictReader(open(path, encoding='utf-8'), delimiter='\t')):
            sys.exit(f'{path} is not what the content says: run make_say_voice.py {args.pack} --list, then make the pack again')
        return
    todo = list(csv.DictReader(open(path, encoding='utf-8'), delimiter='\t'))
    if args.zip:
        mm.make_zip(args.zip, todo, CREDIT if word else None)
    elif args.gen:
        generate(args, todo)


if __name__ == '__main__':
    main()
