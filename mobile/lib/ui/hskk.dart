/// HSKK (v1.4): the speaking tab and its runs.
///
/// The tab: the level as a glass lens (Dasar, Menengah, Lanjutan; a level opens with the learner's HSK level), the
/// practice path (three or four stations joined by a line); the mock test is on the Tests tab (exam.dart). A run (screen 'hkrun', no
/// tab bar) is practice of one part or a whole mock test: listen (the phone's TTS) or get ready, then speak (the
/// phone's recognizer, offline first), then the marks: per hanzi for a repeat or a text read aloud, keywords,
/// length and the level's words for a retell or an answer. In a mock
/// test nothing is marked until the end, every item has its own clock, and the music is off.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/haptics.dart';
import '../app/daily_talk.dart';
import '../app/hskk.dart';
import '../app/native.dart';
import '../app/speaking_i18n.dart';
import '../app/speech.dart';
import '../i18n/l10.dart';
import 'glass.dart';
import 'huhu_tour_overlay.dart';
import '../app/syllabus.dart';
import 'calm_kit.dart';
import 'flat.dart';
import 'icons.dart';
import 'speech_setup.dart';
import 'kit.dart';
import 'live.dart' show HiddenWhileAsked, lowRoom, testHidden;
import 'motion.dart' show fadeThroughFlat, throughIn, throughOut, topStack;
import 'paper.dart' show SceneImg;
import 'sheet.dart';
import 'splash.dart';
import 'shadowing.dart' show shadowStart;
import 'daily_talk.dart' show dailyStart;
import 'theme.dart';
import 'widgets.dart';
import 'word_ui.dart';

part 'hskk_run.dart';
part 'hskk_widgets.dart';

String hkName(int lv) => switch (lv) {
  1 => app.t.hkL1,
  2 => app.t.hkL2,
  _ => app.t.hkL3,
};

String hkKindName(String k) => switch (k) {
  'r' || 'x' => app.t.hkKr,
  'a' => app.t.hkKa,
  'p' => app.t.hkKp,
  'g' => app.t.hkKg,
  's' => app.t.hkKs,
  't' => app.t.hkKt,
  _ => app.t.hkKq,
};

String hkKindShort(String k) => switch (k) {
  'r' || 'x' => app.t.hkSr,
  'a' => app.t.hkSa,
  'p' => app.t.hkSp,
  'g' => app.t.hkSg,
  's' => app.t.hkSs,
  't' => app.t.hkSt,
  _ => app.t.hkSq,
};

String _kindHan(String k) => const {'r': '跟', 'x': '跟', 'a': '问', 'p': '看', 'g': '图', 's': '复', 't': '读', 'q': '答'}[k] ?? '说';

/// about how long a mock test takes, in minutes
int hkMockMin(int lv) => const [0, 15, 17, 21][lv];

int hkMockN(int lv) => hkPaper(lv).fold(0, (a, p) => a + p.$2);

// =================================================================== the tab
/// v14 (prototype "Ucapkan"): the level as a segmented pill on the painting, the kinds of practice as four cards
/// with their hanzi (跟 复 读 答 词), the chosen kind's next item laid out with its pinyin (listen to it), the big
/// microphone that starts it; the free offline practice below.
class HskkScreen extends StatefulWidget {
  const HskkScreen({super.key});
  @override
  State<HskkScreen> createState() => _HskkScreenState();
}

/// the level at the right of the title, with a chevron: a tap opens every choice
class _LevelPill extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const _LevelPill(this.text, {required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Press(
      onTap: onTap,
      scale: .95,
      label: '${app.calm.pickLevel}: $text',
      child: Compact(
        max: 1.3,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: p.cardC,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: p.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text, maxLines: 1, style: F.s(15, w: FontWeight.w800, c: p.fg)),
              const SizedBox(width: 6),
              Icon2(I.chev, size: 14, color: p.soft),
            ],
          ),
        ),
      ),
    );
  }
}

