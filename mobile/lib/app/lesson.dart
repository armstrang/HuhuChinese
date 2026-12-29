/// The guided lesson per chapter (Pelajaran Berpandu, 2.1 "Bab Hidup"; docs/bab-hidup.md, the doc's 5.1–5.1C):
/// nine steps 景 识 仿 法 演 写 用 验 结 and a revisit 回, built from what a chapter already has (its dialogues in
/// daily_talk, its core words, the grammar book) and its hand-written block when there is one (lesson.json).
/// Progress: `lesson/marks.dart`; grades: `lesson/grade.dart`; the chapter quiz: `chapter_quiz.dart`; screens:
/// `ui/lesson.dart`.
library;

import 'dart:math' as math;

import '../data/words.dart';
import 'app.dart';
import 'daily_talk.dart';
import 'grammar.dart';
import 'lesson/bct.dart';
import 'lesson/data.dart';
import 'lesson/marks.dart';
import 'lesson/places.dart';
import 'lesson/reading.dart';
import 'me.dart';
import 'shadow.dart';
import 'syllabus.dart';
import 'syllabus_content.dart';
import 'voice_pack.dart' show VoiceLine;

export 'lesson/aids.dart';
export 'lesson/bct.dart';
export 'lesson/review_queue.dart';
export 'lesson/data.dart';
export 'lesson/grade.dart';
export 'lesson/marks.dart';
export 'lesson/reading.dart' show castPinyin, tileOrders;

/// the steps' seals, in order (step 9 = the lesson is finished)
const lessonSeals = ['景', '识', '仿', '法', '演', '写', '用', '验', '结'];

/// the seals of the lesson's stages since plan v10 (LStage): 识 words, 听 listen, 法 pattern, 懂 understand,
/// 仿 say back, 写 put together
const stageSeals = ['识', '听', '法', '懂', '仿', '写'];

/// the revisit's steps: a scene without help, one role, one reply, the short quiz, the result
const revisitSeals = ['景', '演', '写', '验', '回'];

enum LStep { scene, words, shadow, pattern, role, reply, use, quiz, close }

/// the fixed cast (docs/bab-hidup.md; names and roles approved by Josh): id → name. 'ni' (你) is the learner,
/// the main character (`app/me.dart`): its label comes from the profile, see [castLabel]
const castNames = {
  'ni': '你',
  'huhu': '虎虎',
  'wangdan': '王丹',
  'liuxiaolu': '刘晓露',
  'suhaimi': '苏海蜜',
  'zhengximo': '郑西莫',
  'aina': '艾娜',
  'shiyou': '室友', // 你's flatmate, unnamed, the same gender as 你
};

/// a cast member's name as shown: 你 (or 你：Name) for the learner, else the fixed name
String castLabel(App a, String id) =>
    id == 'ni' ? (Me.of(a)?.label ?? '你') : (roleName(id) ?? castNames[id] ?? id);

/// an unnamed stranger's speaker id `role:<hanzi>:<m|f>` (content/story/voices.tsv): the role's hanzi, e.g. 医生;
/// null for a cast member
String? roleName(String id) {
  if (!id.startsWith('role:')) return null;
  final parts = id.split(':');
  return parts.length > 1 && parts[1].isNotEmpty ? parts[1] : null;
}

/// which lesson the screen opens (set just before `app.go('lesson')`)
class LessonNav {
  static String? chapterId;
  static bool revisit = false;

  /// a review round of the chapter (回 Ulang, the review queue) in place of its lesson
  static bool review = false;
  static void open(App a, String chapterId, {bool revisit = false, bool review = false}) {
    LessonNav.chapterId = chapterId;
    LessonNav.revisit = revisit;
    LessonNav.review = review;
    a.go('lesson');
  }
}

/// a line of a chapter dialogue: what the other person says (`zh`), the learner's model answer (`ex`) or the close
class DLine {
  final String talkId, part;
  final int turn;
  final bool learner;
  final String zh, py, tr;
  final RegExp? accept;
  final List<String> kw;

  /// which set of slot values the line says, as the voice clips number them (null: the talk has none)
  final int? variant;
  const DLine({
    required this.talkId,
    required this.turn,
    required this.part,
    required this.learner,
    required this.zh,
    this.py = '',
    this.tr = '',
    this.accept,
    this.kw = const [],
    this.variant,
  });

  /// the line's recording in the voice pack; the closing line is named like the other person's lines, as turn 4
  VoiceLine get voice => VoiceLine(talkId, turn, part: part == 'close' ? 'zh' : part, variant: variant);
}

/// one answer the learner may pick in the role-play, and the other person's answer to it (null: the dialogue
/// goes on as written)
class RoleChoice {
  final DLine line;
  final DLine? back;
  const RoleChoice(this.line, {this.back});
}

/// a free answer to check: keywords, and the dialogue's accepted words when there are some
class OpenTask {
  final LLine prompt;
  final LLine model;
  final List<String> kw;
  final RegExp? accept;

