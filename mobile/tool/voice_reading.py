"""How each line is read aloud, for the recorded voices (make_voice.py, make_shadow_voice.py, make_mock_voice.py).

sherpa-onnx reads Chinese by the longest match in Kokoro's lexicon-zh.txt, and a character on its own always gets one
reading there: 多长时间 came out as duō zhǎng, 教汉语 as jiào, and 一 and 不 never changed their tone (一下 = yī xià).
`write()` gives it a copy of that lexicon with one more entry for every run of hanzi in the texts, read by `Reader`:
the same longest match, then `FIX` (which reading a character has where) and the tones of 一 and 不.
"""
import re

HAN = re.compile(r'[\u4e00-\u9fff]+')
# a character that is read otherwise than the lexicon says: where (the match is that one character), and a character
# with the right reading, or the lexicon's own symbols
FIX = [(re.compile(a), b) for a, b in [
    (r'(?<=懒)觉', '叫'), (r'(?<=照)片', '骗'), (r'(?<=目)的', '弟'), (r'(?<=个)空(?=位)', '控'), (r'上(?=去)(?<!晚上)', '尚'),
    (r'(?<=难)得(?=$|的)', '德'), (r'(?<=获)得|得(?=到|了第)', '德'),
    (r'(?<=[我你们就还后])得(?!到|了|很|也|对|真|最|这|有|更|比|怎|好|不|越|那么)', 'ㄉ ㄟ 3'),
    (r'长(?=辈)', '掌'), (r'长(?!辈|得|胖|大|高)(?<!家长)(?<!市长)(?<!成长)(?<!校长)(?<!厂长)(?<!增长)(?<!生长)(?<!部长)(?<!组长)(?<!班长)', '常'),
    (r'(?<!请)教(?!授|室|师|科|育|堂|材|学|练)(?<!支教)', '交'),
    (r'(?<=[前年要后])还$', '环'), (r'(?<![这那哪几两三多各一])种(?=满|的|在|树|菜|花|了)', '众'),
    (r'(?<=[降称])为|为(?=辅|师|主$)', '围'), (r'(?<=[一两二三四五六七八九十百千这那几每])只(?!有|剩|比|要|会|能|是|用|看|在)', '之'),
    (r'(?<=[睡用找]不)着', 'ㄓ ㄠ 2'), (r'(?<=[找块种泥等息])地(?=$|了|的)', '弟'), (r'(?<=成)都(?=不错|的|人|市)', '督'),
    (r'(?<=张)相', '向'), (r'(?<=[几天长请放])假|假(?=期)', '架'), (r'切(?=换|了|开|成)', 'ㄑ ㄝ 1'), (r'(?<=头)发', 'ㄈ ㄚ 4'),
    (r'弹(?=吉|古|钢|琴)', '谈'), (r'(?<=问)卷', '倦'), (r'调(?=暗|低|高|整|开)|(?<=空)调', '条'), (r'划(?=痕)', '华'),
    (r'(?<=午)一(?=点)|一(?=点要到)', '衣'), (r'一(?=点儿|点的|些|起|两个)', 'ㄧ 4'),
    (r'(?<=[第十])一(?!起)|一(?=号)|(?<=每周)一(?=上|早|中|下|晚)', '衣'), (r'中(?=国)', '钟'), (r'和(?=面包)', '合'), (r'的(?=哥哥|当天|分工)|(?<=统)地|(?<=力)地(?=学)|地(?=说)', 'ㄉ ㄜ 5'),
    (r'了(?=账)|(?<=第一)了', 'ㄌ ㄜ 5'), (r'倒(?=是)', '到'), (r'参(?=加)', '餐'), (r'发(?=了吗|邮件)', '发'), (r'待(?=了|着|久|得)', '呆'),
    (r'更(?=深)', '更'), (r'没(?=收尾)', '没'), (r'看(?=护照)', '看'), (r'(?<=[么很太不])脏', '赃'), (r'赚', '撰'), (r'踏(?=实)', '他'),
    (r'(?<=也)得(?=管|早|要|去|先|参加|把|通过|在)|(?<=还是)得(?=边)|(?<=[五四迟天方怕总非])得(?=送到|星期|换乘|再改|加几|给点)|(?<=都)得(?=赶)|(?<=我)得(?=好好)|(?<=非)得', 'ㄉ ㄟ 3'),
]]
UNITS = '百千万亿'
DIGITS = '零一二三四五六七八九十两'


