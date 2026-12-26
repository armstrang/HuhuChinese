"""The length of an answer must not give it away. Run by make_assets.py at its end; on its own: python3 mobile/tool/check_answers.py

The readings (story.json) and the notices (lesson.json nq:) have three choices, so the right one is the only longest about one
time in three. The audit of 26 Dec 2026 found it in 73 % of the readings' questions. The mock papers have the same rule in
make_mock.py (QUALITY). At most MOST of a level's questions; to repair one, make a wrong choice longer, never the text.
"""
import json
import os
import sys

DATA = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'assets', 'data')
MOST = .40


def questions():
    """(set, level, choices, right index)"""
    def walk(o):
        if isinstance(o, dict):
            if isinstance(o.get('o'), list) and 'a' in o:
                yield o
            for v in o.values():
                yield from walk(v)
        elif isinstance(o, list):
            for v in o:
                yield from walk(v)

    story = json.load(open(os.path.join(DATA, 'story.json'), encoding='utf8'))
    chapters = {k: v for part in ([story] + [v for v in story.values() if isinstance(v, dict)]) for k, v in part.items() if k[:1] == 'h'}
    for cid, b in chapters.items():
        for q in walk(b):
            yield 'bacaan', cid[1], q['o'], q['a']
    for cid, b in json.load(open(os.path.join(DATA, 'lesson.json'), encoding='utf8'))['ch'].items():
        for q in b.get('nq') or []:
            yield 'pengumuman', cid[1], q['opts'], q['ans']


def check():
    n, long = {}, {}
    for kind, lv, opts, a in questions():
        size = [len(x) for x in opts]
        k = (kind, lv)
        n[k] = n.get(k, 0) + 1
        long[k] = long.get(k, 0) + (size[a] == max(size) and size.count(max(size)) == 1)
    return [(k, long[k], n[k], long[k] <= MOST * n[k]) for k in sorted(n)]


def main():
    rows = check()
    for (kind, lv), x, n, ok in rows:
        print(f'{kind} HSK {lv}: jawaban benar satu-satunya terpanjang {x} dari {n}{"" if ok else "  TERLALU BANYAK"}')
    return 0 if rows and all(r[3] for r in rows) else 1


if __name__ == '__main__':
    sys.exit(main())
