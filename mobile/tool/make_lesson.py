"""The guided lesson's content (Pelajaran Berpandu, 2.1 "Bab Hidup"): content/lesson/<level>.txt → assets/data/lesson.json.

    python3 mobile/tool/make_lesson.py [--src DIR] [--out FILE] [--check]

One block per chapter (format in docs/bab-hidup.md): "## h3-05", then "key: value" lines. The tool checks every block
and stops on a problem: the hanzi are in the font subset, no secret word, no word above the chapter's level (names of
the cast and `allow:` words aside), the pattern id exists in content/grammar and one of the chapter's two dialogues
shows it, the cast ids exist (content/story/cast.txt, else the six of the contract), the counts are in range. A level
with no file is fine: the app builds those lessons from the dialogues, words and grammar it has (neutral defaults).
With no content at all it writes an empty lesson.json. make_assets.py runs it.
"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SRC = os.path.join(ROOT, 'content', 'lesson')
OUT = os.path.join(ROOT, 'mobile', 'assets', 'data', 'lesson.json')
VOCAB = os.path.join(ROOT, 'content', 'vocab.json')
GRAMMAR = os.path.join(ROOT, 'content', 'grammar')
DAILY = os.path.join(ROOT, 'content', 'speak', 'daily_talk.json')
CHARSET = os.path.join(ROOT, 'mobile', 'assets', 'fonts', 'charset.txt')
CAST = os.path.join(ROOT, 'content', 'story', 'cast.txt')
VOICES = os.path.join(ROOT, 'content', 'story', 'voices.tsv')
SYLLABUS = os.path.join(ROOT, 'mobile', 'lib', 'app', 'syllabus.dart')
TALK2 = os.path.join(ROOT, 'mobile', 'lib', 'app', 'syllabus_talk2.g.dart')

LANGS = ['id', 'en', 'th', 'vi']
# the fixed cast of the contract, used while content/story/cast.txt does not exist (id -> hanzi)
CONTRACT_CAST = {'huhu': '虎虎', 'wangdan': '王丹', 'liuxiaolu': '刘晓露', 'suhaimi': '苏海蜜', 'zhengximo': '郑西莫',
                 'aina': '艾娜'}
TRAP_KINDS = {'avoid', 'order', 'overgen', 'omit', 'choice'}
HAN = re.compile(r'[㐀-鿿]+')
HAN1 = re.compile(r'[㐀-鿿]')
SINGLE = {'scene', 'cast', 'narr', 'task', 'try', 'kw', 'pat', 'msg', 'reply', 'rkw', 'new', 'nkw', 'nreply', 'story',
          'allow', 'place', 'notice', 'nbody', 'picbuild'}
MULTI = {'spot', 'make', 'trap', 'pair', 'pickpic', 'nq', 'see', 'patpic', 'mark'}
# the story pictures every chapter of a level has before the level shows any (Josh, 23 Dec 2026; artlib/story/)
STORY_PICS, PAT_PICS, SEE_MIN = 4, 3, 2
NOTICE_KINDS = {'email', 'notice'}
# picture items (content v2, plan v8): length of a notice body in hanzi per level
NOTICE_LEN = {4: (40, 100), 5: (60, 120), 6: (70, 130)}


def secret_words():
    sys.path.insert(0, HERE)
    import make_assets
    return make_assets.SECRET


def tr4(parts, where, problems):
    """id | en | th | vi → {lang: text}"""
    if len(parts) != 4 or not all(parts):
        problems.append('%s: needs id | en | th | vi' % where)
        return {}
    return dict(zip(LANGS, parts))


def line6(parts, where, problems):
    """汉字 | pinyin | id | en | th | vi → {zh, py, tr}"""
    if len(parts) != 6 or not parts[0]:
        problems.append('%s: needs 汉字 | pinyin | id | en | th | vi' % where)
        return {'zh': parts[0] if parts else '', 'py': '', 'tr': {}}
    return {'zh': parts[0], 'py': parts[1], 'tr': dict(zip(LANGS, parts[2:]))}


def abc(parts, where, problems):
    """A=… | B=… | C=… | ans → (options, index)"""
    opts = []
    for k, p in zip('ABC', parts[:3]):
        if not p.startswith(k + '='):
            problems.append('%s: option %s must start with %s=' % (where, k, k))
        opts.append(p[2:].strip())
    if parts[3] not in ('A', 'B', 'C'):
        problems.append('%s: ans must be A, B or C' % where)
        return opts, 0
    return opts, 'ABC'.index(parts[3])


def words(val):
    return [w for w in val.split() if w]


def parse_block(cid, lines, problems):
    """the lines of one "## <chapter>" block → the block's data (format: docs/bab-hidup.md)"""
    b = {}
    seen = set()
    for n, key, val in lines:
        where = '%s line %d (%s)' % (cid, n, key)
        if key in SINGLE and key in seen:
            problems.append('%s: given twice' % where)
        seen.add(key)
        parts = [p.strip() for p in val.split('|')]
        if key == 'scene':
            b['scene'] = val
        elif key == 'cast':
            b['cast'] = words(val)
        elif key in ('narr', 'task'):
            b[key] = tr4(parts, where, problems)
        elif key == 'place':
            # the place's name as the 景 step shows it on the picture: id | en | th | vi | 汉字 (round 2, Dec 2026);
            # without it the name comes from the scene's art template (mobile/tool/artlib/scenes.py)
            if len(parts) != 5 or not all(parts) or not HAN.fullmatch(parts[4]):
                problems.append('%s: needs id | en | th | vi | hanzi' % where)
                continue
            b['place'] = dict(zip(LANGS + ['zh'], parts))
        elif key == 'try':
            b['try'] = line6(parts, where, problems)
        elif key in ('kw', 'rkw', 'nkw', 'allow'):
            b[key] = words(val)
        elif key == 'spot':
            if len(parts) != 2:
                problems.append('%s: needs word | x y' % where)
                continue
            xy = parts[1].split()
            try:
                x, y = float(xy[0]), float(xy[1])
            except (ValueError, IndexError):
                problems.append('%s: x y must be two numbers' % where)
                continue
            if not (0 <= x <= 1 and 0 <= y <= 1):
                problems.append('%s: x y must be between 0 and 1' % where)
            b.setdefault('spot', []).append([parts[0], round(x, 3), round(y, 3)])
        elif key == 'pat':
            b['pat'] = val
        elif key == 'make':
            if len(parts) != 5:
                problems.append('%s: needs id | en | th | vi | answer ; answer' % where)
                continue
            ok = [a.strip() for a in parts[4].split(';') if a.strip()]
            if not ok:
                problems.append('%s: no accepted answer' % where)
            b.setdefault('make', []).append({'tr': dict(zip(LANGS, parts[:4])), 'ok': ok})
        elif key == 'trap':
            # the last four = the situation asked, for a trap whose other sentence is good Chinese somewhere else
            if len(parts) not in (7, 11) or parts[0] not in TRAP_KINDS or not all(parts):
                problems.append('%s: needs kind | wrong | right | id | en | th | vi, then maybe the situation '
                                'id | en | th | vi (kind: %s)' % (
                    where, ' '.join(sorted(TRAP_KINDS))))
                continue
            b.setdefault('trap', []).append({'k': parts[0], 'wrong': parts[1], 'right': parts[2],
                                             'why': dict(zip(LANGS, parts[3:7])),
                                             **({'when': dict(zip(LANGS, parts[7:]))} if len(parts) == 11 else {})})
        elif key == 'msg':
            if len(parts) != 7:
                problems.append('%s: needs cast | 汉字 | pinyin | id | en | th | vi' % where)
                continue
            m = line6(parts[1:], where, problems)
            m['who'] = parts[0]
            b['msg'] = m
        elif key in ('reply', 'new', 'nreply'):
            # nreply: an example answer to the new: line (the surprise task), said in the feedback as a model
            b[key] = line6(parts, where, problems)
        elif key == 'pick':
            # another right answer for the learner's turn of the first dialogue, and how the other person answers it
            if len(parts) != 13 or not parts[0].isdigit():
                problems.append('%s: needs turn | 汉字 | pinyin | id | en | th | vi | 汉字 | pinyin | id | en | th | vi'
                                % where)
                continue
            b.setdefault('pick', []).append({'t': int(parts[0]), 'say': line6(parts[1:7], where, problems),
                                             'back': line6(parts[7:13], where, problems)})
        elif key == 'pair':
            ws = words(val)
            if not 2 <= len(ws) <= 3:
                problems.append('%s: a pair line holds 2–3 words' % where)
            b.setdefault('pair', []).append(ws)
        elif key == 'story':
            if len(parts) != 10:
                problems.append('%s: needs 汉字 | pinyin | id | en | th | vi | A=… | B=… | C=… | ans' % where)
                continue
            q = line6(parts[:6], where, problems)
            opts = []
            for k, p in zip('ABC', parts[6:9]):
                if not p.startswith(k + '='):
                    problems.append('%s: option %s must start with %s=' % (where, k, k))
                opts.append(p[2:].strip())
            if parts[9] not in ('A', 'B', 'C'):
                problems.append('%s: ans must be A, B or C' % where)
            q['opts'] = opts
            q['ans'] = 'ABC'.index(parts[9]) if parts[9] in ('A', 'B', 'C') else 0
            b['story'] = q
        elif key == 'pickpic':
            # listen, then pick the picture: a line of the chapter's dialogue (talk:turn:part) and three word pictures
            if len(parts) != 11:
                problems.append('%s: needs talk:turn:part | 汉字 | pinyin | A=… | B=… | C=… | ans | id | en | th | vi'
                                % where)
                continue
            opts, ans = abc(parts[3:7], where, problems)
            b.setdefault('pickpic', []).append({'ref': parts[0], 'zh': parts[1], 'py': parts[2], 'opts': opts,
                                                'ans': ans, 'why': dict(zip(LANGS, parts[7:]))})
        elif key == 'see':
            # a question on a story picture: which sentence says what the picture shows (the first one does)
            if len(parts) != 8 or parts[0] not in '12345678':
                problems.append('%s: needs picture | right 汉字 | wrong | wrong | why id | en | th | vi' % where)
                continue
            b.setdefault('see', []).append({'pic': parts[0], 'opts': parts[1:4], 'why': dict(zip(LANGS, parts[4:]))})
        elif key == 'patpic':
            # what the pattern means, seen: one line per picture p1, p2, p3
            b.setdefault('patpic', []).append(line6(parts, where, problems))
        elif key == 'mark':
            # where a word is in the story pictures: word | picture [x y rx ry] (rx, ry = parts of the width;
            # one of them = a circle; none = the whole picture)
            # `| own`: the line that holds its hanzi uses it in another sense, so its own example is read with it
            own = len(parts) == 3 and parts[2] == 'own'
            at = parts[1].split() if len(parts) == 2 or own else []
            if not at or len(at) not in (1, 4, 5) or not re.fullmatch(r'[1-8]|p[1-3]', at[0]):
                problems.append('%s: needs word | picture [x y rx ry] [| own]' % where)
                continue
            b.setdefault('mark', {})[parts[0]] = [at[0]] + [float(v) for v in at[1:]] + (['own'] if own else [])
        elif key == 'notice':
            # an email or a notice to read (HSK 4–6): kind | from (cast id or a role's hanzi) | title | id | en | th | vi
            if len(parts) != 7 or parts[0] not in NOTICE_KINDS:
                problems.append('%s: needs email|notice | from | 汉字 title | id | en | th | vi' % where)
                continue
            b['notice'] = {'kind': parts[0], 'who': parts[1], 'title': {'zh': parts[2], 'tr': dict(zip(LANGS, parts[3:]))}}
        elif key == 'nbody':
            b['nbody'] = line6(parts, where, problems)
        elif key == 'nq':
            if len(parts) != 14:
                problems.append('%s: needs 汉字 | pinyin | id | en | th | vi | A=… | B=… | C=… | ans | id | en | th | vi'
                                % where)
                continue
            q = line6(parts[:6], where, problems)
            q['opts'], q['ans'] = abc(parts[6:10], where, problems)
            q['why'] = dict(zip(LANGS, parts[10:]))
            b.setdefault('nq', []).append(q)
        elif key == 'picbuild':
            # a word picture + a given word → one sentence (HSK 4–6, step 写)
            if len(parts) != 13:
                problems.append('%s: needs picture | word | 汉字 | pinyin | id | en | th | vi | ok ; ok | id | en | th | vi'
                                % where)
                continue
            ok = [parts[2]] + [a.strip() for a in parts[8].split(';') if a.strip()]
            b['picbuild'] = {'pic': parts[0], 'word': parts[1], 'zh': parts[2], 'py': parts[3],
                             'tr': dict(zip(LANGS, parts[4:8])), 'ok': ok, 'why': dict(zip(LANGS, parts[9:]))}
        else:
            problems.append('%s: unknown key' % where)
    return b