  /// who says [prompt] (a cast id or an unnamed `role:` speaker); null = the lesson's other person
  final String? who;
  const OpenTask(this.prompt, this.model, this.kw, {this.accept, this.who});

  /// the keywords found in [text] (a hit counts also when the recognizer wrote another character of the same sound
  /// is not checked here: speaking goes through the recognizer's own text)
  List<String> hits(String text) => [for (final k in kw) if (text.contains(k)) k];

  bool accepts(String text) {
    final t = text.trim();
    if (!RegExp(r'[\u4E00-\u9FFF]').hasMatch(t)) return false;
    if (accept != null && accept!.hasMatch(t)) return true;
    if (DailyTurn.isShrug(t) && !kw.any((k) => k.contains('不知道'))) return false;
    return kw.isEmpty ? t.length >= 2 : hits(t).isNotEmpty;
  }
}

/// a key word the 景 step offers for the first try: hanzi, reading, meaning (round 2, Dec 2026)
class LKey {
  final String h, py, mean;
  const LKey(this.h, this.py, this.mean);
}

/// the 景 step's key words: the try's words (the block's `kw:`, else the dialogue's), read and glossed from the
/// first turn's hint ("叫 · jiào · bernama | 名字 · míngzi · nama"), else from the word list; at most three
List<LKey> lessonKeys(List<String> kw, String hint, LessonLex lex, String Function(Word w) mean) {
  final hinted = <String, (String, String)>{};
  for (final part in hint.split('|')) {
    final f = part.split('·').map((x) => x.trim()).toList();
    if (f.length >= 3 && f[0].isNotEmpty) hinted[f[0]] = (f[1], f.sublist(2).join(' · '));
  }
  final out = <LKey>[];
  for (final k in kw.isNotEmpty ? kw : hinted.keys.toList()) {
    if (out.length >= 3 || out.any((o) => o.h == k)) continue;
    final h = hinted[k];
    final w = lex.byHan[k];
    // (a word's reading in lower case: some hints start a turn's word with a capital)
    final py = h?.$1 ?? lex.pinyinOf(k);
    out.add(LKey(k, py.isEmpty ? py : py[0].toLowerCase() + py.substring(1), h?.$2 ?? (w == null ? '' : mean(w))));
  }
  return out;
}

/// step 3's own sentence: a situation, the accepted answers; [pieces] set = built by tapping pieces in order
class MakeTask {
  final String prompt;
  final List<String> ok;
  final List<String> pieces;
  const MakeTask(this.prompt, this.ok, this.pieces);
}

/// what the learner did in this lesson (feeds the quiz and the close; not stored)
class LessonEvidence {
  final tapped = <String>{}, helped = <String>{}, failed = <String>{}, used = <String>{};
  final speak = <int>[];
  bool avoided = false;
  bool patternUsed = false;
  String lastAnswer = '';
  int get speakAvg => speak.isEmpty ? 0 : (speak.reduce((a, b) => a + b) / speak.length).round();
}

class Lesson {
  final SyllabusChapter ch;
  final LessonBlock block;
  final LStory? story;
  final String sceneId;
  final Scene place;
  final List<String> cast;
  final String narr, task, title;
  final OpenTask tryTask;

  /// the key words shown for the first try (round 2: shown at HSK 1–3, behind Bantu at HSK 4–6)
  final List<LKey> tryKeys;
  final List<Word> newWords;
  final Map<String, LSpot> spots;
  final List<DLine> dialogue, role;

  /// the chapter's second conversation (HSK 3 up; empty else) and its title: read on the chapter page with its own
  /// story pictures, played in the revisit
  final List<DLine> second;
  final String secondTitle;

  /// the lines of the chapter's Latihan bicara talks (plan v10.4): the review round finds their Tiru lines here
  final List<DLine> shadowLines;
  final GPoint? pattern;
  final DLine? patternLine;
  final List<MakeTask> make;
  final LTrap? trap;
  final OpenTask reply, situation;
  final List<Word> core, due;
  final Map<String, int> startLevel;
  final bool revisit;
  final evidence = LessonEvidence();

  Lesson({
    required this.ch,
    required this.block,
    required this.story,
    required this.sceneId,
    required this.place,
    required this.cast,
    required this.narr,
    required this.task,
    required this.title,
    required this.tryTask,
    this.tryKeys = const [],
    required this.newWords,
    required this.spots,
    required this.dialogue,
    required this.role,
    this.second = const [],
    this.secondTitle = '',
    this.shadowLines = const [],
    required this.pattern,
    required this.patternLine,
    required this.make,
    required this.trap,
    required this.reply,
    required this.situation,
    required this.core,
    required this.due,
    required this.startLevel,
    this.revisit = false,
  });

