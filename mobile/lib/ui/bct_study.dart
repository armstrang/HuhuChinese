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
import 'calm_kit.dart' show QuietLink;
import 'flat.dart' show FI, Pig;
import 'focus.dart';
import 'glass.dart';
import 'live.dart';
import 'kit.dart';
import 'laoshi.dart';
import 'exam_date.dart' show bctExamPill, openBctExamSheet;
import 'home14.dart' show LowHome, WordsRow;
import 'home_scene.dart';
import 'lesson.dart' show lessonChapter;
import 'lesson/chapter_sheet.dart' show lessonCta;
import 'lesson/common.dart' show lessonCanHear, lessonCanShowItem, lessonCanTalk;
import 'icons.dart';
import 'ans_mark.dart';
import 'answer_room.dart' show FillPage;
import 'run_view.dart' show CardAnswers, CardCheck, CardFace, CardFlip, CardPage, CardSwipe, CardWord, OopsBtn, OptBtn, askStyle;
import 'splash.dart';
import 'sheet.dart';
import 'stage.dart' show NoPager, ZoomSwap;
import 'theme.dart';
import 'tune.dart' show KindGrid;
import 'widgets.dart';
import 'word_ui.dart';
import 'write_sheet.dart' show WriteBtn;
import 'turn.dart';

@visibleForTesting
int? bctStudySeed;

class BctStudyScreen extends StatefulWidget {
  const BctStudyScreen({super.key});
  @override
  State<BctStudyScreen> createState() => BctStudyState();
}

@visibleForTesting
class BctStudyState extends State<BctStudyScreen> {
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
        BctEngine.buildQuestion(word: w, kind: k == BctQuizKind.listen && !BctEngine.said(w) ? BctQuizKind.tone : k, pool: _words, lang: app.lang, rnd: _rnd, must: must);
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
    // (mixed: nothing spoken while the microphone is refused or nothing can listen, QA O2)
    final modes = selected != null && available.contains(selected)
        ? [selected]
        : [for (final k in available) if (k != BctQuizKind.speak || !app.micBlocked && !app.listenBroke) k];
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

