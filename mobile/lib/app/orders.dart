/// Sentence building: every order of a sentence's pieces that says the same (content audit, 29 Dec 2026). The pieces are
/// what the learner can move, so the rules work on them:
///   今天我不太舒服 = 我今天不太舒服            a time, 其实, 可能, 虽然, 在很多方面 … before or after the person
///   我几乎每天都… = 我每天几乎都…              a time and an adverb beside each other
///   我去过两次北京 = 我去过北京两次            a place and how many times
///   您的邮件我收到了 = 我收到了您的邮件        what it is about first or last
///   我给您打电话 = 我打电话给您                给 + person before or after the action
///   机会有的是 = 有的是机会
library;

class Orders {
  static const _num = '[一二两三四五六七八九十]+';
  static const _time =
      '(?:今天|明天|昨天|前天|后天|今晚|昨晚|每天|每年|每周|周末|早上|上午|中午|下午|晚上|夜里|最近|平时|平常|以前|以后|去年|明年|今年|'
      '刚才|现在|小时候|年底|月底|后来|春天|夏天|秋天|冬天|暑假|寒假|'
      '(?:上|下|这|本)(?:个)?(?:周|月|星期|学期)(?:$_num|日|天|初|底)?|(?:上|下)次|(?:星期|周)[一二三四五六日天]|'
      '$_num(?:点|月|号|年)(?:半|钟|$_num分)?)';
  static const _say = '大概|恐怕|也许|可能|终于|忽然|突然|一般|通常|偶尔|好像|似乎|仿佛|说不定|果然|其实|当然'; // before the person too
  static const _adverb = '$_say|几乎|常常|经常|总是|往往'; // only after
  static const _tone =
      '$_say|有时候?|难道|到底|究竟|原来|本来|的确|确实|明明|事实上|实际上|毕竟|幸亏|虽然|如果|因为|要是|只要|既然|尽管|'
      '即使|即便|由于|假如|哪怕|就算|万一|一旦';
  static const _place = '在[^，在]{1,6}(?:上|里|中|下|外|边|面|家|店|室|楼|校|司|馆|园|京|海)|在家';
  static final _isTime = RegExp('^(?:$_time)+\$');
  static final _isAdverb = RegExp('^(?:$_adverb)\$');
  static final _isPlace = RegExp('^(?:$_place)\$');
  static final _isFree = RegExp('^(?:(?:$_time)+|$_tone|在[^，]{1,5}方面)\$');
  static final _isHow = RegExp(r'^(?:一个人|一起|[^，]{1,5}地)$');
  static final _hasTime = RegExp(_time);
  static final _who = RegExp(
    r'^(?:(?:我|你|他|她|它|您|咱)们?(?:哥哥|弟弟|姐姐|妹妹|爸爸|妈妈|奶奶|爷爷|父母|老师|公司|队|班)?|人|大家|(?![我你他她它您咱])[\u4e00-\u9fff]{2,5})$',
  );
  static final _pronoun = RegExp('^(?:[我你他她您咱]们?|大家)\$');
  static final _busy = RegExp(
    '[是有在很不没了就都也要会能可想去来看吃喝说做把被给让对从向跟和比到过着得地更最太真只还才又再将该别请找开准备学写买卖走坐听问回'
    '非常一直怎多偶仅特异定差取早由以全宣停复无上下班课睡住见心试长跑帮知参结离游迟阅换希放发喜签期健起坚]|的\$|^[这那每两一三].\$|.工作',
  );
  static final _inside = RegExp('^(?:里|中|外|边|上|内|的|原因)'); // what follows belongs to the noun before it
  static final _city = RegExp('^(?:北京|上海|西安|广州|杭州|雅加达|中国|印尼|长城)\$');
  static final _times = RegExp('^(?:好几|[一两三四五六])次\$');
  static final _about = RegExp(r'^(?:[这那][^把让使]{1,5}|(?:我|你|他|她|您|我们|今天)的[^把让使了]{1,4})$');
  static final _to = RegExp(r'^给(?:[我你他她您]们?|大家|老师|经理|客人|客户|妈妈|爸爸|朋友|同学)$');
  static final _sending = RegExp('^(?:打|发|写|买|寄|送|回)');
  static final _noTail = RegExp('[把被给对就吗呢吧都也很是别想]|次了\$|的\$');