  /// 你 always plays the learner's part; the other person is the block's first other cast member (王丹 by default)
  /// HSK 1–3 see the key words of the first try at once; HSK 4–6 open them with Bantu (Josh, Dec 2026, round 2)
  bool get keysOpen => ch.level <= 3;

  /// a lesson of a BCT module (its aids go as HSK 1–2 for now, plan v10.1)
  bool get isBct => isBctLesson(ch.id);

  /// the place the scene picture shows: (name, hanzi); the painting place of the Chapter Map when nothing names it
  (String, String) placeIn(String lang) =>
      placeNamed(block.placeName, block.art, lang) ?? (sceneName(place, lang), sceneZh[place] ?? '');

  String get learner => 'ni';
  String get other => cast.firstWhere((c) => c != 'ni', orElse: () => 'wangdan');

  /// who speaks the other part of the dialogue (the voice pack's voice), for the role-play and shadowing
  String get talkWho => block.talk ?? other;

  /// who speaks the other part of the dialogue [talkId]: a stranger such as a doctor is an unnamed role, not a fixed
  /// character, so the picture and name match the voice heard
  String talkWhoFor(String talkId) => block.talks[talkId] ?? bctTalkWho[talkId] ?? talkWho;

  /// the role-play's choices for the learner's line [d]: the dialogue's own answer and the block's other right
  /// answers (with how the other person answers each); one choice = nothing to pick
  List<RoleChoice> choicesFor(DLine d) {
    if (!d.learner || role.isEmpty || d.talkId != role.first.talkId) return [RoleChoice(d)];
    final lang = app.lang;
    final picks = block.picks.where((p) => p.turn == d.turn).take(2).toList();
    return [
      RoleChoice(d),
      for (var k = 0; k < picks.length; k++)
        RoleChoice(
          DLine(talkId: d.talkId, turn: d.turn, part: 'ex', learner: true, zh: picks[k].say.zh, py: picks[k].say.py,
              tr: picks[k].say.trIn(lang), kw: d.kw),
          back: DLine(talkId: d.talkId, turn: d.turn, part: 're$k', learner: false, zh: picks[k].back.zh,
              py: picks[k].back.py, tr: picks[k].back.trIn(lang)),
        ),
    ];
  }

  /// who sent the step-5 message
  String get msgWho => block.msg?.who ?? other;

  /// a step with nothing to do is passed over (no new words, no pattern)
  bool skips(int step) => switch (LStep.values[step]) {
    LStep.words => newWords.isEmpty,
    LStep.pattern => pattern == null,
    _ => false,
  };

  int nextStep(int from) {
    var s = from + 1;
    while (s < LessonMarks.steps && skips(s)) {
      s++;
    }
    return s;
  }

  /// minutes the lesson takes, about (the doc: 8–12; Josh ok, 14 Dec 2026)
  int get minutes => revisit ? revisitMinutes : baseMinutes + math.min(ch.level, levelMinutesCap);
  static const baseMinutes = 8, levelMinutesCap = 4, revisitMinutes = 4;

  /// the chapter words found in [text], each once, longest first
  /// a line of the chapter by its hanzi: its dialogue first, then its Latihan bicara talks
  DLine? lineOf(String zh) =>
      dialogue.where((d) => d.zh == zh).firstOrNull ?? shadowLines.where((d) => d.zh == zh).firstOrNull;

  List<Word> wordsIn(String text, {Iterable<Word>? among}) {
    final pool = among ?? [...core, ...newWords];
    final out = <Word>[];
    for (final w in pool.toSet().toList()..sort((x, y) => y.h.length - x.h.length)) {
      if (text.contains(w.h) && !out.any((o) => o.h.contains(w.h))) out.add(w);
    }
    return out;
  }
}

// ---------------------------------------------------------------- the words of a line
class LessonLex {
  final Map<String, Word> byHan;
  final int maxLen;
  LessonLex._(this.byHan, this.maxLen);
  static LessonLex? _cur;
  static int _sig = -1;

  /// hanzi → the word of the lowest level written so (HSK 1–6)
  /// the learner's name and its pinyin: one piece, read as the profile says (明月 is no word of the list)
  String meName = '', mePy = '';

  static LessonLex of(App a) {
    final me = Me.filler(a);
    final lex = _of(a);
    final ws = a.lm.bct?.words ?? const [];
    if (ws.length != lex._bctN) {
      lex._bctN = ws.length;
      lex._bct = {for (final w in ws) if (w.h.length > 1 && !lex.byHan.containsKey(w.h)) w.h: w.p};
    }
    lex.meName = me.name.isEmpty ? '' : me.callName;
    lex.mePy = me.name.isEmpty ? '' : me.py;
    return lex;
  }

  static LessonLex _of(App a) {
    final sig = a.vocab.data.length;
    if (_cur != null && _sig == sig) return _cur!;
    final m = <String, Word>{};
    var mx = 1;
    for (final w in a.vocab.data) {
      if (w.l > 6) continue;
      final had = m[w.h];
      if (had == null || w.l < had.l) m[w.h] = w;
      mx = math.max(mx, w.h.length);
    }
    _sig = sig;
    return _cur = LessonLex._(m, mx);
  }

