/// BCT study (v1.12): the business words as a path like HSK's: the list, cards and a quiz, for BCT A or B.
/// Extra practice only: progress is kept in `xc_bct` (app/bct_prog.dart) and never changes the realm or the plan.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/bct_engine.dart';
import '../app/laoshi_coach.dart' show CoachCase, CoachResult, LaoshiCoach;
import '../app/laoshi_coach_i18n.dart' show CoachCopy;
import '../app/lesson.dart' show LessonMarks, LessonNav, ReviewQueue;
import '../app/speech.dart' show SpeakResult;
import '../app/syllabus.dart' show SyllabusEngine;
import '../data/bct.dart';
import '../data/pinyin.dart';
import '../i18n/l10.dart';
import 'bct_stats.dart';
import 'bct_tower.dart';
import 'bct_words.dart';
import 'focus.dart';
import 'glass.dart';
import 'huhu_tour_overlay.dart';
import 'live.dart';
import 'kit.dart';
import 'laoshi.dart';
import 'motion.dart' show fadeThrough, throughIn, throughOut, topStack;
import 'home14.dart' show GoBtnFlat, HomeTop14, LowPanes, MapCard, WordsRow;
import 'lesson.dart' show lessonChapter;
import 'lesson/chapter_sheet.dart' show lessonCta;
import 'lesson/common.dart' show lessonCanHear, lessonCanShowItem, lessonCanTalk;
import 'icons.dart';
import 'answer_room.dart' show FillPage;
import 'run_view.dart' show CardAnswers, CardCheck, CardFlip, CardPage, CardSwipe, OopsBtn, OptBtn, askStyle, qtIcon;
import 'sky.dart' show sky;
import 'splash.dart';
import 'stage.dart' show NoPager, ZoomSwap;
import 'theme.dart';
import 'widgets.dart';
import 'word_ui.dart';
import 'write_sheet.dart' show WriteBtn;

@visibleForTesting
int? bctStudySeed;

class BctStudyScreen extends StatefulWidget {
  const BctStudyScreen({super.key});
  @override
  State<BctStudyScreen> createState() => _BctStudyState();
}

class _BctStudyState extends State<BctStudyScreen> {
  final _scroll = ScrollController();
  int _top = app.scrollTop;
  String mode = 'home'; // home | cards | quiz | done
  List<BctW> deck = [];
  int i = 0, right = 0, combo = 0;
  BctCardCheck? _cardCheck;
  String? _cardResult;
  bool _cardHeard = false;
  List<num>? _cardPrevProg;
  final Set<String> _requeued = {};
  List<BctQuizItem> qs = [];
  String kind = 'cards';
  BctQuizKind? _quizKind;
  final _rnd = math.Random(bctStudySeed);
  Timer? _listenAuto;

  /// how each card or question of the round went, in order
  final List<bool> _marks = [];

  /// the finger stopped the way on after a right answer
  bool _held = false;
  bool _leave = false;

  /// a round Laoshi asked for: its finding, when it began, each word's first answer, what came of it
  CoachCase? _coach;
  int _coachAt = 0;
  final Map<String, bool> _coachAns = {};
  CoachResult? _coachRes;

