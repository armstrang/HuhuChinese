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
import 'calm_kit.dart';
import 'icons.dart';
import 'speech_setup.dart';
import 'kit.dart';
import 'live.dart' show HiddenWhileAsked, lowRoom, testHidden;
import 'motion.dart' show fadeThrough, fadeThroughFlat, throughIn, throughOut, topStack;
import 'paper.dart' show SceneImg;
import 'sheet.dart';
import 'splash.dart';
import 'stage.dart' show NoPager;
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

/// one practice on one card: its name, what it asks, anything to see first, and the microphone low on the card
class _MicCard extends StatelessWidget {
  final String title, body, micLabel;
  final String? foot;
  final VoidCallback? onMic;
  final List<Widget> children;

  /// the kinds' row stands above it (HSKK tasks)
  final bool under;
  const _MicCard({
    required this.title,
    required this.body,
    required this.micLabel,
    required this.onMic,
    this.foot,
    this.under = false,
    this.children = const [],
  });
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final mq = MediaQuery.of(context);
    // the card takes the room under the head and over the tab bar
    final room = mq.size.height - mq.padding.vertical - 30 - 48 - 14 - 48 - 14 - (under ? 98 : 0) - 104;
    // a small phone: everything closer together, so the microphone and its word stand clear of the tab bar; the note
    // goes under the card
    final tight = room < 440;
    final card = Glass(
      radius: 28,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: CustomPaint(
          painter: _Hills(th.acc.withValues(alpha: p.dark ? .10 : .08)),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: room.clamp(tight ? 260.0 : 300.0, 600.0)),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, tight ? 14 : 26, 20, tight ? 10 : 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: F.s(tight ? 20 : 23, w: FontWeight.w800, c: p.fg, h: 1.2),
                      ),
                      SizedBox(height: tight ? 4 : 8),
                      Text(body, textAlign: TextAlign.center, style: F.s(tight ? 14 : 15, c: p.soft, h: 1.35)),
                      ...children,
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: tight ? 8 : 18),
                    child: Column(
                      children: [
                        Center(
                          child: Container(
                            padding: EdgeInsets.all(tight ? 5 : 13),
                            decoration: BoxDecoration(shape: BoxShape.circle, color: th.acc.withValues(alpha: .09)),
                            child: Container(
                              padding: EdgeInsets.all(tight ? 5 : 12),
                              decoration: BoxDecoration(shape: BoxShape.circle, color: th.acc.withValues(alpha: .11)),
                              child: BigMic(onTap: onMic),
                            ),
                          ),
                        ),
                        SizedBox(height: tight ? 5 : 12),
                        Text(
                          micLabel,
                          textAlign: TextAlign.center,
                          style: F.s(17, w: FontWeight.w800, c: p.fg),
                        ),
                      ],
                    ),
                  ),
                  if (foot != null && !tight)
                    Text(foot!, textAlign: TextAlign.center, style: F.s(13, c: p.fg, h: 1.4))
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (!tight || foot == null) return card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card,
        const SizedBox(height: 10),
        Text(foot!, textAlign: TextAlign.center, style: F.s(13, c: p.soft, h: 1.4)),
      ],
    );
  }
}

/// two quiet hills along the card's foot
class _Hills extends CustomPainter {
  final Color c;
  const _Hills(this.c);
  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()..color = c;
    Path hill(double base, double a, double k) {
      final path = Path()..moveTo(0, s.height);
      for (var x = 0.0; x <= s.width; x += 6) {
        path.lineTo(x, s.height - base - a * math.sin(x / s.width * math.pi * 2.4 + k));
      }
      return path
        ..lineTo(s.width, s.height)
        ..close();
    }

