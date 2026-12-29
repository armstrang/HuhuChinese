/// The chapter quiz (step 7 验 of the guided lesson; docs/bab-hidup.md, the doc's 5.1C). Eight questions, only from
/// this chapter (its scene, words, pattern, dialogue) and a few old words that are due. Every part of the chapter
/// gets a question (sound or tone, a character, a word, the pattern), and at least two have no options to pick
/// from (pieces in order, a typed or spoken answer). Wrong options come from the chapter's traps, its `pair:` lines
/// and look-alike words (same sound, a shared character, the learner's own confusions), never from random words of
/// the level. Wrong answers come back at the end in another form to learn from; the score counts first tries only.
/// The revisit (回) uses a short quiz of five on the chapter's weakest words.
/// This is not the general quiz tile (Latihan/Simulasi), which stays as it is.
library;

import 'dart:math' as math;

import '../data/pinyin.dart';
import '../data/words.dart';
import 'app.dart';
import 'voice_pack.dart';
import 'distinct.dart';
import 'dikte.dart';
import 'grammar.dart' show GEx;
import 'hskk.dart' show hanSyls;
import 'lesson.dart';
import 'lesson/reading.dart' show HanReader;

enum QKind {
  /// hear a word (or read its pinyin when there is no Chinese voice), pick its hanzi
  listen,

  /// a word with its pinyin in four tones, pick the right one
  tone,

  /// a word with one character missing, pick the character
  char,

  /// a meaning (or the scene's spot), pick the word
  word,

  /// a word, pick its meaning
  mean,

  /// the chapter's pattern: the right sentence of two, or the missing key
  pattern,

  /// pieces of a chapter sentence, put them in order (no options)
  order,

  /// a question on the chapter's reading, its story line or its dialogue
  story,

  /// answer a line of the dialogue, by speaking or typing (no options)
  reply,

  /// the chapter pattern used in an own sentence: pieces in order (HSK 1–2) or typed; right when it is one of
  /// [QItem.ok] or (typed) uses the pattern (plan v10, step 法)
  make,

  /// a line of the dialogue said back (step 仿 Tiru): passed from [ChapterQuiz.shadowPass] (not answered with
  /// [ChapterQuiz.answer])
  shadow,

  // ---- plan v8/v10 item types (built from what a chapter has today; the picture and email items wait for the
  // chapters' new content)

  /// a word's pinyin, pick its hanzi
  pinyin,

  /// four words and their meanings to pair (right with at most one wrong pair); answered with [ChapterQuiz.marks]
  match,

  /// a quick round of meanings (right with at most one wrong); answered with [ChapterQuiz.marks]
  speed,

  /// a line of the dialogue with a word missing, pick it from a bank
  gap,

  /// the other person's line, then the learner's answer with a word missing: complete the chat bubble
  fill,

  /// the pattern's line without its key word: tap the gap where it goes ([QItem.ans] = the gap, from 0)
  drop,

  /// a line of the dialogue, pick its translation (HSK 4+)
  trans,

  /// three lines of the dialogue, put them in order
  lines,

  /// a statement about the dialogue (a question and an answer): true or false
  tf,

  /// hear a short line, type its pinyin (right when every syllable is)
  dict,

  // ---- plan v10.4 (Josh approved mockup v10.4): the three item types put back before release

  /// Cari di adegan: the chapter's place picture; find each word's thing in it ([QItem.pieces] the words in turn);
  /// answered with [ChapterQuiz.marks] like a pairing
  scene,

  /// Pesan singkat: a phone message from the story's cast (the lesson block's `msg:`); pick what it says; the reply
  /// ([QItem.claim]) shows after, as the story goes on
  msg,

  /// Kejutan: the new moment's line (`new:`), heard first, then answered by speaking or typing (its keywords)
  surprise,

  // ---- content v2 (mockup v8, the content team's picture items, Dec 2026)

  /// Dengar & pilih gambar: a dialogue line heard ([QItem.say], its clip [QItem.clip]), the picture of the word it
  /// says picked among three ([QItem.opts] words with a word picture); needs a voice
  picHear,

  /// Baca email / pengumuman (HSK 4–6): the block's notice ([LessonBlock.notice]) read, a question on it
  notice,

  /// Gambar + kata → kalimat (HSK 4–6): a word picture ([QItem.claim]) and a given word ([QItem.ask]) typed into one
  /// sentence; right when it is one of [QItem.ok] or says both and is a sentence of its own
  picBuild,

  /// Lihat gambar: a story picture ([QItem.claim], its id), the sentence (or the pattern's phrase) that says what it
  /// shows picked among three
  see,
}

/// the stages of the chapter lesson since plan v10 (Josh, Dec 2026): 识 words, 听 listening (not marked), 法 the
/// pattern, 懂 understanding, 仿 saying lines back, 写 putting sentences together; each locked until the one before
/// is passed (80 %; 仿: every line 60 or more)
enum LStage { kata, dengar, pola, paham, tiru, rangkai }

class QItem {
  final QKind kind;
  final Word? w;

  /// what is asked: hanzi, a meaning, a sentence (shown big); [say] is played when there is a voice
  final String ask, sub, say;
  final List<String> opts;
  final int ans;
  final List<String> pieces;
  final OpenTask? task;

  /// the sentences accepted for [QKind.make]
  final List<String> ok;

  /// the engine's question type used to grade [w] (m meaning, l listening, c form/order, f recall, s sound)
  final String q;

  /// [QKind.match]: the words to pair; [QKind.speed]: its questions; [QKind.tf]: the answer it claims;
  /// [QKind.dict]: the line to type
  final List<Word> ws;
  final List<QItem> parts;
  final String claim;
  final DikteLine? dk;

  /// why the answer is right, in the learner's language (the content's `why`), shown at the stage's end; else the
  /// part's default line
  final String why;

  /// the voice-pack clip of [say] ([QKind.picHear]), else ''
  final String clip;

  /// the item it repeats (redo round), else -1
  final int of;
  const QItem(
    this.kind, {
    this.w,
    this.ask = '',
    this.sub = '',
    this.say = '',
    this.opts = const [],
    this.ans = 0,
    this.pieces = const [],
    this.task,
    this.ok = const [],
    this.q = 'm',
    this.of = -1,
    this.ws = const [],
    this.parts = const [],
    this.claim = '',
    this.dk,
    this.why = '',
    this.clip = '',
  });

  /// no options: pieces to order or a free answer (a pairing, a quick round and a gap to tap have their own boxes)
  bool get open => opts.isEmpty && kind != QKind.match && kind != QKind.speed && kind != QKind.drop && kind != QKind.scene;

  /// how [say] is read when it is one word: 长 zhǎng and 长 cháng have a recording each
  String? get sayPy => kind == QKind.listen ? w?.p : null;

  /// the sentence the pieces make
  String get whole => pieces.join();

  /// the item as kept in the review queue (`note['lq']`): its words by id, the dictation line whole, a free answer
  /// by which of the lesson's tasks it is
  Map<String, dynamic> toJson(Lesson l) => {
    'k': kind.name,
    if (w != null) 'w': w!.id,
    if (ask.isNotEmpty) 'a': ask,
    if (sub.isNotEmpty) 's': sub,
    if (say.isNotEmpty) 'y': say,
    if (opts.isNotEmpty) 'o': opts,
    if (ans != 0) 'n': ans,
    if (pieces.isNotEmpty) 'p': pieces,
    if (ok.isNotEmpty) 'ok': ok,
    'q': q,
    if (ws.isNotEmpty) 'ws': [for (final x in ws) x.id],
    if (parts.isNotEmpty) 'pt': [for (final x in parts) x.toJson(l)],
    if (claim.isNotEmpty) 'c': claim,
    if (dk != null) 'dk': dk!.toJson(),
    if (why.isNotEmpty) 'wy': why,
    if (clip.isNotEmpty) 'cl': clip,
    if (task != null) 't': identical(task, l.situation) ? 's' : 'r',
  };