/// one practice on the ground: how far it is, its name, what it asks, the one microphone that starts it
class _MicGround extends StatelessWidget {
  final String title, body, micLabel;
  final String? over;
  final int did, n;
  final VoidCallback? onMic;
  const _MicGround({required this.title, required this.body, required this.micLabel, required this.onMic, this.over, this.did = 0, this.n = 0});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (over != null) Text(over!, textAlign: TextAlign.center, style: F.s(14, w: FontWeight.w600, c: p.fg)),
        const SizedBox(height: 4),
        Semantics(header: true, child: Text(title, textAlign: TextAlign.center, style: F.s(25, w: FontWeight.w700, c: p.fg, h: 1.2, ls: -.3))),
        const SizedBox(height: 4),
        Text(body, textAlign: TextAlign.center, style: F.s(14, c: p.soft, h: 1.4)),
        if (n > 1) ...[
          const SizedBox(height: 12),
          Center(
            child: ExcludeSemantics(
              child: SizedBox(
                width: 230,
                child: Row(
                  children: [
                    for (var j = 0; j < n; j++) ...[
                      if (j > 0) const SizedBox(width: 5),
                      Expanded(
                        child: Container(height: 5, decoration: BoxDecoration(color: j < did ? p.sky.primary : p.sunk, borderRadius: BorderRadius.circular(3))),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        Center(
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(shape: BoxShape.circle, color: p.sky.pc),
            child: SizedBox(width: 88, height: 88, child: OverflowBox(maxWidth: 104, maxHeight: 104, child: BigMic(onTap: onMic))),
          ),
        ),
        const SizedBox(height: 8),
        Text(micLabel, textAlign: TextAlign.center, style: F.s(17, w: FontWeight.w700, c: p.fg)),
        const SizedBox(height: 6),
      ],
    );
  }
}

/// the icon of an HSKK kind
(FShape, Pig) hkIcon(String k) => switch (k) {
  'r' || 'x' => (FI.wave, Pig.mal),
  'p' || 'g' => (FI.image, Pig.az),
  's' => (FI.repeat, Pig.mal),
  't' => (FI.book, Pig.az),
  'a' => (FI.quiz, Pig.cin),
  _ => (FI.talk, Pig.cin),
};

/// a tick on what is already done
class DoneTick extends StatelessWidget {
  const DoneTick({super.key});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: p.sky.okBg),
      child: Icon2(I.check, size: 14, color: p.good, width: 3),
    );
  }
}

/// the hub's mode while the app runs (0 HSKK, 1 shadowing, 2 conversation)
int hskkHubMode = 0;

class _HskkScreenState extends State<HskkScreen> {
  String? _k;
  int _shLv = app.level.clamp(1, 6);