def parse_file(path, problems):
    blocks = {}
    cid, lines = None, []
    with open(path, encoding='utf8') as fh:
        for n, raw in enumerate(fh, 1):
            line = raw.rstrip('\n')
            s = line.strip()
            if not s or s.startswith('#') and not s.startswith('## '):
                continue
            if s.startswith('## '):
                if cid:
                    blocks[cid] = parse_block(cid, lines, problems)
                cid, lines = s[3:].split()[0], []
                if cid in blocks:
                    problems.append('%s: chapter %s given twice' % (os.path.basename(path), cid))
                continue
            # a comment after the value ("kw: 麻烦 帮  # words of the try")
            body = re.sub(r'\s+#.*$', '', line)
            key, sep, val = body.partition(':')
            if not sep or cid is None:
                problems.append('%s:%d: not a "key: value" line inside a chapter block' % (os.path.basename(path), n))
                continue
            lines.append((n, key.strip(), val.strip()))
    if cid:
        blocks[cid] = parse_block(cid, lines, problems)
    return blocks


# ---------------------------------------------------------------- what the app already has

def art_places():
    """{chapter: art place template} from mobile/tool/artlib/scenes.py (empty when the art tool is missing)"""
    try:
        sys.path.insert(0, HERE)
        from artlib.scenes import CHAPTERS
    except ImportError:
        return {}
    finally:
        sys.path.remove(HERE)
    return {cid: v[0] for cid, v in CHAPTERS.items()}


