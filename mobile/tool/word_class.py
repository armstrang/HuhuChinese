#!/usr/bin/env python3
"""The class of every word in the grammar book's examples (Josh, 28 Dec 2026: verbs, adjectives, adverbs … each in a colour
of their own). Six groups, as the app draws them:

    n nouns and pronouns · v verbs · a adjectives · d adverbs · m numbers and measure words · f function words
      (prepositions, connectors, particles)

Where a class comes from: `content/grammar/classes.tsv` (word, its groups; the official list's part of speech as collected
in github.com/ivankra/hsk30, MIT, and by hand for the words it leaves open). A word with one group has it everywhere; one
with several is read in its sentence by `_rule` below, and `content/grammar/classes_fix.tsv` (word, sentence, group) wins
over both. A word nobody has placed stops the build, so no example is coloured by a guess.

    python3 mobile/tool/word_class.py            checks every example
    python3 mobile/tool/word_class.py --show 在   how a word is read in each of its sentences
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DIR = ROOT / 'content' / 'grammar'
HAN = re.compile('[\u4e00-\u9fff]')


def load():
    cls, fix = {}, {}
    for line in (DIR / 'classes.tsv').read_text(encoding='utf-8').splitlines():
        if line and not line.startswith('#'):
            w, g = line.split('\t')[:2]
            cls[w] = g
    p = DIR / 'classes_fix.tsv'
    for line in p.read_text(encoding='utf-8').splitlines() if p.exists() else []:
        if line and not line.startswith('#'):
            w, z, g = line.split('\t')[:3]
            fix[w, z] = g
    return cls, fix


class Classes:
    def __init__(self):
        self.cls, self.fix = load()
        self.missing = set()

    def of(self, ts):
        """the group of each token of a sentence ('' for signs and letters)"""
        z = ''.join(ts)
        return [self._one(ts, i, z) for i in range(len(ts))]

    def _one(self, ts, i, z):
        w = ts[i]
        if not HAN.search(w):
            return 'm' if w.isdigit() else ''
        if (w, z) in self.fix:
            return self.fix[w, z]
        g = self.cls.get(w)
        if g is None:
            # a word said twice (看看, 高高兴兴), a number put together (二十三)
            if all(c in '零一二三四五六七八九十百千万两' for c in w):
                return 'm'
            self.missing.add(w)
            return ''
        return g if len(g) == 1 else self._rule(ts, i, g)

    # ---- a word that can be several things, by what stands around it
    def _simple(self, ts, k):
        """the likely group of a neighbour: its first one"""
        if k < 0 or k >= len(ts) or not HAN.search(ts[k]):
            return 'm' if 0 <= k < len(ts) and ts[k].isdigit() else ''
        w = ts[k]
        return self.cls.get(w, 'm' if all(c in '零一二三四五六七八九十百千万两' for c in w) else '?')[0]

    def _rule(self, ts, i, g):
        w = ts[i]
        a, b = (ts[i - 1] if i else ''), (ts[i + 1] if i + 1 < len(ts) else '')
        A, B = self._simple(ts, i - 1), self._simple(ts, i + 1)
        rest = []  # what follows up to the next sign
        for t in ts[i + 1:]:
            if not HAN.search(t) and not t.isdigit():
                break
            rest.append(t)
        R = [self._simple(ts, i + 1 + k) for k in range(len(rest))]
        head = i == 0 or not (HAN.search(a) or a.isdigit())
        end = not HAN.search(b)
        # a number or 这 那 几 每 stands right before it: a measure word
        num = a.isdigit() or a in COUNT or bool(a) and all(c in '零一二三四五六七八九十百千万两第' for c in a)
        later = any(r in 'va' and k > 0 and rest[k] not in PLACE or rest[k] == '工作' for k, r in enumerate(R))
        f = getattr(self, 'r_' + PINYIN.get(w, '-'), None)
        x = f and f(ts, i, a, b, A, B, R, rest, head, end, num, later)
        if x:
            return x
        if w == '怪' and b in ('他', '她', '我', '你', '您'):
            return 'v'
        if w in DEGREE:
            if B in ('a', 'v') and 'd' in g and b not in ('了', '过') and a not in ('很', '不', '太'):
                return 'd'
            return 'a' if 'a' in g else g[0]
        if 'm' in g and num:
            return 'm'
        if 'm' in g and len(g) > 1:
            g = g.replace('m', '')
        if len(g) == 1:
            return g
        if set(g) == set('vn'):
            if b in ('了', '过', '着', '一下') and a != '仔细' or a in ('没', '不', '再', '多'):
                return 'v'
            if A == 'm' or a in NOUN_AFTER or b in ('是', '很') or head and B in 'vdfa' and B:
                return 'n'
            return 'n' if a in ('有', '没有') and B != 'n' else 'v'
        if set(g) == set('av'):
            return 'v' if B == 'n' and b != '的' else 'a'
        if set(g) == set('ad'):
            return 'd' if B in ('v', 'a') or b == '地' else 'a'
        if set(g) == set('dv'):
            return 'd' if B in ('v', 'a') else 'v'
        return g[0]

    def r_zai(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        if head or A == 'v' and a not in ('是', '说', '想', '知道', '觉得', '有', '不'):
            return 'f'
        if end or b in ('吗', '呢'):
            return 'v'
        # 在 + what someone is doing, and not a place (包 里, 家 里 …)
        if B in 'vf' and not (len(rest) > 1 and rest[1] in PLACE or b in ('讨论', '合作', '里')):
            return 'd'
        return 'f' if later or '之中' in rest or '中' in rest else 'v'

    def r_gei(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        if a in ('邮件', '电话') or B == 'v':
            return 'f'
        if '奖励' in rest:
            return 'v'
        return 'f' if A == 'v' and a not in ('要', '想', '能', '可以', '会', '请', '来', '去', '是', '不能', '上去') or later else 'v'

    def r_de(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'f' if A in ('v', 'a') or a == '工作' else 'v'

    def r_mei(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        if ts[i] == '没' and b == '有':
            return 'd' if len(rest) > 1 and R[1] == 'v' else 'v'
        if b in ('那么', '这么', '通过', '运动') and ts[i] == '没' or b == '重要':
            return 'd'
        return 'd' if B == 'v' or B == 'a' and b not in ('大', '小') and ts[i] == '没' else 'v'

    def r_guo(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'd' if a in ('不', '只不') else 'f' if A == 'v' or a in ('努力', '工作') else 'v'

    def r_dian(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'n' if b == '头' or a == '了' and b == '了' else 'v' if b == '外卖' or a == '还' else 'm'

    def r_hao(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'd' if a == '什么' and b != '事' or b in ('几', '多', '久', '像') or B == 'a' and b not in ('吗', '的') else 'a'

    def r_hui(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        if a in ('开', '开完', '次', '个', '有', '没有') or num or a == '的' and b not in ('。', '！', '的'):
            return 'n'
        return 'n' if (head or a in ('但是', '我们的')) and (b in ('开', '已经') or b == '还' and '没' in rest[:2]) else 'v'

    def r_duo(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        if num or A == 'm' and a not in ('一点儿', '点'):
            return 'm'
        if a in ('这么', '那么', '更', '最', '太', '越来越', '越', '比较', '很', '不', '再', '可'):
            return 'd' if ts[i] == '少' and a == '很' and B == 'v' else 'a'
        return 'd' if B in ('v', 'a') and b not in ('或', '了') or b in ('一', '大', '久', '远') else 'a'

    def r_xia(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        if b in ('个', '周', '次', '学期', '月', '一', '面', '半') or a in ('楼', '帮助', '桌子', '床', '树'):
            return 'n'
        return 'm' if (num or a == '一') and b not in ('班', '课', '雨', '雪', '车') else 'v'

    def r_shang(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        if b in ('个', '次', '周', '学期', '月', '面', '半'):
            return 'n'
        return 'n' if a in ON else 'v'

    def r_gongzuo(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        if a in ('找到', '的', '完成', '个', '份', '找', '谈', '些', '新'):
            return 'n'
        if b in ('了', '过', '得', '八') or a in ('努力', '辛苦', '地', '似的', '在', '一面', '一边', '每天') and b != '中':
            return 'v'
        return 'v' if end and '在' in ts[:i] and A == 'n' or a in ('中国', '北京') else 'n'

    def r_kaoshi(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'v' if a in ('快要', '就', '在', '别人') and (end or b in ('了', '呢')) or a == '明天' and end else 'n'

    def r_haishi(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'f' if '？' in ts[i:] or '?' in ts[i:] or '还是' in ts[:i] else 'd'

    def r_jiang(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'f' if B == 'n' and later else 'd'

    def r_dui(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'v' if a == '反' else 'a' if end or b in ('吗', '的', '了', '吧') else 'f'

    def r_kuai(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        if b in ('多', '地', '一点', '一点儿') or end:
            return 'a'
        return 'd' if B in ('v', 'a') or rest and rest[-1] == '了' else 'a'

    def r_zhen(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'a' if b == '的' and len(rest) < 3 or end else 'd'

    def r_tongguo(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'v' if end or b == '了' or '考试' in rest[:2] else 'f'

    def r_dang(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'f' if head else 'v'

    def r_hua(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'n' if a in ('的', '小', '束', '朵', '少', '些', '买', '送') and b != '点' else 'v'

    def r_bing(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'v' if b == '了' else 'n'

    def r_bai(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'd' if B in ('v', 'd') else 'a'

    def r_zhang(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'v' if a in ('东', '西') else 'm' if num else 'n'

    def r_tongzhi(self, ts, i, a, b, A, B, R, rest, head, end, num, later):
        return 'v' if b in ('您', '你', '我们', '大家', '他') else 'n'


COUNT = set('几 这 那 哪 每 半 整 两 十几 几十 多少'.split())
PLACE = set('里 上 下 外 内 中 前 后 面 里面 旁边 前面 后面 上面 下面 外面 左边 右边 附近 对面 中间 之间'.split())
ON = set('桌子 墙 黑板 树 路 沙发 天 会议 街 车 地 草地 纸 课 合同 桌 会 面子 晚会 椅子 床 网 飞机 身 山 书 楼 手 脸 自习课'.split())
DEGREE = set('白 光 老 全 怪 重 正 准 挺 空 反 净 特别'.split())
NOUN_AFTER = set('提出 的 个 份 次 种 项 些 场 做 出 好 坏 新 依照 按 据 合理 长期 作 长 作了'.split())
PINYIN = {'在': 'zai', '给': 'gei', '得': 'de', '没': 'mei', '没有': 'mei', '过': 'guo', '点': 'dian', '好': 'hao', '会': 'hui', '多': 'duo', '少': 'duo',
          '下': 'xia', '上': 'shang', '工作': 'gongzuo', '考试': 'kaoshi', '还是': 'haishi', '将': 'jiang', '对': 'dui', '快': 'kuai', '真': 'zhen',
          '通过': 'tongguo', '当': 'dang', '花': 'hua', '病': 'bing', '白': 'bai', '张': 'zhang', '通知': 'tongzhi'}


def tokens(src):
    """the words of an `e:` line's sentence, without its slots and glosses"""
    z = re.sub(r'^@\w+ ', '', src.strip())
    z = re.sub(r'\{[^}]*\}', '', z)
    return re.sub(r'\[\d*', ' ', z).replace(']', ' ').split()


def examples():
    for f in sorted(DIR.glob('*.txt')):
        if f.stem in ('1', '2', '3', '4', '5', '6', '7', 'x'):
            for line in f.read_text(encoding='utf-8').splitlines():
                if line.startswith('e:'):
                    yield f.stem, tokens(line[2:].split(' | ')[0])


def main():
    c = Classes()
    want = sys.argv[2] if '--show' in sys.argv else None
    for lv, ts in examples():
        got = c.of(ts)
        if want and want in ts:
            print(''.join(got[k] for k, t in enumerate(ts) if t == want), ' '.join(ts))
    miss = sorted(c.missing)
    # (the sealed band's words are never named on the screen of a build)
    if miss:
        sys.exit(f'{len(miss)} words of the examples have no class: add them to content/grammar/classes.tsv\n' + ' '.join(miss[:60]))
    if not want:
        print('every word of the examples has its class')


if __name__ == '__main__':
    main()
