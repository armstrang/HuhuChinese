/// v14 · hidup (Josh: "too many units, people are lazy to tap; everyone wants it instant and measured"): Quiz and Cards
/// start at once on every unit of the level. One quiet line under the title says what the round is ("HSK 2 · Arti ·
/// 10 soal"); a tap on it opens the 'Atur' sheet: the question type, the level, every unit or one of them, and the
/// round's length. Start applies it and begins a new round.
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/haptics.dart';
import 'calm_kit.dart';
import 'flat.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'level_lock.dart';
import 'run_view.dart' show qtFlat, qtNames;
import 'sheet.dart';
import 'theme.dart';

/// the line under the Quiz / Cards title: what this round is, and the way to change it
class ScopeChip extends StatelessWidget {
  final String mode; // quiz | card
  const ScopeChip({super.key, required this.mode});
  @override
  Widget build(BuildContext context) {
    final t = app.t;
    final quiz = mode == 'quiz';
    final qt = qtNames();
    final parts = [
      'HSK ${app.trainLevel}',
      if (app.qUnit != 0 && app.trainLevel == app.level) '${t.unit} ${app.qUnit}',
      if (quiz) (qt[app.qType] ?? qt['m']!).$1,
      quiz ? t.tuneQs(app.qN) : t.tuneCs(app.cN),
    ];
    final text = parts.join(' · ');
    return Press(
      onTap: () => openTune(context, mode),
      scale: .96,
      label: '${quiz ? t.tuneT : t.tuneTc}: $text',
      child: Glass(
        radius: 999,
        height: 40,
        padding: const EdgeInsets.fromLTRB(8, 0, 12, 0),
        // inside the glass the page's ink applies again (the line sits on the painting)
        child: Builder(
          builder: (c) {
            final p = Th.pal(c);
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (quiz) ...[
                  FlatIcon(qtFlat(app.qType).$1, pig: qtFlat(app.qType).$2, size: 20),
                  const SizedBox(width: 6),
                ] else
                  const SizedBox(width: 6),
                Text(
                  text,
                  maxLines: 1,
                  style: F.s(13.5, w: FontWeight.w600, c: p.fg, feat: F.tab),
                ),
                const SizedBox(width: 6),
                Icon2(I.chev, size: 13, color: p.mute),
              ],
            );
          },
        ),
      ),
    );
  }
}

Future<void> openTune(BuildContext context, String mode) => openSheet(context, name: 'tune', (c) => _Tune(mode: mode));

/// one thing to choose, as a small card of its own
class _Cell extends StatelessWidget {
  final bool on;
  final String say;
  final VoidCallback onTap;
  final Widget child;
  const _Cell({required this.on, required this.say, required this.onTap, required this.child});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Press(
      onTap: () {
        Hx.tick();
        onTap();
      },
      scale: .95,
      selected: on,
      label: say,
      child: AnimatedContainer(
        duration: motion(context, MD.base),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: p.cardC,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: on ? p.sky.primary : p.line, width: on ? 2 : 1),
        ),
        child: child,
      ),
    );
  }
}

Widget _grid(int cols, double h, List<Widget> kids) => GridView(
  shrinkWrap: true,
  padding: EdgeInsets.zero,
  physics: const NeverScrollableScrollPhysics(),
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: 8, crossAxisSpacing: 8, mainAxisExtent: h),
  children: kids,
);

/// the kinds of question with their pictures, three beside each other (HSK and BCT alike); when one is left over, the
/// first (the mix) stands above the others, as wide as the sheet
class KindGrid extends StatelessWidget {
  /// key · name · what is read out
  final List<(String, String, String)> kinds;
  final String at;
  final ValueChanged<String> onPick;
  const KindGrid({super.key, required this.kinds, required this.at, required this.onPick});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.8);
    final rest = kinds.toList();
    final top = rest.length % 3 == 1 ? rest.removeAt(0) : null;
    Widget cell((String, String, String) k, Widget child) => _Cell(on: at == k.$1, say: k.$3, onTap: () => onPick(k.$1), child: child);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (top != null) ...[
          SizedBox(
            height: 36 + 20 * scale,
            child: cell(
              top,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FlatIcon(qtFlat(top.$1).$1, pig: qtFlat(top.$1).$2, size: 26),
                  const SizedBox(width: 10),
                  Text(top.$2, style: F.s(16, w: FontWeight.w700, c: p.fg)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        _grid(3, 54 + 22 * scale, [
          for (final k in rest)
            cell(
              k,
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FlatIcon(qtFlat(k.$1).$1, pig: qtFlat(k.$1).$2, size: 28),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(k.$2, maxLines: 1, style: F.s(14, w: FontWeight.w700, c: p.fg)),
                  ),
                ],
              ),
            ),
        ]),
      ],
    );
  }
}

class _Tune extends StatefulWidget {
  final String mode;
  const _Tune({required this.mode});
  @override
  State<_Tune> createState() => _TuneState();
}

