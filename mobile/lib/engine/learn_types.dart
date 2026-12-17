part of 'learn.dart';

typedef Json = Map<String, dynamic>;

/// what one answer was: o in LM.answer(d, o)
class Ans {
  final String q;
  final bool ok;
  final num ms;
  final String? x;
  final bool claim, over, unchecked, hint, placement;
  bool exam;
  Ans(
    this.q,
    this.ok, {
    this.ms = 0,
    this.x,
    this.claim = false,
    this.over = false,
    this.unchecked = false,
    this.exam = false,
    this.placement = false,
    this.hint = false,
  });
}

class Stage {
  final int i;
  final double share;
  final int solid;
  final int test;
  final double testShare;
  final int total;
  final int need;
  final bool fin;
  const Stage({
    required this.i,
    required this.share,
    required this.solid,
    required this.test,
    required this.testShare,
    required this.total,
    required this.need,
    this.fin = false,
  });
  Json toJson() => {
    'i': i,
    'share': share,
    'solid': solid,
    'test': test,
    'testShare': testShare,
    'total': total,
    'need': need,
    if (fin) 'final': true,
  };
}

class Stab {
  final bool ok;
  final int? P;
  final int n;
  final double? acc;
  final int rn;
  final double? rec;
  final String? why;
  const Stab({required this.ok, this.P, this.n = 0, this.acc, this.rn = 0, this.rec, this.why});
  Json toJson() => P == null ? {'ok': ok} : {'ok': ok, 'P': P, 'n': n, 'acc': acc, 'rn': rn, 'rec': rec, 'why': why};
}

/// a typed pinyin answer checked: ok, or empty, or right as another word with the same meaning (alt)
class PyRes {
  final bool ok;
  final bool? empty;
  final bool? toneless;
  final Word? alt;
  const PyRes(this.ok, {this.empty, this.toneless, this.alt});
}

class Strike {
  final String k, hz, py, q;
  final int n;
  final bool tts, timed, band;
  const Strike(this.k, this.hz, this.py, this.q, this.n, {this.tts = false, this.timed = false, this.band = false});
}

/// a strike in a tribulation: how many questions, and after it the result
class StrikeRes {
  final String k, hz, py;
  final int n;
  final bool timed;
  final bool skipped;
  int right;
  bool pass;
  StrikeRes(this.k, this.hz, this.py, this.n, {this.timed = false, this.skipped = false, this.right = 0, this.pass = false});
  /// as the JS objects: {k, hz, py, n, timed} or {k, hz, py, n: 0, skipped: true}, plus right/pass after the end
  Json toJson({bool done = false}) => {
    'k': k,
    'hz': hz,
    'py': py,
    'n': n,
    if (skipped) 'skipped': true else 'timed': timed,
    if (done) 'right': right,
    if (done) 'pass': pass,
  };
}

class Trib {
  final int r, L;
  final bool makeup;
  final List<Item> items;
  final List<StrikeRes> strikes;
  int i = 0, right = 0;
  Trib(this.r, this.L, this.makeup, this.items, this.strikes);
}

class TribResult {
  final bool pass, gate, makeup;
  final double need, acc;
  final int right, n, grade, r;
  final List<StrikeRes> strikes;
  final List<Word> weak;
  TribResult({
    required this.pass,
    required this.need,
    required this.acc,
    required this.right,
    required this.n,
    required this.grade,
    required this.gate,
    required this.strikes,
    required this.r,
    required this.makeup,
    required this.weak,
  });
}

class PtState {
  List<double>? post;
  final List<Item> items = [];
  final Set<String> used = {};
  final Set<String> chars = {};
  final Set<String> sent = {}; // sentences already shown
}

class PtResult {
  final int m, lv, right, idk, n;
  final double mean, sd;
  final List<int> per;
  final List<int> lvN, lvOk; // questions and right answers per level
  PtResult(this.m, this.lv, this.mean, this.sd, this.per, this.right, this.idk, this.n, {this.lvN = const [], this.lvOk = const []});
  Json toJson() => {'m': m, 'lv': lv, 'mean': mean, 'sd': sd, 'per': per, 'right': right, 'idk': idk, 'n': n};
}

class Mock {
  final int L;
  final List<({String k, int n, int sec})> parts;
  final List<Item> items;
  final int sec;
  final bool skipped, short;
  final String book; // '' = the HSK paper; 'a' / 'b' = the BCT-style papers (L is then 101 / 102)
  Mock(this.L, this.parts, this.items, this.sec, this.skipped, this.short, [this.book = '']);
}

class MockPart {
  final String k;
  final int n, right, score;
  MockPart(this.k, this.n, this.right, this.score);
}

class MockScore {
  final List<MockPart> parts;
  final int total, max, need;
  final bool pass;
  MockScore(this.parts, this.total, this.max, this.need, this.pass);
}

/// the daily plan (LM.plan)
class Plan {
  String t = 'none';
  int due = 0, introT = 0, ansT = 0, minT = 0;
  ({double rev, double neu}) sp = (rev: 10, neu: 30);
  int? lv;
  String? date;
  int? remaining;
  int need = 0;
  int? days;
  int newPerDay = 0, revPerDay = 0, minutes = 0;
  int? needMin;
  int newToday = 0, revToday = 0;
  String status = 'free';
  DateTime? finish;
  DateTime? fixDate;
  bool rest = false;
  int todayLeft = 0;
  Json toJson() => {
    't': t,
    'due': due,
    'introT': introT,
    'ansT': ansT,
    'minT': minT,
    'sp': {'rev': sp.rev, 'neu': sp.neu},
    'lv': lv,
    'date': date,
    'remaining': remaining,
    'need': need,
    'days': days,
    'newPerDay': newPerDay,
    'revPerDay': revPerDay,
    'minutes': minutes,
    'needMin': needMin,
    'newToday': newToday,
    'revToday': revToday,
    'status': status,
    'finish': finish == null ? null : LM.isoDay(finish!),
    'fixDate': fixDate == null ? null : LM.isoDay(fixDate!),
    if (rest) 'rest': true,
    'todayLeft': todayLeft,
  };
}