  static final _han = RegExp(r'[\u4E00-\u9FFF]');
  static final _word = RegExp(r'[A-Za-z0-9]');

  /// longest-match pieces of [s]: (text, its word or null)
  List<(String, Word?)> cut(String s) {
    final out = <(String, Word?)>[];
    var i = 0;
    while (i < s.length) {
      if (!_han.hasMatch(s[i])) {
        out.add((s[i], null));
        i++;
        continue;
      }
      if (mePy.isNotEmpty && s.startsWith(meName, i)) {
        out.add((meName, null));
        i += meName.length;
        continue;
      }
      // a name is one piece, never 艾 | 娜
      final name = castPinyin.keys.where((n) => s.startsWith(n, i)).firstOrNull;
      if (name != null) {
        out.add((name, null));
        i += name.length;
        continue;
      }
      var n = math.min(maxLen, s.length - i);
      for (; n > 1; n--) {
        if (byHan.containsKey(s.substring(i, i + n))) break;
      }
      final t = s.substring(i, i + n);
      out.add((t, byHan[t]));
      i += n;
    }
    return out;
  }

  late final _reader = HanReader(byHan, maxLen)..others = () => _bct;

  /// BCT's own words, once its list is loaded
  Map<String, String> _bct = const {};
  int _bctN = 0;
  (String, String)? get _own => mePy.isEmpty ? null : (meName, mePy);

  /// a reading of [s] from the word list, a capital at its start; never a hanzi left in it (see [HanReader])
  String pinyinOf(String s, {bool capital = true}) => HanReader.line(_reader.read(s, own: _own), capital: capital);

  /// the word of [s] that holds its character [i], with its reading there, and the character's own syllable
  ({String word, String py, String syl})? readAt(String s, int i) {
    var at = 0;
    for (final b in _reader.read(s, own: _own)) {
      if (i < at + b.zh.length) {
        if (!HanReader.isHanzi(s[i])) return null;
        // (a name is kept whole there: cut here)
        final cut = b.zh.length > 1 && b.syl.skip(1).every((x) => x.isEmpty) ? HanReader.syllables(b.py) : b.syl;
        final syl = cut.length == b.zh.length ? cut : b.syl;
        // 点儿 outside the word list has no recording of its own: tapped, its characters are said one by one
        if (!byHan.containsKey(b.zh) && b.zh.endsWith('儿') && syl.length == b.zh.length && syl.last.isEmpty) {
          final k = i - at;
          return (word: b.zh, py: b.py, syl: s[i] == '儿' ? 'ér' : (k == b.zh.length - 2 ? syl[k].replaceFirst(RegExp(r'r$'), '') : syl[k]));
        }
        return (word: b.zh, py: b.py, syl: i - at < syl.length ? syl[i - at] : '');
      }
      at += b.zh.length;
    }
    return null;
  }

  /// a Chinese sentence, not a word or a phrase among the options
  static bool sentence(String s) => _han.hasMatch(s) && RegExp(r'[，。？！]').hasMatch(s);

  /// the same for the pieces of one sentence, each as it is said there
  List<String> pinyinOfPieces(List<String> pieces) => _reader.ofPieces(pieces, own: _own);

  /// the cast's and the learner's names in a translation, in letters: a beginner cannot read "nama saya 小明"
  /// (HSK 1–2, [namesInLetters]); a name inside a Chinese sentence stays
  String lettersFor(String tr) {
    if (!_han.hasMatch(tr)) return tr;
    var out = tr;
    for (final (zh, py) in [
      for (final e in castPinyin.entries) (e.key, e.value),
      for (final d in meDefaultName.values) d,
      ?_own,
    ]) {
      if (!out.contains(zh)) continue;
      out = out.replaceAll(RegExp('(?<![\\u4E00-\\u9FFF])${RegExp.escape(zh)}(?![\\u4E00-\\u9FFF])'), py);
    }
    return out;
  }

  /// the levels whose translations write names in letters
  static bool namesInLetters(int level) => level <= 2;

