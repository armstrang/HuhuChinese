#!/usr/bin/env python3
"""HSK 1-3 shadowing conversations (draft, content-curriculum, Dec 2026).

Reads the hand-written sources src/h1.py, src/h2.py, src/h3.py (each fills the list T through C(...)), then
  - reads every line's pinyin with the app's own reader (content/tools/sentence_pinyin.py through
    content/speak/bct_missions.py), one syllable per hanzi kept for the tips;
  - picks short sound tips from fixed templates (tips are chosen by rule, so only the templates need a native read);
  - checks: structure, line count and length per level, speakers alternate, words above the level (fewest
    above-level pieces over the app's word list, plus a longest-match pass shown as notes), the grammar point is
    of the level and its words appear, every hanzi in the font subset, no secret words, no title that the daily
    talk bank already has, no long line said twice, Thai polite particles match the speaker;
  - writes shadow.json, check.txt, native-check.tsv, clips.tsv and stats.txt next to src/.

    python3 content/shadow/tools/make_shadow.py [--native]
Needs jieba and pypinyin (the app's reader). Exit 1 when any check fails. --native also writes native-check.tsv
(every line in four languages, for a native read; Josh 21 Dec: not needed now).
Not wired into the app yet: shadow.json is the data for the shadowing step, clips.tsv the voice pack's clip list
(docs/shadow-voice-pack.md).
"""
import argparse
import collections
import inspect
import json
import math
import os
import re
import sys
import unicodedata

HERE = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
L = ('id', 'en', 'th', 'vi')
LINES = {1: 6, 2: 8, 3: 10}          # lines per conversation
MAXH = {1: 10, 2: 14, 3: 20}         # hanzi per line at most
TIPS_MAX = {1: 3, 2: 4, 3: 5}        # tips per conversation at most
HAN = re.compile(r'[\u3400-\u9fff]')
SECRET = ['真仙', '玄仙', '大罗', '仙门', 'HSK 7', 'HSK 8', 'HSK 9', '7–9', '7-9', 'xiānmén', 'zhēnxiān',
          'xuánxiān', 'dàluó']
# words above a conversation's level that it may say: names only (characters of HSK 1 words, or a surname)
ALLOW = {'小明', '大白', '小白', '白先生'}
# glossed phrases above the list (Josh 21 Dec, "Ya, itu juga"): allowed at any level, the line carries the gloss
GLOSS = {
    '没问题': ('tidak masalah', 'no problem', 'ไม่มีปัญหา', 'không vấn đề gì'),
    '杯': ('gelas, cangkir (kata penggolong)', 'cup, glass (measure word)', 'แก้ว (คำลักษณนาม)', 'cốc, ly (lượng từ)'),
}
ALLOW |= set(GLOSS)
# longest-match notes checked by hand: the longer word is not what the line says (line, word)
NOTE_OK = {('“不错”就是“很好”的意思。', '就是'), ('就是我姐姐的大学，她在那儿学习。', '就是')}  # 就 + 是, point 2-074
NOTE_OK |= {('对了！只有多练习，你才能做得快。', '才能'),   # 才 + 能, point 只有……才……
            ('我常常听中文歌，也看中国电影。', '看中')}    # 看 + 中国
# the same, by pattern: the longer word is not there when the line matches the pattern
NOTE_SKIP = {'十分': '十分钟', '有名': '有名字', '个人': '[每几两三四五六七八九十]个人'}
# pinyin of names, as the app writes them (Xiǎo Lǐ)
FIX = {'xiǎomíng': 'Xiǎo Míng', 'Xiǎomíng': 'Xiǎo Míng', 'xiǎo míng': 'Xiǎo Míng', 'Xiǎo míng': 'Xiǎo Míng',
       'dàbái': 'Dàbái', 'xiǎobái': 'Xiǎobái', 'dà bái': 'Dàbái', 'xiǎo bái': 'Xiǎobái', 'Dà bái': 'Dàbái',
       'Xiǎo bái': 'Xiǎobái', 'bái xiānsheng': 'Bái xiānsheng', 'Bái Xiānsheng': 'Bái xiānsheng',
       # the reader's slips: 谁 is shéi in the word list; 和面 (knead) read across 和|面包; 你好 the greeting across 你|好一点儿
       'shuí': 'shéi', 'Shuí': 'Shéi', 'huó miànbāo': 'hé miànbāo', 'Nǐhǎo yìdiǎnr': 'Nǐ hǎo yìdiǎnr',
       'Shuǐlěng bu lěng': 'Shuǐ lěng bu lěng', 'xìng gāo': 'xìng Gāo', 'wànduō': 'wàn duō'}
