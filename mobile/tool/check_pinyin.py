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
FILES = ['lesson.json', 'story.json', 'shadow.json', 'mock.json', 'speak.json', 'daily_talk.bin', 'grammar.bin', 'dikte.json', 'bct.bin', 'bct_words.bin']
HAN = re.compile('[\u4e00-\u9fff]')
MARK = {m: (v, t + 1) for v, ms in {'a': 'āáǎà', 'e': 'ēéěè', 'i': 'īíǐì', 'o': 'ōóǒò', 'u': 'ūúǔù', 'ü': 'ǖǘǚǜ'}.items() for t, m in enumerate(ms)}
SYL = re.compile(r"(?:[bpmfdtnlgkhjqxrzcsyw]|[zcs]h)?(?:iang|iong|uang|ang|eng|ing|ong|iao|ian|uai|uan|üan|ai|ei|ao|ou|an|en|in|un|ün|ia|ie|iu|ua|uo|ui|üe|ue|er|a|o|e|i|u|ü)r?$")
# readings the word list does not give (names, rarer words, forms that change in a sentence)
MORE = {'儿': 'r', '嗯': 'ǹg ńg en', '露': 'lù lòu', '不': 'bú bu bù', '一': 'yí yì yi yī yāo', '〇': 'líng', '谁': 'shéi shuí', '识': 'zhì', '校': 'jiào', '爪': 'zhǎo zhuǎ',
        '厦': 'xià shà'}