  @override
  void initState() {
    super.initState();
    if (app.spkBank == null) {
      app.loadSpk().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Th.of(context);
    final t = app.t;
    final spk = SpeakingCopy(app.lang);
    final lv = app.hkLv.clamp(1, 3);
    final open = app.hkOpenTo;
    final locked = lv > open;
    final kinds = hkKinds(lv);
    final k = kinds.contains(_k) ? _k! : kinds.first;
    final bank = app.spkBank;
    final next = bank == null ? null : app.spkLog.peek(bank.of(lv, k));
    final paperN = {for (final (kk, n) in hkPaper(lv)) kk: n};

    void start() => locked ? app.toast(t.hkLocked(hkBand(lv))) : app.startHk(lv, k: k);
    final n = paperN[k];
    final int did = app.spkLog.count(lv, k) % (n ?? 1);

    final note = app.canListen ? t.hkNote : t.hkNoListen;
    final mode = hskkHubMode;
    final (Widget ground, List<Widget> sheet) = switch (mode) {
      1 => _shadowMode(context),
      2 => _talkMode(context, spk),
      _ => (
        _MicGround(
          over: n != null && n > 1 && !locked ? app.calm.hkDid(did, n) : null,
          title: hkKindName(k),
          body: L10.text(_kindDesc(k)),
          did: did,
          n: locked ? 0 : n ?? 0,
          onMic: start,
          micLabel: locked ? t.hkLocked(hkBand(lv)) : (n != null && did > 0 ? app.calm.hkGoOn(did + 1) : app.calm.hkStart),
        ),
        [
          CalmH(app.flat.kinds),
          _KindGrid([
            for (final x in kinds)
              (hkIcon(x), hkKindShort(x), paperN[x] != null ? t.hkPaperN(paperN[x]!) : t.hkFree, x == k, () => setState(() => _k = x)),
          ]),
          if (next != null && !hkHeard(k)) ...[
            CalmH(app.flat.nextOne),
            _Sample(zh: next.zh, py: k == 't' && lv > 1 ? '' : next.py, tr: next.trIn(app.lang), size: k == 't' || k == 's' ? 20 : 25),
          ],
          const SizedBox(height: 14),
          // one note: what the marks are worth, or what the phone still needs
          QuietLine(note),
        ],
      ),
    };
    return ScenePage(
      mark: 'teahouse',
      gap: 46,
      end: lowRoom(context) ? 16 : MediaQuery.paddingOf(context).bottom + 84,
      head: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 48,
            child: Row(
              children: [
                Expanded(child: ScreenTitle(title: app.flat.speak)),
                const SizedBox(width: 10),
                _LevelPill(mode == 0 ? 'HSKK ${hkName(lv)}' : 'HSK $_shLv', onTap: () => _pickLevel(context, mode)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          HuhuTourAnchor(
            id: 'hskk.modes',
            child: SegPill(
              items: [app.calm.hubHskk, t.hubShadow, t.hubTalk],
              selected: mode,
              height: 48,
              wide: true,
              label: app.flat.speak,
              onSelect: (i) {
                Hx.tick();
                setState(() => hskkHubMode = i);
              },
            ),
          ),
        ],
      ),
      ground: HuhuTourAnchor(
        id: 'hskk.body',
        child: Rise(
          2,
          child: AnimatedSwitcher(
            duration: throughIn(context),
            reverseDuration: throughOut(context),
            layoutBuilder: topStack,
            transitionBuilder: fadeThroughFlat,
            child: KeyedSubtree(key: ValueKey('hub$mode$lv$k$_shLv'), child: ground),
          ),
        ),
      ),
      children: sheet,
    );
  }

  /// the level in one place for all three modes: a pill in the head, a short sheet with every choice
  void _pickLevel(BuildContext context, int mode) {
    final t = app.t;
    openSheet<void>(context, name: 'hkLevel', (c) {
      final th = Th.of(c);
      final p = th.p;
      Widget row(String name, bool on, bool locked, String? sub, VoidCallback tap) => Press(
        onTap: () {
          if (locked) {
            app.toast(sub ?? '');
            return;
          }
          Hx.tick();
          Navigator.of(c).pop();
          tap();
        },
        scale: .98,
        selected: on,
        label: sub == null ? name : '$name, $sub',
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: on ? p.sky.pc : p.sunk.withValues(alpha: .6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: on ? th.acc : p.line, width: on ? 1.6 : 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: F.s(16, w: FontWeight.w800, c: on ? p.sky.onPc : (locked ? p.soft : p.fg))),
                    if (sub != null) Text(sub, style: F.s(13, c: on ? p.sky.onPc : p.soft)),
                  ],
                ),
              ),
              if (locked) Icon2(I.lock, size: 17, color: p.soft),
            ],
          ),
        ),
      );
      return SheetBody(
        title: app.calm.pickLevel,
        children: [
          const SizedBox(height: 6),
          if (mode == 0)
            for (var l = 1; l <= 3; l++)
              row('HSKK ${hkName(l)}', app.hkLv == l, l > app.hkOpenTo, l > app.hkOpenTo ? t.hkLocked(hkBand(l)) : hkBand(l), () {
                app.hkLv = l;
                app.saveUI();
                app.changed();
              })
          else
            for (var l = 1; l <= 6; l++) row('HSK $l', _shLv == l, false, null, () => setState(() => _shLv = l)),
        ],
      );
    });
  }

  /// shadowing: today's sentence of the level, the microphone that starts a round
  (Widget, List<Widget>) _shadowMode(BuildContext context) {
    final t = app.t;
    final lv = _shLv;
    final pool = [
      for (final w in app.vocab.data)
        if (w.l == lv && w.z.trim().isNotEmpty) w,
    ];
    final w = pool.isEmpty ? null : pool[(app.lm.today() * 7919).abs() % pool.length];
    final py = (w?.zp ?? '').replaceAll(RegExp('[{}]'), '').trim();
    return (
      _MicGround(
        title: t.hubTodaySent,
        body: t.hubSentences(app.fmt(pool.length)),
        micLabel: app.calm.hkStart,
        onMic: () {
          shadowStart = lv;
          app.go('shadowing');
        },
      ),
      [
        if (w != null) _Sample(zh: w.z.trim(), py: lv <= 3 ? py : '', tr: app.tr(w), size: 25),
        if (!app.canListen) ...[const SizedBox(height: 14), QuietLine(t.hkNoListen)],
      ],
    );
  }

  /// conversation: the next situation along the learner's chapters (who you talk to, how it opens), the microphone that
  /// starts it, and every situation of the level with a tick on the ones done
  (Widget, List<Widget>) _talkMode(BuildContext context, SpeakingCopy spk) {
    final p = Th.pal(context);
    final t = app.t, f = app.flat;
    final lv = _shLv;
    final bank = app.dailyTalk;
    if (bank == null) {
      app.ensureDailyTalk().then((_) {
        if (mounted) setState(() {});
      });
    }
    final list = bank?.byLevel(lv) ?? const <DailyScenario>[];
    final done = talksDone(lv);
    final sc = list.isEmpty ? null : list.firstWhere((s) => !done.contains(s.id), orElse: () => list[(app.lm.today() * 31).abs() % list.length]);
    void go(DailyScenario s) {
      dailyStart = s.id;
      app.go('dailytalk');
    }

    final first = sc != null && sc.turns.isNotEmpty ? sc.turns.first : null;
    return (
      _MicGround(
        over: sc == null ? null : f.nextTalk,
        title: sc?.titleIn(app.lang) ?? t.hubToday,
        body: sc?.roleIn(app.lang) ?? spk.dailySub,
        micLabel: app.calm.hkStart,
        onMic: sc == null ? null : () => go(sc),
      ),
      [
        if (first != null)
          Paper(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(first.zh, locale: const Locale('zh', 'CN'), style: F.s(20, family: F.hz, w: FontWeight.w700, c: p.fg, h: 1.4)),
                if (lv <= 3 && first.py.isNotEmpty) Text(first.py, style: F.s(14, c: p.fg, h: 1.35)),
                Text(first.tr[app.lang] ?? first.tr['en'] ?? '', style: F.s(14, c: p.soft, h: 1.35)),
              ],
            ),
          ),
        if (!app.canListen) ...[const SizedBox(height: 14), QuietLine(t.hkNoListen)],
        if (list.isNotEmpty) ...[
          CalmH(f.allTalks(lv)),
          QuietLine(f.doneOf(list.where((s) => done.contains(s.id)).length, list.length)),
          TalkList(list: list, done: done, onTap: go),
        ],
      ],
    );
  }

  Object _kindDesc(String k) => switch (k) {
    'r' || 'x' => app.t.hkDr,
    'a' => app.t.hkDa,
    'p' => app.t.hkDp,
    'g' => app.t.hkDg,
    's' => app.t.hkDs,
    't' => app.t.hkDt,
    _ => app.t.hkDq,
  };
}

