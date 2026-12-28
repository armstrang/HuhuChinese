/// The pinyin of a sentence read from the word list (27 Dec 2026). A character the list has only inside words (没, 杯)
/// takes its usual reading there, a name (the cast, the countries) its own, and 一 and 不 change their tone as they do in
/// speech. A beginner's pinyin line never holds a hanzi: before, 你's own lines read "Wǒ shì yìn 尼 rén".
library;

import '../../data/pinyin.dart' show tone;
import '../../data/words.dart' show Word;
import '../me.dart' show meCountries, meDefaultName;

/// the cast's names as they are read (hanzi: `castNames`)
const castPinyin = {
  '虎虎': 'Hǔhu',
  '王丹': 'Wáng Dān',
  '刘晓露': 'Liú Xiǎolù',
  '苏海蜜': 'Sū Hǎimì',
  '郑西莫': 'Zhèng Xīmò',
  '艾娜': 'Ài Nà',
};

/// one word of a sentence: its characters, its pinyin, and the pinyin of each character ('' = said with the one before)
class ReadBit {
  final String zh, py;
  final List<String> syl;
  const ReadBit(this.zh, this.py, this.syl);
}

class HanReader {
  final Map<String, Word> byHan;
  final int maxLen;
  HanReader(this.byHan, this.maxLen);

  static final _han = RegExp(r'[\u4E00-\u9FFF]');
  static bool isHanzi(String c) => c.isNotEmpty && _han.hasMatch(c[0]);

  static const punct = {'，': ',', '。': '.', '？': '?', '！': '!', '、': ',', '：': ':', '；': ';'};

  /// words written with a capital
  static const _proper = {'中国', '中文', '汉语', '英语', '英文', '北京', '上海'};

  /// words and characters of the dialogues the word list does not have
  static const _more = {
    '小刘': 'Xiǎo Liú', '小李': 'Xiǎo Lǐ', '郑': 'Zhèng', '刘': 'Liú', '晓露': 'Xiǎolù', '微信': 'Wēixìn', '苏州': 'Sūzhōu',
    '杭州': 'Hángzhōu', '成都': 'Chéngdū', '东南亚': 'Dōngnányà', '孝顺': 'xiàoshùn', '开拓': 'kāituò', '爽快': 'shuǎngkuai',
    '药剂师': 'yàojìshī', '咧': 'lie', '雅加达': 'Yǎjiādá', '帖': 'tiě', '迷茫': 'mímáng',
    '点儿': 'diǎnr', '快点儿': 'kuàidiǎnr', '早点儿': 'zǎo diǎnr', '慢点儿': 'màn diǎnr', '晚点儿': 'wǎn diǎnr',
    // the words of a grammar formula
    '动词': 'dòngcí', '名词': 'míngcí', '形容词': 'xíngróngcí', '副词': 'fùcí', '量词': 'liàngcí', '数词': 'shùcí', '代词': 'dàicí',
    '连词': 'liáncí', '主语': 'zhǔyǔ', '谓语': 'wèiyǔ', '宾语': 'bīnyǔ', '定语': 'dìngyǔ', '状语': 'zhuàngyǔ', '补语': 'bǔyǔ',
    '短语': 'duǎnyǔ', '分句': 'fēnjù', '陈述句': 'chénshùjù', '主谓': 'zhǔwèi', '动宾': 'dòngbīn', '介宾': 'jièbīn', '偏正': 'piānzhèng',
    '受事': 'shòushì', '疑问': 'yíwèn', '程度': 'chéngdù', '方位': 'fāngwèi',
  };

  /// where the longest word of the list is not the word meant: these are cut as given
  static const _cuts = {
    '有时间': [1, 2],
    '没时间': [1, 2],
    '十分钟': [1, 2],
    '要不要': [1, 1, 1],
    '不一定': [1, 2],
    '人参加': [1, 2],
    '看中国': [1, 2],
  };
  static final _counts = RegExp(r'[一两二三四五六七八九十几多少百0-9]');

  /// a character's reading in most of the words that hold it
  late final Map<String, String> _char = () {
    final n = <String, Map<String, int>>{};
    for (final w in byHan.values) {
      if (w.s.length != w.h.length) continue;
      for (var i = 0; i < w.h.length; i++) {
        final m = n[w.h[i]] ??= {};
        // the easier the word, the more it says about the character's everyday reading; a neutral tone only when
        // there is nothing else
        m[w.s[i]] = (m[w.s[i]] ?? 0) + (tone(w.s[i]) == 5 || tone(w.s[i]) == 0 ? 1 : 10 + 3 * (6 - w.l).clamp(0, 6));
      }
    }
    return {
      for (final e in n.entries) e.key: (e.value.entries.toList()..sort((a, b) => b.value - a.value)).first.key.toLowerCase(),
    };
  }();

