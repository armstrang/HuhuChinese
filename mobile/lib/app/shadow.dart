/// "Latihan bicara" (plan v10.4, Josh approved mockup v10.4, 21 Dec 2026): short HSK 1–3 conversations to shadow
/// line by line, both speakers, after the chapter's 仿 Tiru stage is passed. The talks come from
/// content/shadow/shadow.json through tool/make_shadow_app.py (assets/data/shadow.json, each talk with its chapter),
/// read on demand like story.json. Best averages live in `note['sh']` = {talk id: [best 1–100, days practised, last
/// day]}, their own backup section `sh` (an older version ignores a section it does not know). A line said under 80,
/// or helped at HSK 3, comes back in the lesson's review queue (回) like a Tiru line.
library;

import 'package:flutter/services.dart' show AssetBundle;

import '../data/json_off.dart';
import '../data/progress_marks.dart' show validMarks;
import 'app.dart';
import 'chapter_quiz.dart';
import 'lesson.dart' show DLine;
import 'lesson/marks.dart' show LessonMarks;
import 'lesson/review_queue.dart';
import 'syllabus.dart' show SyllabusEngine;

/// one line of a talk; [by] is `a` or `b`
class ShadowLine {
  final String by, zh, py, clip;
  final Map<String, String> tr;

  /// the sound tip shown after a try: its kind (a key of [ShadowBook.tips]), the word, pinyin, and optional pair
  final String tipKind, tipWord, tipPy, tipC, tipU;
  const ShadowLine({
    required this.by,
    required this.zh,
    this.py = '',
    this.clip = '',
    this.tr = const {},
    this.tipKind = '',
    this.tipWord = '',
    this.tipPy = '',
    this.tipC = '',
    this.tipU = '',
  });

  String trIn(String lang) => tr[lang] ?? tr['en'] ?? '';
}

class ShadowTalk {
  final String id, chapter, gram;

  /// why it is in its chapter: `p` its point is the lesson's pattern, `g` one of the chapter's points, `f` neither
  final String why;
  final int level;
  final Map<String, String> title;

  /// the two speakers: gender (`m`/`f`) and role per language
  final Map<String, (String, Map<String, String>)> who;
  final List<ShadowLine> lines;
  const ShadowTalk({
    required this.id,
    required this.chapter,
    required this.gram,
    required this.why,
    required this.level,
    required this.title,
    required this.who,
    required this.lines,
  });

  String titleIn(String lang) => title[lang] ?? title['en'] ?? id;
  String roleIn(String by, String lang) => who[by]?.$2[lang] ?? who[by]?.$2['en'] ?? by;

  /// the two roles as "Ibu & Anak laki-laki"
  String whoIn(String lang) => '${roleIn('a', lang)} & ${roleIn('b', lang)}';

  /// the line as the lesson's review round reads it (a Tiru line of the chapter)
  DLine dline(int k) => DLine(talkId: id, turn: k, part: 'zh', learner: false, zh: lines[k].zh, py: lines[k].py);
}

class ShadowBook {
  final List<ShadowTalk> talks;
  final Map<String, Map<String, String>> tips;
  ShadowBook(this.talks, this.tips);

  static ShadowBook? cur;
  static Future<ShadowBook>? _loading;

  /// the chapter's talks: its lesson pattern's first, then its points', then the rest, each by id
  List<ShadowTalk> forChapter(String chapterId) {
    int rank(ShadowTalk t) => switch (t.why) {
      'p' => 0,
      'g' => 1,
      _ => 2,
    };
    return [for (final t in talks) if (t.chapter == chapterId) t]
      ..sort((x, y) => rank(x) != rank(y) ? rank(x) - rank(y) : x.id.compareTo(y.id));
  }

  ShadowTalk? byId(String id) => talks.where((t) => t.id == id).firstOrNull;

