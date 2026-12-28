"""Does the pinyin the learner sees say what the hanzi say? Run by make_assets.py at its end (a finding stops the build);
on its own: python3 mobile/tool/check_pinyin.py (reads the built assets/data and content/vocab.json).

Audit of 26 Dec 2026: 56 sentences had a wrong reading (都会 dūhuì, 班长 bāncháng, 只 zhī for "only", a "?" for an unknown
word), one grammar example carried another sentence's pinyin, and 127 words said "nǎrr". Nothing had looked.

1. Every hanzi has its syllable: the pinyin is cut into one reading per hanzi. A sentence that cannot be cut has the
   pinyin of another sentence, or misses a word.
2. No "?" or double r left by a generator.
3. RULES: words of several readings that a generator gets wrong. (x) marks the hanzi, then the readings that are right.
   Add a line when a new wrong one turns up.
"""
import json
import os
import re
import sys
import unicodedata
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DATA = os.path.join(ROOT, 'mobile', 'assets', 'data')
FILES = ['lesson.json', 'story.json', 'shadow.json', 'mock.json', 'speak.json', 'daily_talk.bin', 'grammar.bin', 'dikte.json', 'bct.bin']
HAN = re.compile('[\u4e00-\u9fff]')
MARK = {m: (v, t + 1) for v, ms in {'a': 'āáǎà', 'e': 'ēéěè', 'i': 'īíǐì', 'o': 'ōóǒò', 'u': 'ūúǔù', 'ü': 'ǖǘǚǜ'}.items() for t, m in enumerate(ms)}
SYL = re.compile(r"(?:[bpmfdtnlgkhjqxrzcsyw]|[zcs]h)?(?:iang|iong|uang|ang|eng|ing|ong|iao|ian|uai|uan|üan|ai|ei|ao|ou|an|en|in|un|ün|ia|ie|iu|ua|uo|ui|üe|ue|er|a|o|e|i|u|ü)r?$")
# readings the word list does not give (names, rarer words, forms that change in a sentence)
MORE = {'儿': 'r', '嗯': 'ǹg ńg en', '露': 'lù lòu', '不': 'bú bu bù', '一': 'yí yì yi yī yāo', '〇': 'líng', '谁': 'shéi shuí'}
RULES = '''
班(长) zhǎng
(长)大 zhǎng
(?<!大)(都)会(?!市) dōu
(只)(?:获得|吃|保留|翻译|靠|剩|要|有|是|能|好|想) zhǐ
(长)假 cháng
长(假) jià
放(假) jià
请(假) jià
睡了一(觉) jiào
睡(觉) jiào
自己(种) zhòng
跌(倒) dǎo
(调)解 tiáo
(调)整 tiáo
(调)查 diào
零(散) sǎn
正(盛)[。，] shèng
(赚) zhuàn
给我(看) kàn
(待)人真 dài
万(卷) juàn
运动(量) liàng
(量)力 liàng
睡(着)了 zháo
睡不(着) zháo
(着)急 zháo
还是(还)书 huán
(还)钱 huán
知你(结)果 jié
一(通)脾 tòng
(当)作 dàng
(值)日 zhí
值(日) rì
一个(好)学生 hǎo
(干)干净净 gān
(干)净 gān
我们(得)马 děi
就(得)(?:离开|在|去|走|回) děi
我(得)(?:想|走|去|回|跟) děi
也(得)管 děi
还是(得)边 děi
(?:塑料|包装|垃圾|手提)(袋) dài
(得)出了 dé
受不(了) liǎo
忘不(了) liǎo
(重)新 chóng
(重)复 chóng
银(行) háng
(行)业 háng
不(行) xíng
音(乐) yuè
快(乐) lè
方(便)(?!宜) biàn
觉(得) de
(假)期 jià
(教)室 jiào
(教)育 jiào
爱(好) hào
(好)奇 hào
(数)学 shù
(空)气 kōng
(差)不多 chà
出(差) chāi
(差)别 chā
(处)理(?!不) chǔ
(传)统 chuán
自(传) zhuàn
(弹)钢琴 tán
(降)低 jiàng
(角)色 jué
(尽)管 jǐn
(尽)快 jǐn
(难)受 nán
(强)调 qiáng
勉(强) qiǎng
歌(曲) qǔ
多(少) shao shǎo
反(省) xǐng
空(调) tiáo
因(为) wèi wei
认(为) wéi
(为)什么 wèi
(相)信 xiāng
照(相) xiàng
(兴)趣 xìng
(兴)奋 xīng
(应)该 yīng
反(应) yìng
适(应) yìng
提(供) gōng
(几)乎 jī
(背)包 bēi
(冲)突 chōng
(挑)战 tiǎo
(扎)实 zhā
下(载) zài
(曾)经 céng
积(累) lěi
打(折) zhé
仿(佛) fú
'''


