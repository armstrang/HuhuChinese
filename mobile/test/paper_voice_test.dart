// The simulations' recordings (mobile/tool/make_mock_voice.py, 27 Dec 2026): the app and the tool give every heard line
// the same clip name; a page is heard from them.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xueci/app/app.dart';
import 'package:xueci/app/native.dart';
import 'package:xueci/app/paper.dart';
import 'package:xueci/app/voice_pack.dart';
import 'package:xueci/ui/paper.dart' show PaperScreen, paperSeed, splitLines;
import 'package:xueci/ui/splash.dart' show splashOn;

import 'paper_fix_test.dart' show bank, close, goKind, open, runOf, st;
import 'screens_test.dart' show loadFonts;

/// every line of the page that is heard, as paper.dart plays them
List<PLine> heard(PUnit u) => [
  if (u.k == 'pic' || u.k == 'tf')
    for (final q in u.qs) ...splitLines(q.z)
  else ...[
    ...u.say,
    if (paperTalks.contains(u.k))
      for (final q in u.qs) PLine('问', q.ask, ''),
  ],
];

const listenKinds = {'pq', 'pq2', 'pic', 'dq', 'dq2', 'dq4', 'mq', 'ml', 'tf'};

void main() {
  setUpAll(() async {
    splashOn = false;
    paperSeed = 7;
    await loadFonts();
  });
  tearDown(() {
    VoicePack.debugClips = null;
    Native.callTest = null;
  });

  test('every heard line of the bank has its row in content/mock/clips.tsv, under the name the app asks for', () {
    // a quoted field doubles its quotes (Python's csv)
    String un(String s) => s.startsWith('"') ? s.substring(1, s.length - 1).replaceAll('""', '"') : s;
    final rows = <String, String>{
      for (final ln in File('../content/mock/clips.tsv').readAsLinesSync().skip(1)) ln.split('\t').first: un(ln.split('\t').last),
    };
    final kotlin = RegExp(r'^[a-z0-9-]{1,40}$'); // VoicePack.kt plays only such names
    final used = <String>{};
    final b = bank();
    for (final l in [1, 2, 3, 4, 5, 6, 101, 102]) {
      var n = 0;
      for (final u in b.by[l]!.where((u) => listenKinds.contains(u.k))) {
        for (final x in heard(u)) {
          final c = VoicePack.paperClip(u.id, x.w, x.z);
          expect(kotlin.hasMatch(c), isTrue);
          expect(rows[c], x.z, reason: '${u.id}: run make_mock_voice.py --list and make the pack again');
          used.add(c);
          n++;
        }
      }
      expect(n, greaterThan(100), reason: 'level $l');
    }
    expect(used, rows.keys.toSet());
  });

  testWidgets('a page plays its recordings in order; one that is missing is passed over', (t) async {
    final asked = <String>[];
    final speeds = <Object?>{};
    Native.callTest = (m, a) async {
      if (m != 'voicePlay') return null;
      asked.add((a as Map)['name'] as String);
      speeds.add(a['speed']);
      return true;
    };
    final all = {
      for (final u in bank().by[3]!.where((u) => listenKinds.contains(u.k)))
        for (final x in heard(u)) VoicePack.paperClip(u.id, x.w, x.z),
    };
    VoicePack.debugClips = all;
    // no Mandarin voice on the phone: the recordings alone are enough for the listening part
    await open(t, 3, voice: false);
    app.ttsTest = true;
    app.changed();
    await st(t);
    expect(runOf(t).secs.any((s) => s.k == 'listen'), isTrue);
    await t.tap(find.text(app.t.mkStart).last);
    await st(t);
    await goKind(t, 'dq');
    await st(t, 20);
    asked.clear();
    final s = t.state(find.byType(PaperScreen)) as dynamic;
    final u = runOf(t).page.u;
    s.playForTest();
    await st(t, 20);
    expect(asked, [for (final x in heard(u)) VoicePack.paperClip(u.id, x.w, x.z)]);
    expect(speeds, {1.0}); // a full simulation: Normal

    asked.clear();
    VoicePack.debugClips = all.difference({VoicePack.paperClip(u.id, u.say.last.w, u.say.last.z)});
    s.playForTest();
    await st(t, 20);
    expect(asked, [for (final x in heard(u).take(heard(u).length - 1)) VoicePack.paperClip(u.id, x.w, x.z)]);
    await close(t);
  });

  testWidgets('no recordings and no Mandarin voice: no listening part', (t) async {
    await open(t, 3, voice: false);
    expect(runOf(t).secs.any((s) => s.k == 'listen'), isFalse);
    await close(t);
  });
}