  /// the names known: hanzi → pinyin
  static final Map<String, String> _names = {
    ...castPinyin,
    for (final c in meCountries) c.zh: c.py,
    for (final d in meDefaultName.values) d.$1: d.$2,
    ..._more,
  };

  /// a name standing at [i] ([own]: the learner's, first)
  (String, String)? _nameAt(String s, int i, (String, String)? own) {
    if (own != null && own.$1.isNotEmpty && s.startsWith(own.$1, i)) return own;
    for (final e in _names.entries) {
      if (s.startsWith(e.key, i)) return (e.key, e.value);
    }
    return null;
  }

  static final _syl = RegExp(
    '(?:[zcs]h|[bpmfdtnlgkhjqxrzcsyw])?[aeiouüāáǎàēéěèīíǐìōóǒòūúǔùǖǘǚǜ]+(?:(?:ng|n|r)(?![aeiouüāáǎàēéěèīíǐìōóǒòūúǔùǖǘǚǜ]))?',
    caseSensitive: false,
  );

  /// the syllables of a pinyin: Xiǎolù → Xiǎo, lù
  static List<String> syllables(String py) => [for (final m in _syl.allMatches(py)) m[0]!];

  static List<String> _nameSyl(String zh, String py) {
    // one syllable a character (点儿 is one for two), so a name cut in two pieces is read in both
    final s = syllables(py);
    if (s.length == zh.length) return s;
    if (s.length == zh.length - 1 && zh.endsWith('儿')) return [...s.take(s.length - 1), s.last.endsWith('r') ? s.last : '${s.last}r', ''];
    return [py, for (var i = 1; i < zh.length; i++) ''];
  }

  List<ReadBit> read(String s, {(String, String)? own}) {
    final out = <ReadBit>[];
    var i = 0;
    void word(int n) {
      final t = s.substring(i, i + n);
      final w = byHan[t];
      if (n == 1) {
        final p = _single(s, i, out) ?? w?.p.toLowerCase() ?? _char[t] ?? t;
        out.add(ReadBit(t, p, [p]));
      } else {
        final p = w!.p.toLowerCase();
        out.add(ReadBit(t, _proper.contains(t) ? _cap(p) : p, [...w.s, for (var k = w.s.length; k < n; k++) '']));
      }
      i += n;
    }

    while (i < s.length) {
      if (!isHanzi(s[i])) {
        out.add(ReadBit(s[i], punct[s[i]] ?? s[i], const ['']));
        i++;
        continue;
      }
      if (_nameAt(s, i, own) case (final zh, final py)) {
        out.add(ReadBit(zh, py, _nameSyl(zh, py)));
        i += zh.length;
        continue;
      }
      final cut = _cuts.entries.where((e) => s.startsWith(e.key, i)).firstOrNull;
      if (cut != null && cut.value.every((n) => n > 0)) {
        for (final n in cut.value) {
          n == 1 || byHan.containsKey(s.substring(i, i + n)) ? word(n) : [for (var k = 0; k < n; k++) word(1)];
        }
        continue;
      }
      // 几个人, 一个人: a count, not the word 个人
      if (s.startsWith('个人', i) && i > 0 && _counts.hasMatch(s[i - 1])) {
        word(1);
        continue;
      }
      var n = maxLen < s.length - i ? maxLen : s.length - i;
      while (n > 1 && !byHan.containsKey(s.substring(i, i + n))) {
        n--;
      }
      word(n);
    }
    return _sandhi(out);
  }

  /// a character on its own whose reading hangs on its neighbours
  String? _single(String s, int i, List<ReadBit> before) {
    final prev = i > 0 ? s[i - 1] : '', next = i + 1 < s.length ? s[i + 1] : '';
    return switch (s[i]) {
      '空' when prev == '有' || prev == '没' => 'kòng',
      '还' when next == '给' || _in('年前', prev) && !isHanzi(next) => 'huán',
      '得' when _in('我你们就还后', prev) && _in('提再马把请跟去离早送', next) => 'děi',
      '只' when !_in('一两二三四五六七八九十百千这那哪几每', prev) => 'zhǐ',
      '假' when _in('天请放病', prev) => 'jià',
      '种' when _in('满菜树的在', next) && !_in('一两三这那哪几多各', prev) => 'zhòng',
      '长' when _in('大得胖高辈', next) => 'zhǎng',
      '了' when prev == '不' => 'liǎo',
      '着' when prev == '不' => 'zháo',
      '觉' when prev == '懒' => 'jiào',
      '调' when _in('低暗高', next) => 'tiáo',
      '相' when prev == '张' => 'xiàng',
      '谁' => 'shéi',
      _ => null,
    };
  }

  static bool _in(String set, String c) => c.isNotEmpty && set.contains(c);

