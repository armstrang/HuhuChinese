/// A client who reasons: what the learner said (frames from TalkNlu) changes what the client still needs, how the
/// client feels and how much patience is left, and the client's next line follows from that, never from a fixed
/// script. The client wants an explanation, an arrival by the deadline, and something for the trouble
/// (a discount of at least [Scenario.minPct], or another compensation). Apologies affect rapport and coaching. Being rude (blaming
/// others, refusing) costs mood; apologizing, understanding and politeness win it back. Every run ends: well, fair,
/// or with the client gone.
library;

import 'dart:math';

import 'billing.dart';
import 'practice.dart' show PracticeGoal;
import 'clauses.dart';
import 'compensation.dart';
import 'delivery.dart';
import 'dialog_i18n.dart';
import 'nlu.dart';

final _daysRe = RegExp(r'^(\d+)_days$');

/// days from "today" (the scenario's day) for each `when` the engine reads
int? daysOf(String? when, {int today = 1}) {
  if (when == null) return null;
  const week = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
  switch (when) {
    case 'today':
      return 0;
    case 'tomorrow':
      return 1;
    case 'dayafter':
      return 2;
  }
  final w = week.indexOf(when);
  if (w >= 0) return (w - today + 7) % 7;
  final m = _daysRe.firstMatch(when);
  return m == null ? null : int.parse(m[1]!);
}

class Line {
  final String zh, id;
  const Line(this.zh, this.id);
}

class Scenario {
  final String id, title, client;

  /// today's weekday (0 Monday) and the day the goods must be there (days from today)
  final int today, deadline;
  final String deadlineZh, deadlineId;

  /// the smallest discount (percent) the client takes
  final int minPct;
  final int patience;
  final PracticeGoal? practice;
  final bool requiresReplacement;
  final int? overchargeCents, correctInvoiceCents;
  bool get requiresBilling => overchargeCents != null;

  /// what the client says, by situation; {d} = the deadline, {p} = the discount offered, {m} = the minimum
  final Map<String, List<Line>> lines;
  const Scenario({
    required this.id,
    required this.title,
    required this.client,
    required this.today,
    required this.deadline,
    required this.deadlineZh,
    required this.deadlineId,
    required this.minPct,
    required this.patience,
    this.practice,
    this.requiresReplacement = false,
    this.overchargeCents,
    this.correctInvoiceCents,
    required this.lines,
  }) : assert((overchargeCents == null) == (correctInvoiceCents == null));
}

/// what the client still wants
enum Need { reason, replacement, delivery, compensation, refund, invoice, close }

class Turn {
  final String said;
  final List<Frame> frames;
  final Line reply;
  final String situation;
  final int mood;
  Turn(this.said, this.frames, this.reply, this.situation, this.mood);
}

class ClientState {
  int mood = 0, patience, turns = 0, refusals = 0, denials = 0;
  bool apology = false, reason = false, delivery = false, compensation = false, closed = false;
  bool askedWhen = false, gaveUpCompensation = false;
  int? offeredDays, offeredPct;
  int? dispatchDays;
  bool otherCompensation = false;
  bool? replacementChoice;
  bool get replacement => replacementChoice == true;
  bool invoiceCorrected = false;
  int? refundCents;
  bool answeredDeadline = false, answeredOrder = false;
  String? end; // good, fair, lost
  final Set<String> heard = {};
  ClientState(this.patience);
}

class TalkDialog {
  final Scenario sc;
  final ClientState st;
  final Random _rnd;
  final List<Turn> turns = [];
  final bool forwardOnly;
  final String lang;
  final Set<String> _asked = {};
  TalkDialog(this.sc, {int seed = 1, this.forwardOnly = false, this.lang = 'id'})
      : st = ClientState(sc.patience),
        _rnd = Random(seed);

  bool get over => st.end != null;

  Line _say(String situation) {
    final l = sc.lines[situation]!;
    return _formatLine(l[_rnd.nextInt(l.length)]);
  }

  static String _zhe(int pct) {
    const n = '零一二三四五六七八九';
    final paid = (100 - pct).clamp(1, 99);
    if (paid % 10 == 0) return '${n[paid ~/ 10]}折';
    return '${n[paid ~/ 10]}${n[paid % 10]}折';
  }

  /// the client's opening line
  Line open() {
    final line = sc.practice?.prompt ?? _say('open');
    _asked.add(line.zh);
    return line;
  }

  static final _practicePolite = RegExp(r'没有问题|没问题|没关系|不用谢|不好意思|不客气');
  static final _practiceNeg = RegExp(r'不能|没法|没办法|无法|不可以|不会|不行|不打算|不接受|不同意|没有|无货|还没|尚未|只能考虑|待确认|不了|做不到|办不到|来不及');
  static final _practiceAskOpen = RegExp(r'^(?:请问|能否|能不能|是否|可不可以|可否|要不要)');
  static final _practiceAskEnd = RegExp(r'(?:吗|么|呢)[啊呀吧]?$');
  static final _practiceGivenUp = RegExp(r'^(?:我们|我)?(?:本来|原本|本想|原来打算|原打算|原先|之前想|本打算)');
  static final _practiceTakenBack = RegExp(r'(?:现在|又|已经)?(?:不行了|取消了|算了|作废|不算了|改不了了)$');
  static final _practiceHedge = RegExp(r'太(?:远|长|短|低|高|贵|少|多|晚|早|紧|急)|有点难|很难|难以|尽量|争取|还在(?:核实|确认|查|商量|考虑)|'
      r'再说|看看(?:能不能|再说)|再看看|考虑(?:一下|考虑)?$|要考虑|没空|休息|不在|要先|得先|先要');
  static final _practiceInstead = RegExp(r'只能|只接受|只有|最多|顶多|而是');
  static final _practiceModelSpace = RegExp(r'([A-Za-zａ-ｚＡ-Ｚ])\s+型');
  static final _practiceZheDot = RegExp(r'([零一二三四五六七八九])点([一二三四五六七八九])折');
  static final _practicePoliteCue = RegExp(r'您|请|谢谢');
  static final _shortColorConfirm = RegExp(r'^(?:是|对|可以|换|就用)?(?:蓝|红|黑|白)(?:色(?:款|的)?|款|的|版)(?:没问题|可以)?$');
  static final _dialogPolite = RegExp(r'您|请|麻烦|贵公司|不好意思|谢谢|感谢');