  /// what the round asks: the same cells as the HSK quiz, one tap starts a new round
  Future<void> _pickQuiz() async {
    final kinds = [null, ..._available];
    final at = await openSheet<int>(
      context,
      name: 'tune',
      (c) => SheetBody(
        icon: (FI.quiz, Pig.cin),
        title: app.t.tuneT,
        children: [
          const SizedBox(height: 4),
          KindGrid(
            kinds: [for (final k in kinds) (k == null ? qMix : _icon(k), _label(k), _label(k))],
            at: _quizKind == null ? qMix : _icon(_quizKind),
            onPick: (key) => Navigator.of(c).pop(kinds.indexWhere((k) => (k == null ? qMix : _icon(k)) == key)),
          ),
        ],
      ),
    );
    if (!mounted || at == null || at < 0 || kinds[at] == _quizKind) return;
    _quizKind = kinds[at];
    _startQuiz();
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
    if (mode != 'cards') return;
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
    }
  }

  void _quizPick(int k) {
    if (mode != 'quiz' || i >= qs.length) return;
    final q = qs[i];
    if (q.pick != null) return;
    final ok = k == q.ans;
    app.bprog.answer(_id(q.w), ok);
    app.bprog.note(_id(q.w), _icon(q.kind), ok, ok || k < 0 || k >= q.words.length ? null : q.words[k].h);
    if (_coach != null) _coachAns.putIfAbsent(_id(q.w), () => ok);
    app.runner.studied();
    _recordCombo(ok);
    if (ok) right++;
    _held = false;
    setState(() => q.pick = k);
  }

  void _quizSpoken(SpeakResult r) {
    if (mode != 'quiz' || i >= qs.length) return;
    final q = qs[i];
    if (q.pick != null) return;
    final ok = r.all || speakScore(r, q.w.h) >= 75;
    app.bprog.answer(_id(q.w), ok);
    app.runner.studied();
    _recordCombo(ok);
    if (ok) right++;
    setState(() => q.pick = ok ? 0 : -1);
  }

  @visibleForTesting
  void quizForTest() => _startQuiz();
  @visibleForTesting
  void answerForTest(int k) {
    _quizPick(k);
    _quizNext();
  }

  /// a word that cannot be said now (no microphone, nothing that listens, no quiet place): it leaves the round and counts for
  /// nothing. Without this the round could not be finished (QA O2, 29 Dec 2026)
  void _quizSkip() {
    if (mode != 'quiz' || i >= qs.length || qs[i].pick != null) return;
    setState(() {
      qs.removeAt(i);
      // (mixed: the others to be said wait for a round in which something listens)
      if (_quizKind != BctQuizKind.speak && (app.micBlocked || app.listenBroke)) {
        qs.removeWhere((q) => q.kind == BctQuizKind.speak && q.pick == null);
      }
      if (qs.isEmpty) mode = 'home';
    });
    if (mode != 'quiz') return;
    if (i >= qs.length) {
      i = qs.length - 1;
      _quizNext();
    } else {
      _scheduleQuizListen();
    }
  }

  void _quizNext() {
    if (mode != 'quiz') return;
    if (i + 1 >= qs.length) {
      final c = _coach;
      if (c != null) _coachRes = LaoshiCoach.finishBct(app, c, _coachAns, _coachAt);
      if (kind == 'weak') LaoshiCoach.bctWeakDone(app, _marks.where((x) => x).length, _marks.length);
      setState(() => mode = 'done');
      app.playSfx('done');
    } else {
      setState(() => i++);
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
    if (topic != null && app.lm.bct != null) {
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
    if (pick != null && app.lm.bct != null) {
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
    if (act != null && app.lm.bct != null) {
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
        if (mounted && _scroll.hasClients) {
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
    // (the end of a round as well, as in HSK: the tab bar stood over its last button at large text)
    syncLive(this, 'home', live || mode == 'done');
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
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (i < qs.length && qs[i].kind == BctQuizKind.meaning) const FastBtn(),
                        RoundBtn(icon: I.sliders, onTap: _pickQuiz, label: '${t.qTypeL}: ${_label(_quizKind)}'),
                      ],
                    )
                  : null,
            ),
            child: PageTurn(row: '$mode${qs.hashCode}${deck.hashCode}', id: '$mode:$i:${qs.hashCode}:${deck.hashCode}', at: i, child: mode == 'cards'
                    ? CardPage(child: (room) => _cards(th, room))
                    : _quiz(th)),
          ),
        ),
      );
    }
    if (mode == 'home') return _home(th);
    final bottom = MediaQuery.paddingOf(context).bottom + 28;
    Widget body = switch (mode) {
      'done' => _done(th),
      _ => _home(th),
    };
    return ZoomSwap(
      name: 'run',
      child: SingleChildScrollView(
        controller: _scroll,
        padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 10, 16, bottom),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Capsule(
                  title: t.bsBook(app.bctBook.toUpperCase()),
                  onBack: () {
                    _listenAuto?.cancel();
                    setState(() => mode = 'home');
                  },
                ),
                const SizedBox(height: 14),
                PageTurn(id: '$mode:$i:${qs.length}:${deck.length}', at: i, child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------ home
  /// v14 (prototype): the BCT home mirrors Home: the book switch, "Latihan kerja" on paper (the words waiting or new,
  /// Start, the first due words), four pastel tiles
  Widget _home(Th th) {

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
    final no = int.tryParse(RegExp(r'\d+').firstMatch(snap.chapterTag)?.group(0) ?? '') ?? snap.chaptersDone + 1;
    final bex = bctExamPill(context);
    final ground = HomeGround(
      short: MediaQuery.sizeOf(context).height - MediaQuery.paddingOf(context).vertical < 720,
      meta: mod != null ? app.flat.moduleOf(no, snap.chaptersTotal) : snap.levelTag,
      aside: bex?.text,
      onAside: bex == null ? null : () => openBctExamSheet(context),
      title: snap.chapterTitle,
      waiting: rqCh == null ? null : rqText.replaceFirst(RegExp('^回 ?·? ?'), ''),
      onWaiting: rqCh == null ? null : () => LessonNav.open(app, rqCh.id, review: true),
      line: mod != null ? app.dna.stepOf(math.min(segsDone + 1, segs), segs) : app.calm.toReview(day.due),
      segs: mod != null ? segs : 0,
      done: segsDone,
      cta: mod != null
          ? lessonCta(app, mod.id).$1
          : exam
          ? app.mapc.bctGate
          : app.calm.startPractice,
      onGo: ws.isEmpty ? null : () => mod != null ? LessonNav.open(app, mod.id) : exam ? app.go('exam') : _startDay(),
    );
    final sheet = [
      if (ws.isNotEmpty) ...[
        Rise(
          3,
          child: WordsRow(
            rev: day.due,
            fresh: day.fresh,
            min: min,
            onTap: _startDay,
            doneSub: words ? null : app.mapc.wordsLater(app.bprog.reviewDays(ws.map((w) => w.h), days: 2)[1]),
          ),
        ),
        const SizedBox(height: 8),
      ],
      Rise(
        4,
        child: TileGrid(
          short: false,
          label: t.studyL,
          tiles: [
            HanTile(han: '卡', name: t.card, sub: big ? '' : (rev > 0 ? t.tileDue(rev) : L10.text(t.tileSub[0])), tone: Pastel.lav, onTap: _startCards),
            HanTile(han: '问', name: t.quiz, sub: big ? '' : (acc >= 0 ? t.tileAcc(acc) : L10.text(t.tileSub[1])), tone: Pastel.mint, onTap: _startQuiz),
            HanTile(
              han: '语',
              name: t.gram,
              sub: big ? '' : L10.text(t.tileSub[2]),
              tone: Pastel.pea,
              onTap: () {
                app.gramLink = 'bct';
                app.go('grammar');
              },
            ),
            HanTile(han: '词', name: t.bctWordsT, sub: big ? '' : t.tileSolid(app.fmt(held)), tone: Pastel.sky, onTap: _openWords),
          ],
        ),
      ),
    ];
    final greeting = '${L10.text(t.greetP[app.dayPart()])}!';
    final at = mod == null ? snap.chaptersTotal : no;
    Widget tower(double k) => Rise(1, child: BctTowerMark(scale: k));
    if (lowRoom(context)) {
      return LowHome(
        scene: (w) => HomeSceneBox(bct: true, no: at, of: snap.chaptersTotal, greeting: greeting, tower: tower),
        ground: ground,
        sheet: sheet,
      );
    }
    final size = MediaQuery.sizeOf(context);
    return HomeScene(
      controller: _scroll,
      bct: true,
      no: at,
      of: snap.chaptersTotal,
      tower: tower,
      greeting: greeting,
      ground: ground,
      sheet: sheet,
      maxW: size.shortestSide >= 600 ? 600 : double.infinity,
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
      radius: 24,
      padding: const EdgeInsets.all(22),
      child: CardWord(
        small: app.bprog.seen(_id(word)) ? null : Text(t.newWord, style: F.s(12.5, w: FontWeight.w800, c: th.acc)),
        word: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  word.h,
                  locale: const Locale('zh', 'CN'),
                  style: F.s(word.h.length > 2 ? 82 : 120, family: F.hz, w: FontWeight.w500, h: 1, c: p.fg),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Spk(word.h, pinyin: word.p, size: 46, onSpoken: () => _cardHeard = true),
          ],
        ),
      ),
    );
    // the same card as the HSK one: the word large in the middle, its tools under it, its sentence below
    final backFace = CardFace(
      scroll: true,
      child: Column(
        children: [
          FittedBox(fit: BoxFit.scaleDown, child: _toneHz(word, p, size: word.h.length > 2 ? 60 : 84)),
          const SizedBox(height: 6),
          _tonePy(word, p, size: 20),
          const SizedBox(height: 4),
          MeanText(_m(word), size: 20, align: TextAlign.center),
          const SizedBox(height: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Spk(word.h, pinyin: word.p, size: 40),
              if (app.canSpeak()) const SizedBox(width: 10),
              PhraseMic(target: word.h, pinyin: word.p, translation: _m(word), sentence: false, size: 40),
              const SizedBox(width: 10),
              WriteBtn(word.h, pinyin: word.p, meaning: _m(word), size: 40),
            ],
          ),
          if (word.z != null) ...[
            const SizedBox(height: 14),
            Container(height: 1, color: p.line),
            const SizedBox(height: 14),
            BctExample(word),
          ],
        ],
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
                child: GoBtn(label: t.next, wide: true, onTap: _cardNext),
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
            // (a phone lying down: on the hills)
            style: F.s(15, c: lowRoom(context) ? p.fg : p.soft, h: 1.35),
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
    Widget opt(int index) => Glide(id: index, when: done, child: OptBtn(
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
    ));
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
              radius: 24,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 196),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(t.qSpeak, textAlign: TextAlign.center, style: F.s(13, w: FontWeight.w700, c: p.mute)),
                    const SizedBox(height: 10),
                    SpokenText(q.w.h, res?.ok, size: q.w.h.length > 3 ? 38 : 48, pinyin: q.w.p),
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
                ? GoBtn(label: t.bsNext, wide: true, onTap: _quizNext)
                : QuietLink(app.calm.skipFree, onTap: _quizSkip),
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
    final fast = done && app.quizFast && q.kind == BctQuizKind.meaning && _coach == null && !MediaQuery.accessibleNavigationOf(context);
    final auto = ok && !fast && quizAutoOn && app.quizAuto && !_held && !MediaQuery.accessibleNavigationOf(context);
    // read, not looked at: large at the left, right over the answers, like the HSK quiz
    final near = q.kind == BctQuizKind.recall || q.kind == BctQuizKind.sentence;
    final al = near ? TextAlign.start : TextAlign.center;
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    final two = done && !ok && !fast && q.pick! >= 0 ? ([q.ans, q.pick!]..sort()) : null;
    void on() {
      if (mounted && mode == 'quiz' && i < qs.length && identical(qs[i], q) && app.screen == 'home') _quizNext();
    }

    return FastNext(on: fast, ok: ok, onDone: on, child: Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (auto) setState(() => _held = true);
      },
      child: LiveFit(
        near: near,
        rows: tile ? 2 : q.opts.length,
        tile: tile,
        keep: auto || fast,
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
                    wholeGap(q.w.z!.replaceAll(q.w.h, '＿＿')),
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
        foot: auto ? AutoNext(onDone: on) : (done && !fast ? _after(q, ok) : null),
      ),
    ));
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
              AnsMark(ok: ok, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${ok ? t.fbRight : t.fbNotYet}. ${toneQ && q.ans >= 0 && q.ans < q.opts.length ? cc.reads(w.h, said(q.opts[q.ans])) : cc.means(w.h, _m(w))}',
                  style: F.s(17, w: FontWeight.w700, c: p.fg, h: 1.3),
                ),
              ),
              WriteBtn(w.h, pinyin: w.p, meaning: _m(w), size: 32),
              if (app.canSay(w.h, pinyin: w.p))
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
          if (!ok && q.pick != null && q.pick! >= 0 && q.pick! < q.opts.length) line(cc.youPickedTone(said(q.opts[q.pick!]))),
          line(cc.means(w.h, _m(w))),
        ] else
          Align(alignment: Alignment.centerLeft, child: _tonePy(w, p, size: 16)),
        if (!ok && x != null) line(cc.youPicked(x.h, x.p, _m(x))),
        if ((w.z ?? '').isNotEmpty) ...[const SizedBox(height: 10), BctExample(w, small: true)],
      ],
      button: GoBtn(label: t.next, wide: true, onTap: _quizNext),
    );
  }

  // ------------------------------------------------------------ end
  Widget _done(Th th) {
    final p = th.p;
    final t = app.t;
    final total = kind == 'quiz' || kind == 'coach' || kind == 'weak' ? qs.length : deck.length;
    return Glass(
      solid: true,
      radius: 24,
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
          GoBtn(label: kind == 'review' || kind == 'coach' || kind == 'weak' ? t.back : t.bsAgain, wide: true, onTap: switch (kind) {
              'review' => _back,
              'coach' || 'weak' => () => app.go('laoshi'),
              'day' => _startDay,
              'quiz' => _startQuiz,
              _ => _startCards,
            }),
          const SizedBox(height: 10),
          Tonal(label: t.bsWordsBtn, wide: true, onTap: _openWords),
        ],
      ),
    );
  }
}
