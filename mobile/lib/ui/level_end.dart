/// What waits past a level's last chapter (audit, 24 Dec 2026): how far the learner is from the breakthrough, or the
/// test that opens the next level, and the one thing to do about it. The gate of the Chapter Map and Home's Today card
/// say the same.
library;

import 'dart:math' as math;

import '../app/app.dart';
import '../app/syllabus.dart';
import '../data/words.dart';
import '../i18n/l10.dart';

typedef LevelEnd = ({String title, String line, double? share, String cta, void Function() go, (String, void Function())? link});

/// the level's words that hold it back. While today has room for new words: cards, new ones with a few weak ones
/// between them (the chapters teach only part of a level's words: the rest is met here); else the weak ones asked, each
/// by its weakest skill
void strengthenLevel(int lv) {
  final lm = app.lm;
  final weak = <(double, Word)>[], fresh = <Word>[];
  for (final w in app.by(lv)) {
    final e = lm.mem[w.id];
    if (e == null) {
      fresh.add(w);
    } else if (!lm.solid(e)) {
      weak.add((lm.rNow(w.id), w));
    }
  }
  weak.sort((x, y) => x.$1.compareTo(y.$1));
  final room = lm.plan().newToday;
  if (fresh.isEmpty || (room <= 0 && weak.length >= 6)) {
    app.startTargetedQuiz([for (final x in weak.take(12)) x.$2]);
    return;
  }
  fresh.sort((x, y) => (y.f ?? 0).compareTo(x.f ?? 0));
  final news = fresh.take(math.min(8, math.max(room, 4))).toList();
  final old = [for (final x in weak.take(12 - news.length)) x.$2];
  app.startTargetedCards([
    for (var i = 0; i < math.max(news.length, old.length); i++) ...[?news.elementAtOrNull(i), ?old.elementAtOrNull(i)],
  ]);
}

/// the end of the level the learner stands at
LevelEnd levelEnd() {
  final lm = app.lm, m = app.mapc;
  final lv = lm.baseLevel().clamp(1, 6);
  final done = SyllabusEngine.progressFor(app, lv).every((x) => x.mastered);
  final title = done ? m.allDone(lv) : (lv < 6 ? m.up(lv + 1) : m.last);
  // past the last chapter there are words: how many of the level are held, and how far its breakthrough is
  final at = lm.baseLevel();
  if (at > lv) {
    final s = app.summary(app.by(at)), share = (lm.stage()?.share ?? 0).clamp(0.0, 1.0).toDouble();
    final open = lm.btOpen() && lm.canTest(), top = lm.isFinal(lm.realm());
    return (
      title: open ? m.up(at + 1) : app.flat.wordsOf(s.mature, s.n),
      line: top ? L10.text(app.t.stTop) : (open ? m.ready : m.strong((share * 100).floor(), at)),
      share: open ? null : share,
      cta: open ? m.breakGo : m.strengthen,
      go: open ? () => app.go('bt') : () => strengthenLevel(at),
      link: null,
    );
  }
  // no realm yet: the placement test opens the next level
  if (lm.realm() < 1) {
    return (
      title: title,
      // (nothing is said about what lies past the last level)
      line: lv >= 6 ? m.placeTop : (done ? m.place(lv + 1) : m.chaptersFirst(lv + 1)),
      share: null,
      cta: m.placeGo,
      go: () => app.go('placement'),
      link: null,
    );
  }
  // nothing above: the words are kept fresh
  if (lm.isFinal(lm.realm()) && !lm.btOpen()) {
    return (title: m.passedLv(lv), line: m.passedLvD, share: null, cta: m.strengthen, go: () => strengthenLevel(lm.baseLevel()), link: null);
  }
  if (lm.btOpen()) {
    final wait = lm.canTest() ? 0 : ((lm.nextTestAt() - lm.now()) / 1440).ceil();
    return (
      title: title,
      line: wait > 0 ? m.breakWait(wait) : m.ready,
      share: null,
      cta: wait > 0 ? m.strengthen : m.breakGo,
      go: wait > 0 ? () => strengthenLevel(lv) : () => app.go('bt'),
      link: null,
    );
  }
  final share = (lm.stage()?.share ?? 0).clamp(0.0, 1.0).toDouble();
  return (
    title: title,
    line: m.strong((share * 100).floor(), lv),
    share: share,
    cta: m.strengthen,
    go: () => strengthenLevel(lv),
    link: null,
  );
}
