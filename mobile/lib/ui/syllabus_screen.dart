/// XueCi Syllabus Map (Peta Silabus): one level as a hand scroll (`syllabus_scroll.dart`) for Stage 0, HSK 1–6 and
/// BCT A–B, the chosen chapter's card under it (its three pillars and one main action), the Stage 0 lesson sheet,
/// the 3-pillar chapter sheet (+ optional root-stroke boost), the chapter test-out (>= 80% unlocks) and the 14-day
/// level jump.
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/grammar.dart' show GPoint;
import '../app/shadow.dart' show ShadowBook;
import '../app/lesson.dart' show Lesson, LessonMarks, LessonNav, castLabel, lessonSeals;
import '../app/syllabus.dart';
import '../app/syllabus_i18n.dart';
import '../app/syllabus_content.dart';
import '../app/term_help.dart';
import 'daily_talk.dart' show dailyStart;
import 'focus.dart' show Capsule;
import 'glass.dart';
import 'huhu_art.dart';
import 'huhu_tour_overlay.dart';
import 'icons.dart';
import 'kit.dart';
import 'lesson.dart' show loadLesson;
import 'lesson/chapter_sheet.dart' show lessonCta, lessonNext;
import 'lesson/shadow_section.dart' show ShadowSection;
import 'lesson/common.dart' show LMain, LessonPic, lessonCanHear, lessonSay, lessonSmall, lessonStopAudio;
import 'me_row.dart';
import 'me_setup.dart' show openMeSheet;
import 'sheet.dart' show openSheet;
import 'syllabus_scroll.dart';
import 'theme.dart';
import 'word_ui.dart' show Spk;
import 'write_sheet.dart' show WriteBtn, openWriteSheet;

/// Shared 1-click direct execution used by Home's Unified Card, Laoshi Huhu, and the Syllabus Path.
/// Launches the learner straight into the next uncompleted pillar without extra intermediate screens.
Future<void> launchSyllabusNextStep(BuildContext context) async {
  final snap = SyllabusEngine.activeSnapshot(app);
  final copy = SyllabusCopy(app.lang);

  if (snap.inStage0) {
    final flags = SyllabusEngine.stage0Flags(app);
    final nextIdx = flags.indexWhere((x) => !x);
    if (nextIdx >= 0) {
      openStage0LessonSheet(context, nextIdx);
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
      app.toast(copy.crackUnlockedLabel);
      app.go('syllabus');
    case NextPillarKind.stage0:
      app.go('syllabus');
  }
}

/// Opens the Stage 0 foundation lesson as a full page (reading + listen-only tone audio + instant check).
void openStage0LessonSheet(BuildContext context, int index) {
  final copy = SyllabusCopy(app.lang);
  final lesson = copy.stage0Lesson(index);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'syllabus_stage0'),
      builder: (_) => _Stage0LessonPage(index: index, lesson: lesson),
    ),
  );
}

class _Stage0LessonPage extends StatefulWidget {
  final int index;
  final (String, String, String, String, List<String>, int) lesson;
  const _Stage0LessonPage({required this.index, required this.lesson});
  @override
  State<_Stage0LessonPage> createState() => _Stage0LessonPageState();
}

class _Stage0LessonPageState extends State<_Stage0LessonPage> {
  int? _picked;
  // the answers turned round by the lesson's number, so the right one (written first in the copy) is not
  // always on top: lesson 1 last, 2 in the middle, 3 first, 4 last
  late final List<int> _order = () {
    final n = widget.lesson.$5.length;
    final r = (widget.index + 1) % n;
    return [for (var i = 0; i < n; i++) (i + r) % n];
  }();

