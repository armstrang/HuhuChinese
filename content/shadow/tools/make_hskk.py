#!/usr/bin/env python3
"""HSKK-style speaking items taken out of the guided lessons (draft, content-curriculum, 21 Dec 2026).

Josh (20 Dec): free speaking without context stays in the HSKK section, not in lessons. The lesson steps that asked
for it are the 景 "try first" task (task:/try:/kw:) and the 用 new situation (new:/nkw:). Each becomes one HSKK item:
  HSK 1-3 chapters -> Dasar #A  (听后回答, a short question, 15 s)
  HSK 4 chapters   -> Menengah #Q (回答问题, 2 min)
  HSK 5-6 chapters -> Lanjutan #Q (回答问题, 2.5 min)
Sources: src/hskk_dasar.py, src/hskk_menengah.py, src/hskk_lanjutan.py (H(...) calls).
They are in content/speak (1-dasar.txt #A, 2-menengah.txt #Q, 3-lanjutan.txt #Q, questions.tsv); this tool checks
that each one stands there with its keywords and translation. Checks: every word of the question, keywords and model answer within the chapter's HSK level (2025 word list in the
app's content/vocab.json, fewest above-level pieces); keywords said by the model answer; ends as a question; fonts;
secret words; no question twice. Writes hskk-items.tsv (with model answers and the chapter each came from).

    python3 content/shadow/tools/make_hskk.py
"""
import argparse, collections, os, re, sys
HERE = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
sys.path.insert(0, os.path.join(HERE, 'tools'))
import make_shadow as ms  # noqa: E402

FILES = {'A': None}
BANK = {1: '1-dasar.txt', 2: '2-menengah.txt', 3: '3-lanjutan.txt'}
NAMES = {'王丹', '艾娜', '刘晓露', '苏海蜜', '郑西莫', '小明', '小王', '小李'}
ITEMS = []


def H(ch, frm, sec, q, kw, model, i, en, th, vi, note=''):
    ITEMS.append(dict(ch=ch, frm=frm, sec=sec, q=q, kw=kw.split(), model=model, tr=dict(id=i, en=en, th=th, vi=vi),
                      note=note))