RULES = r'''
[一两三](场)(?:大型|展|招聘|比赛|演出|电影) chǎng
这(场)[雨雪病] cháng
五(一)(?=是|假|劳动|期间) yī
班(长) zhǎng
(长)大 zhǎng
(?<!大)(都)会(?!市) dōu
(只)(?:获得|订|吃|保留|翻译|靠|剩|要|有|是|能|好|想) zhǐ
(长)假 cháng
长(假) jià
放(假) jià
请(假) jià
请[一二三四五六七八九十半几两].?(假) jià
天(假)(?![的装设如期]) jià
睡了一(觉) jiào
睡(觉) jiào
自己(种) zhòng
跌(倒) dǎo
(调)解 tiáo
(调)整 tiáo
(调)查 diào
零(散) sǎn
(赚) zhuàn
给我(看) kàn
(待)人真 dài
万(卷) juàn
运动(量) liàng
(量)力 liàng
睡(着)了 zháo
睡不(着) zháo
(着)急 zháo
(?:是|点|要)(还)书 huán
(还)[钱款盘] huán
月(还)[一二三四五六七八九十] huán
要(还)多少 huán
以前(还)我们用 huán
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
每天(得)换 děi
只(得)一 dé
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
月(供) gōng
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
(不)(?=(.))(?<=\2不)(?<!现在不)(?!得了) bu
得(不)得了 bù
(?:[见看去吃做问说听用学试读买住坐写]|遇到|参加|帮助|失败|解决|舒服|工作|出现|研究|校对|翻新|想(?=过放弃)|打(?=过[一工]))(过)(?![来去马街河桥年生节得着程快大于错]) guo
第(一) yī
十(一)[号点月楼] yī
(?:星期|周)(一)(?![个起直定天些]) yī
号码是(一) yī
(一)点[二三四五六七八九半钟] yī
(?:晚上|下午|早上|中午)(一)点(?!儿) yī
(?:慢|早|快|静|放|大|简单|热|冷|小|多)(一)点(?![二三四五六七八九半钟儿]) yì
(一)点[小感糖钱] yì
[大小](一)号 yí
(一)楼 yī
以.{2,5}(为)[例准基主中] wéi
理解(为) wéi
(?:期|期限|时间)(为)[一二三四五六七八九十两] wéi
选(中)了 zhòng
序(地)上了 de
[么很太真](脏) zāng
(?<![一这各那几多两三])(种)了(?!解) zhòng
种(种)花 zhòng
(种)种花 zhòng
雪(地)里 dì
好(地)理解 de
请(教) jiào
(教)[我你他她您英] jiāo
[箱机](落)在 là
(落)下 luò
(落)了一层 luò
照(片) piàn
[汇单货动电批音交](量) liàng
(?:增|董事|部|店|组|厂|校|队)(长)(?!期) zhǎng
(长)满 zhǎng
[国年月度](都)[会在是] dōu
(行)政 xíng
分(行)(?!动) háng
央(行) háng
(差)旅 chāi
[顺逆时价公](差) chā
(萎)缩 wěi
(框)架 kuàng
标(识) zhì
(囤) tún
缅(甸) diàn
不正(当) dàng
(着)眼(?![镜睛]) zhuó
有(空)吗 kòng
所(得)税 dé
[蛋糖](和)面 hé
空调(调) tiáo
(调)[休薪低高大小] tiáo
[下上](调) tiáo
(转)账 zhuǎn
运(转) zhuǎn
去年(少) shǎo
(把) bǎ
(应)付账 yīng
(应)届 yīng
(佣)金 yòng
(模)板 mú
[明反注带写](?:映|明|动)(了) le
(?:性|被评|评选|任命|提拔|晋升|升|转化|归结|确诊|提升|定位|调整)(为) wéi
聘任.(为) wéi
(为)人民服务 wèi
(为)改观 wéi
以[^为因]{1,9}(为)(?:理由|导向) wéi
抗拒不(了) liǎo
门外(传)来 chuán
(?:生命|事故)(中) zhōng
前程(似)锦 sì
房屋(倒)了 dǎo
向前(倒) dǎo
(?:电脑|射)(中)了 zhòng
(?:适宜|靠|适合)(种) zhòng
(种)满了 zhòng
里(种)的 zhòng
个人(得)失 dé
违法所(得) dé
消息(为)准 wéi
(倒)过?时差 dǎo
滑(倒) dǎo
冻(得)手 de
(剥)豆 bāo
孩子受(累) lèi
放个(假) jià
(切)成 qiē
(?:不停|适当|耐心)(地)(?![方点区面球]) de
灰色(地)带 dì
照顾(好)客 hǎo
[太拧没](干)[^预活什吗嘛事] gān
会(弹) tán
(待)(?:了好|了一|了整|了很|着别|着不|久|太久) dāi
别(待)(?=[在太]) dāi
他(得)(?:重病|的是) dé
(扎)着两 zā
外(教) jiào
(相)框 xiàng
围(着) zhe
(?:穿)(着)[一洁制汉白艳红黑西校] zhe
边(种)着 zhòng
要(种)(?:小麦|粮|菜|花|树) zhòng
适合(种) zhòng
特意(系) jì
(结)(?:满|出) jiē
(调)成 tiáo
(长)出 zhǎng
(?<!城)市(长) zhǎng
上(长)了 zhǎng
(长)蛀 zhǎng
(?<![不得])(了)(?:[事局]|解读|老实|无罪|当地|当年|结婚)(?!的) le
(?:一|这|那)(场)(?:暴风|冰雹|洪水|浩劫|官司|战争|战斗|危机|革命|社会变革|争论|生死较量|实力的较量|决定性的战|突如其来的大雨|大国之间的博弈) cháng
(铺)[着了上在满设平] pū
(?:[桨船舟]|刀)(划) huá
猛(地) de
上(撒)(?![谎娇]) sǎ
[里下](待)[了一二三四五六七八九十几两] dāi
还没(干)(?=别|$) gān
分[一二两三四五六七八九十](?:个月|年)(还) huán
(得)体 dé
穿(着)应当 zhuó
的(觉)$ jiào
边(调)一 tiáo
(?<=看)(看) kan
(?<=问)(问) wen
(?<=尝)(尝) chang
(?<=走)(走)(?!停) zou
(?<=试)(试) shi
(?<=(?<!听)说)(说)(?!笑) shuo
(?<=谈)(谈) tan
(?<=聊)(聊) liao
(?<=听)(听) ting
(?<=想)(想) xiang
(?<![好坏害到长短益用])(处)[于在] chǔ
(尽)是好听 jìn
(?<![内心肝])(脏) zāng
很多人(为)灾 wèi
(劈)柴 pī
一(教)就会 jiāo
(量)脉搏 liáng
(扇)扇子 shān
子(钉)进 dìng
上(钉)了 dìng
(?:说的|山上|满脸)(尽)是 jìn
'''


def plain(s):
    return ''.join(MARK[c][0] if c in MARK else c for c in unicodedata.normalize('NFC', s).lower())


def load(name):
    b = open(os.path.join(DATA, name), 'rb').read()
    return json.loads(b if name.endswith('.json') else zlib.decompress(b, 47 if b[:1] == b'\x78' or b[:2] == b'\x1f\x8b' else -15))


