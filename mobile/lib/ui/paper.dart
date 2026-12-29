/// The HSK simulation as the real paper (app/paper.dart): an opening, each section with its own clock (no way back to
/// a section left), one page per group of questions as printed (a recording or a text with its questions, five
/// dialogues and five pictures, five sentences and a word bank), the result with every question reviewed.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import 'motion.dart' show calmOf;
import '../app/runner.dart' show Pending;
import '../app/app.dart';
import '../app/haptics.dart';
import '../app/native.dart';
import '../app/paper.dart';
import '../app/speaking_i18n.dart' show SpeakingCopy;
import '../app/speech.dart' show isHan;
import '../app/voice_pack.dart';
import '../engine/learn.dart';
import '../i18n/l10.dart';
import 'answer_room.dart';
import 'glass.dart';
import 'calm_kit.dart';
import 'icons.dart';
import 'kit.dart';
import 'sheet.dart' show SheetBody, openSheet;
import 'theme.dart';
import 'widgets.dart' show textWidth;
import 'keyboard.dart';
import 'live.dart' show lowRoom;
import 'turn.dart';
import 'stage.dart' show ZoomSwap;

part 'paper_result.dart';
part 'paper_widgets.dart';

enum _Ph { load, intro, sec, page, result }

/// tests draw the same paper every run (null = a new one each time)
@visibleForTesting
int? paperSeed;

/// the clock the section timers read (milliseconds); a screenshot test pins it so the shown time never depends on how
/// fast the machine runs
int Function() paperNow = () => DateTime.now().millisecondsSinceEpoch;

class PaperScreen extends StatefulWidget {
  const PaperScreen({super.key});
  @override
  State<PaperScreen> createState() => _PaperState();
}

class _PaperState extends State<PaperScreen> with WidgetsBindingObserver {
  _Ph ph = _Ph.load;
  MockBank? bank;
  PaperRun? run;

  /// the paper of this level left half-way, until it is gone on with or a new one is chosen
  PaperRun? half;
  int _halfSpent = 0;
  bool _halfIn = false; // it was left inside a section, not between two
  bool short = app.paperShort;
  Timer? _tick, _keepSoon, _calm, _soon;
  int? _away; // the clock's time when the app went out of sight: it stands still until it is back
  bool _cut = false; // a recording was playing then
  // audit 14 Dec (I7): the section clock lives in its own notifier, so each second redraws the clock only, not the
  // whole page with its long reading and question list
  final _left = ValueNotifier<int>(0);
  int get left => _left.value;
  set left(int v) => _left.value = v;
  int active = 0; // the question chosen on a group page
  // the recording of the open page
  int _playSeq = 0, playing = -1;
  int get plays => run!.plays[run!.page.u.id] ?? 0;
  bool _playOn = false;
  final _inputs = <String, TextEditingController>{};
  final _oldInputs = <TextEditingController>[];

  /// where each question's row stands, to bring the one that is next into view
  final _rows = <String, GlobalKey>{};
  GlobalKey _rowKey(String k) => _rows.putIfAbsent(k, GlobalKey.new);

  int get L => app.paperL;
  int get maxPlays => paperPlays(L, short: short);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  Future<void> _load() async {
    MockBank b;
    try {
      b = await MockBank.load();
      await VoicePack.instance.prepare();
    } catch (_) {
      if (!mounted) return;
      Native.I.keepAwake(false);
      setState(() => ph = _Ph.intro);
      return;
    }
    if (!mounted) return;
    bank = b;
    // a finished paper opened again from the history
    final at = app.paperReview;
    app.paperReview = null;
    if (at != null) {
      final r = PaperRun.of(PaperKeep.doneAt(at), b);
      if (r != null) {
        run = r
          ..finished = true
          ..saved = true;
        setState(() => ph = _Ph.result);
        return;
      }
    }
    final h = PaperKeep.half(L);
    if (h != null && b.has(L)) {
      half = PaperRun.of(h, b);
      // written by another edition of the bank: it can't be gone on with
      if (half == null) PaperKeep.drop(L);
      _halfSpent = (h['t'] as num? ?? 0).toInt();
      _halfIn = h['ph'] == 'p';
    }
    _build();
    setState(() => ph = _Ph.intro);
  }

  /// the listening part can be heard: its recordings are there
  bool get _hears => app.canSpeak() && VoicePack.instance.hasPapers;

  void _build() {
    if (bank == null || !bank!.has(L)) return;
    run = buildPaper(bank!, L, short: short, listen: _hears, rnd: paperSeed == null ? null : math.Random(paperSeed));
  }