  /// [s] in 3–5 pieces to put in order (each piece whole words; punctuation dropped). Down to [least] pieces, two that
  /// make one thing (拿 | 不了, 每 | 位) stay together.
  List<String> pieces(String s, {int most = 5, int least = 3}) {
    // tokens, kept by clause: a piece never runs across a comma or a full stop while there are pieces enough
    final clauses = <List<String>>[[]];
    var latin = false;
    // a character the word list does not know stays with the lone character before it (a place or a name such as
    // 印尼, whose 印 alone is a word): a piece never cuts them apart
    var loose = false;
    for (final (t, w) in cut(s)) {
      if (_han.hasMatch(t)) {
        final unknown = w == null && t.length == 1 && !_leansOn.contains(t) && !_leansBack.contains(t);
        final c = clauses.last;
        if (t == '国' && c.isNotEmpty && _land.hasMatch(c.last)) {
          // 美国, 英国 are not in the word list: one piece, never 是美|国
          final x = c.removeLast();
          if (x.length > 1) c.add(x.substring(0, x.length - 1));
          c.add('${x.substring(x.length - 1)}国');
          loose = false;
          continue;
        }
        if (c.length > 1 && RegExp(r'^[不得]$').hasMatch(c.last) && _potential.hasMatch(c.last + t) && !_leansOn.contains(c[c.length - 2])) {
          // 住 | 不 | 了 is one thing: 住不了
          c.add(c.removeLast() + t);
          c.add(c.removeAt(c.length - 2) + c.removeLast());
          loose = false;
          latin = false;
          continue;
        }
        unknown && c.isNotEmpty && (loose || c.last.length == 1 && _han.hasMatch(c.last)) ? c.last += t : c.add(t);
        loose = unknown;
        latin = false;
      } else if (_word.hasMatch(t)) {
        // letters and digits (HSK, 4G) stay one piece
        latin ? clauses.last.last += t : clauses.last.add(t);
        latin = true;
        loose = false;
      } else {
        latin = false;
        loose = false;
        if (clauses.last.isNotEmpty) clauses.add([]);
      }
    }
    if (clauses.last.isEmpty) clauses.removeLast();
    final toks = [for (final c in clauses) ...c];
    if (toks.length < 2) return const [];
    final n = math.min(most, toks.length);
    // more clauses than pieces: whole clauses together, the shortest neighbours first, never a piece that starts in the
    // middle of one ("不是非今天写完不可先区分一下 | 哪些事")
    while (clauses.length > n) {
      int size(int i) => [...clauses[i], ...clauses[i + 1]].join().length;
      var k = 0;
      for (var i = 1; i < clauses.length - 1; i++) {
        if (size(i) < size(k)) k = i;
      }
      clauses[k].addAll(clauses.removeAt(k + 1));
    }
    // pieces per clause, by its length, at least one each
    final per = [for (final c in clauses) math.max(1, (c.length * n / toks.length).round())];
    int sum() => per.fold(0, (a, b) => a + b);
    while (sum() > n) {
      var k = -1;
      for (var i = 0; i < per.length; i++) {
        if (per[i] > 1 && (k < 0 || per[i] > per[k])) k = i;
      }
      per[k]--;
    }
    while (sum() < n) {
      var k = -1;
      for (var i = 0; i < per.length; i++) {
        if (per[i] < clauses[i].length && (k < 0 || clauses[i].length / per[i] > clauses[k].length / per[k])) k = i;
      }
      if (k < 0) break;
      per[k]++;
    }
    final out = [for (var i = 0; i < clauses.length; i++) _even(clauses[i], per[i], byHan.containsKey)];
    for (var left = out.fold(0, (a, c) => a + c.length); left > least; left--) {
      List<List<String>>? of;
      var at = 0;
      for (final c in out) {
        for (var i = 0; of == null && i + 1 < c.length; i++) {
          if (_cutCost(c[i].last, c[i + 1].first, byHan.containsKey) >= (least < 3 ? 3 : 5)) (of, at) = (c, i);
        }
      }
      if (of == null) break;
      of[at].addAll(of.removeAt(at + 1));
    }
    return [for (final c in out) for (final p in c) p.join()];
  }

  // words that lean on the one after them, and on the one before them: a piece is not cut there while another cut is as
  // even ("把事|一条条写" and never "把事一|条条写"; 29 Dec 2026)
  static final _number = RegExp(r'[一二三四五六七八九十百千万两几半]$');
  static final _land = RegExp(r'[美英法德韩泰俄]$');
  static const _unit = {'小时', '分钟', '公里', '公斤', '星期', '个月', '个人'};
  static final _potential = RegExp(r'^[不得](了|下|开|见|到|完|起|动|住|懂|清|着)');
  static const _pair = {'下雪', '看书', '谢谢你', '谢谢您', '下次', '上次', '贵公司', '水电费', '难以', '好几', '哪国', '越来', '来越', '开口', '吃饭', '没法', '二天'};

  /// the cut between [x] and [y] would go through the word [p]
  static bool _across(String p, String x, String y) =>
      [for (var k = 1; k < p.length; k++) k].any((k) => x.endsWith(p.substring(0, k)) && y.startsWith(p.substring(k)));
  static const _leansOn = {
    '不', '没', '没有', '很', '太', '最', '更', '先', '再', '还', '也', '都', '就', '才', '别', '多', '少', '在', '把', '给', '往', '从', '跟', //
    '和', '对', '向', '用', '让', '被', '每', '这', '那', '想', '要', '会', '能', '可以', '应该', '请', '是',
  };
  static const _leansBack = {
    '的', '了', '过', '着', '得', '地', '吧', '吗', '呢', '啊', '呀', '们', '里', '上', '下', '到', '进', '掉', '完', '好', '给', '在', '以后', '以前', '的时候', '边', '周', '包', '费', '水', '电', '位', //
  };

