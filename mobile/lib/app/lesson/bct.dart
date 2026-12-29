/// BCT modules as chapter lessons (plan v10, Josh 21 Dec 2026: "BCT now, with HSK"). A module becomes a chapter the
/// lesson builder can read: its mission dialogue (daily_talk, id = the module's id), its core words, its BCT grammar
/// points. Its words keep their own progress (`App.bprog`, as the module's word pillar counts them), never the HSK
/// memory; its marks live in their own backup section `slb`, because an older version refuses the whole backup when
/// `sl` holds an id that is not an HSK chapter. A module has no revisit and no seal (modules keep no seal).
library;

import '../../data/bct.dart';
import '../../data/progress_marks.dart';
import '../../data/words.dart';
import '../app.dart';
import '../bct_engine.dart';
import '../syllabus.dart';

/// a BCT module's id: ba-01 … bb-08
final bctLessonId = bctLessonIdFormat;

bool isBctLesson(String chapterId) => bctLessonId.hasMatch(chapterId);

/// a BCT word as a lesson word (its level is the book's, 101 or 102, so it is never mistaken for an HSK word)
Word bctLessonWord(BctW w) => Word(l: bctLevel(w.b), n: 0, u: 1, h: w.h, p: w.p, s: BctEngine.splitSyllables(w), z: w.z ?? '', zp: w.zp)
  ..m.addAll(w.t)
  ..t.addAll(w.x ?? const {});

/// who speaks the other part of each module's dialogue: the same as content/story/voices.tsv (`voice_pack_test`), so
/// the name shown is the voice heard (a module has no hand-written block that would say it)
const bctTalkWho = {
  'ba-01': 'role:人事:f',
  'ba-02': 'role:同事:m',
  'ba-03': 'role:秘书:f',
  'ba-04': 'role:客户:m',
  'ba-05': 'role:客户:f',
  'ba-06': 'role:会计:f',
  'ba-07': 'role:同事:f',
  'ba-08': 'role:代表:m',
  'bb-01': 'role:人事经理:f',
  'bb-02': 'role:销售经理:m',
  'bb-03': 'role:市场经理:f',
  'bb-04': 'role:厂长:m',
  'bb-05': 'role:投资人:m',
  'bb-06': 'role:顾问:f',
  'bb-07': 'role:记者:f',
  'bb-08': 'role:采购经理:m',
};

/// the module as a chapter: book A reads like HSK 2 (pieces to order), book B like HSK 4 (typed); its aids follow
/// HSK 1–2 either way (`Lesson.isBct`)
SyllabusChapter bctLessonChapter(BctModule m) => SyllabusChapter(
  id: m.id,
  level: m.book == 'b' ? 4 : 2,
  index: m.index,
  phase: m.phase,
  zhTag: m.sealZh,
  title: m.title,
  dailyId: m.id,
  words: [for (final w in m.core) bctLessonWord(w)],
  core: m.core.length,
  grammar: m.grammar,
  rootChars: const [],
  l1Tip: const {},
);

/// the module of [id], or null
BctModule? bctModuleOf(App a, String id) {
  if (!isBctLesson(id)) return null;
  return SyllabusEngine.bctModulesFor(a, id[1]).where((m) => m.id == id).firstOrNull;
}

/// a lesson word's mastery level 0–20: the HSK memory, or the BCT word's own progress
int lessonLevelOf(App a, Word w) => isBct(w.l) ? a.bprog.level(w.h) : a.lm.levelOf(a.lm.mem[w.id]);
