/// The guided lesson's content (2.1 "Bab Hidup", docs/bab-hidup.md): the hand-written block of a chapter
/// (`content/lesson/<level>.txt` → assets/data/lesson.json, tool/make_lesson.py) and the HSK 4–6 graded readings
/// (content/story → assets/data/story.json, tool/make_story.py). Both are optional: a missing or broken file means
/// no blocks, and the lesson is built from the dialogues, words and grammar the app already has.
library;


import 'package:flutter/services.dart' show AssetBundle;
import '../../data/json_off.dart';

Map<String, String> _tr(Object? o) =>
    o is Map ? {for (final e in o.entries) if (e.value is String) '${e.key}': e.value as String} : const {};

List<String> _strs(Object? o) => o is List ? [for (final x in o) if (x is String && x.isNotEmpty) x] : const [];

String _in(Map<String, String> m, String lang) => m[lang] ?? m['en'] ?? m['id'] ?? '';

/// a Chinese line with its pinyin and translations
class LLine {
  final String zh, py;
  final Map<String, String> tr;

  /// who says it (a cast id), when known
  final String? who;
  const LLine(this.zh, this.py, this.tr, {this.who});

  static LLine? of(Object? o) {
    if (o is! Map || o['zh'] is! String || (o['zh'] as String).isEmpty) return null;
    return LLine(o['zh'] as String, o['py'] is String ? o['py'] as String : '', _tr(o['tr']),
        who: o['who'] is String ? o['who'] as String : null);
  }

  String trIn(String lang) => _in(tr, lang);
}

/// a word at a point of the scene (step 1): x, y in 0..1 of the picture
class LSpot {
  final String h;
  final double x, y;
  const LSpot(this.h, this.x, this.y);
}

/// step 3's own sentence: a situation (in the learner's language) and the accepted answers
class LMake {
  final Map<String, String> tr;
  final List<String> ok;
  const LMake(this.tr, this.ok);
  String trIn(String lang) => _in(tr, lang);
}

/// a learner's trap of the chapter's pattern (kind: avoid order overgen omit choice)
class LTrap {
  final String kind, wrong, right;
  final Map<String, String> why;

  /// the situation the right sentence answers, for a trap whose other sentence is good Chinese for another situation
  /// (送上去 / 送上来): the question asks it, or both choices were right. Empty = the wrong one is wrong anywhere.
  final Map<String, String> when;
  const LTrap(this.kind, this.wrong, this.right, this.why, [this.when = const {}]);
  String whyIn(String lang) => _in(why, lang);
  String whenIn(String lang) => _in(when, lang);
}

/// a comprehension question: the question, three short options and the right one (0–2)
class LAsk {
  final LLine q;
  final List<String> opts;
  final int ans;
  const LAsk(this.q, this.opts, this.ans);

  static LAsk? of(Object? o, {String optKey = 'opts', String ansKey = 'ans'}) {
    final q = LLine.of(o);
    if (q == null || o is! Map) return null;
    final opts = _strs(o[optKey]);
    final a = o[ansKey];
    if (opts.length < 2 || a is! num || a < 0 || a >= opts.length) return null;
    return LAsk(q, opts, a.toInt());
  }
}

/// another right answer for the learner's turn [turn] of the chapter's first dialogue, and how the other person
/// answers it (voiced as `<talkId>-<turn>-re<k>`, k = its place among the turn's picks)
class LPick {
  final int turn;
  final LLine say, back;
  const LPick(this.turn, this.say, this.back);

  static LPick? of(Object? o) {
    if (o is! Map || o['t'] is! num) return null;
    final say = LLine.of(o['say']), back = LLine.of(o['back']);
    if (say == null || back == null) return null;
    return LPick((o['t'] as num).toInt(), say, back);
  }
}

/// a picture item (content v2, plan v8): one of the chapter's dialogue lines heard, then the word's picture picked
/// among three ([opts] words with a word picture, [ans] the one the line says); [clip] its voice-pack clip, if any
class LPicHear {
  final LLine line;
  final List<String> opts;
  final int ans;
  final Map<String, String> why;
  final String? clip;
  const LPicHear(this.line, this.opts, this.ans, this.why, {this.clip});

  static LPicHear? of(Object? o) {
    final line = LLine.of(o);
    if (line == null || o is! Map) return null;
    final opts = _strs(o['opts']);
    final a = o['ans'];
    if (opts.length < 2 || a is! num || a < 0 || a >= opts.length) return null;
    return LPicHear(line, opts, a.toInt(), _tr(o['why']), clip: o['clip'] is String ? o['clip'] as String : null);
  }