  @override
  void initState() {
    super.initState();
    app.backHook = _back;
    if (app.lm.bct == null) {
      app.ensureBct().then((_) {
        if (mounted) setState(() {});
      });
    }
    // a new rank is told once (the first time only the rank is noted)
    final r = app.bctInfo.rank, seen = app.note['bctr'];
    if (seen is! num || seen != r) {
      app.note['bctr'] = r;
      app.saveNote();
      if (seen is num && r > seen) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => app.toast(app.t.brUp(rankMeaning(r)), 3200),
        );
      }
    }
  }

  @override
  void dispose() {
    _listenAuto?.cancel();
    dropLive('home');
    app.stopSpeaking();
    _scroll.dispose();
    if (app.backHook == _back) app.backHook = null;
    super.dispose();
  }

  String _beforeWords = 'home';

  void _openWords() {
    _beforeWords = mode;
    setState(() => mode = 'words');
  }

  bool _back() {
    _listenAuto?.cancel();
    if (mode == 'words') {
      setState(() => mode = _beforeWords);
      return true;
    }
    final left = mode == 'cards' ? deck.length - _marks.length : (mode == 'quiz' ? qs.length - _marks.length : 0);
    if (_marks.isNotEmpty && left > 0 && !_leave) {
      askLeave(context, left, () {
        if (!mounted) return;
        _leave = true;
        _back();
        _leave = false;
      });
      return true;
    }
    if (mode != 'home') {
      setState(() => mode = 'home');
      return true;
    }
    return false;
  }

  String _m(BctW w) => BctEngine.meaningOf(w, app.lang);
  String _id(BctW w) => w.h;
  List<BctW> get _words => app.lm.bct?.wordsOf(app.bctBook) ?? const [];

  void _prefetchBct() {
    if (!app.ttsOK) return;
    final clips = <({String text, String? pinyin})>[];
    if (mode == 'cards' && deck.isNotEmpty) {
      final end = math.min(deck.length, i + 3);
      for (var j = i; j < end && clips.length < 4; j++) {
        final w = deck[j];
        clips.add((text: w.h, pinyin: w.p));
        if (j == i && w.z != null && w.z!.isNotEmpty) {
          clips.add((text: w.z!, pinyin: null));
        }
      }
    } else if (mode == 'quiz' && qs.isNotEmpty) {
      final end = math.min(qs.length, i + 3);
      for (var j = i; j < end && clips.length < 4; j++) {
        final w = qs[j].w;
        clips.add((text: w.h, pinyin: w.p));
      }
    }
    if (clips.isNotEmpty) app.prefetchSpeech(clips);
  }

  void _recordCombo(bool ok) {
    _marks.add(ok);
    if (ok) {
      combo++;
      final milestone = combo >= 3 && (combo == 3 || combo == 5 || combo % 5 == 0);
      app.playSfx(milestone ? 'combo' : 'ok');
    } else {
      combo = 0;
    }
  }

  void _fresh() {
    _marks.clear();
    _held = false;
    _coach = null;
    _coachRes = null;
  }

  /// the day's words: what is due in the whole book, the new ones from the open module; a third of the round is new
  /// while both wait, so neither shuts the other out
  static const _dayRound = 12;
  ({int due, int fresh}) _dayWords() {
    final core = SyllabusEngine.activeSnapshot(app).bctModule?.core ?? _words;
    final due = _words.where((w) => app.bprog.due(w.h)).length;
    final unseen = core.where((w) => !app.bprog.seen(w.h)).length;
    return (due: due, fresh: math.min(unseen, math.max(4, _dayRound - due)));
  }

  void _startDay() {
    final n = _dayWords();
    if (n.due + n.fresh == 0) return _startCards();
    final core = SyllabusEngine.activeSnapshot(app).bctModule?.core ?? _words;
    final due = BctEngine.reviewDeck(_words, app.bprog, limit: _dayRound - n.fresh);
    final fresh = core.where((w) => !app.bprog.seen(w.h)).take(n.fresh);
    _openCards([...due, ...fresh]..shuffle(_rnd), 'day');
  }

  /// Laoshi's round: the pairs that get mixed up, each word with the other among its choices, then a few due words
  void _startCoach(CoachCase c) {
    final by = app.lm.bct?.wordByHanzi ?? const <String, BctW>{};
    final kind0 = c.cause.sound
        ? (c.way == 0 && app.ttsOK ? BctQuizKind.listen : BctQuizKind.tone)
        : (c.way == 0 ? BctQuizKind.meaning : BctQuizKind.recall);
    final out = <BctQuizItem>[];
    final used = <String>{};
    BctQuizItem? ask(BctW w, BctQuizKind k, [BctW? must]) =>
        BctEngine.buildQuestion(word: w, kind: k, pool: _words, lang: app.lang, rnd: _rnd, must: must);
    for (final p in c.pairs) {
      for (final (x, y) in [(p.a, p.b), (p.b, p.a)]) {
        final w = by[x.h];
        if (w == null || !used.add(w.h)) continue;
        final q = ask(w, kind0, by[y.h]);
        if (q != null) out.add(q);
      }
    }
    final more = BctEngine.reviewDeck(_words, app.bprog).where((w) => !used.contains(w.h)).take(4);
    for (final w in more) {
      final q = ask(w, BctQuizKind.meaning);
      if (q != null) out.add(q);
    }
    if (out.isEmpty) return;
    BctGain.mark();
    _fresh();
    _coach = c;
    _coachAt = app.lm.now();
    _coachAns.clear();
    qs = out..shuffle(_rnd);
    i = 0;
    right = 0;
    combo = 0;
    kind = 'coach';
    setState(() => mode = 'quiz');
    _prefetchBct();
    _scheduleQuizListen();
  }

  /// the kind of question weak in the simulations, on words already met
  void _startWeak(String q) {
    final want = switch (q) {
      'l' => BctQuizKind.listen,
      'c' || 't' => BctQuizKind.sentence,
      'f' => BctQuizKind.recall,
      _ => BctQuizKind.meaning,
    };
    final met = LaoshiCoach.bctMet(app);
    final can = met.where((w) => BctEngine.supports(w, want, app.lang)).length >= 4;
    BctGain.mark();
    _fresh();
    qs = BctEngine.buildQuiz(
      words: met,
      modes: [can ? want : BctQuizKind.meaning],
      prog: app.bprog,
      lang: app.lang,
      rnd: _rnd,
      count: 10,
    );
    i = 0;
    right = 0;
    combo = 0;
    kind = 'weak';
    setState(() => mode = qs.isEmpty ? 'home' : 'quiz');
    _prefetchBct();
    _scheduleQuizListen();
  }

  void _startCards() =>
      _openCards(BctEngine.pickDeck(_words, app.bprog, _rnd, count: 12), 'cards');

  void _startReview() =>
      _openCards(BctEngine.reviewDeck(_words, app.bprog), 'review');

  void _openCards(List<BctW> words, String type) {
    BctGain.mark();
    _fresh();
    deck = words;
    i = 0;
    right = 0;
    combo = 0;
    _resetCard();
    _requeued.clear();
    kind = type;
    setState(() => mode = deck.isEmpty ? 'home' : 'cards');
    _prefetchBct();
  }

  List<BctQuizKind> get _available => [
    BctQuizKind.meaning,
    BctQuizKind.recall,
    if (app.ttsOK) BctQuizKind.listen,
    if (_words.any((w) => BctEngine.supports(w, BctQuizKind.tone, app.lang)))
      BctQuizKind.tone,
    if (_words.any((w) => BctEngine.supports(w, BctQuizKind.sentence, app.lang)))
      BctQuizKind.sentence,
    if (app.canListen) BctQuizKind.speak,
  ];

  void _scheduleQuizListen() {
    _listenAuto?.cancel();
    if (mode != 'quiz' || i >= qs.length || !app.ttsOK) return;
    final q = qs[i];
    if (q.kind == BctQuizKind.listen && q.pick == null) {
      _listenAuto = Timer(const Duration(milliseconds: 250), () {
        if (mounted && mode == 'quiz' && i < qs.length && qs[i] == q && q.pick == null) {
          speak(q.w.h, pinyin: q.w.p);
        }
      });
    }
  }

  void _startQuiz() {
    BctGain.mark();
    _fresh();
    final available = _available;
    final selected = _quizKind;
    final modes = selected != null && available.contains(selected)
        ? [selected]
        : available;
    qs = BctEngine.buildQuiz(
      words: _words,
      modes: modes,
      prog: app.bprog,
      lang: app.lang,
      rnd: _rnd,
      count: 10,
    );
    i = 0;
    right = 0;
    combo = 0;
    kind = 'quiz';
    setState(() => mode = qs.isEmpty ? 'home' : 'quiz');
    _prefetchBct();
    _scheduleQuizListen();
  }

  String _label(BctQuizKind? kind) => switch (kind) {
    null => app.t.bsMixed,
    BctQuizKind.meaning => app.t.tMean,
    BctQuizKind.recall => app.t.tHz,
    BctQuizKind.listen => app.t.tListen,
    BctQuizKind.tone => app.t.tTone,
    BctQuizKind.sentence => app.t.tCloze,
    BctQuizKind.speak => app.t.tSpeak,
  };

  String _icon(BctQuizKind? kind) => switch (kind) {
    BctQuizKind.recall => 'f',
    BctQuizKind.listen => 'l',
    BctQuizKind.tone => 's',
    BctQuizKind.sentence => 'c',
    BctQuizKind.speak => 'u',
    _ => 'm',
  };

  Future<void> _pickQuiz() async {
    final th = Th.of(context);
      app.menuOpen = true;
      app.changed();
      try {
        final result = await openMenu<(BctQuizKind?,)>(
          context,
          (menu) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final type in [null, ..._available])
                  Press(
                    label: _label(type),
                    selected: type == _quizKind,
                    scale: .97,
                    onTap: () => Navigator.pop(menu, (type,)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        color: type == _quizKind ? Th.of(menu).acc.withValues(alpha: .14) : null,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 34,
                            child: Center(
                              child: qtIcon(
                                _icon(type),
                                type == _quizKind ? Th.of(menu).acc : th.p.fg,
                                size: 22,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _label(type),
                              style: F.s(14.5, w: type == _quizKind ? FontWeight.w800 : FontWeight.w600, c: th.p.fg),
                            ),
                          ),
                          if (type == _quizKind) Icon2(I.check, size: 16, color: Th.of(menu).acc),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
        if (mounted && result != null && result.$1 != _quizKind) {
          _quizKind = result.$1;
          _startQuiz();
        }
      } finally {
        app.menuOpen = false;
        app.changed();
      }
  }

  void _resetCard() {
    _cardCheck = null;
    _cardResult = null;
    _cardHeard = false;
    _cardPrevProg = null;
  }

  void _claimCard(BctW word) {
    final seen = app.bprog.seen(_id(word));
    if (_rnd.nextDouble() < (seen ? .35 : .65)) {
      final check = BctEngine.buildCardCheck(
        word: word,
        pool: _words,
        lang: app.lang,
        heard: _cardHeard,
        rnd: _rnd,
      );
      if (check != null) {
        setState(() => _cardCheck = check);
        return;
      }
    }
    _cardAnswer('trust');
  }

  void _cardAnswer(String result, [int? pick]) {
    if (_cardResult != null) return;
    final word = deck[i];
    final id = _id(word);
    final check = _cardCheck;
    if (check != null && pick != null) {
      app.bprog.note(
        id,
        _icon(check.kind),
        pick == check.ans,
        pick != check.ans && pick < check.words.length ? check.words[pick].h : null,
      );
    }
    final ok = result == 'ok' || result == 'trust';
    _cardPrevProg = app.bprog.j[id] == null ? null : List<num>.of(app.bprog.j[id]!);
    app.bprog.answer(id, ok, verified: result != 'trust');
    app.runner.studied();
    _recordCombo(ok);
    setState(() {
      _cardResult = result;
      if (ok) {
        right++;
      } else if (_requeued.add(id)) {
        deck.insert(math.min(i + 5, deck.length), word);
      }
    });
  }

  void _cardOops() {
    if (_cardResult != 'trust') return;
    final word = deck[i];
    final id = _id(word);
    app.bprog.undoToMiss(id, _cardPrevProg);
    app.runner.studied();
    combo = 0;
    if (_marks.isNotEmpty) _marks.last = false;
    setState(() {
      _cardResult = 'over';
      if (right > 0) right--;
      if (_requeued.add(id)) {
        deck.insert(math.min(i + 5, deck.length), word);
      }
    });
  }

  void _cardNext() {
    final finished = i + 1 >= deck.length;
    setState(() {
      if (finished) {
        mode = 'done';
      } else {
        i++;
        _resetCard();
      }
    });
    if (finished) {
      app.playSfx('done');
    } else {
      _prefetchBct();
    }
  }

  void _quizPick(int k) {
    final q = qs[i];
    if (q.pick != null) return;
    final ok = k == q.ans;
    app.bprog.answer(_id(q.w), ok);
    app.bprog.note(_id(q.w), _icon(q.kind), ok, ok || k >= q.words.length ? null : q.words[k].h);
    if (_coach != null) _coachAns.putIfAbsent(_id(q.w), () => ok);
    app.runner.studied();
    _recordCombo(ok);
    if (ok) right++;
    _held = false;
    setState(() => q.pick = k);
  }

  void _quizSpoken(SpeakResult r) {
    final q = qs[i];
    if (q.pick != null) return;
    final ok = r.all || speakScore(r, q.w.h) >= 75;
    app.bprog.answer(_id(q.w), ok);
    app.runner.studied();
    _recordCombo(ok);
    if (ok) right++;
    setState(() => q.pick = ok ? 0 : -1);
  }

  void _quizNext() {
    if (i + 1 >= qs.length) {
      final c = _coach;
      if (c != null) _coachRes = LaoshiCoach.finishBct(app, c, _coachAns, _coachAt);
      if (kind == 'weak') LaoshiCoach.bctWeakDone(app, _marks.where((x) => x).length, _marks.length);
      setState(() => mode = 'done');
      app.playSfx('done');
    } else {
      setState(() => i++);
      _prefetchBct();
      _scheduleQuizListen();
    }
  }

  Widget _toneHz(BctW w, Pal p, {required double size}) {
    final syls = BctEngine.splitSyllables(w);
    final chars = w.h.runes.map(String.fromCharCode).toList();
    if (syls.length != chars.length) {
      return Text(
        w.h,
        locale: const Locale('zh', 'CN'),
        style: F.s(size, family: F.hz, w: FontWeight.w900, c: p.fg, h: 1.05),
      );
    }
    return Text.rich(
      TextSpan(
        children: [
          for (var k = 0; k < chars.length; k++)
            TextSpan(text: chars[k], style: TextStyle(color: p.t(tone(syls[k])))),
        ],
      ),
      locale: const Locale('zh', 'CN'),
      style: F.s(size, family: F.hz, w: FontWeight.w900, h: 1.05),
    );
  }

  Widget _tonePy(BctW w, Pal p, {double size = 16}) {
    final syls = BctEngine.splitSyllables(w);
    if (syls.isEmpty) {
      return Text(w.p, style: F.s(size, w: FontWeight.w700, c: p.soft));
    }
    return Text.rich(
      TextSpan(
        children: [
          for (var k = 0; k < syls.length; k++) ...[
            if (k > 0) const TextSpan(text: ' '),
            TextSpan(text: syls[k], style: TextStyle(color: p.t(tone(syls[k])))),
          ],
        ],
      ),
      style: F.s(size, w: FontWeight.w700),
    );
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final t = app.t;
    // only while it is the open screen: a build during a page move must not take the back button from the page that
    // is opening (Josh: back from Bicara BCT A/B landed on Home)
    if (app.screen == 'home') app.backHook = _back;
    // 商海 asked to practise one building: cards on its words
    final topic = app.bctPendingTopic;
    if (topic != null) {
      app.bctPendingTopic = null;
      final words = _words.where((w) => w.s == topic).toList();
      if (words.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _openCards(BctEngine.pickDeck(words, app.bprog, _rnd, count: 12), 'cards');
        });
      }
    }
    // the syllabus asked for one module's core words
    final pick = app.bctPendingWords;
    if (pick != null) {
      app.bctPendingWords = null;
      final want = pick.toSet();
      final words = _words.where((w) => want.contains(w.h)).toList();
      if (words.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _openCards(BctEngine.pickDeck(words, app.bprog, _rnd, count: 12), 'cards');
        });
      }
    }
    final found = app.bctPendingCoach;
    if (found != null && app.lm.bct != null) {
      app.bctPendingCoach = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _startCoach(found);
      });
    }
    // Laoshi asked for the kind of question that is weak in the simulations
    final weak = app.bctPendingWeak;
    if (weak != null && app.lm.bct != null) {
      app.bctPendingWeak = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _startWeak(weak);
      });
    }
    // the trade abacus asked for one kind of practice
    final act = app.bctPendingAct;
    if (act != null) {
      app.bctPendingAct = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        switch (act) {
          case 'review':
            final now = app.lm.now();
            _words.any((w) => (app.bprog.reviewAt(w.h) ?? double.infinity) <= now) ? _startReview() : _startCards();
          case 'quiz':
            _startQuiz();
          default:
            _startCards();
        }
      });
    }
    if (_top != app.scrollTop) {
      _top = app.scrollTop;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          scrollSoft(_scroll, 0, motion(context, MD.step), curve: Curves.easeOutCubic);
        }
      });
    }
    if (mode == 'words') {
      return ZoomSwap(
        name: 'words',
        child: BctWordsPage(app.bctBook, onBack: _back),
      );
    }
    final live = mode == 'cards' || mode == 'quiz';
    syncLive(this, 'home', live);
    if (live) {
      final n = mode == 'cards' ? deck.length : qs.length;
      return ZoomSwap(
        name: 'run',
        child: NoPager(
          child: LiveFrame(
            head: LiveHead(
              marks: [for (var k = 0; k < n; k++) k < _marks.length ? _marks[k] : null],
              i: i,
              title: mode == 'cards' ? t.card : t.bsBook(app.bctBook.toUpperCase()),
              onClose: _back,
              trailing: mode == 'quiz' && _coach == null
                  ? RoundBtn(icon: I.sliders, onTap: _pickQuiz, label: '${t.qTypeL}: ${_label(_quizKind)}')
                  : null,
            ),
            child: AnimatedSwitcher(
              duration: throughIn(context),
              reverseDuration: throughOut(context),
              layoutBuilder: (cur, prev) => Stack(fit: StackFit.expand, children: [...prev, ?cur]),
              transitionBuilder: fadeThrough,
              child: RepaintBoundary(
                key: ValueKey('$mode:$i:${qs.hashCode}:${deck.hashCode}'),
                child: mode == 'cards'
                    ? CardPage(child: (room) => _cards(th, room))
                    : _quiz(th),
              ),
            ),
          ),
        ),
      );
    }
    final mq0 = MediaQuery.of(context);
    _long = SyllabusEngine.activeSnapshot(app).bctModule != null || app.bctInfo.waitExam;
    _short = mq0.size.height - mq0.padding.vertical < (_long ? 856 : 790) * mq0.textScaler.scale(1).clamp(1.0, 1.15);
    final bottom = MediaQuery.paddingOf(context).bottom + 98;
    if (mode == 'home' && lowRoom(context)) {
      // the building takes what the greeting leaves over the tab bar
      final h = (LowPanes.roomOf(context) - 100).clamp(150.0, 196.0);
      return LowPanes(
        left: [const HomeTop14(short: true), Rise(1, child: BctTowerMark(height: h, small: true))],
        right: [_home(th)],
      );
    }
    Widget body = switch (mode) {
      'done' => _done(th),
      _ => _home(th),
    };
    return ZoomSwap(
      name: mode == 'home' ? 'home' : 'run',
      child: SingleChildScrollView(
        controller: _scroll,
        padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 10, 16, bottom),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (mode == 'home') ...[
                  HomeTop14(short: _short),
                  // v14: the rank tower stands where the orb stands in the HSK world, with Laoshi Huhu's sign on its roof
                  ...() {
                    final room = _short ? 0.0 : 22 + _extra(context);
                    final tight = _long && mq0.textScaler.scale(1) <= 1.25;
                    final h = _short ? (tight ? (mq0.size.height - mq0.padding.vertical - 522).clamp(150.0, 196.0) : 196.0) : math.min(BctTowerMark.full, 196 + room);
                    return [
                      SizedBox(height: _short ? 0 : math.max(0, room - (h - 196))),
                      Rise(1, child: BctTowerMark(height: h, small: _short)),
                    ];
                  }(),
                  if (!_short) const SizedBox(height: 4),
                ] else
                  Capsule(
                    title: t.bsBook(app.bctBook.toUpperCase()),
                    onBack: () {
                      _listenAuto?.cancel();
                      setState(() => mode = 'home');
                    },
                  ),
                SizedBox(height: _short && mode == 'home' ? 8 : 14),
                if (mode == 'home')
                  body
                else
                  AnimatedSwitcher(
                    duration: throughIn(context),
                    reverseDuration: throughOut(context),
                    layoutBuilder: topStack,
                    transitionBuilder: fadeThrough,
                    child: RepaintBoundary(key: ValueKey('$mode:$i:${qs.length}:${deck.length}'), child: body),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _short = false;

  /// the card has the lesson and the day's words: the building gives way so the four practices stay on the screen
  bool _long = false;

  /// a tall phone: the tower and the card come down into the free room, the painted city with them (its roofs stay
  /// behind the card, not behind the rank's name)
  double _extra(BuildContext context) {
    final mq = MediaQuery.of(context);
    final e = mq.textScaler.scale(1) > 1.2 ? 0.0 : (mq.size.height - mq.padding.vertical - (_long ? 880 : 816)).clamp(0.0, 110.0);
    final want = 90 + e;
    if (app.screen == 'home' && (sky.ex.value - want).abs() > .5) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && app.screen == 'home' && app.bctMode) sky.ex.value = want;
      });
    }
    return e;
  }

  // ------------------------------------------------------------ home
  /// v14 (prototype): the BCT home mirrors Home: the book switch, "Latihan kerja" on paper (the words waiting or new,
  /// Start, the first due words), four pastel tiles
  Widget _home(Th th) {
    final p = th.p;
    final t = app.t;
    final ws = _words;
    final now = app.lm.now();
    final rev = ws.where((w) => (app.bprog.reviewAt(w.h) ?? double.infinity) <= now).length;
    final snap = SyllabusEngine.activeSnapshot(app);
    final day = _dayWords();
    final min = math.max(1, ((day.due + day.fresh) * 7 / 60).round());
    final held = ws.where((w) => app.bprog.held(w.h)).length;
    final info = app.bctInfo;
    final acc = info.answers >= 10 ? (info.right * 100 / info.answers).round() : -1;
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    // the module's guided lesson is the button; every module done: the rank's exam, or the words alone
    final mod = snap.bctModule;
    final marks = mod == null ? 0 : LessonMarks.passedStages(app, mod.id);
    const segs = LessonMarks.stages;
    final segsDone = [for (var k = 0; k < segs; k++) if (marks & (1 << k) != 0) k].length;
    final exam = mod == null && info.waitExam;
    final words = day.due + day.fresh > 0;
    // the questions missed in the lessons, back for a round
    final rqId = ReviewQueue.nextChapter(app, talk: lessonCanTalk(), hear: lessonCanHear(), canShow: lessonCanShowItem, bct: true);
    final rqCh = rqId == null ? null : lessonChapter(app, rqId);
    final rqN = rqCh == null ? 0 : ReviewQueue.nextRound(app, talk: lessonCanTalk(), hear: lessonCanHear(), canShow: lessonCanShowItem, bct: true).$1;
    final rqText = rqCh == null ? '' : t.lsReviewLine(rqN, rqCh.titleOf(app.lang), ReviewQueue.minutes(rqN));
    final Widget line = rqCh != null
        ? Press(
            onTap: () => LessonNav.open(app, rqCh.id, review: true),
            label: rqText,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(rqText, maxLines: 2, overflow: TextOverflow.ellipsis, style: F.s(13, w: FontWeight.w700, c: th.acc)),
              ),
            ),
          )
        : Text(
            mod != null
                ? app.dna.stepOf(math.min(segsDone + 1, segs), segs)
                : app.calm.toReview(day.due),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: F.s(13, c: p.soft),
          );
    final today = HuhuTourAnchor(
      id: 'bct.hero',
      child: MapCard(
        tag: snap.levelTag,
        short: _short,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                mod == null || big ? snap.chapterTitle : '${snap.chapterTag} · ${snap.chapterTitle}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: F.s(_short || big ? 16 : 18, w: FontWeight.w800, c: p.fg, h: 1.2),
              ),
            ),
            if (mod != null && !big) ...[
              SizedBox(height: _short ? 8 : 12),
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (var k = 0; k < segs; k++) ...[
                      if (k > 0) const SizedBox(width: 6),
                      Expanded(
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: k < segsDone ? p.good : (k == segsDone ? p.gold : p.line),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (mod != null || rqCh != null || day.due > 0) ...[SizedBox(height: _short ? 6 : 10), line],
            SizedBox(height: _short ? 8 : 12),
            GoBtnFlat(
              label: mod != null
                  ? lessonCta(app, mod.id).$1
                  : exam
                  ? app.mapc.bctGate
                  : app.calm.startPractice,
              height: _short && !big ? 46 : 52,
              onTap: ws.isEmpty ? null : () => mod != null ? LessonNav.open(app, mod.id) : exam ? app.go('exam') : _startDay(),
            ),
            if (ws.isNotEmpty && (mod != null || exam)) ...[
              SizedBox(height: _short || big ? 4 : 10),
              Container(height: 1, color: p.line),
              WordsRow(
                rev: day.due,
                fresh: day.fresh,
                min: min,
                onTap: _startDay,
                doneSub: words ? null : app.mapc.wordsLater(app.bprog.reviewDays(ws.map((w) => w.h), days: 2)[1]),
              ),
            ],
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Rise(3, child: today),
        SizedBox(height: _short ? 6 : 10),
        Rise(
          4,
          child: TileGrid(
            short: _short,
            label: t.studyL,
            tiles: [
              HanTile(
                short: _short,
                han: '词',
                name: t.bctWordsT,
                sub: t.tileSolid(app.fmt(held)),
                tone: Pastel.sky,
                onTap: _openWords,
              ),
              HanTile(
                short: _short,
                han: '卡',
                name: t.card,
                sub: rev > 0 ? t.tileDue(rev) : L10.text(t.tileSub[0]),
                tone: Pastel.lav,
                onTap: _startCards,
              ),
              HanTile(
                short: _short,
                han: '问',
                name: t.quiz,
                sub: acc >= 0 ? t.tileAcc(acc) : L10.text(t.tileSub[1]),
                tone: Pastel.mint,
                onTap: _startQuiz,
              ),
              HanTile(
                short: _short,
                han: '语',
                name: t.gram,
                sub: L10.text(t.tileSub[2]),
                tone: Pastel.pea,
                onTap: () {
                  app.gramBook = 'bct';
                  app.go('grammar');
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ cards
  Widget _cards(Th th, double room) {
    final p = th.p;
    final t = app.t;
    final word = deck[i];
    final result = _cardResult;
    final check = _cardCheck;
    final message = switch (result) {
      'ok' => t.resOk,
      'over' => t.resOver,
      'no' => t.resNo,
      _ => t.resTrust,
    };
    final color = switch (result) {
      'ok' => p.good,
      'over' => p.bad,
      _ => p.soft,
    };
    final frontFace = Glass(
      solid: true,
      radius: 32,
      padding: const EdgeInsets.all(22),
      child: Stack(
        children: [
          if (!app.bprog.seen(_id(word)))
            Align(
              alignment: Alignment.topRight,
              child: Text(
                t.newWord,
                style: F.s(12.5, w: FontWeight.w800, c: th.acc),
              ),
            ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    word.h,
                    locale: const Locale('zh', 'CN'),
                    style: F.s(
                      word.h.length > 2 ? 82 : 120,
                      family: F.hz,
                      w: FontWeight.w500,
                      h: 1,
                      c: p.fg,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Spk(
                  word.h,
                  pinyin: word.p,
                  size: 46,
                  onSpoken: () => _cardHeard = true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final backFace = Glass(
      solid: true,
      radius: 32,
      padding: const EdgeInsets.all(22),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _toneHz(word, p, size: 52),
                  _tonePy(word, p, size: 20),
                  Spk(word.h, pinyin: word.p, size: 34),
                  PhraseMic(
                    target: word.h,
                    pinyin: word.p,
                    translation: _m(word),
                    sentence: false,
                    size: 34,
                  ),
                  WriteBtn(word.h, pinyin: word.p, meaning: _m(word), size: 34),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _m(word),
                style: F.s(20, w: FontWeight.w800, c: p.fg),
              ),
              if (word.z != null) ...[
                const SizedBox(height: 10),
                Divider(height: 1, color: p.line),
                const SizedBox(height: 12),
                BctExample(word, small: true),
              ],
            ],
          ),
        ),
      ),
    );
    return FillPage(
      room: room,
      top: CardSwipe(
        enabled: result == null && check == null,
        onLeft: () => _cardAnswer('no'),
        onRight: () => _claimCard(word),
        child: CardFlip(on: result != null, front: frontFace, back: backFace),
      ),
      bottom: SoftSize(
        child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (result != null) ...[
          Semantics(
            liveRegion: true,
            child: Glass(
              radius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              color: color.withValues(alpha: .10),
              child: Rich(
                message,
                style: F.s(13.5, w: FontWeight.w700, c: color),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (result == 'trust') ...[
                Expanded(
                  child: OopsBtn(onTap: _cardOops),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: GoBtn(label: t.next, wide: true, icon: I.chevRight, onTap: _cardNext),
              ),
            ],
          ),
        ] else if (check != null)
          CardCheck(
            ask: check.kind == BctQuizKind.tone ? t.chkTone : t.chkMean,
            room: room,
            opts: check.opts,
            onPick: (k) => _cardAnswer(k == check.ans ? 'ok' : 'over', k),
          )
        else ...[
          Text(
            t.fcHint,
            textAlign: TextAlign.center,
            style: F.s(15, c: p.soft, h: 1.35),
          ),
          const SizedBox(height: 10),
          CardAnswers(onDont: () => _cardAnswer('no'), onKnow: () => _claimCard(word)),
        ],
      ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------ quiz
  /// the asked word as large as the HSK quiz writes it
  double _askHz(BuildContext context, String h) =>
      math.min(112.0, math.max(56.0, MediaQuery.sizeOf(context).width * (h.length > 3 ? .15 : h.length > 2 ? .19 : .26)));

  Widget _quiz(Th th) {
    final p = th.p;
    final t = app.t;
    final q = qs[i];
    final done = q.pick != null;
    final tile =
        q.opts.length == 4 &&
        q.kind != BctQuizKind.meaning &&
        q.kind != BctQuizKind.sentence;
    Widget opt(int index) => OptBtn(
      key: ValueKey('bct-quiz-option-$index'),
      n: index + 1,
      tile: tile,
      label: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: tile ? Alignment.center : Alignment.centerLeft,
        child: Text(
          q.opts[index],
          textAlign: tile ? TextAlign.center : TextAlign.start,
          locale: q.kind == BctQuizKind.meaning || q.kind == BctQuizKind.tone
              ? null
              : const Locale('zh', 'CN'),
          style: F.s(
            tile ? 35 : 16,
            family: q.kind == BctQuizKind.meaning || q.kind == BctQuizKind.tone
                ? F.ui
                : F.hz,
            w: FontWeight.w700,
            c: p.fg,
          ),
        ),
      ),
      state: !done
          ? null
          : index == q.ans
          ? true
          : index == q.pick
          ? false
          : null,
      picked: done && index == q.pick,
      onTap: done ? null : () => _quizPick(index),
    );
    if (q.kind == BctQuizKind.speak) {
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.paddingOf(context).bottom + 24),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SpeakArea(
            key: ValueKey('bct-spk-$i-${q.w.h}'),
            target: q.w.h,
            pinyin: q.w.p,
            onResult: _quizSpoken,
            top: (c, res, busy, heard) => Glass(
              solid: true,
              radius: 32,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 196),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(t.qSpeak, textAlign: TextAlign.center, style: F.s(13, w: FontWeight.w700, c: p.mute)),
                    const SizedBox(height: 10),
                    SpokenText(q.w.h, res?.ok, size: q.w.h.length > 3 ? 38 : 48),
                    const SizedBox(height: 6),
                    _tonePy(q.w, p, size: 16),
                    const SizedBox(height: 4),
                    Text(_m(q.w), textAlign: TextAlign.center, style: F.s(15, c: p.soft)),
                    if (busy) ...[
                      const SizedBox(height: 12),
                      Text(
                        heard.isEmpty ? t.spkListening : heard,
                        textAlign: TextAlign.center,
                        style: F.s(
                          heard.isEmpty ? 15 : 20,
                          w: FontWeight.w700,
                          c: p.soft,
                          family: heard.isEmpty ? F.ui : F.zh,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            after: done
                ? MainBtn(
                    t.bsNext,
                    wide: true,
                    radius: 16,
                    big: true,
                    onTap: _quizNext,
                  )
                : null,
          ),
        ],
        ),
      );
    }
    final prompt = switch (q.kind) {
      BctQuizKind.meaning => t.bsQM,
      BctQuizKind.recall => t.bsQH,
      BctQuizKind.listen => t.listen,
      BctQuizKind.tone => t.qTone,
      BctQuizKind.sentence => t.tCloze,
      BctQuizKind.speak => t.qSpeak,
    };
    final ok = done && q.pick == q.ans;
    final auto = ok && quizAutoOn && app.quizAuto && !_held && !MediaQuery.accessibleNavigationOf(context);
    // read, not looked at: large at the left, right over the answers, like the HSK quiz
    final near = q.kind == BctQuizKind.recall || q.kind == BctQuizKind.sentence;
    final al = near ? TextAlign.start : TextAlign.center;
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    final two = done && !ok && q.pick! >= 0 ? ([q.ans, q.pick!]..sort()) : null;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (auto) setState(() => _held = true);
      },
      child: LiveFit(
        near: near,
        rows: tile ? 2 : q.opts.length,
        tile: tile,
        keep: auto,
        prompt: Column(
          crossAxisAlignment: near ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
          children: [
              Text(prompt, textAlign: al, style: F.s(16, c: p.soft)),
              SizedBox(height: near ? 6 : 12),
              if (q.kind == BctQuizKind.meaning || q.kind == BctQuizKind.tone) ...[
                if (done)
                  _toneHz(q.w, p, size: _askHz(context, q.w.h))
                else
                  Text(
                    q.w.h,
                    textAlign: TextAlign.center,
                    locale: const Locale('zh', 'CN'),
                    style: F.s(_askHz(context, q.w.h), family: F.hz, w: FontWeight.w500, c: p.fg, h: 1.15),
                  ),
                if (q.kind == BctQuizKind.meaning || done) _tonePy(q.w, p, size: 20),
                if (q.kind == BctQuizKind.meaning || done)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Spk(q.w.h, pinyin: q.w.p, size: 36),
                  ),
              ] else if (q.kind == BctQuizKind.listen)
                Spk(q.w.h, pinyin: q.w.p, size: 104)
              else ...[
                if (q.kind == BctQuizKind.sentence) ...[
                  Text(
                    q.w.z!.replaceAll(q.w.h, '＿＿'),
                    locale: const Locale('zh', 'CN'),
                    style: F.s(25, family: F.zh, w: FontWeight.w600, c: p.fg, h: 1.45),
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  _m(q.w),
                  style: q.kind == BctQuizKind.sentence
                      ? F.s(16, c: p.soft, h: 1.4)
                      : askStyle(_m(q.w), p.fg, large: large),
                ),
              ],
          ],
        ),
        answers: [
          if (tile)
            for (final (a, b) in two != null ? [(two[0], two[1])] : const [(0, 1), (2, 3)]) ...[
              if (a > 0 && two == null) const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: opt(a)),
                  const SizedBox(width: 10),
                  Expanded(child: opt(b)),
                ],
              ),
            ]
          else
            for (final (n, k) in (two ?? [for (var k = 0; k < q.opts.length; k++) k]).indexed) ...[
              if (n > 0) const SizedBox(height: 10),
              opt(k),
            ],
        ],
        foot: auto
            ? AutoNext(
                onDone: () {
                  if (mounted && mode == 'quiz' && i < qs.length && identical(qs[i], q) && app.screen == 'home') {
                    _quizNext();
                  }
                },
              )
            : (done ? _after(q, ok) : null),
      ),
    );
  }

  /// what follows an answer: the word with its sound and meaning, the pick, a sentence, Next
  Widget _after(BctQuizItem q, bool ok) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final cc = app.calm;
    final w = q.w;
    final toneQ = q.kind == BctQuizKind.tone;
    String said(String py) => py.contains(' ') ? py : '$py, ${cc.toneN(tone(py))}';
    Widget line(String s) => Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Text(s, style: F.s(14, c: p.soft, h: 1.4)),
    );
    final x = q.picked;
    return LiveSheet(
      lines: [
        Semantics(
          liveRegion: true,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${ok ? t.fbRight : t.fbNotYet}. ${toneQ ? cc.reads(w.h, said(q.opts[q.ans])) : cc.means(w.h, _m(w))}',
                  style: F.s(18, w: FontWeight.w800, c: ok ? p.good : p.bad, h: 1.3),
                ),
              ),
              WriteBtn(w.h, pinyin: w.p, meaning: _m(w), size: 32),
              if (app.canSpeak())
                Press(
                  onTap: () => speak(w.h, pinyin: w.p),
                  scale: .9,
                  label: t.listenAgain,
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(child: Icon2(I.speaker, size: 22, color: th.acc)),
                  ),
                ),
            ],
          ),
        ),
        if (toneQ) ...[
          if (!ok) line(cc.youPickedTone(said(q.opts[q.pick!]))),
          line(cc.means(w.h, _m(w))),
        ] else
          Align(alignment: Alignment.centerLeft, child: _tonePy(w, p, size: 16)),
        if (!ok && x != null) line(cc.youPicked(x.h, x.p, _m(x))),
        if ((w.z ?? '').isNotEmpty) ...[const SizedBox(height: 10), BctExample(w, small: true)],
      ],
      button: MainBtn(t.next, wide: true, radius: 28, big: true, onTap: _quizNext),
    );
  }

  // ------------------------------------------------------------ end
  Widget _done(Th th) {
    final p = th.p;
    final t = app.t;
    final total = kind == 'quiz' || kind == 'coach' || kind == 'weak' ? qs.length : deck.length;
    return Glass(
      solid: true,
      radius: 30,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: CalmRing(
              active: total > 0 && right * 10 >= total * 6,
              color: th.acc,
              child: Text(
                _coachRes != null ? CoachCopy(app.lang).doneOf(_coachRes!) : t.bsDone,
                textAlign: TextAlign.center,
                style: F.s(22, w: FontWeight.w800, c: p.fg),
              ),
            ),
          ),
          const SizedBox(height: 8),
          RollNum(
            right,
            format: (v) => t.bsScore(v, total),
            align: TextAlign.center,
            style: F.s(16, c: p.soft, feat: F.tab),
          ),
          const SizedBox(height: 16),
          if (_coachRes case final r? when r.cause != null) ...[
            for (final (name, v) in [
              if (r.before.$2 > 0) (CoachCopy(app.lang).before, r.before),
              (CoachCopy(app.lang).now, r.today),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(child: Text(name, style: F.s(15, c: p.fg))),
                    Text(CoachCopy(app.lang).of(v.$1, v.$2), style: F.s(15, w: FontWeight.w800, c: p.fg)),
                  ],
                ),
              ),
          ] else
            LaoshiClosingStrip(ok: right, total: total, bct: true),
          const SizedBox(height: 16),
          MainBtn(
            kind == 'review' || kind == 'coach' || kind == 'weak' ? t.back : t.bsAgain,
            wide: true,
            radius: 16,
            onTap: switch (kind) {
              'review' => _back,
              'coach' || 'weak' => () => app.go('laoshi'),
              'day' => _startDay,
              'quiz' => _startQuiz,
              _ => _startCards,
            },
          ),
          const SizedBox(height: 10),
          GhostBtn(t.bsWordsBtn, wide: true, onTap: _openWords),
        ],
      ),
    );
  }
}
