/// A phone whose date once stood far ahead (set forward for a game, or wrong after the battery ran empty): what was
/// practised then carries a day that has not come yet, so those words would rest until it comes, the weekly test would stay
/// shut and a chapter's revisit would wait (audit, 28 Dec 2026: 105 words gone for over a year). Once the date is right
/// again, such days become today. A few days ahead mend themselves and are left alone. The answer log keeps its rows:
/// backups join it by their time.
library;

import 'dart:math' as math;

import '../engine/learn.dart';
import 'app.dart';
import 'deletions.dart';
import 'lesson/review_queue.dart';
import 'syllabus.dart';

/// further ahead than this is a wrong date (no wait in the app that is kept as a day is longer)
const _farDays = 30;

/// 28 December 2026, in the engine's minutes: a date before it is wrong itself, and nothing is measured by it
const _floor = 361 * 1440;

/// whether the phone's date can be right at all
bool dateSound(int now) => now >= _floor;

/// whether minute [t] can only come from a wrong date
bool farAhead(num t, int now) => dateSound(now) && t > now + _farDays * 1440;

/// true when something was put right
bool mendClock(App a) {
  final now = a.lm.now();
  if (!dateSound(now)) return false;
  final far = now + _farDays * 1440, today = a.lm.today(), farDay = today + _farDays;
  var any = false;

  var words = false;
  for (final m in a.lm.mem.values) {
    for (final s in [m.w, m.m, m.f, m.s]) {
      if (s != null && s.length > 2 && s[2] > far) {
        s[2] = now.toDouble();
        words = true;
      }
    }
    if (m.i > far) {
      m.i = now;
      words = true;
    }
    if (m.k != null && m.k! > far) {
      m.k = now;
      words = true;
    }
  }
  if (words) a.lm.flush();

  bool rows(Map<String, List<num>> j) {
    var hit = false;
    for (final v in j.values) {
      if (v.length > 2 && v[2] > far) {
        v[2] = now;
        hit = true;
      }
    }
    return hit;
  }

  final gram = rows(a.gprog.j), bct = rows(a.bprog.j);
  if (gram) a.store.set('xc_gram', a.gprog.j);
  if (bct) a.store.set('xc_bct', a.bprog.j);

  // a test of that time no longer holds up the next one
  final tests = a.lm.tests.any((t) => t > far);
  if (tests) {
    a.lm.tests = [for (final t in a.lm.tests) t > far ? now - LM.week : t];
    a.store.set('xc_tests', a.lm.tests);
  }

  var note = false;
  final sy = a.note['sy'];
  if (sy is Map && sy['rj'] is num && (sy['rj'] as num) > far) {
    a.note['sy'] = {...sy, 'rj': math.max(1, now - SyllabusEngine.realmJumpCooldownMinutes)};
    note = true;
  }
  // the lessons' day and revisit, and the review queue's questions (rested entries keep d = _never, but mend l)
  for (final k in ['sl', 'slb', ReviewQueue.key]) {
    final o = a.note[k];
    if (o is! Map) continue;
    final out = Map<String, dynamic>.from(o);
    var hit = false;
    out.updateAll((id, e) {
      if (e is! Map) return e;
      final fields = k == ReviewQueue.key && !ReviewQueue.live(e) ? const ['l'] : const ['d', 'rv', 'l'];
      final m = Map<String, dynamic>.from(e);
      for (final f in fields) {
        if (m[f] is num && (m[f] as num) > farDay) {
          m[f] = today;
          hit = true;
        }
      }
      return m;
    });
    if (hit) {
      a.note[k] = out;
      note = true;
    }
  }
  // Laoshi coach & counsel days (pact cp, dismissed/solved causes no/nob/ok/okb, snoozed scrolls snz)
  final lh = a.note['lh'];
  if (lh is Map) {
    final out = Map<String, dynamic>.from(lh);
    var hit = false;
    final cp = out['cp'];
    if (cp is Map && ((cp['s'] is num && (cp['s'] as num) > farDay) || (cp['e'] is num && (cp['e'] as num) > farDay))) {
      out.remove('cp');
      hit = true;
    }
    for (final dk in const ['no', 'nob', 'ok', 'okb', 'snz']) {
      final dm = out[dk];
      if (dm is! Map) continue;
      final nm = Map<String, dynamic>.from(dm);
      var dhit = false;
      nm.removeWhere((_, v) {
        final bad = v is num && v > farDay;
        if (bad) dhit = true;
        return bad;
      });
      if (dhit) {
        out[dk] = nm;
        hit = true;
      }
    }
    if (hit) {
      a.note['lh'] = out;
      note = true;
    }
  }
  final del = Deletions.of(a.note[Deletions.key]), kept = Deletions.sound(a.note[Deletions.key], now);
  if (kept.length < del.length) {
    Deletions.put(a, kept);
    note = true;
  }
  if (note) a.saveNote();

  var fitHit = false;
  final fit = a.store.get('xc_fit', null);
  if (fit is Map && fit['at'] is num && (fit['at'] as num) > far) {
    a.store.set('xc_fit', {...fit, 'at': now});
    fitHit = true;
  }

  var wHit = false;
  final wm = a.store.get('xc_w', null);
  if (wm is Map && wm['at'] is num && (wm['at'] as num) > far) {
    final next = {...wm, 'at': now};
    a.store.set('xc_w', next);
    if (a.lm.wMeta != null) a.lm.wMeta = Map<String, dynamic>.from(next);
    wHit = true;
  }

  var bkHit = false;
  final bk = a.store.get('xc_bk', null);
  if (bk is num && bk > a.nowMs() + _farDays * 86400000) {
    a.store.set('xc_bk', a.nowMs());
    bkHit = true;
  }

  var rwHit = false;
  final fl = a.rw.j['f'];
  if (fl is List && fl.any((x) => x is List && x.length > 1 && x[1] is num && (x[1] as num) > far)) {
    a.rw.j['f'] = [
      for (final x in fl)
        if (x is List && x.length > 1 && x[1] is num && (x[1] as num) > far) [x[0], now] else x,
    ];
    a.rw.save();
    rwHit = true;
  }

  var lvlHit = false;
  final lv = a.lm.lvInfo;
  if (lv != null) {
    final next = Map<String, dynamic>.from(lv);
    if (next['stab'] is num && (next['stab'] as num) > far) {
      next['stab'] = now;
      lvlHit = true;
    }
    if (next['pt'] is List && (next['pt'] as List).any((t) => t is num && t > far)) {
      next['pt'] = [
        for (final t in next['pt'] as List)
          if (t is num && t > far) now else t,
      ];
      lvlHit = true;
    }
    if (lvlHit) {
      a.lm.lvInfo = next;
      a.store.set('xc_lvl', next);
    }
  }

  any = words || gram || bct || tests || note || fitHit || wHit || bkHit || rwHit || lvlHit;
  if (any) a.forgetViews();
  return any;
}