  @override
  void dispose() {
    final cur = app.activeTts.value;
    if (cur != null && cur.startsWith('s0_${widget.index}_')) {
      app.stopSpeaking();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final copy = SyllabusCopy(app.lang);
    final (title, sub, body, qPrompt, opts, ans) = widget.lesson;
    final samples = copy.stage0AudioSamples(widget.index);
    final right = _picked == ans;

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 14, 6),
              child: Row(
                children: [
                  Press(
                    onTap: () => Navigator.of(context).pop(),
                    label: copy.closeBtn,
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(child: Icon2(I.back, size: 20, color: p.fg)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: p.sky.pc, borderRadius: BorderRadius.circular(999)),
                    child: Text('0.${widget.index + 1}', style: F.s(12, w: FontWeight.w800, c: p.sky.onPc)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(title, style: F.s(16, w: FontWeight.w800, c: p.fg)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(sub, style: F.s(13, w: FontWeight.w600, c: p.soft)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: p.line),
                      ),
                      child: Text(body, style: F.s(14, c: p.fg, h: 1.55)),
                    ),
                    if (samples.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(copy.stage0ToneTitle, style: F.s(13.5, w: FontWeight.w800, c: p.fg)),
                      const SizedBox(height: 4),
                      Text(copy.stage0ToneNote, style: F.s(12.5, c: p.soft, h: 1.4)),
                      const SizedBox(height: 10),
                      ValueListenableBuilder<String?>(
                        valueListenable: app.activeTts,
                        builder: (_, active, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var si = 0; si < samples.length; si++) ...[
                              if (si > 0) const SizedBox(height: 8),
                              Builder(
                                builder: (_) {
                                  final (tag, zh, py, desc) = samples[si];
                                  final ttsId = 's0_${widget.index}_$si';
                                  final playing = active == ttsId;
                                  return Press(
                                    onTap: () {
                                      if (playing) {
                                        app.stopSpeaking();
                                        return;
                                      }
                                      app.speakText(zh, pinyin: py.split('→').last.trim(), slow: true, id: ttsId);
                                    },
                                    label: '$tag $zh $py',
                                    child: Container(
                                      constraints: const BoxConstraints(minHeight: 54),
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: playing ? p.sky.pc.withValues(alpha: 0.45) : p.surface,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: playing ? p.sky.primary : p.line,
                                          width: playing ? 1.5 : 1,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: p.sky.pc,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(tag, style: F.s(11.5, w: FontWeight.w800, c: p.sky.onPc)),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(zh, style: F.s(20, w: FontWeight.w700, c: p.fg, family: F.zh)),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(py, style: F.s(13, w: FontWeight.w700, c: p.fg)),
                                                Text(desc, style: F.s(12, c: p.soft)),
                                              ],
                                            ),
                                          ),
                                          Icon2(I.speaker, size: 18, color: playing ? p.sky.primary : p.soft),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Text(qPrompt, style: F.s(13.5, w: FontWeight.w700, c: p.fg)),
                    const SizedBox(height: 8),
                    for (var idx = 0; idx < _order.length; idx++) ...[
                      if (idx > 0) const SizedBox(height: 8),
                      Builder(
                        builder: (_) {
                          final i = _order[idx];
                          return Press(
                            onTap: () => setState(() => _picked = i),
                            label: opts[i],
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 48),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: _picked == i
                                    ? (i == ans ? p.good.withValues(alpha: 0.16) : p.bad.withValues(alpha: 0.16))
                                    : p.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _picked == i ? (i == ans ? p.good : p.bad) : p.line,
                                  width: _picked == i ? 1.6 : 1,
                                ),
                              ),
                              alignment: Alignment.centerLeft,
                              child: Text(opts[i], style: F.s(13.5, w: FontWeight.w700, c: p.fg)),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
              decoration: BoxDecoration(
                color: p.bg,
                border: Border(top: BorderSide(color: p.line)),
              ),
              child: Press(
                onTap: () {
                  SyllabusEngine.completeStage0Lesson(app, widget.index);
                  Navigator.of(context).pop();
                  if (SyllabusEngine.isStage0Done(app)) {
                    app.toast(copy.stage0CompleteToast);
                  } else {
                    app.toast('0.${widget.index + 1} ${copy.doneChip}');
                  }
                },
                label: right ? copy.doneChip : copy.markDoneAction,
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: right ? p.good : p.sky.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    right ? copy.doneChip : copy.markDoneAction,
                    style: F.s(14, w: FontWeight.w800, c: right ? Colors.white : p.sky.onPrimary),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Main 3D Winding Syllabus Path Screen (HSK 1–6 + Stage 0, and BCT A–B).
class SyllabusScreen extends StatefulWidget {
  const SyllabusScreen({super.key});
  @override
  State<SyllabusScreen> createState() => _SyllabusScreenState();
}

/// what one level shows: its scroll, the card of the chosen chapter and the numbers above them
typedef _View = ({String tag, int done, int total, Widget scroll, Widget card, List<Widget> top, List<(int, int)> phases});

class _SyllabusScreenState extends State<SyllabusScreen> {
  late int _selectedLv;
  late String _selectedBct;
  String? _pick; // the chapter the card shows (null = the open one)
  final _scroll = GlobalKey<HandScrollState>();

  @override
  void initState() {
    super.initState();
    _syncDefaultLevel();
  }

  void _syncDefaultLevel() {
    final snap = SyllabusEngine.activeSnapshot(app);
    final savedLv = app.note['sy_lv'];
    _selectedLv = savedLv is num && savedLv.toInt() >= 0 && savedLv.toInt() <= 6
        ? savedLv.toInt()
        : (snap.inStage0 ? 0 : (snap.isBct ? 1 : snap.level.clamp(1, 6)));
    final savedBct = app.note['sy_bct'];
    _selectedBct = savedBct == 'a' || savedBct == 'b'
        ? savedBct as String
        : (app.bctBook == 'b' ? 'b' : 'a');
  }

  void _level(VoidCallback f) => setState(() {
    f();
    _pick = null;
  });

  void _selectHsk(int lv) {
    _level(() => _selectedLv = lv);
    app.note['sy_lv'] = lv;
    app.saveNote();
  }

  void _selectBct(String bk) {
    _level(() => _selectedBct = bk);
    app.note['sy_bct'] = bk;
    app.saveNote();
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final copy = SyllabusCopy(app.lang);
    final mq = MediaQuery.of(context);
    final isBct = app.bctMode;
    final v = isBct ? _bctView(context, p, copy) : (_selectedLv == 0 ? _stage0View(context, p, copy) : _hskView(context, p, copy));
    final hp = (mq.size.width - 640) / 2 > 16 ? (mq.size.width - 640) / 2 : 16.0;
    // the plain names on this page, each explained once (v2.1)
    final terms = [
      if (TermHelp.show(app, TermHelp.jump)) TermHelp.jump,
      if (v.done > 0 && TermHelp.show(app, TermHelp.done)) TermHelp.done,
    ];

    final chips = isBct
        ? [
            for (final bk in const ['a', 'b'])
              _levelChip(p, label: 'BCT ${bk.toUpperCase()}', active: _selectedBct == bk, onTap: () => _selectBct(bk)),
          ]
        : [
            for (var lv = 0; lv <= 6; lv++)
              _levelChip(
                p,
                label: lv == 0 ? copy.stage0Tab : 'HSK $lv',
                active: _selectedLv == lv,
                credited: (lv == 0 && SyllabusEngine.isStage0Done(app)) || (lv > 0 && app.lm.realm() >= 2 && lv < app.lm.baseLevel()),
                onTap: () => _selectHsk(lv),
              ),
          ];

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(0, mq.padding.top + 10, 0, mq.padding.bottom + 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: hp),
            child: HuhuTourAnchor(
              id: 'syllabus.levels',
              child: Capsule(
                title: isBct ? copy.titleBct : copy.titleHsk,
                sub: copy.scrollSub(v.tag, v.done, v.total),
                trailing: [
                  Press(
                    onTap: () => _openRealmJumpSheet(context),
                    label: copy.realmJumpBtn,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      child: Text(copy.realmJumpBtn, style: F.s(13, w: FontWeight.w700, c: p.fg)),
                    ),
                  ),
                ],
                lead: chips,
              ),
            ),
          ),
          // on a card: the page background (sky art in some themes) is too busy for 12 px text
          for (final t in terms)
            Padding(
              padding: EdgeInsets.fromLTRB(hp, 8, hp, 0),
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                decoration: BoxDecoration(color: p.cardC, borderRadius: BorderRadius.circular(14)),
                child: TermLine(TermHelp.text(app, t)),
              ),
            ),
          // 你 in the chapter stories: change it here, the question mark says who it is (UI/UX audit, Dec 2026)
          if (!isBct && _selectedLv > 0)
            Padding(
              padding: EdgeInsets.fromLTRB(hp, 8, hp, 0),
              child: MeRow(onChanged: () {
                if (mounted) setState(() {});
              }),
            ),
          for (final w in v.top) Padding(padding: EdgeInsets.fromLTRB(hp, 8, hp, 0), child: w),
          const SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: hp - 8 < 4 ? 4 : hp - 8),
            child: HuhuTourAnchor(id: 'syllabus.scroll', child: v.scroll),
          ),
          Padding(padding: EdgeInsets.fromLTRB(hp + 8, 4, hp + 8, 0), child: _phaseMap(p, copy, v.phases, isBct)),
          const SizedBox(height: 12),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: hp),
            child: HuhuTourAnchor(id: 'syllabus.card', child: v.card),
          ),
        ],
      ),
    );
  }

  Widget _levelChip(Pal p, {required String label, required bool active, bool credited = false, required VoidCallback onTap}) {
    final acc = Th.of(context).acc;
    return Press(
      onTap: onTap,
      label: label,
      scale: .95,
      child: active
          ? Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: acc, borderRadius: BorderRadius.circular(999)),
              child: Text(label, style: F.s(14, w: FontWeight.w800, c: onAccOf(Th.of(context)))),
            )
          : Glass(
              radius: 999,
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                widthFactor: 1,
                child: Text(credited ? '$label ✓' : label, style: F.s(14, w: FontWeight.w700, c: p.fg)),
              ),
            ),
    );
  }

  /// the four phases as a strip under the scroll; a tap rolls the scroll there
  Widget _phaseMap(Pal p, SyllabusCopy copy, List<(int, int)> phases, bool bct) {
    final sp = ScrollPal.of(p);
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              for (var i = 0; i < phases.length; i++)
                if (phases[i].$1 > 0)
                  Expanded(
                    flex: phases[i].$1,
                    child: Press(
                      onTap: () => _scroll.currentState?.showPhase(i),
                      label: copy.phaseJump(bct ? copy.bctPhaseName(i) : (phases.length == 1 ? copy.stage0Tab : copy.phaseName(i))),
                      // audit 14 Dec: the bar is 6 dp to see, the finger area 48 dp
                      child: SizedBox(
                        height: 48,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: SizedBox(
                                height: 6,
                                width: double.infinity,
                                child: Stack(
                                  children: [
                                    Positioned.fill(child: ColoredBox(color: p.soft.withValues(alpha: .22))),
                                    FractionallySizedBox(
                                      widthFactor: phases[i].$2 / phases[i].$1,
                                      child: ColoredBox(color: phases[i].$2 == phases[i].$1 ? sp.seal : sp.gold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Compact(
          max: 1.15,
          child: Text(copy.scrollHint, style: F.s(12, c: p.soft)),
        ),
      ],
    );
  }

  List<(int, int)> _phaseCounts(Iterable<(int, bool)> items) {
    final out = List.generate(4, (_) => (0, 0));
    for (final (ph, done) in items) {
      final i = ph.clamp(0, 3);
      out[i] = (out[i].$1 + 1, out[i].$2 + (done ? 1 : 0));
    }
    return out;
  }

  String _stateWord(SyllabusCopy copy, ChapterState s) => switch (s) {
    ChapterState.done || ChapterState.credited => copy.stateSealed(),
    ChapterState.active => copy.stateActive(),
    ChapterState.testOut => copy.stateTestOut(),
    ChapterState.locked => copy.stateLocked(),
  };

  /// the chapter to show first: the open one, else one that can be tested out, else the first unfinished, else the last
  int _openIndex(List<ChapterState> states) {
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
    final sel = picked >= 0 ? picked : open;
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
    final scroll = HandScroll(
      key: _scroll,
      id: 'h$lv',
      label: copy.scrollLabel('HSK $lv'),
      focus: open,
      phaseZh: const ['初期', '中期', '后期', '圆满'],
      phaseNames: [for (var i = 0; i < 4; i++) copy.phaseName(i)],
      gateZh: '劫',
      gateLabel: copy.realmExamGateHsk,
      gateReady: btReady,
      onGate: () => _openRealmExamPopover(context, btReady, bct: false),
      notes: notes,
      stations: [
        for (var i = 0; i < list.length; i++)
          () {
            final cp = list[i];
            final ch = cp.ch;
            final title = ch.titleOf(app.lang);
            final scene = sceneFor(ch.zhTag);
            return ScrollStation(
              zh: hanNum(ch.index),
              label: '${ch.index}. $title',
              aria: '${copy.chapterN(ch.index)}, $title, ${_stateWord(copy, cp.state)}, ${copy.placeAt(sceneName(scene, app.lang))}',
              state: cp.state,
              phase: ch.phase,
              scene: scene,
              selected: i == sel,
              onTap: () {
                if (i == sel) {
                  _onTapHskNode(context, cp, i > 0 ? list[i - 1].ch : null);
                } else {
                  setState(() => _pick = ch.id);
                }
              },
            );
          }(),
      ],
    );
    final top = <Widget>[
      if (app.lm.realm() >= 2 && lv < app.lm.baseLevel())
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: p.good.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.good.withValues(alpha: 0.5)),
          ),
          child: Text(copy.creditedBanner(lv), style: F.s(12.5, w: FontWeight.w700, c: p.fg), textAlign: TextAlign.center),
        ),
    ];
    final cp = list[sel];
    final next = sel + 1 < list.length ? list[sel + 1] : null;
    return (
      tag: 'HSK $lv',
      done: list.where((cp) => cp.mastered).length,
      total: list.length,
      scroll: scroll,
      top: top,
      phases: _phaseCounts([for (final cp in list) (cp.ch.phase, cp.mastered)]),
      card: _hskCard(context, p, copy, cp, sel > 0 ? list[sel - 1].ch : null, next),
    );
  }

  Widget _hskCard(BuildContext context, Pal p, SyllabusCopy copy, ChapterProgress cp, SyllabusChapter? prev, ChapterProgress? next) {
    final ch = cp.ch;
    final scene = sceneFor(ch.zhTag);
    final dueN = cp.state == ChapterState.active ? app.memo('plan', () => app.lm.plan()).revToday : 0;
    final strong = cp.wordsSeen;
    return _ChapterCard(
      seal: hanNum(ch.index),
      state: cp.state,
      over: '${copy.chapterN(ch.index)} · ${ch.zhTag}',
      place: '${sceneZh[scene]} · ${sceneName(scene, app.lang)}',
      title: ch.titleOf(app.lang),
      lockedText: cp.state == ChapterState.locked ? copy.lockedDesc(prev?.titleOf(app.lang) ?? '') : null,
      pillars: [
        ('词', copy.pillWords(strong, cp.wordsTotal), cp.wordsDone, () => _hskWords(ch)),
        ('语', copy.pillGrammar(ch.grammar.length, cp.grammarDone), cp.grammarDone, () => _hskGrammar(ch)),
        (
          '话',
          cp.talksTotal > 1 && !cp.missionDone ? copy.pillTalks(cp.talksDone, cp.talksTotal) : copy.pillMission(cp.missionDone),
          cp.missionDone,
          () => _hskMission(ch),
        ),
      ],
      go: switch (cp.state) {
        ChapterState.testOut => (copy.testOutGo, () => _openChapterTestOut(context, ch)),
        ChapterState.locked => null,
        _ when !LessonMarks.finished(app, ch.id) || LessonMarks.revisitDue(app, ch.id) => (
          lessonCta(app, ch.id).$1,
          () => LessonNav.open(app, ch.id, revisit: lessonCta(app, ch.id).$2),
        ),
        _ when cp.mastered => (copy.againWords, () => _hskWords(ch)),
        _ when !cp.wordsDone => (copy.nextWords, () => _hskWords(ch)),
        _ when !cp.grammarDone => (copy.nextGrammar, () => _hskGrammar(ch)),
        _ => (copy.nextMission, () => _hskMission(ch)),
      },
      review: dueN > 0 ? (copy.reviewLine(dueN), () => _openReviewPopover(context, dueN)) : null,
      detail: cp.state == ChapterState.locked || cp.state == ChapterState.testOut
          ? null
          : (copy.openDetailAction, () => _openHskChapterSheet(context, cp)),
      jump: next != null && next.state == ChapterState.testOut
          ? (copy.testOutNext(next.ch.index), () => _openChapterTestOut(context, next.ch))
          : null,
      huhu: () => _huhuPopover(context, copy.huhuStudyQuote(ch.titleOf(app.lang), (3 - cp.pillarsDone).clamp(0, 3)), false),
    );
  }

  // ---- Stage 0 ----
  _View _stage0View(BuildContext context, Pal p, SyllabusCopy copy) {
    final flags = SyllabusEngine.stage0Flags(app);
    final doneN = SyllabusEngine.stage0DoneCount(app);
    final credited = SyllabusEngine.isStage0Credited(app) || SyllabusEngine.isStage0Skipped(app);
    const n = SyllabusEngine.stage0Total;
    ChapterState st(int i) => credited || flags[i]
        ? ChapterState.done
        : ((i == 0 || flags[i - 1]) ? ChapterState.active : ChapterState.locked);
    final states = [for (var i = 0; i < n; i++) st(i)];
    final open = _openIndex(states);
    final picked = _pick == null ? -1 : int.tryParse(_pick!.replaceFirst('s0-', '')) ?? -1;
    final sel = picked >= 0 && picked < n ? picked : open;
    final ready = credited || doneN >= n;
    final lesson = copy.stage0Lesson(sel);
    final scroll = HandScroll(
      key: _scroll,
      id: 's0',
      label: copy.scrollLabel(copy.stage0Tab),
      focus: open,
      phaseZh: const ['初期'],
      phaseNames: [copy.stage0Header],
      gateZh: 'HSK 1',
      gateLabel: copy.gateHsk1,
      gateReady: ready,
      onGate: ready ? () => _level(() => _selectedLv = 1) : () => app.toast(copy.lockedLabel),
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
                openStage0LessonSheet(context, i);
              } else {
                setState(() => _pick = 's0-$i');
              }
            },
          ),
      ],
    );
    final top = <Widget>[
      if (!credited)
        Row(
          children: [
            Expanded(child: Text(copy.stage0Header, style: F.s(14, w: FontWeight.w700, c: p.fg))),
            const SizedBox(width: 10),
            Tonal(
              label: copy.stage0Skip,
              height: 48,
              onTap: () {
                SyllabusEngine.skipStage0(app);
                app.toast(copy.stage0SkippedToast);
                _level(() => _selectedLv = 1);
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
      phases: [(n, credited ? n : doneN)],
      card: _ChapterCard(
        seal: hanNum(sel + 1),
        state: states[sel],
        over: copy.lessonN(sel + 1),
        place: '${sceneZh[stage0Scenes[sel]]} · ${sceneName(stage0Scenes[sel], app.lang)}',
        title: lesson.$1,
        body: lesson.$2,
        lockedText: states[sel] == ChapterState.locked ? copy.lockedDesc(copy.stage0Lesson(sel - 1).$1) : null,
        pillars: const [],
        go: states[sel] == ChapterState.locked ? null : (copy.openLesson, () => openStage0LessonSheet(context, sel)),
        huhu: () => _huhuPopover(context, copy.huhuStudyQuote(lesson.$1, states[sel] == ChapterState.done ? 0 : 1), false),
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
    final sel = picked >= 0 ? picked : open;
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
    final scroll = HandScroll(
      key: _scroll,
      id: 'b$book',
      label: copy.scrollLabel(tag),
      focus: open,
      phaseZh: const ['初期', '中期', '后期', '圆满'],
      phaseNames: [for (var i = 0; i < 4; i++) copy.bctPhaseName(i)],
      gateZh: '考',
      gateLabel: copy.realmExamGateBct,
      gateReady: examReady,
      onGate: () => _openRealmExamPopover(context, examReady, bct: true),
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
              aria: '${copy.moduleN(mod.index)}, $title, ${_stateWord(copy, mp.state)}, ${copy.placeAt(sceneName(scene, app.lang))}',
              state: mp.state,
              phase: mod.phase,
              scene: scene,
              selected: i == sel,
              onTap: () {
                if (i == sel) {
                  _onTapBctNode(context, mp, i > 0 ? list[i - 1].mod : null);
                } else {
                  setState(() => _pick = mod.id);
                }
              },
            );
          }(),
      ],
    );
    final mp = list[sel];
    final mod = mp.mod;
    final next = sel + 1 < list.length ? list[sel + 1] : null;
    final scene = sceneFor(mod.sealZh);
    return (
      tag: tag,
      done: list.where((mp) => mp.mastered).length,
      total: list.length,
      scroll: scroll,
      top: const [],
      phases: _phaseCounts([for (final mp in list) (mp.mod.phase, mp.mastered)]),
      card: _ChapterCard(
        seal: hanNum(mod.index),
        state: mp.state,
        over: '${copy.moduleN(mod.index)} · ${mod.sealZh}',
        place: '${sceneZh[scene]} · ${sceneName(scene, app.lang)}',
        title: mod.titleOf(app.lang),
        lockedText: mp.state == ChapterState.locked ? copy.lockedDesc(sel > 0 ? list[sel - 1].mod.titleOf(app.lang) : '') : null,
        pillars: [
          ('词', copy.pillWords(mp.wordsHeld, mp.wordsTotal), mp.wordsDone, () => _bctWords(mod)),
          ('语', copy.pillGrammar(mod.grammar.length, mp.grammarDone), mp.grammarDone, () => _bctGrammar(mod)),
          ('话', copy.pillMission(mp.missionDone), mp.missionDone, () => _bctMission(mod)),
        ],
        go: switch (mp.state) {
          ChapterState.testOut => (copy.testOutGo, () => _openBctTestOut(context, mod)),
          ChapterState.locked => null,
          _ when mp.mastered => (copy.againWords, () => _bctWords(mod)),
          _ when !mp.wordsDone => (copy.nextWords, () => _bctWords(mod)),
          _ when !mp.grammarDone => (copy.nextGrammar, () => _bctGrammar(mod)),
          _ => (copy.nextMission, () => _bctMission(mod)),
        },
        detail: mp.state == ChapterState.locked || mp.state == ChapterState.testOut
            ? null
            : (copy.openDetailAction, () => _openBctModuleSheet(context, mp)),
        jump: next != null && next.state == ChapterState.testOut
            ? (copy.testOutNext(next.mod.index), () => _openBctTestOut(context, next.mod))
            : null,
        bct: true,
        huhu: () => _huhuPopover(context, copy.huhuStudyQuote(mod.titleOf(app.lang), (3 - mp.pillarsDone).clamp(0, 3)), true),
      ),
    );
  }

  void _huhuPopover(BuildContext context, String quote, bool bct) => _openSimplePopover(
    context,
    badge: 'Laoshi Huhu · 虎虎',
    title: '虎虎',
    body: quote,
    cta: SyllabusCopy(app.lang).huhuAsk,
    onCta: () {
      Navigator.of(context).pop();
      app.go('laoshi');
    },
  );

  // ---- Interactive Popovers & Sheets ----
  void _onTapHskNode(BuildContext context, ChapterProgress cp, SyllabusChapter? prev) {
    final copy = SyllabusCopy(app.lang);
    if (cp.state == ChapterState.testOut) {
      _openChapterTestOut(context, cp.ch);
      return;
    }
    if (cp.state == ChapterState.locked) {
      _openSimplePopover(
        context,
        badge: copy.lockedLabel,
        title: '${cp.ch.index}. ${cp.ch.titleOf(app.lang)}',
        body: copy.lockedDesc(prev?.titleOf(app.lang) ?? ''),
      );
      return;
    }
    _openHskChapterSheet(context, cp);
  }

  void _onTapBctNode(BuildContext context, BctModuleProgress mp, BctModule? prev) {
    final copy = SyllabusCopy(app.lang);
    if (mp.state == ChapterState.testOut) {
      _openBctTestOut(context, mp.mod);
      return;
    }
    if (mp.state == ChapterState.locked) {
      _openSimplePopover(
        context,
        badge: copy.lockedLabel,
        title: 'M${mp.mod.index} · ${mp.mod.titleOf(app.lang)}',
        body: copy.lockedDesc(prev?.titleOf(app.lang) ?? ''),
      );
      return;
    }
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

  void _openChapterTestOut(BuildContext context, SyllabusChapter ch) {
    final qs = SyllabusEngine.buildChapterTestOut(app, ch, count: 8);
    if (qs.isEmpty) {
      SyllabusEngine.passChapterTestOut(app, ch);
      setState(() {});
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'syllabus_testout'),
        builder: (_) => _TestOutPage(
          questions: qs,
          onPass: () {
            SyllabusEngine.passChapterTestOut(app, ch);
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  void _openBctTestOut(BuildContext context, BctModule mod) {
    final qs = SyllabusEngine.buildBctTestOut(app, mod, count: 8);
    if (qs.isEmpty) {
      SyllabusEngine.passBctModuleTestOut(app, mod);
      setState(() {});
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'syllabus_testout'),
        builder: (_) => _TestOutPage(
          questions: qs,
          onPass: () {
            SyllabusEngine.passBctModuleTestOut(app, mod);
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  void _openReviewPopover(BuildContext context, int dueN) {
    final copy = SyllabusCopy(app.lang);
    _openSimplePopover(
      context,
      badge: 'FSRS-6',
      title: copy.reviewNodeTitle,
      body: copy.reviewNodeSub(dueN),
      cta: copy.reviewNodeCta,
      onCta: () {
        Navigator.of(context).pop();
        app.startPreemptReview(count: 10);
      },
    );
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

  void _openRealmExamPopover(BuildContext context, bool ready, {required bool bct}) {
    final copy = SyllabusCopy(app.lang);
    _openSimplePopover(
      context,
      badge: bct ? 'BCT' : '圆满',
      title: bct ? copy.realmExamGateBct : copy.realmExamGateHsk,
      body: ready ? copy.realmExamReadyDesc : copy.realmExamWaitDesc,
      cta: ready ? copy.realmExamGo : copy.realmJumpBtn,
      onCta: () {
        Navigator.of(context).pop();
        if (ready) {
          app.go(bct ? 'exam' : 'bt');
        } else {
          _openRealmJumpSheet(context);
        }
      },
    );
  }

  void _openRealmJumpSheet(BuildContext context) {
    final copy = SyllabusCopy(app.lang);
    final waitDays = SyllabusEngine.realmJumpDaysLeft(app);
    final canGo = waitDays == 0;
    _openSimplePopover(
      context,
      badge: canGo ? copy.realmJumpBtn : copy.realmJumpWait(waitDays),
      title: copy.realmJumpTitle,
      body: copy.realmJumpDesc,
      cta: canGo ? copy.realmJumpGo : null,
      onCta: canGo
          ? () {
              Navigator.of(context).pop();
              // the wait is recorded by the placement test when it really begins (ui/tests.dart)
              app.realmJumpPending = true;
              app.go('placement');
            }
          : null,
    );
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
/// with 9-step progress strip and sticky primary CTA into the 9-step guided lesson.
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

  @override
  void dispose() {
    lessonStopAudio();
    super.dispose();
  }

  Widget _tabChip(Pal p, {required int idx, required String label}) {
    final active = _tab == idx;
    return Expanded(
      child: Press(
        onTap: () => setState(() => _tab = idx),
        selected: active,
        label: label,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: active ? p.sky.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: F.s(12.5, w: FontWeight.w800, c: active ? p.sky.onPrimary : p.soft),
          ),
        ),
      ),
    );
  }

  Widget _togglePill(Pal p, {required String label, required bool on, required VoidCallback onTap}) {
    return Press(
      onTap: onTap,
      selected: on,
      label: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: on ? p.sky.pc : p.cardC,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: on ? p.sky.primary : p.line),
        ),
        child: Text(
          '$label ${on ? '✓' : '✕'}',
          style: F.s(12, w: FontWeight.w700, c: on ? p.sky.onPc : p.soft),
        ),
      ),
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
    final mark = LessonMarks.of(app, ch.id);
    final doneSteps = mark == null ? 0 : (mark.finished ? LessonMarks.steps : mark.st);

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: FutureBuilder<Lesson?>(
          future: _lessonFuture,
          builder: (context, snap) {
            final l = snap.data;
            final ready = snap.connectionState == ConnectionState.done;
            return Column(
              children: [
                // Full-Page Classroom Header
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 8, 14, 12),
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border(bottom: BorderSide(color: p.line)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Press(
                            onTap: () => Navigator.of(context).pop(),
                            label: copy.closeBtn,
                            child: SizedBox(
                              width: 48,
                              height: 48,
                              child: Center(child: Icon2(I.back, size: 20, color: p.fg)),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: p.sky.pc, borderRadius: BorderRadius.circular(999)),
                            child: Text('HSK ${ch.level} · ${ch.zhTag}', style: F.s(12, w: FontWeight.w800, c: p.sky.onPc)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              copy.studyGuideSub,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: F.s(12.5, w: FontWeight.w600, c: p.soft),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${ch.index}. ${ch.titleOf(app.lang)}', style: F.s(19, w: FontWeight.w800, c: p.fg, h: 1.25)),
                            const SizedBox(height: 4),
                            Text(copy.pillarProgress(live.pillarsDone), style: F.s(12.5, c: p.soft)),
                            // 9-step guided lesson progress ribbon
                            if (l != null) ...[
                              const SizedBox(height: 10),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (var i = 0; i < lessonSeals.length; i++) ...[
                                      if (i > 0) const SizedBox(width: 5),
                                      Container(
                                        width: 26,
                                        height: 26,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: i < doneSteps
                                              ? p.good
                                              : (i == doneSteps ? p.sky.primary : p.cardC),
                                          border: Border.all(
                                            color: i < doneSteps
                                                ? p.good
                                                : (i == doneSteps ? p.sky.primary : p.line),
                                          ),
                                        ),
                                        child: Text(
                                          lessonSeals[i],
                                          style: F.s(
                                            11.5,
                                            family: F.hz,
                                            w: FontWeight.w700,
                                            c: i <= doneSteps ? Colors.white : p.soft,
                                            h: 1,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            // 3-Tab Study Guide Strip
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: p.cardC,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: p.line),
                              ),
                              child: Row(
                                children: [
                                  _tabChip(p, idx: 0, label: copy.tabDialog),
                                  _tabChip(p, idx: 1, label: '${copy.tabVocab} (${ch.pillarWords.length})'),
                                  _tabChip(p, idx: 2, label: '${copy.tabGrammar} (${ch.grammar.length})'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Scrollable Study Guide Body
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // plan v10.4: the chapter's Latihan bicara under its lesson (HSK 1–3; loaded with the lesson)
                        if (ready) ShadowSection(ch: ch, book: ShadowBook.cur, onChanged: () => mounted ? setState(() {}) : null),
                        switch (_tab) {
                          0 => _buildDialogTab(context, th, p, copy, ch, l, ready),
                          1 => _buildVocabTab(context, th, p, copy, live, ch),
                          _ => _buildGrammarTab(context, th, p, copy, ch),
                        },
                      ],
                    ),
                  ),
                ),

                // Sticky Full-Page Bottom Action Bar
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border(top: BorderSide(color: p.line)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!ready || l != null)
                        Press(
                          onTap: l == null
                              ? null
                              : () {
                                  Navigator.of(context).pop();
                                  LessonNav.open(app, ch.id, revisit: revisit);
                                },
                          label: ctaLabel,
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 50),
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: l == null ? p.line : p.sky.primary,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              ctaLabel,
                              style: F.s(15, w: FontWeight.w800, c: l == null ? p.soft : p.sky.onPrimary),
                            ),
                          ),
                        )
                      else
                        Text(t.lsNoLesson, textAlign: TextAlign.center, style: F.s(13, c: p.soft)),
                      const SizedBox(height: 8),
                      // Quick direct pillar access row (concise labels, 44dp touch targets, 8px spacing)
                      Row(
                        children: [
                          _quickPillarBtn(
                            p,
                            label: copy.tabVocab,
                            done: live.wordsDone,
                            onTap: () {
                              Navigator.of(context).pop();
                              _hskWords(ch);
                            },
                          ),
                          const SizedBox(width: 8),
                          _quickPillarBtn(
                            p,
                            label: copy.tabGrammar,
                            done: live.grammarDone,
                            onTap: () {
                              Navigator.of(context).pop();
                              _hskGrammar(ch);
                            },
                          ),
                          const SizedBox(width: 8),
                          _quickPillarBtn(
                            p,
                            label: copy.tabMission,
                            done: live.missionDone,
                            onTap: () {
                              Navigator.of(context).pop();
                              _hskMission(ch);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _quickPillarBtn(Pal p, {required String label, required bool done, required VoidCallback onTap}) {
    return Expanded(
      child: Press(
        onTap: onTap,
        label: label,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: done ? p.good.withValues(alpha: 0.14) : p.cardC,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: done ? p.good.withValues(alpha: 0.5) : p.line),
          ),
          child: Text(
            done ? '✓ $label' : label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: F.s(12.5, w: FontWeight.w700, c: done ? p.good : p.fg),
          ),
        ),
      ),
    );
  }

  Widget _buildDialogTab(BuildContext context, Th th, Pal p, SyllabusCopy copy, SyllabusChapter ch, Lesson? l, bool ready) {
    final t = app.t;
    final turns = l?.dialogue ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (l != null) ...[
          LessonPic(sceneId: l.sceneId, place: l.place, height: lessonSmall(context) ? 110 : 150),
          const SizedBox(height: 12),
        ],
        if (turns.isNotEmpty) ...[
          // Controls bar: Play Dialogue + Pinyin/Arti toggles
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (lessonCanHear())
                Press(
                  onTap: () {
                    final fullZh = turns.map((e) => e.zh).join(' ');
                    lessonSay(fullZh);
                  },
                  label: copy.playDialogue,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: p.sky.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon2(I.play, size: 14, color: p.sky.onPrimary),
                        const SizedBox(width: 6),
                        Text(copy.playDialogue, style: F.s(12.5, w: FontWeight.w800, c: p.sky.onPrimary)),
                      ],
                    ),
                  ),
                ),
              _togglePill(p, label: copy.togglePinyin, on: _showPinyin, onTap: () => setState(() => _showPinyin = !_showPinyin)),
              _togglePill(p, label: copy.toggleTrans, on: _showTrans, onTap: () => setState(() => _showTrans = !_showTrans)),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < turns.length; i++) ...[
            Press(
              key: ValueKey('${turns[i].talkId}_$i'),
              onTap: lessonCanHear()
                  ? () => lessonSay(turns[i].zh, py: turns[i].py, talkId: turns[i].talkId)
                  : null,
              label: turns[i].zh,
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: turns[i].learner ? p.surface : p.cardC,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: turns[i].learner ? p.good.withValues(alpha: 0.35) : p.line,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            castLabel(app, turns[i].learner ? l!.learner : l!.talkWhoFor(turns[i].talkId)),
                            style: F.s(12.5, w: FontWeight.w800, c: turns[i].learner ? p.good : th.acc),
                          ),
                        ),
                        if (lessonCanHear()) Icon2(I.speaker, size: 16, color: p.soft),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(turns[i].zh, style: F.s(18, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.35)),
                    if (_showPinyin && turns[i].py.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(turns[i].py, style: F.s(13, c: p.soft, h: 1.35)),
                    ],
                    if (_showTrans && turns[i].tr.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.only(top: 6),
                        decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
                        child: Text(turns[i].tr, style: F.s(13, w: FontWeight.w500, c: p.fg, h: 1.4)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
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

  Widget _buildVocabTab(BuildContext context, Th th, Pal p, SyllabusCopy copy, ChapterProgress live, SyllabusChapter ch) {
    final words = ch.pillarWords;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final w in words)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.cardC,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      constraints: const BoxConstraints(minWidth: 52, minHeight: 52),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.line),
                      ),
                      child: Text(w.h, style: F.s(22, family: F.hz, w: FontWeight.w700, c: p.fg)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(w.p, style: F.s(14.5, w: FontWeight.w700, c: th.acc)),
                          const SizedBox(height: 2),
                          Text(app.m1(w), style: F.s(13.5, w: FontWeight.w600, c: p.fg, h: 1.35)),
                        ],
                      ),
                    ),
                    Spk(w.h, pinyin: w.p, size: 36),
                    WriteBtn(w.h, pinyin: w.p, meaning: app.m1(w), size: 34),
                  ],
                ),
                if (w.z.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(copy.exampleLabel, style: F.s(11, w: FontWeight.w700, c: p.soft)),
                              const SizedBox(height: 2),
                              Text(w.z, style: F.s(15, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.35)),
                              if (app.tr(w).isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(app.tr(w), style: F.s(12.5, c: p.soft, h: 1.35)),
                              ],
                            ],
                          ),
                        ),
                        Spk(w.z, size: 32),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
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

  Widget _buildGrammarTab(BuildContext context, Th th, Pal p, SyllabusCopy copy, SyllabusChapter ch) {
    final lang = app.lang;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final g in ch.grammar) _grammarStudyCard(th, p, copy, g, lang),
        if (ch.tipOf(lang).isNotEmpty) ...[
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
                Text(ch.tipOf(lang), style: F.s(13.5, c: p.fg, h: 1.5)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Shared rich grammar study card used in both HSK Chapter Textbook and BCT Module Classroom.
Widget _grammarStudyCard(Th th, Pal p, SyllabusCopy copy, GPoint g, String lang) {
  final warn = g.warn?[lang] ?? g.warn?['en'] ?? '';
  final firstEg = g.eg.firstOrNull;
  final firstOwn = g.own.firstOrNull;
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: p.cardC,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: p.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(g.formula, style: F.s(18, family: F.hz, w: FontWeight.w800, c: th.acc, h: 1.35)),
        const SizedBox(height: 4),
        Text(g.title(lang), style: F.s(14, w: FontWeight.w700, c: p.fg)),
        if (g.text(lang).isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(g.text(lang), style: F.s(13.5, c: p.soft, h: 1.5)),
        ],
        if (firstEg != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(12)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(firstEg.z, style: F.s(15.5, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.35)),
                      if (firstEg.py.isNotEmpty) Text(firstEg.py, style: F.s(12.5, c: p.soft)),
                      if ((firstEg.tr[lang] ?? firstEg.tr['en'] ?? '').isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(firstEg.tr[lang] ?? firstEg.tr['en'] ?? '', style: F.s(12.5, c: p.fg, h: 1.35)),
                      ],
                    ],
                  ),
                ),
                Spk(firstEg.z, pinyin: firstEg.py, size: 32),
              ],
            ),
          ),
        ] else if (firstOwn != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(12)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(firstOwn.zh, style: F.s(15.5, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.35)),
                      if (firstOwn.py.isNotEmpty) Text(firstOwn.py, style: F.s(12.5, c: p.soft)),
                      if ((firstOwn.tr[lang] ?? firstOwn.tr['en'] ?? '').isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(firstOwn.tr[lang] ?? firstOwn.tr['en'] ?? '', style: F.s(12.5, c: p.fg, h: 1.35)),
                      ],
                    ],
                  ),
                ),
                Spk(firstOwn.zh, pinyin: firstOwn.py, size: 32),
              ],
            ),
          ),
        ],
        if (warn.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: p.gold.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.gold.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('⚠ ${copy.trapLabel}', style: F.s(12, w: FontWeight.w800, c: p.gold)),
                const SizedBox(height: 3),
                Text(warn, style: F.s(12.5, c: p.fg, h: 1.45)),
              ],
            ),
          ),
        ],
      ],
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

    Widget tabBtn(int idx, String label) {
      final active = _tab == idx;
      return Expanded(
        child: Press(
          onTap: () => setState(() => _tab = idx),
          selected: active,
          label: label,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: active ? p.sky.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: F.s(12.5, w: FontWeight.w800, c: active ? p.sky.onPrimary : p.soft)),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Full-Page Header
            Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 14, 12),
              decoration: BoxDecoration(
                color: p.surface,
                border: Border(bottom: BorderSide(color: p.line)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Press(
                        onTap: () => Navigator.of(context).pop(),
                        label: copy.closeBtn,
                        child: SizedBox(width: 48, height: 48, child: Center(child: Icon2(I.back, size: 20, color: p.fg))),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: p.sky.pc, borderRadius: BorderRadius.circular(999)),
                        child: Text('BCT ${mod.book.toUpperCase()} · M${mod.index}', style: F.s(12, w: FontWeight.w800, c: p.sky.onPc)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(copy.bctStudySub, maxLines: 1, overflow: TextOverflow.ellipsis, style: F.s(12.5, w: FontWeight.w600, c: p.soft))),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(mod.titleOf(lang), style: F.s(18.5, w: FontWeight.w800, c: p.fg, h: 1.25)),
                        const SizedBox(height: 4),
                        Text(copy.pillarProgress(mp.pillarsDone), style: F.s(12.5, c: p.soft)),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: p.cardC,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: p.line),
                          ),
                          child: Row(
                            children: [
                              tabBtn(0, '${copy.tabVocab} (${mod.core.length})'),
                              tabBtn(1, '${copy.tabGrammar} (${mod.grammar.length})'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Study Guide Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // plan v10 (Josh, 21 Dec 2026): the module as a guided lesson in stages, like an HSK chapter
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: LMain(
                        label: lessonCta(app, mod.id).$1,
                        onTap: () {
                          Navigator.of(context).pop();
                          LessonNav.open(app, mod.id);
                        },
                      ),
                    ),
                    if (_tab == 0)
                      for (final w in mod.core)
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: p.cardC,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: p.line),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${w.h}  ${w.p}', style: F.s(16.5, family: F.hz, w: FontWeight.w700, c: p.fg)),
                                        const SizedBox(height: 2),
                                        Text(w.t[lang] ?? w.t['en'] ?? w.t['id'] ?? '', style: F.s(13.5, c: p.soft, h: 1.35)),
                                      ],
                                    ),
                                  ),
                                  Spk(w.h, pinyin: w.p, size: 36),
                                  WriteBtn(w.h, pinyin: w.p, meaning: w.t[lang] ?? w.t['en'] ?? '', size: 34),
                                ],
                              ),
                              if (w.z != null && w.z!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(12)),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(w.z!, style: F.s(14.5, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.35)),
                                            if ((w.x?[lang] ?? w.x?['en'] ?? '').isNotEmpty) ...[
                                              const SizedBox(height: 2),
                                              Text(w.x?[lang] ?? w.x?['en'] ?? '', style: F.s(12.5, c: p.soft)),
                                            ],
                                          ],
                                        ),
                                      ),
                                      Spk(w.z!, size: 30),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        )
                    else
                      for (final g in mod.grammar) _grammarStudyCard(th, p, copy, g, lang),
                    const SizedBox(height: 8),
                    _pillarTile(
                      p,
                      title: '${copy.pillar1Title} (${mp.wordsHeld}/${mp.wordsTotal})',
                      done: mp.wordsDone,
                      cta: copy.goAction,
                      doneLabel: copy.doneChip,
                      onTap: () {
                        Navigator.of(context).pop();
                        _bctWords(mod);
                      },
                    ),
                    const SizedBox(height: 8),
                    _pillarTile(
                      p,
                      title: '${copy.pillar2Title} (${mod.grammar.length})',
                      done: mp.grammarDone,
                      cta: copy.goAction,
                      doneLabel: copy.doneChip,
                      onTap: () {
                        Navigator.of(context).pop();
                        _bctGrammar(mod);
                      },
                    ),
                    const SizedBox(height: 8),
                    _pillarTile(
                      p,
                      title: copy.pillar3Title,
                      done: mp.missionDone,
                      cta: copy.goAction,
                      doneLabel: copy.doneChip,
                      onTap: () {
                        Navigator.of(context).pop();
                        _bctMission(mod);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _pillarTile(
  Pal p, {
  required String title,
  required bool done,
  required String cta,
  required String doneLabel,
  required VoidCallback onTap,
}) =>
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: done ? p.good.withValues(alpha: 0.5) : p.line),
      ),
      child: Row(
        children: [
          Expanded(child: Text(title, style: F.s(13, w: FontWeight.w700, c: p.fg))),
          const SizedBox(width: 8),
          Press(
            onTap: onTap,
            label: done ? doneLabel : cta,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: done ? p.good.withValues(alpha: 0.16) : p.sky.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                done ? doneLabel : cta,
                style: F.s(12, w: FontWeight.w800, c: done ? p.good : p.sky.onPrimary),
              ),
            ),
          ),
        ],
      ),
    );