  /// an item of the review queue back, with this lesson's words (null when a word or the line is gone)
  static QItem? fromJson(App a, Lesson l, Object? j) {
    if (j is! Map) return null;
    final kind = QKind.values.where((k) => k.name == j['k']).firstOrNull;
    if (kind == null) return null;
    // a notice or a picture + word read their material from the chapter's block: gone with it
    if (kind == QKind.notice && l.block.notice == null) return null;
    if (kind == QKind.picBuild && l.block.picBuild == null) return null;
    final known = {for (final x in [...l.core, ...l.newWords, ...l.due]) x.id: x};
    Word? word(Object? id) => id is! String ? null : (known[id] ?? a.vocab.idx[id]);
    List<String> strs(Object? x) => x is List ? [for (final y in x) '$y'] : const [];
    final w = word(j['w']);
    if (j['w'] != null && w == null) return null;
    final ws = <Word>[];
    for (final id in (j['ws'] is List ? j['ws'] as List : const [])) {
      final x = word(id);
      if (x == null) return null;
      ws.add(x);
    }
    final parts = <QItem>[];
    for (final x in (j['pt'] is List ? j['pt'] as List : const [])) {
      final y = fromJson(a, l, x);
      if (y == null) return null;
      parts.add(y);
    }
    final dk = j['dk'] == null ? null : DikteLine.fromJson(j['dk']);
    if (j['dk'] != null && dk == null) return null;
    final task = switch (j['t']) {
      's' => l.situation,
      'r' => l.reply,
      _ => null,
    };
    if (task == null && (j['t'] != null || kind == QKind.reply || kind == QKind.surprise)) return null;
    final opts = strs(j['o']);
    final ans = j['n'] is num ? (j['n'] as num).toInt() : 0;
    if (opts.isNotEmpty && (ans < 0 || ans >= opts.length)) return null;
    return QItem(
      kind,
      w: w,
      ask: '${j['a'] ?? ''}',
      sub: '${j['s'] ?? ''}',
      say: '${j['y'] ?? ''}',
      opts: opts,
      ans: ans,
      pieces: strs(j['p']),
      // (the other right places as the lesson knows them today, also for a question kept before they were known: QA DL2)
      ok: kind == QKind.drop ? ChapterQuiz.dropsToo(strs(j['p']), '${j['a'] ?? ''}', ans) : strs(j['ok']),
      q: '${j['q'] ?? 'm'}',
      ws: ws,
      parts: parts,
      // (a question on the reading kept before 28 Dec 2026 does not say so yet)
      claim: kind == QKind.story && (l.story?.qs.any((x) => x.q.zh == j['a']) ?? false) ? readingClaim : '${j['c'] ?? ''}',
      dk: dk,
      why: '${j['wy'] ?? ''}',
      clip: '${j['cl'] ?? ''}',
      task: task,
    );
  }
}

/// a sentence the same as one of [ok] apart from punctuation and spaces
bool sameSentence(String a, Iterable<String> ok) {
  String n(String s) => s.replaceAll(RegExp(r'[\s，。？！、,.?!：:；;“”"]'), '');
  final x = n(a);
  return ok.any((o) => n(o) == x);
}

/// a question on the chapter's reading (HSK 4–6): the page shows the reading over it (28 Dec 2026: it asked about a
/// text nobody had seen)
const readingClaim = 'reading';

class ChapterQuiz {
  /// the lesson of the question at hand (one lesson, but in a review round of several chapters: [owner])
  Lesson l;
  final App a;
  final Map<QItem, Lesson>? owner;
  final math.Random _r;
  final List<QItem> items;
  final Map<int, bool> first = {}, redo = {};

  /// a review round: items of the review queue (this lesson's), in the order given
  factory ChapterQuiz.review(App a, Lesson l, List<QItem> items, {int? seed, Map<QItem, Lesson>? owner}) =>
      ChapterQuiz._(l, a, math.Random(seed ?? a.lm.now()), items, owner: owner);

  /// questions in a chapter quiz, in a revisit quiz; at least this many without options
  static const size = 8, revisitSize = 4, openMin = 2;

  /// words a revisit asks at most, and the mastery level from which a word is strong enough not to be one of the extra
  static const revisitMost = 8, revisitStrong = 7;

  /// options shown for a choice
  static const optsMost = 4, optsLeast = 2;

  /// a question right only on the redo round adds nothing to the score: the seal's 80 % is first-try answers only
  /// (audit, Dec 2026; was a half, which let an 8-question quiz pass with 3 wrong)
  static const redoWorth = 0.0;

  ChapterQuiz._(this.l, this.a, this._r, this.items, {this.owner});

  static ChapterQuiz build(App a, Lesson l, {int? seed, bool canHear = true}) {
    final q = ChapterQuiz._(l, a, math.Random(seed ?? a.lm.now()), []);
    if (l.revisit) {
      q._revisit(canHear);
    } else {
      q._full(canHear);
    }
    return q;
  }

  /// items per stage at most (plan v10: short steps); 仿 says every line it has
  static const kataMost = 5, polaMost = 5, rangkaiMost = 5;

  /// 懂 has two more where there is a notice or an email to read (HSK 4–6): the pictures had taken its place
  /// (audit, 24 Dec 2026)
  static int pahamMostOf(Lesson l) => l.block.notice == null ? 5 : 7;

  /// Cari di adegan: words to find, the most and the fewest (a scene with fewer things has no such item)
  static const sceneMost = 4, sceneLeast = 3;

  /// a pairing and a quick round count right with at most this many wrong (plan v8)
  static const marksSlack = 1;

  /// words in a pairing, questions in a quick round
  static const matchMost = 4, speedMost = 4;

  /// a line short enough to type as pinyin in the 写 dictation
  static const dictMostHan = 8, dictLeastHan = 3;

  /// one stage of the chapter lesson (plan v10), built from what the chapter has today: its words, pattern,
  /// dialogue, reading and messages. [LStage.dengar] has no items (it is listened to, not marked).
  /// [canSee]: the chapter's place picture is there to find things in (Cari di adegan)
  /// [pics]: the chapter's story pictures are there (questions are asked on them)
  static ChapterQuiz stage(App a, Lesson l, LStage s, {int? seed, bool canHear = true, bool canSee = false, bool pics = false}) {
    final q = ChapterQuiz._(l, a, math.Random(seed ?? a.lm.now()), []);
    switch (s) {
      case LStage.kata:
        q._kata(canHear, canSee);
      case LStage.dengar:
        break;
      case LStage.pola:
        q._pola(pics);
      case LStage.paham:
        q._paham(pics);
      case LStage.tiru:
        q._tiru();
      case LStage.rangkai:
        q._rangkai(canHear);
    }
    return q;
  }

  /// 识: each word once, the forms taking turns (hear it, its meaning, the word for a meaning, its tones, a
  /// missing character); new words first
  void _kata(bool canHear, [bool canSee = false]) {
    final all = [...l.newWords, ..._weak(l.core).where((w) => !l.newWords.contains(w))];
    // only words the learner has seen: the ones this lesson has just shown, and those met before. A chapter has more
    // core words than it shows, and the quick round asked a first-day learner for words nobody had taught
    final seen = [for (final w in all) if (l.newWords.contains(w) || lessonLevelOf(a, w) > 0) w];
    final ws = seen.length < 3 ? all : seen;
    // plan v10.4: a quick win first, the things of the chapter's place found in its picture
    final sc = canSee ? _scene() : null;
    if (sc != null) items.add(sc);
    // content v2: a line of the dialogue heard, its word's picture picked (needs a voice); they take the forms' room
    if (canHear) items.addAll(_picHear());
    // the new words paired with their meanings first, then the forms taking turns, a quick round last
    final m = _match(ws);
    if (m != null) items.add(m);
    final used = {for (final w in m?.ws ?? const <Word>[]) w.id};
    // (too few others: the paired ones come once more, quickly)
    final sp = _speed([...ws.where((w) => !used.contains(w.id)), ...ws.where((w) => used.contains(w.id))]);
    final room = kataMost - (sp == null ? 0 : 1) + (sc == null ? 0 : 1);
    // where every option has its pinyin (HSK 1–2, BCT) a word given by its pinyin would answer itself
    final forms = <QItem? Function(Word)>[(w) => _listen(w, canHear), _mean, if (!_easy) _pinyin, _word, _tone, _char];
    var f = 0;
    for (final w in ws) {
      if (items.length >= room) break;
      for (var n = 0; n < forms.length; n++) {
        final it = forms[(f + n) % forms.length](w);
        if (it != null) {
          items.add(it);
          f = (f + n + 1) % forms.length;
          break;
        }
      }
    }
    if (sp != null) items.add(sp);
  }

