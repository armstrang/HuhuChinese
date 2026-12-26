/// The culture notes of the Chapter Map (24 Dec 2026, redrawn as pages): one note each, its hanzi large on the painting,
/// and the list of all of them, so a note is found again without looking for its scroll.
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/syllabus.dart';
import '../app/syllabus_i18n.dart';
import '../app/syllabus_content.dart' show sceneFor;
import 'calm_kit.dart';
import 'flat.dart' show SunPlace;
import 'icons.dart';
import 'glass.dart';
import 'kit.dart' show Hit48, Paper;
import 'sky.dart' show PaintedSky;
import 'theme.dart';
import 'word_ui.dart' show speak;

/// a note's place: an HSK level (1–6) or a BCT book (1 = A, 2 = B), and its phase (0–3)
typedef NoteAt = ({int lv, int phase, bool bct});

String noteKey(NoteAt n) => n.bct ? 'b${n.lv == 2 ? 'b' : 'a'}-${n.phase}' : 'h${n.lv}-${n.phase}';

/// a title "Etika Sumpit (筷子礼仪)" in its two parts
(String, String) noteName(String title) {
  final m = RegExp(r'^(.*?)\s*[（(]([^）)]*)[）)]\s*$').firstMatch(title);
  return m == null ? (title, '') : (m.group(1)!, m.group(2)!);
}

/// the phase's chapters are all done
bool noteOpen(NoteAt n) => n.bct
    ? SyllabusEngine.bctProgressFor(app, n.lv == 2 ? 'b' : 'a').where((m) => m.mod.phase == n.phase).every((m) => m.mastered)
    : SyllabusEngine.progressFor(app, n.lv).where((c) => c.ch.phase == n.phase).every((c) => c.mastered);

void openNote(BuildContext context, NoteAt n, {bool fromList = false}) {
  SyllabusEngine.openChest(app, noteKey(n));
  Navigator.of(context).push<void>(
    MaterialPageRoute(settings: const RouteSettings(name: 'note'), builder: (_) => NotePage(n, fromList: fromList)),
  );
}

Widget _onSky(BuildContext context, Widget page) => Scaffold(
  backgroundColor: Th.pal(context).bg,
  body: Stack(fit: StackFit.expand, children: [const PaintedSky(live: false), page]),
);

/// the building the note stands after on the map: its phase's last chapter
String _placeOf(NoteAt n) {
  final tag = n.bct
      ? SyllabusEngine.bctModulesFor(app, n.lv == 2 ? 'b' : 'a').where((m) => m.phase == n.phase).lastOrNull?.sealZh
      : SyllabusEngine.chaptersFor(app, n.lv).where((c) => c.phase == n.phase).lastOrNull?.zhTag;
  return sceneFor(tag ?? '').name;
}

class NotePage extends StatelessWidget {
  final NoteAt at;
  final bool fromList;
  const NotePage(this.at, {super.key, this.fromList = false});

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final m = app.mapc;
    final copy = SyllabusCopy(app.lang);
    final (title, body) = copy.cultureGift(at.lv, at.phase, bct: at.bct);
    final (name, han) = noteName(title);
    void out() => Navigator.of(context).pop();
    return _onSky(
      context,
      CalmPage(
        title: m.notesT,
        onBack: out,
        art: SunPlace(_placeOf(at)),
        bottom: BottomAct(
          label: m.noteDone,
          onTap: out,
          link: fromList ? null : m.notesAll,
          onLink: fromList
              ? null
              : () => Navigator.of(context).pushReplacement<void, void>(
                  MaterialPageRoute(settings: const RouteSettings(name: 'notes'), builder: (_) => const NotesPage()),
                ),
        ),
        children: [
          Semantics(
            header: true,
            child: Text(name, textAlign: TextAlign.center, style: F.s(25, w: FontWeight.w700, c: p.fg, h: 1.2)),
          ),
          if (han.isNotEmpty)
            Center(
              child: Press(
                onTap: app.canSpeak() ? () => speak(han) : null,
                label: han,
                child: Hit48(Text(han, textAlign: TextAlign.center, locale: const Locale('zh', 'CN'), style: F.s(20, family: F.hz, w: FontWeight.w600, c: p.soft, h: 1.2))),
              ),
            )
          else
            const SizedBox(height: 14),
          Paper(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Text(body, style: F.s(17, c: p.fg, h: 1.55)),
          ),
        ],
      ),
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final m = app.mapc;
    final copy = SyllabusCopy(app.lang);
    // the learner's own level first, then the ones below; BCT shows its two books
    final groups = app.bctMode
        ? [for (final b in [1, 2]) (b, true, 'BCT ${b == 2 ? 'B' : 'A'}')]
        : [for (var l = app.lm.baseLevel().clamp(1, 6); l >= 1; l--) (l, false, 'HSK $l')];
    return _onSky(
      context,
      CalmPage(
        title: m.notesT,
        onBack: () => Navigator.of(context).pop(),
        children: [
          for (final (lv, bct, tag) in groups) ...[
            CalmH(tag),
            CalmList([
              for (var ph = 0; ph < 4; ph++)
                () {
                  final at = (lv: lv, phase: ph, bct: bct);
                  if (!noteOpen(at)) {
                    return CalmRow(
                      title: bct ? copy.bctPhaseName(ph) : copy.phaseName(ph),
                      sub: m.noteNext,
                      trailing: Icon2(I.lock, size: 17, color: p.soft),
                    );
                  }
                  final (name, han) = noteName(copy.cultureGift(lv, ph, bct: bct).$1);
                  return CalmRow(
                    title: name,
                    sub: han,
                    onTap: () {
                      openNote(context, at, fromList: true);
                      setState(() {});
                    },
                  );
                }(),
            ]),
          ],
        ],
      ),
    );
  }
}