/// Interactive 8–10 question full-page Chapter Test-Out (>= 80% unlocks the locked chapter).
class _TestOutPage extends StatefulWidget {
  final List<TestOutQuestion> questions;
  final VoidCallback onPass;
  const _TestOutPage({required this.questions, required this.onPass});
  @override
  State<_TestOutPage> createState() => _TestOutPageState();
}

class _TestOutPageState extends State<_TestOutPage> {
  int _idx = 0;
  int _right = 0;
  bool _finished = false;
  bool _applied = false;

  void _pick(int optIdx) {
    if (_finished) return;
    if (optIdx == widget.questions[_idx].answerIndex) _right++;
    if (_idx + 1 >= widget.questions.length) {
      final pct = (_right * 100 / widget.questions.length).round();
      setState(() => _finished = true);
      if (pct >= 80 && !_applied) {
        _applied = true;
        widget.onPass();
      }
    } else {
      setState(() => _idx++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final copy = SyllabusCopy(app.lang);
    final total = widget.questions.length;
    final frac = total > 0 ? (_finished ? 1.0 : (_idx + 1) / total) : 1.0;

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 14, 6),
              child: Row(
                children: [
                  Press(
                    onTap: () => Navigator.of(context).pop(),
                    label: copy.closeBtn,
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(child: Icon2(I.back, size: 20, color: p.fg)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      copy.testOutHeader(_finished ? total : _idx + 1, total),
                      style: F.s(15, w: FontWeight.w800, c: p.gold),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: frac,
                  minHeight: 5,
                  backgroundColor: p.line,
                  valueColor: AlwaysStoppedAnimation<Color>(p.gold),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 24),
                    child: _finished
                        ? _buildResult(p, copy, total)
                        : _buildQuestion(p, copy, total, widget.questions[_idx]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion(Pal p, SyllabusCopy copy, int total, TestOutQuestion q) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(q.isPinyin ? copy.testOutPromptPinyin : copy.testOutPromptMeaning, style: F.s(13.5, w: FontWeight.w600, c: p.soft)),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.line),
        ),
        child: Column(
          children: [
            Text(q.prompt, locale: const Locale('zh', 'CN'), style: F.s(34, family: F.hz, w: FontWeight.w700, c: p.fg)),
            if (q.sub.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(q.sub, style: F.s(15, c: p.soft)),
            ],
          ],
        ),
      ),
      const SizedBox(height: 18),
      for (var i = 0; i < q.options.length; i++) ...[
        if (i > 0) const SizedBox(height: 10),
        Press(
          onTap: () => _pick(i),
          label: q.options[i],
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.line),
            ),
            alignment: Alignment.centerLeft,
            child: Text(q.options[i], style: F.s(15, w: FontWeight.w700, c: p.fg)),
          ),
        ),
      ],
      const SizedBox(height: 16),
      Text(copy.testOutNeed, textAlign: TextAlign.center, style: F.s(12.5, c: p.soft)),
    ],
  );

  Widget _buildResult(Pal p, SyllabusCopy copy, int total) {
    final pct = (total > 0 ? (_right * 100 / total).round() : 0);
    final pass = pct >= 80;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: pass ? Pal.sealRedA : p.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            child: Text(pass ? '破' : '再', style: F.s(26, family: F.hz, w: FontWeight.w800, c: pass ? Pal.sealInk : p.soft)),
          ),
        ),
        const SizedBox(height: 16),
        Text(pass ? copy.testOutPass(pct) : copy.testOutFail(pct), textAlign: TextAlign.center, style: F.s(18, w: FontWeight.w800, c: p.fg)),
        const SizedBox(height: 8),
        Text(pass ? copy.testOutPassDesc : copy.testOutFailDesc, textAlign: TextAlign.center, style: F.s(13.5, c: p.soft, h: 1.5)),
        const SizedBox(height: 24),
        Press(
          onTap: () => Navigator.of(context).pop(),
          label: copy.closeBtn,
          child: Container(
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: p.sky.primary, borderRadius: BorderRadius.circular(16)),
            child: Text(copy.closeBtn, style: F.s(14, w: FontWeight.w800, c: p.sky.onPrimary)),
          ),
        ),
      ],
    );
  }
}