/// the situations of a level, a tick on the ones played to the end
class TalkList extends StatelessWidget {
  final List<DailyScenario> list;
  final Set<String> done;
  final void Function(DailyScenario s) onTap;
  const TalkList({super.key, required this.list, required this.done, required this.onTap});
  @override
  Widget build(BuildContext context) => CalmList([
    for (final s in list)
      CalmRow(
        title: s.titleIn(app.lang),
        sub: done.contains(s.id) ? '${s.roleIn(app.lang)}, ${app.flat.doneOne}' : s.roleIn(app.lang),
        trailing: done.contains(s.id) ? const DoneTick() : null,
        onTap: () => onTap(s),
      ),
  ]);
}

/// the situations of an HSK level played to the end (the chapters keep the marks)
Set<String> talksDone(int lv) {
  final sy = app.note['sy'];
  final m = {for (final x in (sy is Map ? sy['m'] : null) as List? ?? const []) '$x'};
  return {
    for (final ch in SyllabusEngine.chaptersFor(app, lv)) ...[
      if (m.contains(ch.id)) ch.dailyId,
      if (ch.talk2 != null && m.contains(SyllabusEngine.talk2Mark(ch.id))) ch.talk2!,
    ],
  };
}

/// the kinds of tasks two by two, the chosen one with the world's edge
class _KindGrid extends StatelessWidget {
  final List<((FShape, Pig), String, String, bool, VoidCallback)> items;
  const _KindGrid(this.items);
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    Widget cell(((FShape, Pig), String, String, bool, VoidCallback) x) => Press(
      onTap: x.$5,
      scale: .97,
      selected: x.$4,
      label: '${x.$2}, ${x.$3}',
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: p.cardC,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: x.$4 ? p.sky.primary : p.line, width: x.$4 ? 2 : 1),
        ),
        child: Row(
          children: [
            FlatIcon(x.$1.$1, pig: x.$1.$2, size: 28),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(x.$2, maxLines: 1, style: F.s(16, w: FontWeight.w600, c: p.fg, h: 1.25))),
                  Text(x.$3, maxLines: 1, overflow: TextOverflow.ellipsis, style: F.s(14, c: p.soft, h: 1.25)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return Column(
      children: [
        for (var i = 0; i < items.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: cell(items[i])),
              const SizedBox(width: 8),
              Expanded(child: i + 1 < items.length ? cell(items[i + 1]) : const SizedBox()),
            ],
          ),
        ],
      ],
    );
  }
}