  static double _cutCost(String x, String y, bool Function(String) known) {
    if (_number.hasMatch(x) && (y.length == 1 || _number.hasMatch(y) || _unit.contains(y))) return 6;
    if (x == '星期') return 6;
    // two pieces of one thing: 两点|半, 三|百块, 看|看, 走的|时候, 下|雪, 去|不了, 中国|人
    if (y.startsWith('半') && x.endsWith('点') || _number.hasMatch(x) && RegExp('^[百千万]').hasMatch(y)) return 6;
    if (x == y && x.length == 1 || y == '时候' && x.endsWith('的') || _pair.any((p) => _across(p, x, y))) return 6;
    if (x.endsWith('越') || x.endsWith('第') || _potential.hasMatch(y) || y == '人' && x.endsWith('国')) return 6;
    // 出自|己, 开|口, 吃|饭: the longest match took the wrong word
    final word = known(x.substring(x.length - 1) + y.substring(0, 1)) ? 3 : 0;
    return word + (_leansBack.contains(y) ? 3 : 0) + (const {'不', '没', '很', '太', '最', '更'}.contains(x) ? 4 : (_leansOn.contains(x) ? 2 : 0));
  }

  /// [toks] in [n] pieces about as long as each other, cut where the sentence can be cut
  static List<List<String>> _even(List<String> toks, int n, bool Function(String) known) {
    final m = toks.length, per = toks.length / n;
    // best[k][i] = the lowest cost of the first i words in k pieces; from = where the last piece starts
    final best = [for (var k = 0; k <= n; k++) List.filled(m + 1, double.infinity)];
    final from = [for (var k = 0; k <= n; k++) List.filled(m + 1, 0)];
    best[0][0] = 0;
    for (var k = 1; k <= n; k++) {
      for (var i = k; i <= m; i++) {
        for (var j = k - 1; j < i; j++) {
          final off = i - j - per;
          final c = best[k - 1][j] + off * off + (j == 0 ? 0 : _cutCost(toks[j - 1], toks[j], known));
          if (c < best[k][i]) {
            best[k][i] = c;
            from[k][i] = j;
          }
        }
      }
    }
    final out = <List<String>>[];
    for (var k = n, i = m; k > 0; i = from[k][i], k--) {
      out.insert(0, toks.sublist(from[k][i], i));
    }
    return [for (final p in out) if (p.isNotEmpty) p];
  }
}

// ---------------------------------------------------------------- building a lesson
class LessonBuilder {
  /// "new for you" words per lesson (the doc: 5–7), and when the last week's recall is under [weakRecall]
  static const newMost = 6, newWeak = 4;
  static const weakRecall = .8;

  /// last week's answers counted for the recall (fewer = not enough to judge)
  static const recallMinAnswers = 20;
  static const recallDays = 7;

  /// old words due, slipped into the quiz (the doc: at most 6)
  static const dueMost = 6;

  /// the place's cast when a chapter has no block. 刘晓露 and 艾娜 are left out
  /// until the font subset has 刘 and 娜 (tool/make_fonts.py); a block may still name them
  static List<String> defaultCast(int level, Scene place) => [
    'ni',
    switch (place) {
      Scene.hall || Scene.bank || Scene.mill when level >= 4 => 'zhengximo',
      _ => 'wangdan',
    },
  ];

