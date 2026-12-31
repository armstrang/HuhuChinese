/// The word list (redrawn 28 Dec 2026, Josh: "tampilannya masih jelek"): the same head as the grammar book (the levels in one
/// row, how far the learner is on the ground, one button), then the words a line each: the hanzi in the colour of its tones,
/// its pinyin, what it means, how strong it is. A tap opens a word: the sentence it lives in, the microphone, writing.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/mastery.dart';
import '../data/pinyin.dart';
import '../data/words.dart';
import '../i18n/l10.dart';
import 'calm_kit.dart';
import 'focus.dart';
import 'glass.dart';
import 'gram_kit.dart' show StrengthDots;
import 'icons.dart';
import 'kit.dart' show FillBar, GoBtn, Hit48, Tonal;
import 'keyboard.dart';
import 'level_lock.dart';
import 'live.dart' show lowRoom;
import 'stage.dart' show NoPager;
import 'theme.dart';
import 'widgets.dart';
import 'word_ui.dart';
import 'write_sheet.dart' show WriteBtn;

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});
  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  final _q = TextEditingController(text: app.q);
  final _scroll = ScrollController();
  final _heads = <int, GlobalKey>{};
  final _inView = ValueNotifier<int?>(null);

  /// the words standing open (kept while the screen lives: a row that scrolls away comes back as it was)
  final _open = <String>{};

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_whichUnit);
  }

  /// where each unit's divider sits in the list (scroll offset at which it reaches the floating title), noted while
  /// it is on screen: the list drops rows that scrolled far away, so their positions are kept here
  final _at = <int, double>{};
  String _atFor = '';

  /// the unit whose divider has passed under the floating title (the one before the first divider still below it)
  void _whichUnit() {
    if (!mounted) return;
    if (app.unit != 0 || app.q.isNotEmpty || !_scroll.hasClients) {
      _inView.value = null;
      return;
    }
    final sig = '${app.level}|${app.weak}|${app.vocab.levels.length}';
    if (sig != _atFor) {
      _atFor = sig;
      _at.clear();
    }
    final top = MediaQuery.paddingOf(context).top + 64;
    final off = _scroll.offset;
    for (final e in _heads.entries) {
      final b = e.value.currentContext?.findRenderObject() as RenderBox?;
      if (b == null || !b.attached || !b.hasSize) continue;
      _at[e.key] = off + b.localToGlobal(Offset.zero).dy - top;
    }
    int? above, below;
    for (final e in _at.entries) {
      if (e.value <= off) {
        if (above == null || e.key > above) above = e.key;
      } else if (below == null || e.key < below) {
        below = e.key;
      }
    }
    _inView.value = above ?? (below != null && below > 1 ? below - 1 : null);
  }

  Timer? _debounce;
  int _top = app.scrollTop;

  @override
  void dispose() {
    _debounce?.cancel();
    app.stopSpeaking();
    _q.dispose();
    _scroll.dispose();
    _inView.dispose();
    super.dispose();
  }

  final _field = GlobalKey();

  /// little room over the keyboard: the search goes up under the title, so the words it found are in sight below it
  void _showFound() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final b = _field.currentContext?.findRenderObject() as RenderBox?;
    if (!mounted || b == null || !b.attached || !_scroll.hasClients || lowRoom(context) || !KeyboardRoom.tight(context)) return;
    final up = b.localToGlobal(Offset.zero).dy - MediaQuery.paddingOf(context).top - 60;
    if (up > 8) scrollSoft(_scroll, _scroll.offset + up, motion(context, MD.step), curve: Curves.easeOut);
  });

  void _onSearchChanged(String v) {
    _debounce?.cancel();
    if (v.isEmpty) {
      app.q = '';
      app.shown = 60;
      app.changed();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 60), () {
      _debounce = null;
      if (!mounted) return;
      app.q = v;
      app.shown = 60;
      app.changed();
      _showFound();
    });
  }

  static final _latinOnly = RegExp(r'^[\u0000-ɏḀ-ỿ\s]*$');

  void _clear() {
    _debounce?.cancel();
    _debounce = null;
    _q.clear();
    app.q = '';
    app.shown = 60;
    app.changed();
  }

  @override
  Widget build(BuildContext context) {
    final t = app.t;
    if (_debounce == null && _q.text != app.q) {
      _q.value = TextEditingValue(text: app.q, selection: TextSelection.collapsed(offset: app.q.length));
    }
    if (_top != app.scrollTop) {
      _top = app.scrollTop;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) scrollSoft(_scroll, 0, motion(context, MD.step), curve: Curves.easeOut);
      });
    }
    // a search or one unit: the title says only the screen's name again
    if (_inView.value != null && (app.unit != 0 || app.q.isNotEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _whichUnit());
    }
    final q = app.q.trim().toLowerCase();
    final qp = _latinOnly.hasMatch(app.q) ? plain(app.q) : '';
    var list = q.isNotEmpty
        ? app.vocab.data.where((d) => d.key.contains(q) || (qp.isNotEmpty && d.key.contains(qp))).toList()
        : app.pool();
    if (app.weak) list = list.where((d) => app.lvl(d) < maxL).toList();
    final total = list.length;
    final shown = list.take(app.shown).toList();
    final low = lowRoom(context);
    final side = low ? 14.0 : ScenePage.sideOf(context);
    // a heading where a unit begins (one unit has one, a search says what it found), then its words
    final rows = <Object>[];
    int? last;
    for (final d in shown) {
      if (q.isEmpty && d.u != last) rows.add(d.u);
      last = d.u;
      rows.add(d);
    }
    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [Capsule(title: t.list), const SizedBox(height: 8), const _Levels()],
    );
    final body = CustomScrollView(
      controller: _scroll,
      slivers: [
        if (!low) SliverToBoxAdapter(child: SceneTop(side: side, gap: 44, mark: 'bridge', head: head, ground: const _Ground())),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(side, low ? MediaQuery.paddingOf(context).top + 14 : 0, side, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _tools(context),
                if (q.isEmpty) ...[const SizedBox(height: 8), const _UnitRail()],
                if (q.isNotEmpty) CalmH(t.results(app.fmt(total), app.q)),
              ],
            ),
          ),
        ),
        if (total == 0)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(t.empty, textAlign: TextAlign.center, style: F.s(16, c: Th.pal(context).soft)),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: side),
            sliver: SliverList.builder(
              itemCount: rows.length,
              itemBuilder: (c, i) => switch (rows[i]) {
                final int unit => _UnitHead(unit, key: _heads.putIfAbsent(unit, GlobalKey.new)),
                final Word d => WordLine(
                  d,
                  key: ValueKey(d.id),
                  first: i == 0 || rows[i - 1] is int,
                  last: i == rows.length - 1 || rows[i + 1] is int,
                  open: _open.contains(d.id),
                  showLevel: q.isNotEmpty,
                  hide: app.hide,
                  onTap: () => setState(() => _open.contains(d.id) ? _open.remove(d.id) : _open.add(d.id)),
                ),
                _ => const SizedBox.shrink(),
              },
            ),
          ),
        if (total > app.shown)
          SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Tonal(
                  label: t.more((total - app.shown).clamp(0, 60)),
                  onTap: () {
                    app.shown += 60;
                    app.changed();
                  },
                ),
              ),
            ),
          ),
        SliverToBoxAdapter(child: _Foot(bottom: MediaQuery.paddingOf(context).bottom + 28)),
      ],
    );
    return Stack(
      children: [
        low ? LowHalves(head: head, ground: const _Ground(), paper: body) : body,
        // the floating title names the unit in view while every unit shows
        ValueListenableBuilder<int?>(
          valueListenable: _inView,
          builder: (c, iu, _) => FloatTitle(
            controller: _scroll,
            split: true,
            title: iu == null ? t.list : '${t.list} · ${t.unit} ${iu.toString().padLeft(2, '0')}',
          ),
        ),
      ],
    );
  }

  /// the search, and beside it what the list leaves out: the meanings, the words already mastered
  Widget _tools(BuildContext context) {
    final p = Th.pal(context), t = app.t, f = app.flat;
    return Row(
      children: [
        Expanded(
          child: Glass(
            radius: 999,
            child: Row(
              children: [
                Padding(padding: const EdgeInsets.only(left: 16, right: 8), child: Icon2(I.search, size: 18, color: p.soft)),
                Expanded(
                  child: TextField(
                    key: _field, // (the phone turned: the field moves and keeps the keyboard)
                    controller: _q,
                    onChanged: _onSearchChanged,
                    style: F.s(16, c: p.fg),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: t.search,
                      hintStyle: F.s(16, c: p.soft),
                      hintMaxLines: 1,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                if (_q.text.isNotEmpty || app.q.isNotEmpty)
                  Press(
                    label: t.close,
                    onTap: _clear,
                    child: SizedBox(width: 48, height: 48, child: Center(child: Icon2(I.close, size: 16, color: p.soft))),
                  )
                else
                  const SizedBox(width: 14),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        _Toggle(
          on: app.hide,
          label: t.hide_,
          child: (c) => Icon2(app.hide ? I.eyeOff : I.eye, size: 21, color: c),
          onTap: () {
            app.hide = !app.hide;
            if (app.hide) app.toast(f.hideOn);
            app.changed();
          },
        ),
        const SizedBox(width: 8),
        _Toggle(
          on: app.weak,
          label: t.weak,
          child: (c) => StrengthDots(1, ink: c),
          onTap: () {
            app.weak = !app.weak;
            app.shown = 60;
            if (app.weak) app.toast(f.weakOn);
            app.changed();
          },
        ),
      ],
    );
  }
}

/// every level in one row, one tap each, as in the grammar book and on the Chapter Map (more than six: the menu)
class _Levels extends StatelessWidget {
  const _Levels();
  @override
  Widget build(BuildContext context) {
    final levels = app.vocab.levels;
    if (levels.length > 6) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: HeadPill(
          label: '${app.t.pickLv}: HSK ${app.level}',
          onTap: () => openLevelMenu(context),
          child: Text('HSK ${app.level}', style: F.s(16, w: FontWeight.w700, c: Th.of(context).acc)),
        ),
      );
    }
    return LevelRow(
      lead: 'HSK',
      items: [for (final l in levels) (l, '$l', levelSay(l))],
      locked: app.closedLevels,
      at: app.level,
      onPick: (l) {
        if (l != app.level) app.setLevel(l);
        app.scrollTop++;
        app.changed();
      },
    );
  }
}

/// on the ground: how many of these words are mastered, and the button that practises them
class _Ground extends StatelessWidget {
  const _Ground();
  @override
  Widget build(BuildContext context) {
    final g = Th.pal(context), t = app.t, f = app.flat;
    final u = app.unit;
    final s = app.summary(u == 0 ? app.by(app.level) : app.unitItems(u));
    return CountAct(
      words: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(f.wordsOf(s.mature, s.n), style: F.s(25, w: FontWeight.w700, c: g.fg, h: 1.2, ls: -.3, feat: F.tab)),
            Text(f.strong(u == 0 ? 'HSK ${app.level}' : '${t.unit} ${u.toString().padLeft(2, '0')}'), style: F.s(14, c: g.soft, h: 1.4)),
            const SizedBox(height: 10),
            FillBar(value: s.n == 0 ? 0 : s.mature / s.n, height: 6),
          ],
        ),
      ),
      act: !app.levelOpen(app.level) ? LockBtn(app.level) : GoBtn(
        label: app.dna.practise,
        short: true,
        onTap: () {
          app.setRun(unit: u);
          app.go('card');
        },
      ),
    );
  }
}