  static final _money = RegExp(
    r'([0-9零〇一二两三四五六七八九十百千万]+)(?:[点.．]([0-9零〇一二三四五六七八九]+))?\s*(?:元|块钱|块(?!儿))'
    r'(?:\s*([0-9零〇一二两三四五六七八九])(?:角|毛))?'
    r'(?:\s*[0零〇]?([0-9零〇一二两三四五六七八九])分|\s*(半|[0-9零〇一二两三四五六七八九])(?=$|[，。！？,.!?、\s的了整钱]))?',
  );
  static final _correction = RegExp(r'说错(?:了)?|更正(?:一下)?|不对(?!劲)|改口|应该是|准确地说|而是(?=[0-9零〇一二两三四五六七八九十百千万])');
  // Explicit revised quantity, including transcripts without punctuation.
  static final _revision = RegExp(
    r'(?:实际(?:上)?只(?:有|剩)|现在只有|(?:现在)?只剩(?:下)?|改成|改为|最终(?:确认|只能(?:提供|供应)?)|'
    r'不是[0-9零〇一二两三四五六七八九十百千万]+(?:箱|件|元|天|年)[，,]?是)'
    r'(?=[0-9零〇一二两三四五六七八九十百千万])',
  );
  // 或者/或 and 二选一 offer a choice whenever two amounts are named. 还是 is a choice only between two amounts
  // (二十箱还是三十箱); otherwise it means "still" (还是老样子, 批发价还是每件二十元: QA M6, 14 Dec 2026).
  static final _choice = RegExp(r'或者?|二选一');
  static final _sharedUnitChoice = RegExp(
    r'[0-9零〇一二两三四五六七八九十百千万]\s*(?:或者?|还是)\s*[0-9零〇一二两三四五六七八九十百千万]',
  );
  // QA retest 15 Dec: the second amount must carry a unit of the same kind (or none, at the end of the clause), so
  // 二十箱有现货，发货时间还是三天 (箱 … 还是 … 天) stays "still"; [_sameMoney] reads 块/块钱 as 元 first.
  // Round 4 (R3-2): counters of one kind are one unit (二十件还是三十个 is a choice), and so are lengths of time
  // (一年还是六个月); [_haishiChoice] compares the two kinds.
  // Round 5 (QA R4-2): 还是 must come right after the first amount (a pause or 呢 may stand between), so
  // 保修一年，交货还是三十天 ("delivery is still thirty days") stays "still". R4-3: an about-amount (三十多箱, 二十来件,
  // 十几天) counts on either side.
  static final _haishiBetween = RegExp(
    r'[0-9零〇一二两三四五六七八九十百千万]\s*[多来余几]?\s*(箱|件|元|年|天|折|[%％]|个|台|吨|周|月|号|套|包|盒|双|只|份)'
    r'\s*(?:呢|吗|啊|的)?\s*[，,、]?\s*还是'
    r'[^。；;！!]{0,12}?[0-9零〇一二两三四五六七八九十百千万]\s*[多来余几]?\s*(?:个(?=月))?'
    r'(箱|件|元|年|天|折|[%％]|个|台|吨|周|月|号|套|包|盒|双|只|份|(?=$|[，。！？,.!?；;]))',
  );
  static const _unitKind = {
    '箱': 'n', '件': 'n', '个': 'n', '台': 'n', '套': 'n', '包': 'n', '盒': 'n', '双': 'n', '只': 'n', '份': 'n',
    '元': 'money', '吨': 'weight', '折': 'off', '%': 'off', '％': 'off',
    '年': 'time', '月': 'time', '周': 'time', '天': 'time', '号': 'time',
  };
  static bool _haishiChoice(String norm) {
    final s = norm.replaceAll(_sameMoney, '元');
    // every first amount is tried, also one inside a pair of different kinds (二十箱有现货，一年还是六个月)
    for (var i = 0; i < s.length;) {
      final m = _haishiBetween.allMatches(s, i).firstOrNull;
      if (m == null) return false;
      final b = m[2]!;
      if (b.isEmpty || _unitKind[b] == _unitKind[m[1]!]) return true;
      i = m.start + 1;
    }
    return false;
  }
  static final _sameMoney = RegExp(r'块钱|块(?!儿)');
  // 一块 without 儿 often means "together" (我们一块去仓库, 一块商量) or "this part" (这一块): not one yuan
  static final _yikuaiTogether = RegExp(
    r'(?<![0-9零〇一二两三四五六七八九十百千万点.．按以])一块(?=去|走|来|吃|做|干|看|商量|讨论|聊|谈|过|回|出发|准备|处理|安排|送|把|'
    r'开会|参加|工作|跟|和|找|住|坐|学|帮|核对|确认|检查|签|算|定)|(?<=[这那哪])一块(?![钱0-9零〇一二两三四五六七八九十])',
  );
  static final _deniedNumber = RegExp(r'不是(?=[0-9零〇一二两三四五六七八九十百千万])');
  static final _nonzero = RegExp('[^0零〇]');

  // Keep the complete price together through clause splitting. Never
  // match the suffix of a decimal or discard jiao and fen.
  static String _price(Match m) {
    final whole = m[1]!;
    final decimal = m[2];
    // 二十块五 = 20.50, 二十块五毛二 = 20.52, 二十元零五分 = 20.05.
    // The boundary avoids treating the 一 in 二十元一件 as change.
    final tail = m[5] == '半' ? '5' : m[5];
    final jiao = TalkNlu.readNumber(m[3] ?? tail ?? '0')?.toInt() ?? 0;
    final fen = TalkNlu.readNumber(m[4] ?? (m[3] != null ? tail : null) ?? '0')?.toInt() ?? 0;
    if (decimal != null && _nonzero.hasMatch(decimal)) return '$whole点$decimal元';
    if (jiao + fen > 0) return '$whole点$jiao$fen元';
    return '$whole元';
  }

  /// the practice reading's normalised text, for tests
  static String debugNormalize(String text) => _normalizePractice(text);

  /// whether 还是 between two amounts reads as a choice, for tests
  static bool debugHaishiChoice(String text) => _haishiChoice(_normalizePractice(text));