DRAWN = None


def drawn_spots():
    """{chapter: {word}} the scene pictures draw (content/art/scene_spots.tsv, by make_art.py); None when it is missing.
    A lesson `spot:` word with no picture yet gets no dot on the picture (UI audit round 2, batch I, QA UR2-3: a dot over
    nothing); content/art/spots_no_art.tsv lists them for the drawings to come."""
    path = os.path.join(ROOT, 'content', 'art', 'scene_spots.tsv')
    if not os.path.isfile(path):
        return None
    out = {}
    with open(path, encoding='utf8') as fh:
        for raw in fh:
            c = raw.rstrip('\n').split('\t')
            if raw.startswith('#') or len(c) < 5 or c[4] != 'thing':
                continue
            out.setdefault(c[0], set()).add(c[1])
    return out


def lexicon():
    """hanzi → the lowest HSK level of a word written so (7 for the advanced band)"""
    lv = {}
    with open(VOCAB, encoding='utf8') as fh:
        for d in json.load(fh):
            h, l = d['h'], int(d['l'])
            lv[h] = min(l, lv.get(h, 99))
    return lv


def chapters():
    """chapter id → its dialogue ids (first dialogue from the specs in syllabus.dart, the second from
    syllabus_talk2.g.dart), in the order the app numbers them"""
    src = open(SYLLABUS, encoding='utf8').read()
    talk2 = dict(re.findall(r"'(h\d-\d\d)': '(h\d-\d\d)'", open(TALK2, encoding='utf8').read()))
    out = {}
    for lv in range(1, 7):
        i = src.index('_hsk%dSpecs = ' % lv)
        j = src.index('\n]', i)
        ids = re.findall(r"\(\s*'[^']*',\s*'(h%d-\d\d)'" % lv, src[i:j])
        for k, d in enumerate(ids):
            out['h%d-%02d' % (lv, k + 1)] = [d] + ([talk2[d]] if d in talk2 else [])
    return out