# clip size: bytes = A + B x hanzi, fitted on the 472 HSK 1-4 single-line clips of voice-pack-v6 (Opus 24 kbps)
CLIP_A, CLIP_B = 892, 850
# voices for the separate shadowing pack (Josh 21 Dec: its own pack, the 80 chapter dialogues stay as they are).
# Kokoro v1.1-zh speaker ids from make_voice.py ROLE_VOICES, the pools for unnamed people, never a cast voice
# (cast: 76 8 85 68 23 60 40). The two speakers of a talk never share a voice. PENDING-JOSH: Josh hears them.
VOICE_POOL = {'m': [(64, 1.0), (72, 0.95), (94, 1.0)], 'f': [(14, 1.0), (30, 0.95), (50, 1.0)]}


def voices_of(sid, ga, gb):
    h = sum(map(ord, sid))
    return {'a': VOICE_POOL[ga][h % 3], 'b': VOICE_POOL[gb][(h + 1) % 3]}

# ---------------------------------------------------------------- tips (fixed templates, 4 languages)
TIPS = {
    'yi4': ('一 dibaca yí sebelum nada 4: {w} {p}.',
            '一 is read yí before a 4th tone: {w} {p}.',
            '一 อ่านว่า yí เมื่ออยู่หน้าเสียง 4: {w} {p}',
            '一 đọc là yí trước thanh 4: {w} {p}.'),
    'yi': ('一 dibaca yì sebelum nada 1, 2, dan 3: {w} {p}.',
           '一 is read yì before tones 1, 2 and 3: {w} {p}.',
           '一 อ่านว่า yì เมื่ออยู่หน้าเสียง 1, 2 และ 3: {w} {p}',
           '一 đọc là yì trước thanh 1, 2 và 3: {w} {p}.'),
    'bu': ('不 dibaca bú sebelum nada 4: {w} {p}.',
           '不 is read bú before a 4th tone: {w} {p}.',
           '不 อ่านว่า bú เมื่ออยู่หน้าเสียง 4: {w} {p}',
           '不 đọc là bú trước thanh 4: {w} {p}.'),
    't33': ('Dua nada 3 berurutan: yang pertama diucapkan nada 2. {w} terdengar {p}.',
            'Two 3rd tones in a row: say the first as a 2nd tone. {w} sounds like {p}.',
            'เสียง 3 สองตัวติดกัน ตัวแรกออกเป็นเสียง 2: {w} ฟังเป็น {p}',
            'Hai thanh 3 liền nhau: thanh đầu đọc thành thanh 2. {w} nghe như {p}.'),
    'er': ('儿 menyatu dengan suku kata sebelumnya, lidah ditekuk: {w} {p}.',
           '儿 joins the syllable before it, with the tongue curled: {w} {p}.',
           '儿 รวมกับพยางค์ก่อนหน้า ม้วนลิ้นขึ้น: {w} {p}',
           '儿 nhập vào âm tiết trước, uốn lưỡi: {w} {p}.'),
    'c': ('c dibaca seperti ts dengan hembusan udara, bukan c seperti dalam "cari": {w} {p}.',
          'c is a ts sound with a puff of air: {w} {p}.',
          'c ออกเสียงคล้าย ts มีลมพ่นออก: {w} {p}',
          'c đọc như ts có bật hơi, không phải c tiếng Việt: {w} {p}.'),
    'z': ('z dibaca seperti ts tanpa hembusan, bukan z seperti dalam "zaman": {w} {p}.',
          'z is like ts with no puff of air, not the z of "zoo": {w} {p}.',
          'z ออกเสียงคล้าย ts แต่ไม่มีลมพ่นออก: {w} {p}',
          'z đọc như ts không bật hơi: {w} {p}.'),
    'q': ('q bukan k: ucapkan seperti c dengan hembusan, bibir melebar: {w} {p}.',
          'q is not k: say a breathy ch with the lips spread: {w} {p}.',
          'q ไม่ใช่เสียง k: ออกคล้าย ช มีลมพ่น ริมฝีปากยิ้ม: {w} {p}',
          'q không phải k: đọc gần như ch bật hơi, môi dẹt: {w} {p}.'),
    'x': ('x bukan ks: bunyi sy yang lembut, bibir melebar: {w} {p}.',
          'x is not ks: a soft sy sound with the lips spread: {w} {p}.',
          'x ไม่ใช่ ks: ออกคล้าย ซ เบา ๆ ริมฝีปากยิ้ม: {w} {p}',
          'x không phải ks: âm mềm, môi dẹt: {w} {p}.'),
    'v': ('Vokal ini ü: ucapkan i sambil membulatkan bibir: {w} {p}.',
          'This vowel is ü: say i with rounded lips: {w} {p}.',
          'สระนี้คือ ü: ออกเสียง อี แล้วห่อปาก: {w} {p}',
          'Nguyên âm này là ü: đọc i và tròn môi: {w} {p}.'),
    'r': ('r tidak bergetar: tekuk lidah ke belakang tanpa getaran: {w} {p}.',
          'r is not rolled: curl the tongue back, no trill: {w} {p}.',
          'r ไม่ใช่ ร รัวลิ้น: ม้วนลิ้นไปด้านหลังเบา ๆ: {w} {p}',
          'r không rung lưỡi: cong lưỡi về sau: {w} {p}.'),
    'ian': ('ian diucapkan seperti "ien": {w} {p}.',
            'ian is said like "ien": {w} {p}.',
            'ian ออกเสียงคล้าย เอียน: {w} {p}',
            'ian đọc gần như "iên": {w} {p}.'),
    'ptk': ('{c} perlu hembusan udara; tanpa itu terdengar seperti {u}: {w} {p}.',
            '{c} needs a puff of air; without it, it sounds like {u}: {w} {p}.',
            '{c} ต้องมีลมพ่นออก ถ้าไม่มีจะฟังเป็น {u}: {w} {p}',
            '{c} phải bật hơi; không bật hơi sẽ nghe thành {u}: {w} {p}.'),
    'retro': ('{c}: ujung lidah ditekuk ke belakang, beda dengan {u} yang datar: {w} {p}.',
              '{c}: curl the tongue tip back, unlike the flat {u}: {w} {p}.',
              '{c}: ม้วนปลายลิ้นไปด้านหลัง ต่างจาก {u} ที่ลิ้นแบน: {w} {p}',
              '{c}: cong đầu lưỡi về sau, khác với {u} lưỡi phẳng: {w} {p}.'),
    'n5': ('Nada netral: suku kata terakhir {w} pendek dan ringan: {p}.',
           'Neutral tone: the last syllable of {w} is short and light: {p}.',
           'เสียงเบา: พยางค์สุดท้ายของ {w} ออกสั้นและเบา: {p}',
           'Thanh nhẹ: âm tiết cuối của {w} đọc ngắn và nhẹ: {p}.'),
    'e': ('e di sini bukan é: bibir santai, bunyi dari tenggorokan: {w} {p}.',
          'e here is not é: keep the lips relaxed and say it from the throat: {w} {p}.',
          'e ตรงนี้ไม่ใช่ เอ: ปากผ่อนคลาย ออกคล้าย เออ: {w} {p}',
          'e ở đây không phải e tiếng Việt: môi thả lỏng, đọc gần như ơ: {w} {p}.'),
}
PRIO = ['yi4', 'yi', 'bu', 't33', 'er', 'c', 'z', 'q', 'x', 'v', 'r', 'ian', 'ptk', 'retro', 'e', 'n5']
GROUP = {k: (0 if k in ('yi4', 'yi', 'bu', 't33', 'er') else 2 if k == 'n5' else 1) for k in PRIO}
TONE_MARKS = {1: 'āēīōūǖ', 2: 'áéíóúǘ', 3: 'ǎěǐǒǔǚ', 4: 'àèìòùǜ'}