  /// the tip for [l], its word, pinyin, and optional sound pair filled in (empty when it has none)
  String tipFor(ShadowLine l, String lang) {
    final t = tips[l.tipKind];
    if (t == null) return '';
    return (t[lang] ?? t['en'] ?? '')
        .replaceAll('{w}', l.tipWord)
        .replaceAll('{p}', l.tipPy)
        .replaceAll('{c}', l.tipC)
        .replaceAll('{u}', l.tipU);
  }

  /// reads shadow.json once; a missing or broken file gives an empty book, never an error
  static Future<ShadowBook> ensure(AssetBundle bundle) {
    final c = cur;
    if (c != null) return Future.value(c);
    return _loading ??= () async {
      Object? raw;
      try {
        raw = await decodeJsonOff(await bundle.loadString('assets/data/shadow.json', cache: false));
      } catch (_) {
        raw = null;
      }
      final b = parse(raw);
      cur = b;
      _loading = null;
      return b;
    }();
  }

  static void reset() {
    cur = null;
    _loading = null;
  }

  static Map<String, String> _strs(Object? m) =>
      m is Map ? {for (final e in m.entries) if (e.value is String) '${e.key}': e.value as String} : const {};

  static ShadowBook parse(Object? raw) {
    if (raw is! Map || raw['talks'] is! List) return ShadowBook(const [], const {});
    final talks = <ShadowTalk>[];
    for (final t in raw['talks'] as List) {
      if (t is! Map || t['id'] is! String || t['ch'] is! String || t['lines'] is! List) continue;
      final lines = <ShadowLine>[
        for (final x in t['lines'] as List)
          if (x is Map && x['zh'] is String && (x['zh'] as String).isNotEmpty)
            ShadowLine(
              by: x['by'] == 'b' ? 'b' : 'a',
              zh: x['zh'] as String,
              py: x['py'] is String ? x['py'] as String : '',
              clip: x['clip'] is String ? x['clip'] as String : '',
              tr: _strs(x['tr']),
              tipKind: x['tip'] is Map ? '${(x['tip'] as Map)['k'] ?? ''}' : '',
              tipWord: x['tip'] is Map ? '${(x['tip'] as Map)['w'] ?? ''}' : '',
              tipPy: x['tip'] is Map ? '${(x['tip'] as Map)['p'] ?? ''}' : '',
              tipC: x['tip'] is Map ? '${(x['tip'] as Map)['c'] ?? ''}' : '',
              tipU: x['tip'] is Map ? '${(x['tip'] as Map)['u'] ?? ''}' : '',
            ),
      ];
      if (lines.isEmpty) continue;
      final who = <String, (String, Map<String, String>)>{};
      if (t['who'] is Map) {
        for (final e in (t['who'] as Map).entries) {
          if (e.value is Map) who['${e.key}'] = ('${(e.value as Map)['g'] ?? ''}', _strs((e.value as Map)['role']));
        }
      }
      talks.add(ShadowTalk(
        id: t['id'] as String,
        chapter: t['ch'] as String,
        gram: '${t['gram'] ?? ''}',
        why: '${t['r'] ?? 'f'}',
        level: t['lv'] is num ? (t['lv'] as num).toInt() : 0,
        title: _strs(t['title']),
        who: who,
        lines: lines,
      ));
    }
    final tips = <String, Map<String, String>>{};
    if (raw['tips'] is Map) {
      for (final e in (raw['tips'] as Map).entries) {
        tips['${e.key}'] = _strs(e.value);
      }
    }
    return ShadowBook(talks, tips);
  }
}

/// the chapter's Latihan bicara is open (HSK 1–3 only): its lesson's 仿 Tiru stage was passed, the lesson was played to
/// the end, or the Chapter Map counts the chapter as finished in any other way (its pillars, a test-out, a seal kept by
/// the freezes in `sy.dn`, or a level credited by the realm), as Josh asked for chapters finished before the lessons
/// (QA N4). It only reads: nothing is saved, sealed or queued by opening it.
bool shadowOpen(App a, String chapterId) {
  if (LessonMarks.passedStages(a, chapterId) & (1 << LStage.tiru.index) != 0 || LessonMarks.finished(a, chapterId)) {
    return true;
  }
  final m = RegExp(r'^h([1-6])-\d\d$').firstMatch(chapterId);
  if (m == null) return false;
  for (final p in SyllabusEngine.progressFor(a, int.parse(m.group(1)!))) {
    if (p.ch.id == chapterId) return p.mastered;
  }
  return false;
}