/// the units of the level as one row: every unit, or one of them, in one tap
class _UnitRail extends StatelessWidget {
  const _UnitRail();
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context), t = app.t;
    final units = app.vocab.units[app.level] ?? 1;
    return NoPager(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          children: [
            for (var u = 0; u <= units; u++)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Press(
                  onTap: () {
                    if (app.unit != u) app.setUnit(u);
                  },
                  scale: .94,
                  selected: app.unit == u,
                  label: u == 0 ? t.allU : '${t.unit} $u',
                  child: Hit48(
                    Container(
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 40),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: app.unit == u ? p.pick : p.cardC,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: app.unit == u ? p.pick : p.line),
                      ),
                      child: Text(
                        u == 0 ? t.allShort : u.toString().padLeft(2, '0'),
                        style: F.s(14, w: FontWeight.w700, c: app.unit == u ? p.onPick : p.fg, feat: F.tab),
                      ),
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

/// where a unit begins: its number, how much of it is learned
class _UnitHead extends StatelessWidget {
  final int u;
  const _UnitHead(this.u, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final s = app.summary(app.unitItems(u));
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 20, 6, 10),
      child: MergeSemantics(
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text('${app.t.unit} ${u.toString().padLeft(2, '0')}', style: F.s(16, w: FontWeight.w700, c: p.fg)),
              ),
            ),
            Text(app.pctTxt(s.p), style: F.s(14, w: FontWeight.w600, c: p.soft, feat: F.tab)),
          ],
        ),
      ),
    );
  }
}

