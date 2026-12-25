/// One right answer only (audit, 24 Dec 2026): what two answers of one question may not share. Used by the lesson, the
/// skip test and the grammar gaps, as the general quiz does in `LM.wordOpts`.
library;

import '../data/words.dart';
import '../engine/learn.dart' show LM;
import 'app.dart';

class Distinct {
  static final _aside = RegExp(r'\([^)]*\)|（[^）]*）');
  static final _cut = RegExp(r'[;,/；，、]');

  /// every meaning a gloss names, without what stands in brackets
  static Set<String> senses(String s) => {
    for (final v in s.toLowerCase().replaceAll(_aside, ' ').split(_cut))
      if (v.trim().isNotEmpty) v.trim(),
  };

  static bool _within(String x, String y) => x.length > 2 && y.length > 2 && ' $x '.contains(' $y ');

  /// two glosses that could both be the meaning of one word: a shared meaning, or one that holds the other
  static bool clash(String x, String y) {
    final a = senses(x), b = senses(y);
    if (a.intersection(b).isNotEmpty) return true;
    for (final sa in a) {
      for (final sb in b) {
        if (_within(sa, sb) || _within(sb, sa)) return true;
      }
    }
    return false;
  }

  static bool sameMeaning(App a, Word x, Word y) => clash(a.vocab.mOf(x), a.vocab.mOf(y));
  static bool sameSound(Word x, Word y) => LM.fullPy(x) == LM.fullPy(y);

  /// grammar words that fit each other's gap: never offered against each other
  static const _alike = <Set<String>>[
    {'如果', '要是', '假如', '一旦', '万一', '若', '只要'},
    {'另外', '而且', '并且', '此外', '加上', '并', '以及', '甚至'},
    {'一直', '总是', '老', '始终', '总', '一向', '从来'},
    {'经常', '常常', '通常', '往往', '时常', '不时', '时时'},
    {'但是', '可是', '不过', '然而', '但', '而', '可', '却'},
    {'所以', '因此', '因而', '于是', '从而'},
    {'因为', '由于', '既然'},
    {'虽然', '尽管', '虽'},
    {'即使', '就算', '哪怕', '就是'},
    {'和', '跟', '与', '同', '以及'},
    {'可能', '也许', '大概', '恐怕', '说不定'},
    {'很', '太', '真', '最', '非常', '特别', '十分', '挺', '更', '格外', '极其', '异常', '特', '比较', '相当', '更加'},
    {'马上', '立刻', '赶紧', '赶快', '连忙', '赶忙', '急忙', '尽快'},
    {'刚', '刚刚', '刚好', '正好', '恰好'},
    {'为', '为了', '给', '替'},
    {'按', '按照', '依照', '根据', '依据', '据', '凭'},
    {'别', '不要', '不'},
    {'一共', '共'},
    {'仅', '仅仅', '只', '光'},
    {'仿佛', '好像', '似乎', '看来', '看上去', '看起来'},
    {'被', '叫', '让'},
    {'一齐', '一同', '一起'},
    {'一再', '再三', '重新', '再次'},
    {'竟然', '居然'},
    {'到底', '究竟'},
    {'终于', '总算'},
    {'仍旧', '依旧', '还'},
    {'从', '自', '自从', '于'},
    {'对', '对于', '关于', '至于'},
    {'否则', '要不然', '不然'},
    {'特地', '特意', '故意'},
    {'快要', '就要', '快', '要', '即将', '将要', '将'},
    {'几乎', '差不多', '差点儿'},
    {'吧', '吗', '啊', '呢'},
  ];

  static bool alike(String x, String y) => _alike.any((g) => g.contains(x) && g.contains(y));
}