def pairs(o, src, path=''):
    """every (where, hanzi, pinyin) of a data file"""
    if isinstance(o, dict):
        for a, b in (('zh', 'py'), ('zh', 'zp'), ('z', 'zp'), ('z', 'p'), ('z', 'py'), ('q', 'py'), ('text', 'tp'), ('ask', 'askp')):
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


PINYIN = re.compile("[^a-züāáǎàēéěèīíǐìōóǒòūúǔùǖǘǚǜǹńň]")
_ready = {}


def _load():
    if not _ready:
        sys.setrecursionlimit(8000)
        vocab = json.load(open(os.path.join(ROOT, 'content', 'vocab.json'), encoding='utf8'))
        _ready['known'] = readings(vocab)
        _ready['rules'] = [(re.compile(l.split()[0]), l.split()[1:]) for l in RULES.strip().split('\n')]
        _ready['vocab'] = vocab
    return _ready['known'], _ready['rules']


def tone(syl):
    return next((MARK[c][1] for c in syl if c in MARK), 5)


def wrong(z, hs, seg):
    """[(which hanzi, how it is read, the readings that are right)]"""
    _, rules = _load()
    t, out = ''.join(hs), {}
    at = [i for i, c in enumerate(z) if HAN.match(c) or c == '〇']
    for rx, right in rules:
        for m in rx.finditer(t):
            k = m.start(1)
            # (not over a comma: 我马上买。过两天再说)
            if seg[k] not in right and at[m.end() - 1] - at[m.start()] == m.end() - 1 - m.start():
                out[k] = right
    # 不 and 一 before the syllable they are said with: bú duì, bù hǎo, yí gè, yì tiān
    for k, c in enumerate(hs[:-1]):
        if at[k + 1] != at[k] + 1 or k in out:
            continue
        n = tone(seg[k + 1])
        if c == '不' and n < 5 and seg[k] == ('bù' if n == 4 else 'bú'):
            out[k] = ['bú' if n == 4 else 'bù']
        if c == '一' and n < 5 and seg[k] == ('yì' if n == 4 else 'yí') and hs[k + 1] != '个':
            out[k] = ['yí' if n == 4 else 'yì']
    return [(k, seg[k], right) for k, right in sorted(out.items())]


def repair(zh, py):
    """[py] with the readings of RULES put right, everything else untouched (its spaces, capitals and {})"""
    known, _ = _load()
    z = re.sub(r'\{[A-Za-z_]+\}', '', zh)
    if '{}' in zh or not HAN.search(z) or re.search('[A-Za-z0-9]', z):
        return py
    o = unicodedata.normalize('NFC', py)
    skip = [m.span() for m in re.finditer(r'\{[A-Za-z_]+\}', o) if m[0] in zh]
    at = [i for i, c in enumerate(o.lower()) if not PINYIN.match(c) and not any(a <= i < b for a, b in skip)]
    hs, seg = cut(z, ''.join(o[i] for i in at), known)
    if seg is None:
        return py
    for k, was, right in reversed(wrong(z, hs, seg)):
        a = sum(map(len, seg[:k]))
        i, j = at[a], at[a + len(was) - 1] + 1
        new = right[0][0].upper() + right[0][1:] if o[i].isupper() else right[0]
        if '{' in o[i:j] or '}' in o[i:j]:
            continue
        o = o[:i] + new + o[j:]
    return o


def check():
    known, _ = _load()
    vocab = _ready['vocab']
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
        z = re.sub(r'\{[^}]*\}', '', zh)
        if src.startswith('mock'):
            z = re.sub('(^|/)[男女问]：', r'\1', z)
        p = re.sub(r'\{[^}]*\}', '', py) if src[:3] != 'bct' and src[:4] != 'mock' else re.sub('[{}]', '', py)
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
        for k, was, right in wrong(z, hs, seg):
            bad.append((src, f'{hs[k]} dibaca {was}, mestinya {"/".join(right)}', zh, py))
    return len(seen), bad


def main():
    n, bad = check()
    for src, why, zh, py in bad:
        print(f'{src}: {why}\n    {zh[:60]}\n    {py[:90]}')
    print(f'pinyin: {n} kalimat, {len(bad)} salah')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