  /// 一 and 不 standing alone
  static List<ReadBit> _sandhi(List<ReadBit> bits) {
    for (var i = 0; i < bits.length; i++) {
      final b = bits[i];
      if (b.zh != '一' && b.zh != '不') continue;
      final next = i + 1 < bits.length && isHanzi(bits[i + 1].zh) ? bits[i + 1] : null;
      final prev = i > 0 ? bits[i - 1] : null;
      final to = next == null ? 0 : tone(next.syl.first);
      String? py;
      if (b.zh == '不') {
        // A不A: said lightly
        final light = prev != null && next != null && next.zh.startsWith(prev.zh);
        py = light ? 'bu' : (to == 4 ? 'bú' : 'bù');
      } else if (next == null || prev != null && '第十百千零二三四五六七八九周月'.contains(prev.zh[prev.zh.length - 1])) {
        py = 'yī';
      } else if (prev != null && prev.zh == next.zh) {
        py = 'yi'; // 看一看
      } else if ('月号二三四五六七八九'.contains(next.zh[0])) {
        py = 'yī';
      } else {
        py = to == 4 || next.zh.startsWith('个') ? 'yí' : 'yì';
      }
      bits[i] = ReadBit(b.zh, py, [py]);
    }
    return bits;
  }

  static String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  /// the bits as one line, a capital after each full stop
  static String line(Iterable<ReadBit> bits, {bool capital = true}) {
    final b = StringBuffer();
    var start = capital;
    for (final x in bits) {
      final now = b.toString();
      if (!isHanzi(x.zh)) {
        if (x.zh == '＿' && now.isNotEmpty && !now.endsWith(' ') && !now.endsWith('＿')) b.write(' ');
        b.write(x.py);
        if (punct.containsKey(x.zh)) b.write(' ');
        if ('。？！'.contains(x.zh)) start = capital;
        if (x.zh == '＿') start = false; // the missing word starts the sentence
        continue;
      }
      if (now.isNotEmpty && !now.endsWith(' ') && !now.endsWith('“')) b.write(' ');
      b.write(start ? _cap(x.py) : x.py);
      start = false;
    }
    return b.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// the pinyin of each of [pieces], read in the sentence they make together
  List<String> ofPieces(List<String> pieces, {(String, String)? own}) {
    final bits = read(pieces.join(), own: own);
    final out = <String>[];
    var bi = 0, at = 0; // the bit, and the character inside it
    for (final p in pieces) {
      final part = <ReadBit>[];
      var left = p.length;
      while (left > 0 && bi < bits.length) {
        final b = bits[bi];
        final n = b.zh.length - at < left ? b.zh.length - at : left;
        part.add(n == b.zh.length ? b : ReadBit(b.zh.substring(at, at + n), b.syl.skip(at).take(n).join(), const []));
        at += n;
        left -= n;
        if (at >= b.zh.length) {
          at = 0;
          bi++;
        }
      }
      out.add(line(part, capital: false));
    }
    return out;
  }
}

final _marks = RegExp(r'[，。？！：；\s]+');
final _whoWhen = RegExp(
  '^(我们|你们|他们|她们|我|你|他|她)((?:今天|明天|昨天|现在|每天|周末|早上|上午|中午|下午|晚上|(?:[一两二三四五六七八九十]+点半?))+)(.+)\$',
);
final _whenWho = RegExp(
  '^((?:今天|明天|昨天|现在|每天|周末|早上|上午|中午|下午|晚上|(?:[一两二三四五六七八九十]+点半?))+)(我们|你们|他们|她们|我|你|他|她)(.+)\$',
);

List<List<String>> _mixes(List<String> xs) => xs.length < 2
    ? [xs]
    : [
        for (var i = 0; i < xs.length; i++)
          for (final rest in _mixes([...xs.take(i), ...xs.skip(i + 1)])) [xs[i], ...rest],
      ];

/// the orders the tiles of [zh] may be put in and still say it: its parts the other way round (我们是同学，她是艾娜),
/// the time before or after the person (下午我们… / 我们下午…), the people of a list in any order
Set<String> tileOrders(String zh) {
  final parts = zh.split(_marks).where((p) => p.isNotEmpty).toList();
  Set<String> one(String p) {
    if (p.contains('、')) {
      final xs = p.split('、');
      final and = xs.last.indexOf('和');
      final tail = and > 0 ? xs.last.substring(and) : '';
      if (and > 0) xs[xs.length - 1] = xs.last.substring(0, and);
      return xs.length > 4 ? {p.replaceAll('、', '')} : {for (final m in _mixes(xs)) '${m.join()}$tail'};
    }
    final m = _whoWhen.firstMatch(p) ?? _whenWho.firstMatch(p);
    return {p, if (m != null) '${m[2]}${m[1]}${m[3]}'};
  }

  var out = <String>{};
  for (final order in parts.length > 4 ? [parts] : _mixes(parts)) {
    var made = {''};
    for (final p in order) {
      made = {for (final a in made) for (final b in one(p)) '$a$b'};
    }
    out = {...out, ...made};
  }
  return out;
}