/// a sentence to look at before speaking, its sound a tap away
class _Sample extends StatelessWidget {
  final String zh, py, tr;
  final double size;
  const _Sample({required this.zh, required this.py, required this.tr, required this.size});
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Paper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: py.isEmpty
                ? Text(zh, textAlign: TextAlign.center, locale: const Locale('zh', 'CN'), style: F.s(size, family: F.hz, w: FontWeight.w500, c: p.fg, h: 1.45))
                : Ruby(zh: zh, py: py, size: size),
          ),
          const SizedBox(height: 6),
          Text(tr, textAlign: TextAlign.center, style: F.s(14, c: p.soft, h: 1.4)),
          if (app.ttsOK) ...[
            const SizedBox(height: 10),
            Center(
              child: Tonal(label: app.t.hkListen2, lead: Icon2(I.speaker, size: 16, color: p.sky.onPc), onTap: () => speak(zh)),
            ),
          ],
        ],
      ),
    );
  }
}

class _Seal extends StatelessWidget {
  final String ch;
  final double size;
  const _Seal(this.ch, {this.size = 44});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.rotate(
      angle: -.07,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Pal.sealRedA, Pal.sealRedB],
          ),
          borderRadius: BorderRadius.circular(size * .22),
          boxShadow: sh([const BoxShadow(color: Color(0x55b3261e), blurRadius: 12, offset: Offset(0, 3))]),
        ),
        child: Text(ch, style: F.s(size * .56, family: F.hz, w: FontWeight.w600, c: Pal.sealInk, h: 1)),
      ),
    ),
  );
}

class _Note extends StatelessWidget {
  final String text;
  final bool warn;
  const _Note(this.text, {this.warn = false});
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    return Glass(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      color: (warn ? p.gold : p.good).withValues(alpha: .12),
      child: Text(text, style: F.s(13.5, c: p.fg, h: 1.4)),
    );
  }
}