  String whyIn(String lang) => _in(why, lang);
}

/// where a word is in the chapter's story pictures: the picture (1–4, p1–p3) and the ring around the thing (x, y as
/// 0..1 of the picture; rx, ry as parts of its width); no ring = the whole picture says it
class PicMark {
  final String pic;
  final double x, y, rx, ry;

  /// the dialogue's line that holds its hanzi means something else (地铁站 for 站 "stand"): its own example is read
  final bool own;
  const PicMark(this.pic, [this.x = 0, this.y = 0, this.rx = 0, this.ry = 0, this.own = false]);
  bool get ring => rx > 0;

  static PicMark? of(Object? o) {
    if (o is! List || o.isEmpty || o.first is! String) return null;
    final n = [for (final v in o.skip(1)) if (v is num) v.toDouble()];
    final own = o.last == 'own';
    if (n.isEmpty) return PicMark(o.first as String, 0, 0, 0, 0, own);
    if (n.length < 3) return null;
    return PicMark(o.first as String, n[0], n[1], n[2], n.length > 3 ? n[3] : n[2], own);
  }
}

/// a question on a story picture: three sentences, the first says what it shows
class LSee {
  final String pic;
  final List<String> opts;
  final Map<String, String> why;
  const LSee(this.pic, this.opts, this.why);
  static LSee? of(Object? o) {
    if (o is! Map || o['pic'] is! String) return null;
    final opts = _strs(o['opts']);
    return opts.length < 3 ? null : LSee(o['pic'] as String, opts, _tr(o['why']));
  }

  String whyIn(String lang) => _in(why, lang);
}

/// a question on a notice or an email, with why the answer is right
class LNoticeQ {
  final LAsk ask;
  final Map<String, String> why;
  const LNoticeQ(this.ask, this.why);
  String whyIn(String lang) => _in(why, lang);
}

/// an email (from a cast id) or a notice (from a role's hanzi: 房东, 银行…) to read, HSK 4–6 (`notice:`, `nbody:`,
/// `nq:`); answered with 1–2 questions
class LNotice {
  /// 'email' or 'notice'
  final String kind;
  final String who;
  final String title;
  final Map<String, String> titleTr;
  final LLine body;
  final List<LNoticeQ> qs;
  const LNotice(this.kind, this.who, this.title, this.titleTr, this.body, this.qs);

  bool get email => kind == 'email';
  String titleIn(String lang) => _in(titleTr, lang);

  static LNotice? of(Object? head, Object? body, Object? qs) {
    final b = LLine.of(body);
    if (head is! Map || b == null || head['who'] is! String) return null;
    final t = head['title'];
    final title = t is Map && t['zh'] is String ? t['zh'] as String : '';
    final list = [
      for (final q in (qs is List ? qs : const []))
        if (LAsk.of(q) case final a?) LNoticeQ(a, _tr((q as Map)['why'])),
    ];
    if (title.isEmpty || list.isEmpty) return null;
    return LNotice(head['kind'] == 'email' ? 'email' : 'notice', head['who'] as String, title,
        t is Map ? _tr(t['tr']) : const {}, b, list);
  }
}

/// a word picture and a given word into one sentence (HSK 4–6, step 写, `picbuild:`): [model] and the other
/// accepted sentences [ok] (model first) each say both
class LPicBuild {
  final String pic, word;
  final LLine model;
  final List<String> ok;
  final Map<String, String> why;
  const LPicBuild(this.pic, this.word, this.model, this.ok, this.why);

  static LPicBuild? of(Object? o) {
    final m = LLine.of(o);
    if (m == null || o is! Map || o['pic'] is! String || o['word'] is! String) return null;
    final ok = _strs(o['ok']);
    return LPicBuild(o['pic'] as String, o['word'] as String, m, ok.isEmpty ? [m.zh] : ok, _tr(o['why']));
  }

  String whyIn(String lang) => _in(why, lang);
}

/// one chapter's hand-written block (every field optional)
class LessonBlock {
  final String? scene;

  /// who speaks the other part of the chapter dialogue (content/story/voices.tsv): the role-play and shadowing show
  /// them, so the picture matches the voice
  final String? talk;

  /// who speaks the other part of each of the chapter's dialogues, by dialogue id: a cast member, or an unnamed
  /// stranger `role:<hanzi>:<m|f>` (a doctor, a clerk, a landlord) whose voice is outside the cast
  final Map<String, String> talks;
  final List<String> cast;
  final Map<String, String> narr, task;
  final LLine? tryLine;
  final List<String> kw;
  final List<LSpot> spots;
  final String? pat;
  final List<LMake> make;
  final List<LTrap> traps;
  final LLine? msg, reply, newLine;

