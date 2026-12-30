/// Pinyin for beginners (Josh, 28 Dec 2026: "HSK 1 dan 2 seharusnya ada pinyinnya semua, bukan hanzi aja atau double
/// hanzi"). A chapter page or lesson of HSK 1–2 (and BCT, which goes as they do) stands in a [PyScope] that is on: every
/// hanzi shown there has its pinyin, and nothing writes the same hanzi twice. Pieces ask [PyScope.of], pages set it once.
library;

import 'package:flutter/widgets.dart';

import '../app/app.dart';
import '../app/lesson.dart' show LessonLex, castLabel;
import '../app/lesson/aids.dart';
import 'glass.dart' show Th;
import 'theme.dart';

class PyScope extends InheritedWidget {
  final bool on;
  const PyScope({super.key, required this.on, required super.child});

  /// the scope a chapter of [level] (or a BCT module) wants
  PyScope.forLevel(int level, {super.key, bool bct = false, required super.child}) : on = pinyinAid(level, bct: bct) == Aid.always;

  static bool of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<PyScope>()?.on ?? false;

  @override
  bool updateShouldNotify(PyScope old) => old.on != on;
}

final _han = RegExp(r'[\u4E00-\u9FFF]');
bool hasHan(String s) => _han.hasMatch(s);

/// how [zh] is read: a word as the list has it, a sentence or a formula from its words
String pyOf(String zh) {
  if (!hasHan(zh)) return '';
  final lex = LessonLex.of(app);
  // a formula's slashes and brackets stand as they do in it: bù/méi, míngcí(shíjiān)
  return lex.byHan[zh]?.p ?? lex.pinyinOf(zh, capital: LessonLex.sentence(zh)).replaceAllMapped(RegExp('([/(（]) (?=\\S)'), (m) => m[1]!);
}

/// a word inside a sentence of the learner's language: 朋友 (péngyou)
String hanWithPy(String zh, {String? py}) => hasHan(zh) ? '$zh (${py ?? pyOf(zh)})' : zh;

final _runs = RegExp(r'[\u4E00-\u9FFF][\u4E00-\u9FFF…]*');
String _bare(String s) => s.toLowerCase().replaceAll(RegExp(r"[\s()'’,.…=:\-]"), '');

/// an explanation in the learner's language on a beginner's page: each Chinese piece in it is followed by its reading,
/// unless the text gives it already
String pyInText(BuildContext c, String s) {
  if (!PyScope.of(c) || !hasHan(s)) return s;
  final said = <String>{};
  return s.replaceAllMapped(_runs, (m) {
    final zh = m[0]!, py = pyOf(zh);
    if (_bare(s.substring(m.end)).startsWith(_bare(py)) || !said.add(zh)) return zh;
    return '$zh ($py)';
  });
}

/// a speaker's name in a line of the learner's language
String castNamed(BuildContext c, String id) {
  final n = castLabel(app, id);
  return PyScope.of(c) ? hanWithPy(n) : n;
}

/// the pinyin line under a Chinese text; nothing outside a beginner's page or under a text without hanzi
class PyLine extends StatelessWidget {
  final String zh;

  /// its own reading when there is one
  final String? py;
  final double size;
  final Color? color;
  final TextAlign? align;
  const PyLine(this.zh, {super.key, this.py, this.size = 16, this.color, this.align});
  @override
  Widget build(BuildContext context) {
    if (!PyScope.of(context) || !hasHan(zh)) return const SizedBox.shrink();
    final s = (py ?? '').isNotEmpty ? py! : pyOf(zh);
    final line = Text(s, textAlign: align, style: F.s(size, c: color ?? Th.of(context).p.soft, h: 1.35));
    // one word is never broken in two (large text under a small picture): it gets smaller
    return s.contains(' ') ? line : FittedBox(fit: BoxFit.scaleDown, alignment: align == TextAlign.center ? Alignment.center : Alignment.centerLeft, child: line);
  }
}