  static String _normalizePractice(String text) {
    var s = TalkNlu.repair(text, protectAmounts: true)
        .replaceAll('礼拜', '星期')
        .replaceAllMapped(_practiceModelSpace, (m) {
          final cu = m[1]!.codeUnitAt(0);
          final ch = cu >= 0xFF21 && cu <= 0xFF3A
              ? String.fromCharCode(cu - 0xFEE0)
              : cu >= 0xFF41 && cu <= 0xFF5A
                  ? String.fromCharCode(cu - 0xFEE0)
                  : m[1]!;
          return '$ch型';
        })
        .replaceAllMapped(_practiceZheDot, (m) {
          final a = TalkNlu.readNumber(m[1]!);
          final b = TalkNlu.readNumber(m[2]!);
          return a != null && b != null ? '${a.toInt()}.${b.toInt()}折' : m[0]!;
        });
    // Fullwidth ASCII letters (e.g. Ａ型 / ａ型)
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final cu = s.codeUnitAt(i);
      if (cu >= 0xFF10 && cu <= 0xFF19 || cu >= 0xFF21 && cu <= 0xFF3A || cu >= 0xFF41 && cu <= 0xFF5A) {
        buf.writeCharCode(cu - 0xFEE0);
      } else {
        buf.writeCharCode(cu);
      }
    }
    return buf.toString().replaceAll(_yikuaiTogether, '一块儿').replaceAllMapped(_money, _price);
  }

  /// v14 step chips: which good steps a practice reply shows (the action asked for, its detail, a polite word);
  /// display only, the reply is still judged by [practiceAccepted]
  ({bool action, bool detail, bool polite}) practiceSteps(String text) {
    final goal = sc.practice!;
    final reading = _practiceReading(text);
    return (
      action: goal.action.hasMatch(reading.norm),
      detail: reading.firm.any(goal.detail.hasMatch),
      polite: _practicePoliteCue.hasMatch(text),
    );
  }

  // Recognition, feedback, scoring and reply consume the same reading.
  // Only remember the last utterance on this dialog, never another goal.
  ({String text, String norm, List<String> firm, bool accepted})? _lastPractice;

  ({String text, String norm, List<String> firm, bool accepted}) _practiceReading(String text) {
    final last = _lastPractice;
    if (last != null && last.text == text) return last;
    final norm = _normalizePractice(text);
    final firm = _practiceCommitments(norm);
    return _lastPractice = (text: text, norm: norm, firm: firm, accepted: _acceptPractice(norm, firm));
  }

  bool practiceAccepted(String text) => _practiceReading(text).accepted;

  bool _acceptPractice(String norm, List<String> firm) {
    final goal = sc.practice!;
    if (_sharedUnitChoice.hasMatch(norm) || _haishiChoice(norm) || (_choice.hasMatch(norm) && _amounts(norm).length > 1)) {
      return false;
    }
    bool does(String t) => goal.detail.hasMatch(t) && goal.action.hasMatch(t.replaceAll(goal.detail, '〇'));
    if (firm.any(does)) return true;
    // the detail in one clause and the action in another, only when nothing was turned down or offered instead
    // (一年太长，我们同意续签半年 / 南门仓库太远了，我们只能送到办公室)
    if (firm.length < 2 || firm.any(_practiceInstead.hasMatch)) return false;
    final whole = commitmentClauses(norm, firmOnly: true);
    return whole.length == firm.length && does(firm.join('，'));
  }

  /// the task's detail (the number, the model, the amount) in a firm clause that is not a question and not refused
  bool practiceDetailFirm(String text) {
    final goal = sc.practice!;
    return _practiceReading(text).firm.any(goal.detail.hasMatch);
  }

  /// 2.1 · BCT scoring honesty (an eval of every practice task found 17 % of wrong replies accepted): the clauses of a
  /// practice reply that commit to something. Not a question, also one asked across a comma (请问…，…吗？), not a
  /// condition or a quote, not refused (没办法 too), not a plan given up (本来想…), and none of the clauses before one
  /// that takes them back (…，但是现在不行了). The action must be said beside the detail, not only inside it
  /// (发货清单 holds 发货). A hedge or a complaint about the detail (太长, 有点难, 还在核实, 没空) commits to nothing.
  List<String> _practiceCommitments(String norm) {
    final goal = sc.practice!;
    Match? last;
    for (final marker in _correction.allMatches(norm)) {
      last = marker;
    }
    for (final marker in _revision.allMatches(norm)) {
      if (last != null && marker.start <= last.start) continue;
      final next = _amounts(norm.substring(marker.end)).firstOrNull;
      if (next == null || !_expectedAmounts.any((a) => a.$1 == next.$1)) continue;
      // A later delivery time, for instance, cannot replace a price.
      if (_amounts(norm.substring(0, marker.start)).any((a) => a.$1 == next.$1)) last = marker;
    }
    if (last != null) {
      final earlier = norm.substring(0, last.start);
      norm = norm.substring(last.end);
      // A correction can supply just the quantity. Carry the confirmed
      // action, never any part of the superseded amount.
      if (!goal.action.hasMatch(norm) && _amounts(norm).isNotEmpty) {
        for (final clause in commitmentClauses(earlier, firmOnly: true).reversed) {
          if (clause.q || clause.cond || _practiceAskEnd.hasMatch(clause.text) || quotedCommitment(clause.text) ||
              _practiceNeg.hasMatch(clause.text) || _practiceHedge.hasMatch(clause.text)) {
            continue;
          }
          final verb = goal.action.firstMatch(clause.text)?[0];
          if (verb != null && _amounts(clause.text).isNotEmpty) {
            if (_practiceAskEnd.hasMatch(norm.replaceFirst(RegExp(r'[，。,.!！?？]*$'), ''))) return const [];
            norm = norm.replaceFirst(RegExp(r'[，。,.!！]*$'), verb);
            break;
          }
        }
      }
    }
    final clauses = commitmentClauses(norm, firmOnly: true);
    if (clauses.isEmpty) return const [];
    if (_practiceAskOpen.hasMatch(clauses.first.text) &&
        (clauses.last.q || _practiceAskEnd.hasMatch(clauses.last.text))) {
      return const [];
    }
    final firm = <String>[];
    for (final c in clauses) {
      if (_practiceTakenBack.hasMatch(c.text)) {
        firm.clear();
        continue;
      }
      if (c.q || c.cond || _practiceAskEnd.hasMatch(c.text) || quotedCommitment(c.text) || _practiceGivenUp.hasMatch(c.text)) continue;
      final clean = c.text.replaceAll(_practicePolite, '');
      if (_deniedNumber.hasMatch(clean) || _practiceNeg.hasMatch(clean) || _practiceHedge.hasMatch(clean)) continue;
      firm.add(c.text);
    }
    return firm;
  }

  /// what the client needs next
  Need get next {
    if (sc.requiresBilling) {
      if (st.refundCents != sc.overchargeCents) return Need.refund;
      return st.invoiceCorrected ? Need.close : Need.invoice;
    }
    if (sc.requiresReplacement && !st.replacement) return Need.replacement;
    if (!sc.requiresReplacement && !st.reason) return Need.reason;
    if (!st.delivery) return Need.delivery;
    if (!sc.requiresReplacement && !st.compensation && !st.gaveUpCompensation) return Need.compensation;
    return Need.close;
  }

  static final _irrelevant = RegExp(r'学校|老师|同学|电影|球赛|食堂|图书馆|停车位|地铁|猫|咖啡|天气真不错');
  static final _uncommittedOffer = RegExp(r'只能.{0,4}(?:问|申请)|(?:还|现在|今天)?(?:不|没)(?:能|法|办法)(?:先|就|马上)?(?:答应|承诺|保证)|只.{0,6}考虑|可以考虑|只能考虑|先去问|要先.{0,4}(?:审批|请示)');
  static final _actualCompensation = RegExp(r'(?:我们|我方|这次|现在|今天|可以|愿意|同意|答应).{0,7}(?:给您|给你|给贵司|给贵公司|为您)(?:打|退|赔|减)|(?:打|给您|给你).{0,5}折|(?:费用|运费|差价|邮费).{0,4}(?:我们|我方)(?:来|先)?(?:承担|出|付)');
  static final _business = RegExp(r'订单|订货|货物|这批|商品|包裹|到货|补发|运费|赔偿|退款|物流|快递|交付|发货|送到|晚到|延误|贵公司|仓库|库存|海关|承运|折扣|收货');

  bool _unrelated(String text) => _irrelevant.hasMatch(text) && !_business.hasMatch(text);

  /// Keep courtesy and model-only offers from advancing the wrong business need.
  List<Frame> contextualFrames(String text, List<Frame> frames) {
    if (_unrelated(text)) return const [];
    if (!sc.requiresBilling && !sc.requiresReplacement) frames = composeCompensation(text, frames);
    if (!_uncommittedOffer.hasMatch(text)) return frames;
    final explicitOffer = TalkNlu.splitClauses(text).any(
        (c) => !c.cond && !c.q && !_uncommittedOffer.hasMatch(c.text) && _actualCompensation.hasMatch(c.text));
    if (explicitOffer) return frames;
    return frames.where((f) => f.key != 'discount+' && f.key != 'compensate+').toList();
  }

  DeliveryTerms _terms(String text, List<Frame> frames) {
    if (_unrelated(text) && frames.isEmpty) {
      return (dispatch: null, arrival: null, replacesArrival: false, needsDate: false);
    }
    const asksArrival = {'when', 'whenAgain', 'whichDay', 'tooLate', 'deadlineAnswer'};
    return deliveryTerms(text, frames,
        today: sc.today, deadline: sc.deadline, answeringArrival: asksArrival.contains(turns.lastOrNull?.situation));
  }

  static final _replacementAction = RegExp(r'换成|更换|换给|换货|改成|换[一蓝红黑白]|给您换|给你换|重新寄|重新发|补发|补寄|寄出');
  static final _color = RegExp(r'(蓝|红|黑|白)(?:色|款|的|版)');
  static final _noReplacement = RegExp(r'没货|没有库存|缺货|不能换|不换|没法换|无法换|换不了|不保证|不能确定');
  static final _otherSpeaker = RegExp(r'^(您|你|客户|买家|他说).{0,5}(说|问|想|要的是)');
  static final _unconfirmedItem = RegExp(r'要不要|能不能|是否|是不是|可以吗|可以考虑|申请一下');
  static final _historicItem = RegExp(r'^(原先|原来|本来|以前|刚才|之前)');
  static final _doubleNegativeItem = RegExp(r'不是不能换|并非不能换|不会不换');
  static final _confirmedReplacement = RegExp(r'(?:这就|马上|确定|肯定|一定|就).{0,5}(?:换|补发|补寄|重新发|重新寄)');

  /// This client needs the blue item. A color in a quote, a question, or a
  /// description of the original order does not offer a replacement.
  bool? _replacementOffer(String text) {
    if (!sc.requiresReplacement) return null;
    bool? offered;
    String? tentativeColor;
    for (final clause in commitmentClauses(TalkNlu.repair(text), firmOnly: true)) {
      final words = clause.text;
      if (clause.cond || clause.q || _otherSpeaker.hasMatch(words) || _unconfirmedItem.hasMatch(words) ||
          _historicItem.hasMatch(words) || quotedCommitment(words)) {
        continue;
      }
      final color = _color.allMatches(words).lastOrNull?.group(1);
      if (_doubleNegativeItem.hasMatch(words)) {
        tentativeColor = color;
        continue;
      }
      if (tentativeColor != null && _confirmedReplacement.hasMatch(words) && !_noReplacement.hasMatch(words)) {
        offered = (color ?? tentativeColor) == '蓝';
        tentativeColor = null;
      }
      if (color == null) continue;
      if (_noReplacement.hasMatch(words)) {
        if (color == '蓝') offered = false;
        continue;
      }
      final shortConfirmation = turns.lastOrNull?.situation == 'whichItem' && _shortColorConfirm.hasMatch(words);
      if (_replacementAction.hasMatch(words) || shortConfirmation) offered = color == '蓝';
    }
    return offered;
  }

  bool _asksReplacement(String text) => sc.requiresReplacement && commitmentClauses(TalkNlu.repair(text)).any(
        (c) => (c.q || _unconfirmedItem.hasMatch(c.text)) && _replacementAction.hasMatch(c.text) &&
            _color.hasMatch(c.text) && !quotedCommitment(c.text),
      );

  bool understandsReply(String text, List<Frame> frames) =>
      (sc.practice != null && text.trim().isNotEmpty) || frames.isNotEmpty || _billingTerms(text).hasContent || commitments(text, frames).isNotEmpty || _asksReplacement(text);

  BillingTerms _billingTerms(String text) {
    final amount = sc.overchargeCents;
    if (amount == null) return const BillingTerms();
    const asksRefund = {'whichRefund', 'wrongRefund'};
    return billingTerms(text, overcharged: amount, correctInvoice: sc.correctInvoiceCents!, promisedRefund: st.refundCents,
        answeringAmount: asksRefund.contains(turns.lastOrNull?.situation));
  }

  // Compare explicit quantities for the same action and unit only.
  static final _quantity = RegExp(
    r'(百分之)?([0-9零〇一二两三四五六七八九十百千万]{1,12}(?:[点.][零〇一二三四五六七八九0-9]{1,4})?)\s*(箱|件|元|年|天|折|[%％])?',
  );

  static Iterable<(String, num)> _amounts(String clause) sync* {
    for (final match in _quantity.allMatches(clause)) {
      final unit = match[1] == null ? match[3]?.replaceAll('％','%') : '%';
      if (unit == null) continue;
      final value = TalkNlu.readNumber(match[2]!);
      if (value == null || !value.isFinite) continue;
      yield (unit, unit == '折' && value > 10 ? value / 10 : value);
    }
  }

  late final _expectedAmounts = _amounts(_normalizePractice(sc.practice!.example.zh)).toList();

  bool _differentAmount(String clause) {
    final expected = _expectedAmounts;
    if (expected.isEmpty) return false;
    return _amounts(clause).any((v) => expected.any((e) => e.$1 == v.$1) && !expected.contains(v));
  }

  /// Comparable facts from one transcript. Missing values are left out so a
  /// truncated alternative does not veto a clear primary reading.
  Map<String, String> commitments(String text, List<Frame> recognized, {bool contextualized = false}) {
    if (sc.practice != null) {
      if (practiceAccepted(text)) return const {'practice': 'accepted'};
      // A different offer for this action is relevant even when the target
      // transcript ranks first. Silence and fragments contain no offer.
      final goal = sc.practice!;
      final clauses = _practiceReading(text).firm;
      if (clauses.any((s) => goal.action.hasMatch(s) && (goal.otherDetails.any((re) => re.hasMatch(s)) || _differentAmount(s)))) {
        return const {'practice': 'different'};
      }
      return const {};
    }
    final frames = contextualized ? recognized : contextualFrames(text, recognized);
    final transport = _terms(text, frames);
    final replacement = _replacementOffer(text);
    final bill = _billingTerms(text);
    final result = <String, String>{
      if (replacement != null) 'replacement': replacement ? 'blue' : 'unavailable',
      if (!sc.requiresBilling && transport.replacesArrival) 'arrival': '${transport.arrival ?? "withdrawn"}',
      if (!sc.requiresBilling && transport.dispatch != null) 'dispatch': '${transport.dispatch}',
      if (bill.corrected != null) 'invoice': '${bill.corrected}',
      if (bill.refund != null || bill.withdrawsRefund) 'refund': '${bill.refund ?? "withdrawn"}',
    };
    for (final f in frames) {
      if (f.act == 'discount') {
        if (f.pol == '-') {
          result['discount'] = 'no';
        } else if (f.pct != null) {
          result['discount'] = '${f.pct}';
        }
      }
      if (f.act == 'compensate' || f.act == 'deny_fault') result[f.act] = f.pol;
      if (f.act == 'acknowledge' && f.pol == '+') result['responsibility'] = 'accepted';
      if (f.act == 'deny_fault' && f.pol == '+') result['responsibility'] = 'denied';
      if (f.act == 'cause' && f.pol == '+' && f.reason != null) result['cause'] = f.reason!;
      if (!sc.requiresBilling && f.act == 'promise_time' && f.pol == '-' && !transport.replacesArrival) {
        result['arrival'] = 'withdrawn';
      }
    }
    return result;
  }

  /// A practice score for this reply using the current client need.
  /// The draft does not mutate conversation state or reward a recognizer confidence value.
  int turnScore(String text, List<Frame> recognized) {
    final goal = sc.practice;
    if (goal != null) {
      if (practiceAccepted(text)) return _practicePoliteCue.hasMatch(text) ? 10 : 8;
      // the task's detail said firmly in other words: close, and said so
      if (practiceDetailFirm(text)) return 6;
      return goal.action.hasMatch(_practiceReading(text).norm) ? 4 : (forwardOnly ? 0 : 1);
    }
    final frames = contextualFrames(text, recognized);
    final keys = frames.map((f) => f.key).toSet();
    if (sc.requiresBilling) return _billingScore(_billingTerms(text), keys);
    final transport = _terms(text, frames);
    final proposedItem = _replacementOffer(text);
    final badArrival = transport.arrival != null && transport.arrival! > sc.deadline;
    final timelyArrival = transport.arrival != null && !badArrival;
    final reason = keys.contains('cause+');
    final compensation = keys.contains('compensate+') ||
        frames.any((f) => f.key == 'discount+' && f.pct != null && f.pct! >= sc.minPct);
    final apologized = keys.contains('apologize+') || keys.contains('acknowledge+');
    final closing = keys.contains('thanks+') || keys.contains('closing+');
    final question = keys.contains('ask_deadline+') || keys.contains('ask_order+');
    final addressed = switch (next) {
      Need.reason => reason,
      Need.replacement => proposedItem == true,
      Need.delivery => timelyArrival,
      Need.compensation => compensation,
      Need.refund || Need.invoice => false,
      Need.close => closing,
    };
    final useful = [reason, proposedItem == true, timelyArrival, compensation, apologized, question].where((v) => v).length;
    if (badArrival || keys.contains('deny_fault+')) return useful > 0 ? 5 : 3;
    if (addressed) return min(10, 8 + max(0, useful - 1));
    if (timelyArrival || reason || compensation) return min(7, 5 + useful);
    if (transport.dispatch != null || transport.needsDate || question) return 5;
    if (apologized || closing) return 4;
    if (keys.contains('greet+')) return 2;
    return forwardOnly ? 0 : 1;
  }

  int _billingScore(BillingTerms bill, Set<String> keys) {
    final refund = bill.refund == sc.overchargeCents;
    final invoice = bill.corrected == true;
    final polite = keys.any(const {'apologize+', 'acknowledge+', 'thanks+', 'closing+'}.contains);
    if (keys.contains('deny_fault+')) return 2;
    if (refund && invoice) return polite ? 10 : 9;
    if (refund) return next == Need.refund ? 8 : 6;
    if (bill.refund != null) return invoice ? 5 : 3;
    if (invoice) return next == Need.invoice ? 8 : 6;
    if (bill.asksAmount || bill.asksInvoice || keys.contains('ask_order+')) return 5;
    return polite ? 4 : (forwardOnly ? 0 : 1);
  }

  static const _practiceOk = Line('好，我确认了，谢谢。', 'Baik, saya sudah mengonfirmasi. Terima kasih.');
  static const _practiceStop = Line('这次先到这里吧。', 'Kita cukupkan sampai di sini dulu.');
  static const _practiceHow = Line('请说明你们具体能怎么安排。', 'Tolong jelaskan rencana yang bisa kalian lakukan.');
  static const _practiceWhich = Line('有哪些细节是现在就能确认的？', 'Detail apa yang bisa kamu konfirmasi sekarang?');

  /// what the client can answer in a short task, after its own question
  static List<String> get practiceReplies => [_practiceOk.zh, _practiceStop.zh, _practiceHow.zh, _practiceWhich.zh];

  /// every line the client of [sc] can say, its blanks filled in: a discount that is too low is 1 to [Scenario.minPct]
  /// − 1 percent
  static Iterable<String> spokenBy(Scenario sc) sync* {
    for (final x in [...sc.lines.values.expand((l) => l), ..._forwardFallback, _wrapUpLine]) {
      if (sc.deadlineZh.isEmpty && x.zh.contains('{d}')) continue; // the bill's client has no day to name
      for (var pct = 1; pct < (x.zh.contains('{p}') ? sc.minPct : 2); pct++) {
        yield x.zh.replaceAll('{d}', sc.deadlineZh).replaceAll('{p}', _zhe(pct)).replaceAll('{m}', _zhe(sc.minPct));
      }
    }
  }

  /// one turn: [frames] are what the engine took as said (conf >= ok); [text] is what was heard
  Line reply(String text, List<Frame> frames) {
    final goal = sc.practice;
    if (goal != null) {
      if (over) return turns.last.reply;
      st.turns++;
      final passed = practiceAccepted(text);
      if (passed || st.turns >= sc.patience) st.end = passed ? 'good' : 'lost';
      final rawLine = passed
          ? _practiceOk
          : st.end != null
              ? _practiceStop
              : !forwardOnly
                  ? goal.prompt
                  : st.turns == 1
                      ? _practiceHow
                      : _practiceWhich;
      final line = identical(rawLine, goal.prompt) ? rawLine : _formatLine(rawLine);
      turns.add(Turn(text, frames, line, passed ? 'settled' : 'open', st.mood));
      return line;
    }
    if (over) return _say('bye');
    frames = contextualFrames(text, frames);
    st.turns++;
    final has = {for (final f in frames) f.key};
    st.heard.addAll(has);
    String situation;

    // mood
    final polite = _dialogPolite.allMatches(text).length;
    if (has.contains('apologize+') && !st.apology) st.mood += 1;
    if (has.contains('acknowledge+')) st.mood += 1;
    if (polite >= 2) st.mood += 1;
    if (has.contains('deny_fault+')) {
      st.mood -= 2;
      st.denials++;
    }
    if (has.contains('apologize-')) st.mood -= 2;
    st.mood = st.mood.clamp(-4, 3);

    // needs
    if (has.contains('apologize+') || (has.contains('acknowledge+') && st.turns > 1)) st.apology = true;
    if (sc.requiresBilling) return _replyBilling(text, frames, has);
    if (frames.any((f) => f.act == 'cause' && f.pol == '+')) st.reason = true;
    final item = _replacementOffer(text);
    if (item != null) {
      if (!item || (st.replacementChoice != null && st.replacementChoice != item)) {
        st.delivery = false;
        st.offeredDays = null;
        st.closed = false;
      }
      st.replacementChoice = item;
    }
    final delivery = _terms(text, frames);
    final itemQuestion = _asksReplacement(text);
    final hasContent = frames.isNotEmpty || item != null || itemQuestion || delivery.replacesArrival || delivery.dispatch != null;
    if (delivery.dispatch != null) st.dispatchDays = delivery.dispatch;
    if (delivery.replacesArrival && item != false) {
      st.offeredDays = delivery.arrival;
      st.delivery = delivery.arrival != null && delivery.arrival! <= sc.deadline;
      if (!st.delivery) st.closed = false;
    }
    final late = delivery.replacesArrival && delivery.arrival != null && !st.delivery;
    final noDay = delivery.needsDate && !st.delivery;
    var lowPct = false, pctUnknown = false;
    if (has.contains('discount-')) st.offeredPct = null;
    if (has.contains('compensate-')) st.otherCompensation = false;
    for (final f in frames.where((f) => f.pol == '+' && f.act == 'discount')) {
      if (f.pct == null) {
        pctUnknown = true;
      } else {
        st.offeredPct = f.pct;
        lowPct = f.pct! < sc.minPct;
      }
    }
    if (has.contains('compensate+')) st.otherCompensation = true;
    st.compensation = st.otherCompensation || (st.offeredPct ?? -1) >= sc.minPct;
    if (!sc.requiresReplacement && !st.compensation) st.closed = false;
    final refused = has.contains('refuse+') || has.contains('discount-') || has.contains('compensate-');
    if (refused && !st.compensation) {
      st.refusals++;
      st.mood -= 1;
    }
    final closing = has.contains('thanks+') || has.contains('closing+');

    // the end
    if (st.mood <= -3 || st.denials >= 2 || (!hasContent && st.patience <= 1)) {
      st.end = 'lost';
      return _record(text, frames, 'lost');
    }
    if (st.turns >= 12) {
      st.end = st.delivery && (!sc.requiresReplacement || st.replacement) ? 'fair' : 'lost';
      return _record(text, frames, st.end == 'fair' ? 'fair' : 'lost');
    }
    if (!hasContent) {
      st.patience--;
      return _record(text, frames, 'unclear');
    }

    if (has.contains('deny_fault+')) {
      situation = 'deny';
    } else if (refused && !sc.requiresReplacement && !st.compensation && st.delivery) {
      if (st.refusals >= 2) {
        st.gaveUpCompensation = true;
        st.mood -= 1;
        situation = st.mood <= -2 ? 'lost' : 'grudge';
        if (situation == 'lost') st.end = 'lost';
      } else {
        situation = 'pushComp';
      }
    } else if (late && (!sc.requiresReplacement || st.replacement)) {
      st.patience--;
      situation = 'tooLate';
    } else if (has.contains('ask_order+') && !st.answeredOrder && sc.lines.containsKey('orderAnswer')) {
      st.answeredOrder = true;
      situation = 'orderAnswer';
    } else if (has.contains('ask_deadline+') && !st.delivery && !st.answeredDeadline) {
      st.answeredDeadline = true;
      st.askedWhen = true;
      situation = sc.lines.containsKey('deadlineAnswer') ? 'deadlineAnswer' : 'when';
    } else if (noDay && (!sc.requiresReplacement || st.replacement)) {
      st.askedWhen = true;
      situation = 'whichDay';
    } else if (lowPct && !sc.requiresReplacement && !st.compensation) {
      situation = 'lowPct';
    } else if (pctUnknown && !sc.requiresReplacement && !st.compensation) {
      situation = 'howMuch';
    } else {
      switch (next) {
        case Need.reason:
          situation = st.apology || !sc.lines.containsKey('whyDirect') ? 'why' : 'whyDirect';
        case Need.replacement:
          situation = 'whichItem';
        case Need.delivery:
          situation = st.askedWhen ? 'whenAgain' : 'when';
          st.askedWhen = true;
        case Need.compensation:
          situation = st.mood >= 2 ? 'compSoft' : 'comp';
        case Need.refund || Need.invoice:
          throw StateError('Billing needs a billing reply');
        case Need.close:
          if (closing || st.closed) {
            st.end = st.mood >= 1 ? 'good' : 'fair';
            situation = st.end == 'good' ? 'byeGood' : 'byeFair';
          } else {
            st.closed = true;
            situation = 'settled';
          }
      }
    }
    if (situation == 'settled' && closing) {
      st.end = st.mood >= 1 ? 'good' : 'fair';
      situation = st.end == 'good' ? 'byeGood' : 'byeFair';
    }
    if (st.patience <= 0 && st.end == null) {
      st.end = 'lost';
      situation = 'lost';
    }
    return _record(text, frames, situation);
  }

  Line _replyBilling(String text, List<Frame> frames, Set<String> has) {
    final bill = _billingTerms(text);
    if (bill.corrected != null) st.invoiceCorrected = bill.corrected!;
    if (bill.refund != null || bill.withdrawsRefund) st.refundCents = bill.refund;
    if (next != Need.close) st.closed = false;

    final String situation;
    if (st.mood <= -3 || st.denials >= 2 || (st.turns >= 12 && next != Need.close)) {
      st.end = 'lost';
      situation = 'lost';
    } else if (next == Need.close && (st.closed || _billingFarewell.hasMatch(TalkNlu.repair(text)) || st.turns >= 12)) {
      st.end = st.mood >= 1 ? 'good' : 'fair';
      situation = st.end == 'good' ? 'byeGood' : 'byeFair';
    } else if (next == Need.close) {
      st.closed = true;
      situation = 'settled';
    } else if (has.contains('deny_fault+')) {
      situation = 'deny';
    } else if (bill.asksAmount) {
      situation = 'amountAnswer';
    } else if (bill.asksInvoice || has.contains('ask_order+')) {
      situation = 'invoiceAnswer';
    } else if (next == Need.invoice) {
      situation = 'correctInvoice';
    } else if (st.refundCents != null) {
      situation = 'wrongRefund';
    } else {
      situation = 'whichRefund';
    }
    return _record(text, frames, situation);
  }

  static final _billingFarewell = RegExp(r'谢谢|感谢|再见|拜拜|期待.{0,5}合作');

  Line _formatLine(Line x) {
    final localized = dialogLineForLang(x.zh, x.id, lang);
    final deadline = deadlineForLang(sc.deadlineZh, sc.deadlineId, lang);
    String f(String s, bool zh) {
      var out = s;
      if (out.contains('{d}')) out = out.replaceAll('{d}', zh ? sc.deadlineZh : deadline);
      if (out.contains('{p}')) {
        out = out.replaceAll('{p}', st.offeredPct == null ? '' : (zh ? _zhe(st.offeredPct!) : '${st.offeredPct}%'));
      }
      if (out.contains('{m}') && sc.minPct > 0) {
        out = out.replaceAll('{m}', zh ? _zhe(sc.minPct) : '${sc.minPct}%');
      }
      return out;
    }
    return Line(f(x.zh, true), f(localized, false));
  }

  static const _forwardFallback = <Line>[
    Line('请直接告诉我你们具体打算怎么处理。', 'Tolong jelaskan langsung bagaimana kalian akan menanganinya.'),
    Line('我需要明确的答复，请说明具体安排。', 'Saya butuh jawaban yang jelas, tolong sebutkan rencana pastinya.'),
  ];

  static const _wrapUpLine = Line('谢谢，今天先谈到这里。', 'Terima kasih, kita cukupkan pembicaraan hari ini.');

  Line _record(String text, List<Frame> frames, String situation) {
    var l = _say(situation);
    if (forwardOnly && st.end == null) {
      if (st.turns >= sc.patience) {
        st.end = 'lost';
        situation = 'lost';
        l = _formatLine(_wrapUpLine);
      } else if (!_asked.add(l.zh)) {
        // First try another unseen variant of the same situation so repeated unclear/tooLate/lowPct stays coherent.
        var found = false;
        for (final variant in sc.lines[situation] ?? const <Line>[]) {
          final cand = _formatLine(variant);
          if (_asked.add(cand.zh)) {
            l = cand;
            found = true;
            break;
          }
        }
        // Then try coherent follow-ups for what is actually still needed (never jump to 'settled' or claim '明白了').
        if (!found) {
          final followUps = sc.requiresBilling
              ? <String>['whichRefund', 'amountAnswer', 'invoiceAnswer', if (st.refundCents == sc.overchargeCents) 'correctInvoice']
              : sc.requiresReplacement
                  ? <String>['whichItem', 'orderAnswer', if (st.replacement) 'whichDay']
                  : <String>['whyDirect', 'whichDay', 'whenAgain', if (st.delivery) 'comp'];
          for (final key in followUps) {
            for (final variant in sc.lines[key] ?? const <Line>[]) {
              final cand = _formatLine(variant);
              if (!_asked.add(cand.zh)) continue;
              l = cand;
              situation = key;
              found = true;
              break;
            }
            if (found) break;
          }
        }
        if (!found) {
          for (final extra in _forwardFallback) {
            if (_asked.add(extra.zh)) {
              l = _formatLine(extra);
              found = true;
              break;
            }
          }
        }
        if (!found) {
          st.end = 'lost';
          situation = 'lost';
          l = _formatLine(_wrapUpLine);
        }
      }
    }
    turns.add(Turn(text, frames, l, situation, st.mood));
    return l;
  }
}

