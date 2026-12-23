/// The grammar book (v1.6): a page per level with its points grouped by kind, a point's page (formula, a short
/// explanation, examples with the grammar word marked) and practice: fill the gap with the grammar word, or put a
/// sentence's pieces in order. Answers are judged at once; progress per point lives in xc_gram (app/grammar.dart).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/grammar.dart';
import '../data/words.dart';
import 'calm_kit.dart';
import 'focus.dart';
import 'gram_kit.dart';
import 'glass.dart';
import 'live.dart';
import 'motion.dart' show fadeThrough, throughIn, throughOut, topStack;
import 'icons.dart';
import 'kit.dart' show FillBar, GoBtn, Paper;
import 'run_view.dart' show OptBtn, OrderPad;
import 'theme.dart';
import 'widgets.dart';
import 'word_ui.dart' show PhraseMic, Spk;

const _zh = Locale('zh', 'CN');
final _gramBraceRe = RegExp(r'[{}]');

/// the level's name in the book (the advanced band is one level, shown with its span)
String gramLvName(int l) => l >= 7 ? 'HSK $l–${l + 2}' : 'HSK $l';

class GrammarScreen extends StatefulWidget {
  const GrammarScreen({super.key});
  @override
  State<GrammarScreen> createState() => _GrammarState();
}

class _GrammarState extends State<GrammarScreen> {
  final _scroll = ScrollController();
  int _topTick = app.scrollTop;
  double _keep = 0; // where the list was when a point or a run opened (Josh: back must not start at the top)
  late int lv;
  GPoint? pt; // a point's page
  String? _pendingPt;
  List<GItem>? run; // practice
  bool review = false; // the run mixes the level's points
  int i = 0, right = 0;
  bool _leave = false, _held = false;

  @override
  void initState() {
    super.initState();
    // a link from elsewhere (tests, advice) names an HSK 3.0 level
    if (app.gramLevel != null || app.gramPoint != null) app.gramBook = 'h3';
    lv = _near(app.gramLevel ?? app.gramLvBy[app.gramBook] ?? (app.gramBook == 'h3' ? app.level : 1));
    app.gramLevel = null;
    app.gramLvBy[app.gramBook] = lv;
    if (app.gramPoint != null) {
      pt = app.gram?.byId[app.gramPoint];
      if (pt == null && app.gram == null) _pendingPt = app.gramPoint;
    }
    app.gramPoint = null;
    if (app.gram == null) {
      app.ensureGram().then((g) {
        if (!mounted || g == null) return;
        setState(() {
          lv = _near(lv);
          if (_pendingPt != null) {
            pt = g.byId[_pendingPt];
            _pendingPt = null;
          }
        });
      });
    }
    app.backHook = _back;
  }

  @override
  void dispose() {
    if (app.backHook == _back) app.backHook = null;
    dropLive('grammar');
    gramSubPage.value = false;
    _scroll.dispose();
    super.dispose();
  }

  /// the book's level nearest to [want] (at or below it, else its first)
  int _near(int want) {
    final ls = app.gramLevels;
    return ls.contains(want) ? want : (ls.isEmpty ? 1 : ls.where((l) => l <= want).fold(ls.first, (a, b) => b));
  }