def dialogue_lines():
    """dialogue id → its Chinese lines (what the other person says, the model answers, the close), slots filled"""
    out = {}
    for sc in json.load(open(DAILY, encoding='utf8')):
        var = sc['vars'][0] if sc.get('vars') else {}
        lines = []
        for t in sc['turns']:
            lines += [t['zh'], t['ex']]
        lines.append(sc['close']['zh'])
        out[sc['id']] = [re.sub(r'\{(\w+)\}', lambda m: var.get(m.group(1), {}).get('zh', ''), x) for x in lines]
    return out


def grammar_points():
    """frozen grammar id (`i:`) → (keys, regex) from content/grammar/1.txt … 6.txt"""
    pts = {}
    for lv in range(1, 7):
        cur = None
        for line in open(os.path.join(GRAMMAR, '%d.txt' % lv), encoding='utf8'):
            if line.startswith('= '):
                cur = {'k': [], 'm': None, 'i': None}
            elif cur is not None and line.startswith('k:'):
                cur['k'] = [w for w in line[2:].strip().split('|') if w]
            elif cur is not None and line.startswith('m:'):
                cur['m'] = re.compile(line[2:].strip())
            elif cur is not None and line.startswith('i:'):
                cur['i'] = line[2:].strip()
                pts[cur['i']] = cur
    return pts


def fits(pt, s):
    """the point shows in sentence [s] (as GPoint.fits, without the compound-word mask)"""
    if not pt['k'] and pt['m'] is None:
        return False
    if pt['k'] and not any(k in s for k in pt['k']):
        return False
    return pt['m'] is None or bool(pt['m'].search(s))