  @override
  void dispose() {
    if (app.backHook == _back) app.backHook = null;
    WidgetsBinding.instance.removeObserver(this);
    _keep();
    _tick?.cancel();
    _keepSoon?.cancel();
    _calm?.cancel();
    _soon?.cancel();
    Native.I.keepAwake(false);
    _left.dispose();
    _playSeq++;
    app.stopSpeaking();
    unawaited(VoicePack.instance.stop());
    for (final c in [..._inputs.values, ..._oldInputs]) {
      c.dispose();
    }
    if (app.inExam) {
      app.inExam = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => app.changed());
    }
    super.dispose();
  }

  // ---------------------------------------------------------------- flow
  /// writes the paper down as it stands, to go on with it later (also after the phone closed the app)
  void _keep() {
    final r = run;
    if (r == null || (ph != _Ph.sec && ph != _Ph.page)) return;
    PaperKeep.put(r, inPage: ph == _Ph.page, spent: ph == _Ph.page ? _spent(r) : 0);
  }

  int _spent(PaperRun r) => (((_away ?? paperNow()) - r.secT0) / 1000).round().clamp(0, r.sec.sec);

  /// soon after an answer, not at every letter typed
  void _keepLater() {
    _keepSoon?.cancel();
    _keepSoon = Timer(const Duration(milliseconds: 1500), _keep);
  }

  /// the app out of sight (a call, the screen off): the clock stands still, and a recording cut off is given back
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    final r = run;
    if (r == null || ph != _Ph.page) return;
    if (s == AppLifecycleState.hidden || s == AppLifecycleState.paused) {
      if (_away != null) return;
      _away = paperNow();
      if (_playOn) {
        _cut = true;
        _giveBack();
        _stopAudio();
      }
      _keep();
    } else if (s == AppLifecycleState.resumed && _away != null) {
      r.secT0 += math.max(0, paperNow() - _away!);
      _away = null;
      if (_cut) {
        _cut = false;
        app.toast(app.pap.backAgain, 4000);
      }
      setState(() {});
    }
  }

  /// a recording is being heard (off the phone one ends at once)
  @visibleForTesting
  void playingForTest() => _playOn = true;

  /// the open page's recording from its start, whatever was heard before
  @visibleForTesting
  Future<void> playForTest() {
    _stopAudio();
    run!.plays.remove(run!.page.u.id);
    return _play();
  }

  void _giveBack() {
    final id = run!.page.u.id;
    run!.plays[id] = math.max(0, plays - 1);
  }

  bool _back() {
    if (ph == _Ph.sec || ph == _Ph.page) {
      _askOut();
      return true;
    }
    _stopAudio();
    app.go(app.backTarget());
    return true;
  }

  /// out of a paper under way: it waits on the Tests page
  Future<void> _askOut() async {
    if (_sheetCtx != null) return;
    final x = app.pap;
    final out = await _ask(x.leaveT, [run!.redo ? x.redoLeaveD : x.leaveD], x.leaveStay, x.leaveGo);
    if (out != false || !mounted) return;
    _stopAudio();
    app.go(app.backTarget());
  }

  /// a question over the paper: true = the button, false = the quiet way, null = closed (also when time is up)
  Future<bool?> _ask(String title, List<String> lines, String yes, String no) => openSheet<bool>(context, name: 'paperask', (c) {
    _sheetCtx = c;
    return SheetBody(
      title: title,
      children: [
        for (final l in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(l, style: F.s(16, c: Th.pal(c).fg, h: 1.45)),
          ),
        const SizedBox(height: 14),
        GoBtn(label: yes, wide: true, onTap: () => Navigator.of(c).pop(true)),
        QuietLink(no, onTap: () => Navigator.of(c).pop(false)),
      ],
    );
  }).whenComplete(() => _sheetCtx = null);

  void _start() {
    final r = run;
    if (r == null) return;
    r.started = true;
    app.paperRound = false;
    half = null;
    paperSeen(r);
    app.inExam = true;
    app.changed();
    Native.I.keepAwake(true);
    Hx.open();
    setState(() => ph = _Ph.sec);
    _keep();
  }

  /// goes on with the paper left half-way: the same page, answers, stars and time
  void _resume() {
    final r = half!;
    half = null;
    app.paperRound = false;
    _freshInputs();
    run = r;
    short = r.short;
    app.inExam = true;
    app.changed();
    Native.I.keepAwake(true);
    Hx.open();
    if (!_halfIn) {
      setState(() => ph = _Ph.sec);
      return;
    }
    _runClock(_halfSpent);
    setState(() => ph = _Ph.page);
    _enterPage();
  }

  void _runClock(int spent) {
    final r = run!;
    _away = null;
    r.secT0 = paperNow() - spent * 1000;
    left = math.max(1, r.sec.sec - spent);
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void _openSection() {
    final r = run!;
    r.pi = 0;
    _runClock(0);
    _enterPage();
    setState(() => ph = _Ph.page);
    _keep();
  }

  void _onTick() {
    final r = run;
    if (r == null || ph != _Ph.page || _away != null) return;
    final gone = math.max(0, ((paperNow() - r.secT0) / 1000).floor());
    final l = r.sec.sec - gone;
    if (l <= 0) {
      app.toast(app.t.ppTimeUp);
      _endSection();
      return;
    }
    if (mounted) left = l;
    if (l % 20 == 0) _keep();
  }

  void _enterPage() {
    final r = run!;
    final pg = r.page;
    _stopAudio();
    // a quick second tap on Next must not end the section
    _calm?.cancel();
    _calm = Timer(const Duration(milliseconds: 500), () => _calm = null);
    active = 0;
    for (var i = 0; i < pg.n; i++) {
      if (!r.answered(pg, pg.qi[i])) {
        active = i;
        break;
      }
    }
    // by itself the first time only: a page come back to keeps what is left of its plays for the learner's own tap
    if (r.sec.k == 'listen' && plays == 0) {
      // the page is there before its first word, and the phone's sound path is awake (Josh, 28 Dec 2026: the first
      // recording seemed to begin at its second second)
      unawaited(Native.I.audioWake());
      final u = pg.u.id;
      _soon = Timer(const Duration(milliseconds: 700), () {
        if (mounted && identical(run, r) && ph == _Ph.page && _away == null && r.page.u.id == u && r.sec.k == 'listen' && plays == 0) _play();
      });
    }
  }

  void _go(int d) {
    final r = run!;
    final n = r.sec.pages.length;
    final to = r.pi + d;
    if (to < 0) return;
    if (to >= n) {
      if (_calm == null) _askEnd();
      return;
    }
    Hx.tick();
    setState(() {
      r.pi = to;
      _enterPage();
    });
    _keep();
  }

  /// the end of a section: asked first when something is still open or starred, since there is no way back
  Future<void> _askEnd() async {
    if (_sheetCtx != null) return;
    final r = run!, x = app.pap;
    final open = r.sec.n - r.done(r.sec);
    final stars = [
      for (final p in r.sec.pages)
        for (final i in p.qi)
          if (r.flags.contains(p.key(i))) i,
    ].length;
    if (open == 0 && stars == 0) {
      _endSection();
      return;
    }
    final si = r.si;
    final see = await _ask(
      x.endT,
      [if (open > 0) x.endOpen(open), if (stars > 0) x.endStar(stars), app.t.ppNoBack],
      x.endSee,
      r.si + 1 < r.secs.length ? x.endGo : x.endGoAll,
    );
    if (!mounted || see == null || run != r || r.si != si || ph != _Ph.page) return;
    see ? _openSheet() : _endSection();
  }

  BuildContext? _sheetCtx;

  void _endSection() {
    final r = run!;
    _stopAudio();
    _tick?.cancel();
    final sc = _sheetCtx;
    _sheetCtx = null;
    if (sc != null && sc.mounted) Navigator.of(sc).maybePop();
    r.used += ((paperNow() - r.secT0) / 1000).round().clamp(0, r.sec.sec);
    FocusManager.instance.primaryFocus?.unfocus();
    if (r.si + 1 < r.secs.length) {
      r.si++;
      r.pi = 0;
      setState(() => ph = _Ph.sec);
      _keep();
    } else {
      r.finished = true;
      _keepSoon?.cancel();
      _save();
      app.inExam = false;
      app.changed();
      Native.I.keepAwake(false);
      if (r.done() > 0) Hx.win();
      setState(() => ph = _Ph.result);
    }
  }

  void _save() {
    final r = run!;
    if (r.saved || r.redo) return;
    r.saved = true;
    PaperKeep.drop(r.L);
    // a paper without a single answer says nothing: not in the history, not a weak kind
    if (r.done() == 0) return;
    final s = paperScore(r);
    int? by(String k) {
      for (final p in s.parts) {
        if (p.k == k) return p.score;
      }
      return null;
    }

    // the result per kind of question: what the daily practice works on when one stays weak (app/weak.dart)
    final kinds = <String, List<int>>{};
    for (final sec in r.secs) {
      // a section left blank was not tried, so it is no weakness either
      if (r.done(sec) == 0) continue;
      for (final pg in sec.pages) {
        for (var i = 0; i < pg.n; i++) {
          final k = kinds[pg.u.k] ??= [0, 0];
          if (paperRight(r, pg, pg.qi[i]) == true) k[0]++;
          k[1]++;
        }
      }
    }
    app.lm.mockSaveRaw(r.L, s.total, s.max, [for (final k in LM.mockSections) by(k)], r.used, r.short, kinds);
    r.at = (app.lm.mocks.last[0] as num).toInt();
    PaperKeep.putDone(r);
    app.rewardsCheck();
    app.changed();
  }

  void _answer(PPage pg, int i, String v) {
    final r = run!;
    if (paperGroups.contains(pg.u.k)) {
      // one choice answers one item (as on the paper): a choice given to another number moves here
      for (var j = 0; j < pg.n; j++) {
        if (j != i && r.ans[pg.key(pg.qi[j])] == v) r.ans.remove(pg.key(pg.qi[j]));
      }
    }
    r.ans[pg.key(pg.qi[i])] = v;
    Hx.tap();
    active = i;
    if (paperGroups.contains(pg.u.k)) {
      for (var k = 1; k <= pg.n; k++) {
        final j = (i + k) % pg.n;
        if (r.ans[pg.key(pg.qi[j])] == null) {
          active = j;
          break;
        }
      }
      // the next one still open comes into view (the fifth used to stay hidden under the edge)
      final row = _rowKey(pg.key(pg.qi[active]));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = row.currentContext;
        if (c != null && c.mounted) Scrollable.ensureVisible(c, alignment: .5, duration: motion(c, MD.base), curve: Curves.easeOutCubic);
      });
    }
    setState(() {});
    _keepLater();
  }

  /// what is typed
  void _write(String key, String v) {
    setState(() => run!.ans[key] = v.trim());
    _keepLater();
  }

  /// the question the star marks: the chosen one on a group page, the last one touched elsewhere
  String get _activeKey {
    final r = run!;
    final pg = r.page;
    return pg.key(pg.qi[active.clamp(0, pg.n - 1)]);
  }

  void _toggleFlag([String? key]) {
    final r = run!;
    final k = key ?? _activeKey;
    if (!r.flags.remove(k)) r.flags.add(k);
    Hx.tick();
    setState(() {});
    _keepLater();
  }

  /// opens a page of the open section (from the answer sheet), on the question asked for
  void _jump(int pi, int i, {int? secIndex}) {
    if (!mounted || ph != _Ph.page) return;
    final r = run;
    if (r == null || (secIndex != null && r.si != secIndex) || pi < 0 || pi >= r.sec.pages.length) return;
    if (pi == r.pi) {
      setState(() => active = i);
      return;
    }
    Hx.tick();
    setState(() {
      r.pi = pi;
      _enterPage();
      active = i;
    });
  }

  /// 答题卡: every question of the open section, answered / marked / here; a tap opens it
  void _openSheet() {
    final r = run!;
    final secIndex = r.si;
    openSheet(context, name: 'answersheet', (c) {
      _sheetCtx = c;
      final th = Th.of(c);
      final p = th.p;
      final t = app.t;
      final cells = <({int no, int pi, int i, bool done, bool flag})>[];
      for (final (pi, pg) in r.sec.pages.indexed) {
        for (var i = 0; i < pg.n; i++) {
          final k = pg.key(pg.qi[i]);
          final a = r.ans[k];
          cells.add((no: pg.first + i, pi: pi, i: i, done: a != null && a.trim().isNotEmpty, flag: r.flags.contains(k)));
        }
      }
      final done = cells.where((x) => x.done).length;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t.ppSheet,
              style: F.s(22, family: F.news, w: FontWeight.w500, c: p.fg),
            ),
            const SizedBox(height: 4),
            Text('${L10.text(t.partN[r.sec.k])} · ${t.ppAnswered(done, cells.length)}', style: F.s(13.5, c: p.soft)),
            const SizedBox(height: 14),
            Flexible(
              child: SingleChildScrollView(
                child: LayoutBuilder(
                  builder: (_, box) {
                    // as many columns of at least 48 dp as fit, the cells stretched so the rows end at the edge
                    const gap = 8.0;
                    final cols = ((box.maxWidth + gap) / (52 + gap)).floor().clamp(5, 12);
                    final w = (box.maxWidth - (cols - 1) * gap) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final x in cells)
                          Press(
                            onTap: () {
                              Navigator.of(c).maybePop();
                              _jump(x.pi, x.i, secIndex: secIndex);
                            },
                            label: [
                              '${x.no}',
                              if (x.done) t.ppCellDone,
                              if (x.flag) t.ppCellFlag,
                              if (x.pi == r.pi) t.ppCellHere,
                            ].join(', '),
                            selected: x.pi == r.pi,
                            scale: .92,
                            child: Container(
                              width: w,
                              height: math.min(w, 56),
                              decoration: BoxDecoration(
                                color: x.done ? th.acc.withValues(alpha: .16) : p.cardC,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: x.pi == r.pi ? th.acc : (x.done ? th.acc.withValues(alpha: .5) : p.line),
                                  width: x.pi == r.pi ? 2 : 1,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  Center(
                                    child: Text(
                                      '${x.no}',
                                      style: F.s(15, w: FontWeight.w800, c: x.done ? th.acc : p.fg, feat: F.tab),
                                    ),
                                  ),
                                  if (x.flag) Positioned(right: 4, top: 4, child: Icon2(I.star, size: 11, color: th.acc, width: 2.4)),
                                  // answered: a small bar under the number, so it is not told by colour alone
                                  if (x.done)
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 6,
                                      child: Center(
                                        child: Container(
                                          width: 14,
                                          height: 3,
                                          decoration: BoxDecoration(color: th.acc, borderRadius: BorderRadius.circular(2)),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(t.ppSheetHow, style: F.s(12.5, c: p.soft, h: 1.4)),
          ],
        ),
      );
    }).whenComplete(() => _sheetCtx = null);
  }

  // ---------------------------------------------------------------- the recording
  /// a page is heard from its recordings (mobile/tool/make_mock_voice.py) when the phone has every line of it,
  /// else not at all: a dialogue is never half heard

  /// what the open page plays: each item's lines in turn (a group), the dialogue, the text then its questions
  List<({int row, PLine line})> _script(PPage pg) {
    final u = pg.u;
    final out = <({int row, PLine line})>[];
    if (u.k == 'pic' || u.k == 'tf') {
      for (var i = 0; i < pg.n; i++) {
        for (final l in splitLines(u.qs[pg.qi[i]].z)) {
          out.add((row: i, line: l));
        }
      }
      return out;
    }
    for (final l in u.say) {
      out.add((row: -1, line: l));
    }
    if (paperTalks.contains(u.k)) {
      for (var i = 0; i < pg.n; i++) {
        out.add((row: i, line: PLine('问', u.qs[pg.qi[i]].ask, '')));
      }
    }
    return out;
  }

  void _stopAudio() {
    _soon?.cancel();
    _playSeq++;
    app.stopSpeaking();
    unawaited(VoicePack.instance.stop());
    _playOn = false;
    playing = -1;
  }

  /// plays the open page's recording as one queue on the phone (the lines can no longer cut each other off); a
  /// longer silence between questions than between the turns of one dialogue
  Future<void> _play() async {
    final r = run;
    if (r == null || r.sec.k != 'listen' || plays >= maxPlays || _playOn) return;
    final script = _script(r.page);
    final seq = ++_playSeq;
    setState(() {
      _playOn = true;
      r.plays[r.page.u.id] = plays + 1;
      playing = script.isEmpty ? -1 : script.first.row;
    });
    // the silence after a line: longer between two questions than between the turns of one dialogue
    int gap(int i) => i == script.length - 1 ? 0 : (script[i + 1].row != script[i].row ? 2600 : 600);
    // a full simulation is always read at Normal speed, like the exam (Josh, 23 Dec 2026); a short one is practice
    final page = r.page.u.id;
    final clips = [
      for (var i = 0; i < script.length; i++) (name: VoicePack.paperClip(page, script[i].line.w, script[i].line.z), gapMs: gap(i)),
    ];
    // (a line whose recording is missing is passed over: the packs are complete, a line edited since has none yet)
    final at = [for (final (i, c) in clips.indexed) if (VoicePack.instance.hasClip(c.name)) i];
    final said = await VoicePack.instance.playAll(
      [for (final i in at) clips[i]],
      speed: short ? VoicePack.speed() : 1,
      stopped: () => !mounted || seq != _playSeq,
      onClip: (k) {
        if (!mounted || seq != _playSeq) return;
        final row = script[at[k]].row;
        if (row != playing) setState(() => playing = row);
      },
    );
    // nothing could be played: that was no play
    if (mounted && seq == _playSeq && said == 0 && script.isNotEmpty && !Native.off && plays > 0) _giveBack();
    if (!mounted || seq != _playSeq) return;
    setState(() {
      _playOn = false;
      playing = -1;
    });
  }

  // ---------------------------------------------------------------- screen
  /// writing with the keyboard open and little room above it (a small phone, any phone lying down): the page is the
  /// field and one strip that quotes its question; the buttons come back with the keyboard's closing
  bool _tight(BuildContext context, PPage pg) {
    final kb = KeyboardRoom.inset(context);
    return kb > KeyboardRoom.open && const {'py', 'mk', 'es', 'el'}.contains(pg.u.k) && MediaQuery.sizeOf(context).height - kb < 460;
  }

  /// (a page inside this screen opens and closes as every page does)
  @override
  Widget build(BuildContext context) => ZoomSwap(name: switch (ph) { _Ph.load || _Ph.intro => 'intro', _Ph.result => 'result', _ => '${ph.name}${run?.si}' }, depth: switch (ph) { _Ph.load || _Ph.intro => 0, _Ph.result => 2, _ => 1 }, child: _shown(context));

  Widget _shown(BuildContext context) {
    if (app.screen == 'paper') app.backHook = _back;
    final p = Th.pal(context);
    final t = app.t;
    final r = run;
    final inPage = ph == _Ph.page && r != null;
    String title = paperBct(L) ? (L == 101 ? t.ppBctA : t.ppBctB) : t.mkIntroT(L);
    if (inPage) title = L10.text(t.partN[r.sec.k]);
    // lying down the page is short and wide: the text or the recording left, the answers right, the buttons in the head
    final low = lowRoom(context);
    // a wide landscape screen shows a reading page as the computer test does: the text left, the questions right
    final sideBySide = inPage && (low || _splitKinds.contains(r.page.u.k) && r.sec.k != 'listen' && MediaQuery.sizeOf(context).width >= 960);
    final wide = sideBySide ? 1180.0 : 720.0;
    final body = PageTurn(id: '$ph${r?.si}${r?.pi}', at: r?.pi ?? 0, child: _body(context));
    // the questions are read on plain paper, no scenery: a head in the ground's colour, the page under it
    return ColoredBox(
      color: p.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (inPage)
            AnnotatedRegion<SystemUiOverlayStyle>(
              value: p.bars(top: cream),
              child: ColoredBox(
              color: p.sky.ground,
              child: GroundZone(
                child: SafeArea(
                  bottom: false,
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: wide),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(6, 4, 14, 4),
                        child: low && _tight(context, r.page) ? _typingBar(r) : _bar(title, r, low),
                      ),
                    ),
                  ),
                ),
              ),
            )),
          Expanded(
            child: inPage
                ? SafeArea(top: false, child: Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: wide), child: body)))
                : body,
          ),
        ],
      ),
    );
  }

  /// like the computer test: out, the section, the answer sheet, a star to come back to, the section's clock
  Widget _bar(String title, PaperRun r, bool low) => Builder(
    builder: (context) {
      final t = app.t;
      final g = Th.pal(context);
      final on = r.flags.contains(_activeKey);
      return Row(
        children: [
          _TopBtn(icon: I.close, label: t.close, onTap: _back),
          Expanded(
            child: Semantics(
              header: true,
              // (large text on a small phone: smaller rather than cut off)
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(title, maxLines: 1, style: F.s(20, w: FontWeight.w700, c: g.fg)),
              ),
            ),
          ),
          _TopBtn(icon: I.grid, label: t.ppSheet, onTap: _openSheet),
          _TopBtn(icon: I.star, label: on ? t.ppUnflag : t.ppFlag, on: on, onTap: _toggleFlag),
          const SizedBox(width: 6),
          _clockPill(),
          if (low) ...[
            const SizedBox(width: 8),
            if (r.pi > 0) _TopBtn(icon: I.back, label: t.ppPrev, onTap: () => _go(-1)),
            const SizedBox(width: 4),
            SizedBox(width: 190, height: 48, child: Center(child: GoBtn(label: _nextLabel(r), wide: true, onTap: () => _go(1)))),
          ],
        ],
      );
    },
  );

  String _nextLabel(PaperRun r) =>
      r.pi == r.sec.pages.length - 1 ? (r.si + 1 < r.secs.length ? app.t.ppEndSec : app.t.ppEndAll) : app.t.ppNext;

  /// lying down with the keyboard open: what is asked, and the clock
  Widget _typingBar(PaperRun r) => Row(
    children: [
      const SizedBox(width: 10),
      Expanded(child: _typing(r.page, 46)),
      const SizedBox(width: 10),
      _clockPill(),
    ],
  );

  Widget _clockPill() => ValueListenableBuilder<int>(
    valueListenable: _left,
    builder: (c, left, _) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(color: left <= 60 ? const Color(0xFFF3BE5E) : cream, borderRadius: BorderRadius.circular(999)),
      child: Text(
        _clock(left),
        semanticsLabel: app.t.mkTime((left / 60).ceil()),
        style: F.s(16, w: FontWeight.w700, c: left <= 60 ? const Color(0xFF3A2A12) : const Color(0xFF2A1E1C), feat: F.tab),
      ),
    ),
  );

  static String _clock(int s) => '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  Widget _body(BuildContext context) => switch (ph) {
    _Ph.load => const _PaperLoading(),
    _Ph.intro => _intro(context),
    _Ph.sec => _secIntro(context),
    _Ph.page => _page(context),
    _Ph.result => _PaperResult(run: run!, title: paperBct(L) ? (L == 101 ? app.t.ppBctA : app.t.ppBctB) : app.t.mkIntroT(L), onAgain: _again, onRedo: _redo),
  };

  /// new fields for another paper (the old ones may still be on a page fading out)
  void _freshInputs() {
    _oldInputs.addAll(_inputs.values);
    _inputs.clear();
    _rows.clear();
  }

  void _again() {
    _freshInputs();
    _build();
    setState(() => ph = _Ph.intro);
  }

  /// the questions answered wrong once more, on their own pages; nothing of it is kept as a simulation
  void _redo() {
    final r = paperRedo(run!);
    if (r == null) return;
    _freshInputs();
    run = r..started = true;
    app.paperRound = true;
    app.inExam = true;
    app.changed();
    Native.I.keepAwake(true);
    setState(() => ph = _Ph.sec);
  }

  Widget _frame(List<Widget> children, {Widget? bottom}) => Column(
    children: [
      Expanded(
        child: ListView(padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 12, 16, 16), children: children),
      ),
      if (bottom != null) Padding(padding: EdgeInsets.fromLTRB(16, 4, 16, MediaQuery.paddingOf(context).bottom + 12), child: bottom),
    ],
  );

  // the opening: the paper's sections, full or short, the rules
  Widget _intro(BuildContext context, {bool rebuilt = false}) {
    final p = Th.pal(context);
    final t = app.t;
    final r = run;
    // Audit 14 Dec (I12): no paper for this level is said as such (it used to say the voice was missing), with a way back
    if (r == null) {
      return _frame(
        [Text(SpeakingCopy(app.lang).ppMissing, style: F.s(15, c: p.soft, h: 1.45))],
        bottom: GoBtn(label: t.back, wide: true, onTap: () => app.go(app.backTarget())),
      );
    }
    final d = app.dna, x = app.pap;
    if (half case final h?) return _halfIntro(context, h);
    final voice = _hears;
    // the voice came (or went) while this page was open
    if (!rebuilt && !r.started && voice != r.secs.any((s) => s.k == 'listen')) {
      _build();
      return _intro(context, rebuilt: true);
    }
    final last = app.lm.mocks.where((m) => m[1] == L && !(m.length > 6 && m[6] == 1)).lastOrNull;
    final n = r.secs.fold(0, (a, s) => a + s.n);
    final min = r.secs.fold(0, (a, s) => a + (s.sec / 60).round());
    return CalmPage(
      title: paperBct(L) ? (L == 101 ? t.ppBctA : t.ppBctB) : t.mkIntroT(L),
      onBack: _back,
      bottom: BottomAct(
        label: t.mkStart,
        onTap: _start,
        link: short ? d.toFull : d.toShort,
        onLink: () => setState(() {
          short = !short;
          _build();
        }),
      ),
      children: [
        SkySay('${d.qs(n)}\n${d.about(min)}', sub: short ? d.shortOne : d.fullOne),
        CalmList([
          for (final s in r.secs)
            CalmRow(han: _secZh(s.k).isEmpty ? '' : _secZh(s.k).characters.first, title: L10.text(t.partN[s.k]), sub: '${d.qs(s.n)}, ${d.mins((s.sec / 60).round())}'),
        ]),
        const SizedBox(height: 14),
        if (!voice)
          _line(x.noEar, warn: true)
        else
          _line('${maxPlays >= paperPlaysFree ? t.ppPlaysFree : t.ppPlays(maxPlays)}${maxPlays > paperPlaysOfficial(L) ? ' ${t.ppPlaysEasy(paperPlaysOfficial(L))}' : ''}'),
        _line(t.ppNoBack),
        _line(d.ourOwn2),
        if (r.known * 5 >= r.pageCount * 2) _line(x.seenSome(_papers)),
        if (last != null) _line(d.lastTime((last[2] as num).round(), (last[3] as num).round(), app.dateS(app.tDate(last[0] as num)))),
      ],
    );
  }

  /// how many papers' worth of questions the bank has for this level (its pages are named 3-pic-a1 … e1)
  int get _papers => {for (final u in bank!.by[L]!) u.id.split('-').last[0]}.length;

  /// a paper of this level waits half-way
  Widget _halfIntro(BuildContext context, PaperRun h) {
    final t = app.t, d = app.dna, x = app.pap;
    final n = h.total;
    final spent = _halfIn ? _halfSpent : 0;
    return CalmPage(
      title: paperBct(L) ? (L == 101 ? t.ppBctA : t.ppBctB) : t.mkIntroT(L),
      onBack: _back,
      bottom: BottomAct(label: x.goOn, onTap: _resume, link: x.fresh, onLink: () => setState(() => half = null)),
      children: [
        SkySay(x.halfT, sub: x.halfAt(h.done(), n)),
        CalmList([
          for (final (i, s) in h.secs.indexed)
            CalmRow(
              han: _secZh(s.k).characters.first,
              title: L10.text(t.partN[s.k]),
              sub: i < h.si
                  ? d.qs(s.n)
                  : i == h.si
                  ? '${d.qs(s.n)}, ${x.leftMin(math.max(1, ((s.sec - spent) / 60).ceil()))}'
                  : '${d.qs(s.n)}, ${d.mins((s.sec / 60).round())}',
              trailing: i < h.si ? Icon2(I.check, size: 18, color: Th.pal(context).good, width: 2.6) : null,
            ),
        ]),
      ],
    );
  }

  /// the Chinese instructions get their meaning beside them where the learner can't read them yet
  bool get _help => L <= 3 || L == 101 || app.zhAid;

  /// a quiet line under the list
  Widget _line(String s, {bool warn = false}) {
    final p = Th.pal(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
      child: Text(s, style: F.s(16, c: warn ? p.bad : p.soft, h: 1.45)),
    );
  }

  // BCT（B） calls its writing 写作
  String _secZh(String k) => k == 'write' && L == 102 ? '写作' : (const {'listen': '听力', 'read': '阅读', 'write': '书写'}[k] ?? '');

  Widget _secIntro(BuildContext context) {
    final t = app.t, d = app.dna;
    final r = run!;
    final s = r.sec;
    final parts = <PPart>[];
    for (final pg in s.pages) {
      if (!parts.contains(pg.part)) parts.add(pg.part);
    }
    int count(PPart part) => s.pages.where((x) => x.part == part).fold(0, (a, x) => a + x.n);
    return CalmPage(
      title: L10.text(t.partN[s.k]),
      onBack: _back,
      bottom: BottomAct(label: t.mkPartGo, onTap: _openSection),
      children: [
        SkySay('${d.qs(s.n)}\n${d.mins((s.sec / 60).round())}', over: t.mkPartT(r.si + 1, r.secs.length)),
        CalmList([
          for (final part in parts)
            CalmRow(
              title: part.zh,
              hanTitle: true,
              sub: _help && app.pap.how(part.zh).isNotEmpty ? app.pap.how(part.zh) : '第${'一二三四五'[(part.no - 1).clamp(0, 4)]}部分',
              end: '${count(part)}',
            ),
        ]),
        const SizedBox(height: 14),
        if (r.si > 0) _line(t.ppNoBack),
      ],
    );
  }

  // ---------------------------------------------------------------- one page
  Widget _page(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t;
    final r = run!;
    final pg = r.page;
    final listen = r.sec.k == 'listen';
    final low = lowRoom(context), tight = _tight(context, pg);
    final big = MediaQuery.textScalerOf(context).scale(10) > 12.5;
    // one recording, one question: they fill the page together
    final one = listen && const {'pq', 'pq2', 'dq', 'dq2', 'dq4'}.contains(pg.u.k);
    final how = _help ? app.pap.how(pg.part.zh) : '';
    final range = Text('${pg.first}${pg.n > 1 ? '–${pg.first + pg.n - 1}' : ''}/${r.total}', style: F.s(14, w: FontWeight.w600, c: p.soft, feat: F.tab));
    final task = Text(
      how.isEmpty ? pg.part.zh : how,
      style: F.s(14, family: how.isEmpty ? F.hz : F.ui, w: FontWeight.w600, c: p.soft, h: 1.3),
    );
    final head = tight
        ? (low ? const SizedBox(height: 6) : Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: _typing(pg, MediaQuery.textScalerOf(context).scale(15) * 1.4 * 3 + 2)))
        : Padding(
            padding: EdgeInsets.fromLTRB(16, low ? 8 : 4, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '第${'一二三四五'[(pg.part.no - 1).clamp(0, 4)]}部分',
                      style: F.s(14, family: F.hz, w: FontWeight.w700, c: p.fg),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: big ? const SizedBox() : task),
                    const SizedBox(width: 8),
                    if (low && listen && !one) ...[_player(context), const SizedBox(width: 12)],
                    range,
                  ],
                ),
                // large text: the task on a line of its own, not squeezed between two others
                if (big) task,
              ],
            ),
          );
    final prev = r.pi == 0
        ? null
        : big
        // large text: the way back is an arrow, so the main button keeps its words readable
        ? SizedBox(width: 58, child: _PrevBtn(t.ppPrev, arrow: true, onTap: () => _go(-1)))
        : Expanded(flex: 2, child: _PrevBtn(t.ppPrev, onTap: () => _go(-1)));
    final bottom = low || tight
        ? SizedBox(height: tight ? 0 : MediaQuery.paddingOf(context).bottom)
        : Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, MediaQuery.paddingOf(context).bottom + 12),
            child: Row(
              children: [
                if (prev != null) ...[prev, const SizedBox(width: 10)],
                Expanded(flex: 3, child: GoBtn(label: _nextLabel(r), wide: true, onTap: () => _go(1))),
              ],
            ),
          );
    final split = _splitOf(pg, listen);
    return Column(
      children: [
        head,
        listen && !one && !low ? Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), child: _player(context)) : const SizedBox.shrink(),
        Expanded(
          child: one
              ? (low ? _oneLow(context, pg) : _onePage(context, pg))
              : split == null
              ? _Pane(padding: EdgeInsets.fromLTRB(16, tight ? 0 : 4, 16, 16), children: _content(context, pg))
              : _SplitPane(
                  key: ValueKey('split${r.si}-${r.pi}'),
                  top: split.top,
                  bottom: split.bottom,
                  label: t.ppDivider,
                  side: low,
                  // large text: the numbered sentences need more than half to show one whole
                  start: big && paperGroups.contains(pg.u.k) ? .58 : .48,
                ),
        ),
        bottom,
      ],
    );
  }

  /// the question of the field being typed in, in at most [high]: the sentence with its pinyin, the word to use, the
  /// words of an essay (ticked) or its task, with the count
  Widget _typing(PPage pg, double high) => Builder(
    builder: (context) {
      final p = Th.pal(context);
      final u = pg.u, t = app.t;
      final zh = F.s(17, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.35);
      Widget body;
      String? count;
      if (u.k == 'py') {
        final q = u.qs[pg.qi[active.clamp(0, pg.n - 1)]];
        final x = q.z.split('{}');
        body = Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '${pg.first + active.clamp(0, pg.n - 1)}  ', style: F.s(14, w: FontWeight.w800, c: p.soft)),
              TextSpan(text: x.first),
              TextSpan(text: ' ${q.py} ', style: F.s(17, w: FontWeight.w800, c: p.fg).copyWith(decoration: TextDecoration.underline)),
              TextSpan(text: x.length > 1 ? x[1] : ''),
            ],
          ),
          style: zh,
        );
      } else if (u.k == 'mk') {
        body = Row(
          children: [
            if (u.img.isNotEmpty) ...[SizedBox(width: 44, height: 44, child: SceneImg(u.img.first.z, radius: 10)), const SizedBox(width: 12)],
            Text(u.word, style: zh.copyWith(fontSize: 20)),
          ],
        );
      } else {
        final got = run!.ans[pg.key(0)] ?? '';
        count = '${got.runes.map(String.fromCharCode).where(isHan).length}/${u.min}';
        body = u.words.isEmpty
            ? Text(u.ask, style: F.s(15, family: F.hz, c: p.fg, h: 1.4))
            : Wrap(
                spacing: 14,
                runSpacing: 2,
                children: [
                  for (final w in u.words)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (got.contains(w)) ...[Icon2(I.check, size: 13, color: p.fg, width: 2.8), const SizedBox(width: 3)],
                        Text(w, style: got.contains(w) ? zh.copyWith(fontWeight: FontWeight.w400) : zh),
                      ],
                    ),
                ],
              );
      }
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: high),
        child: Row(
          children: [
            Expanded(child: SingleChildScrollView(child: body)),
            if (count != null) ...[
              const SizedBox(width: 10),
              Text(count, semanticsLabel: t.ppEsCount(int.parse(count.split('/').first), u.min), style: F.s(14, w: FontWeight.w700, c: p.soft, feat: F.tab)),
            ],
          ],
        ),
      );
    },
  );

  /// where a field stops above the keyboard: with little room the field alone, else with what is under it
  EdgeInsets _pad(BuildContext context, PPage pg) => _tight(context, pg) ? const EdgeInsets.all(8) : fieldScrollPadding;

  /// the field that has the keyboard is the active question (the strip quotes it, the star marks it)
  Widget _typed(int i, Widget field) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: (on) {
      if (on && mounted && active != i) setState(() => active = i);
    },
    child: field,
  );

  /// a reading page as the computer test shows it: the sentences or the text above, the choices below, a handle
  /// between the two to give either more room
  static const _splitKinds = {'pair', 'gap', 'gapw', 'ins', 'po', 'picr', 'form', 'rq', 'cz', 'mt'};

  ({List<Widget> top, List<Widget> bottom})? _splitOf(PPage pg, bool listen) {
    final u = pg.u;
    if (listen) {
      // lying down: the recordings' numbers at the left, the pictures at the right
      if (!lowRoom(context) || u.k != 'pic') return null;
      final g = _groupParts(context, pg, true);
      return (top: g.top, bottom: g.bottom);
    }
    switch (u.k) {
      case 'pair' || 'gap' || 'gapw' || 'ins' || 'po' || 'picr' || 'form':
        final g = _groupParts(context, pg, false);
        return (top: g.top, bottom: g.bottom);
      case 'mt':
        return _matchParts(context, pg);
      case 'rq' || 'cz':
        return (
          top: [if (u.look.isNotEmpty || u.chart != null) PaperDoc(u) else ZhText(u.text, size: 19, py: u.tp)],
          bottom: [
            for (var i = 0; i < pg.n; i++) ...[
              _qHead(context, pg, i, ask: u.qs[pg.qi[i]].ask, py: u.qs[pg.qi[i]].askp),
              _choices(context, pg, i, u.qs[pg.qi[i]].opt),
              const SizedBox(height: 14),
            ],
          ],
        );
    }
    return null;
  }

  /// a recording and its one question: the big button in the middle, the answers under it as large as the page allows
  Widget _onePage(BuildContext context, PPage pg) {
    final u = pg.u;
    final pics = u.k == 'pq' || u.k == 'pq2';
    return LayoutBuilder(
      builder: (c, bc) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: AskPage(
          room: math.max(0, bc.maxHeight - 12),
          rows: pics ? 1 : u.opt.length,
          tile: pics,
          extra: 48,
          prompt: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: _player(context, big: true)),
          answers: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [_qHead(context, pg, 0), pics ? _picChoices(context, pg) : _choices(context, pg, 0, u.opt)],
          ),
        ),
      ),
    );
  }

  /// the same lying down: the recording at the left, its answers at the right
  Widget _oneLow(BuildContext context, PPage pg) {
    final u = pg.u;
    final pics = u.k == 'pq' || u.k == 'pq2';
    return Row(
      children: [
        Expanded(flex: 3, child: FittedBox(fit: BoxFit.scaleDown, child: _player(context, big: true))),
        Expanded(
          flex: 7,
          child: LayoutBuilder(
            builder: (c, bc) => _Pane(
              padding: const EdgeInsets.fromLTRB(0, 0, 16, 8),
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: math.max(0, bc.maxHeight - 8)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _qHead(context, pg, 0),
                      if (pics)
                        // never taller than the page: three whole pictures
                        Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: math.max(240, (bc.maxHeight - 48) * .9 * 3 + 20)),
                            child: _picChoices(context, pg),
                          ),
                        )
                      else
                        _choices(context, pg, 0, u.opt),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _player(BuildContext context, {bool big = false}) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final can = !_playOn && plays < maxPlays;
    final label = _playOn ? t.ppPlaying : (can ? t.ppPlay : t.ppPlayed);
    if (big) {
      final on = can || _playOn;
      return Center(
        child: Press(
          onTap: can ? _play : null,
          label: label,
          scale: .95,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(shape: BoxShape.circle, color: on ? p.sky.primary : p.sunk),
                alignment: Alignment.center,
                child: Icon2(can ? I.play : I.speaker, size: 42, color: on ? p.sky.onPrimary : p.soft, width: 2.2),
              ),
              const SizedBox(height: 14),
              _Wave(on: _playOn, bars: 18),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: F.s(16, w: FontWeight.w700, c: on ? p.fg : p.soft)),
                  if (maxPlays > 1 && maxPlays < paperPlaysFree) ...[
                    const SizedBox(width: 6),
                    Text('×${maxPlays - plays}', style: F.s(16, w: FontWeight.w800, c: p.soft, feat: F.tab)),
                  ],
                ],
              ),
            ],
          ),
        ),
      );
    }
    return Center(
      child: Press(
        onTap: can ? _play : null,
        label: label,
        scale: .97,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
          decoration: BoxDecoration(
            color: _playOn ? th.acc.withValues(alpha: .12) : p.cardC,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: _playOn ? th.acc : p.line),
          ),
          child: LayoutBuilder(builder: (c, room) {
          // large text on a narrow phone: the words need the wave's room
          final st = F.s(12.5, w: FontWeight.w700, c: can || _playOn ? p.fg : p.mute);
          final wave = textWidth(c, label, st) + textWidth(c, ' ×$maxPlays', st) + 72 < room.maxWidth;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon2(_playOn || !can ? I.speaker : I.play, size: 18, color: can || _playOn ? th.acc : p.mute, width: 2.2),
              const SizedBox(width: 10),
              if (wave) ...[Flexible(child: _Wave(on: _playOn, bars: 18)), const SizedBox(width: 10), Text(label, style: st)] else Flexible(child: Text(label, style: st)),
              if (maxPlays > 1 && maxPlays < paperPlaysFree) ...[
                const SizedBox(width: 6),
                Text(
                  '×${maxPlays - plays}',
                  style: F.s(12.5, w: FontWeight.w800, c: p.soft, feat: F.tab),
                ),
              ],
            ],
          );
          }),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, PPage pg) {
    final u = pg.u;
    final listen = run!.sec.k == 'listen';
    switch (u.k) {
      case 'pic' || 'picr' || 'pair' || 'gap' || 'gapw' || 'ins' || 'po' || 'form':
        return _group(context, pg, listen);
      case 'tf':
        return _tfItems(context, pg);
      case 'mt':
        final m = _matchParts(context, pg);
        return [...m.top, const SizedBox(height: 12), ...m.bottom];
      case 'ord':
        return [for (var i = 0; i < pg.n; i++) _ordItem(context, pg, i)];
      case 'es' || 'el':
        return [_esItem(context, pg)];
      case 'pq' || 'pq2':
        return [_qHead(context, pg, 0), _picChoices(context, pg)];
      case 'dq' || 'dq2' || 'dq4':
        return [_qHead(context, pg, 0), _choices(context, pg, 0, u.opt)];
      case 'mq' || 'ml':
        return [
          for (var i = 0; i < pg.n; i++) ...[
            _qHead(context, pg, i, ask: null, audio: true),
            _choices(context, pg, i, u.qs[pg.qi[i]].opt),
            const SizedBox(height: 14),
          ],
        ];
      case 'rq' || 'cz':
        return [
          Paper(
            radius: 18,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: ZhText(u.text, size: 19, py: u.tp),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < pg.n; i++) ...[
            _qHead(context, pg, i, ask: u.qs[pg.qi[i]].ask, py: u.qs[pg.qi[i]].askp),
            _choices(context, pg, i, u.qs[pg.qi[i]].opt),
            const SizedBox(height: 14),
          ],
        ];
      case 'py':
        return [for (var i = 0; i < pg.n; i++) _pyItem(context, pg, i)];
      case 'mk':
        return [_mkItem(context, pg)];
    }
    return const [];
  }

  Widget _qHead(BuildContext context, PPage pg, int i, {String? ask, String py = '', bool audio = false}) {
    final th = Th.of(context);
    final p = th.p;
    final no = pg.first + i;
    final on = playing == i;
    final key = pg.key(pg.qi[i]);
    final flag = run!.flags.contains(key);
    // several questions on the page: each has a star of its own (the one in the head knows only the last touched)
    final own = pg.n > 1;
    return Padding(
      padding: EdgeInsets.only(bottom: own ? 2 : 8),
      child: Row(
        crossAxisAlignment: own && ask == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: audio ? 10 : 9, vertical: audio ? 5 : 3),
            decoration: BoxDecoration(
              color: on ? th.acc.withValues(alpha: .16) : p.sunk,
              borderRadius: BorderRadius.circular(999),
              border: on ? Border.all(color: th.acc) : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$no',
                  style: F.s(13, w: FontWeight.w800, c: on ? th.acc : p.fg, feat: F.tab),
                ),
                if (audio) ...[
                  const SizedBox(width: 8),
                  Icon2(I.speaker, size: 14, color: on ? th.acc : p.mute, width: 2),
                  const SizedBox(width: 6),
                  _Wave(on: on, bars: 6, h: .7),
                ],
              ],
            ),
          ),
          if (flag && !own) ...[
            const SizedBox(width: 6),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Icon2(I.star, size: 14, color: th.acc, width: 2.4),
            ),
          ],
          const SizedBox(width: 10),
          if (ask != null) Expanded(child: ZhText(ask, size: 17, py: py)) else const Spacer(),
          if (own)
            Press(
              onTap: () => _toggleFlag(key),
              label: '$no, ${flag ? app.t.ppUnflag : app.t.ppFlag}',
              selected: flag,
              scale: .9,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: flag
                      ? Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: th.acc, shape: BoxShape.circle),
                          child: Icon2(I.star, size: 17, color: Pal.on(th.acc), width: 2.6),
                        )
                      : Icon2(I.star, size: 19, color: p.soft, width: 1.8),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// a question's own options, one per row (A / B / C)
  Widget _choices(BuildContext context, PPage pg, int i, List<POpt> opts) {
    final th = Th.of(context);
    final p = th.p;
    final r = run!;
    final got = r.ans[pg.key(pg.qi[i])];
    return Builder(builder: (context) => Column(
      children: [
        for (final o in opts)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Press(
              onTap: () => _answer(pg, i, o.a),
              selected: got == o.a,
              label: '${o.a}. ${o.z}',
              scale: .98,
              child: Container(
                constraints: BoxConstraints(minHeight: (AnsRoom.of(context) ?? 8) - 8),
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                decoration: BoxDecoration(
                  color: got == o.a ? th.acc.withValues(alpha: .14) : p.cardC,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: got == o.a ? th.acc : p.line, width: got == o.a ? 1.6 : 1),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 24,
                      child: Text(
                        o.a,
                        style: F.s(14, w: FontWeight.w800, c: got == o.a ? th.acc : p.soft),
                      ),
                    ),
                    Expanded(child: AnsText(child: ZhText(o.z, size: 17, py: o.p))),
                  ],
                ),
              ),
            ),
          ),
      ],
    ));
  }

  /// one question, three pictures side by side (HSK 1–2 listening)
  Widget _picChoices(BuildContext context, PPage pg) {
    final th = Th.of(context);
    final p = th.p;
    final r = run!;
    final got = r.ans[pg.key(pg.qi[0])];
    return Row(
      children: [
        for (final (k, o) in pg.u.img.indexed) ...[
          if (k > 0) const SizedBox(width: 10),
          Expanded(
            child: Press(
              onTap: () => _answer(pg, 0, o.a),
              selected: got == o.a,
              label: app.pap.pic(o.a, app.pap.scene(o.z)),
              scale: .96,
              child: _PicBox(
                child: Container(
                  decoration: BoxDecoration(
                    color: got == o.a ? th.acc.withValues(alpha: .14) : p.cardC,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: got == o.a ? th.acc : p.line, width: got == o.a ? 1.8 : 1),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(5, 5, 5, 4),
                          child: SceneImg(o.z),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          o.a,
                          style: F.s(15, w: FontWeight.w800, c: got == o.a ? th.acc : p.soft),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// five questions sharing pictures (A–E) or a list of sentences or words: choose a number, then its answer
  List<Widget> _group(BuildContext context, PPage pg, bool listen) {
    final g = _groupParts(context, pg, listen);
    return [...g.top, const SizedBox(height: 10), ...g.bottom];
  }

  /// a page where several questions share one list (pictures, replies, words, sentences): the numbered questions
  /// with their answer slots, and the list. Listening: compact audio chips two by two, as on the computer test
  ({List<Widget> top, List<Widget> bottom}) _groupParts(BuildContext context, PPage pg, bool listen) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final r = run!;
    final u = pg.u;
    final pics = u.img.isNotEmpty;
    final opts = pics ? u.img : u.opt;
    final usedBy = <String, int>{};
    for (var i = 0; i < pg.n; i++) {
      final a = r.ans[pg.key(pg.qi[i])];
      if (a != null) usedBy[a] = pg.first + i;
    }
    Widget slot(String? got) => Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: got != null ? th.acc : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: got != null ? th.acc : p.line, width: 1.4),
      ),
      child: Text(
        got ?? '',
        style: F.s(15, w: FontWeight.w800, c: Pal.on(th.acc)),
      ),
    );

    Widget star(int i) => r.flags.contains(pg.key(pg.qi[i]))
        ? Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Icon2(I.star, size: 12, color: th.acc, width: 2.4),
          )
        : const SizedBox();

    // a heard item: number, speaker, a wave that moves while it plays, the slot
    Widget chip(int i) {
      final got = r.ans[pg.key(pg.qi[i])];
      final on = i == active;
      final speaking = playing == i;
      return Press(
        onTap: () => setState(() => active = i),
        selected: on,
        label: '${pg.first + i}, ${got != null ? app.pap.slot(got) : app.pap.empty}',
        scale: .97,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
          decoration: BoxDecoration(
            color: speaking || on ? th.acc.withValues(alpha: speaking ? .16 : .08) : p.cardC,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: on || speaking ? th.acc : p.line, width: on ? 1.6 : 1),
          ),
          child: Row(
            children: [
              Text(
                '${pg.first + i}',
                style: F.s(14, w: FontWeight.w800, c: on ? th.acc : p.soft, feat: F.tab),
              ),
              star(i),
              const SizedBox(width: 8),
              Icon2(I.speaker, size: 14, color: speaking ? th.acc : p.mute, width: 2),
              const SizedBox(width: 6),
              Expanded(child: _Wave(on: speaking, bars: 8, h: .8)),
              const SizedBox(width: 6),
              slot(got),
            ],
          ),
        ),
      );
    }

    // a read item: number, the sentence (pinyin over it at HSK 1–2), the slot
    Widget row(int i) {
      final q = u.qs[pg.qi[i]];
      final got = r.ans[pg.key(pg.qi[i])];
      final on = i == active;
      return Padding(
        key: _rowKey(pg.key(pg.qi[i])),
        padding: const EdgeInsets.only(bottom: 8),
        child: Press(
          onTap: () => setState(() => active = i),
          selected: on,
          label: '${pg.first + i}. ${q.z.replaceAll('/', '\n')} ${got != null ? app.pap.slot(got) : app.pap.empty}',
          scale: .98,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            decoration: BoxDecoration(
              color: on ? th.acc.withValues(alpha: .10) : p.cardC,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: on ? th.acc : p.line, width: on ? 1.6 : 1),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 34,
                  // (a two-digit number with its star at large text is drawn a little smaller, never over the sentence)
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${pg.first + i}',
                          style: F.s(15, w: FontWeight.w800, c: on ? th.acc : p.soft, feat: F.tab),
                        ),
                        star(i),
                      ],
                    ),
                  ),
                ),
                Expanded(child: ZhText(q.z.replaceAll('/', '\n'), size: 16.5, py: q.zp)),
                const SizedBox(width: 10),
                slot(got),
              ],
            ),
          ),
        ),
      );
    }

    Widget opt(POpt o) {
      final no = usedBy[o.a];
      void tap() => _answer(pg, active, o.a);
      if (pics) {
        return Press(
          onTap: tap,
          label: '${app.pap.pic(o.a, app.pap.scene(o.z))}${no != null ? ', $no' : ''}',
          scale: .96,
          child: AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                color: no != null ? th.acc.withValues(alpha: .08) : p.cardC,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: no != null ? th.acc.withValues(alpha: .6) : p.line),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: SceneImg(o.z, fill: true),
                    ),
                  ),
                  Positioned(
                    left: 6,
                    top: 6,
                    child: Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: p.sunk, shape: BoxShape.circle),
                      child: Text(
                        o.a,
                        style: F.s(13, w: FontWeight.w800, c: p.fg),
                      ),
                    ),
                  ),
                  if (no != null)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: th.acc, borderRadius: BorderRadius.circular(999)),
                        child: Text(
                          '$no',
                          style: F.s(12, w: FontWeight.w800, c: Pal.on(th.acc), feat: F.tab),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Press(
          onTap: tap,
          label: '${o.a}. ${o.z}${no != null ? ', $no' : ''}',
          scale: .98,
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
            decoration: BoxDecoration(
              color: no != null ? th.acc.withValues(alpha: .08) : p.cardC,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: no != null ? th.acc.withValues(alpha: .6) : p.line),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: Text(
                    o.a,
                    style: F.s(14, w: FontWeight.w800, c: p.soft),
                  ),
                ),
                Expanded(child: ZhText(o.z, size: 16.5, py: o.p)),
                if (no != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: th.acc, borderRadius: BorderRadius.circular(999)),
                    child: Text(
                      '$no',
                      style: F.s(12, w: FontWeight.w800, c: Pal.on(th.acc), feat: F.tab),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    Widget grid(List<Widget> items, {int narrow = 2, int wide = 3}) => LayoutBuilder(
      builder: (c, k) {
        // six in a row only where each stays large enough to read
        final cols = k.maxWidth < 520 ? narrow : (wide > 3 && k.maxWidth < 600 ? 3 : wide);
        final w = (k.maxWidth - (cols - 1) * 10) / cols;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [for (final x in items) SizedBox(width: w, child: x)],
        );
      },
    );

    if (u.k == 'ins') {
      // the gaps are answered in the text itself; a strip over the sentences shows all five at once
      final gaps = _gapsOf(pg);
      Widget cell(int i) {
        final no = pg.qi[i] + 1;
        final got = r.ans[pg.key(pg.qi[i])];
        final on = i == active;
        return Expanded(
          child: Press(
            onTap: () => _toGap(pg, i),
            selected: on,
            label: '${app.pap.gap(no)}, ${got != null ? app.pap.slot(got) : app.pap.empty}',
            scale: .95,
            child: Container(
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: got != null ? th.acc : (on ? th.acc.withValues(alpha: .10) : p.cardC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: on || got != null ? th.acc : p.line, width: on ? 2 : 1),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$no', style: F.s(14, w: FontWeight.w700, c: got != null ? Pal.on(th.acc) : p.soft, feat: F.tab)),
                    if (got != null) ...[const SizedBox(width: 5), Text(got, style: F.s(17, w: FontWeight.w800, c: Pal.on(th.acc)))],
                    star(i),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      return (
        top: [gaps],
        bottom: [
          Text(app.pap.insHow, style: F.s(14, c: p.soft, h: 1.3)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < pg.n; i++) ...[if (i > 0) const SizedBox(width: 6), cell(i)],
            ],
          ),
          const SizedBox(height: 10),
          for (final o in opts) opt(o),
        ],
      );
    }

    return (
      top: [
        if (u.k == 'form') ...[PaperDoc(u), const SizedBox(height: 12)]
        // a BCT passage's paragraphs are split by "/" (HSK texts have none)
        else if (u.text.isNotEmpty) ...[ZhText(u.tp.isEmpty ? u.text.replaceAll('/', '\n') : u.text, size: 18, py: u.tp), const SizedBox(height: 12)],
        Text(u.k == 'po' ? t.ppTextOrder : t.ppPick, style: F.s(13, c: p.soft)),
        const SizedBox(height: 10),
        if (listen) grid([for (var i = 0; i < pg.n; i++) chip(i)], wide: 2) else for (var i = 0; i < pg.n; i++) row(i),
      ],
      bottom: [
        // three in a row: all six pictures are seen without scrolling
        if (pics) grid([for (final o in opts) opt(o)], narrow: 3, wide: math.min(6, opts.length)) else for (final o in opts) opt(o),
      ],
    );
  }

  /// a passage with its gaps in place: a gap shows its number, then the letter given to it; a tap chooses it
  Widget _gapsOf(PPage pg) {
    final th = Th.of(context);
    final p = th.p;
    final r = run!;
    final z = pg.u.text.replaceAll('/', '\n');
    final out = <InlineSpan>[];
    var from = 0;
    for (final m in RegExp(r'（(\d)）').allMatches(z)) {
      final no = int.parse(m.group(1)!);
      final i = pg.qi.indexOf(no - 1);
      if (i < 0) continue;
      final key = pg.key(pg.qi[i]);
      final got = r.ans[key];
      final on = i == active;
      out
        ..add(TextSpan(text: z.substring(from, m.start)))
        ..add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Press(
              key: _rowKey(key),
              onTap: () => setState(() => active = i),
              selected: on,
              label: '${app.pap.gap(no)}, ${got != null ? app.pap.slot(got) : app.pap.empty}',
              scale: .95,
              child: Container(
                constraints: const BoxConstraints(minWidth: 58),
                margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: got != null ? th.acc : (on ? th.acc.withValues(alpha: .10) : p.cardC),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: on || got != null ? th.acc : p.mute, width: on ? 2 : 1.2),
                ),
                child: Text(
                  got == null ? '$no' : '$no $got',
                  textAlign: TextAlign.center,
                  style: F.s(15, w: FontWeight.w800, c: got != null ? Pal.on(th.acc) : (on ? th.acc : p.soft), h: 1.2, feat: F.tab),
                ),
              ),
            ),
          ),
        );
      from = m.end;
    }
    out.add(TextSpan(text: z.substring(from)));
    return Text.rich(TextSpan(children: out), locale: const Locale('zh', 'CN'), style: F.s(18, family: F.hz, c: p.fg, h: 1.65));
  }

  /// chooses a gap from the strip and brings its place in the text into view
  void _toGap(PPage pg, int i) {
    setState(() => active = i);
    final c = _rowKey(pg.key(pg.qi[i])).currentContext;
    if (c != null) Scrollable.ensureVisible(c, alignment: .4, duration: motion(c, MD.base), curve: Curves.easeOutCubic);
  }

  /// BCT（A） listening 1: a picture and a heard word each; √ when they match, × when not
  List<Widget> _tfItems(BuildContext context, PPage pg) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final r = run!;
    final u = pg.u;
    Widget mark(int i, String v, String label) {
      final got = r.ans[pg.key(pg.qi[i])];
      final on = got == v;
      return Press(
        onTap: () => _answer(pg, i, v),
        selected: on,
        label: '${pg.first + i}, $label',
        scale: .94,
        child: Container(
          width: 56,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? p.pick : p.cardC,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: on ? p.pick : p.line, width: on ? 1.6 : 1),
          ),
          child: Text(
            v,
            style: F.s(22, w: FontWeight.w800, c: on ? p.onPick : p.fg),
          ),
        ),
      );
    }

    Widget item(int i) {
      final q = u.qs[pg.qi[i]];
      final speaking = playing == i;
      final flag = r.flags.contains(pg.key(pg.qi[i]));
      // (not a button to TalkBack: it would hide the two answers inside it)
      return GestureDetector(
        excludeFromSemantics: true,
        onTap: () => setState(() => active = i),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          decoration: BoxDecoration(
            color: speaking ? th.acc.withValues(alpha: .10) : p.cardC,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: speaking || active == i ? th.acc : p.line, width: active == i ? 1.6 : 1),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${pg.first + i}',
                          style: F.s(15, w: FontWeight.w800, c: speaking ? th.acc : p.soft, feat: F.tab),
                        ),
                        if (flag) ...[const SizedBox(width: 3), Icon2(I.star, size: 12, color: th.acc, width: 2.4)],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Icon2(I.speaker, size: 15, color: speaking ? th.acc : p.mute, width: 2),
                  ],
                ),
              ),
              Expanded(
                child: SizedBox(height: 104, child: SceneImg(q.img, say: true)),
              ),
              const SizedBox(width: 10),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [mark(i, '√', t.ppTrue), const SizedBox(height: 8), mark(i, '×', t.ppFalse)],
              ),
            ],
          ),
        ),
      );
    }

    return [
      Text(t.ppTfHow, style: F.s(13, c: p.soft)),
      const SizedBox(height: 10),
      LayoutBuilder(
        builder: (c, k) {
          final cols = k.maxWidth >= 560 ? 2 : 1;
          final w = (k.maxWidth - (cols - 1) * 10) / cols;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [for (var i = 0; i < pg.n; i++) SizedBox(width: w, child: item(i))],
          );
        },
      ),
    ];
  }

  /// BCT（B） reading 3: four texts A–D above; under them each statement takes a text (a text may come back)
  ({List<Widget> top, List<Widget> bottom}) _matchParts(BuildContext context, PPage pg) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final r = run!;
    final u = pg.u;
    Widget text(POpt o) => Paper(
      radius: 18,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: th.acc.withValues(alpha: .14), shape: BoxShape.circle),
            child: Text(
              o.a,
              style: F.s(13.5, w: FontWeight.w800, c: th.acc),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: ZhText(o.z, size: 16.5)),
        ],
      ),
    );
    Widget letters(int i) {
      final got = r.ans[pg.key(pg.qi[i])];
      return Row(
        children: [
          for (final (k, o) in u.opt.indexed) ...[
            if (k > 0) const SizedBox(width: 8),
            Expanded(
              child: Press(
                onTap: () => _answer(pg, i, o.a),
                selected: got == o.a,
                label: '${pg.first + i}, ${o.a}',
                scale: .95,
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: got == o.a ? th.acc : p.cardC,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: got == o.a ? th.acc : p.line),
                  ),
                  child: Text(
                    o.a,
                    style: F.s(17, w: FontWeight.w800, c: got == o.a ? Pal.on(th.acc) : p.fg),
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    }

    return (
      top: [
        if (u.ask.isNotEmpty) ...[ZhText(u.ask, size: 16.5), const SizedBox(height: 10)],
        for (final o in u.opt) ...[text(o), const SizedBox(height: 8)],
      ],
      bottom: [
        Text(t.ppMtHow, style: F.s(13, c: p.soft)),
        const SizedBox(height: 10),
        for (var i = 0; i < pg.n; i++) ...[
          _qHead(context, pg, i, ask: u.qs[pg.qi[i]].z),
          letters(i),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  TextEditingController _ctl(String key) => _inputs.putIfAbsent(key, () => TextEditingController(text: run!.ans[key] ?? ''));

  Widget _pyItem(BuildContext context, PPage pg, int i) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final q = pg.u.qs[pg.qi[i]];
    final key = pg.key(pg.qi[i]);
    final parts = q.z.split('{}');
    final got = run!.ans[key] ?? '';
    final zs = F.s(19, family: F.hz, c: p.fg, h: 1.9);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Paper(
        radius: 18,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _qHead(context, pg, i),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: parts.first),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.bottom,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            q.py,
                            style: F.s(13, w: FontWeight.w600, c: th.acc),
                          ),
                          Container(
                            width: 14.0 + 22.0 * (got.runes.isEmpty ? 1 : got.runes.length),
                            height: 34,
                            decoration: BoxDecoration(
                              border: Border.all(color: th.acc, width: 1.4),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                got,
                                maxLines: 1,
                                style: F.s(19, family: F.hz, c: p.fg, h: 1.1),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  TextSpan(text: parts.length > 1 ? parts[1] : ''),
                ],
              ),
              style: zs,
            ),
            const SizedBox(height: 10),
            Glass(
              inner: true,
              radius: 14,
              child: _typed(
                i,
                TextField(
                  controller: _ctl(key),
                  scrollPadding: _pad(context, pg),
                  onChanged: (v) => _write(key, v),
                  style: F.s(18, family: F.hz, c: p.fg),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: t.hzPh,
                    hintStyle: F.s(15, c: p.mute),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// put the pieces in order: tap a piece to add it to the sentence, tap it in the sentence to take it back
  Widget _ordItem(BuildContext context, PPage pg, int i) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final q = pg.u.qs[pg.qi[i]];
    final key = pg.key(pg.qi[i]);
    final pieces = [
      for (final x in q.z.split('·'))
        if (x.trim().isNotEmpty) x.trim(),
    ];
    final chosen = run!.ord.putIfAbsent(key, () => [])..removeWhere((k) => k >= pieces.length);
    void put() {
      final v = chosen.map((k) => pieces[k]).join();
      run!.ans[key] = chosen.length == pieces.length ? '$v。' : v;
      active = i;
      setState(() {});
      _keepLater();
    }

    Widget chip(String s, {required bool on, required VoidCallback onTap}) => Press(
      onTap: onTap,
      label: s,
      scale: .95,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: on ? th.acc.withValues(alpha: .14) : p.cardC,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: on ? th.acc : p.line, width: on ? 1.5 : 1),
        ),
        child: Text(
          s,
          style: F.s(18, family: F.hz, c: p.fg, h: 1.2),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Paper(
        radius: 18,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _qHead(context, pg, i),
            // the sentence so far
            Container(
              constraints: const BoxConstraints(minHeight: 52),
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: chosen.isEmpty ? p.line : th.acc, width: 1.2),
              ),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final k in chosen)
                    chip(
                      pieces[k],
                      on: true,
                      onTap: () {
                        chosen.remove(k);
                        Hx.tap();
                        put();
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var k = 0; k < pieces.length; k++)
                  if (!chosen.contains(k))
                    chip(
                      pieces[k],
                      on: false,
                      onTap: () {
                        chosen.add(k);
                        Hx.tap();
                        put();
                      },
                    ),
              ],
            ),
            if (i == 0) ...[const SizedBox(height: 8), Text(t.ppOrdHint, style: F.s(12.5, c: p.soft))],
          ],
        ),
      ),
    );
  }

  /// an essay: the task, the words to use (ticked once used), the count against the least length
  Widget _esItem(BuildContext context, PPage pg) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final u = pg.u;
    final key = pg.key(0);
    final got = run!.ans[key] ?? '';
    final n = got.runes.map(String.fromCharCode).where(isHan).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _qHead(context, pg, 0, ask: u.ask),
        // BCT（B）: the chart or the letter the task is about
        if (u.chart != null || u.text.isNotEmpty) ...[PaperDoc(u), const SizedBox(height: 12)],
        if (u.img.isNotEmpty)
          Container(
            height: 180,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: p.cardC,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.line),
            ),
            padding: const EdgeInsets.all(8),
            child: SceneImg(u.img.first.z, say: true),
          ),
        if (u.words.isNotEmpty) ...[
        Text(
          t.ppEsWords,
          style: F.s(13, w: FontWeight.w700, c: p.soft),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final w in u.words)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: got.contains(w) ? p.good.withValues(alpha: .14) : p.cardC,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: got.contains(w) ? p.good : p.line),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (got.contains(w)) ...[Icon2(I.check, size: 14, color: p.good, width: 2.4), const SizedBox(width: 4)],
                    Text(
                      w,
                      style: F.s(17, family: F.hz, w: FontWeight.w600, c: p.fg),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ],
        Glass(
          inner: true,
          radius: 18,
          child: TextField(
            controller: _ctl(key),
            scrollPadding: _pad(context, pg),
            onChanged: (v) => _write(key, v),
            minLines: 7,
            maxLines: 16,
            style: F.s(17, family: F.hz, c: p.fg, h: 1.6),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: t.ppEsPh,
              hintStyle: F.s(15, c: p.mute),
              contentPadding: const EdgeInsets.all(14),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            t.ppEsCount(n, u.min),
            style: F.s(13, w: FontWeight.w700, c: n >= u.min ? p.good : p.soft, feat: F.tab),
          ),
        ),
      ],
    );
  }

  Widget _mkItem(BuildContext context, PPage pg) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final u = pg.u;
    final key = pg.key(0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _qHead(context, pg, 0),
        if (u.img.isNotEmpty)
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: p.cardC,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.line),
            ),
            padding: const EdgeInsets.all(8),
            child: SceneImg(u.img.first.z, say: true),
          ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            u.word,
            style: F.s(26, family: F.hz, w: FontWeight.w700, c: th.acc),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          t.ppMkHint(mkMinChars(L)),
          textAlign: TextAlign.center,
          style: F.s(13, c: p.soft),
        ),
        const SizedBox(height: 10),
        Glass(
          inner: true,
          radius: 18,
          child: TextField(
            controller: _ctl(key),
            scrollPadding: _pad(context, pg),
            onChanged: (v) => _write(key, v),
            minLines: 3,
            maxLines: 5,
            style: F.s(18, family: F.hz, c: p.fg, h: 1.5),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: t.ppMkPh,
              hintStyle: F.s(15, c: p.mute),
              contentPadding: const EdgeInsets.all(14),
            ),
          ),
        ),
      ],
    );
  }
}