/// the late delivery: Mr Wang ordered a batch three days ago; he needs it by Friday (today is Tuesday)
const lateDelivery = Scenario(
  id: 'late',
  title: 'Pengiriman terlambat',
  client: 'Pak Wang, pembeli',
  today: 1,
  deadline: 3,
  deadlineZh: '星期五',
  deadlineId: 'Jumat',
  minPct: 10,
  patience: 5,
  lines: {
    'open': [
      Line('喂，你好。我订的货已经晚了三天，到底是怎么回事？', 'Halo. Pesanan saya sudah terlambat tiga hari, sebenarnya ada apa?'),
      Line('你好，我是王先生。我们的货怎么还没到？已经晚了三天了。', 'Halo, saya Pak Wang. Kenapa barang kami belum sampai? Sudah terlambat tiga hari.'),
    ],
    'wantSorry': [
      Line('你先别解释。货晚了三天，你们连一句道歉都没有吗？', 'Jangan menjelaskan dulu. Barang terlambat tiga hari, kalian tidak minta maaf sama sekali?'),
      Line('我现在很生气。你们至少应该先道个歉吧？', 'Saya sangat kesal. Setidaknya kalian minta maaf dulu, kan?'),
    ],
    'wantSorry2': [
      Line('我已经说了，你们到现在还没道歉。', 'Saya sudah bilang, sampai sekarang kalian belum minta maaf.'),
      Line('说了半天，一句对不起都没有？', 'Sudah bicara panjang, tidak ada satu pun permintaan maaf?'),
    ],
    'whyDirect': [
      Line('我先想弄清楚，货为什么会晚？', 'Saya ingin tahu dulu kenapa barangnya terlambat.'),
      Line('订单是在哪一步耽误的？', 'Di tahap mana pesanan ini tertunda?'),
    ],
    'why': [
      Line('好吧。那到底是什么原因晚了？', 'Baiklah. Sebenarnya apa penyebab terlambatnya?'),
      Line('道歉我收到了。可是为什么会晚这么久？', 'Permintaan maafnya saya terima. Tapi kenapa bisa terlambat selama ini?'),
    ],
    'when': [
      Line('明白了。那你们什么时候能送到？我{d}之前一定要用。', 'Saya mengerti. Lalu kapan kalian bisa mengirimnya? Saya harus memakainya sebelum {d}.'),
      Line('原因我知道了。现在最重要的是，货什么时候到？我{d}就要用。', 'Penyebabnya sudah saya tahu. Yang penting sekarang, kapan barangnya tiba? Saya butuh hari {d}.'),
    ],
    'orderAnswer': [
      Line('订单号是XC-2048。麻烦您帮我查一下。', 'Nomor pesanan XC-2048. Tolong cek pesanannya.'),
    ],
    'deadlineAnswer': [
      Line('我{d}要用。最晚{d}得送到。你能确认到货时间吗？', 'Saya perlu barangnya hari {d}. Paling lambat harus tiba hari itu. Bisa pastikan kapan sampai?'),
    ],
    'whenAgain': [
      Line('你还是没告诉我哪天能到。', 'Kamu masih belum bilang hari apa barangnya tiba.'),
    ],
    'whichDay': [
      Line('具体哪天能到？我{d}之前必须收到。', 'Tepatnya hari apa tiba? Saya harus menerimanya sebelum {d}.'),
      Line('你说会送，那是哪一天？', 'Katamu akan dikirim, itu hari apa?'),
    ],
    'tooLate': [
      Line('那太晚了。我{d}就要用，能不能快一点？', 'Itu terlalu lambat. Saya butuh hari {d}, bisa lebih cepat?'),
      Line('不行，{d}之后我就用不上了。你们得想想办法。', 'Tidak bisa, setelah {d} barangnya sudah tidak berguna. Kalian harus cari cara.'),
    ],
    'comp': [
      Line('时间可以。可是这次耽误了我们的生产，你们打算怎么补偿？', 'Waktunya bisa. Tapi ini mengganggu produksi kami, bagaimana kalian akan memberi kompensasi?'),
      Line('好，那就这么送。不过晚了这么久，总得给点补偿吧？', 'Baik, kirim begitu saja. Tapi terlambat selama ini, harus ada kompensasi, kan?'),
    ],
    'compSoft': [
      Line('你们的态度我很满意。不过价格上能不能表示一下？', 'Saya puas dengan sikap kalian. Tapi bisakah ada sedikit keringanan harga?'),
    ],
    'howMuch': [
      Line('优惠是多少？打几折？', 'Diskonnya berapa? Berapa persen?'),
    ],
    'lowPct': [
      Line('{p}太少了，至少{m}吧。', '{p} terlalu sedikit, paling tidak {m}.'),
      Line('{p}？这次的损失可不止这些。{m}怎么样？', '{p}? Kerugian kali ini jauh lebih besar. Bagaimana kalau {m}?'),
    ],
    'pushComp': [
      Line('一点补偿都没有？你们这样我很难跟老板交代。', 'Tidak ada kompensasi sama sekali? Kalau begini saya sulit menjelaskan ke atasan.'),
    ],
    'grudge': [
      Line('好吧，这次就算了。希望下次别再这样。', 'Baiklah, kali ini sudahlah. Semoga lain kali tidak begini lagi.'),
    ],
    'deny': [
      Line('我不管是谁的问题，我只要我的货。', 'Saya tidak peduli salah siapa, saya hanya mau barang saya.'),
      Line('推来推去有什么用？你们是卖方，你们负责。', 'Saling lempar tanggung jawab untuk apa? Kalian penjualnya, kalian yang bertanggung jawab.'),
    ],
    'settled': [
      Line('好，那就按你说的办。', 'Baik, kita lakukan seperti katamu.'),
      Line('行，这样我可以接受。', 'Oke, kalau begini saya bisa terima.'),
    ],
    'byeGood': [
      Line('谢谢你，处理得很好。我们以后继续合作。', 'Terima kasih, penanganannya bagus. Kita lanjutkan kerja sama.'),
      Line('好的，辛苦了。再见。', 'Baik, terima kasih atas kerja kerasnya. Sampai jumpa.'),
    ],
    'byeFair': [
      Line('好吧，先这样。再见。', 'Baiklah, sampai di sini dulu. Sampai jumpa.'),
    ],
    'unclear': [
      Line('不好意思，我没听清楚，请你再说一遍。', 'Maaf, saya kurang jelas, tolong ulangi.'),
      Line('你说什么？我没明白。', 'Kamu bilang apa? Saya tidak mengerti.'),
    ],
    'lost': [
      Line('算了，我直接找你们经理。', 'Sudahlah, saya langsung bicara dengan manajer kalian.'),
      Line('这样的话，我们以后就不合作了。', 'Kalau begini, kami tidak akan bekerja sama lagi.'),
    ],
    'fair': [
      Line('好吧，先这样吧。', 'Baiklah, begitu saja dulu.'),
    ],
    'bye': [
      Line('再见。', 'Sampai jumpa.'),
    ],
  },
);