  /// the chapter's lesson (null when its dialogue is missing: the screen offers the old pillars then)
  static Lesson? build(App a, SyllabusChapter ch, {LessonBook? book, DailyBank? bank, bool revisit = false}) {
    final lang = a.lang;
    bank ??= a.dailyTalk;
    final s1 = _scenario(bank, ch.dailyId);
    if (s1 == null || s1.turns.isEmpty) return null;
    final s2 = ch.talk2 == null ? null : _scenario(bank, ch.talk2!);
    final blk = book?.block(ch.id) ?? LessonBlock.empty;
    final lex = LessonLex.of(a);
    final place = sceneFor(ch.zhTag);
    // 你 first, then the block's people (or the place's default other person)
    final others = [for (final c in blk.cast) if (c != 'ni' && c != 'huhu') c];
    final cast = ['ni', ...(others.isNotEmpty ? others : defaultCast(ch.level, place).skip(1))];
    // who speaks the other part of dialogue [tid]: the same rule as [Lesson.talkWhoFor]
    String whoIn(String tid) => blk.talks[tid] ?? bctTalkWho[tid] ?? blk.talk ?? cast.firstWhere((c) => c != 'ni', orElse: () => 'wangdan');
    final d1 = _lines(s1, lang, lex);
    final d2 = s2 == null ? const <DLine>[] : _lines(s2, lang, lex);
    final core = ch.pillarWords;

    // step 0: the block's task, or the dialogue's first question
    final first = d1.first, firstEx = d1[1];
    final tryTask = blk.tryLine != null
        ? OpenTask(LLine(first.zh, first.py, {lang: first.tr}), blk.tryLine!, blk.kw.isNotEmpty ? blk.kw : firstEx.kw,
            accept: firstEx.accept)
        : OpenTask(LLine(first.zh, first.py, {lang: first.tr}), LLine(firstEx.zh, firstEx.py, {lang: firstEx.tr}),
            firstEx.kw, accept: firstEx.accept);

    final pat = _pattern(a, ch, blk, [...d1, ...d2]);
    final patLine = pat == null ? null : [...d1, ...d2].where((l) => pat.fits(l.zh)).firstOrNull;

    // step 5: the block's message, or the second question of the second dialogue (the first when there is one)
    final src = d2.isNotEmpty ? d2 : d1;
    final npcs = [for (final l in src) if (!l.learner && l.part == 'zh') l];
    OpenTask fromTurn(DLine q) {
      final ans = src.firstWhere((l) => l.learner && l.turn == q.turn && l.talkId == q.talkId);
      return OpenTask(LLine(q.zh, q.py, {lang: q.tr}), LLine(ans.zh, ans.py, {lang: ans.tr}), ans.kw,
          accept: ans.accept, who: whoIn(q.talkId));
    }

    final replyQ = npcs[math.min(1, npcs.length - 1)];
    final reply = blk.msg != null && blk.reply != null
        ? OpenTask(blk.msg!, blk.reply!, blk.rkw, who: blk.msg!.who)
        : fromTurn(replyQ);
    // step 6: another moment at the place: the block's new line, or a later question of the same dialogue
    final sitQ = npcs[math.min(npcs.length - 1, d2.isNotEmpty ? 2 : 3)];
    final situation = blk.newLine != null
        ? OpenTask(blk.newLine!, blk.newReply ?? LLine('', '', const {}), blk.nkw, who: blk.newLine!.who)
        : fromTurn(sitQ);

    final newWords = revisit ? const <Word>[] : newFor(a, core, blk, d1);
    final spots = <String, LSpot>{for (final s in blk.spots) s.h: s};
    final learnerLines = [for (final l in (revisit && d2.isNotEmpty ? d2 : d1)) if (l.learner || l.part == 'zh') l];
    return Lesson(
      ch: ch,
      block: blk,
      story: ch.level >= 4 ? book?.story(ch.id) : null,
      sceneId: blk.scene ?? ch.id,
      place: place,
      cast: cast,
      narr: blk.narrIn(lang),
      task: blk.taskIn(lang),
      title: s1.titleIn(lang),
      tryTask: tryTask,
      tryKeys: lessonKeys(tryTask.kw, s1.turns.first.hintIn(lang), lex, a.m1),
      newWords: newWords,
      spots: spots,
      dialogue: d1,
      role: learnerLines,
      second: d2,
      secondTitle: s2?.titleIn(lang) ?? '',
      shadowLines: [
        for (final t in ShadowBook.cur?.forChapter(ch.id) ?? const <ShadowTalk>[])
          for (var k = 0; k < t.lines.length; k++) t.dline(k),
      ],
      pattern: pat,
      patternLine: patLine,
      make: pat == null ? const [] : _make(a, ch, blk, pat, patLine, lex, lang),
      trap: blk.traps.firstOrNull,
      reply: reply,
      situation: situation,
      core: core,
      due: dueWords(a, ch),
      startLevel: {for (final w in {...core, ...newWords}) w.id: lessonLevelOf(a, w)},
      revisit: revisit,
    );
  }

  static DailyScenario? _scenario(DailyBank? bank, String id) => bank?.all.where((s) => s.id == id).firstOrNull;

  /// a dialogue as lines (the first set of slot values): question, model answer, …, close
  static List<DLine> _lines(DailyScenario s, String lang, LessonLex lex) {
    final ses = DailySession(s, lang: lang, seed: 0);
    final out = <DLine>[];
    String tr(String s0) => LessonLex.namesInLetters(s.level) ? lex.lettersFor(s0) : s0;
    for (var i = 0; i < s.turns.length; i++) {
      final t = s.turns[i];
      out.add(DLine(talkId: s.id, turn: i, part: 'zh', learner: false, zh: ses.fillZh(t.zh), py: ses.fillPy(t.py), variant: ses.variantIx,
          tr: tr(ses.fillTr(t.trIn(lang)))));
      final ex = ses.fillZh(t.sampleZh);
      out.add(DLine(talkId: s.id, turn: i, part: 'ex', learner: true, zh: ex, py: lex.pinyinOf(ex), variant: ses.variantIx,
          tr: tr(ses.fillTr(t.sampleTrIn(lang))), accept: t.accept, kw: t.keywords));
    }
    out.add(DLine(talkId: s.id, turn: s.turns.length, part: 'close', learner: false, zh: ses.fillZh(s.closeZh), variant: ses.variantIx,
        py: ses.fillPy(s.closePy), tr: tr(ses.fillTr(s.closeTrIn(lang)))));
    return out;
  }