def dialogue_voices():
    """dialogue id → the cast id who speaks the other part (content/story/voices.tsv)"""
    out = {}
    if os.path.exists(VOICES):
        for line in open(VOICES, encoding='utf8'):
            if line.strip() and not line.startswith('#'):
                p = [x.strip() for x in line.split('|')]
                out[p[0]] = p[1]
    return out


def block_speaker(b):
    """who speaks a chapter dialogue's other part: the block's first cast member after 你 (the narrator aside), as
    Lesson.other in the app"""
    return next((c for c in b.get('cast') or [] if c not in ('ni', 'huhu')), None)


def cast_ids():
    if not os.path.exists(CAST):
        return dict(CONTRACT_CAST)
    out = {}
    for line in open(CAST, encoding='utf8'):
        if not line.strip() or line.startswith('#'):
            continue
        p = [x.strip() for x in line.split('|')]
        if len(p) >= 2:
            out[p[0]] = p[1]
    return out


def above(s, lex, maxlen, lv):
    """the words of [s] above HSK [lv]: [s] is cut so that as few pieces as possible are above the level (四个人 is
    四|个|人, not 四|个人), ties to the fewer pieces (遇到 stays one word). A single character outside the word list
    takes the lowest level of the words written with it (it is most likely a piece of one of them)"""
    def level(t):
        if t in lex:
            return lex[t]
        if len(t) == 1:
            return CHAR_LEVEL.get(t, 0)
        return None
    n = len(s)
    best = [None] * (n + 1)
    best[0] = (0, 0, None)
    for i in range(n):
        if best[i] is None:
            continue
        for k in range(1, min(maxlen, n - i) + 1):
            t = s[i:i + k]
            lvl = level(t)
            if lvl is None:
                continue
            key = (best[i][0] + (1 if lvl > lv else 0), best[i][1] + 1)
            if best[i + k] is None or key < best[i + k][:2]:
                best[i + k] = key + (i,)
    out, j = [], n
    while j > 0:
        i = best[j][2]
        t = s[i:j]
        if level(t) > lv:
            out.append('%s(%d)' % (t, level(t)))
        j = i
    return out[::-1]


CHAR_LEVEL = {}


def char_levels(lex):
    """a character → the lowest level of a word written with it"""
    out = {}
    for h, l in lex.items():
        for c in h:
            out[c] = min(l, out.get(c, 99))
    return out


def chinese_of(b):
    """every Chinese text of a block (the level check reads these)"""
    out = []
    for k in ('try', 'msg', 'reply', 'new', 'nreply'):
        if k in b:
            out.append(b[k]['zh'])
    out += b.get('kw', []) + b.get('rkw', []) + b.get('nkw', [])
    out += [s[0] for s in b.get('spot', [])]
    if 'place' in b:
        out.append(b['place']['zh'])
    for m in b.get('make', []):
        out += m['ok']
    for t in b.get('trap', []):
        out += [t['wrong'], t['right']]
    for p in b.get('pair', []):
        out += p
    if 'story' in b:
        out += [b['story']['zh']] + b['story']['opts']
    for p in b.get('pick', []):
        out += [p['say']['zh'], p['back']['zh']]
    for p in b.get('pickpic', []):
        out += [p['zh']] + p['opts']
    for q in b.get('see', []):
        out += q['opts']
    out += [q['zh'] for q in b.get('patpic', [])] + list(b.get('mark', {}))
    if 'notice' in b:
        out.append(b['notice']['title']['zh'])
        if ROLE_HAN.fullmatch(b['notice']['who']):
            out.append(b['notice']['who'])  # a role's name, shown as the sender
    if 'nbody' in b:
        out.append(b['nbody']['zh'])
    for q in b.get('nq', []):
        out += [q['zh']] + q['opts']
    if 'picbuild' in b:
        out += b['picbuild']['ok'] + [b['picbuild']['word'], b['picbuild']['pic']]
    return out


ROLE_HAN = re.compile(r'[㐀-鿿]+')
WORD_PICS = None


def word_pics():
    """hanzi of the word pictures (content/art/manifest.tsv rows L1…L4)"""
    global WORD_PICS
    if WORD_PICS is None:
        WORD_PICS = set()
        path = os.path.join(ROOT, 'content', 'art', 'manifest.tsv')
        if os.path.isfile(path):
            for raw in open(path, encoding='utf8'):
                c = raw.split('\t')
                if len(c) > 1 and re.fullmatch(r'L\d', c[0]):
                    WORD_PICS.add(c[1])
    return WORD_PICS


def pic_drawing(han):
    """the svg of a word's picture: some words share one (邮件 / 邮箱, 箱子 / 行李)"""
    p = os.path.join(ROOT, 'content', 'art', 'words', '_'.join('%04x' % ord(c) for c in han) + '.svg')
    return open(p, encoding='utf8').read() if os.path.isfile(p) else None