  static bool _person(String s) => _who.hasMatch(s) && !_busy.hasMatch(s) && !_hasTime.hasMatch(s);

  /// two neighbours that may change places: [first] = they open the clause, [last] = they end the sentence
  static bool _swap(String x, String y, String next, {required bool first, required bool last}) {
    if (first && !_inside.hasMatch(next) && (_isFree.hasMatch(x) && _person(y) || _isFree.hasMatch(y) && _person(x))) return true;
    if (_isTime.hasMatch(x) && _isAdverb.hasMatch(y) || _isAdverb.hasMatch(x) && _isTime.hasMatch(y)) return true;
    if (_isPlace.hasMatch(x) && _isHow.hasMatch(y) || _isHow.hasMatch(x) && _isPlace.hasMatch(y)) return true;
    if (_city.hasMatch(x) && _times.hasMatch(y) || _times.hasMatch(x) && _city.hasMatch(y)) return true;
    if (!last) return false;
    if (_to.hasMatch(x) && _sending.hasMatch(y) || _sending.hasMatch(x) && _to.hasMatch(y)) return true;
    if (first && (x == '有的是' && y.length < 5 || y == '有的是')) return true;
    return false;
  }

  /// 您的邮件 | 我收到了 → 我收到了 | 您的邮件: [x] is what it is about, [y] starts with who
  static bool _aboutLast(List<String> x, List<String> y) {
    if (y.join() == '谁都知道' || y.join() == '谁都不会') return x.first.startsWith(RegExp('[这那]'));
    if (y.length < 2 || !_about.hasMatch(x.join()) || _hasTime.hasMatch(x.join()) || !_pronoun.hasMatch(y.first)) return false;
    final act = y.skip(1).join();
    return act.length > 1 && !_noTail.hasMatch(act) && RegExp('[了过不没]').hasMatch(act);
  }

  static Iterable<List<String>> _near(List<String> o) sync* {
    var from = 0; // where the clause starts
    for (var i = 0; i < o.length; i++) {
      if (!o[i].endsWith('，') && i < o.length - 1) continue;
      final to = i + 1, end = to == o.length;
      for (var s = from; s < to; s++) {
        final first = s == from || s == from + 1 && RegExp('^(?:$_tone)\$').hasMatch(o[from]);
        for (var a = s + 1; a < to; a++) {
          for (var b = a + 1; b <= to; b++) {
            final x = o.sublist(s, a), y = o.sublist(a, b);
            if (y.last.endsWith('，')) continue;
            final last = b == to && end;
            if (_swap(x.join(), y.join(), b < to ? o[b] : '', first: first, last: last) ||
                last && s == from && (_aboutLast(x, y) || _aboutLast(y, x))) {
              yield [...o.take(s), ...y, ...x, ...o.skip(b)];
            }
          }
        }
      }
      from = to;
    }
  }

  /// every order of [right] that says the same, as text, [right] itself among them
  static Set<String> of(List<String> right) {
    final out = {right.join()};
    var edge = [right];
    for (var step = 0; step < 2; step++) {
      edge = [for (final o in edge) for (final n in _near(o)) if (out.add(n.join())) n];
    }
    return out;
  }

  /// the shuffled [parts] put back into the order that reads [want], or null when they do not make it
  static List<String>? inOrder(List<String> parts, String want) {
    if (parts.isEmpty) return want.isEmpty ? const [] : null;
    for (var i = 0; i < parts.length; i++) {
      if (!want.startsWith(parts[i])) continue;
      final rest = inOrder([...parts.take(i), ...parts.skip(i + 1)], want.substring(parts[i].length));
      if (rest != null) return [parts[i], ...rest];
    }
    return null;
  }

  static bool ok(List<String> right, List<String> got) => got.isNotEmpty && of(right).contains(got.join());
}
