/// The pieces of a grammar point shared by the book, the chapter page and the BCT module (Josh, 23 Dec 2026, mocks p6,
/// r01, r02): the sentence first, one explanation, nothing said twice.
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/grammar.dart';
import 'calm_kit.dart';
import 'glass.dart';
import 'icons.dart';
import 'py_scope.dart';
import 'theme.dart';
import 'word_kind.dart';
import 'word_ui.dart' show PhraseMic, Spk;

const _zh = Locale('zh', 'CN');
const _han = r'\u4e00-\u9fff';
final _tail = RegExp('\\s*[:：]\\s*[$_han……、,，/ +]+\$');
final _row = RegExp('^([$_han…]+(?:\\s*/\\s*[$_han…]+)*)\\s*(?:=|:|untuk|for|is for|ใช้กับ|ใช้|คือ|cho|dùng cho|là)?\\s*(.+)\$');
final _notThis = RegExp('([$_han…]+[。？]?),?\\s*(?:bukan|not|ไม่ใช่|không phải)\\s*([$_han…]+[。？]?)');
final _hanRun = RegExp('[$_han]+');

/// a point's name without the hanzi that its formula shows anyway
String gramName(GPoint x, String lang) => x.title(lang).replaceFirst(_tail, '');

/// a point's name over a gap whose word is [right]: it never says that word (29 Dec 2026: "Sejak … sampai sekarang: 以来"
/// stood over 自去年＿＿)
String gramNameOver(GPoint x, String lang, String right) {
  final whole = x.title(lang);
  return whole.contains(right) ? gramName(x, lang).replaceAll(right, '＿＿') : whole;
}

/// "不 for now, 没 for what did not happen, 别 = don't" as rows: a hanzi and what it is for (null: a plain sentence)
List<(String, String)>? gramRules(String text) {
  final parts = text.replaceFirst(RegExp(r'[.。]\s*$'), '').split(RegExp(r'[,;；]\s+'));
  if (parts.length < 2 || parts.length > 5) return null;
  final out = <(String, String)>[];
  for (final s in parts) {
    final m = _row.firstMatch(s.trim());
    if (m == null || _hanRun.hasMatch(m[2]!) || m[2]!.contains(':')) return null;
    out.add((m[1]!, m[2]!.trim()));
  }
  return out;
}

/// what is right and what is wrong in a warning: (right, wrong, what it means or '')
(String, String, String)? gramRight(String warn) {
  final m = _notThis.firstMatch(warn);
  if (m == null) return null;
  final q = RegExp('^["“”]([^"“”]+)["“”]\\s*=').firstMatch(warn.trim());
  return (m[1]!, m[2]!, q?[1] ?? '');
}

/// the warning only says what the explanation has said already
bool gramSaid(String warn, String text) {
  final h = [for (final m in _hanRun.allMatches(warn)) m[0]!];
  return h.isNotEmpty && h.every(text.contains);
}

/// how strong a pattern is: 0 not practised, 1 begun, 2 growing, 3 strong
int gramStrength(String id) {
  final g = app.gprog, n = g.n(id);
  if (n == 0) return 0;
  if (g.held(id) && !g.due(id)) return 3;
  return n >= 3 && g.stab(id) >= 2 ? 2 : 1;
}

/// the hanzi of an example, each kind of word in its colour, the point's own words on the marker
class GramHan extends StatelessWidget {
  final GPoint x;
  final GEx e;
  final double size;
  const GramHan(this.x, this.e, {super.key, this.size = 20});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final keys = {
      for (var i = 0; i < x.parts.length; i++)
        if (x.parts[i].key) i + 1,
    };
    return Text.rich(
      TextSpan(
        children: [
          for (final w in e.w)
            TextSpan(
              text: w.h,
              style: w.punct ? null : TextStyle(color: kindInk(th.p, w.c), backgroundColor: keys.contains(w.slot) ? th.p.mark : null),
            ),
        ],
      ),
      locale: _zh,
      style: F.s(size, family: F.hz, w: FontWeight.w700, c: th.p.fg, h: 1.35),
    );
  }
}

/// an example: the sentence, its pinyin, what it means; a tap opens it word by word (and lets you say it)
class GramExample extends StatefulWidget {
  final GPoint x;
  final GEx e;
  final EdgeInsets padding;
  const GramExample(this.x, this.e, {super.key, this.padding = const EdgeInsets.fromLTRB(16, 13, 10, 13)});
  @override
  State<GramExample> createState() => _GramExampleState();
}