def talk_line(ref):
    """talk:turn:part → (text, translations, clip name or None) from content/speak/daily_talk.json"""
    global TALKS
    if TALKS is None:
        TALKS = {t['id']: t for t in json.load(open(DAILY, encoding='utf8'))}
    m = re.fullmatch(r'(h\d-\d\d):([0-4]):(zh|ex)', ref)
    if not m or m.group(1) not in TALKS:
        return None
    t, turn, part = TALKS[m.group(1)], int(m.group(2)), m.group(3)
    if turn == 4:
        if part != 'zh':
            return None
        return t['close']['zh'], t['close'].get('tr', {}), '%s-4-zh' % t['id']
    u = t['turns'][turn]
    if part == 'zh':
        return u['zh'], u.get('tr', {}), '%s-%d-zh' % (t['id'], turn)
    return u['ex'], u.get('exTr', {}), None


TALKS = None


def check(cid, b, ctx, problems):
    lex, maxlen, chs, dlg, gram, cast, charset, secret = ctx
    if cid not in chs:
        problems.append('%s: no such chapter' % cid)
        return
    lv = int(cid[1])
    txt = json.dumps(b, ensure_ascii=False)
    miss = sorted({c for c in txt if HAN1.match(c) and c not in charset})
    if miss:
        problems.append('%s: not in the fonts: %s' % (cid, ''.join(miss)))
    for w in secret:
        if w in txt:
            problems.append('%s: secret word %s' % (cid, w))
    # the cast's names (and their given names: 晓露, 海蜜) and the block's `allow:` words are not checked
    names = set(cast.values()) | {n[1:] for n in cast.values() if len(n) == 3}
    # a surname with a title (郑经理, 王老师) is the cast member too
    names |= {n[0] + t for n in cast.values() if len(n) >= 2 for t in ('经理', '老师', '总', '先生', '小姐', '女士')}
    skip = sorted(names | set(b.get('allow', [])), key=len, reverse=True)
    hi = []
    for s in chinese_of(b):
        for w in skip:
            s = s.replace(w, ' ')
        for part in HAN.findall(s):
            hi += above(part, lex, maxlen, lv)
    if hi:
        problems.append('%s: above HSK %d: %s' % (cid, lv, ' '.join(sorted(set(hi)))))
    for c in b.get('cast', []):
        if c not in cast:
            problems.append('%s: unknown cast id %s' % (cid, c))
    if 'msg' in b and b['msg'].get('who') not in cast:
        problems.append('%s: msg from unknown cast id %s' % (cid, b['msg'].get('who')))
    pat = b.get('pat')
    if pat:
        pt = gram.get(pat)
        if pt is None:
            problems.append('%s: no grammar point %s' % (cid, pat))
        else:
            lines = [x for d in chs[cid] for x in dlg.get(d, [])]
            if not any(fits(pt, x) for x in lines):
                problems.append('%s: pattern %s is in none of its dialogues (%s)' % (cid, pat, ' '.join(chs[cid])))
    if 'new' in b and 'nreply' not in b:
        problems.append('%s: new: has no example answer (nreply:)' % cid)
    if 'nreply' in b:
        if 'new' not in b:
            problems.append('%s: nreply: without a new: line' % cid)
        miss = [w for w in b.get('nkw', []) if w not in b['nreply']['zh']]
        if miss:
            problems.append('%s: nreply does not say %s' % (cid, ' '.join(miss)))
    ranges = (('kw', 2, 5), ('spot', 4, 8), ('rkw', 2, 4), ('pair', 0, 3), ('make', 0, 2))
    for key, lo, top in ranges:
        if key in b and not lo <= len(b[key]) <= top:
            problems.append('%s: %s has %d, wants %d–%d' % (cid, key, len(b[key]), lo, top))
    turns = {}
    for p in b.get('pick', []):
        turns[p['t']] = turns.get(p['t'], 0) + 1
        if not 0 <= p['t'] <= 3:
            problems.append("%s: pick turn %d (the learner's turns are 0–3)" % (cid, p['t']))
        if '{' in p['back']['zh']:
            problems.append("%s: a pick's answer is voiced, it cannot hold {ME} {TA} {GUO}" % cid)
    if any(n > 2 for n in turns.values()):
        problems.append("%s: at most 2 picks per turn (3 choices with the dialogue's own)" % cid)
    if 'make' in b and len(b['make']) != 2:
        problems.append('%s: make wants 2 lines' % cid)
    check_pictures(cid, lv, b, chs, problems)


