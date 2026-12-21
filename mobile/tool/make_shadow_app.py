"""The HSK 1-3 shadowing talks for the app (plan v10.4, "Latihan bicara").

Reads content/shadow/shadow.json (made by content/shadow/tools/make_shadow.py) and writes the slim
assets/data/shadow.json the app loads on demand: the talks without what the app does not read, each with the Chapter
Map chapter it belongs to (`ch`) and why (`r`):

  p  its grammar point is the chapter's lesson pattern (content/lesson/<level>.txt `pat:`)
  g  its grammar point is one of the chapter's points (syllabus_core.g.dart, the level's book only)
  f  neither: dealt to the level's chapter with the fewest talks, so every talk has a place

A chapter takes at most ceil(talks of the level / chapters of the level) talks; a talk that matches a full chapter
goes to the nearest chapter with room (and counts as `f` there). Run by make_assets.py; `python3 mobile/tool/make_shadow_app.py --report`
prints the chapters and their talks.
"""
import json
import math
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, 'content', 'shadow', 'shadow.json')
OUT = os.path.join(ROOT, 'mobile', 'assets', 'data', 'shadow.json')
LANGS = ('id', 'en', 'th', 'vi')


def _chapters():
    """{level: [(chapter id, dailyId)]} for HSK 1-3, in Chapter Map order (syllabus.dart _hsk<N>Specs)."""
    src = open(os.path.join(ROOT, 'mobile', 'lib', 'app', 'syllabus.dart'), encoding='utf8').read()
    out = {}
    for lv in (1, 2, 3):
        i = src.index(f'const _hsk{lv}Specs = <_HskSpec>[')
        j = src.index('\n];', i)
        ids = re.findall(r"_HskSpec\(\s*'[^']*',\s*'([a-z0-9-]+)'", src[i:j])
        out[lv] = [(f'h{lv}-{k + 1:02d}', d) for k, d in enumerate(ids)]
    return out


def _chapter_grammar(chapters):
    """{chapter id: [point ids of its level]} as _buildHskLevel places them (a point in its first chapter only)."""
    src = open(os.path.join(ROOT, 'mobile', 'lib', 'app', 'syllabus_core.g.dart'), encoding='utf8').read()
    i = src.index('const syllabusGrammar =')
    j = src.index('};', i)
    gm = {k: re.findall(r"'([^']+)'", v) for k, v in re.findall(r"'([a-z0-9-]+)'\s*:\s*\[([^\]]*)\]", src[i:j])}
    out = {}
    for lv, chs in chapters.items():
        book = set(re.findall(r'^i:\s*(\S+)', open(os.path.join(ROOT, 'content', 'grammar', f'{lv}.txt'), encoding='utf8').read(), re.M))
        placed = set()
        for cid, daily in chs:
            out[cid] = []
            for g in gm.get(daily, []):
                if g in book and g not in placed:
                    placed.add(g)
                    out[cid].append(g)
    return out


def _patterns():
    """{chapter id: its lesson pattern} (content/lesson/<level>.txt)"""
    out = {}
    for lv in (1, 2, 3):
        p = os.path.join(ROOT, 'content', 'lesson', f'{lv}.txt')
        if not os.path.exists(p):
            continue
        for cid, pat in re.findall(r'^## (h\d-\d\d)\b.*?^pat:\s*(\S+)', open(p, encoding='utf8').read(), re.M | re.S):
            out.setdefault(cid, pat)
    return out


def place(talks, chapters, grammar, patterns):
    """{talk id: (chapter id, reason)}"""
    out = {}
    for lv, chs in chapters.items():
        ids = [c for c, _ in chs]
        mine = sorted((t for t in talks if t['lv'] == lv), key=lambda t: t['id'])
        if not ids or not mine:
            continue
        cap = math.ceil(len(mine) / len(ids))
        n = {c: 0 for c in ids}

        def put(t, at, why):
            # the nearest chapter with room, the one asked for first
            for d in range(len(ids)):
                for k in (at - d, at + d):
                    if 0 <= k < len(ids) and n[ids[k]] < cap:
                        n[ids[k]] += 1
                        # a talk moved off the chapter its point asked for is only near it
                        out[t['id']] = (ids[k], why if k == at else 'f')
                        return

        rest = []
        for t in mine:
            k = next((k for k, c in enumerate(ids) if patterns.get(c) == t['gram']), None)
            if k is not None:
                put(t, k, 'p')
            else:
                rest.append(t)
        left = []
        for t in rest:
            k = next((k for k, c in enumerate(ids) if t['gram'] in grammar.get(c, [])), None)
            if k is not None:
                put(t, k, 'g')
            else:
                left.append(t)
        for t in left:
            k = min(range(len(ids)), key=lambda k: (n[ids[k]], k))
            put(t, k, 'f')
    return out


def build():
    """(the asset, problems)"""
    src = json.load(open(SRC, encoding='utf8'))
    talks = src['talks']
    chapters = _chapters()
    where = place(talks, chapters, _chapter_grammar(chapters), _patterns())
    problems = [f'{t["id"]}: no chapter' for t in talks if t['id'] not in where]
    slim = []
    for t in talks:
        if t['id'] not in where:
            continue
        ch, why = where[t['id']]
        lines = []
        for x in t['lines']:
            line = {'by': x['by'], 'zh': x['zh'], 'py': x['py'], 'tr': {l: x['tr'][l] for l in LANGS}}
            if x.get('clip'):
                line['clip'] = x['clip']
            if x.get('tip'):
                line['tip'] = x['tip']
            lines.append(line)
        slim.append({
            'id': t['id'],
            'lv': t['lv'],
            'ch': ch,
            'r': why,
            'gram': t['gram'],
            'title': {l: t['title'][l] for l in LANGS},
            'who': {k: {'g': v['g'], 'role': {l: v['role'][l] for l in LANGS}} for k, v in t['who'].items()},
            'lines': lines,
        })
    return {'v': 1, 'tips': src.get('tips', {}), 'talks': slim}, problems


def main():
    data, problems = build()
    if '--report' in sys.argv:
        by = {}
        for t in data['talks']:
            by.setdefault(t['ch'], []).append(f"{t['id']}({t['r']})")
        for c in sorted(by):
            print(c, ' '.join(by[c]))
    for p in problems:
        print('shadow:', p)
    if problems:
        return 1
    with open(OUT, 'w', encoding='utf8') as fh:
        json.dump(data, fh, ensure_ascii=False, separators=(',', ':'))
    print('shadow.json', len(data['talks']), 'talks', os.path.getsize(OUT) // 1024, 'KB')
    return 0


if __name__ == '__main__':
    sys.exit(main())