  /// 法: which sentence uses the pattern (or its missing key), the learner's own sentences with it, then a line with
  /// it in order
  void _pola([bool pics = false]) {
    final p = l.pattern;
    if (p == null) return;
    // what it means is seen first: one of the pattern's pictures, its phrase picked among the three
    if (pics) {
      final sp = _seePattern();
      if (sp != null) items.add(sp);
    }
    final pat = _pattern();
    if (pat != null) items.add(pat);
    final dr = _drop();
    if (dr != null) items.add(dr);
    for (final m in l.make) {
      if (items.length >= polaMost) break;
      // a sentence already asked for (the same meaning given) is not asked twice in one stage
      if (m.ok.isEmpty || items.any((q) => q.ask == m.prompt)) continue;
      items.add(QItem(QKind.make, ask: m.prompt, pieces: m.pieces, ok: m.ok, q: m.pieces.isEmpty ? 'f' : 'c'));
    }
    final line = l.patternLine?.zh;
    if (items.length < polaMost && line != null && !items.any((q) => q.whole == line || q.ok.contains(line))) {
      final o = _order(text: line);
      if (o != null) items.add(o);
    }
    // five questions, so that 80 % leaves room for one mistake (audit 22 Dec 2026: with four, all had to be right):
    // the pattern's own examples, one by its meaning, then in pieces
    final more = [for (final e in p.eg) ?_egMean(e), for (final e in p.eg) ?_egOrder(e)];
    for (final it in more) {
      if (items.length >= polaMost) break;
      if (items.any((q) => _bare(q) == _bare(it))) continue;
      items.add(it);
    }
  }

  static String _han(String z) => z.replaceAll(RegExp(r'[，。？！、,.?!：:；;“”"\s]'), '');

  /// the sentence a pattern question is about, without punctuation (so none comes twice in a stage)
  static String _bare(QItem q) => _han(
    q.pieces.isNotEmpty && q.kind != QKind.drop ? q.whole : (q.claim.isNotEmpty ? q.claim : (q.say.isNotEmpty ? q.say : q.ask)),
  );

  /// an example of the pattern and what it means, among its other examples' meanings (one answer only, by design)
  QItem? _egMean(GEx e) {
    String tr(GEx x) => x.tr[a.lang] ?? x.tr['en'] ?? '';
    final mine = tr(e);
    if (mine.isEmpty) return null;
    final (o, i) = _mix(mine, {for (final x in l.pattern!.eg) if (tr(x).isNotEmpty && tr(x) != mine) tr(x)}.toList());
    if (o.length < optsLeast) return null;
    return QItem(QKind.trans, ask: e.z, say: e.z, opts: o, ans: i, q: 'm');
  }

  /// an example of the pattern in pieces, asked by its meaning
  QItem? _egOrder(GEx e) {
    final ps = LessonLex.of(a).pieces(e.z);
    final tr = e.tr[a.lang] ?? e.tr['en'] ?? '';
    if (ps.length < 3 || tr.isEmpty) return null;
    return QItem(QKind.order, ask: tr, pieces: ps, claim: e.z, q: 'c');
  }

  /// 懂: questions on the conversation (or the reading at HSK 4–6) and one due old word
  void _paham([bool pics = false]) {
    final seen = <String>{};
    if (pics) items.addAll([for (final x in l.block.see.take(seeMost)) _see(x)]);
    final pahamMost = pahamMostOf(l);
    // a reading asks other questions of its bank on another try
    final n = l.story?.qs.length ?? 0;
    final off = n > 1 ? _r.nextInt(n) : 0;
    QItem? told(int k) => _story(skip: k < n ? (k + off) % n : k);
    final head = items.length + 1;
    for (var k = 0; items.length < head && k < pahamMost + 2; k++) {
      final it = told(k);
      if (it != null && seen.add(it.ask)) items.add(it);
    }
    // content v2 (HSK 4–6): a notice or an email to read, its questions
    for (final it in _notice()) {
      if (seen.add(it.ask)) items.add(it);
    }
    // plan v10.4: a short message on the phone, then a surprise to answer
    for (final it in [_msg(), _surprise()]) {
      if (items.length >= pahamMost) break;
      if (it != null && seen.add(it.ask)) items.add(it);
    }
    for (var k = 1; items.length < pahamMost && k < n; k++) {
      final it = told(k);
      if (it != null && seen.add(it.ask)) items.add(it);
    }
    // a true-or-false, the lines in order, and (HSK 4+) a line's translation
    for (final it in [_tf(), if (_lv >= 4) _trans(), _lines()]) {
      if (items.length >= pahamMost) break;
      if (it != null && seen.add(it.ask + it.claim + it.whole)) items.add(it);
    }
    for (var k = 0; items.length < pahamMost && k < pahamMost + 2; k++) {
      final it = told(k);
      if (it != null && seen.add(it.ask)) items.add(it);
    }
    final d = l.due.firstOrNull;
    if (items.length < pahamMost && d != null) {
      final it = _due(d);
      if (it != null) items.add(it);
    }
  }

  /// 仿: the lines to say back, one by one: every line at HSK 1–3, the learner's own lines from HSK 4
  void _tiru() {
    for (final d in l.dialogue) {
      // BCT says every line, as HSK 1–3 (plan v10)
      if (d.zh.isEmpty || (_lv >= 4 && !l.isBct && !d.learner)) continue;
      items.add(QItem(QKind.shadow, ask: d.zh, sub: d.py, say: d.zh, q: 's'));
    }
  }

  /// 写: a sentence of the conversation in order, then the answers to the message and to the new moment (typed)
  void _rangkai([bool canHear = true]) {
    final own = [for (final d in l.dialogue) if (d.learner && d.zh != l.patternLine?.zh) d.zh];
    final o = _order(text: own.length > 1 ? own[1] : own.firstOrNull);
    if (o != null) items.add(o);
    final fi = _fill();
    if (fi != null) items.add(fi);
    // dictation needs a voice to hear the line (QA LR-M1: without one it showed its own answer)
    final dk = canHear ? _dict() : null;
    if (dk != null) items.add(dk);
    final g = _gap(skip: {?o?.whole, ?fi?.claim});
    if (g != null && items.length < rangkaiMost) items.add(g);
    // content v2 (HSK 4–6): a picture and a word into one sentence
    final pb = _picBuild();
    if (pb != null) items.add(pb);
    // the new moment is answered in 懂 as the surprise (plan v10.4), not twice
    final tasks = [
      l.reply,
      if (l.situation.prompt.zh.isNotEmpty && l.situation.prompt.zh != l.reply.prompt.zh && _surprise() == null) l.situation,
    ];
    for (final t in tasks) {
      // plan v10.3: HSK 1–2 build the answer from word tiles (no hanzi typed); typing from HSK 3
      final tiles = writeTiles(l) ? _tilesFor(t) : null;
      if (tiles != null) {
        // the answer may be a line already asked for in pieces above: not twice in one stage
        if (!items.any((q) => _bare(q) == _bare(tiles))) items.add(tiles);
      } else if (!writeTiles(l)) {
        items.add(_reply(t));
      }
    }
    // five questions here too, for the same reason as in 法: another line of the dialogue in pieces
    for (final z in [...own, for (final d in l.dialogue) if (!d.learner && d.zh.isNotEmpty) d.zh]) {
      if (items.length >= rangkaiMost) break;
      final it = _order(text: z);
      if (it != null && !items.any((q) => _bare(q) == _bare(it))) items.add(it);
    }
  }