def check_pictures(cid, lv, b, chs, problems):
    """the picture items: a pickpic line is the chapter's own dialogue line (its text, translation and clip come from
    daily_talk.json), every option has a word picture and only the answer is said in the line; a notice comes with
    its body and 1–2 questions from HSK 4; a picbuild sentence says the given word and the picture's thing"""
    if any(k in b for k in ('see', 'patpic', 'mark')):
        check_story_pics(cid, b, chs, problems)
    pics = word_pics()
    for i, p in enumerate(b.get('pickpic', [])):
        got = talk_line(p['ref'])
        if got is None or p['ref'].split(':')[0] not in chs.get(cid, []):
            problems.append('%s: pickpic %s is no line of the chapter\'s dialogues' % (cid, p['ref']))
            continue
        if got[0] != p['zh']:
            problems.append('%s: pickpic %s says %s, the dialogue %s' % (cid, p['ref'], p['zh'], got[0]))
        p['tr'] = got[1]
        if got[2]:
            p['clip'] = got[2]
        for o in p['opts']:
            if pics and o not in pics:
                problems.append('%s: pickpic option %s has no word picture' % (cid, o))
        drawn = [pic_drawing(o) for o in p['opts']]
        if len({d for d in drawn if d}) < len([d for d in drawn if d]):
            problems.append('%s: pickpic %s shows the same drawing twice (%s)' % (cid, p['ref'], ' '.join(p['opts'])))
        said = [o for o in p['opts'] if o in p['zh']]
        if said != [p['opts'][p['ans']]]:
            problems.append('%s: pickpic %s: the line must say the answer and no other option (%s)'
                            % (cid, p['ref'], ' '.join(said) or '-'))
    has = [k for k in ('notice', 'nbody', 'nq') if k in b]
    if has and lv < 4:
        problems.append('%s: notices start at HSK 4' % cid)
    if has and len(has) != 3:
        problems.append('%s: a notice needs notice:, nbody: and nq: (has %s)' % (cid, ' '.join(has)))
    if 'nbody' in b:
        n = len(HAN1.findall(b['nbody']['zh']))
        lo, hi = NOTICE_LEN.get(lv, (0, 999))
        if not lo <= n <= hi:
            problems.append('%s: notice body has %d hanzi, wants %d–%d' % (cid, n, lo, hi))
    if 'nq' in b and not 1 <= len(b['nq']) <= 2:
        problems.append('%s: nq wants 1–2 questions' % cid)
    if 'notice' in b:
        who = b['notice']['who']
        if not ROLE_HAN.fullmatch(who) and who not in cast_ids():
            problems.append('%s: notice from unknown cast id %s' % (cid, who))
    if 'picbuild' in b:
        pb = b['picbuild']
        if lv < 4:
            problems.append('%s: picbuild starts at HSK 4' % cid)
        if pics and pb['pic'] not in pics:
            problems.append('%s: picbuild picture %s has no word picture' % (cid, pb['pic']))
        for s in pb['ok']:
            if pb['word'] not in s or pb['pic'] not in s:
                problems.append('%s: picbuild sentence %s must say %s and %s' % (cid, s, pb['word'], pb['pic']))


def core_words():
    """{first dialogue id: its chapter's words} (syllabus_core.g.dart)"""
    src = open(os.path.join(ROOT, 'mobile', 'lib', 'app', 'syllabus_core.g.dart'), encoding='utf8').read()
    i = src.index('syllabusDialogCore')
    return {m[0]: re.findall(r"'([^']+)'", m[1])
            for m in re.findall(r"'(h\d-\d\d)': \[([^\]]*)\]", src[i:src.index('};', i)])}


def check_story_pics(cid, b, chs, problems):
    """a chapter with story pictures has the whole set, and every word of it can be seen: marked, or said in a line of
    its dialogues (that exchange's picture: 1-4 the first dialogue, 5-8 the second)"""
    have = {f[:-4] for f in os.listdir(os.path.join(ROOT, 'content', 'art', 'panels'))}
    want = [str(k + 1) for k in range(STORY_PICS * len(chs[cid]))] + ['p%d' % (k + 1) for k in range(PAT_PICS)]
    miss = [k for k in want if '%s-%s' % (cid, k) not in have]
    if miss:
        problems.append('%s: no story picture %s (artlib/story/, then make_art.py)' % (cid, ' '.join(miss)))
    if len(b.get('patpic', [])) != PAT_PICS or len(b.get('see', [])) < SEE_MIN:
        problems.append('%s: story pictures need %d patpic: and at least %d see: lines' % (cid, PAT_PICS, SEE_MIN))
    for q in b.get('see', []):
        if len(set(q['opts'])) != 3:
            problems.append('%s: a see: question has the same sentence twice' % cid)
    d = chs[cid][0]
    said = ''.join((talk_line('%s:%d:%s' % (x, t, part)) or ('',))[0] for x in chs[cid] for t in range(STORY_PICS + 1) for part in ('zh', 'ex'))
    for w in core_words().get(d, []):
        if w not in b.get('mark', {}) and w not in said:
            problems.append('%s: %s is in no story picture (mark:)' % (cid, w))