def tone_of(s):
    for t, m in TONE_MARKS.items():
        if any(ch in s for ch in m):
            return t
    return 5


def base(s):
    s = unicodedata.normalize('NFD', s.lower())
    s = ''.join(ch for ch in s if unicodedata.category(ch) != 'Mn' or ch == '\u0308')
    return unicodedata.normalize('NFC', s)


def to_tone2(s):
    """a 3rd-tone syllable written with the 2nd tone (tone sandhi, for the tip)"""
    return s.translate(str.maketrans('ǎěǐǒǔǚ', 'áéíóúǘ'))


# ---------------------------------------------------------------- sources
T = []


def C(sid, gram, title, a, b, lines):
    T.append(dict(id=sid, gram=gram, title=title, a=a, b=b, lines=lines))


def load_sources():
    for lv in (1, 2, 3):
        p = os.path.join(HERE, 'src', 'h%d.py' % lv)
        if os.path.exists(p):
            exec(compile(open(p, encoding='utf8').read(), p, 'exec'), {'C': C})


# ---------------------------------------------------------------- the app's reader, one syllable per hanzi
def reader(repo):
    sys.path.insert(0, os.path.join(repo, 'content', 'speak'))
    sys.path.insert(0, os.path.join(repo, 'content', 'tools'))
    import warnings
    warnings.filterwarnings('ignore')
    import bct_missions as bm
    sp, vocab = bm._reader()
    src = inspect.getsource(sp.read_sentence)
    cut = src.index('    # words; 们 joins the word before')
    sp.__dict__['_shadow_hook'] = fix_syllables
    # the reader with this draft's corrections (fix_syllables) put in before the words are joined
    exec(src[:cut] + '    syl = _shadow_hook(z, syl)\n' + src[cut:], sp.__dict__)
    exec(src[:cut].replace('def read_sentence(', 'def read_syllables(') + '    syl = _shadow_hook(z, syl)\n'
         + '    return syl, spans\n', sp.__dict__)
    return bm, sp, vocab


