/// What waits past a level's last chapter (audit, 24 Dec 2026): how far the learner is from the breakthrough, or the
/// test that opens the next level, and the one thing to do about it. The gate of the Chapter Map and Home's Today card
/// say the same.
library;

import '../app/app.dart';
import '../app/syllabus.dart';
import '../data/words.dart';

typedef LevelEnd = ({String title, String line, double? share, String cta, void Function() go, (String, void Function())? link});

/// the level's words that hold it back: the met ones first (the weakest skill is asked), then new ones as cards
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
  if (weak.length >= 6 || fresh.isEmpty) {
    app.startTargetedQuiz([for (final x in weak.take(12)) x.$2]);
  } else {
    fresh.sort((x, y) => (y.f ?? 0).compareTo(x.f ?? 0));
    app.startTargetedCards(fresh.take(10).toList());
  }
}

/// the end of the level the learner stands at
LevelEnd levelEnd() {
  final lm = app.lm, m = app.mapc;
  final lv = lm.baseLevel().clamp(1, 6);
  final done = SyllabusEngine.progressFor(app, lv).every((x) => x.mastered);
  final title = done ? m.allDone(lv) : (lv < 6 ? m.up(lv + 1) : m.last);
  // no realm yet: the placement test opens the next level
  if (lm.realm() < 1) {
    return (
      title: title,
      line: done ? m.place(lv + 1) : m.chaptersFirst(lv + 1),
      share: null,
      cta: m.placeGo,
      go: () => app.go('placement'),
      link: null,
    );
  }
  // nothing above: the words are kept fresh
  if (lm.isFinal(lm.realm()) && !lm.btOpen()) {
    return (title: m.passedLv(lv), line: m.passedLvD, share: null, cta: m.strengthen, go: () => strengthenLevel(lv), link: null);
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