/// best averages per talk (`note['sh']`)
class ShadowMarks {
  static const key = 'sh';

  static Map<String, dynamic> _all(App a) {
    final v = a.note[key];
    return v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
  }

  /// the best average said in the talk (null: never finished)
  static int? best(App a, String talkId) {
    final v = _all(a)[talkId];
    // 0: finished only without a score, which has no best to show
    return v is List && v.isNotEmpty && v[0] is num && (v[0] as num) > 0 ? (v[0] as num).toInt() : null;
  }

  static bool practisedToday(App a, String talkId) {
    final v = _all(a)[talkId];
    return v is List && v.length > 2 && v[2] == a.lm.today();
  }

  /// a talk finished with [avg] (null: every line said without a score): the best stays, the day counts once
  static void finished(App a, String talkId, int? avg) {
    final m = _all(a);
    final v = m[talkId];
    final today = a.lm.today();
    final old = v is List && v.length == 3 && v[0] is num && v[1] is num && v[2] is num ? v : const [0, 0, 0];
    final b = (old[0] as num).toInt(), n = (old[1] as num).toInt(), d = (old[2] as num).toInt();
    m[talkId] = [
      avg == null ? b : (avg > b ? avg.clamp(1, 100) : b),
      d == today ? n : n + 1,
      today,
    ];
    a.note[key] = m;
    a.saveNote();
    a.lm.addDay();
    if (!a.restoring) a.noteDriveDirty();
  }

  /// a backup's marks with only well-formed entries (null = none)
  static Map<String, dynamic>? clean(Object? raw) {
    if (raw is! Map) return null;
    final out = <String, dynamic>{
      for (final e in raw.entries)
        if (validMarks(key, {e.key: e.value})) '${e.key}': List<num>.from(e.value as List),
    };
    return out.isEmpty ? null : out;
  }

  /// this phone's marks and a backup's: per talk the better score, the more days, the later day
  static Map<String, dynamic>? merge(Object? mine, Object? theirs) {
    final a = clean(mine) ?? {}, b = clean(theirs) ?? {};
    final out = <String, dynamic>{...a};
    b.forEach((k, v) {
      final h = out[k] as List?;
      final w = v as List;
      out[k] = h == null
          ? w
          : [
              for (var i = 0; i < 3; i++) (h[i] as num) > (w[i] as num) ? h[i] : w[i],
            ];
    });
    return out.isEmpty ? null : out;
  }

  /// sets what a restore brings (null = the backup said nothing: this phone's stay)
  static void restore(App a, Object? sh, {bool merge = false}) {
    if (sh == null) return;
    final m = merge ? ShadowMarks.merge(a.note[key], sh) : clean(sh);
    if (m == null) {
      a.note.remove(key);
    } else {
      a.note[key] = m;
    }
    a.saveNote();
  }
}

/// a line of a talk for the review queue (回), as a Tiru line of its chapter
QItem shadowItem(ShadowLine l) => QItem(QKind.shadow, ask: l.zh, sub: l.py, say: l.zh, q: 's');

/// a line said under 80 (or helped at HSK 3): due in the chapter's round the next day
void shadowMissed(App a, String chapterId, ShadowLine l) => ReviewQueue.missedLine(a, chapterId, shadowItem(l));

/// a line said without a score (no microphone): due in three days, as in the lesson
void shadowLater(App a, String chapterId, ShadowLine l) =>
    ReviewQueue.laterLine(a, chapterId, shadowItem(l), days: LessonMarks.revisitAfter);