  /// 写 is built from word tiles up to HSK 2 and in BCT (its aids are HSK 1's); typed from HSK 3
  static bool writeTiles(Lesson l) => l.isBct || l.ch.level <= 2;

  /// a free answer as tiles: the model answer's pieces to put in order, the question it answers shown
  QItem? _tilesFor(OpenTask t) {
    final ps = LessonLex.of(a).pieces(t.model.zh);
    if (ps.length < 3) return null;
    return QItem(QKind.order, ask: t.model.trIn(a.lang), sub: t.prompt.zh, pieces: ps, claim: t.model.zh, q: 'c');
  }

  /// the stages this lesson has, in order: 听 when there is a dialogue, the others when they have questions
  static List<LStage> present(App a, Lesson l) => [
    for (final s in LStage.values)
      if (s == LStage.dengar ? l.dialogue.isNotEmpty : stage(a, l, s, seed: 1).items.isNotEmpty) s,
  ];

  /// what the stage needs to pass: none for 听, every line for 仿, else 80 % of its items (at least one)
  static int needOf(LStage s, int n) => switch (s) {
    LStage.dengar => 0,
    LStage.tiru => n,
    // plan v10.1 (Josh 21 Dec): 80 % rounded up, so 2 = 2/2, 3 = 3/3, 5 = 4/5, 8 = 7/8
    _ => n == 0 ? 0 : (n * 0.8 - 1e-9).ceil(),
  };

  /// a line said back passes from this score (plan v10.1, Josh 21 Dec 2026: 80, was 60)
  static const shadowPass = 80;

  // ---------------------------------------------------------------- what the questions draw from
  int get _lv => l.ch.level;
  List<Word> get _words => {...l.newWords, ...l.core}.toList();

  /// the chapter's words, weakest (lowest level) first, then the order given
  List<Word> _weak(Iterable<Word> ws) {
    final s = ws.toList();
    final at = {for (var i = 0; i < s.length; i++) s[i].id: i};
    int lv(Word w) => lessonLevelOf(a, w);
    return s..sort((x, y) => lv(x) != lv(y) ? lv(x) - lv(y) : at[x.id]! - at[y.id]!);
  }

  /// the words a `pair:` line puts next to [w]
  List<String> _pairs(String h) => [
    for (final p in l.block.pairs)
      if (p.contains(h)) ...p.where((x) => x != h),
  ];

  /// wrong words for [w]: its pair lines, look-alikes up to the chapter's level, then other words of the chapter
  /// ([heard]: the question gives the sound, so none that sounds the same; else none that means the same)
  List<String> _wrongWords(Word w, Iterable<Word> pool, {bool heard = false}) {
    final out = <String>[];
    final lex = LessonLex.of(a);
    bool also(String h) {
      final x = _words.where((x) => x.h == h).firstOrNull ?? lex.byHan[h];
      return x != null && (heard ? Distinct.sameSound(x, w) : Distinct.sameMeaning(a, x, w));
    }

    void add(String h) {
      if (h != w.h && h.isNotEmpty && !out.contains(h) && !also(h)) out.add(h);
    }

    _pairs(w.h).forEach(add);
    for (final s in a.lm.similar(w)) {
      if (s.l <= _lv && s.h.runes.length == w.h.runes.length) add(s.h);
      if (out.length >= 2) break;
    }
    for (final o in pool) {
      add(o.h);
    }
    return out;
  }

  /// wrong words for [w]'s gap in [z]: first those the sentences never show beside the gap's neighbours, none of the
  /// same open slot (你 for 他) while others are left
  List<String> _wrongFor(Word w, String z) {
    final lex = LessonLex.of(a);
    final sure = <String>[], loose = <String>[], fits = <String>[];
    for (final h in _wrongWords(w, _words)) {
      if (Distinct.fitsToo(w.h, h)) continue; // a second right answer
      final x = lex.byHan[h];
      (x == null || !a.lm.clozeFits(w, x, z: z)
              ? sure
              : !a.lm.clozeFits(w, x, z: z, strict: false)
              ? loose
              : fits)
          .add(h);
      if (sure.length >= optsMost - 1) break; // enough: the sentences need not be searched further
    }
    final out = [...sure, ...loose];
    return out.length >= optsLeast - 1 ? out : [...out, ...fits];
  }

  /// [right] among wrong ones (as many as there are, up to 3), shuffled; returns options and the right index
  (List<String>, int) _mix(String right, List<String> wrong) {
    final o = [right, ...wrong.where((x) => x != right).take(optsMost - 1)]..shuffle(_r);
    return (o, o.indexOf(right));
  }

  /// written options in a new order (the files keep the right answer mostly on B); returns options and the right index
  (List<String>, int) _shuffle(List<String> opts, int ans) => shuffleOpts(opts, ans, _r);

  static (List<String>, int) shuffleOpts(List<String> opts, int ans, math.Random r) {
    if (ans < 0 || ans >= opts.length) return (opts, ans);
    final right = opts[ans];
    final o = [...opts]..shuffle(r);
    return (o, o.indexOf(right));
  }

  /// every option of a question shows its pinyin (HSK 1–2, BCT)
  bool get _easy => pinyinAid(_lv, bct: l.isBct) == Aid.always;

  QItem? _listen(Word w, bool hear, {int of = -1}) {
    final canHear = hear && a.lm.said(w.h, w.p);
    if (_easy && !canHear) return null;
    final (o, i) = _mix(w.h, _wrongWords(w, _words, heard: true));
    if (o.length < optsLeast) return null;
    return QItem(QKind.listen, w: w, ask: canHear ? '' : w.p, say: w.h, opts: o, ans: i, q: 'l', of: of);
  }

  /// the four tones of the word's first syllable that has one
  QItem? _tone(Word w, {int of = -1}) {
    final syl = w.s.isNotEmpty ? w.s : (hanSyls(w.h, w.p) ?? HanReader.syllables(w.p));
    if (syl.isEmpty) return null;
    for (var k = 0; k < syl.length; k++) {
      final t = tone(syl[k]);
      if (t < 1 || t > 4) continue;
      final bare = bareSyl(syl[k]);
      final o = [for (var n = 1; n <= 4; n++) ([...syl]..[k] = markTone(bare, n)).join(' ')];
      if (o.toSet().length < 4) continue;
      return QItem(QKind.tone, w: w, ask: w.h, say: w.h, opts: o, ans: t - 1, q: 'l', of: of);
    }
    return null;
  }

  /// a word of two or more characters with one missing: options are characters from its look-alikes
  QItem? _char(Word w, {int of = -1}) {
    final cs = w.h.runes.map(String.fromCharCode).toList();
    if (cs.length < 2) return null;
    for (var k = cs.length - 1; k >= 0; k--) {
      final right = cs[k];
      final wrong = <String>[];
      void add(String h) {
        final xs = h.runes.map(String.fromCharCode).toList();
        if (xs.length == cs.length && xs[k] != right && !wrong.contains(xs[k])) wrong.add(xs[k]);
      }

      _pairs(w.h).forEach(add);
      for (final s in a.lm.similar(w)) {
        // a character read the same would fit the pinyin shown
        if (s.l <= _lv && !(k < s.s.length && k < w.s.length && s.s[k] == w.s[k])) add(s.h);
      }
      if (wrong.length < optsLeast - 1) continue;
      final (o, i) = _mix(right, wrong);
      final shown = [for (var j = 0; j < cs.length; j++) j == k ? '＿' : cs[j]].join();
      return QItem(QKind.char, w: w, ask: shown, sub: w.p, say: w.h, opts: o, ans: i, q: 'c', of: of);
    }
    return null;
  }

  /// the meaning (and the scene's spot, when the word has one) → the word
  QItem? _word(Word w, {int of = -1}) {
    final (o, i) = _mix(w.h, _wrongWords(w, _words));
    if (o.length < optsLeast) return null;
    return QItem(QKind.word, w: w, ask: a.m1(w), say: w.h, opts: o, ans: i, q: 'm', of: of);
  }