/// a round switch beside the search: filled while it is on
class _Toggle extends StatelessWidget {
  final bool on;
  final String label;
  final Widget Function(Color ink) child;
  final VoidCallback onTap;
  const _Toggle({required this.on, required this.label, required this.child, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Press(
      onTap: onTap,
      scale: .92,
      selected: on,
      label: label,
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: on ? p.pick : p.cardC, shape: BoxShape.circle, border: Border.all(color: on ? p.pick : p.line)),
        child: child(on ? p.onPick : p.fg),
      ),
    );
  }
}

/// a word on one line of the unit's paper; open: its sentence, with the microphone and the writing
class WordLine extends StatelessWidget {
  final Word d;
  final bool first, last, open, showLevel, hide;
  final VoidCallback onTap;
  const WordLine(
    this.d, {
    super.key,
    this.first = true,
    this.last = true,
    this.open = false,
    this.showLevel = false,
    this.hide = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context), t = app.t;
    final s = app.lvl(d), e = app.lm.stats[d.id];
    const r = Radius.circular(18);
    final how = s < 0 || e == null || e.length < 2 ? L10.text(t.band['none']) : t.stTxt(s, e[0], e[1]);
    Widget veil(Widget w) => hide ? Veil(child: w) : w;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.cardC,
        borderRadius: BorderRadius.vertical(top: first ? r : Radius.zero, bottom: last ? r : Radius.zero),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!first) Padding(padding: const EdgeInsets.only(left: 16), child: Container(height: 1, color: p.line)),
          Press(
            onTap: onTap,
            scale: .985,
            wash: true,
            child: Semantics(
              expanded: open,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Hz(d, size: 25, weight: FontWeight.w700, family: F.hz),
                              Py(d, size: 16, weight: FontWeight.w600),
                              if (showLevel) Text('HSK ${d.l}', style: F.s(14, c: p.soft)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          veil(MeanText(app.m(d), size: 16)),
                        ],
                      ),
                    ),
                    Spk(d.h, pinyin: d.p, size: 34),
                    Semantics(
                      label: how,
                      child: SizedBox(width: 40, child: Center(child: StrengthDots(s < 0 ? 0 : (s < 7 ? 1 : (s < 14 ? 2 : 3))))),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SoftSize(
            child: !open
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 8, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: d.z.isEmpty
                              ? Text(how, style: F.s(14, c: p.soft, h: 1.4))
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ExampleText(d, size: 20),
                                    ZpText(d),
                                    const SizedBox(height: 2),
                                    veil(Text(app.tr(d), style: F.s(16, c: p.soft, h: 1.4))),
                                  ],
                                ),
                        ),
                        Row(
                          children: [if (d.z.isNotEmpty) Mic(d, size: 34), WriteBtn(d.h, pinyin: d.p, meaning: app.m1(d), size: 34)],
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// the tone legend and the data note under the list
class _Foot extends StatelessWidget {
  final double bottom;
  const _Foot({required this.bottom});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t;
    const tones = [('妈', 'mā'), ('麻', 'má'), ('马', 'mǎ'), ('骂', 'mà'), ('吗', 'ma')];
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 26, 16, bottom),
      child: Column(
        children: [
          Semantics(
            label: t.toneL,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                for (var i = 0; i < 5; i++)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: tones[i].$1,
                          style: F.s(14, w: FontWeight.w900, family: F.hz, c: p.t(i + 1)),
                        ),
                        TextSpan(text: ' ${tones[i].$2} ${i < 4 ? t.tone(i + 1) : t.neutral}'),
                      ],
                    ),
                    style: F.s(12, c: p.soft),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            t.foot.replaceAll('{src}', 'hsk30'),
            textAlign: TextAlign.center,
            style: F.s(12, c: p.mute, h: 1.45),
          ),
        ],
      ),
    );
  }
}