def band(lv):
    return 1 if lv <= 3 else (2 if lv == 4 else 3)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--repo', default=os.path.abspath(os.path.join(HERE, '..', '..')))
    ap.add_argument('--lessons', default='', help='lesson blocks (default: the repo\'s content/lesson)')
    a = ap.parse_args()
    repo = a.repo
    ldir = a.lessons if os.path.isdir(a.lessons) else os.path.join(repo, 'content', 'lesson')
    # a chapter's own lesson words (kw:, nkw:, allow:) may go a little past its level, never past the band's top
    taught, cur = collections.defaultdict(set), None
    for n in range(1, 7):
        for line in open(os.path.join(ldir, '%d.txt' % n), encoding='utf8'):
            if line.startswith('## '):
                cur = line[3:].strip()
            elif cur and re.match(r'(kw|nkw|allow): ', line):
                taught[cur].update(line.split(':', 1)[1].split())
    for f in ('hskk_dasar', 'hskk_menengah', 'hskk_lanjutan'):
        p = os.path.join(HERE, 'src', f + '.py')
        if os.path.exists(p):
            exec(compile(open(p, encoding='utf8').read(), p, 'exec'), {'H': H})
    lex, readings = ms.word_levels(repo)
    for n in NAMES:
        ms.ALLOW.add(n)
    maxlen = max(len(w) for w in lex)
    charset = set(open(os.path.join(repo, 'mobile', 'assets', 'fonts', 'charset.txt'), encoding='utf8').read())
    bank = {}
    for b, name in BANK.items():
        sec = None
        for line in open(os.path.join(repo, 'content', 'speak', name), encoding='utf8'):
            line = line.rstrip('\n')
            if line.startswith('#'):
                sec = line.strip()
            elif '|' in line:
                q, _, kw = line.partition('|')
                bank[q.strip()] = (b, sec, kw.split())
    qtr = {}
    for line in open(os.path.join(repo, 'content', 'speak', 'questions.tsv'), encoding='utf8'):
        p = line.rstrip('\n').split('\t')
        if len(p) == 5:
            qtr[p[0]] = p[1:]
    errors, seen = [], {}
    count = collections.Counter()
    words_used = collections.defaultdict(collections.Counter)

    TOP = {1: 4, 2: 5, 3: 6}

    def above(text, lv, where, ch):
        bad = []
        for mt in re.finditer(r'[\u3400-\u9fff]+', text):
            for w in ms.cut_min(mt.group(0), lex, lv, maxlen):
                if w in ms.ALLOW:
                    continue
                if w in taught[ch] and w in lex and lex[w] <= TOP[band(lv)]:
                    words_used[lv][w] += 1
                    continue
                if w not in lex:
                    bad.append('%s (not in the list)' % w)
                elif lex[w] > lv:
                    bad.append('%s (HSK %d)' % (w, lex[w]))
                else:
                    words_used[lv][w] += 1
        if bad:
            errors.append('%s: above HSK %d in %s: %s' % (where, lv, text, ', '.join(bad)))

    for it in ITEMS:
        lv = int(it['ch'][1])
        where = '%s %s' % (it['ch'], it['frm'])
        want = 'A' if lv <= 3 else 'Q'
        if it['sec'] != want:
            errors.append('%s: section %s, HSK %d wants %s' % (where, it['sec'], lv, want))
        if (it['ch'], it['frm']) in seen:
            errors.append('%s: twice' % where)
        seen[(it['ch'], it['frm'])] = 1
        got = bank.get(it['q'])
        if got != (band(lv), '#' + it['sec'], it['kw']):
            errors.append('%s: not in content/speak as %s #%s | %s (found %s)'
                          % (where, BANK[band(lv)], it['sec'], ' '.join(it['kw']), got))
        if qtr.get(it['q']) != [it['tr'][x] for x in ('id', 'en', 'th', 'vi')]:
            errors.append('%s: questions.tsv row differs or is missing' % where)
        if not re.search(r'[？。]$', it['q']):
            errors.append('%s: a question ends with ？ (or 。 for 请介绍…): %s' % (where, it['q']))
        if any(not v.strip() for v in it['tr'].values()):
            errors.append('%s: empty translation' % where)
        above(it['q'], lv, where + ' question', it['ch'])
        if it['model']:
            above(it['model'], lv, where + ' model', it['ch'])
        for k in it['kw']:
            pieces = ms.cut_min(k, lex, lv, maxlen)
            if k not in taught[it['ch']] and k not in ms.ALLOW and not all(w in lex for w in pieces):
                errors.append('%s: keyword %s is not a word of the list' % (where, k))
            elif k in lex and lex[k] > lv and not (k in taught[it['ch']] and lex[k] <= TOP[band(lv)]):
                errors.append('%s: keyword %s is HSK %d' % (where, k, lex[k]))
            if it['model'] and k not in it['model']:
                errors.append('%s: keyword %s is not in the model answer' % (where, k))
        if not 1 <= len(it['kw']) <= 4:
            errors.append('%s: 1-4 keywords' % where)
        allzh = it['q'] + it['model'] + ''.join(it['kw'])
        miss = sorted({c for c in allzh if ms.HAN.match(c) and c not in charset})
        if miss:
            errors.append('%s: not in the font subset: %s' % (where, ''.join(miss)))
        for sw in ms.SECRET:
            if sw in allzh or any(sw in v for v in it['tr'].values()):
                errors.append('%s: secret word %s' % (where, sw))
        count[(band(lv), it['frm'])] += 1

    qs = collections.Counter(it['q'] for it in ITEMS)
    for q, n in qs.items():
        if n > 1:
            errors.append('question twice: %s' % q)

    with open(os.path.join(HERE, 'hskk-items.tsv'), 'w', encoding='utf8') as fh:
        fh.write('band\tsection\tchapter\tfrom\tquestion\tkeywords\tmodel\tid\ten\tth\tvi\tnote\n')
        for it in ITEMS:
            lv = int(it['ch'][1])
            fh.write('\t'.join([['', 'Dasar', 'Menengah', 'Lanjutan'][band(lv)], '#' + it['sec'], it['ch'], it['frm'],
                                it['q'], ' '.join(it['kw']), it['model'], it['tr']['id'], it['tr']['en'],
                                it['tr']['th'], it['tr']['vi'], it['note']]) + '\n')
    for e in errors:
        print('ERROR', e)
    print('items: %d (%s), errors: %d' % (len(ITEMS), ', '.join('%s %s %d' % (['', 'Dasar', 'Menengah', 'Lanjutan'][b], f, n)
                                                               for (b, f), n in sorted(count.items())), len(errors)))
    sys.exit(1 if errors else 0)


if __name__ == '__main__':
    main()