/// Compact 2-way harmony card shared by Soul Sea (识海) and BCT Stats (商海):
/// displays Syllabus chapter completion + 5-skill balance + 1-tap Peta Bab (chapter map) button.
class SyllabusSoulCard extends StatelessWidget {
  const SyllabusSoulCard({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    final copy = SyllabusCopy(app.lang);
    final snap = SyllabusEngine.activeSnapshot(app);
    final skills = SyllabusEngine.computeFiveSkills(app);
    final vals = skills.asList;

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
          for (var i = 0; i < 5; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            Row(
              children: [
                SizedBox(
                  width: 116,
                  child: Text(
                    copy.skillName(i),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: F.s(12, w: FontWeight.w700, c: p.fg),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      height: 7,
                      child: Stack(
                        children: [
                          Positioned.fill(child: ColoredBox(color: p.line)),
                          FractionallySizedBox(
                            widthFactor: (vals[i] / 100.0).clamp(0.0, 1.0),
                            child: ColoredBox(color: vals[i] >= 75 ? p.good : p.gold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 34,
                  child: Text(
                    '${vals[i]}%',
                    textAlign: TextAlign.right,
                    style: F.s(12, w: FontWeight.w700, c: p.soft, feat: F.tab),
                  ),
                ),
              ],
            ),
          ],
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
    SyllabusEngine.markMissionDone(app, mod.id);
    app.go('talk');
  }
}

/// the chosen chapter under the scroll: its seal, name and place, the three pillars, one main action
class _ChapterCard extends StatelessWidget {
  final String seal, over, title;
  final String? body, lockedText, place; // place: where it stands in the painting
  final ChapterState state;
  final List<(String, String, bool, VoidCallback)> pillars; // hanzi, line, done, action
  final (String, VoidCallback)? go, review, detail, jump;
  final VoidCallback huhu;
  final bool bct;
  const _ChapterCard({
    required this.seal,
    required this.state,
    required this.over,
    required this.title,
    this.body,
    this.lockedText,
    this.place,
    required this.pillars,
    required this.go,
    this.review,
    this.detail,
    this.jump,
    required this.huhu,
    this.bct = false,
  });

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final s = p.sky;
    final done = state == ChapterState.done || state == ChapterState.credited;
    final tones = [(s.pea, s.peaInk), (s.lav, s.lavInk), (s.skyt, s.skytInk)];
    Widget link((String, VoidCallback) l) => Press(
      onTap: l.$2,
      label: l.$1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          child: Text(l.$1, style: F.s(13.5, w: FontWeight.w700, c: s.primary)),
        ),
      ),
    );
    return Paper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: done ? Pal.sealRedB : null,
                  border: done ? null : Border.all(color: state == ChapterState.locked ? p.soft : p.fg, width: 2),
                  borderRadius: BorderRadius.circular(6),
                ),
                // audit 14 Dec: fixed 46 dp box, so the hanzi keeps its size at large text
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    state == ChapterState.testOut ? '破' : seal,
                    maxLines: 1,
                    softWrap: false,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontFamily: F.hz,
                      fontWeight: FontWeight.w900,
                      fontSize: seal.runes.length > 1 ? 16 : 23,
                      height: 1.05,
                      color: done ? Pal.sealInk : (state == ChapterState.testOut ? ScrollPal.of(p).sealText : p.fg),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(over, maxLines: 2, overflow: TextOverflow.ellipsis, style: F.s(12.5, w: FontWeight.w600, c: p.soft)),
                    const SizedBox(height: 2),
                    Semantics(
                      header: true,
                      child: Text(title, style: F.s(21, family: F.news, w: FontWeight.w500, c: p.fg, h: 1.18)),
                    ),
                    if (place != null) ...[
                      const SizedBox(height: 3),
                      Text(place!, maxLines: 1, overflow: TextOverflow.ellipsis, style: F.s(12.5, c: p.soft)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Press(
                onTap: huhu,
                label: SyllabusCopy(app.lang).huhuAsk,
                child: SizedBox(width: 48, height: 48, child: Center(child: HuhuMascot(pose: HuhuPose.study, bct: bct, size: 44))),
              ),
            ],
          ),
          if (body != null) ...[
            const SizedBox(height: 8),
            Text(body!, style: F.s(14, c: p.soft, h: 1.45)),
          ],
          if (lockedText != null) ...[
            const SizedBox(height: 10),
            Text(lockedText!, style: F.s(14, c: p.soft, h: 1.45)),
          ],
          if (pillars.isNotEmpty && lockedText == null && state != ChapterState.testOut) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < pillars.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Press(
                      onTap: pillars[i].$4,
                      label: pillars[i].$2,
                      scale: .96,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 72),
                        padding: const EdgeInsets.fromLTRB(6, 9, 6, 9),
                        decoration: BoxDecoration(
                          color: tones[i % 3].$1,
                          borderRadius: BorderRadius.circular(14),
                          border: pillars[i].$3 ? Border.all(color: tones[i % 3].$2.withValues(alpha: .5), width: 1.5) : null,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              pillars[i].$1,
                              style: TextStyle(
                                fontFamily: F.hz,
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                                height: 1.2,
                                color: tones[i % 3].$2,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              pillars[i].$2,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: F.s(12, w: FontWeight.w700, c: tones[i % 3].$2, h: 1.25),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (go != null) ...[
            const SizedBox(height: 14),
            GoBtn(label: go!.$1, onTap: go!.$2, wide: true),
          ],
          if (review != null) ...[
            const SizedBox(height: 10),
            Press(
              onTap: review!.$2,
              label: review!.$1,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: s.pc, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    Icon2(I.flame, size: 18, color: s.onPc),
                    const SizedBox(width: 8),
                    Expanded(child: Text(review!.$1, style: F.s(13.5, w: FontWeight.w700, c: s.onPc))),
                    Icon2(I.chevRight, size: 14, color: s.onPc),
                  ],
                ),
              ),
            ),
          ],
          if (detail != null || jump != null) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 18,
              children: [
                if (detail != null) link(detail!),
                if (jump != null) link(jump!),
              ],
            ),
          ],
        ],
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