def fix_syllables(z, syl):
    """the reader's slips in these lines: 教 the verb is jiāo (the word list), not jiào (教室 stays jiàoshì);
    一点 without 儿 is a clock time, yī diǎn; 地方 'place' is dìfang (HSK 3), not dìfāng 'local' (HSK 6)"""
    syl = list(syl)
    for i, c in enumerate(z):
        nxt = z[i + 1] if i + 1 < len(z) else ''
        if c == '教' and syl[i] == 'jiào' and nxt not in '室材':
            syl[i] = 'jiāo'
        elif c == '一' and nxt == '点' and z[i + 2:i + 3] != '儿' and syl[i] in ('yì', 'yí'):
            syl[i] = 'yī'
        elif c == '地' and nxt == '方' and syl[i + 1] == 'fāng':
            syl[i + 1] = 'fang'
    return syl


def syllables(sp, vocab, z):
    syl, spans = sp.read_syllables(z, '\u0000', vocab)
    return syl, spans


# ---------------------------------------------------------------- word levels
def word_levels(repo):
    """hanzi -> lowest level; hanzi -> {reading: lowest level} for words written alike but read apart (只 zhī L1, zhǐ L3)"""
    lv, rd = {}, collections.defaultdict(dict)
    for d in json.load(open(os.path.join(repo, 'content', 'vocab.json'), encoding='utf8')):
        if d['l'] <= 6:
            lv[d['h']] = min(int(d['l']), lv.get(d['h'], 99))
            r = re.sub(r"[\s']", '', d['p'].lower())
            rd[d['h']][r] = min(int(d['l']), rd[d['h']].get(r, 99))
    return lv, {h: v for h, v in rd.items() if len(v) > 1}


def cut_min(s, lex, lvl, maxlen):
    """fewest above-level pieces, then fewest pieces; a piece is a word of the list or one character"""
    n = len(s)
    best = [None] * (n + 1)
    best[0] = (0, 0, [])
    for i in range(n):
        if best[i] is None:
            continue
        for k in range(1, min(maxlen, n - i) + 1):
            w = s[i:i + k]
            if k > 1 and w not in lex and w not in ALLOW:
                continue
            above = 0 if (w in ALLOW or (w in lex and lex[w] <= lvl)) else 1
            cand = (best[i][0] + above, best[i][1] + 1, best[i][2] + [w])
            if best[i + k] is None or cand[:2] < best[i + k][:2]:
                best[i + k] = cand
    return best[n][2]


def cut_long(s, lex, maxlen):
    i, out = 0, []
    while i < len(s):
        for k in range(min(maxlen, len(s) - i), 0, -1):
            if s[i:i + k] in lex or s[i:i + k] in ALLOW or k == 1:
                out.append(s[i:i + k])
                i += k
                break
    return out


