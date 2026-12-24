/// Shared schema for the parts of xc_note that travel in a backup.
/// Missing sections are legacy data. An explicitly empty map is a valid reset.
const progressSections = ['sy', 'sl', 'sp', 'tp', 'slb', 'lq', 'sh', 'del'];
const syllabusMarkLists = ['s0', 'g', 'm', 'st', 'ch', 'to', 'dn'];
final syllabusId = RegExp(r'^[A-Za-z0-9:._-]{1,40}$');
final lessonId = RegExp(r'^h[1-6]-\d\d$');

/// a BCT module's lesson (plan v10): its marks travel in their own section `slb`, never in `sl`, which an older
/// version checks against [lessonId] and refuses whole
final bctLessonIdFormat = RegExp(r'^b[ab]-\d\d$');
final patternIdFormat = RegExp(r'^[0-9a-z]{1,3}-\d{3}$');

/// a Latihan bicara talk (plan v10.4, `note['sh']`)
final shadowTalkId = RegExp(r'^sh[1-3]-\d\d$');
const lessonSteps = 9;
const lessonDayLimit = 1 << 20;

/// the review queue's steps (ReviewQueue.days.length) and the most entries a backup may carry
const reviewSteps = 5, reviewMost = 600;

/// one entry of the lesson's review queue (`note['lq']`): {c: chapter, i: the question, n: step, d: due day,
/// l: day last changed, m: misses}
bool validReviewEntry(Object? k, Object? v) {
  bool whole(Object? n) => n is num && n.isFinite && n >= 0 && n == n.toInt() && n < lessonDayLimit;
  return k is String &&
      k.length <= 600 &&
      v is Map &&
      (lessonId.hasMatch('${v['c']}') || bctLessonIdFormat.hasMatch('${v['c']}')) &&
      v['i'] is Map &&
      (v['i'] as Map)['k'] is String &&
      whole(v['n']) &&
      (v['n'] as num) < reviewSteps &&
      whole(v['d']) &&
      whole(v['l']) &&
      (v['m'] == null || whole(v['m']));
}
final tonePairKeys = List<String>.unmodifiable([
  for (var a = 1; a <= 4; a++)
    for (var b = 1; b <= 5; b++) '$a$b',
]);

bool validNoteProgress(Object? note) =>
    note is Map &&
    progressSections.every(
      (k) => !note.containsKey(k) || validMarks(k, note[k]),
    );

bool validMarks(String key, Object? raw) {
  if (raw is! Map) return false;
  if (raw.isEmpty) return true;
  bool whole(Object? n) => n is num && n.isFinite && n >= 0 && n == n.toInt();
  if (key == 'sy') {
    for (final k in syllabusMarkLists) {
      if (!raw.containsKey(k)) continue;
      final list = raw[k];
      if (list is! List ||
          list.length > 600 ||
          list.any(
            (x) => (x is! String && x is! int) || !syllabusId.hasMatch('$x'),
          )) {
        return false;
      }
    }
    return (!raw.containsKey('s0s') || raw['s0s'] is bool) &&
        (!raw.containsKey('rj') || whole(raw['rj'])) &&
        raw.keys.any(
          (k) => syllabusMarkLists.contains(k) || k == 's0s' || k == 'rj',
        );
  }
  if (key == 'sl' || key == 'slb') {
    final ids = key == 'sl' ? lessonId : bctLessonIdFormat;
    return raw.keys.every((k) => ids.hasMatch('$k')) &&
        raw.values.every(
          (v) =>
              v is Map &&
              whole(v['st']) &&
              v['st'] <= lessonSteps &&
              ['sp', 'q', 'rq'].every(
                (k) => !v.containsKey(k) || (whole(v[k]) && v[k] <= 100),
              ) &&
              ['d', 'rv'].every((k) => v[k] == null || whole(v[k])) &&
              (v['try'] == null || v['try'] is String) &&
              // plan v10: the stages passed (bits) and the tries per stage
              (v['s6'] == null || (whole(v['s6']) && v['s6'] < 64)) &&
              (v['a6'] == null || (v['a6'] is List && (v['a6'] as List).length <= 6 && (v['a6'] as List).every(whole))),
        );
  }
  // what the learner deleted (app/deletions.dart): {level or log: [set at, deleted up to]}
  if (key == 'del') {
    return raw.entries.every(
      (e) =>
          RegExp(r'^([1-9]|log)$').hasMatch('${e.key}') &&
          e.value is List &&
          (e.value as List).length == 2 &&
          (e.value as List).every(whole),
    );
  }
  if (key == 'lq') return raw.length <= reviewMost && raw.entries.every((e) => validReviewEntry(e.key, e.value));
  // Latihan bicara: {talk: [best 1–100 (0 = said without a score only), days practised, last day]}
  if (key == 'sh') {
    return raw.length <= 400 &&
        raw.entries.every(
          (e) =>
              shadowTalkId.hasMatch('${e.key}') &&
              e.value is List &&
              (e.value as List).length == 3 &&
              (e.value as List).every((n) => whole(n) && n < lessonDayLimit) &&
              ((e.value as List)[0] as num) <= 100,
        );
  }
  if (key == 'sp') {
    return raw.keys.every((k) => patternIdFormat.hasMatch('$k')) &&
        raw.values.every(
          (v) =>
              v is List &&
              v.isNotEmpty &&
              v.every((d) => whole(d) && d < lessonDayLimit),
        );
  }
  return key == 'tp' &&
      raw.keys.every(tonePairKeys.contains) &&
      raw.values.every(
        (v) =>
            v is List &&
            v.length == 2 &&
            v.every(whole) &&
            v[1] > 0 &&
            v[0] <= v[1],
      );
}

/// Only used for the working copy of a protected file. Keep valid siblings
/// writable while the damaged original stays intact until confirmed repair.
Map<String, dynamic> salvageNote(Map raw) {
  final copy = Map<String, dynamic>.from(raw);
  for (final key in progressSections) {
    if (!copy.containsKey(key) || validMarks(key, copy[key])) continue;
    final section = copy.remove(key);
    if (section is! Map) continue;
    final healthy = <String, dynamic>{
      for (final e in section.entries)
        if (validMarks(key, {e.key: e.value})) e.key as String: e.value,
    };
    if (healthy.isNotEmpty) copy[key] = healthy;
  }
  return copy;
}