/// A replacement request tests the promised item and arrival time instead of
/// making a discount or an apology sufficient to settle the transaction.
final wrongBatch = Scenario(
  id: 'wrongBatch',
  title: 'Barang salah',
  client: 'Bu Chen',
  today: 1,
  deadline: 2,
  deadlineZh: '星期四',
  deadlineId: 'Kamis',
  minPct: 10,
  patience: 6,
  requiresReplacement: true,
  lines: {
    ...lateDelivery.lines,
    'open': [
      const Line('我是陈女士。我们订的是蓝色款，可收到的是红色款。{d}就要用，能给我们换吗？',
          'Saya Bu Chen. Kami pesan yang biru, tapi yang datang merah. Barangnya dibutuhkan hari {d}. Bisa diganti?'),
    ],
    'whichItem': [
      const Line('我还是需要蓝色款。你能确认会换成蓝色的吗？', 'Saya tetap perlu yang biru. Bisa pastikan barangnya diganti dengan yang biru?'),
      const Line('先确认一下，换来的会是我们订的蓝色款吗？', 'Pastikan dulu, apakah penggantinya warna biru sesuai pesanan?'),
    ],
    'orderAnswer': [
      const Line('订单编号是XC-3176。我们订的是蓝色款。', 'Nomor pesanannya XC-3176. Kami pesan yang biru.'),
    ],
    'when': [
      const Line('蓝色的可以。具体哪天能送到？我们{d}就要用。', 'Yang biru sesuai. Tepatnya kapan tiba? Kami perlu hari {d}.'),
    ],
    'settled': [
      const Line('好，你们换成蓝色款，按说好的日期送到就行。', 'Baik, ganti dengan yang biru dan kirim sampai pada tanggal yang disepakati.'),
    ],
  },
);