class Reader:
    def __init__(self, lexicon):
        self.lex = {}
        for line in open(lexicon, encoding='utf-8'):
            w, *syms = line.split()
            syl, cur = [], []
            for s in syms:
                cur.append(s)
                if s in '12345':
                    syl.append(cur)
                    cur = []
            if len(syl) == len(w) or w not in self.lex:
                self.lex.setdefault(w, syl)
        self.most = max(map(len, self.lex))

    def cut(self, t):
        i = 0
        while i < len(t):
            n = next((n for n in range(min(self.most, len(t) - i), 0, -1) if t[i:i + n] in self.lex), 1)
            yield i, t[i:i + n]
            i += n

    def _syllable(self, s):
        return self.lex[s][0] if s in self.lex else s.split()

    def read(self, t):
        """the symbols of a run of hanzi, one list a syllable; a word with 儿 in one syllable has one list fewer"""
        words = list(self.cut(t))
        at = {}  # index in t → its syllable, for words that have one syllable a hanzi
        out = []
        for i, w in words:
            syl = [list(s) for s in self.lex.get(w, [])]
            if len(syl) == len(w):
                for k, s in enumerate(syl):
                    at[i + k] = s
            out.append(syl)
        for rx, as_ in FIX:
            for m in rx.finditer(t):
                if m.start() in at:
                    at[m.start()][:] = self._syllable(as_)
        for n, (i, w) in enumerate(words):
            if w in ('一', '不') and n + 1 < len(words) and out[n + 1]:
                tone = self._one(t, i, out[n + 1][0][-1]) if w == '一' else self._not(t, i, out[n + 1][0][-1])
                out[n][0][-1] = tone
        for i in at:
            if t[i] == '不' and i + 1 in at and at[i][-1] == at[i + 1][-1] == '4':  # 最好不要: the lexicon has 好不
                at[i][-1] = '2'
        for n, (i, w) in enumerate(words):
            if w == '儿' and n and out[n - 1] and 'R' not in out[n - 1][-1]:  # 一点儿 = diǎnr, not diǎn ér
                out[n - 1][-1].insert(-1, 'R')
                out[n] = []
        return [s for syl in out for s in syl]

    @staticmethod
    def respell(t):
        """`t` with each corrected character written as one that has that reading (还 → 环), to hold a recogniser to"""
        for r in HAN.findall(t):
            new = list(r)
            for rx, as_ in FIX:
                for m in rx.finditer(r):
                    new[m.start()] = as_ if len(as_) == 1 else r[m.start()]
            t = t.replace(r, ''.join(new), 1)
        return t

    @staticmethod
    def _one(t, i, after):
        """yī as a number or in a row (第一, 十一, 周一, 一月), else yí before a 4th tone and yì before the others"""
        a, b = t[max(0, i - 2):i], t[i + 1]
        if a and a[-1] == b:  # 看一看
            return '5'
        if a.endswith('第') or (a.endswith('期') and a != '为期' and a != '期期' and a.startswith('星')):
            return '1'
        if a.endswith('周') and b in '上早中下晚':  # 每周一早上
            return '1'
        if a.endswith('周') and a not in ('一周', '每周', '两周', '几周'):
            return '1'
        if b not in UNITS and ((a and a[-1] in DIGITS + UNITS) or b in DIGITS[:-1] or b in '月号日楼'):
            return '1'
        if a.endswith('之') or (not a and b == '是') or after == '5':
            return '1'
        return '2' if after == '4' else '4'

    @staticmethod
    def _not(t, i, after):
        if i and t[i - 1] == t[i + 1]:  # 去不去
            return '5'
        return '2' if after == '4' else '4'


def runs(texts):
    return sorted({r for t in texts for r in HAN.findall(t)})


def write(lexicon, texts, path):
    """a copy of the lexicon with every run of hanzi of `texts` as an entry of its own"""
    rd = Reader(lexicon)
    base = open(lexicon, encoding='utf-8').read().rstrip('\n')
    new = [f'{r} ' + ' '.join(s for syl in rd.read(r) for s in syl) for r in runs(texts) if len(r) > 1 and r not in rd.lex]
    with open(path, 'w', encoding='utf-8') as f:
        f.write(base + '\n' + '\n'.join(new) + '\n')
    return len(new)