  /// an example answer to [newLine] (`nreply:`, fix-3.0): the surprise task's model, shown in its feedback
  final LLine? newReply;
  final List<String> rkw, nkw, allow;
  final List<List<String>> pairs;
  final LAsk? story;
  final List<LPick> picks;

  /// the picture items (content v2): lines to hear and pick a picture for, a notice or email, a picture + word
  final List<LPicHear> picHear;
  final LNotice? notice;
  final LPicBuild? picBuild;

  /// the story pictures: a word's place in them, questions on them, the pattern's three phrases
  final Map<String, PicMark> marks;
  final List<LSee> see;
  final List<LLine> patPics;

  /// the art template the scene picture is drawn on (artlib/scenes.py, written by make_lesson.py), and the block's
  /// own name for the place (`place:` id/en/th/vi/zh); the 景 step names the place the picture shows (round 2)
  final String? art;
  final Map<String, String> placeName;

  const LessonBlock({
    this.scene,
    this.talk,
    this.talks = const {},
    this.cast = const [],
    this.narr = const {},
    this.task = const {},
    this.tryLine,
    this.kw = const [],
    this.spots = const [],
    this.pat,
    this.make = const [],
    this.traps = const [],
    this.msg,
    this.reply,
    this.newLine,
    this.newReply,
    this.rkw = const [],
    this.nkw = const [],
    this.allow = const [],
    this.pairs = const [],
    this.story,
    this.picks = const [],
    this.picHear = const [],
    this.notice,
    this.picBuild,
    this.marks = const {},
    this.see = const [],
    this.patPics = const [],
    this.art,
    this.placeName = const {},
  });

  static const empty = LessonBlock();

  factory LessonBlock.fromJson(Map j) => LessonBlock(
    scene: j['scene'] is String ? j['scene'] as String : null,
    talk: j['talk'] is String ? j['talk'] as String : null,
    talks: {
      if (j['talks'] case final Map m)
        for (final e in m.entries)
          if (e.key is String && e.value is String) e.key as String: e.value as String,
    },
    cast: _strs(j['cast']),
    narr: _tr(j['narr']),
    task: _tr(j['task']),
    tryLine: LLine.of(j['try']),
    kw: _strs(j['kw']),
    spots: [
      for (final s in (j['spot'] is List ? j['spot'] as List : const []))
        if (s is List && s.length == 3 && s[0] is String && s[1] is num && s[2] is num)
          LSpot(s[0] as String, (s[1] as num).toDouble().clamp(0, 1), (s[2] as num).toDouble().clamp(0, 1)),
    ],
    pat: j['pat'] is String ? j['pat'] as String : null,
    make: [
      for (final m in (j['make'] is List ? j['make'] as List : const []))
        if (m is Map && _strs(m['ok']).isNotEmpty) LMake(_tr(m['tr']), _strs(m['ok'])),
    ],
    traps: [
      for (final t in (j['trap'] is List ? j['trap'] as List : const []))
        if (t is Map && t['wrong'] is String && t['right'] is String)
          LTrap('${t['k'] ?? 'choice'}', t['wrong'] as String, t['right'] as String, _tr(t['why']), _tr(t['when'])),
    ],
    picks: [for (final p in (j['pick'] is List ? j['pick'] as List : const [])) ?LPick.of(p)],
    art: j['art'] is String ? j['art'] as String : null,
    placeName: {
      if (j['place'] case final Map m)
        for (final e in m.entries)
          if (e.key is String && e.value is String) e.key as String: e.value as String,
    },
    msg: LLine.of(j['msg']),
    reply: LLine.of(j['reply']),
    newLine: LLine.of(j['new']),
    newReply: LLine.of(j['nreply']),
    rkw: _strs(j['rkw']),
    nkw: _strs(j['nkw']),
    allow: _strs(j['allow']),
    pairs: [
      for (final p in (j['pair'] is List ? j['pair'] as List : const []))
        if (_strs(p).length >= 2) _strs(p),
    ],
    story: LAsk.of(j['story']),
    picHear: [for (final x in (j['pickpic'] is List ? j['pickpic'] as List : const [])) ?LPicHear.of(x)],
    notice: LNotice.of(j['notice'], j['nbody'], j['nq']),
    picBuild: LPicBuild.of(j['picbuild']),
    marks: {
      if (j['mark'] case final Map m)
        for (final e in m.entries)
          '${e.key}': ?PicMark.of(e.value),
    },
    see: [for (final x in (j['see'] is List ? j['see'] as List : const [])) ?LSee.of(x)],
    patPics: [for (final x in (j['patpic'] is List ? j['patpic'] as List : const [])) ?LLine.of(x)],
  );