# ---------------------------------------------------------------- grammar points of HSK 1-3
def grammar(repo):
    G = {}
    for lv in (1, 2, 3):
        cur = None
        for line in open(os.path.join(repo, 'content', 'grammar', '%d.txt' % lv), encoding='utf8'):
            if line.startswith('= '):
                cur = {'lv': lv, 'name': line[2:].strip(), 'k': '', 'm': ''}
            elif cur is not None and line.startswith('i: '):
                G[line[3:].strip()] = cur
            elif cur is not None and line.startswith('k: '):
                cur['k'] = line[3:].strip()
            elif cur is not None and line.startswith('m: '):
                cur['m'] = line[3:].strip()
    return G


# ---------------------------------------------------------------- tips
def tip_candidates(z, syl, spans, lex):
    """(key, w, p, c, u) for one line; w = the word holding the sound, p = its pinyin (the spoken form for t33)"""
    out = []
    piece = {}
    for a, b in spans:
        for i in range(a, b):
            piece[i] = (a, b)

    def wp(i):
        a, b = piece[i]
        w = z[a:b]
        p = ''.join(syl[a:b])
        return w, p

    for i, ch in enumerate(z):
        if not HAN.match(ch) or not syl[i]:
            continue
        s = syl[i]
        bs = base(s)
        t = tone_of(s)
        a, b = piece[i]
        w, p = wp(i)
        if (ch == '一' and s in ('yí', 'yì') or ch == '不' and s == 'bú') and i + 1 < len(z):
            if b - a > 1:                       # inside a word: 一下, 不客气
                w2, p2 = w, p
            else:                               # with the word after it: 一个, 不贵
                na, nb = piece[i + 1]
                w2, p2 = z[i:nb], s + ' ' + ''.join(syl[i + 1:nb])
            out.append(('bu' if ch == '不' else 'yi4' if s == 'yí' else 'yi', w2, p2, '', ''))
            continue
        if s.endswith('r') and i + 1 < len(z) and z[i + 1] == '儿' and not syl[i + 1]:
            out.append(('er', w, p, '', ''))
        if i + 1 < b and t == 3 and tone_of(syl[i + 1]) == 3 and syl[i + 1]:
            out.append(('t33', w, ''.join(syl[a:i]) + to_tone2(s) + ''.join(syl[i + 1:b]), '', ''))
        if t == 5:
            continue
        if bs.startswith('zh'):
            out.append(('retro', w, p, 'zh', 'z'))
        elif bs.startswith('ch'):
            out.append(('retro', w, p, 'ch', 'c'))
        elif bs.startswith('sh'):
            out.append(('retro', w, p, 'sh', 's'))
        elif bs.startswith('z'):
            out.append(('z', w, p, '', ''))
        elif bs.startswith('c'):
            out.append(('c', w, p, '', ''))
        elif bs.startswith('q'):
            out.append(('q', w, p, '', ''))
        elif bs.startswith('x'):
            out.append(('x', w, p, '', ''))
        elif bs.startswith('r') and bs != 'r':
            out.append(('r', w, p, '', ''))
        if bs.startswith(('p', 't', 'k')):
            out.append(('ptk', w, p, bs[0], {'p': 'b', 't': 'd', 'k': 'g'}[bs[0]]))
        if re.match(r'^(j|q|x|y)u', bs) or 'ü' in bs:
            out.append(('v', w, p, '', ''))
        if bs.endswith('ian') or bs == 'yan':
            out.append(('ian', w, p, '', ''))
        if bs in ('e', 'he', 'ge', 'ke', 'che', 'she', 'zhe', 're', 'ze', 'ce', 'se', 'te', 'me', 'le', 'de'):
            out.append(('e', w, p, '', ''))
    for a, b in spans:
        w = z[a:b]
        if b - a >= 2 and w in lex and syl[b - 1] and tone_of(syl[b - 1]) == 5 and not syl[b - 1].endswith('r'):
            out.append(('n5', w, ''.join(syl[a:b]), '', ''))
    return out


def render_tip(tip, lang):
    tpl = TIPS[tip['k']][L.index(lang)]
    return tpl.format(w=tip['w'], p=tip['p'], c=tip.get('c', ''), u=tip.get('u', ''))


