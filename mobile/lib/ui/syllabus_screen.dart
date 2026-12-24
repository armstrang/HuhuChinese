/// XueCi Syllabus Map (Peta Silabus): one level as a hand scroll (`syllabus_scroll.dart`) for Stage 0, HSK 1–6 and
/// BCT A–B, the chosen chapter's card under it (its three pillars and one main action), the Stage 0 lesson sheet,
/// the 3-pillar chapter sheet (+ optional root-stroke boost), the chapter test-out (>= 80% unlocks) and the 14-day
/// level jump.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/grammar.dart' show GPoint;
import '../app/shadow.dart' show ShadowBook;
import '../app/lesson.dart' show Lesson, LessonMarks, LessonNav, castLabel;
import '../app/syllabus.dart';
import '../app/syllabus_i18n.dart';
import '../app/syllabus_content.dart';
import '../app/term_help.dart';
import '../app/chapter_test.dart' show SkipTest;
import 'calm_kit.dart';
import 'chapter_test.dart' show openSkipTest;
import 'daily_talk.dart' show dailyStart;
import 'focus.dart' show Capsule;
import 'glass.dart';
import 'gram_kit.dart' show GramList;
import 'huhu_tour_overlay.dart';
import 'home14.dart' show BctLevelSwitch;
import 'icons.dart';
import 'live.dart' show lowRoom;
import 'kit.dart';
import 'lesson.dart' show loadLesson;
import 'level_end.dart' show levelEnd;
import 'stage0_page.dart' show openStage0Lesson;
import 'lesson/chapter_sheet.dart' show lessonCta, lessonNext;
import 'lesson/shadow_section.dart' show ShadowSection;
import 'lesson/story_pics.dart' show StoryDialogue, StoryPic, StoryPics;
import 'lesson/common.dart' show LessonPic, lessonCanHear, lineCanHear, lessonSay, lessonSmall, lessonStopAudio;
import 'me_row.dart';
import 'me_setup.dart' show openMeSheet;
import 'sheet.dart' show openSheet;
import 'sky.dart' show PaintedSky;
import 'syllabus_scroll.dart';
import 'theme.dart';
import 'widgets.dart' show MainBtn;
import 'word_ui.dart' show Spk;
import 'write_sheet.dart' show WriteBtn, openWriteSheet;

/// Shared 1-click direct execution used by Home's Unified Card, Laoshi Huhu, and the Syllabus Path.
/// Launches the learner straight into the next uncompleted pillar without extra intermediate screens.
Future<void> launchSyllabusNextStep(BuildContext context) async {
  final snap = SyllabusEngine.activeSnapshot(app);

  if (snap.inStage0) {
    final flags = SyllabusEngine.stage0Flags(app);
    final nextIdx = flags.indexWhere((x) => !x);
    if (nextIdx >= 0) {
      openStage0Lesson(context, nextIdx);
    } else {
      app.go('syllabus');
    }
    return;
  }

  if (snap.isBct) {
    final mod = snap.bctModule;
    switch (snap.nextKind) {
      case NextPillarKind.realmExam:
        app.go('exam');
      case NextPillarKind.words:
        if (mod != null) {
          _bctWords(mod);
        } else {
          app.go('home'); // BCT study screen hosts cards/quiz directly
        }
      case NextPillarKind.grammar:
        if (mod != null) {
          _bctGrammar(mod);
        } else {
          app.gramBook = 'bct';
          app.gramLevel = snap.level;
          app.go('grammar');
        }
      case NextPillarKind.mission:
        if (mod != null) {
          await _bctMission(mod);
        } else {
          app.go('talk');
        }
      case NextPillarKind.nextChapter || NextPillarKind.stage0:
        app.go('syllabus');
    }
    return;
  }

  final ch = snap.hskChapter;
  // 2.1: the guided lesson of the chapter, until it is played to the end
  final lessonCh = lessonNext(app, snap);
  if (lessonCh != null) {
    LessonNav.open(app, lessonCh.id);
    return;
  }
  switch (snap.nextKind) {
    case NextPillarKind.realmExam:
      app.go('bt');
    case NextPillarKind.words:
      if (ch != null) {
        _hskWords(ch);
      } else {
        app.startSession(false);
      }
    case NextPillarKind.grammar:
      if (ch != null) {
        _hskGrammar(ch);
      } else {
        app.go('grammar');
      }
    case NextPillarKind.mission:
      if (ch != null) {
        await _hskMission(ch);
      } else {
        app.go('hskk');
      }
    case NextPillarKind.nextChapter:
      // the level's chapters are all done: what its end asks for
      levelEnd().go();
    case NextPillarKind.stage0:
      app.go('syllabus');
  }
}

/// Main 3D Winding Syllabus Path Screen (HSK 1–6 + Stage 0, and BCT A–B).
class SyllabusScreen extends StatefulWidget {
  const SyllabusScreen({super.key});
  @override
  State<SyllabusScreen> createState() => _SyllabusScreenState();
}

/// what one level shows: its scroll, the card of the chosen chapter and the numbers above them
typedef _View = ({String tag, int done, int total, Widget Function(double h) scroll, Widget card, List<Widget> top});

class _SyllabusScreenState extends State<SyllabusScreen> {
  late int _selectedLv;
  late String _selectedBct;
  String? _pick; // the chapter the card shows (null = the open one), [_gate] = the level's end
  static const _gate = 'gate';
  final _scroll = GlobalKey<HandScrollState>();

  @override
  void initState() {
    super.initState();
    _syncDefaultLevel();
  }

  void _syncDefaultLevel() {
    final snap = SyllabusEngine.activeSnapshot(app);
    // where the learner stands; the level left a moment ago only on the way back from what was opened here
    _selectedLv = app.mapLv ?? (snap.inStage0 ? 0 : (snap.isBct ? 1 : snap.level.clamp(1, 6)));
    _selectedBct = app.bctBook == 'b' ? 'b' : 'a';
  }

  void _level(VoidCallback f) => setState(() {
    f();
    _pick = null;
  });

  void _selectHsk(int lv) {
    _level(() => _selectedLv = lv);
    app.mapLv = lv;
  }