class _GramExampleState extends State<GramExample> {
  bool open = false;
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final e = widget.e;
    final lang = app.vocab.lang;
    final tr = e.tr[lang] ?? e.tr['en'] ?? '';
    return Padding(
      padding: widget.padding,
      child: Row(
        children: [
          Expanded(
            child: Press(
              onTap: () => setState(() => open = !open),
              scale: .99,
              selected: open,
              label: '${e.z}. ${e.py}. $tr',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!open) ...[
                    GramHan(widget.x, e),
                    if (e.py.isNotEmpty) Text(e.py, style: F.s(15, c: p.soft, h: 1.5)),
                  ] else
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        for (final w in e.w)
                          if (!w.punct)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  w.h,
                                  locale: _zh,
                                  style: F.s(
                                    20,
                                    family: F.hz,
                                    w: FontWeight.w700,
                                    c: kindInk(p, w.c),
                                    h: 1.3,
                                  ).copyWith(backgroundColor: _key(w) ? p.mark : null),
                                ),
                                if (w.py.isNotEmpty) Text(w.py, style: F.s(14, c: p.soft, h: 1.25)),
                                if ((w.g?[lang] ?? w.g?['en'] ?? '').isNotEmpty)
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 150),
                                    child: Text(w.g![lang] ?? w.g!['en']!, style: F.s(14, w: FontWeight.w600, c: p.fg, h: 1.3)),
                                  ),
                                if (w.c.isNotEmpty) Text(app.flat.kindOf(w.c), style: F.s(14, c: kindInk(p, w.c), h: 1.3)),
                              ],
                            ),
                      ],
                    ),
                  if (tr.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(tr, style: F.s(16, c: p.soft, h: 1.4)),
                  ],
                ],
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Spk(e.z, pinyin: e.py, size: 34),
              if (open) PhraseMic(target: e.z, pinyin: e.py, translation: tr, size: 34),
            ],
          ),
        ],
      ),
    );
  }

  bool _key(GTok w) => w.slot > 0 && w.slot <= widget.x.parts.length && widget.x.parts[w.slot - 1].key;
}

/// right 没有, wrong 不有, with what it means at the right; a warning without a wrong form stays a sentence
class GramWarn extends StatelessWidget {
  final String warn;
  const GramWarn(this.warn, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final r = gramRight(warn);
    if (r == null) return Text(pyInText(context, warn), locale: _zh, style: F.s(16, c: p.fg, h: 1.45));
    Widget side(Ic mark, String h, Color c, Color ink) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon2(mark, size: 17, color: c, width: 2.4),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(h, locale: _zh, style: F.s(20, family: F.hz, w: FontWeight.w700, c: ink, h: 1.3)),
              PyLine(h, size: 14),
            ],
          ),
        ),
      ],
    );
    return Semantics(
      label: warn,
      excludeSemantics: true,
      child: Wrap(
        spacing: 22,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          side(I.check, r.$1, p.good, p.fg),
          side(I.close, r.$2, p.bad, p.soft),
          if (r.$3.isNotEmpty) Text(r.$3, style: F.s(16, c: p.soft)),
        ],
      ),
    );
  }
}

/// the patterns of a chapter in one paper: the first open, the rest a line each
class GramList extends StatefulWidget {
  final List<GPoint> points;
  const GramList(this.points, {super.key});
  @override
  State<GramList> createState() => _GramListState();
}

class _GramListState extends State<GramList> {
  late String? open = widget.points.firstOrNull?.id;

  @override
  Widget build(BuildContext context) {
    final lang = app.lang;
    return CalmList([
      for (final x in widget.points)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CalmRow(
              title: x.formula,
              hanTitle: true,
              sub: PyScope.of(context) && hasHan(x.formula) ? '${pyOf(x.formula)}\n${pyInText(context, gramName(x, lang))}' : gramName(x, lang),
              open: open == x.id,
              onTap: () => setState(() => open = open == x.id ? null : x.id),
            ),
            SoftSize(
              child: open == x.id ? _body(context, x, lang) : const SizedBox(width: double.infinity),
            ),
          ],
        ),
    ]);
  }

  Widget _body(BuildContext context, GPoint x, String lang) {
    final th = Th.of(context);
    final p = th.p;
    final text = x.text(lang);
    final rules = gramRules(text);
    final warn = x.warn?[lang] ?? x.warn?['en'] ?? '';
    final e = x.eg.firstOrNull;
    final own = e == null ? x.own.firstOrNull : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (rules != null)
                for (final (h, s) in rules)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 42),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(h, locale: _zh, style: F.s(20, family: F.hz, w: FontWeight.w700, c: th.acc, h: 1.25)),
                              PyLine(h, size: 14),
                            ],
                          ),
                        ),
                        Expanded(child: Text(s, style: F.s(16, c: p.fg, h: 1.45))),
                      ],
                    ),
                  )
              else if (text.isNotEmpty)
                Text(pyInText(context, text), locale: _zh, style: F.s(16, c: p.fg, h: 1.45)),
              if (warn.isNotEmpty && !gramSaid(warn, text)) ...[const SizedBox(height: 10), GramWarn(warn)],
            ],
          ),
        ),
        if (e != null || own != null) ...[
          Padding(padding: const EdgeInsets.only(left: 16), child: Container(height: 1, color: p.line)),
          if (e != null)
            GramExample(x, e)
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 13, 10, 13),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(own!.zh, locale: _zh, style: F.s(20, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.35)),
                        if (own.py.isNotEmpty) Text(own.py, style: F.s(15, c: th.acc, h: 1.4)),
                        Text(own.tr[lang] ?? own.tr['en'] ?? '', style: F.s(16, c: p.soft, h: 1.4)),
                      ],
                    ),
                  ),
                  Spk(own.zh, pinyin: own.py, size: 34),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

/// three dots: how strong a pattern is
class StrengthDots extends StatelessWidget {
  final int n;
  final Color? ink;
  const StrengthDots(this.n, {super.key, this.ink});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    // three bars that climb (three dots in a row read as a menu button)
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            width: 5,
            height: 7.0 + 5 * i,
            margin: EdgeInsets.only(left: i == 0 ? 0 : 3),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), color: i < n ? ink ?? th.acc : (ink ?? th.p.fg).withValues(alpha: ink == null ? .13 : .3)),
          ),
      ],
    );
  }
}