def build(src=SRC):
    """→ ({'v': 1, 'ch': {chapter: block}}, problems)"""
    problems = []
    blocks = {}
    if os.path.isdir(src):
        for f in sorted(os.listdir(src)):
            if re.fullmatch(r'[1-6]\.txt', f):
                got = parse_file(os.path.join(src, f), problems)
                for cid in got:
                    if not cid.startswith('h%s-' % f[0]):
                        problems.append('%s: chapter %s is not of this level' % (f, cid))
                    if cid in blocks:
                        problems.append('%s: chapter %s is in two files' % (f, cid))
                blocks.update(got)
    if blocks:
        lex = lexicon()
        CHAR_LEVEL.update(char_levels(lex))
        ctx = (lex, max(len(h) for h in lex), chapters(), dialogue_lines(), grammar_points(), cast_ids(),
               set(open(CHARSET, encoding='utf8').read()), secret_words())
        voices, chs = dialogue_voices(), ctx[2]
        global DRAWN
        DRAWN = drawn_spots() if src == SRC else None
        for cid in sorted(blocks):
            check(cid, blocks[cid], ctx, problems)
            # who speaks the chapter dialogue's other part (role-play and shadowing show them)
            # (voices.tsv: the block's speaker for both dialogues, else the shown name is not the voice heard)
            # (voices.tsv: a cast member of the block, or an unnamed stranger role:<hanzi>:<m|f> such as a doctor or a
            # clerk, so the name shown is the voice heard and no fixed character plays a stranger)
            ds = chs.get(cid) or []
            talk = voices.get(ds[0]) if ds else None
            if talk:
                blocks[cid]['talk'] = talk
            talks = {d: voices[d] for d in ds if voices.get(d)}
            if talks:
                blocks[cid]['talks'] = talks
            cast = set(blocks[cid].get('cast') or [])
            for d in ds:
                v = voices.get(d)
                if src == SRC and voices and v and not v.startswith('role:') and v not in cast:
                    problems.append('%s: dialogue %s is voiced by %s, who is not in the chapter (content/story/voices.tsv)'
                                    % (cid, d, v))
            # the art template of the chapter's scene picture, so the 景 step names the place the picture shows
            art = art_places().get(blocks[cid].get('scene') or cid)
            if art:
                blocks[cid]['art'] = art
            if DRAWN is not None and 'spot' in blocks[cid]:
                blocks[cid]['spot'] = [x for x in blocks[cid]['spot'] if x[0] in DRAWN.get(blocks[cid].get('scene') or cid, ())]
            c = blocks[cid].get('cast') or []
            if c and c[0] != 'ni':
                problems.append('%s: the cast starts with ni (你, the learner)' % cid)
    # a level shows its story pictures once every one of its chapters has them, so none looks half done
    by = {}
    for cid in blocks:
        by.setdefault(cid[1], []).append('patpic' in blocks[cid])
    pics = [int(lv) for lv in sorted(by) if all(by[lv])]
    return {'v': 1, 'pics': pics, 'ch': {k: blocks[k] for k in sorted(blocks)}}, problems


def main(argv):
    src, out, only_check = SRC, OUT, False
    i = 0
    while i < len(argv):
        a = argv[i]
        if a == '--src':
            src, i = argv[i + 1], i + 1
        elif a == '--out':
            out, i = argv[i + 1], i + 1
        elif a == '--check':
            only_check = True
        else:
            sys.exit('unknown argument %s' % a)
        i += 1
    data, problems = build(src)
    for p in problems:
        print('lesson:', p)
    if problems:
        return 1
    if not only_check:
        os.makedirs(os.path.dirname(out), exist_ok=True)
        with open(out, 'w', encoding='utf8') as fh:
            json.dump(data, fh, ensure_ascii=False, separators=(',', ':'))
    print('lesson: %d chapter block(s)%s' % (len(data['ch']), '' if only_check else ' → ' + os.path.relpath(out, ROOT)))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