class _TuneState extends State<_Tune> {
  late int _lv = app.trainLevel;
  late int _unit = _lv == app.level ? app.qUnit : 0;
  late int _n = widget.mode == 'quiz' ? app.qN : app.cN;
  late String _type = app.qType;

  bool get _quiz => widget.mode == 'quiz';

  /// (cards opened from the word list: every level, as there)
  bool _free(int l) => app.listRun || app.levelOpen(l);

  void _go() {
    Hx.tick();
    if (_lv != app.level) app.setLevel(_lv);
    app.setRun(unit: _unit, n: _quiz ? _n : null, c: _quiz ? null : _n, type: _quiz ? _type : null);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final qt = qtNames();
    final levels = app.vocab.levels.toList();
    final units = app.vocab.units[_lv] ?? 1;
    final sizes = _quiz ? App.qSizes : App.cSizes;
    // large text: fewer, taller cells
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.8);
    Widget label(String s) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 16, 2, 8),
      child: Semantics(header: true, child: Text(s, style: F.s(16, w: FontWeight.w700, c: p.fg))),
    );
    Widget cell({required bool on, required String say, required VoidCallback onTap, required Widget child}) =>
        _Cell(on: on, say: say, onTap: () => setState(onTap), child: child);
    String unitSay(int u) {
      final s = app.summary(u == 0 ? app.by(_lv) : app.by(_lv).where((d) => d.u == u).toList());
      return u == 0 ? '${t.allU}, ${app.pctTxt(s.p)}' : '${t.unit} $u, ${app.pctTxt(s.p)}';
    }

    return SheetBody(
      icon: _quiz ? (FI.quiz, Pig.cin) : (FI.cards, Pig.az),
      title: _quiz ? t.tuneT : t.tuneTc,
      children: [
        if (_quiz) ...[
          const SizedBox(height: 4),
          KindGrid(kinds: [for (final e in qt.entries) (e.key, e.value.$1, '${e.value.$1}. ${e.value.$2}')], at: _type, onPick: (k) => setState(() => _type = k)),
          // Sharp Ear: words that sound alike, a practice of its own (ear_screen.dart)
          const SizedBox(height: 8),
          CalmList([
            CalmRow(
              icon: (FI.ears, Pig.mal),
              title: t.earTune,
              sub: t.earTuneSub,
              onTap: () {
                Navigator.of(context).maybePop();
                app.go('ear');
              },
            ),
          ]),
        ],
        label(t.tuneLv),
        SegPill(
          items: [for (final l in levels) '$l'],
          locked: {for (final (i, l) in levels.indexed) if (!_free(l)) i},
          say: [for (final l in levels) _free(l) ? 'HSK $l' : levelSay(l)],
          selected: levels.indexOf(_lv).clamp(0, levels.length - 1),
          label: t.tuneLv,
          wide: true,
          height: 44,
          onSelect: (i) {
            if (!_free(levels[i])) return openLevelLock(context, levels[i]);
            setState(() {
              if (levels[i] != _lv) _unit = 0;
              _lv = levels[i];
            });
          },
        ),
        label(t.tuneFrom),
        // a few units stand in one bar, more of them in a grid
        if (units < 6 && scale < 1.3)
          SegPill(
            items: [app.flat.allU, for (var u = 1; u <= units; u++) '$u'.padLeft(2, '0')],
            say: [for (var u = 0; u <= units; u++) unitSay(u)],
            selected: _unit.clamp(0, units),
            label: t.tuneFrom,
            wide: true,
            height: 44,
            onSelect: (i) => setState(() => _unit = i),
          )
        else ...[
          SizedBox(
            height: 26 + 22 * scale,
            child: cell(on: _unit == 0, say: unitSay(0), onTap: () => _unit = 0, child: Text(t.allU, style: F.s(16, w: FontWeight.w700, c: p.fg))),
          ),
          const SizedBox(height: 8),
          _grid(scale >= 1.3 ? 4 : 6, 26 + 22 * scale, [
            for (var u = 1; u <= units; u++)
              cell(
                on: _unit == u,
                say: unitSay(u),
                onTap: () => _unit = u,
                child: Text('$u'.padLeft(2, '0'), maxLines: 1, style: F.s(16, w: FontWeight.w700, c: p.fg, feat: F.tab)),
              ),
          ]),
        ],
        label(_quiz ? app.mapc.lenQ : t.tuneLen),
        SegPill(
          items: [for (final n in sizes) _quiz ? '$n' : t.tuneCs(n)],
          selected: sizes.indexOf(_n).clamp(0, sizes.length - 1),
          label: t.tuneLen,
          wide: true,
          height: 44,
          onSelect: (i) => setState(() => _n = sizes[i]),
        ),
        const SizedBox(height: 20),
        GoBtn(label: t.tuneGo, wide: true, onTap: _go),
      ],
    );
  }
}