  /// the chapter's one pattern: the block's, or the first of its grammar the dialogues show
  static GPoint? _pattern(App a, SyllabusChapter ch, LessonBlock blk, List<DLine> lines) {
    final g = a.gram;
    final byBlock = blk.pat == null ? null : g?.byId[blk.pat!];
    if (byBlock != null) return byBlock;
    bool shown(GPoint p) => lines.any((l) => p.fits(l.zh));
    // a pattern the app can check in a sentence (by its key words or its regex) comes first
    bool checks(GPoint p) => p.keys.isNotEmpty || p.m != null;
    return ch.grammar.where((p) => checks(p) && shown(p) && p.eg.isNotEmpty).firstOrNull ??
        ch.grammar.where((p) => checks(p) && p.eg.isNotEmpty).firstOrNull ??
        ch.grammar.where((p) => shown(p) && p.eg.isNotEmpty).firstOrNull ??
        ch.grammar.where(shown).firstOrNull ??
        ch.grammar.where((p) => p.eg.isNotEmpty).firstOrNull;
  }

  /// two own sentences: the block's situations, else two of the point's examples to build from pieces
  static List<MakeTask> _make(App a, SyllabusChapter ch, LessonBlock blk, GPoint p, DLine? shown, LessonLex lex,
      String lang) {
    final typed = ch.level >= 3;
    if (blk.make.isNotEmpty) {
      return [
        for (final m in blk.make.take(2)) MakeTask(m.trIn(lang), m.ok, typed ? const [] : lex.pieces(m.ok.first)),
      ];
    }
    final out = <MakeTask>[];
    for (final e in p.egFor('h3')) {
      if (e.z == shown?.zh) continue;
      final toks = [for (final t in e.w) if (!t.punct) t.h];
      if (toks.length < 2) continue;
      out.add(MakeTask(e.tr[lang] ?? e.tr['en'] ?? '', [e.z], _group(toks)));
      if (out.length == 2) break;
    }
    return out;
  }

  /// tokens joined into at most five pieces
  static List<String> _group(List<String> toks) {
    const most = 5;
    if (toks.length <= most) return toks;
    final per = toks.length / most;
    return [for (var k = 0; k < most; k++) toks.sublist((k * per).round(), ((k + 1) * per).round()).join()];
  }

  /// "new for you" (the doc's 5.1A §1): core words not yet out of the red band (level < 7) or never seen; the
  /// scene's spots and the words the first dialogue says first; 4 when last week's recall was weak
  static List<Word> newFor(App a, List<Word> core, LessonBlock blk, List<DLine> d1) {
    final fresh = [for (final w in core) if (lessonLevelOf(a, w) < LessonMarks.knownLevel) w];
    if (fresh.isEmpty) return const [];
    final said = d1.map((l) => l.zh).join();
    int rank(Word w) => blk.spots.any((s) => s.h == w.h) ? 0 : (said.contains(w.h) ? 1 : 2);
    final at = {for (var i = 0; i < fresh.length; i++) fresh[i].id: i};
    final order = [...fresh]..sort((x, y) => rank(x) != rank(y) ? rank(x) - rank(y) : at[x.id]! - at[y.id]!);
    final r = recallWeek(a);
    return order.take(r != null && r < weakRecall ? newWeak : newMost).toList();
  }

  /// the share of answers right in the last 7 days (null when too few to judge)
  static double? recallWeek(App a) {
    final lm = a.lm;
    final from = lm.now() - recallDays * 1440;
    var n = 0, ok = 0;
    for (final e in lm.allLog().reversed) {
      if (e.t < from) break;
      if (e.f & 16 != 0) continue; // placement answers say nothing about memory
      n++;
      if (e.g > 1) ok++;
    }
    return n < recallMinAnswers ? null : ok / n;
  }

  /// old words due now (lowest chance of recall first, at most 6), from levels up to the chapter's, outside it
  static List<Word> dueWords(App a, SyllabusChapter ch) {
    if (isBctLesson(ch.id)) return const [];
    final lm = a.lm;
    final t = lm.now(), r = lm.dr();
    final mine = {for (final w in ch.words) w.id};
    final out = <(Word, double)>[];
    lm.mem.forEach((id, e) {
      final w = lm.idx[id];
      if (w == null || w.l > ch.level || mine.contains(id) || e.w.isEmpty) return;
      final p = lm.rEff(id, e, t);
      if (p < r) out.add((w, p));
    });
    out.sort((x, y) => x.$2.compareTo(y.$2));
    return [for (final x in out.take(dueMost)) x.$1];
  }
}