  /// back: out of a run, then out of a point, then off the screen; back on the list, it is where it was
  bool _back() {
    final r = run;
    if (r != null && i < r.length && !_leave) {
      final left = r.length - i - (r[i].ok != null ? 1 : 0);
      if (left > 0 && (i > 0 || r[i].ok != null)) {
        askLeave(context, left, () {
          if (!mounted) return;
          _leave = true;
          _back();
          _leave = false;
        });
        return true;
      }
    }
    if (run != null) {
      setState(() => run = null);
    } else if (pt != null) {
      setState(() => pt = null);
    } else {
      return false;
    }
    if (run == null && pt == null) {
      final o = _keep;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(o.clamp(0, _scroll.position.maxScrollExtent).toDouble());
      });
    } else {
      _top();
    }
    return true;
  }

  void _top() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// leaving the list: remember where it was
  void _leaveList() {
    if (run == null && pt == null && _scroll.hasClients) _keep = _scroll.offset;
  }

  void _start(List<GItem> items, {bool mixed = false}) {
    if (items.isEmpty) return;
    _leaveList();
    setState(() {
      run = items;
      review = mixed;
      i = 0;
      right = 0;
    });
    _top();
  }

  void _judge(GItem it, bool ok, [int? pick]) {
    if (it.ok != null) return;
    it.pick = pick;
    it.ok = ok;
    it.item.done = true;
    _held = false;
    if (ok) right++;
    app.gprog.answer(it.p.id, ok);
    app.runner.studied();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t;
    final b = app.gram;
    if (_topTick != app.scrollTop) {
      _topTick = app.scrollTop;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) scrollSoft(_scroll, 0, motion(context, MD.step), curve: Curves.easeOutCubic);
      });
    }
    final pad = MediaQuery.paddingOf(context);
    final bottom = pad.bottom + 96;
    final hp = math.max(16.0, (MediaQuery.sizeOf(context).width - 680) / 2);
    final title = run != null
        ? (review ? t.gram : gramName(run![0].p, app.vocab.lang))
        : (pt == null ? t.gram : gramName(pt!, app.vocab.lang));
    final capsule = Capsule(
      title: title,
      onBack: () {
        if (!_back()) backFrom(context);
      },
      side: run == null && pt == null && b != null ? _lvPill(context) : null,
    );
    final live = b != null && run != null && i < run!.length;
    syncLive(this, 'grammar', live);
    final sub = b != null && (run != null || (pt != null && pt!.practisable));
    if (gramSubPage.value != sub) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        gramSubPage.value = sub;
        app.changed(); // the tab bar goes and comes
      });
    }
    if (live) {
      final items = run!;
      return LiveFrame(
        head: LiveHead(marks: [for (final x in items) x.ok], i: i, title: title, onClose: _back),
        child: AnimatedSwitcher(
          duration: throughIn(context),
          reverseDuration: throughOut(context),
          layoutBuilder: (cur, prev) => Stack(fit: StackFit.expand, children: [...prev, ?cur]),
          transitionBuilder: fadeThrough,
          child: RepaintBoundary(key: ValueKey(items[i]), child: _run(context)),
        ),
      );
    }
    if (b != null && run == null && pt == null) {
      return Stack(
        children: [
          _listView(context, b, capsule, EdgeInsets.fromLTRB(hp, pad.top + 10, hp, bottom)),
          FloatTitle(controller: _scroll, title: title),
        ],
      );
    }
    final String bodyKey;
    Widget body;
    if (b == null) {
      bodyKey = app.gramLoading ? 'loading' : 'fail';
      body = Padding(
        padding: const EdgeInsets.all(32),
        child: app.gramLoading
            ? Center(
                child: SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.5, color: Th.of(context).acc)),
              )
            : Text(
                t.dataFail,
                textAlign: TextAlign.center,
                style: F.s(15, c: p.soft, h: 1.45),
              ),
      );
    } else if (run != null) {
      bodyKey = 'run:end';
      body = _end(context, run!);
    } else {
      bodyKey = 'pt:${pt!.id}';
      body = _point(context, pt!);
    }
    final done = run;
    final act = b == null
        ? null
        : done != null
        ? BottomAct(
            label: t.gramAgain,
            onTap: () => _start(review ? app.gpr.review(app.gramBook, lv, app.gprog) : app.gpr.run(done[0].p), mixed: review),
            link: t.gramList,
            onLink: () {
              setState(() {
                run = null;
                pt = null;
              });
              _top();
            },
          )
        : pt!.practisable
        ? BottomAct(label: t.gramPractice, onTap: () => _start(app.gpr.run(pt!)))
        : null;
    return Stack(
      children: [
        BottomRoom(
          bottom: act,
          child: SingleChildScrollView(
            controller: _scroll,
            padding: EdgeInsets.fromLTRB(hp, pad.top + 10, hp, act == null ? bottom : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                capsule,
                AnimatedSwitcher(
                  duration: throughIn(context),
                  reverseDuration: throughOut(context),
                  layoutBuilder: topStack,
                  transitionBuilder: fadeThrough,
                  child: RepaintBoundary(key: ValueKey(bodyKey), child: body),
                ),
              ],
            ),
          ),
        ),
        FloatTitle(controller: _scroll, title: title),
      ],
    );
  }

  Widget _lvPill(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t;
    return HeadPill(
      label: '${t.pickLv}: ${gramBookLv(app.gramBook, lv)}',
      onTap: () => openMenu(context, (c) {
        final pp = Th.pal(c);
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final l in app.gramLevels)
                Builder(
                  builder: (c) {
                    final pts = app.gram!.inBook(app.gramBook, l);
                    final held = pts.where((x) => app.gprog.held(x.id)).length;
                    final on = l == lv;
                    return Press(
                      onTap: () {
                        Navigator.pop(c);
                        setState(() => lv = l);
                        app.gramLvBy[app.gramBook] = l;
                        _keep = 0;
                        _top();
                      },
                      scale: .97,
                      selected: on,
                      label: '${gramBookLv(app.gramBook, l)}, ${t.gramHeld(held, pts.length)}',
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          color: on ? pp.l(l).withValues(alpha: .12) : null,
                        ),
                        child: Row(
                          children: [
                            Dot(pp.l(l), size: 10),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                gramBookLv(app.gramBook, l),
                                style: F.s(14.5, w: FontWeight.w700, c: pp.fg),
                              ),
                            ),
                            Text(
                              '$held/${pts.length}',
                              style: F.s(12.5, w: FontWeight.w700, c: pp.soft, feat: F.tab),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              // the other books
              for (final g in gramBooks)
                if (g != app.gramBook && app.gram!.levelsOf(g).isNotEmpty)
                  Press(
                    onTap: () {
                      Navigator.pop(c);
                      app.gramBook = g;
                      app.saveUI();
                      setState(() => lv = _near(app.gramLvBy[g] ?? lv));
                      app.gramLvBy[g] = lv;
                      _keep = 0;
                      _top();
                    },
                    scale: .97,
                    label: gramBookName(g),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: pp.line)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              gramBookName(g),
                              style: F.s(15, w: FontWeight.w700, c: pp.fg),
                            ),
                          ),
                          Icon2(I.chevRight, size: 15, color: pp.soft),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        );
      }, width: 320),
      child: Text(
        gramBookLv(app.gramBook, lv),
        style: F.s(16, w: FontWeight.w800, c: p.fg),
      ),
    );
  }

  // ------------------------------------------------------------------ the level's list (lazy)
  Widget _listView(BuildContext context, GBook b, Widget capsule, EdgeInsets padding) {
    final th = Th.of(context);
    final p = th.p;
    final d = app.dna;
    final bk = app.gramBook;
    final pts = b.inBook(bk, lv);
    final held = pts.where((x) => app.gprog.held(x.id)).length;
    final canMix = pts.any((x) => x.practisable);
    // v1.8 (Josh: not jumbled): grouped by learning stage, built lazily so opening a 60+ point level never stalls frame 1
    final entries = <Object>[]; // String = stage heading, GPoint = point row
    for (var st = 1; st <= 10; st++) {
      final inSt = pts.where((x) => x.t == st).toList();
      if (inSt.isEmpty) continue;
      entries.add('${app.t.gramStage['$st'] ?? st}');
      entries.addAll(inSt);
    }
    return ListView.builder(
      controller: _scroll,
      padding: padding,
      itemCount: entries.length + 1,
      itemBuilder: (c, idx) {
        if (idx == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              capsule,
              const SizedBox(height: 10),
              Paper(
                padding: const EdgeInsets.fromLTRB(20, 14, 14, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: MergeSemantics(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '$held',
                                    style: F.s(25, w: FontWeight.w800, c: p.fg, feat: F.tab),
                                  ),
                                  TextSpan(text: ' ${d.ofN(pts.length)} ${d.strongPat}'),
                                ],
                              ),
                              style: F.s(16, c: p.soft, h: 1.3),
                            ),
                            const SizedBox(height: 8),
                            FillBar(value: pts.isEmpty ? 0 : held / pts.length, color: th.acc, height: 7),
                          ],
                        ),
                      ),
                    ),
                    if (canMix) ...[
                      const SizedBox(width: 16),
                      GoBtn(label: d.practise, onTap: () => _start(app.gpr.review(app.gramBook, lv, app.gprog), mixed: true)),
                    ],
                  ],
                ),
              ),
            ],
          );
        }
        final item = entries[idx - 1];
        if (item is String) return CalmH(item);
        // the points of a stage are one paper, drawn row by row (a level has up to a hundred)
        final first = entries[idx - 2] is String;
        final last = idx == entries.length || entries[idx] is String;
        const r = Radius.circular(26);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: p.cardC,
            borderRadius: BorderRadius.vertical(top: first ? r : Radius.zero, bottom: last ? r : Radius.zero),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!first)
                Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: Container(height: 1, color: p.line),
                ),
              _row(c, item as GPoint),
            ],
          ),
        );
      },
    );
  }

  /// a point: its sentence, what it is for, how strong it is
  Widget _row(BuildContext context, GPoint x) {
    final p = Th.pal(context);
    final lang = app.vocab.lang;
    final e = x.egFor(app.gramBook).firstOrNull;
    final n = gramStrength(x.id);
    return Press(
      onTap: () {
        _leaveList();
        setState(() => pt = x);
        _top();
      },
      scale: .985,
      label: '${gramName(x, lang)}, ${e?.z ?? x.formula}${x.practisable ? ', ${app.dna.strength(n)}' : ''}',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 13, 18, 13),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  e != null
                      ? GramHan(x, e)
                      : Text(
                          x.formula,
                          locale: _zh,
                          style: F.s(20, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.35),
                        ),
                  const SizedBox(height: 1),
                  Text(gramName(x, lang), style: F.s(16, c: p.soft, h: 1.35)),
                ],
              ),
            ),
            if (x.practisable) ...[const SizedBox(width: 14), StrengthDots(n)],
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ a point
  /// its formula large on the painting, one explanation, the examples (Josh, 23 Dec 2026, mock r01)
  Widget _point(BuildContext context, GPoint x) {
    final p = Th.pal(context);
    final d = app.dna;
    final lang = app.vocab.lang;
    final w = x.warn?[lang] ?? x.warn?['en'] ?? '';
    final u = x.use?[lang] ?? x.use?['en'] ?? '';
    final text = u.isEmpty ? x.text(lang) : u;
    final right = gramRight(w);
    final eg = x.egFor(app.gramBook);
    final books = [
      for (final b in gramBooks)
        if (x.lvIn(b) case final l?) b == 'h3' || b == 'h2' ? '${gramBookName(b)} (${l >= 7 ? gramBookLv(b, l) : l})' : gramBookLv(b, l),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        SkyBlock(padding: const EdgeInsets.fromLTRB(4, 14, 4, 22), child: _formula(context, x, lang)),
        Paper(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Rich(text, style: F.s(17, c: p.fg, h: 1.5)),
              if (w.isNotEmpty && (right != null || !gramSaid(w, text))) ...[
                const SizedBox(height: 14),
                Container(height: 1, color: p.line),
                const SizedBox(height: 14),
                GramWarn(w),
              ],
            ],
          ),
        ),
        if (eg.isNotEmpty) ...[
          CalmH(app.t.gramEx),
          CalmList([for (final e in eg) GramExample(x, e)]),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
            child: Text(d.tapWords, style: F.s(14, c: p.soft, h: 1.4)),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 4),
          child: Text(
            [x.zh, if (x.npy.isNotEmpty) x.npy, ...books].join(' · '),
            locale: _zh,
            style: F.s(14, c: p.soft, h: 1.45),
          ),
        ),
        if (!x.practisable)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(app.t.gramRead, style: F.s(14, c: p.soft, h: 1.45)),
          ),
      ],
    );
  }

  /// the formula: each part in hanzi with what it is under it, the signs between them
  Widget _formula(BuildContext context, GPoint x, String lang) {
    final th = Th.of(context);
    final p = th.p;
    if (x.parts.isEmpty) {
      return Text(
        x.formula,
        locale: _zh,
        textAlign: TextAlign.center,
        style: F.s(29, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.35),
      );
    }
    final size = x.parts.length > 4 ? 25.0 : 29.0;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      runSpacing: 14,
      children: [
        for (final (i, q) in x.parts.indexed)
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // the sign stays with the part it leads to
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Text(i - 1 < x.seps.length ? x.seps[i - 1] : '+', style: F.s(20, w: FontWeight.w500, c: p.soft, h: size * 1.3 / 20)),
                ),
              Flexible(
                child: MergeSemantics(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 190),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          q.t,
                          locale: _zh,
                          textAlign: TextAlign.center,
                          style: F.s(size, family: F.hz, w: FontWeight.w700, c: q.key ? th.acc : p.fg, h: 1.3),
                        ),
                        if ((q.g?[lang] ?? q.g?['en'] ?? '').isNotEmpty)
                          Text(q.g![lang] ?? q.g!['en']!, textAlign: TextAlign.center, style: F.s(16, c: p.soft, h: 1.25)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  /// a sentence with the point's word in the accent colour
  Widget _marked(String z, GPoint x, TextStyle st, Color acc) {
    final k = x.keyIn(z);
    if (k == null) return Text(z, locale: _zh, style: st);
    final i = z.indexOf(k);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: z.substring(0, i)),
          TextSpan(
            text: k,
            style: TextStyle(color: acc, fontWeight: FontWeight.w800),
          ),
          TextSpan(text: z.substring(i + k.length)),
        ],
      ),
      locale: _zh,
      style: st,
    );
  }

  // ------------------------------------------------------------------ practice
  Widget _run(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final items = run!;
    final it = items[i];
    final judged = it.ok != null;
    final ok = it.ok == true;
    final hz = F.s(it.d.z.length > 14 ? 25 : 35, w: FontWeight.w600, c: p.fg, family: F.zh, h: 1.5);
    final auto = ok && quizAutoOn && app.quizAuto && !_held && !MediaQuery.accessibleNavigationOf(context);
    void next() => setState(() => i++);
    final info = review ? it.p.title(app.vocab.lang) : '${it.p.zh} · ${it.p.formula}';
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (auto) setState(() => _held = true);
      },
      child: LiveFit(
        rows: it.kind == 'gap' ? it.opts.length : 2,
        keep: auto,
        prompt: Column(
          children: [
            Text(
              info,
              locale: _zh,
              textAlign: TextAlign.center,
              style: F.s(14, w: FontWeight.w700, c: th.acc, family: F.zh, h: 1.4),
            ),
            const SizedBox(height: 8),
            Text(
              it.kind == 'gap' ? t.gramGap : t.gramOrder,
              textAlign: TextAlign.center,
              style: F.s(16, c: p.soft),
            ),
            const SizedBox(height: 10),
            if (it.kind == 'gap')
              judged ? _marked(it.d.z, it.p, hz, it.ok! ? p.good : th.acc) : Text(it.gapText, locale: _zh, style: hz)
            else if (judged)
              _marked(it.d.z, it.p, hz, th.acc)
            else if (_tr(it.d).isNotEmpty)
              // the meaning as the guide: the pieces have to say this
              Text(
                _tr(it.d),
                textAlign: TextAlign.center,
                style: F.s(25, w: FontWeight.w700, c: p.fg, h: 1.3),
              ),
          ],
        ),
        answers: [
          if (it.kind == 'gap') ...[
            for (var k = 0; k < it.opts.length; k++)
              // after a miss only the two that matter stay
              if (it.ok != false || k == it.ans || k == it.pick)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OptBtn(
                    n: k + 1,
                    label: Text(
                      it.opts[k],
                      locale: _zh,
                      style: F.s(19, w: FontWeight.w700, c: p.fg, family: F.zh),
                    ),
                    state: !judged ? null : (k == it.ans ? true : (k == it.pick ? false : null)),
                    picked: k == it.pick,
                    onTap: judged ? null : () => _judge(it, k == it.ans, k),
                  ),
                ),
          ] else if (!judged)
            OrderPad(it.item, key: ValueKey(it), onDone: (o) => _judge(it, gOrderOk(it, o)))
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final s in it.right)
                    Tile(
                      radius: 12,
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                      child: Text(
                        s,
                        locale: _zh,
                        style: F.s(17, w: FontWeight.w700, c: p.fg, family: F.zh),
                      ),
                    ),
                ],
              ),
            ),
        ],
        foot: auto
            ? AutoNext(
                onDone: () {
                  if (mounted && run != null && i < run!.length && identical(run![i], it) && app.screen == 'grammar') next();
                },
              )
            : (judged ? _after(it, ok, next) : null),
      ),
    );
  }

  /// what follows an answer: right or the answer, the sentence with its pinyin and meaning, Next
  Widget _after(GItem it, bool ok, VoidCallback next) {
    final p = Th.pal(context);
    final t = app.t;
    final py = it.d.zp?.replaceAll(_gramBraceRe, '');
    return LiveSheet(
      lines: [
        Semantics(
          liveRegion: true,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  ok ? t.gramRight : (it.kind == 'gap' ? '${t.gramWrong} ${it.opts[it.ans]}' : t.gramWrong),
                  style: F.s(18, w: FontWeight.w800, c: ok ? p.good : p.bad, h: 1.3),
                ),
              ),
              Spk(it.d.z, size: 34),
              PhraseMic(target: it.d.z, pinyin: py, translation: _tr(it.d), size: 34),
            ],
          ),
        ),
        const SizedBox(height: 6),
        _marked(it.d.z, it.p, F.s(18, w: FontWeight.w600, c: p.fg, family: F.zh, h: 1.45), ok ? p.good : Th.of(context).acc),
        if ((py ?? '').isNotEmpty) Text(py!, style: F.s(14, c: p.soft, h: 1.4)),
        if (_tr(it.d).isNotEmpty) Text(_tr(it.d), style: F.s(14, c: p.soft, h: 1.4)),
      ],
      button: MainBtn(t.next, wide: true, radius: 28, big: true, onTap: next),
    );
  }

  String _tr(Word d) => d.t[app.vocab.lang] ?? d.t['en'] ?? d.t['id'] ?? '';

  /// the round's end: the score, what Laoshi would do about the misses, every pattern with its strength
  Widget _end(BuildContext context, List<GItem> items) {
    final d = app.dna;
    final lang = app.vocab.lang;
    final pts = {for (final it in items) it.p.id: it.p}.values.toList();
    final missed = {
      for (final it in items)
        if (it.ok == false) it.p.id: it.p,
    }.values.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        ScoreHero(value: right, max: items.length, verdict: d.outOf(items.length)),
        LaoshiAdvice(
          head: missed.isEmpty ? d.headAll : d.headOpen(gramName(missed.first, lang)),
          items: [
            for (final x in missed.take(3))
              (
                han: '语',
                title: gramName(x, lang),
                sub: x.formula,
                onTap: () {
                  setState(() {
                    run = null;
                    pt = x;
                  });
                  _top();
                },
              ),
          ],
        ),
        CalmH(app.t.gram),
        CalmList([for (final x in pts) CalmRow(title: gramName(x, lang), trailing: StrengthDots(gramStrength(x.id)))]),
      ],
    );
  }
}

/// true while a point's page or a round's end is open: its own button stands where the tab bar was
final gramSubPage = ValueNotifier<bool>(false);

/// the category names (a map in the texts)
class L10t {
  static String cat(String c) {
    return '${app.t.gramCat[c] ?? c}';
  }
}
