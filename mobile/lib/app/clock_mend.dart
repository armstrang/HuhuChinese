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
  // the lessons' day and revisit, and the review queue's questions
  for (final k in ['sl', 'slb', ReviewQueue.key]) {
    final o = a.note[k];
    if (o is! Map) continue;
    final out = Map<String, dynamic>.from(o);
    var hit = false;
    out.updateAll((id, e) {
      if (e is! Map || (k == ReviewQueue.key && !ReviewQueue.live(e))) return e;
      final m = Map<String, dynamic>.from(e);
      for (final f in ['d', 'rv', 'l']) {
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
  final del = Deletions.of(a.note[Deletions.key]), kept = Deletions.sound(a.note[Deletions.key], now);
  if (kept.length < del.length) {
    Deletions.put(a, kept);
    note = true;
  }
  if (note) a.saveNote();

  final fit = a.store.get('xc_fit', null);
  if (fit is Map && fit['at'] is num && (fit['at'] as num) > far) a.store.set('xc_fit', {...fit, 'at': now});

  any = words || gram || bct || tests || note;
  if (any) a.forgetViews();
  return any;
}