  void _selectBct(String bk) {
    _level(() => _selectedBct = bk);
    app.setBctBook(bk);
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final copy = SyllabusCopy(app.lang);
    final mq = MediaQuery.of(context);
    final isBct = app.bctMode;
    final v = isBct ? _bctView(context, p, copy) : (_selectedLv == 0 ? _stage0View(context, p, copy) : _hskView(context, p, copy));
    final hp = (mq.size.width - 640) / 2 > 16 ? (mq.size.width - 640) / 2 : 16.0;
    final cc = app.calm;

    // one screen, nothing to look for: the level on top, the painting in the room there is, the chosen chapter and its
    // one button on the bottom edge (Josh, 23 Dec 2026)
    // a phone lying down: the painting on the left, the level and the chapter on the right
    final low = lowRoom(context);
    final head = Capsule(
      title: isBct ? copy.titleBct : copy.titleHsk,
      sub: cc.chaptersDone(v.done, v.total, bct: isBct),
      trailing: [
        if (!isBct && _selectedLv > 0)
          MePill(onChanged: () {
            if (mounted) setState(() {});
          }),
      ],
    );
    if (low) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(padding: EdgeInsets.fromLTRB(mq.padding.left + 16, mq.padding.top + 8, 8, 6), child: head),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(mq.padding.left + 6, 0, 0, mq.padding.bottom + 8),
                    child: HuhuTourAnchor(
                      id: 'syllabus.scroll',
                      child: v.scroll(
                        (mq.size.height - mq.padding.vertical - 76).clamp(HandScroll.minHeight, 620.0),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(12, mq.padding.top + 8, mq.padding.right + 16, 10),
                  child: HuhuTourAnchor(id: 'syllabus.levels', child: _levels(p, copy, isBct)),
                ),
                for (final w in v.top)
                  Padding(padding: EdgeInsets.fromLTRB(12, 0, mq.padding.right + 16, 8), child: w),
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: SingleChildScrollView(
                      reverse: true,
                      child: HuhuTourAnchor(id: 'syllabus.card', child: v.card),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(hp, mq.padding.top + 10, hp, 0),
          child: HuhuTourAnchor(
            id: 'syllabus.levels',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                head,
                const SizedBox(height: 10),
                _levels(p, copy, isBct),
              ],
            ),
          ),
        ),
        for (final w in v.top) Padding(padding: EdgeInsets.fromLTRB(hp, 10, hp, 0), child: w),
        const SizedBox(height: 10),
        Expanded(
          child: LayoutBuilder(
            builder: (c, bc) {
              final room = bc.maxHeight - 22;
              final scroll = Padding(
                padding: EdgeInsets.fromLTRB(hp - 14 < 2 ? 2 : hp - 14, 0, hp - 14 < 2 ? 2 : hp - 14, 10),
                child: HuhuTourAnchor(
                  id: 'syllabus.scroll',
                  child: v.scroll(room.clamp(HandScroll.minHeight, 620.0)),
                ),
              );
              // a small phone with large text: the painting keeps its size and the page scrolls under the card
              return room < HandScroll.minHeight ? SingleChildScrollView(child: scroll) : Center(child: scroll);
            },
          ),
        ),
        HuhuTourAnchor(id: 'syllabus.card', child: v.card),
      ],
    );
  }

  /// every HSK level in one row, one tap each; BCT A | B is the switch of its Home
  Widget _levels(Pal p, SyllabusCopy copy, bool isBct) {
    if (isBct) {
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(widthFactor: 1, child: BctLevelSwitch(book: _selectedBct, onPick: _selectBct)),
        ),
      );
    }
    final items = [
            for (var lv = 0; lv <= 6; lv++)
              (
                label: lv == 0 ? copy.stage0Tab : 'HSK $lv',
                text: '$lv',
                on: _selectedLv == lv,
                done: (lv == 0 && SyllabusEngine.isStage0Done(app)) || (lv > 0 && app.lm.realm() >= 2 && lv < app.lm.baseLevel()),
                tap: () => _selectHsk(lv),
              ),
          ];
    final th = Th.of(context);
    return Compact(
      max: 1.2,
      child: SkyZone(
        mist: true,
        child: Glass(
          radius: 999,
          padding: const EdgeInsets.fromLTRB(16, 3, 3, 3),
          child: Builder(
            builder: (c) {
              final pk = Th.pal(c);
              return Row(
                children: [
                  ExcludeSemantics(child: Text('HSK', style: F.s(15, w: FontWeight.w800, c: pk.fg))),
                  const SizedBox(width: 8),
                  for (final it in items)
                    Expanded(
                      child: Press(
                        onTap: it.tap,
                        scale: .92,
                        selected: it.on,
                        label: it.done ? '${it.label}, ${copy.stateSealed()}' : it.label,
                        child: Container(
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: it.on ? th.acc : null,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            it.done && !it.on ? '${it.text}✓' : it.text,
                            maxLines: 1,
                            style: F.s(16, w: it.on ? FontWeight.w800 : FontWeight.w600, c: it.on ? onAccOf(th) : pk.fg),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// how a finished chapter's seal looks
  SealLook _look(ChapterProgress cp) =>
      LessonMarks.sealed(app, cp.ch.id) ? SealLook.good : (cp.learned ? SealLook.learned : SealLook.skipped);

  String _stateWord(SyllabusCopy copy, ChapterState s, [SealLook look = SealLook.learned]) => switch (s) {
    ChapterState.done || ChapterState.credited => switch (look) {
      SealLook.good => app.mapc.sayGood,
      SealLook.learned => app.mapc.sayLearned,
      _ => s == ChapterState.credited ? app.mapc.sayBelow : app.mapc.saySkipped,
    },
    ChapterState.active => copy.stateActive(),
    ChapterState.testOut => copy.stateTestOut(),
    ChapterState.locked => copy.stateLocked(),
  };

  /// the chapter to show first: the open one, else one that can be tested out, else the first unfinished, else the last
  /// (every chapter finished: the gate, which stands past the last one)
  int _openIndex(List<ChapterState> states) {
    if (states.every((s) => s == ChapterState.done || s == ChapterState.credited)) return states.length;
    var i = states.indexOf(ChapterState.active);
    if (i < 0) i = states.indexOf(ChapterState.testOut);
    if (i < 0) i = states.indexWhere((s) => s == ChapterState.locked);
    if (i < 0) i = states.length - 1;
    return i;
  }

  // ---- HSK 1–6 ----
  _View _hskView(BuildContext context, Pal p, SyllabusCopy copy) {
    final lv = _selectedLv;
    final list = SyllabusEngine.progressFor(app, lv);
    final states = [for (final cp in list) cp.state];
    final open = _openIndex(states);
    final picked = _pick == null ? -1 : list.indexWhere((cp) => cp.ch.id == _pick);
    // past the last chapter: the gate
    final sel = _pick == _gate ? list.length : (picked >= 0 ? picked : open);
    final notes = <int, ScrollNote>{};
    for (var ph = 0; ph < 4; ph++) {
      final inPh = list.where((cp) => cp.ch.phase == ph).toList();
      if (inPh.isEmpty) continue;
      final key = 'h$lv-$ph';
      final done = inPh.every((cp) => cp.mastered);
      notes[ph] = ScrollNote(
        open: done,
        read: SyllabusEngine.isChestOpened(app, key),
        title: done ? copy.cultureGift(lv, ph).$1 : '${copy.noteLabel}\n${copy.noteLocked}',
        onTap: done ? () => _openCultureChest(context, key, lv, ph, bct: false) : () => app.toast(copy.chestLockedToast),
      );
    }
    final btReady = app.lm.btOpen() && app.lm.canTest() && lv == app.lm.baseLevel();
    HandScroll scroll(double h) => HandScroll(
      height: h,
      key: _scroll,
      id: 'h$lv',
      label: copy.scrollLabel('HSK $lv'),
      focus: open,
      phaseZh: const ['初期', '中期', '后期', '圆满'],
      phaseNames: [for (var i = 0; i < 4; i++) copy.phaseName(i)],
      gateZh: '劫',
      gateLabel: copy.realmExamGateHsk,
      gateReady: btReady,
      gateSelected: sel == list.length,
      onGate: () => setState(() => _pick = _gate),
      notes: notes,
      stations: [
        for (var i = 0; i < list.length; i++)
          () {
            final cp = list[i];
            final ch = cp.ch;
            final title = ch.titleOf(app.lang);
            final scene = sceneFor(ch.zhTag);
            final due = LessonMarks.revisitDue(app, ch.id);
            return ScrollStation(
              zh: hanNum(ch.index),
              label: '${ch.index}. $title',
              aria: '${copy.chapterN(ch.index)}, $title, ${_stateWord(copy, cp.state, _look(cp))}${due ? ', ${app.mapc.sayDue}' : ''}, ${copy.placeAt(sceneName(scene, app.lang))}',
              state: cp.state,
              look: _look(cp),
              due: due,
              phase: ch.phase,
              scene: scene,
              selected: i == sel,
              onTap: () {
                if (i == sel) {
                  _onTapHskNode(context, cp);
                } else {
                  setState(() => _pick = ch.id);
                }
              },
            );
          }(),
      ],
    );
    return (
      tag: 'HSK $lv',
      done: list.where((cp) => cp.mastered).length,
      total: list.length,
      scroll: scroll,
      top: const [],
      card: sel == list.length ? _gateCard(lv) : _hskCard(context, p, copy, list[sel], sel > 0 ? list[sel - 1].ch : null),
    );
  }

  /// the end of a level: how far the breakthrough is, and the one thing to do about it
  Widget _gateCard(int lv) {
    final m = app.mapc, base = app.lm.baseLevel();
    if (lv > base) return _levelLocked(lv, m.up(lv + 1), lv == 6 ? m.last : null);
    if (lv < base) {
      return _ChapterCard(
        title: m.passedLv(lv),
        line: m.passedLvD,
        go: (m.toLv(base), () => _selectHsk(base)),
      );
    }
    final e = levelEnd();
    return _ChapterCard(title: e.title, line: e.line, share: e.share, go: (e.cta, e.go));
  }

  /// a level above the learner's own: the test that can open it, or how long until it can be taken
  Widget _levelLocked(int lv, String title, [String? other]) {
    final m = app.mapc;
    final wait = app.lm.realm() >= 1 ? SyllabusEngine.realmJumpDaysLeft(app) : 0;
    return _ChapterCard(
      title: other ?? title,
      lockedText: wait > 0 ? '${m.levelLocked(lv)} ${m.jumpWait(wait)}.' : m.levelLocked(lv),
      go: wait > 0 ? (m.toLv(app.lm.baseLevel()), () => _selectHsk(app.lm.baseLevel())) : (m.jumpT, _changeLevel),
    );
  }

  Widget _hskCard(BuildContext context, Pal p, SyllabusCopy copy, ChapterProgress cp, SyllabusChapter? prev) {
    final ch = cp.ch;
    final t = app.t, m = app.mapc;
    const stages = LessonMarks.stages;
    if (ch.level > app.lm.baseLevel()) return _levelLocked(ch.level, ch.titleOf(app.lang));
    if (cp.state == ChapterState.locked) {
      return _ChapterCard(
        title: ch.titleOf(app.lang),
        lockedText: m.locked(prev?.titleOf(app.lang) ?? ''),
        go: (m.toOpen, () => setState(() => _pick = null)),
      );
    }
    final passed = LessonMarks.passedStages(app, ch.id);
    final at = [for (var k = 0; k < stages; k++) k].where((k) => passed & (1 << k) == 0).firstOrNull;
    final test = cp.state == ChapterState.testOut;
    final due = LessonMarks.revisitDue(app, ch.id);
    final finished = LessonMarks.finished(app, ch.id);
    final look = _look(cp);
    final back = (LessonMarks.of(app, ch.id)?.rv ?? 0) - app.lm.today();
    // skipped: no steps are drawn green that were never taken
    final plain = cp.mastered && look == SealLook.skipped && passed == 0;
    // learned before the lessons existed (by its words, grammar and mission): finished, not "start the lesson"
    final old = cp.mastered && cp.learned && !finished && passed == 0;
    return _ChapterCard(
      title: ch.titleOf(app.lang),
      steps: test || plain || old
          ? const []
          : [for (var k = 0; k < stages; k++) finished || passed & (1 << k) != 0 ? 2 : (k == at ? 1 : 0)],
      line: test
          ? app.calm.testOutLine
          : look == SealLook.good
          ? m.good
          : plain
          ? (cp.state == ChapterState.credited ? m.below : m.skipped)
          : old
          ? m.doneBefore
          : finished || at == null
          ? (finished && !due && back > 0 ? m.backIn(back) : copy.stepsAll(stages))
          : copy.stepAt(at + 1, stages, '${t.lsSt[at]}'),
      go: test
          ? (m.testGo, () => _openChapterTestOut(context, ch, locked: true))
          : (!finished && !old) || due
          ? (lessonCta(app, ch.id).$1, () => LessonNav.open(app, ch.id, revisit: lessonCta(app, ch.id).$2))
          : (copy.againWords, () => _hskWords(ch)),
      detail: test ? null : () => _openHskChapterSheet(context, cp),
      jump: cp.state == ChapterState.active
          ? (app.calm.skipChapter, () => _openChapterTestOut(context, ch))
          : old
          ? (copy.openLesson, () => LessonNav.open(app, ch.id))
          : null,
      term: _term(cp.mastered && cp.learned),
    );
  }

  /// the plain names on the card, each explained once (v2.1)
  String? _term(bool done) => done && TermHelp.show(app, TermHelp.done) ? TermHelp.text(app, TermHelp.done) : null;

  // ---- Stage 0 ----
  void _toHsk1() {
    if (mounted) _selectHsk(1);
  }

  /// from Stage 0 on to where the learner stands (HSK 1 for a new one)
  void _fromStage0() {
    if (mounted) _selectHsk(app.lm.baseLevel().clamp(1, 6));
  }

  _View _stage0View(BuildContext context, Pal p, SyllabusCopy copy) {
    final flags = SyllabusEngine.stage0Flags(app);
    final doneN = SyllabusEngine.stage0DoneCount(app);
    final credited = SyllabusEngine.isStage0Credited(app) || SyllabusEngine.isStage0Skipped(app);
    const n = SyllabusEngine.stage0Total;
    ChapterState st(int i) => credited || flags[i]
        ? ChapterState.done
        : ((i == 0 || flags[i - 1]) ? ChapterState.active : ChapterState.locked);
    final states = [for (var i = 0; i < n; i++) st(i)];
    final open = _openIndex(states).clamp(0, n - 1);
    final picked = _pick == null ? -1 : int.tryParse(_pick!.replaceFirst('s0-', '')) ?? -1;
    final sel = picked >= 0 && picked < n ? picked : open;
    final ready = credited || doneN >= n;
    final lesson = copy.stage0Lesson(sel);
    HandScroll scroll(double h) => HandScroll(
      height: h,
      key: _scroll,
      id: 's0',
      label: copy.scrollLabel(copy.stage0Tab),
      focus: open,
      phaseZh: const ['初期'],
      phaseNames: [copy.stage0Header],
      gateZh: 'HSK 1',
      gateLabel: copy.gateHsk1,
      gateReady: ready,
      onGate: ready ? _toHsk1 : () => app.toast(app.mapc.locked(copy.stage0Lesson(n - 1).$1)),
      stations: [
        for (var i = 0; i < n; i++)
          ScrollStation(
            zh: hanNum(i + 1),
            label: '0.${i + 1} ${copy.stage0Lesson(i).$1}',
            aria: '${copy.lessonN(i + 1)}, ${copy.stage0Lesson(i).$1}, ${_stateWord(copy, states[i])}',
            state: states[i],
            phase: 0,
            scene: stage0Scenes[i],
            selected: i == sel,
            onTap: () {
              if (i == sel && states[i] != ChapterState.locked) {
                openStage0Lesson(context, i, onHsk1: _fromStage0);
              } else {
                setState(() => _pick = 's0-$i');
              }
            },
          ),
      ],
    );
    final top = <Widget>[
      if (!ready)
        Row(
          children: [
            Expanded(child: Text(copy.stage0Header, style: F.s(14, w: FontWeight.w700, c: p.fg))),
            const SizedBox(width: 10),
            Tonal(
              label: copy.stage0Skip,
              height: 48,
              onTap: () {
                SyllabusEngine.skipStage0(app);
                _toHsk1();
              },
            ),
          ],
        ),
    ];
    return (
      tag: copy.stage0Tab,
      done: credited ? n : doneN,
      total: n,
      scroll: scroll,
      top: top,
      card: _ChapterCard(
        title: lesson.$1,
        line: states[sel] == ChapterState.locked ? null : lesson.$2,
        lockedText: states[sel] == ChapterState.locked ? app.mapc.locked(copy.stage0Lesson(sel - 1).$1) : null,
        go: ready
            ? (app.mapc.fromStage0(app.lm.baseLevel().clamp(1, 6)), _fromStage0)
            : states[sel] == ChapterState.locked
            ? (app.mapc.toOpen, () => setState(() => _pick = null))
            : (copy.openLesson, () => openStage0Lesson(context, sel, onHsk1: _fromStage0)),
        jump: ready ? (copy.openLesson, () => openStage0Lesson(context, sel, onHsk1: _fromStage0)) : null,
      ),
    );
  }

  // ---- BCT A & B ----
  _View _bctView(BuildContext context, Pal p, SyllabusCopy copy) {
    final book = _selectedBct;
    final list = SyllabusEngine.bctProgressFor(app, book);
    final states = [for (final mp in list) mp.state];
    final open = _openIndex(states);
    final picked = _pick == null ? -1 : list.indexWhere((mp) => mp.mod.id == _pick);
    final sel = _pick == _gate ? list.length : (picked >= 0 ? picked : open);
    final notes = <int, ScrollNote>{};
    for (var ph = 0; ph < 4; ph++) {
      final inPh = list.where((mp) => mp.mod.phase == ph).toList();
      if (inPh.isEmpty) continue;
      final key = 'b$book-$ph';
      final done = inPh.every((mp) => mp.mastered);
      final lvl = book == 'b' ? 2 : 1;
      notes[ph] = ScrollNote(
        open: done,
        read: SyllabusEngine.isChestOpened(app, key),
        title: done ? copy.cultureGift(lvl, ph, bct: true).$1 : '${copy.noteLabel}\n${copy.noteLocked}',
        onTap: done ? () => _openCultureChest(context, key, lvl, ph, bct: true) : () => app.toast(copy.chestLockedToast),
      );
    }
    final examReady = app.bctInfo.waitExam;
    final tag = 'BCT ${book.toUpperCase()}';
    HandScroll scroll(double h) => HandScroll(
      height: h,
      key: _scroll,
      id: 'b$book',
      label: copy.scrollLabel(tag),
      focus: open,
      phaseZh: const ['初期', '中期', '后期', '圆满'],
      phaseNames: [for (var i = 0; i < 4; i++) copy.bctPhaseName(i)],
      gateZh: '考',
      gateLabel: copy.realmExamGateBct,
      gateReady: examReady,
      gateSelected: sel == list.length,
      onGate: () => setState(() => _pick = _gate),
      notes: notes,
      stations: [
        for (var i = 0; i < list.length; i++)
          () {
            final mp = list[i];
            final mod = mp.mod;
            final title = mod.titleOf(app.lang);
            final scene = sceneFor(mod.sealZh);
            return ScrollStation(
              zh: hanNum(mod.index),
              label: '${mod.index}. $title',
              aria: '${copy.moduleN(mod.index)}, $title, ${_stateWord(copy, mp.state, mp.learned ? SealLook.learned : SealLook.skipped)}, ${copy.placeAt(sceneName(scene, app.lang))}',
              state: mp.state,
              look: mp.learned ? SealLook.learned : SealLook.skipped,
              phase: mod.phase,
              scene: scene,
              selected: i == sel,
              onTap: () {
                if (i == sel) {
                  _onTapBctNode(context, mp);
                } else {
                  setState(() => _pick = mod.id);
                }
              },
            );
          }(),
      ],
    );
    return (
      tag: tag,
      done: list.where((mp) => mp.mastered).length,
      total: list.length,
      scroll: scroll,
      top: const [],
      card: sel == list.length ? _bctGateCard(list) : _bctCard(context, copy, list, sel),
    );
  }

  /// the BCT rank exam: how many words are missing, or the way to it (never HSK's change-level test)
  Widget _bctGateCard(List<BctModuleProgress> list) {
    final m = app.mapc, i = app.bctInfo;
    final next = list.where((x) => !x.mastered).firstOrNull;
    return _ChapterCard(
      title: m.bctGate,
      line: i.waitExam ? m.bctReady(i.examBook.toUpperCase()) : (i.toNext == 0 ? m.bctTop : m.bctNeed(i.toNext)),
      go: i.waitExam || list.isEmpty || i.toNext == 0
          ? (m.bctGo, () => app.go('exam'))
          : (SyllabusCopy(app.lang).trainVocab, () => next != null ? _bctWords(next.mod) : _bctBookWords([for (final x in list) x.mod])),
    );
  }

  /// a module is learnt like a chapter: its button opens its lesson, its bar is the lesson's stages
  Widget _bctCard(BuildContext context, SyllabusCopy copy, List<BctModuleProgress> list, int sel) {
    final mp = list[sel], mod = mp.mod, m = app.mapc;
    const stages = LessonMarks.stages;
    if (mp.state == ChapterState.locked) {
      return _ChapterCard(
        title: mod.titleOf(app.lang),
        lockedText: m.locked(sel > 0 ? list[sel - 1].mod.titleOf(app.lang) : ''),
        go: (m.toOpen, () => setState(() => _pick = null)),
      );
    }
    final passed = LessonMarks.passedStages(app, mod.id);
    final at = [for (var k = 0; k < stages; k++) k].where((k) => passed & (1 << k) == 0).firstOrNull;
    final test = mp.state == ChapterState.testOut;
    final plain = mp.mastered && !mp.learned && passed == 0;
    final finished = LessonMarks.finished(app, mod.id);
    final old = mp.mastered && mp.learned && !finished && passed == 0;
    return _ChapterCard(
      title: mod.titleOf(app.lang),
      steps: test || plain || old
          ? const []
          : [for (var k = 0; k < stages; k++) finished || passed & (1 << k) != 0 ? 2 : (k == at ? 1 : 0)],
      line: test
          ? app.calm.testOutLine
          : plain
          ? m.skipped
          : old
          ? m.doneBefore
          : finished || at == null
          ? copy.stepsAll(stages)
          : copy.stepAt(at + 1, stages, '${app.t.lsSt[at]}'),
      go: test
          ? (m.testGo, () => _openBctTestOut(context, mod, locked: true))
          : finished || old
          ? (copy.againWords, () => _bctWords(mod))
          : (lessonCta(app, mod.id).$1, () => LessonNav.open(app, mod.id)),
      detail: test ? null : () => _openBctModuleSheet(context, mp),
      jump: mp.state == ChapterState.active
          ? (app.calm.skipChapter, () => _openBctTestOut(context, mod))
          : old
          ? (copy.openLesson, () => LessonNav.open(app, mod.id))
          : null,
    );
  }

  // ---- Interactive Popovers & Sheets ----
  void _onTapHskNode(BuildContext context, ChapterProgress cp) {
    if (cp.state == ChapterState.testOut) {
      _openChapterTestOut(context, cp.ch, locked: true);
      return;
    }
    if (cp.state == ChapterState.locked) return; // its card says what opens it
    _openHskChapterSheet(context, cp);
  }

  void _onTapBctNode(BuildContext context, BctModuleProgress mp) {
    if (mp.state == ChapterState.testOut) {
      _openBctTestOut(context, mp.mod, locked: true);
      return;
    }
    if (mp.state == ChapterState.locked) return;
    _openBctModuleSheet(context, mp);
  }

  void _openHskChapterSheet(BuildContext context, ChapterProgress cp) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'syllabus_chapter'),
        builder: (ctx) => _HskChapterPage(
          cp: cp,
          onRefresh: () {
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  void _openBctModuleSheet(BuildContext context, BctModuleProgress mp) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'syllabus_bct_module'),
        builder: (ctx) => _BctModulePage(
          mp: mp,
          onRefresh: () {
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  void _openChapterTestOut(BuildContext context, SyllabusChapter ch, {bool locked = false}) => openSkipTest(
    context,
    SkipTest.chapter(ch),
    passed: _next,
    learn: locked ? null : () => LessonNav.open(app, ch.id),
  );

  void _openBctTestOut(BuildContext context, BctModule mod, {bool locked = false}) => openSkipTest(
    context,
    SkipTest.module(mod),
    passed: _next,
    learn: locked ? null : () => LessonNav.open(app, mod.id),
  );

  /// a chapter was passed: the card goes on to the one that is open now
  void _next() {
    if (mounted) setState(() => _pick = null);
  }

  void _openCultureChest(BuildContext context, String key, int lv, int phase, {required bool bct}) {
    final copy = SyllabusCopy(app.lang);
    SyllabusEngine.openChest(app, key);
    setState(() {});
    final (title, body) = copy.cultureGift(lv, phase, bct: bct);
    _openSimplePopover(
      context,
      badge: copy.chestBadge,
      title: title,
      body: body,
      cta: copy.chestSaveCta,
      onCta: () {
        Navigator.of(context).pop();
        app.toast(copy.chestSavedToast);
      },
    );
  }

  /// the change-level test (a learner without a realm gets the placement test itself)
  void _changeLevel() {
    // the wait is recorded by the test when it really begins (ui/tests.dart)
    app.realmJumpPending = true;
    app.go('placement');
  }

  void _openSimplePopover(
    BuildContext context, {
    required String badge,
    required String title,
    required String body,
    String? cta,
    VoidCallback? onCta,
  }) {
    final copy = SyllabusCopy(app.lang);
    openSheet<void>(
      context,
      name: 'syllabus',
      (ctx) {
        final p = Th.of(ctx).p;
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18) + const EdgeInsets.only(top: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: p.sky.pc, borderRadius: BorderRadius.circular(999)),
                      child: Text(badge, style: F.s(12, w: FontWeight.w800, c: p.sky.onPc)),
                    ),
                    const Spacer(),
                    Press(
                      onTap: () => Navigator.of(ctx).pop(),
                      label: copy.closeBtn,
                      child: SizedBox(width: 48, height: 48, child: Center(child: Icon2(I.close, size: 18, color: p.soft))),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(title, style: F.s(16, w: FontWeight.w800, c: p.fg)),
                const SizedBox(height: 8),
                Text(body, style: F.s(13.5, c: p.soft, h: 1.5)),
                if (cta != null && onCta != null) ...[
                  const SizedBox(height: 14),
                  Press(
                    onTap: onCta,
                    label: cta,
                    child: Container(
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: p.sky.primary, borderRadius: BorderRadius.circular(16)),
                      child: Text(cta, style: F.s(13.5, w: FontWeight.w800, c: p.sky.onPrimary)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Full-Page HSK Chapter Textbook ("Buku Pelajaran Bab"):
/// 3-tab study guide (Dialog + Audio, Kosakata + Sentences + Writing, Tata Bahasa + L1 Traps)
/// with the lesson's stages as one bar and a sticky button into the guided lesson; each tab carries its own practice
/// (Josh, 22 Dec 2026: nothing twice on the page).
class _HskChapterPage extends StatefulWidget {
  final ChapterProgress cp;
  final VoidCallback onRefresh;
  const _HskChapterPage({required this.cp, required this.onRefresh});
  @override
  State<_HskChapterPage> createState() => _HskChapterPageState();
}

class _HskChapterPageState extends State<_HskChapterPage> {
  late Future<Lesson?> _lessonFuture = loadLesson(app, widget.cp.ch.id);
  int _tab = 0; // 0 = Dialog, 1 = Kosakata, 2 = Tata Bahasa
  bool _showPinyin = true;
  bool _showTrans = true;

  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    lessonStopAudio();
    super.dispose();
  }

  Widget _togglePill(Pal p, {required String label, required bool on, required VoidCallback onTap}) {
    return Press(
      onTap: onTap,
      selected: on,
      label: label,
      child: Hit48(Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          // on = filled, off = an empty outline (never colour alone)
          color: on ? p.sky.pc : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: on ? p.sky.pc : p.soft.withValues(alpha: .6)),
        ),
        child: Text(
          label,
          style: F.s(12.5, w: FontWeight.w700, c: on ? p.sky.onPc : p.soft),
        ),
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final copy = SyllabusCopy(app.lang);
    final list = SyllabusEngine.progressFor(app, widget.cp.ch.level);
    final live = list.where((x) => x.ch.id == widget.cp.ch.id).firstOrNull ?? widget.cp;
    final ch = live.ch;
    final (ctaLabel, revisit) = lessonCta(app, ch.id);
    final passed = LessonMarks.passedStages(app, ch.id);
    final stages = LessonMarks.stages;
    // the first stage not passed yet (all passed: none)
    final at = [for (var k = 0; k < stages; k++) if (passed & (1 << k) == 0) k].firstOrNull;

    return FutureBuilder<Lesson?>(
      future: _lessonFuture,
      builder: (context, snap) {
        final l = snap.data;
        final ready = snap.connectionState == ConnectionState.done;
        return _StudyPage(
          title: ch.titleOf(app.lang),
          sub: 'HSK ${ch.level} · ${copy.chapterN(ch.index)}',
          scroll: _scroll,
          bottom: ready && l == null
              ? Text(t.lsNoLesson, textAlign: TextAlign.center, style: F.s(14, c: p.soft))
              : BottomAct(
                  // the open tab's own practice: always the quiet link under the lesson (mock a3)
                  link: switch (_tab) {
                    1 => '${copy.trainVocab}${live.wordsDone ? ' ✓' : ''}',
                    2 => '${copy.trainGrammar}${live.grammarDone ? ' ✓' : ''}',
                    _ => null,
                  },
                  onLink: () {
                    Navigator.of(context).pop();
                    _tab == 1 ? _hskWords(ch) : _hskGrammar(ch);
                  },
                  label: ctaLabel,
                  onTap: l == null
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          LessonNav.open(app, ch.id, revisit: revisit);
                        },
                ),
          children: [
            SegPill(
              items: [copy.tabDialog, copy.tabVocab, copy.tabGrammar],
              selected: _tab,
              wide: true,
              height: 48,
              onSky: true,
              onSelect: (i) => setState(() => _tab = i),
            ),
            const SizedBox(height: 12),
            // the guided lesson's stages in one bar, on the dialogue's tab
            if (l != null && _tab == 0)
              Semantics(
                label: at == null ? copy.stepsAll(stages) : copy.stepAt(at + 1, stages, '${t.lsSt[at]}'),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                  child: Row(
                    children: [
                      for (var k = 0; k < stages; k++) ...[
                        if (k > 0) const SizedBox(width: 5),
                        Expanded(
                          child: Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: passed & (1 << k) != 0 ? p.good : (k == at ? p.gold : p.skyInk().fg.withValues(alpha: .18)),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            switch (_tab) {
              0 => _buildDialogTab(context, th, p, copy, live, ch, l, ready),
              1 => _buildVocabTab(context, th, p, copy, live, ch, l),
              _ => _buildGrammarTab(context, th, p, copy, live, ch),
            },
          ],
        );
      },
    );
  }

  Widget _buildDialogTab(BuildContext context, Th th, Pal p, SyllabusCopy copy, ChapterProgress live, SyllabusChapter ch, Lesson? l, bool ready) {
    final t = app.t;
    final turns = l?.dialogue ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // (with story pictures the first of them opens the page)
        if (l != null && !StoryPics.on(l)) ...[
          LessonPic(sceneId: l.sceneId, place: l.place, height: lessonSmall(context) ? 110 : 150),
          const SizedBox(height: 12),
        ],
        if (turns.isNotEmpty) ...[
          // Controls: play the dialogue at the left, what stands under the hanzi at the right
          Row(
            children: [
              if (lessonCanHear())
                Flexible(
                  child: Press(
                    onTap: () => lessonSay(turns.map((e) => e.zh).join(' ')),
                    label: copy.playDialogue,
                    child: Hit48(Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon2(I.play, size: 15, color: th.acc),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            copy.playDialogue,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: F.s(14, w: FontWeight.w800, c: th.acc),
                          ),
                        ),
                      ],
                    )),
                  ),
                ),
              const Spacer(),
              _togglePill(p, label: copy.togglePinyin, on: _showPinyin, onTap: () => setState(() => _showPinyin = !_showPinyin)),
              const SizedBox(width: 6),
              _togglePill(p, label: copy.toggleTrans, on: _showTrans, onTap: () => setState(() => _showTrans = !_showTrans)),
            ],
          ),
          const SizedBox(height: 6),
          if (l != null && StoryPics.on(l)) StoryDialogue(l, py: _showPinyin, tr: _showTrans),
          // the second conversation (HSK 3 up), told in its own four pictures
          if (l != null && StoryPics.on(l) && l.second.isNotEmpty) ...[
            CalmH(l.secondTitle),
            StoryDialogue(l, py: _showPinyin, tr: _showTrans, second: true),
          ],
          for (var i = l != null && StoryPics.on(l) ? StoryPics.first(l).length : 0; i < turns.length; i++)
            _turn(
              p,
              th,
              key: ValueKey('${turns[i].talkId}_$i'),
              me: turns[i].learner,
              who: castLabel(app, turns[i].learner ? l!.learner : l!.talkWhoFor(turns[i].talkId)),
              zh: turns[i].zh,
              py: _showPinyin ? turns[i].py : '',
              tr: _showTrans ? turns[i].tr : '',
              // its own line's recording (without the turn every line played the first one's)
              onTap: lineCanHear(turns[i])
                  ? () => lessonSay(turns[i].zh, py: turns[i].py, talkId: turns[i].talkId, turn: turns[i].turn, part: turns[i].part)
                  : null,
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => openMeSheet(context).then((_) {
                if (mounted) setState(() => _lessonFuture = loadLesson(app, ch.id));
              }),
              child: Text(t.meEdit(castLabel(app, 'ni')), style: F.s(13, w: FontWeight.w700, c: th.acc)),
            ),
          ),
        ] else if (ready) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.line),
            ),
            child: Text(copy.noDialogueYet, style: F.s(13.5, c: p.soft, h: 1.45)),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 4),
        _trainRow(
          p,
          han: '说',
          label: copy.trainMission,
          sub: copy.trainMissionSub,
          done: live.missionDone,
          onTap: () {
            Navigator.of(context).pop();
            _hskMission(ch);
          },
        ),
        // plan v10.4: the chapter's Latihan bicara (HSK 1–3; loaded with the lesson)
        if (ready) ShadowSection(ch: ch, book: ShadowBook.cur, onChanged: () => mounted ? setState(() {}) : null),
        // L1 Contrastive Cultural & Usage Tip
        if (ch.tipOf(app.lang).isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.gold.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(copy.tipL1Label, style: F.s(12.5, w: FontWeight.w800, c: p.gold)),
                const SizedBox(height: 4),
                Text(ch.tipOf(app.lang), style: F.s(13.5, c: p.fg, h: 1.5)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// one line of the dialogue as a bubble: the other person at the left, you at the right; a tap says it
  Widget _turn(
    Pal p,
    Th th, {
    required Key key,
    required bool me,
    required String who,
    required String zh,
    required String py,
    required String tr,
    VoidCallback? onTap,
  }) {
    const big = Radius.circular(18), small = Radius.circular(6);
    final face = Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: p.sky.pc),
      child: Text(
        who.characters.first.toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: F.s(15, family: F.hz, w: FontWeight.w700, c: p.sky.onPc, h: 1),
      ),
    );
    final bubble = Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 11),
      decoration: BoxDecoration(
        color: me ? p.sky.pc : p.cardC,
        borderRadius: BorderRadius.only(topLeft: me ? big : small, topRight: me ? small : big, bottomLeft: big, bottomRight: big),
        border: Border.all(color: me ? p.sky.pc : p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(zh, style: F.s(18, family: F.hz, w: FontWeight.w700, c: me ? p.sky.onPc : p.fg, h: 1.35)),
          if (py.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(py, style: F.s(13, c: me ? p.sky.onPc : th.acc, h: 1.35)),
          ],
          if (tr.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(tr, style: F.s(13.5, c: me ? p.sky.onPc : p.soft, h: 1.4)),
          ],
        ],
      ),
    );
    return Press(
      key: key,
      onTap: onTap,
      label: '$who: $zh',
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: me ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!me) ...[face, const SizedBox(width: 8)] else const SizedBox(width: 24),
            Flexible(child: bubble),
            if (me) ...[const SizedBox(width: 8), face] else const SizedBox(width: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildVocabTab(BuildContext context, Th th, Pal p, SyllabusCopy copy, ChapterProgress live, SyllabusChapter ch, Lesson? l) {
    final words = ch.pillarWords;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WordRows([
          for (final w in words)
            if (l != null && StoryPics.on(l) ? StoryPics.sentence(l, w) : (w.z, app.tr(w)) case (final z, final tr)) (h: w.h, p: w.p, m: app.m1(w), z: z, tr: tr),
        ], pic: l == null || !StoryPics.on(l) ? null : (h) {
          final w = words.where((x) => x.h == h).firstOrNull;
          final m = w == null ? null : StoryPics.of(l, w);
          return m == null ? null : StoryPic(StoryPics.id(l, m.pic), mark: m, radius: 18, label: app.m1(w!));
        }),
        // Optional Root Stroke Boost
        if (ch.rootChars.isNotEmpty) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.line),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(copy.bonusStrokeTitle, style: F.s(13, w: FontWeight.w800, c: p.fg)),
                      const SizedBox(height: 3),
                      Text(copy.bonusStrokeDesc(ch.rootChars.join(' · ')), style: F.s(12, c: p.soft, h: 1.4)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Press(
                  onTap: () async {
                    final chars = ch.rootChars.join();
                    final py = [
                      for (final c in ch.rootChars)
                        ch.words.where((w) => w.h == c).firstOrNull?.p ?? '',
                    ].where((x) => x.isNotEmpty).join(' · ');
                    await openWriteSheet(context, hanzi: chars, pinyin: py);
                    SyllabusEngine.markStrokeBonusDone(app, ch.id);
                    if (mounted) setState(() {});
                    widget.onRefresh();
                  },
                  label: live.strokeBonusDone ? copy.doneChip : copy.writeAction,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: live.strokeBonusDone ? p.good.withValues(alpha: 0.16) : p.sky.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      live.strokeBonusDone ? copy.doneChip : copy.writeAction,
                      style: F.s(12.5, w: FontWeight.w800, c: live.strokeBonusDone ? p.good : p.sky.onPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGrammarTab(BuildContext context, Th th, Pal p, SyllabusCopy copy, ChapterProgress live, SyllabusChapter ch) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GramList(ch.grammar),
      ],
    );
  }
}

/// a chapter's or a module's page: the painting, its name, what it holds, one button on the bottom edge
class _StudyPage extends StatelessWidget {
  final String title, sub;
  final List<Widget> children;
  final Widget bottom;
  final ScrollController? scroll;
  const _StudyPage({required this.title, required this.sub, required this.children, required this.bottom, this.scroll});
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final side = math.max(16.0, (mq.size.width - 680) / 2);
    return Scaffold(
      backgroundColor: Th.pal(context).bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PaintedSky(live: false),
          BottomRoom(
            bottom: bottom,
            child: SingleChildScrollView(
              controller: scroll,
              padding: EdgeInsets.fromLTRB(side, mq.padding.top + 10, side, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Capsule(title: title, sub: sub, onBack: () => Navigator.of(context).pop()),
                  const SizedBox(height: 12),
                  ...children,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// a tab's own practice, one quiet row: a hanzi, its name, a tick once that part of the chapter is done
Widget _trainRow(Pal p, {required String han, required String label, String? sub, required bool done, required VoidCallback onTap}) {
  return Press(
    onTap: onTap,
    scale: .98,
    label: '$label${done ? ', ✓' : ''}',
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
      constraints: const BoxConstraints(minHeight: 60),
      decoration: BoxDecoration(
        color: p.cardC,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [
          HanMark(han),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: F.s(15, w: FontWeight.w800, c: p.fg)),
                if (sub != null) Text(sub, style: F.s(12.5, c: p.soft, h: 1.35)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (done) Text('✓', style: F.s(16, w: FontWeight.w800, c: p.good)) else Icon2(I.chevRight, size: 17, color: p.soft),
        ],
      ),
    ),
  );
}

/// Full-Page BCT Business Study Module Classroom (Kosakata Bisnis + Tata Bahasa + 3 Pillars).
class _BctModulePage extends StatefulWidget {
  final BctModuleProgress mp;
  final VoidCallback onRefresh;
  const _BctModulePage({required this.mp, required this.onRefresh});
  @override
  State<_BctModulePage> createState() => _BctModulePageState();
}

class _BctModulePageState extends State<_BctModulePage> {
  int _tab = 0; // 0 = Kosakata, 1 = Tata Bahasa

  @override
  void dispose() {
    app.stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final copy = SyllabusCopy(app.lang);
    final mp = widget.mp;
    final mod = mp.mod;
    final lang = app.lang;

    void out(void Function() go) {
      Navigator.of(context).pop();
      go();
    }

    return _StudyPage(
      title: mod.titleOf(lang),
      sub: 'BCT ${mod.book.toUpperCase()} · M${mod.index}',
      bottom: BottomAct(
        label: lessonCta(app, mod.id).$1,
        onTap: () => out(() => LessonNav.open(app, mod.id)),
        // the tab's own practice, always the quiet link under the lesson (mock a3)
        link: _tab == 0 ? '${copy.trainVocab}${mp.wordsDone ? ' ✓' : ''}' : '${copy.trainGrammar}${mp.grammarDone ? ' ✓' : ''}',
        onLink: () => out(() => _tab == 0 ? _bctWords(mod) : _bctGrammar(mod)),
      ),
      children: [
        SegPill(
          items: [copy.tabVocab, copy.tabGrammar],
          selected: _tab,
          wide: true,
          height: 48,
          onSky: true,
          onSelect: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: 12),
        if (_tab == 0) ...[
          _trainRow(p, han: '说', label: copy.trainMission, done: mp.missionDone, onTap: () => out(() => _bctMission(mod))),
          WordRows([
            for (final w in mod.core)
              (h: w.h, p: w.p, m: w.t[lang] ?? w.t['en'] ?? w.t['id'] ?? '', z: w.z ?? '', tr: w.x?[lang] ?? w.x?['en'] ?? ''),
          ]),
        ] else ...[
          GramList(mod.grammar),
        ],
      ],
    );
  }
}

/// the five skills as bars (the Soul Sea's progress card and the BCT statistics)
class SkillBars extends StatelessWidget {
  const SkillBars({super.key});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final copy = SyllabusCopy(app.lang);
    final vals = SyllabusEngine.computeFiveSkills(app).asList;
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    return Column(
      children: [
        for (var i = 0; i < 5; i++)
          Padding(
            padding: EdgeInsets.only(top: i > 0 ? 9 : 0),
            child: Row(
              children: [
                SizedBox(
                  width: big ? 138 : 112,
                  child: Text(
                    copy.skillName(i),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: F.s(13, w: FontWeight.w600, c: p.fg),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: FillBar(value: vals[i] / 100, color: vals[i] >= 75 ? p.good : p.gold, height: 7)),
                SizedBox(
                  width: big ? 60 : 44,
                  child: Text(
                    '${vals[i]}%',
                    textAlign: TextAlign.right,
                    style: F.s(13, w: FontWeight.w700, c: p.soft, feat: F.tab),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Compact card of the BCT statistics (商海; the Soul Sea has its own progress card, realm.dart SoulProgress):
/// displays Syllabus chapter completion + 5-skill balance + 1-tap Peta Bab (chapter map) button.
class SyllabusSoulCard extends StatelessWidget {
  const SyllabusSoulCard({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final copy = SyllabusCopy(app.lang);
    final snap = SyllabusEngine.activeSnapshot(app);

    return Glass(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(copy.soulCardTitle, style: F.s(14.5, w: FontWeight.w800, c: p.fg)),
                    const SizedBox(height: 2),
                    Text(
                      copy.soulChaptersStat(snap.chaptersDone, snap.chaptersTotal, snap.levelTag),
                      style: F.s(12, c: p.soft),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Press(
                onTap: () => app.go('syllabus'),
                label: copy.mapBtn,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(color: p.sky.pc, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(copy.mapBtn, style: F.s(12, w: FontWeight.w800, c: p.sky.onPc)),
                      const SizedBox(width: 2),
                      Icon2(I.chevRight, size: 13, color: p.sky.onPc),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const SkillBars(),
        ],
      ),
    );
  }
}

// ---- the pillars' actions, shared by the chapter card and the chapter sheet ----
void _hskWords(SyllabusChapter ch) {
  final core = ch.pillarWords;
  final unlearned = [for (final w in core) if (!app.lm.mem.containsKey(w.id)) w];
  app.startTargetedCards((unlearned.isNotEmpty ? unlearned : core).take(12).toList());
}

/// the grammar book at the first point of the chapter not practised yet; the pillar fills itself as the points are
/// practised (only a chapter with nothing to practise is marked on opening)
void _hskGrammar(SyllabusChapter ch) {
  app.gramBook = 'h3';
  app.gramLevel = ch.level;
  _openGrammarAt(ch.grammar, ch.id);
}

void _openGrammarAt(List<GPoint> pts, String id) {
  final todo = pts.where((p) => p.practisable && !app.gprog.j.containsKey(p.id));
  final first = todo.isNotEmpty ? todo.first : (pts.isNotEmpty ? pts.first : null);
  if (first != null) app.gramPoint = first.id;
  if (!pts.any((p) => p.practisable)) SyllabusEngine.markGrammarDone(app, id);
  app.go('grammar');
}

/// the chapter's next dialogue not played yet (from HSK 3 a chapter has two); the mission pillar fills when every one
/// was played to the end (daily_talk.dart)
Future<void> _hskMission(SyllabusChapter ch) async {
  dailyStart = SyllabusEngine.nextTalk(app, ch);
  await app.ensureDailyTalk();
  app.go('dailytalk');
}

/// cards on the module's core words not strong yet (the BCT study screen opens them)
void _bctWords(BctModule mod) {
  app.bctBook = mod.book;
  final todo = [for (final w in mod.core) if (app.bprog.level(w.h) < SyllabusEngine.strongLevel) w.h];
  app.bctPendingWords = (todo.isNotEmpty ? todo : [for (final w in mod.core) w.h]).take(12).toList();
  app.go('home');
}

/// every module is done: the words of the whole book that are not strong yet, the met ones first with a few new ones
void _bctBookWords(List<BctModule> mods) {
  final met = <String>[], fresh = <String>[];
  for (final m in mods) {
    for (final w in m.core) {
      if (app.bprog.level(w.h) >= SyllabusEngine.strongLevel) continue;
      (app.bprog.seen(w.h) ? met : fresh).add(w.h);
    }
  }
  met.sort((x, y) => app.bprog.level(x).compareTo(app.bprog.level(y)));
  final few = fresh.take(math.max(4, 12 - met.length));
  final pick = {...met.take(12 - few.length), ...few};
  app.bctBook = mods.first.book;
  app.bctPendingWords = pick.isNotEmpty ? pick.toList() : null;
  app.go('home');
}

void _bctGrammar(BctModule mod) {
  app.gramBook = 'bct';
  app.gramLevel = mod.book == 'b' ? 2 : 1;
  _openGrammarAt(mod.grammar, mod.id);
}

/// the module's own business dialogue (content/speak/bct_missions.py), played like a daily conversation; it fills the
/// mission pillar when played to the end
Future<void> _bctMission(BctModule mod) async {
  final bank = await app.ensureDailyTalk();
  if (bank?.all.any((s) => s.id == mod.id) ?? false) {
    dailyStart = mod.id;
    app.go('dailytalk');
  } else {
    app.toast(app.mapc.noTalk);
  }
}

/// the chosen chapter under the scroll: its seal, name and place, the three pillars, one main action
/// the chosen chapter on the page's bottom edge: its name (a tap opens the chapter's page), where it stands, one button
class _ChapterCard extends StatelessWidget {
  final String title;
  final String? line, lockedText, term;
  final List<int> steps; // 2 done, 1 to do now, 0 later
  final (String, VoidCallback)? go, jump;
  final VoidCallback? detail;

  /// how much of the level is known, with the line where the breakthrough opens
  final double? share;
  const _ChapterCard({
    required this.title,
    this.line,
    this.lockedText,
    this.term,
    this.steps = const [],
    this.share,
    required this.go,
    this.detail,
    this.jump,
  });

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    final head = Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: F.s(20, w: FontWeight.w800, c: p.fg, h: 1.25)),
          ),
        ),
        if (detail != null) Icon2(I.chevRight, size: 18, color: p.soft),
      ],
    );
    final Widget? link = jump == null
        ? null
        : Press(
            onTap: jump!.$2,
            label: jump!.$1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                widthFactor: 1,
                alignment: big ? Alignment.centerLeft : Alignment.centerRight,
                child: Text(jump!.$1, style: F.s(14, w: FontWeight.w800, c: th.acc)),
              ),
            ),
          );
    final text = line ?? lockedText;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .5),
      child: BottomPaper(
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (detail == null)
                          head
                        else
                          Press(
                            onTap: detail,
                            scale: .98,
                            label: '$title, ${app.calm.openChapter}',
                            child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 48), child: head),
                          ),
                        if (share != null) ...[
                          const SizedBox(height: 10),
                          CutBar(value: share!, cut: .8, label: app.mapc.opens80, color: p.gold),
                        ],
                        if (steps.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          ExcludeSemantics(
                            child: Row(
                              children: [
                                for (var k = 0; k < steps.length; k++) ...[
                                  if (k > 0) const SizedBox(width: 5),
                                  Expanded(
                                    child: Container(
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: steps[k] == 2 ? p.good : (steps[k] == 1 ? p.gold : p.line),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        if (big) ...[
                          if (text != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(text, style: F.s(14, c: p.soft, h: 1.45)),
                            ),
                          ?link,
                        ] else
                          Row(
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  child: Text(text ?? '', style: F.s(14, c: p.soft, h: 1.45)),
                                ),
                              ),
                              if (link != null) ...[const SizedBox(width: 12), link],
                            ],
                          ),
                        if (term != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: TermLine(term!)),
                      ],
                    ),
                  ),
                ),
                if (go != null) ...[
                  const SizedBox(height: 6),
                  MainBtn(go!.$1, wide: true, radius: 28, big: true, fit: true, onTap: go!.$2),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// a one-line explanation of a plain name, shown the first time it is on screen ([TermHelp], v2.1)
class TermLine extends StatelessWidget {
  final String text;
  const TermLine(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(top: 1), child: Icon2(I.star, size: 13, color: p.gold)),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: F.s(12, c: p.soft, h: 1.3))),
      ],
    );
  }
}

/// the words of a chapter or a module as one list: the hanzi, how it sounds, what it means; a tap opens the sentence
/// it lives in and the way to write it (mock a3)
class WordRows extends StatefulWidget {
  final List<({String h, String p, String m, String z, String tr})> words;

  /// the word's place in the chapter's story, over its sentence (null: none)
  final Widget? Function(String h)? pic;
  const WordRows(this.words, {super.key, this.pic});
  @override
  State<WordRows> createState() => _WordRowsState();
}

class _WordRowsState extends State<WordRows> {
  /// the first one stands open and shows what a tap does
  int? open = 0;
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return CalmList([
      for (final (i, w) in widget.words.indexed)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    expanded: open == i,
                    child: Press(
                    onTap: () => setState(() => open = open == i ? null : i),
                    scale: .99,
                    label: '${w.h}, ${w.p}, ${w.m}',
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 13, 4, 13),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 74,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(w.h, locale: const Locale('zh', 'CN'), style: F.s(26, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.2)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(w.m, style: F.s(16, w: FontWeight.w700, c: p.fg, h: 1.3)),
                                Text(w.p, style: F.s(16, c: p.soft, h: 1.3)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    ),
                  ),
                ),
                Spk(w.h, pinyin: w.p, size: 40),
                const SizedBox(width: 8),
              ],
            ),
            AnimatedSize(
              duration: motion(context, MD.base),
              alignment: Alignment.topCenter,
              child: open != i
                  ? const SizedBox(width: double.infinity)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                      if (widget.pic?.call(w.h) case final x?) Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: x),
                      Padding(
                      padding: const EdgeInsets.fromLTRB(104, 0, 8, 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (w.z.isNotEmpty)
                                  Text(w.z, locale: const Locale('zh', 'CN'), style: F.s(18, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.4)),
                                if (w.tr.isNotEmpty) Text(w.tr, style: F.s(16, c: p.soft, h: 1.4)),
                              ],
                            ),
                          ),
                          if (w.z.isNotEmpty) Spk(w.z, size: 40),
                          WriteBtn(w.h, pinyin: w.p, meaning: w.m, size: 40),
                        ],
                      ),
                    )]),
            ),
          ],
        ),
    ]);
  }
}