    canvas
      ..drawPath(hill(112, 26, 3.6), paint)
      ..drawPath(hill(68, 20, 1.2), paint);
  }

  @override
  bool shouldRepaint(_Hills o) => o.c != c;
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
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final spk = SpeakingCopy(app.lang);
    final lv = app.hkLv.clamp(1, 3);
    final open = app.hkOpenTo;
    final locked = lv > open;
    final bottom = lowRoom(context) ? 16.0 : MediaQuery.paddingOf(context).bottom + 10 + 64 + 18;
    final kinds = hkKinds(lv);
    final k = kinds.contains(_k) ? _k! : kinds.first;
    final bank = app.spkBank;
    final next = bank == null ? null : app.spkLog.peek(bank.of(lv, k));
    final paperN = {for (final (kk, n) in hkPaper(lv)) kk: n};

    void start() => locked ? app.toast(t.hkLocked(hkBand(lv))) : app.startHk(lv, k: k);
    final n = paperN[k];
    final int did = app.spkLog.count(lv, k) % (n ?? 1);

    // one card holds the whole practice: what it asks, how far it is, the next item when it may be seen, the microphone
    final preview = _MicCard(
      title: hkKindName(k),
      body: L10.text(_kindDesc(k)),
      onMic: start,
      micLabel: locked ? t.hkLocked(hkBand(lv)) : (n != null && did > 0 ? app.calm.hkGoOn(did + 1) : app.calm.hkStart),
      // one note: what the marks are worth, or what the phone still needs (two stood here, one behind the tab bar)
      foot: app.canListen ? t.hkNote : t.hkNoListen,
      under: true,
      children: [
        if (n != null && n > 1 && !locked) ...[
          const SizedBox(height: 16),
          Center(
            child: SizedBox(
              width: 230,
              child: Row(
                children: [
                  for (var j = 0; j < n; j++) ...[
                    if (j > 0) const SizedBox(width: 5),
                    Expanded(
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: j < did ? th.acc : p.fgA(.12),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(app.calm.hkDid(did, n), textAlign: TextAlign.center, style: F.s(14, c: p.soft)),
        ],
        if (next != null && !hkHeard(k)) ...[
          const SizedBox(height: 16),
            Center(
              child: Ruby(zh: next.zh, py: k == 't' && lv > 1 ? '' : next.py, size: k == 't' || k == 's' ? 20 : 28),
            ),
            const SizedBox(height: 6),
            Text(
              next.trIn(app.lang),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: F.s(13, c: p.soft, h: 1.4),
            ),
            if (app.ttsOK) ...[
              const SizedBox(height: 12),
              Center(
                child: Tonal(
                  label: t.hkListen2,
                  height: 42,
                  lead: Icon2(I.speaker, size: 16, color: p.sky.onPc),
                  onTap: () => speak(next.zh),
                ),
              ),
            ],
          ],
      ],
    );

    // v14 · hidup (Josh: the free practice at the bottom was messy): three modes at the top, one big action each
    final mode = hskkHubMode;
    final List<Widget> body;
    if (mode == 0) {
      body = [
        Rise(
          2,
          child: LayoutBuilder(
            builder: (c, box) {
              Widget card(int i) => KindCard(
                han: _kindHan(kinds[i]),
                name: hkKindShort(kinds[i]),
                sub: paperN[kinds[i]] != null ? t.hkPaperN(paperN[kinds[i]]!) : t.hkFree,
                on: kinds[i] == k,
                onTap: () => setState(() => _k = kinds[i]),
              );
              // audit 14 Dec: five cards in one row left ~56 dp each on small phones, so names broke inside a
              // word ("Gamba / r"); when a card would be narrower than its name needs, the row scrolls sideways
              final ts = MediaQuery.textScalerOf(c).scale(1).clamp(1.0, 1.45);
              final need = 70.0 * ts;
              final fit = (box.maxWidth - 8 * (kinds.length - 1)) / kinds.length;
              if (fit >= need) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < kinds.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(child: card(i)),
                    ],
                  ],
                );
              }
              return NoPager(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < kinds.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          SizedBox(width: need, child: card(i)),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Rise(
          3,
          child: AnimatedSwitcher(
            duration: throughIn(context),
            reverseDuration: throughOut(context),
            layoutBuilder: topStack,
            transitionBuilder: fadeThrough,
            child: KeyedSubtree(key: ValueKey('$lv$k${next?.id}'), child: preview),
          ),
        ),
      ];
    } else if (mode == 1) {
      body = _shadowMode(context, spk);
    } else {
      body = _talkMode(context, spk);
    }
    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, lowRoom(context) ? 10 : 30, 16, bottom),
            children: [
              Row(
                children: [
                  Expanded(child: ScreenTitle(title: t.hkTitle2)),
                  const SizedBox(width: 10),
                  _LevelPill(
                    mode == 0 ? 'HSKK ${hkName(lv)}' : 'HSK $_shLv',
                    onTap: () => _pickLevel(context, mode),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Rise(
                0,
                child: HuhuTourAnchor(
                  id: 'hskk.modes',
                  child: SegPill(
                    items: [app.calm.hubHskk, t.hubShadow, t.hubTalk],
                    selected: mode,
                    height: 48,
                    wide: true,
                    onSky: true,
                    label: t.hkTitle2,
                    onSelect: (i) {
                      Hx.tick();
                      setState(() => hskkHubMode = i);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // the mode's page comes in alone, a short slide and fade
              HuhuTourAnchor(
                id: 'hskk.body',
                child: AnimatedSwitcher(
                  duration: throughIn(context),
                  reverseDuration: throughOut(context),
                  layoutBuilder: topStack,
                  transitionBuilder: fadeThrough,
                  child: Column(
                    key: ValueKey('hub$mode'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: body,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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

  /// shadowing: the level, today's sentence of that level laid out with its pinyin, the microphone that starts a round
  List<Widget> _shadowMode(BuildContext context, SpeakingCopy spk) {
    final p = Th.of(context).p;
    final t = app.t;
    final lv = _shLv;
    final pool = [
      for (final w in app.vocab.data)
        if (w.l == lv && w.z.trim().isNotEmpty) w,
    ];
    final w = pool.isEmpty ? null : pool[(app.lm.today() * 7919).abs() % pool.length];
    final py = (w?.zp ?? '').replaceAll(RegExp('[{}]'), '').trim();
    final showPy = lv <= 3;
    return [
      Rise(
        1,
        child: _MicCard(
          title: t.hubTodaySent,
          body: t.hubSentences(app.fmt(pool.length)),
          micLabel: app.calm.hkStart,
          foot: app.canListen ? null : t.hkNoListen,
          onMic: () {
            shadowStart = lv;
            app.go('shadowing');
          },
          children: [
            if (w != null) ...[
              const SizedBox(height: 22),
              Center(
                child: showPy
                    ? Ruby(zh: w.z.trim(), py: py, size: 24)
                    : Text(
                        w.z.trim(),
                        textAlign: TextAlign.center,
                        locale: const Locale('zh', 'CN'),
                        style: F.s(24, family: F.hz, w: FontWeight.w500, c: p.fg, h: 1.45),
                      ),
              ),
              const SizedBox(height: 8),
              Text(
                app.tr(w),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: F.s(14, c: p.soft, h: 1.4),
              ),
              if (app.ttsOK) ...[
                const SizedBox(height: 14),
                Center(
                  child: Tonal(
                    label: t.hkListen2,
                    height: 48,
                    lead: Icon2(I.speaker, size: 16, color: p.sky.onPc),
                    onTap: () => speak(w.z.trim()),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    ];
  }

  /// conversation: the level, today's situation (who you talk to, how it opens), the microphone that starts it, and
  /// the other situations of the level in a row
  List<Widget> _talkMode(BuildContext context, SpeakingCopy spk) {
    final p = Th.of(context).p;
    final t = app.t;
    final lv = _shLv;
    final bank = app.dailyTalk;
    if (bank == null) {
      app.ensureDailyTalk().then((_) {
        if (mounted) setState(() {});
      });
    }
    final list = bank?.byLevel(lv) ?? const <DailyScenario>[];
    final sc = list.isEmpty ? null : list[(app.lm.today() * 31).abs() % list.length];
    void go(DailyScenario s) {
      dailyStart = s.id;
      app.go('dailytalk');
    }

    final first = sc != null && sc.turns.isNotEmpty ? sc.turns.first : null;
    return [
      Rise(
        1,
        child: _MicCard(
          title: sc?.titleIn(app.lang) ?? t.hubToday,
          body: sc?.roleIn(app.lang) ?? spk.dailySub,
          micLabel: app.calm.hkStart,
          foot: app.canListen ? null : t.hkNoListen,
          onMic: sc == null ? null : () => go(sc),
          children: [
            if (first != null) ...[
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                decoration: BoxDecoration(
                  color: p.sunk.withValues(alpha: .7),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(6),
                    topRight: Radius.circular(18),
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (lv <= 3 && first.py.isNotEmpty) Text(first.py, style: F.s(13, c: p.soft, h: 1.3)),
                    Text(
                      first.zh,
                      locale: const Locale('zh', 'CN'),
                      style: F.s(20, family: F.hz, w: FontWeight.w500, c: p.fg, h: 1.4),
                    ),
                    Text(first.tr[app.lang] ?? first.tr['en'] ?? '', style: F.s(13, c: p.soft, h: 1.35)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      if (list.length > 1) ...[
        SecTitle(t.hubOther),
        NoPager(
          child: SizedBox(
            height: 92 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: math.min(12, list.length),
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (c, i) {
                final s = list[i];
                return Press(
                  onTap: () => go(s),
                  scale: .96,
                  label: s.titleIn(app.lang),
                  child: SizedBox(
                    width: 168,
                    child: Paper(
                      radius: 20,
                      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.titleIn(app.lang),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: F.s(14, w: FontWeight.w600, c: p.fg, h: 1.25),
                          ),
                          const Spacer(),
                          Text(
                            s.roleIn(app.lang),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: F.s(11.5, c: p.soft),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    ];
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