def plain(s):
    return ''.join(MARK[c][0] if c in MARK else c for c in unicodedata.normalize('NFC', s).lower())


def load(name):
    b = open(os.path.join(DATA, name), 'rb').read()
    return json.loads(b if name.endswith('.json') else zlib.decompress(b, 47 if b[:1] == b'\x78' or b[:2] == b'\x1f\x8b' else -15))


def pairs(o, src, path=''):
    """every (where, hanzi, pinyin) of a data file"""
    if isinstance(o, dict):
        for a, b in (('zh', 'py'), ('zh', 'zp'), ('z', 'p'), ('z', 'py'), ('q', 'py')):
            if isinstance(o.get(a), str) and isinstance(o.get(b), str) and o[b]:
                yield src + path, o[a], o[b]
                break
        for k, v in o.items():
            yield from pairs(v, src, f'{path}/{o.get("id", k)}')
    elif isinstance(o, list):
        if len(o) >= 2 and all(isinstance(x, str) for x in o[:2]) and HAN.search(o[0]) and not HAN.search(o[1]) and any(c in MARK for c in o[1]):
            yield src + path, o[0], o[1]
        for i, v in enumerate(o):
            yield from pairs(v, src, f'{path}/{i}')


def readings(vocab):
    out = {c: {plain(x) for x in v.split()} for c, v in MORE.items()}
    for d in vocab:
        if len(d['h']) == len(d['s']):
            for c, x in zip(d['h'], d['s']):
                out.setdefault(c, set()).add(plain(x))
    return out


def cut(zh, py, known):
    """one syllable of [py] per hanzi of [zh]; None = they do not say the same"""
    hs = [c for c in zh if HAN.match(c) or c == '〇']
    p = re.sub("[^a-züāáǎàēéěèīíǐìōóǒòūúǔùǖǘǚǜǹńň]", '', unicodedata.normalize('NFC', py).lower())
    q = plain(p)
    dead = set()

    def go(i, j):
        if i == len(hs):
            return [] if j == len(q) else None
        if (i, j) in dead:
            return None
        ks = known.get(hs[i])
        # a hanzi the word list does not know may be any one syllable
        opts = sorted(ks, key=len, reverse=True) if ks else [q[j:j + n] for n in range(6, 0, -1) if SYL.match(q[j:j + n])]
        for o in opts:
            if q.startswith(o, j):
                rest = go(i + 1, j + len(o))
                if rest is not None:
                    return [p[j:j + len(o)]] + rest
        dead.add((i, j))
        return None

    return hs, go(0, 0)


def check():
    sys.setrecursionlimit(8000)
    vocab = json.load(open(os.path.join(ROOT, 'content', 'vocab.json'), encoding='utf8'))
    known = readings(vocab)
    rules = [(re.compile(l.split()[0]), l.split()[1:]) for l in RULES.strip().split('\n')]
    rows = [('kata ' + d['h'], d['z'], re.sub('[{}]', '', d['zp'])) for d in vocab]
    for f in FILES:
        d = load(f)
        rows += pairs(d, f)
        if f == 'dikte.json':
            rows += [(f'{f} {x[0]}/{x[1]}', x[3], x[4]) for x in d['l']]
    bad, seen = [], set()
    for src, zh, py in rows:
        if '{}' in zh:
            continue  # a gap: its pinyin stands for the missing word
        z, p = re.sub(r'\{[^}]*\}', '', zh), re.sub(r'\{[^}]*\}', '', py)
        if (z, p) in seen or not HAN.search(z):
            continue
        seen.add((z, p))
        if p.count('?') > z.count('？') + z.count('?') or re.search(r'rr\b', p):
            bad.append((src, 'tanda "?" atau r dobel', zh, py))
            continue
        if re.search('[A-Za-z0-9]', z):
            continue  # HSK, WiFi, 16G: their letters are not pinyin
        hs, seg = cut(z, p, known)
        if seg is None:
            bad.append((src, 'pinyin bukan milik kalimat ini', zh, py))
            continue
        t = ''.join(hs)
        for rx, right in rules:
            for m in rx.finditer(t):
                s = seg[m.start(1)]
                if s not in right:
                    bad.append((src, f'{t[m.start(1)]} dibaca {s}, mestinya {"/".join(right)}', zh, py))
    return len(seen), bad


def main():
    n, bad = check()
    for src, why, zh, py in bad:
        print(f'{src}: {why}\n    {zh[:60]}\n    {py[:90]}')
    print(f'pinyin: {n} kalimat, {len(bad)} salah')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