  /// the word → its meaning (wrong meanings from the same wrong words)
  QItem? _mean(Word w, {int of = -1}) {
    final wrong = [
      for (final h in _wrongWords(w, _words))
        if (_words.where((x) => x.h == h).firstOrNull ?? LessonLex.of(a).byHan[h] case final x?) a.m1(x),
    ].where((m) => m.isNotEmpty && m != a.m1(w)).toSet().toList();
    final (o, i) = _mix(a.m1(w), wrong);
    if (o.length < optsLeast) return null;
    return QItem(QKind.mean, w: w, ask: w.h, sub: w.p, say: w.h, opts: o, ans: i, q: 'm', of: of);
  }

  /// the pattern: the chapter's trap (right vs wrong sentence), else its line with the key missing
  QItem? _pattern({int of = -1}) {
    final p = l.pattern;
    if (p == null) return null;
    final t = l.trap;
    if (t != null) {
      final (o, i) = _mix(t.right, [t.wrong]);
      // the meaning of this very sentence, or none: another sentence's meaning over it would mislead
      final m = l.make.where((m) => sameSentence(t.right, m.ok)).firstOrNull;
      final when = t.whenIn(a.lang);
      return QItem(QKind.pattern, ask: when.isNotEmpty ? when : m?.prompt ?? _trOf(t.right), opts: o, ans: i, q: 'p', of: of, why: t.whyIn(a.lang));
    }
    // the dialogue's line with the pattern, else its examples: the first where its key (or its match) shows
    String line = '', key = '';
    var at = -1;
    for (final z in [?l.patternLine?.zh, for (final e in p.eg) e.z]) {
      final sp = p.keySpanIn(z);
      final m = p.m?.firstMatch(z);
      final hit = sp != null && sp.$1.isNotEmpty
          ? sp
          : m != null && m.group(0)!.isNotEmpty
          ? (m.group(0)!, m.start)
          : null;
      if (hit == null) continue;
      if (key.isEmpty) (line, key, at) = (z, hit.$1, hit.$2);
      if (z.indexOf(hit.$1) != z.lastIndexOf(hit.$1)) continue; // the rest shows it too: another line if there is one
      (line, key, at) = (z, hit.$1, hit.$2);
      break;
    }
    if (key.isEmpty || at < 0) {
      // a pattern with no key to point at (a pattern of whole clauses): one of its examples in order
      final ex = p.eg.firstOrNull?.z;
      final ps = ex == null ? const <String>[] : LessonLex.of(a).pieces(ex);
      if (ps.length < 3) return null;
      return QItem(QKind.pattern, ask: p.formula, pieces: ps, claim: ex ?? '', q: 'p', of: of);
    }
    final wrong = {
      for (final g in l.ch.grammar)
        if (g.id != p.id) ...g.keys.where((k) => k.runes.length == key.runes.length && k != key && !Distinct.alike(k, key)),
    }.toList();
    if (wrong.isNotEmpty) {
      final (o, i) = _mix(key, wrong);
      final blanked = line.substring(0, at) + ('＿' * key.runes.length) + line.substring(at + key.length);
      return QItem(QKind.pattern, ask: blanked, opts: o, ans: i, q: 'p', of: of);
    }
    // no other key of the same length in the chapter: the line against itself without the key (an omission trap)
    // and with the key one place later (an order trap)
    final rest = line.substring(0, at) + line.substring(at + key.length);
    final moved = at + key.length < line.length && at + 1 <= rest.length
        ? rest.substring(0, at + 1) + key + rest.substring(at + 1)
        : key + rest;
    final (o, i) = _mix(line, {rest, moved}.where((x) => x != line).toList());
    if (o.length < optsLeast) return null;
    return QItem(QKind.pattern, opts: o, ans: i, q: 'p', of: of);
  }

  /// pieces of a sentence: the pattern's line first, then the learner's lines of the dialogue
  QItem? _order({String? text, int of = -1}) {
    final lex = LessonLex.of(a);
    final pool = [
      ?text,
      ?l.patternLine?.zh,
      for (final d in l.dialogue)
        if (d.learner) d.zh,
    ];
    for (final s in pool) {
      final ps = lex.pieces(s);
      if (ps.length < 3) continue;
      final w = l.wordsIn(s).firstOrNull;
      return QItem(QKind.order, w: w, ask: _trOf(s), pieces: ps, claim: s, q: 'c', of: of);
    }
    return null;
  }

  // the pattern's line may come from the chapter's other dialogue: its own meaning then, or the question had none
  String _trOf(String zh) => [...l.dialogue, ?l.patternLine].where((d) => d.zh == zh).firstOrNull?.tr ?? '';

  /// a question on the chapter's reading (HSK 4–6), the block's story line, or which answer fits the dialogue
  QItem? _story({int skip = 0}) {
    final st = l.story;
    if (st != null && st.qs.length > skip) {
      final k = st.qs[skip];
      final (o, i) = _shuffle(k.opts, k.ans);
      return QItem(QKind.story, ask: k.q.zh, sub: k.q.trIn(a.lang), opts: o, ans: i, claim: readingClaim, q: 'm');
    }
    final b = l.block.story;
    if (b != null && skip == 0) {
      final (o, i) = _shuffle(b.opts, b.ans);
      return QItem(QKind.story, ask: b.q.zh, sub: b.q.trIn(a.lang), opts: o, ans: i, q: 'm');
    }
    final qs = [for (final d in l.dialogue) if (!d.learner && d.part == 'zh') d];
    if (qs.isEmpty) return null;
    final q = qs[skip % qs.length];
    final right = l.dialogue.where((d) => d.learner && d.turn == q.turn).firstOrNull?.zh;
    if (right == null) return null;
    final wrong = [for (final d in l.dialogue) if (d.learner && d.turn != q.turn) d.zh];
    final (o, i) = _mix(right, wrong);
    if (o.length < optsLeast) return null;
    return QItem(QKind.story, ask: q.zh, sub: q.tr, say: q.zh, opts: o, ans: i, q: 'm');
  }

  /// a word's pinyin → its hanzi
  QItem? _pinyin(Word w, {int of = -1}) {
    if (w.p.isEmpty) return null;
    final (o, i) = _mix(w.h, _wrongWords(w, _words, heard: true));
    if (o.length < optsLeast) return null;
    return QItem(QKind.pinyin, w: w, ask: w.p, say: w.h, opts: o, ans: i, q: 'f', of: of);
  }

  /// up to four words with different meanings, to pair
  QItem? _match(List<Word> ws) {
    final pick = <Word>[];
    for (final w in ws) {
      final m = a.m1(w);
      if (m.isEmpty || pick.any((x) => Distinct.sameMeaning(a, x, w))) continue;
      pick.add(w);
      if (pick.length == matchMost) break;
    }
    if (pick.length < 3) return null;
    return QItem(QKind.match, ws: pick, q: 'm');
  }

  /// a quick round: the meaning of up to four more words
  QItem? _speed(List<Word> ws) {
    final ps = [for (final w in ws) ?_mean(w)].take(speedMost).toList();
    if (ps.length < 3) return null;
    return QItem(QKind.speed, parts: ps, ws: [for (final p in ps) p.w!], q: 'm');
  }

  /// a chapter word to take out of [z]: one the learner cannot read back from the page, neither from the rest of the
  /// line nor from [beside] (QA M11: 感冒 stood twice in one line). With [any] the first word will do.
  Word? _hidden(String z, {String beside = '', bool any = false, bool wide = false}) => l
      .wordsIn(z, among: wide ? _levelWordsOf(z) : null)
      .where((w) => _whole(z, w.h) && (any || !'${z.replaceFirst(w.h, ' ')} $beside'.contains(w.h)))
      .firstOrNull;

  /// every word of [z] of two characters or more, up to the chapter's level
  Iterable<Word> _levelWordsOf(String z) => [
        for (final (_, w) in LessonLex.of(a).cut(z))
          if (w != null && w.h.length > 1 && w.l <= _lv && w.h != '你好' && w.h != '没有') w,
      ];