  String narrIn(String lang) => _in(narr, lang);
  String taskIn(String lang) => _in(task, lang);
}

/// a HSK 4–6 chapter's short reading (step 6 reads it before the new situation)
class LStory {
  final List<String> cast;
  final LLine text;
  final List<String> words;
  final List<LAsk> qs;
  const LStory(this.cast, this.text, this.words, this.qs);

  static LStory? of(Object? o) {
    final text = LLine.of(o);
    if (text == null || o is! Map) return null;
    final qs = [
      for (final q in (o['q'] is List ? o['q'] as List : const [])) ?LAsk.of(q, optKey: 'o', ansKey: 'a'),
    ];
    return LStory(_strs(o['cast']), text, _strs(o['words']), qs);
  }
}

/// the blocks and readings, loaded once (both files optional)
class LessonBook {
  final Map<String, LessonBlock> blocks;
  final Map<String, LStory> stories;

  /// the levels whose every chapter has its story pictures (make_lesson.py)
  final Set<int> pics;
  LessonBook(this.blocks, this.stories, [this.pics = const {}]);

  static LessonBook? cur;
  static Future<LessonBook>? _loading;

  LessonBlock block(String chapterId) => blocks[chapterId] ?? LessonBlock.empty;
  LStory? story(String chapterId) => stories[chapterId];

  /// reads lesson.json and story.json once; a missing or broken file gives nothing, never an error
  /// [fill] fills 你's tokens (`Me.fillTree`) before the blocks are read
  /// [names] writes the cast's names in letters in the translations of HSK 1–2 ([LessonLex.lettersFor])
  static Future<LessonBook> ensure(AssetBundle bundle, {Object? Function(Object?)? fill, String Function(String tr)? names}) {
    final c = cur;
    if (c != null) return Future.value(c);
    return _loading ??= () async {
      try {
        Object? f(Object? o) => fill == null ? o : fill(o);
        final raw = _lettered(f(await _read(bundle, 'assets/data/lesson.json')), names);
        final b = LessonBook(parseBlocks(raw), parseStories(f(await _read(bundle, 'assets/data/story.json'))), {
          for (final x in (raw is Map && raw['pics'] is List ? raw['pics'] as List : const [])) if (x is num) x.toInt(),
        });
        cur = b;
        return b;
      } finally {
        _loading = null;
      }
    }();
  }

  static Object? _lettered(Object? raw, String Function(String tr)? names) {
    final ch = raw is Map ? raw['ch'] : null;
    if (names == null || ch is! Map) return raw;
    const langs = {'id', 'en', 'th', 'vi'};
    Object? walk(Object? o, bool tr) => switch (o) {
      String() => tr ? names(o) : o,
      List() => [for (final x in o) walk(x, tr)],
      Map() => {for (final e in o.entries) e.key: walk(e.value, tr || langs.contains(e.key))},
      _ => o,
    };
    return {
      ...raw as Map,
      'ch': {
        for (final e in ch.entries)
          e.key: '${e.key}'.startsWith('h1-') || '${e.key}'.startsWith('h2-') ? walk(e.value, false) : e.value,
      },
    };
  }

  /// tests: forget what was loaded
  static void reset() {
    cur = null;
    _loading = null;
  }

  static Future<Object?> _read(AssetBundle bundle, String path) async {
    try {
      return await decodeJsonOff(await bundle.loadString(path, cache: false));
    } catch (_) {
      return null;
    }
  }

  static Map<String, LessonBlock> parseBlocks(Object? raw) {
    final ch = raw is Map ? raw['ch'] : null;
    if (ch is! Map) return const {};
    final out = <String, LessonBlock>{};
    for (final e in ch.entries) {
      if (e.value is! Map) continue;
      try {
        out['${e.key}'] = LessonBlock.fromJson(e.value as Map);
      } catch (_) {
        // a broken block: that chapter falls back to what the app has
      }
    }
    return out;
  }

  static Map<String, LStory> parseStories(Object? raw) {
    if (raw is! Map) return const {};
    final out = <String, LStory>{};
    for (final e in raw.entries) {
      final s = LStory.of(e.value);
      if (s != null) out['${e.key}'] = s;
    }
    return out;
  }
}