# ---------------------------------------------------------------- main
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--repo', default=os.path.abspath(os.path.join(HERE, '..', '..')))
    ap.add_argument('--native', action='store_true')
    args = ap.parse_args()
    repo = args.repo
    load_sources()
    bm, sp, vocab = reader(repo)
    lex, readings = word_levels(repo)
    maxlen = max(len(w) for w in lex)
    G = grammar(repo)
    charset = set(open(os.path.join(repo, 'mobile', 'assets', 'fonts', 'charset.txt'), encoding='utf8').read())
    daily = json.load(open(os.path.join(repo, 'content', 'speak', 'daily_talk.json'), encoding='utf8'))
    old_titles = {lang: {d['title'][lang].strip().lower() for d in daily} for lang in L}

    errors, notes = [], []
    talks = []
    seen_ids, seen_titles = set(), {lang: set() for lang in L}
    long_lines = collections.defaultdict(list)
    tip_use = collections.Counter()
    words_by_lv = {1: collections.Counter(), 2: collections.Counter(), 3: collections.Counter()}
    talk_new = {}
    gloss_use = collections.Counter()

    for c in T:
        sid = c['id']
        m = re.fullmatch(r'sh([123])-(\d\d)', sid)
        if not m:
            errors.append('%s: id must be shN-NN' % sid)
            continue
        lv = int(m.group(1))
        if sid in seen_ids:
            errors.append('%s: id twice' % sid)
        seen_ids.add(sid)
        if len(c['title']) != 4 or len(c['a']) != 2 or len(c['b']) != 2:
            errors.append('%s: title/speaker fields' % sid)
            continue
        for j, lang in enumerate(L):
            t = c['title'][j].strip().lower()
            if t in old_titles[lang]:
                errors.append('%s: title "%s" is a daily talk title already' % (sid, c['title'][j]))
            if t in seen_titles[lang]:
                errors.append('%s: title "%s" twice' % (sid, c['title'][j]))
            seen_titles[lang].add(t)
        g = G.get(c['gram'])
        if not g:
            errors.append('%s: grammar point %s unknown' % (sid, c['gram']))
        elif g['lv'] != lv:
            errors.append('%s: grammar point %s is HSK %d' % (sid, c['gram'], g['lv']))
        lines = c['lines']
        if len(lines) != LINES[lv]:
            errors.append('%s: %d lines, HSK %d wants %d' % (sid, len(lines), lv, LINES[lv]))
        genders = {'a': c['a'][0], 'b': c['b'][0]}
        out_lines = []
        allzh = ''
        for k, ln in enumerate(lines):
            if len(ln) != 6:
                errors.append('%s line %d: wants (who, zh, id, en, th, vi)' % (sid, k))
                continue
            who, zh = ln[0], ln[1]
            tr = dict(zip(L, ln[2:]))
            if who != 'ab'[k % 2]:
                errors.append('%s line %d: speakers must alternate a, b' % (sid, k))
            if any(not v.strip() for v in tr.values()):
                errors.append('%s line %d: empty translation' % (sid, k))
            nh = len(HAN.findall(zh))
            if nh > MAXH[lv]:
                errors.append('%s line %d: %d hanzi, HSK %d allows %d: %s' % (sid, k, nh, lv, MAXH[lv], zh))
            miss = sorted({ch for ch in zh if HAN.match(ch) and ch not in charset})
            if miss:
                errors.append('%s line %d: not in the font subset: %s' % (sid, k, ''.join(miss)))
            for sw in SECRET:
                if sw in zh or any(sw in v for v in tr.values()):
                    errors.append('%s line %d: secret word %s' % (sid, k, sw))
            # Thai polite particles must fit the speaker
            th = tr['th']
            if genders[who] == 'f' and ('ครับ' in th or 'ผม' in th):
                errors.append('%s line %d: female speaker, Thai has ครับ/ผม: %s' % (sid, k, th))
            if genders[who] == 'm' and re.search(r'ค่ะ|คะ|ดิฉัน', th.replace('คะแนน', '')):
                errors.append('%s line %d: male speaker, Thai has ค่ะ/คะ/ดิฉัน: %s' % (sid, k, th))
            syl, spans = syllables(sp, vocab, zh)
            # words above the level
            for mt in re.finditer(r'[\u3400-\u9fff]+', zh):
                part, pos = mt.group(0), mt.start()
                for w in cut_min(part, lex, lv, maxlen):
                    r = ''.join(syl[pos:pos + len(w)]).lower()
                    pos += len(w)
                    if w in readings:
                        rl = readings[w].get(r)
                        if rl is None:
                            notes.append('%s line %d: %s read %s, a reading the word list does not give (%s): %s'
                                         % (sid, k, w, r, ', '.join(readings[w]), zh))
                        elif rl > lv:
                            errors.append('%s line %d: %s read %s is HSK %d: %s' % (sid, k, w, r, rl, zh))
                            continue
                    if w in ALLOW:
                        continue
                    if w not in lex:
                        errors.append('%s line %d: %s is no word of the list (above HSK 6?): %s' % (sid, k, w, zh))
                    elif lex[w] > lv:
                        errors.append('%s line %d: %s is HSK %d: %s' % (sid, k, w, lex[w], zh))
                    else:
                        words_by_lv[lv][w] += 1
                for w in cut_long(part, lex, maxlen):
                    if (w in lex and lex[w] > lv and w not in ALLOW and (zh, w) not in NOTE_OK
                            and not (w in NOTE_SKIP and re.search(NOTE_SKIP[w], zh))):
                        notes.append('%s line %d: longest match finds %s (HSK %d), read as smaller words: %s'
                                     % (sid, k, w, lex[w], zh))
            if nh >= 6:
                long_lines[zh].append('%s:%d' % (sid, k))
            allzh += zh + '\n'
            py = bm.py(zh)
            for x, y in FIX.items():
                py = py.replace(x, y)
            ol = {'by': who, 'zh': zh, 'py': py, 'tr': tr, '_syl': syl, '_spans': spans, 'clip': '%s-%02d' % (sid, k)}
            gl = [w for w in GLOSS if w in zh]
            if gl:
                ol['gloss'] = {w: dict(zip(L, GLOSS[w])) for w in gl}
                gloss_use.update(gl)
            out_lines.append(ol)
        if lines and re.search(r'[？?]\s*$', lines[-1][1]):
            errors.append('%s: the last line is a question, the talk ends open: %s' % (sid, lines[-1][1]))
        if g and g['k']:
            hit = any(re.search(g['k'], ln) and (not g['m'] or re.search(g['m'], ln)) for ln in allzh.split('\n'))
            if not hit:
                errors.append('%s: grammar point %s (%s) shows in no line' % (sid, c['gram'], g['k']))
        # tips: each sound at most once per conversation, rarer sounds first, one per line
        cands = []
        for k, ol in enumerate(out_lines):
            for key, w, p, cc, uu in tip_candidates(ol['zh'], ol['_syl'], ol['_spans'], lex):
                cands.append((PRIO.index(key), k, key, w, p, cc, uu))
        chosen, used_keys, used_lines = {}, set(), set()
        for _, k, key, w, p, cc, uu in sorted(cands, key=lambda x: (GROUP[x[2]], tip_use[x[2]], x[0], x[1])):
            if len(chosen) >= TIPS_MAX[lv]:
                break
            if key in used_keys or k in used_lines:
                continue
            tip = {'k': key, 'w': w, 'p': p}
            if cc:
                tip['c'], tip['u'] = cc, uu
            chosen[k] = tip
            used_keys.add(key)
            used_lines.add(k)
            tip_use[key] += 1
        for k, ol in enumerate(out_lines):
            if k in chosen:
                ol['tip'] = chosen[k]
            del ol['_syl'], ol['_spans']
        talks.append({'id': sid, 'lv': lv, 'gram': c['gram'], 'title': dict(zip(L, c['title'])),
                      'who': {'a': {'g': c['a'][0], 'role': dict(zip(L, c['a'][1]))},
                              'b': {'g': c['b'][0], 'role': dict(zip(L, c['b'][1]))}},
                      'lines': out_lines})
    for zh, where in long_lines.items():
        if len(where) > 1:
            errors.append('line said twice: %s (%s)' % (zh, ', '.join(where)))

    talks.sort(key=lambda t: t['id'])
    out = {'v': 1, 'tips': {k: dict(zip(L, v)) for k, v in TIPS.items()}, 'talks': talks}
    with open(os.path.join(HERE, 'shadow.json'), 'w', encoding='utf8') as fh:
        json.dump(out, fh, ensure_ascii=False, indent=1)
        fh.write('\n')

    # native check: every line, every tip template
    with open(os.path.join(HERE, 'native-check.tsv') if args.native else os.devnull, 'w', encoding='utf8') as fh:
        fh.write('kind\tid\tline\tspeaker\tzh\tpinyin\tid_text\ten\tth\tvi\tth_ok\tvi_ok\tid_ok\tnote\n')
        for k, v in TIPS.items():
            fh.write('tip\t%s\t\t\t\t\t%s\t%s\t%s\t%s\t\t\t\t\n' % (k, *v))
        for t in talks:
            fh.write('title\t%s\t\t\t\t\t%s\t%s\t%s\t%s\t\t\t\t\n' % (t['id'], *(t['title'][x] for x in L)))
            for w in 'ab':
                fh.write('role\t%s\t\t%s(%s)\t\t\t%s\t%s\t%s\t%s\t\t\t\t\n'
                         % (t['id'], w, t['who'][w]['g'], *(t['who'][w]['role'][x] for x in L)))
            for k, ol in enumerate(t['lines']):
                fh.write('line\t%s\t%d\t%s(%s)\t%s\t%s\t%s\t%s\t%s\t%s\t\t\t\t\n'
                         % (t['id'], k, ol['by'], t['who'][ol['by']]['g'], ol['zh'], ol['py'],
                            *(ol['tr'][x] for x in L)))

    # clips: one per line, both speakers
    tot = collections.Counter()
    with open(os.path.join(HERE, 'clips.tsv'), 'w', encoding='utf8') as fh:
        fh.write('clip\tfile\ttalk\tline\tspeaker\tgender\trole\tvoice\tspeed\tzh\thanzi\test_bytes\n')
        for t in talks:
            vo = voices_of(t['id'], t['who']['a']['g'], t['who']['b']['g'])
            for k, ol in enumerate(t['lines']):
                nh = len(HAN.findall(ol['zh']))
                b = CLIP_A + CLIP_B * nh
                tot[t['lv']] += b
                tot['n%d' % t['lv']] += 1
                v, spd = vo[ol['by']]
                fh.write('%s\t%s.webm\t%s\t%d\t%s\t%s\t%s\t%d\t%s\t%s\t%d\t%d\n'
                         % (ol['clip'], ol['clip'], t['id'], k, ol['by'], t['who'][ol['by']]['g'],
                            t['who'][ol['by']]['role']['en'], v, spd, ol['zh'], nh, b))

    # stats: spiral and coverage
    st = []
    for lv in (1, 2, 3):
        lvw = {w for w, l in lex.items() if l == lv}
        used = words_by_lv[lv]
        toks = sum(used.values())
        lower = sum(n for w, n in used.items() if lex[w] < lv)
        same = {w for w in used if lex[w] == lv}
        n_t = sum(1 for t in talks if t['lv'] == lv)
        st.append('HSK %d: %d conversations, %d lines, clips %d (%.1f MB est.)' % (
            lv, n_t, tot['n%d' % lv], tot['n%d' % lv], tot[lv] / 1e6))
        if toks:
            st.append('  word tokens %d, from lower levels %.0f %%; level words used %d of %d (%.0f %%)' % (
                toks, 100 * lower / toks, len(same), len(lvw), 100 * len(same) / max(1, len(lvw))))
            again = sum(1 for w in same if used[w] >= 2)
            st.append('  level words said 2+ times: %d of %d used' % (again, len(same)))
    allb = sum(tot[lv] for lv in (1, 2, 3))
    st.append('All: %d clips, %.1f MB est. (Opus 24 kbps, %d + %d bytes per hanzi)' % (
        sum(tot['n%d' % lv] for lv in (1, 2, 3)), allb / 1e6, CLIP_A, CLIP_B))
    st.append('Glossed phrases: %s' % (', '.join('%s %d' % kv for kv in gloss_use.most_common()) or 'none'))
    st.append('Tips: %d; by sound: %s' % (sum(tip_use.values()), ', '.join('%s %d' % kv for kv in tip_use.most_common())))
    with open(os.path.join(HERE, 'stats.txt'), 'w', encoding='utf8') as fh:
        fh.write('\n'.join(st) + '\n')

    with open(os.path.join(HERE, 'check.txt'), 'w', encoding='utf8') as fh:
        fh.write('make_shadow.py check: %d conversations, %d errors, %d notes\n' % (len(talks), len(errors), len(notes)))
        for e in errors:
            fh.write('ERROR ' + e + '\n')
        for n in notes:
            fh.write('NOTE  ' + n + '\n')
        fh.write('\n'.join(st) + '\n')
    print('\n'.join(['ERROR ' + e for e in errors] + ['NOTE  ' + n for n in notes] + st))
    print('%d conversations, %d errors, %d notes' % (len(talks), len(errors), len(notes)))
    sys.exit(1 if errors else 0)


if __name__ == '__main__':
    main()