  /// [h] stands in [z] as a word of its own, not as a part of another (算 in 打算, 满 in 满意, 印 in 印尼)
  bool _whole(String z, String h) {
    final cut = LessonLex.of(a).cut(z);
    for (final (i, (t, _)) in cut.indexed) {
      if (t != h) continue;
      final next = i + 1 < cut.length ? cut[i + 1] : ('', null);
      if (h.length > 1 || next.$2 != null || !RegExp(r'^[\u4E00-\u9FFF]$').hasMatch(next.$1)) return true;
    }
    return false;
  }

  /// a line of the learner's (or the dialogue's) with one chapter word missing; the bank is that word and others
  QItem? _gap({Set<String> skip = const {}}) {
    for (final any in [false, true]) {
      for (final d in l.dialogue) {
        if (d.zh.isEmpty || skip.contains(d.zh) || skip.contains(d.zh.replaceAll(RegExp(r'[，。？！]'), ''))) continue;
        final w = _hidden(d.zh, any: any);
        if (w == null) continue;
        final (o, i) = _mix(w.h, _wrongFor(w, d.zh));
        if (o.length < optsLeast) continue;
        return QItem(QKind.gap, w: w, ask: d.zh.replaceFirst(w.h, '＿' * w.h.runes.length), say: d.zh, opts: o, ans: i, q: 'f');
      }
    }
    return null;
  }

  /// the other person's line and the learner's answer to it with a chapter word missing
  QItem? _fill() {
    for (final (any, wide) in [(false, false), (false, true), (true, false)]) {
      for (final d in l.dialogue) {
        if (!d.learner || d.zh.isEmpty) continue;
        final q = l.dialogue.where((x) => !x.learner && x.turn == d.turn && x.talkId == d.talkId).firstOrNull;
        if (q == null) continue;
        final w = _hidden(d.zh, beside: q.zh, any: any, wide: wide);
        if (w == null) continue;
        final (o, i) = _mix(w.h, _wrongFor(w, d.zh));
        if (o.length < optsLeast) continue;
        return QItem(QKind.fill, w: w, ask: q.zh, sub: q.tr, claim: d.zh, say: q.zh, opts: o, ans: i, q: 'f');
      }
    }
    return null;
  }

  /// the sentence with the word put into gap [k]
  static String droppedIn(List<String> pieces, String key, int k) => [...pieces.take(k), key, ...pieces.skip(k)].join();

  /// places where a pattern's word is right as well as in the dialogue's line (29 Dec 2026, every chapter read):
  /// 你最近看起来身体特别好 = 看起来你最近身体特别好
  static List<String> dropsToo(List<String> pieces, String key, int at) => [
        for (var k = 0; k <= pieces.length; k++)
          if (k != at && _dropToo.any(droppedIn(pieces, key, k).contains)) droppedIn(pieces, key, k),
      ];
  static const _dropToo = ['看起来你最近', '你看起来最近', '名字也就是说只用', '说甚至已经', '早上特别是没有', '他因为太累了', '时候就看一下桌子好了', '其实每天睡前陪孩子'];

  /// the pattern's line in pieces without its key word: which gap does it go in
  QItem? _drop() {
    final p = l.pattern;
    final line = l.patternLine?.zh;
    if (p == null || line == null) return null;
    final sp = p.keySpanIn(line);
    if (sp == null || sp.$1.isEmpty) return null;
    final (key, at) = sp;
    final before = line.substring(0, at), after = line.substring(at + key.length);
    final lex = LessonLex.of(a);
    // a side of one word stays one piece (pieces want two words or more); punctuation is dropped like in pieces
    List<String> side(String x) {
      final bare = x.replaceAll(RegExp(r'[，。？！、,.?!：:；;“”"\s]'), '');
      if (bare.isEmpty) return const [];
      final ps = lex.pieces(x, most: 3, least: 1);
      return ps.join() == bare ? ps : [bare];
    }

    final b = side(before);
    final c = side(after);
    if (b.length + c.length < 2) return null;
    final ps = [...b, ...c];
    return QItem(QKind.drop, ask: key, pieces: ps, ans: b.length, ok: dropsToo(ps, key, b.length), claim: line, q: 'p');
  }

  /// a line of the dialogue → its translation, among other lines' (HSK 4+)
  QItem? _trans() {
    final ls = [for (final d in l.dialogue) if (d.zh.isNotEmpty && d.tr.isNotEmpty) d];
    if (ls.length < 3) return null;
    final d = ls[_r.nextInt(ls.length)];
    final (o, i) = _mix(d.tr, [for (final x in ls) if (x.tr != d.tr) x.tr]);
    if (o.length < optsLeast) return null;
    return QItem(QKind.trans, ask: d.zh, say: d.zh, opts: o, ans: i, q: 'm');
  }

  /// three lines of the dialogue in a row, to put in order
  QItem? _lines() {
    final ls = [for (final d in l.dialogue) if (d.zh.isNotEmpty) d.zh];
    if (ls.length < 4) return null;
    final from = _r.nextInt(ls.length - 2);
    final ps = ls.sublist(from, from + 3);
    if (ps.toSet().length < 3) return null;
    return QItem(QKind.lines, pieces: ps, q: 'c');
  }

  /// a question of the dialogue with an answer that is (or is not) the one said: true or false
  QItem? _tf() {
    final qs = [for (final d in l.dialogue) if (!d.learner && d.part == 'zh') d];
    if (qs.length < 2) return null;
    final q = qs[_r.nextInt(qs.length)];
    final right = l.dialogue.where((d) => d.learner && d.turn == q.turn && d.talkId == q.talkId).firstOrNull?.zh;
    final others = [for (final d in l.dialogue) if (d.learner && d.turn != q.turn && d.zh != right) d.zh];
    if (right == null) return null;
    final truth = others.isEmpty || _r.nextBool();
    final claim = truth ? right : others[_r.nextInt(others.length)];
    return QItem(QKind.tf, ask: q.zh, sub: q.tr, claim: claim, opts: [a.t.lsTrue, a.t.lsFalse], ans: truth ? 0 : 1, q: 'm');
  }

  /// a short line of this chapter's dialogue (dikte.json), heard, to type as pinyin
  QItem? _dict() {
    final mine = {for (final d in l.dialogue) d.talkId};
    bool fits(DikteLine x) => x.hanzi.length >= dictLeastHan && x.hanzi.length <= dictMostHan;
    // a whole short line first; else one sentence of a longer line
    final pool = [
      for (final x in Dikte.lines)
        if (mine.contains(x.talkId))
          for (final y in fits(x) ? [x] : x.parts().where(fits))
            if (a.lm.said(y.zh, '')) y,
    ];
    if (pool.isEmpty) return null;
    final x = pool[_r.nextInt(pool.length)];
    // the answer (its syllables) stays in [dk]: a dictation shows nothing of what is typed
    return QItem(QKind.dict, say: x.zh, dk: x, q: 'l');
  }

  /// a due old word (not of this chapter): its meaning, wrong ones from the other due words and its look-alikes
  QItem? _due(Word w) {
    final wrong = <String>[
      for (final s in a.lm.similar(w))
        if (s.l <= _lv && !Distinct.sameMeaning(a, s, w)) a.m1(s),
      for (final d in l.due)
        if (d.id != w.id && !Distinct.sameMeaning(a, d, w)) a.m1(d),
    ].where((m) => m.isNotEmpty && m != a.m1(w)).toSet().toList();
    final (o, i) = _mix(a.m1(w), wrong);
    if (o.length < optsLeast) return null;
    return QItem(QKind.mean, w: w, ask: w.h, sub: w.p, say: w.h, opts: o, ans: i, q: 'm');
  }

  /// the answer to one of the dialogue's lines (typed or spoken)
  /// Cari di adegan: up to [sceneMost] things of the chapter's place to find in its picture, in a mixed order
  QItem? _scene() {
    final hs = [for (final s in l.spots.values) if (s.h.isNotEmpty) s.h]..shuffle(_r);
    if (hs.length < sceneLeast) return null;
    return QItem(QKind.scene, pieces: hs.take(sceneMost).toList(), q: 'm');
  }