final invoiceMismatch = Scenario(
  id: 'invoice',
  title: 'Tagihan salah',
  client: 'Pak Lin, bagian keuangan',
  today: 1,
  deadline: 0,
  deadlineZh: '',
  deadlineId: '',
  minPct: 10,
  patience: 6,
  overchargeCents: 20000,
  correctInvoiceCents: 100000,
  lines: {
    ...lateDelivery.lines,
    'open': [
      const Line('你好，我是林先生。合同写的是一千元，你们却扣了一千二百元。发票金额也错了。请问怎么处理？',
          'Halo, saya Pak Lin. Kontraknya 1.000 yuan, tapi rekening kami didebit 1.200 yuan. Nominal fakturnya juga salah. Bisa dibantu?'),
    ],
    'amountAnswer': [
      const Line('两百元。我们付了一千二，合同金额是一千。', 'Selisihnya 200 yuan. Kami bayar 1.200, sementara kontraknya 1.000.'),
    ],
    'invoiceAnswer': [
      const Line('发票编号是XC-2816。这一笔已经扣款了。', 'Nomor fakturnya XC-2816. Pembayaran sudah terdebit.'),
    ],
    'whichRefund': [
      const Line('我们实际多付了钱。请确认会退多少。', 'Kami sudah kelebihan bayar. Tolong pastikan berapa yang akan dikembalikan.'),
      const Line('请把多扣的款退回。你能确认金额吗？', 'Tolong kembalikan kelebihannya. Bisa pastikan nominal pengembaliannya?'),
    ],
    'wrongRefund': [
      const Line('对不上。多扣的金额是两百元，请复核一下。', 'Nominalnya belum cocok. Kelebihan bayarnya 200 yuan, tolong cek lagi.'),
    ],
    'correctInvoice': [
      const Line('退款金额对了。发票上的金额也能改正吗？', 'Nominal pengembaliannya sudah benar. Bisa sekalian betulkan faktur yang salah?'),
    ],
    'deny': [
      const Line('我只想把账对上。请核对合同、扣款和发票。', 'Saya hanya ingin angkanya cocok. Tolong cek kontrak, pembayaran, dan faktur.'),
    ],
    'settled': [
      const Line('好，那就退回两百元，再发一张正确的发票给我们。', 'Baik, kembalikan 200 yuan dan kirimkan faktur yang sudah dibetulkan.'),
    ],
  },
);