  /// Pesan singkat: the block's message, what it says among two other messages of the level ([QItem.claim]: 你's
  /// reply, shown after); none when the level has too few messages to choose from
  QItem? _msg() {
    final m = l.block.msg;
    if (m == null || m.zh.isEmpty) return null;
    final right = m.trIn(a.lang);
    final others = [
      for (final e in (LessonBook.cur?.blocks ?? const <String, LessonBlock>{}).entries)
        if (e.key != l.ch.id && e.key.startsWith('${l.ch.id.split('-').first}-') && e.value.msg != null)
          e.value.msg!.trIn(a.lang),
    ]..removeWhere((x) => x.isEmpty || x == right);
    others.sort();
    others.shuffle(_r);
    final (o, i) = _mix(right, others.take(optsMost - 2).toList());
    if (o.length < 3) return null;
    return QItem(QKind.msg, ask: m.zh, sub: m.py, say: m.zh, opts: o, ans: i, claim: l.block.reply?.zh ?? '', q: 'm');
  }

  /// Kejutan: the new moment's line, heard, then answered (accepted by its keywords)
  QItem? _surprise() {
    final t = l.situation;
    if (t.prompt.zh.isEmpty || t.kw.isEmpty || t.prompt.zh == l.reply.prompt.zh) return null;
    // HSK 1–2 and BCT build the answer from tiles, as in 写: a beginner has no Chinese keyboard on the phone yet
    final ps = writeTiles(l) ? LessonLex.of(a).pieces(t.model.zh) : const <String>[];
    return QItem(QKind.surprise, ask: t.prompt.zh, sub: t.prompt.trIn(a.lang), say: t.prompt.zh, task: t,
        pieces: ps.length < 2 ? const [] : ps, q: 'f');
  }

  /// picture items heard: HSK 1–3 up to 2, HSK 4–6 one (the content's own counts)
  static const picHearMost = 2, picHearMostHigh = 1;

  /// Dengar & pilih gambar: the block's lines, each with its word (graded by sound when it is a word of the list)
  List<QItem> _picHear() {
    final most = _lv >= 4 && !l.isBct ? picHearMostHigh : picHearMost;
    final lex = LessonLex.of(a);
    return [
      for (final p in l.block.picHear.where((p) => VoicePack.instance.hasClip(p.clip ?? '') || a.lm.said(p.line.zh, '')).take(most))
        QItem(QKind.picHear,
            w: lex.byHan[p.opts[p.ans]],
            say: p.line.zh,
            sub: p.line.trIn(a.lang),
            opts: p.opts,
            ans: p.ans,
            clip: p.clip ?? '',
            why: p.whyIn(a.lang),
            q: 'l'),
    ];
  }

  /// picture questions in the 懂 stage
  static const seeMost = 2;

  QItem _see(LSee x) {
    final (o, i) = _mix(x.opts.first, x.opts.sublist(1));
    return QItem(QKind.see, claim: '${l.ch.id}-${x.pic}', opts: o, ans: i, why: x.whyIn(a.lang), q: 'm');
  }

  QItem? _seePattern() {
    final all = l.block.patPics;
    if (all.isEmpty) return null;
    final k = _r.nextInt(all.length);
    final (o, i) = _mix(all[k].zh, [for (final x in all) if (x != all[k]) x.zh]);
    return QItem(QKind.see, claim: '${l.ch.id}-p${k + 1}', opts: o, ans: i, why: all[k].trIn(a.lang), q: 'm');
  }

  /// Baca email / pengumuman: one question per `nq:` line of the block's notice
  List<QItem> _notice() {
    final n = l.block.notice;
    if (n == null) return const [];
    return [
      for (final x in n.qs) QItem(QKind.notice, ask: x.ask.q.zh, sub: x.ask.q.trIn(a.lang), opts: x.ask.opts, ans: x.ask.ans,
          why: x.whyIn(a.lang), q: 'm'),
    ];
  }

  /// Gambar + kata → kalimat: the picture's word and the given word (graded by recall when it is a word of the list)
  QItem? _picBuild() {
    final b = l.block.picBuild;
    if (b == null) return null;
    return QItem(QKind.picBuild,
        w: LessonLex.of(a).byHan[b.word], ask: b.word, claim: b.pic, sub: b.model.trIn(a.lang), ok: b.ok,
        why: b.whyIn(a.lang), q: 'f');
  }

  /// a sentence of its own with the picture's word and the given word: more than the two words, Chinese only
  static bool picBuildFits(String text, String pic, String word) {
    final x = text.replaceAll(RegExp(r'[\s，。？！、,.?!：:；;“”"]'), '');
    if (!x.contains(pic) || !x.contains(word) || RegExp(r'[A-Za-z0-9]').hasMatch(x)) return false;
    return x.runes.length >= pic.runes.length + word.runes.length + 2;
  }

  QItem _reply(OpenTask t, {int of = -1}) =>
      QItem(QKind.reply, ask: t.prompt.zh, sub: t.prompt.trIn(a.lang), say: t.prompt.zh, task: t, q: 'f', of: of);

  // ---------------------------------------------------------------- the two quizzes
  void _full(bool canHear) {
    final ws = _weak(_words);
    final used = <String>{};

    QItem? withWord(QItem? Function(Word) f) {
      for (final w in ws) {
        if (used.contains(w.id)) continue;
        final q = f(w);
        if (q != null) {
          used.add(w.id);
          return q;
        }
      }
      return null;
    }

    final out = <QItem?>[
      withWord((w) => _listen(w, canHear)), // sound
      withWord(_tone), // tone
      withWord(_char), // character
      withWord(_word), // word
      _pattern() ?? withWord(_mean), // pattern
      _order(), // no options
      (l.due.isNotEmpty ? _due(l.due.first) : null) ?? _story(), // story or a due word
      _reply(l.reply), // no options
    ];
    items.addAll(out.whereType<QItem>());
    // fill what a short chapter could not give, from its words and its dialogue
    for (var k = 1; items.length < size && k <= size; k++) {
      final q = withWord(_mean) ?? _story(skip: k);
      if (q == null) break;
      items.add(q);
    }
  }

  /// the revisit asks what the 好 seal wants: the chapter's words not strong yet (at least [revisitSize], at most
  /// [revisitMost]), its pattern, and the answer to the message
  void _revisit(bool canHear) {
    final met = [for (final w in _words) if (lessonLevelOf(a, w) >= 0) w];
    final ws = _weak(met.length >= optsLeast ? met : _words);
    final shaky = ws.where((w) => lessonLevelOf(a, w) < revisitStrong).length;
    final most = math.max(revisitSize, math.min(revisitMost, shaky));
    final forms = <QItem? Function(Word)>[(w) => _listen(w, canHear), _mean, _word, _char];
    var f = 0;
    for (final w in ws) {
      if (items.length >= most) break;
      for (var n = 0; n < forms.length; n++) {
        final q = forms[(f + n) % forms.length](w);
        if (q != null) {
          items.add(q);
          f++;
          break;
        }
      }
    }
    final p = _ownPattern() ?? _pattern();
    if (p != null) items.add(p);
    items.add(_order() ?? _reply(l.situation));
    items.add(_reply(l.reply));
  }

  /// a sentence of the learner's own with the pattern, in pieces where the chapter gives them
  QItem? _ownPattern() {
    if (l.pattern == null) return null;
    final ms = [for (final m in l.make) if (m.ok.isNotEmpty) m];
    final m = ms.where((m) => m.pieces.isNotEmpty).firstOrNull ?? ms.firstOrNull;
    return m == null ? null : QItem(QKind.make, ask: m.prompt, pieces: m.pieces, ok: m.ok, q: m.pieces.isEmpty ? 'f' : 'c');
  }

  // ---------------------------------------------------------------- answering
  int get openCount => items.where((q) => q.open).length;

  /// right and wrong of a pairing or a quick round, as answered ("1" right, "0" wrong, in order)
  static String marks(List<bool> ok) => [for (final x in ok) x ? '1' : '0'].join();

  bool isRight(QItem q, {int pick = -1, String text = ''}) => _isRight(owner?[q] ?? l, q, pick, text);

  static bool _isRight(Lesson l, QItem q, int pick, String text) => switch (q.kind) {
    QKind.match || QKind.speed || QKind.scene => text.isNotEmpty && '0'.allMatches(text).length <= marksSlack,
    QKind.drop => pick == q.ans || pick >= 0 && q.ok.contains(droppedIn(q.pieces, q.ask, pick)),
    QKind.dict => q.dk != null && markPinyin(q.dk!, text).every((m) => m == SylMark.right),
    QKind.make => sameSentence(text, q.ok) ||
        (q.pieces.isNotEmpty
            ? text == q.whole || q.ok.any((o) => tileOrders(o).contains(text)) || tileOrders(q.whole).contains(text)
            : (l.pattern?.fits(text) ?? false) && text.runes.length >= 3),
    QKind.lines => text == q.whole,
    _ when q.pieces.isNotEmpty =>
      text == q.whole ||
          tileOrders(
            q.kind == QKind.surprise
                ? (q.task?.model.zh ?? (q.claim.isNotEmpty ? q.claim : q.whole))
                : (q.claim.isNotEmpty ? q.claim : q.whole),
          ).contains(text),
    QKind.reply || QKind.surprise => q.task?.accepts(text) ?? false,
    QKind.picBuild => sameSentence(text, q.ok) || picBuildFits(text, q.claim, q.ask),
    QKind.shadow => false,
    _ => pick == q.ans,
  };

  /// one answer to item [i] (in [items]); grades the item's word (and the pattern) and returns right or wrong
  bool answer(int i, {int pick = -1, String text = '', bool spoken = false}) {
    final q = items[i];
    l = owner?[q] ?? l;
    final ok = isRight(q, pick: pick, text: text);
    final g = LessonGrader(a);
    if (q.kind == QKind.reply || q.kind == QKind.surprise) {
      final ws = l.wordsIn(text);
      if (ok) g.used(ws, spoken: spoken);
      if (ok && l.pattern != null && l.pattern!.fits(text)) LessonMarks.patternUsed(a, l.pattern!.id);
    } else if (q.kind == QKind.make) {
      if (ok) {
        l.evidence.patternUsed = true;
        if (l.pattern != null) LessonMarks.patternUsed(a, l.pattern!.id);
        g.used(l.wordsIn(text));
      }
      if (l.pattern != null) a.gprog.answer(l.pattern!.id, ok);
    } else if (q.kind == QKind.match || q.kind == QKind.speed) {
      for (var k = 0; k < q.ws.length && k < text.length; k++) {
        g.quiz(q.ws[k], ok: text[k] == '1', q: 'm');
      }
    } else if (q.kind == QKind.scene) {
      // a thing found is its word known by meaning (a thing that is no word of the list grades nothing)
      final lex = LessonLex.of(a);
      for (var k = 0; k < q.pieces.length && k < text.length; k++) {
        final w = lex.byHan[q.pieces[k]];
        if (w != null) g.quiz(w, ok: text[k] == '1', q: 'm');
      }
    } else if (q.kind == QKind.msg) {
      for (final w in l.wordsIn(q.ask)) {
        g.quiz(w, ok: ok, q: 'm');
      }
    } else if (q.kind == QKind.dict) {
      for (final w in l.wordsIn(q.say)) {
        g.quiz(w, ok: ok, q: 'l');
      }
    } else if (q.w != null) {
      g.quiz(q.w!, ok: ok, q: q.kind == QKind.order && spoken ? 's' : q.q);
    }
    if (q.kind == QKind.drop && l.pattern != null) a.gprog.answer(l.pattern!.id, ok);
    if (q.kind == QKind.pattern && l.pattern != null) {
      a.gprog.answer(l.pattern!.id, ok);
      if (ok && l.revisit) LessonMarks.patternUsed(a, l.pattern!.id);
    }
    final root = q.of < 0 ? i : q.of;
    (q.of < 0 ? first : redo)[root] = ok;
    return ok;
  }

  /// the redo round: each wrong question once more, in another form
  List<QItem> redoRound({bool canHear = true}) {
    final out = <QItem>[];
    for (final e in first.entries.where((e) => !e.value)) {
      final q = items[e.key];
      final orig = owner?[q] ?? l;
      l = orig;
      final w = q.w;
      final other = switch (q.kind) {
        QKind.listen => w == null ? null : _mean(w, of: e.key),
        QKind.tone => w == null ? null : (canHear ? _listen(w, true, of: e.key) : _mean(w, of: e.key)),
        QKind.char || QKind.mean => w == null ? null : _word(w, of: e.key),
        QKind.word => w == null ? null : _mean(w, of: e.key),
        QKind.pattern => _order(text: orig.trap?.right, of: e.key),
        QKind.order => _reply(orig.situation, of: e.key),
        QKind.story => _order(of: e.key),
        QKind.reply => _order(text: q.task?.model.zh, of: e.key),
        QKind.make || QKind.shadow => null,
        QKind.pinyin => w == null ? null : _word(w, of: e.key),
        QKind.match || QKind.speed || QKind.gap || QKind.fill || QKind.drop || QKind.trans || QKind.lines || QKind.tf ||
        QKind.dict || QKind.scene || QKind.msg || QKind.picHear || QKind.notice || QKind.picBuild || QKind.see => null,
        QKind.surprise => _order(text: q.task?.model.zh, of: e.key),
      };
      final next = other ?? QItem(q.kind, w: q.w, ask: q.ask, sub: q.sub, say: q.say, opts: q.opts, ans: q.ans,
          pieces: q.pieces, task: q.task, ok: q.ok, q: q.q, ws: q.ws, parts: q.parts, dk: q.dk, claim: q.claim, why: q.why, clip: q.clip, of: e.key);
      if (owner != null) owner![next] = orig;
      out.add(next);
    }
    items.addAll(out);
    return out;
  }

  /// the score, 0–100: right the first time counts 1; the redo round only teaches (see [redoWorth])
  int get score {
    final n = first.length;
    if (n == 0) return 0;
    var s = 0.0;
    first.forEach((i, ok) => s += ok ? 1 : (redo[i] == true ? redoWorth : 0));
    return (s * 100 / n).round();
  }

  /// the part of the chapter a question checks: 0 sound, 1 character, 2 word, 3 pattern (and sentence order),
  /// 4 the story and own answers
  static int partOf(QKind k) => switch (k) {
    QKind.listen || QKind.tone => 0,
    QKind.char => 1,
    QKind.word || QKind.mean => 2,
    QKind.pattern || QKind.order || QKind.make => 3,
    QKind.story || QKind.reply => 4,
    QKind.shadow || QKind.dict => 0,
    QKind.pinyin => 1,
    QKind.match || QKind.speed || QKind.gap || QKind.scene => 2,
    QKind.drop => 3,
    QKind.fill || QKind.trans || QKind.lines || QKind.tf || QKind.msg || QKind.surprise || QKind.notice || QKind.see => 4,
    QKind.picHear => 0,
    QKind.picBuild => 3,
  };

  static const parts = 5;

  /// per part (see [partOf]): questions right in the end (first try or the redo) and questions asked
  List<(int, int)> get byPart {
    final ok = List.filled(parts, 0), n = List.filled(parts, 0);
    first.forEach((i, right) {
      final k = partOf(items[i].kind);
      n[k]++;
      if (right || redo[i] == true) ok[k]++;
    });
    return [for (var k = 0; k < parts; k++) (ok[k], n[k])];
  }

  /// the words answered wrong (both tries), for the close
  List<Word> get missed => [
    for (final e in first.entries)
      if (!e.value && redo[e.key] != true && items[e.key].w != null) items[e.key].w!,
  ];
}
