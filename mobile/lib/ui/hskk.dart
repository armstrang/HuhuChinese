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
import 'live.dart' show lowRoom;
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

// =================================================================== a run: practice or a mock test
class HkRunScreen extends StatefulWidget {
  const HkRunScreen({super.key});
  @override
  State<HkRunScreen> createState() => _HkRunState();
}

/// what the screen shows: the mock's opening, a part's card, listening to the text, getting ready, speaking, the
/// marks of one item, the end of a practice round, the mock's result
enum _Ph { load, intro, part, listen, prep, speak, result, end, mockEnd }

/// screenshots: a finished mock test to show
@visibleForTesting
HkMock? hkTestMock;

class _HkRunState extends State<HkRunScreen> {
  late final ({int lv, String k, bool mock}) run = app.hkRun ?? (lv: app.hkLv, k: hkKinds(app.hkLv).first, mock: false);
  _Ph ph = _Ph.load;
  List<HkTask> tasks = [];
  int i = 0;
  HkMock? mock;

  // the clock of the moment (getting ready, speaking); isolated in _leftV so 1s ticks never rebuild the screen
  Timer? _tick;
  final ValueNotifier<int> _leftV = ValueNotifier(0);
  int total = 0;
  int played = 0;
  bool _playingTts = false;
  int _playSeq = 0;
  int _speakSeq = 0;
  bool _askingLeave = false;
  bool showText = false, showPy = false, showTr = false;
  int? _speakStart;
  int? _speechBegin;
  List<String> _runes = const [];

  // listening
  bool busy = false;
  final level = ValueNotifier<double>(0);
  String partial = '';
  ({List<bool> ok, int frontier, double progress})? live; // a text read aloud: what has been read so far
  bool noListen = false;

  HkTask get task => tasks[i];
  SpkItem get it => task.it;

  @override
  void initState() {
    super.initState();
    app.backHook = _back;
    _load();
    // the offline speech model: downloaded from Play the first time, then loaded (not at app start)
    unawaited(app.prepareSpeech());
  }

  @override
  void dispose() {
    _tick?.cancel();
    _playSeq++;
    _speakSeq++;
    if (busy) Native.I.listenStop();
    app.stopSpeaking();
    Native.I.listenEv = null;
    level.dispose();
    _leftV.dispose();
    if (app.backHook == _back) app.backHook = null;
    if (app.inExam) {
      app.inExam = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => app.changed());
    }
    super.dispose();
  }

  Future<void> _load() async {
    final bank = await app.loadSpk();
    if (!mounted) return;
    final log = app.spkLog;
    if (run.mock && hkTestMock != null) {
      tasks = hkTestMock!.tasks;
      mock = hkTestMock;
      setState(() => ph = _Ph.mockEnd);
      return;
    }
    if (run.mock) {
      final ts = <HkTask>[];
      for (final (k, n) in hkPaper(run.lv)) {
        for (final x in log.take(bank.of(run.lv, k), n, mock: true)) {
          ts.add(HkTask(x));
        }
      }
      tasks = ts;
      mock = HkMock(run.lv, ts, app.lm.now());
      app.saveSpk();
      setState(() => ph = _Ph.intro);
    } else {
      _practiceRound(bank);
    }
  }

  void _practiceRound(SpkBank bank) {
    final n = switch (run.k) {
      'r' || 'x' || 'a' || 'p' => 5,
      's' || 'q' => 2,
      _ => 1,
    };
    tasks = [for (final x in app.spkLog.take(bank.of(run.lv, run.k), n)) HkTask(x)];
    app.saveSpk();
    i = 0;
    if (tasks.isEmpty) {
      app.go(app.hkFrom);
      return;
    }
    _enter();
  }

  // ------------------------------------------------------------ flow
  void _enter() {
    _tick?.cancel();
    _playSeq++;
    _speakSeq++;
    _playingTts = false;
    live = null;
    partial = '';
    played = 0;
    showText = false;
    showTr = false;
    showPy = it.lv == 1 && !run.mock;
    noListen = false;
    _runes = it.zh.runes.map(String.fromCharCode).toList();
    final k = it.k;
    if (hkHeard(k)) {
      setState(() => ph = _Ph.listen);
      Future.delayed(const Duration(milliseconds: 450), () {
        if (mounted && !_askingLeave && ph == _Ph.listen && played == 0 && !_playingTts) _play();
      });
    } else {
      _countdown(_Ph.prep, hkPrepSec(k, it.lv), then: _speak);
    }
  }

  void _countdown(_Ph phase, int secs, {required VoidCallback then}) {
    _tick?.cancel();
    _leftV.value = secs;
    setState(() {
      ph = phase;
      total = secs;
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (tm) {
      if (!mounted) return tm.cancel();
      final next = math.max(0, _leftV.value - 1);
      _leftV.value = next;
      if (next <= 0) {
        tm.cancel();
        then();
      }
    });
  }

  /// reads the text out (TTS) with punctuation-aware fallback timeout and double-tap protection;
  /// a mock test then listens by itself.
  Future<void> _play({bool slow = false}) async {
    if (_playingTts || _askingLeave) return;
    if (!app.ttsOK) {
      await speak(it.zh); // opens the guide when the voice is missing
      return;
    }
    final maxPlays = it.k == 's' ? (run.mock ? 1 : 2) : (run.mock ? 1 : 99);
    if (played >= maxPlays) return;
    final seq = ++_playSeq;
    setState(() {
      _playingTts = true;
      played++;
    });
    // one queue on the phone: the engine says it whole, nothing cuts it off, and it ends when the voice ends
    await app.sayScript([TtsLine(it.zh)], id: 'hk:$seq:${it.id}', rate: run.mock ? ttsRates[1] : (slow ? math.max(0.6, app.ttsRate * 0.72) : null));
    if (!mounted || seq != _playSeq) return;
    setState(() => _playingTts = false);
    if (_askingLeave || ph != _Ph.listen) return;
    if (run.mock && played >= maxPlays) _speak();
  }

  Future<void> _speak() async {
    if (busy || _askingLeave) return;
    final seq = ++_speakSeq;
    _tick?.cancel();
    _playSeq++;
    _playingTts = false;
    app.stopSpeaking();
    if (!app.canListen) {
      setState(() {
        noListen = true;
        ph = _Ph.speak;
      });
      return;
    }
    final secs = hkAnswerSec(it.k, it.lv, chars: it.chars);
    _leftV.value = secs;
    setState(() {
      ph = _Ph.speak;
      busy = true;
      partial = '';
      total = secs;
    });
    _speakStart = DateTime.now().millisecondsSinceEpoch;
    _speechBegin = null;
    _tick = Timer.periodic(const Duration(seconds: 1), (tm) {
      if (!mounted) return tm.cancel();
      _leftV.value = math.max(0, _leftV.value - 1);
    });
    level.value = 0;
    final hotwords = <String>[
      ...it.kw,
      if (it.w != null) it.w!.h,
      if (it.zh.length <= 10) it.zh,
    ];
    final heard = await app.listenRaw(
      limitMs: secs * 1000 + 600,
      hotwords: hotwords,
      onEvent: (ev) {
        if (!mounted || seq != _speakSeq) return;
        switch (ev['t']) {
          case 'begin':
            _speechBegin ??= DateTime.now().millisecondsSinceEpoch;
          case 'rms':
            level.value = (((ev['v'] as num).toDouble() + 2) / 12).clamp(0.0, 1.0);
          case 'partial':
            final v = '${ev['v']}';
            setState(() {
              partial = v;
              if (it.k == 't') live = alignLivePrefix(it.zh, v, app.spk, app.sounds);
            });
            // a text read aloud: done when its last characters were read
            if (it.k == 't' && _readToEnd(live)) Native.I.listenStop();
        }
      },
    );
    _tick?.cancel();
    if (!mounted || seq != _speakSeq) return;
    final t0 = _speechBegin ?? _speakStart ?? 0;
    final used = math.max(1, ((DateTime.now().millisecondsSinceEpoch - t0) / 1000).round());
    busy = false;
    if (heard == null) {
      // Cancelled/paused (e.g. app backgrounded) or permission/recognizer missing: do NOT score 0 silently.
      setState(() => noListen = !app.canListen);
      return;
    }
    _mark(heard, used);
  }

  bool _readToEnd(({List<bool> ok, int frontier, double progress})? r) {
    if (r == null) return false;
    final idx = <int>[];
    final len = math.min(r.ok.length, _runes.length);
    for (var k = 0; k < len; k++) {
      if (isHan(_runes[k])) idx.add(k);
    }
    if (idx.length < 4) return false;
    final last = idx.sublist(idx.length - 3);
    return last.every((k) => r.ok[k]) && r.progress > .6;
  }

  void _mark(List<String> heard, int secs) {
    final t = task;
    t.secs = secs;
    t.heard = heard.isEmpty ? '' : hanDigits(heard.first);
    if (it.k == 's' || it.k == 'q' || it.k == 'a' || it.k == 'p' || it.k == 'g') {
      final ts = scoreTalkBest(heard, it, secs, app.sounds, app.vocab);
      t.talk = ts;
      t.score = ts.score;
    } else {
      final r = scoreSpeech(it.zh, heard, app.spk, app.sounds);
      t.said = r;
      t.score = heard.isEmpty ? 0 : (r.share(it.zh) * 100).round();
      if (r.heard.isNotEmpty) t.heard = r.heard;
    }
    t.done = true;
    app.spkLog.counted(it.lv, it.k);
    app.spkLog.spoke(app.lm.today(), t.score);
    app.saveSpk();
    if (run.mock) {
      _nextMock();
    } else {
      t.score >= 76 ? Hx.ok() : Hx.no();
      setState(() => ph = _Ph.result);
    }
  }

  void _nextMock() {
    if (i + 1 >= tasks.length) {
      _endMock();
      return;
    }
    final partChange = tasks[i + 1].it.k != it.k;
    i++;
    if (partChange) {
      setState(() => ph = _Ph.part);
    } else {
      _enter();
    }
  }

  void _endMock() {
    final m = mock!;
    app.spkLog.saveMock(m, app.lm.now());
    app.saveSpk();
    app.inExam = false;
    app.changed();
    setState(() => ph = _Ph.mockEnd);
  }

  void _next() {
    if (i + 1 < tasks.length) {
      i++;
      _enter();
    } else {
      setState(() => ph = _Ph.end);
    }
  }

  void _retry() {
    final t = task;
    t
      ..done = false
      ..heard = ''
      ..score = 0
      ..said = null
      ..talk = null;
    _enter();
  }

  void _startMock() {
    if (!app.ttsOK && Native.I.isAndroid) {
      askTts(context);
      return;
    }
    app.inExam = true;
    app.changed();
    i = 0;
    setState(() => ph = _Ph.part);
  }

  bool _back() {
    if (busy) {
      Native.I.listenStop();
      return true;
    }
    if (run.mock && mock != null && ph != _Ph.intro && ph != _Ph.mockEnd) {
      _askLeave();
      return true;
    }
    app.go(app.hkFrom);
    return true;
  }

  Future<void> _askLeave() async {
    if (_askingLeave) return;
    _askingLeave = true;
    final pausedPh = ph;
    final pausedLeft = _leftV.value;
    _tick?.cancel();
    _playSeq++;
    _playingTts = false;
    app.stopSpeaking();
    final t = app.t;
    bool? yes;
    try {
      yes = await openSheet<bool>(
        context,
        (c) => SheetBody(
          title: t.hkMockTitle,
          children: [
            Lead(t.hkLeave),
            const SizedBox(height: 6),
            MainBtn(t.hkLeaveYes, big: true, wide: true, onTap: () => Navigator.of(c).pop(true)),
            const SizedBox(height: 10),
            GhostBtn(t.back, wide: true, onTap: () => Navigator.of(c).pop(false)),
          ],
        ),
      );
    } finally {
      _askingLeave = false;
    }
    if (!mounted) return;
    if (yes == true) {
      _speakSeq++;
      app.stopSpeaking();
      app.go(app.hkFrom);
    } else if (pausedPh == _Ph.prep && ph == _Ph.prep && pausedLeft > 0) {
      _countdown(_Ph.prep, pausedLeft, then: _speak);
    }
  }

  // ------------------------------------------------------------ view
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t;
    final title = run.mock ? '${t.hkMockTitle} · ${hkName(run.lv)}' : hkKindName(run.k);
    // the opening and the results are pages with a head of their own
    final page = const {_Ph.intro, _Ph.end, _Ph.mockEnd}.contains(ph);
    final pk = p.skyInk();
    return SafeArea(
      bottom: !page,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              if (!page)
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 16, 0),
                child: Row(
                  children: [
                    Press(
                      onTap: _back,
                      scale: .9,
                      label: app.t.close,
                      child: SizedBox(width: 48, height: 48, child: Center(child: Icon2(I.close, size: 20, color: pk.fg, width: 2.2))),
                    ),
                    Expanded(
                      child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: F.s(16, w: FontWeight.w800, c: pk.fg)),
                    ),
                    if (tasks.isNotEmpty && ph != _Ph.intro && ph != _Ph.mockEnd && ph != _Ph.end)
                      Text('${i + 1}/${tasks.length}', style: F.s(13.5, w: FontWeight.w700, c: p.soft, feat: F.tab)),
                  ],
                ),
              ),
              if (tasks.isNotEmpty && ph != _Ph.intro && ph != _Ph.mockEnd && ph != _Ph.end)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: _Segments(n: tasks.length, done: i + (task.done ? 1 : 0)),
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: throughIn(context),
                  reverseDuration: throughOut(context),
                  layoutBuilder: topStack,
                  transitionBuilder: fadeThroughFlat,
                  child: KeyedSubtree(key: ValueKey('$ph$i'), child: _body(context)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) => switch (ph) {
    _Ph.load => const SizedBox(),
    _Ph.intro => _intro(context),
    _Ph.part => _partCard(context),
    _Ph.end => _practiceEnd(context),
    _Ph.mockEnd => _HkResult(mock: mock!, onTrain: (k) => app.startHk(run.lv, k: k), onDone: () => app.go(app.hkFrom)),
    _ => _item(context),
  };

  Widget _scroll(List<Widget> children, {Widget? bottom}) => Column(
    children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 16), children: children),
      ),
      if (bottom != null) Padding(padding: EdgeInsets.fromLTRB(16, 4, 16, MediaQuery.paddingOf(context).bottom + 14), child: bottom),
    ],
  );

  // the mock's opening: how much, its parts, what the phone still needs
  Widget _intro(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t, d = app.dna;
    return CalmPage(
      title: t.hkMockTitle,
      onBack: _back,
      bottom: BottomAct(label: t.hkStart, onTap: tasks.isEmpty ? null : _startMock),
      children: [
        SkySay('${d.qs(hkMockN(run.lv))}\n${d.about(hkMockMin(run.lv))}', over: hkName(run.lv)),
        CalmList([for (final (k, n) in hkPaper(run.lv)) CalmRow(han: _kindHan(k), title: hkKindName(k), sub: d.qs(n))], indent: true),
        if (SpeechSetup.missing(tts: true)) ...[CalmH(d.prepT), const SpeechSetup(tts: true)],
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(d.ownClock, style: F.s(16, c: p.soft, h: 1.45)),
        ),
      ],
    );
  }

  Widget _partCard(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t;
    final k = it.k;
    final n = tasks.where((x) => x.it.k == k).length;
    final how = switch (k) {
      'r' || 'x' => t.hkRepeatHow,
      'a' => t.hkHeardHow,
      'p' => t.hkPhotoHow,
      'g' => t.hkStoryHow,
      's' => t.hkRetellHow,
      't' => t.hkReadHow,
      _ => t.hkAnswerHow,
    };
    return _scroll(
      [
        const SizedBox(height: 40),
        Center(child: _KindDot(k, size: 72)),
        const SizedBox(height: 16),
        Text(hkKindName(k), textAlign: TextAlign.center, style: F.s(22, w: FontWeight.w800, c: p.fg)),
        const SizedBox(height: 6),
        Text('$n', textAlign: TextAlign.center, style: F.s(14, w: FontWeight.w700, c: p.soft)),
        const SizedBox(height: 14),
        Text(how, textAlign: TextAlign.center, style: F.s(15, c: p.soft, h: 1.45)),
      ],
      bottom: MainBtn(t.next, big: true, wide: true, onTap: _enter),
    );
  }

  // one item: the prompt, then listening, then (practice) the marks
  Widget _item(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final k = it.k;
    final result = ph == _Ph.result;
    final kids = <Widget>[];
    final how = switch (k) {
      'r' || 'x' => t.hkRepeatHow,
      'a' => t.hkHeardHow,
      'p' => t.hkPhotoHow,
      'g' => t.hkStoryHow,
      's' => t.hkRetellHow,
      't' => t.hkReadHow,
      _ => t.hkAnswerHow,
    };
    kids.add(Text(how, style: F.s(14, c: p.soft, h: 1.4)));
    kids.add(const SizedBox(height: 12));

    // ---- the prompt
    if (hkHeard(k)) {
      final visible = result || showText;
      final canPlay = !_playingTts && !(k == 's' && played >= 2);
      kids.add(Glass(
        radius: 24,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    k == 's' ? t.hkPlayed(played, run.mock ? 1 : 2) : '',
                    style: F.s(13, w: FontWeight.w700, c: p.soft),
                  ),
                ),
                if (!run.mock && ph != _Ph.speak) ...[
                  GhostBtn(
                    t.hkSlow,
                    fontSize: 13,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    onTap: canPlay ? () => _play(slow: true) : null,
                  ),
                  const SizedBox(width: 8),
                  GhostBtn(
                    t.hkPlay,
                    fontSize: 13,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    lead: Icon2(I.speaker, size: 15, color: p.fg),
                    onTap: canPlay ? () => _play() : null,
                  ),
                ],
              ],
            ),
            if (visible) ...[
              const SizedBox(height: 12),
              if (task.said != null && result)
                _MarkedText(it: it, ok: task.said!.ok)
              else
                Text(it.zh, locale: const Locale('zh', 'CN'), style: F.s(k == 's' ? 19 : 23, family: F.zh, w: FontWeight.w600, c: p.fg, h: 1.6)),
              const SizedBox(height: 6),
              Text(it.py, style: F.s(13.5, c: p.soft, h: 1.45)),
            ] else if (!run.mock && ph != _Ph.speak) ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(onPressed: () => setState(() => showText = true), child: Text(t.hkShowText, style: F.s(14, w: FontWeight.w700, c: th.acc))),
              ),
            ],
          ],
        ),
      ));
    } else if (k == 'p' || k == 'g') {
      // a picture: one sentence about it; a story: three or four pictures left to right (the model once marked)
      final pics = it.img.split(' ').where((x) => x.isNotEmpty).toList();
      kids.add(Glass(
        radius: 24,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (pics.length == 1)
              SizedBox(height: 180, child: SceneImg(it.img, color: p.fg))
            else
              Row(
                children: [
                  for (final (n, x) in pics.indexed) ...[
                    if (n > 0) const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        children: [
                          AspectRatio(
                            aspectRatio: 1,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: p.line)),
                              child: SceneImg(x, color: p.fg),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('${n + 1}', style: F.s(12, w: FontWeight.w800, c: p.soft)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            if (result) ...[
              const SizedBox(height: 12),
              Text(it.zh, locale: const Locale('zh', 'CN'), style: F.s(20, family: F.zh, w: FontWeight.w600, c: p.fg, h: 1.5)),
              const SizedBox(height: 4),
              Text(it.py, style: F.s(13.5, c: p.soft, h: 1.4)),
            ],
          ],
        ),
      ));
    } else if (k == 't') {
      kids.add(Glass(
        radius: 24,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (result && task.said != null)
              _MarkedText(it: it, ok: task.said!.ok, size: 21)
            else if (live != null)
              _MarkedText(it: it, ok: live!.ok, size: 21, live: true)
            else
              Text(it.zh, locale: const Locale('zh', 'CN'), style: F.s(21, family: F.zh, w: FontWeight.w600, c: p.fg, h: 1.75)),
            if (showPy || result) ...[const SizedBox(height: 10), Text(it.py, style: F.s(13.5, c: p.soft, h: 1.45))],
            if (!run.mock && !result)
              Align(
                alignment: Alignment.centerLeft,
                child: _PyChip(on: showPy, onTap: () => setState(() => showPy = !showPy)),
              ),
          ],
        ),
      ));
    } else {
      // a question: its text (pinyin at Dasar), the study language in practice, the keywords
      kids.add(Glass(
        radius: 24,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Seal('师', size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(it.zh, locale: const Locale('zh', 'CN'), style: F.s(20, family: F.zh, w: FontWeight.w600, c: p.fg, h: 1.5)),
                      if (it.lv <= 2 || showPy || result) ...[const SizedBox(height: 4), Text(it.py, style: F.s(13.5, c: p.soft, h: 1.4))],
                      if (!run.mock || result) ...[const SizedBox(height: 6), Text(it.trIn(app.lang), style: F.s(13.5, c: p.mute, h: 1.4))],
                    ],
                  ),
                ),
                IgnorePointer(ignoring: busy, child: Opacity(opacity: busy ? .4 : 1, child: Spk(it.zh, size: 30))),
              ],
            ),
            if (it.lv > 1 && !showPy && !result)
              Align(
                alignment: Alignment.centerLeft,
                child: _PyChip(on: false, onTap: () => setState(() => showPy = true)),
              ),
          ],
        ),
      ));
    }

    // ---- keywords (a retell after listening, a question always)
    if ((k == 's' && (ph == _Ph.speak || result)) || k == 'q') {
      final said = task.talk?.hit ?? [for (final w in it.kw) if (partial.isNotEmpty && saysWord(partial, w, app.sounds)) w];
      kids.addAll([
        const SizedBox(height: 14),
        Text(
          k == 'q' ? t.hkKwQ : t.hkKw,
          style: F.s(13, w: FontWeight.w700, c: p.soft),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final w in it.kw) _KwChip(w, said.contains(w))]),
      ]);
    }

    // ---- what is being heard
    if (ph == _Ph.speak && partial.isNotEmpty && k != 't') {
      kids.addAll([
        const SizedBox(height: 14),
        Text(t.hkHeard, style: F.s(12.5, w: FontWeight.w700, c: p.mute)),
        const SizedBox(height: 4),
        Text(partial, locale: const Locale('zh', 'CN'), style: F.s(17, family: F.zh, c: p.fg, h: 1.5)),
      ]);
    }
    if (noListen) kids.addAll([const SizedBox(height: 14), _Note(t.hkNoListen, warn: true)]);

    // ---- the marks (practice)
    if (result) kids.addAll(_marks(context));

    // ---- the bottom: the clock and the main action
    Widget bottom;
    if (ph == _Ph.listen) {
      bottom = run.mock
          ? _Clock(label: t.hkPlay, leftV: _leftV, total: 0)
          : MainBtn(t.hkSpeak, big: true, wide: true, icon: I.mic, onTap: _speak);
    } else if (ph == _Ph.prep) {
      bottom = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Clock(label: t.hkPrep, leftV: _leftV, total: total),
          const SizedBox(height: 10),
          MainBtn(t.hkReady, big: true, wide: true, icon: I.mic, onTap: _speak),
        ],
      );
    } else if (ph == _Ph.speak) {
      bottom = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Clock(label: t.hkLeft, leftV: _leftV, total: total),
          const SizedBox(height: 8),
          BigMic(
            onTap: busy ? () => Native.I.listenStop() : (noListen ? null : _speak),
            busy: busy,
            levelListenable: level,
            seconds: math.max(1, total),
          ),
          Text(busy ? t.hkListening : t.spkTap, textAlign: TextAlign.center, style: F.s(13, c: p.soft)),
          if (noListen) ...[const SizedBox(height: 8), GhostBtn(t.next, wide: true, onTap: () => _mark(const [], 0))],
        ],
      );
    } else {
      // the marks: try again, next
      bottom = Row(
        children: [
          Expanded(child: GhostBtn(t.hkRetry, wide: true, onTap: _retry)),
          const SizedBox(width: 10),
          Expanded(flex: 2, child: MainBtn(t.next, big: true, wide: true, onTap: _next)),
        ],
      );
    }
    return _scroll(kids, bottom: bottom);
  }

  List<Widget> _marks(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final tk = task;
    final out = <Widget>[const SizedBox(height: 16)];
    out.add(Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ScoreRing(tk.score),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.hkHeard, style: F.s(12.5, w: FontWeight.w700, c: p.mute)),
              const SizedBox(height: 2),
              Text(tk.heard.isEmpty ? t.hkNothing : tk.heard, style: F.s(tk.heard.isEmpty ? 14 : 16, family: tk.heard.isEmpty ? F.ui : F.zh, c: p.fg, h: 1.45)),
              if (tk.talk != null) ...[
                const SizedBox(height: 6),
                Text(t.hkSaid(tk.talk!.chars, tk.talk!.cpm), style: F.s(12.5, c: p.soft)),
                Text(t.hkBandN(tk.talk!.band, hkBand(it.lv)), style: F.s(12.5, c: p.soft)),
              ],
            ],
          ),
        ),
      ],
    ));
    if (it.k == 's' || it.k == 't') {
      out.addAll([
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => setState(() => showTr = !showTr),
            child: Text(t.hkMeaning, style: F.s(14, w: FontWeight.w700, c: th.acc)),
          ),
        ),
        if (showTr && it.trIn(app.lang).isNotEmpty) Text(it.trIn(app.lang), style: F.s(14, c: p.soft, h: 1.45)),
      ]);
    }
    if (it.k == 'r' || it.k == 'x' || it.k == 'a') {
      final tr = it.trIn(app.lang);
      if (tr.isNotEmpty) out.addAll([const SizedBox(height: 10), Text(tr, style: F.s(13.5, c: p.mute, h: 1.4))]);
    }
    return out;
  }

  Widget _practiceEnd(BuildContext context) {
    final d = app.dna, t = app.t;
    final avg = tasks.isEmpty ? 0 : (tasks.fold<int>(0, (a, x) => a + x.score) / tasks.length).round();
    return CalmPage(
      title: hkKindName(run.k),
      onBack: _back,
      bottom: BottomAct(
        label: t.hkRetry,
        onTap: () {
          final b = app.spkBank;
          if (b != null) _practiceRound(b);
        },
        link: t.tourDone,
        onLink: () => app.go(app.hkFrom),
      ),
      children: [
        ScoreHero(value: avg, max: 100, cut: 60, cutLabel: d.targetAt(60), good: avg >= 60, verdict: avg >= 60 ? d.overTarget : d.underTarget, sub: d.qs(tasks.length)),
        LaoshiAdvice(head: hkWhy(tasks.reduce((a, b) => b.score < a.score ? b : a)), items: hkAdvice([for (final x in tasks) x], null)),
        CalmH(d.yourAnswers),
        HkAnswers(tasks),
        _guide(context),
      ],
    );
  }
}

Widget _guide(BuildContext context) => Padding(
  padding: const EdgeInsets.fromLTRB(6, 14, 6, 6),
  child: Text(app.dna.guide, style: F.s(14, c: Th.pal(context).soft, h: 1.4)),
);

/// why an answer got its score, in one sentence
String hkWhy(HkTask x) {
  final d = app.dna;
  if (x.heard.trim().isEmpty && x.said == null) return d.hkSilent;
  if (x.score >= 76) return d.hkGood;
  if (x.it.k == 'q' || x.it.k == 'a') {
    // the question said back is no answer
    String han(String s) => s.runes.map(String.fromCharCode).where(isHan).join();
    final h = han(x.heard), q = han(x.it.zh);
    if (h.length >= 4 && q.contains(h)) return d.hkRepeat;
  }
  final talk = x.talk;
  if (talk != null && talk.miss.isNotEmpty && talk.hit.length < talk.miss.length) return d.hkFew;
  if (x.said != null) return app.t.hkRepeatHow;
  return d.hkShort;
}

/// Laoshi's advice after speaking: the weakest part ([onTrain] opens it), then how to make an answer longer
List<Advice> hkAdvice(List<HkTask> tasks, void Function(String k)? onTrain) {
  final d = app.dna;
  final by = <String, List<int>>{};
  for (final x in tasks) {
    (by[x.it.k] ??= []).add(x.score);
  }
  final avg = {for (final e in by.entries) e.key: (e.value.fold<int>(0, (a, b) => a + b) / e.value.length).round()};
  if (avg.isEmpty) return const [];
  final weak = avg.entries.reduce((a, b) => b.value < a.value ? b : a);
  final talks = tasks.where((x) => const {'q', 'a', 'g', 's', 'p'}.contains(x.it.k)).toList();
  return [
    if (onTrain != null && weak.value < 90)
      (han: _kindHan(weak.key), title: d.train(hkKindShort(weak.key)), sub: d.weakestScore(weak.value), onTap: () => onTrain(weak.key)),
    if (talks.isNotEmpty && talks.any((x) => x.score < 80)) (han: '句', title: d.reasonT, sub: d.reasonD, onTap: null),
    if (onTrain == null && weak.value < 60)
      (han: '读', title: app.t.hubShadow, sub: app.t.hkRepeatHow, onTap: () => app.go('shadowing')),
  ];
}

/// every answer: what it was about, its score; open, the question with its meaning, what was heard and why
class HkAnswers extends StatefulWidget {
  final List<HkTask> tasks;
  const HkAnswers(this.tasks, {super.key});
  @override
  State<HkAnswers> createState() => _HkAnswersState();
}

class _HkAnswersState extends State<HkAnswers> {
  late int? _open = widget.tasks.isEmpty
      ? null
      : widget.tasks.indexed.reduce((a, b) => b.$2.score < a.$2.score ? b : a).$1;
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t, d = app.dna;
    const zh = Locale('zh', 'CN');
    return CalmList([
      for (final (i, x) in widget.tasks.indexed) ...[
        Press(
          onTap: () => setState(() => _open = _open == i ? null : i),
          scale: .985,
          selected: _open == i,
          label: '${hkKindShort(x.it.k)}, ${x.it.trIn(app.lang)}, ${x.score}',
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(hkKindShort(x.it.k), style: F.s(14, c: p.soft)),
                      Text(
                        x.it.img.isNotEmpty || x.it.trIn(app.lang).isEmpty ? x.it.zh : x.it.trIn(app.lang),
                        maxLines: _open == i ? null : 1,
                        overflow: _open == i ? null : TextOverflow.ellipsis,
                        style: F.s(16, w: FontWeight.w700, c: p.fg, h: 1.35),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text('${x.score}', style: F.s(17, w: FontWeight.w800, c: x.score >= 60 ? p.fg : p.sky.primary, feat: F.tab)),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: _open == i ? .25 : 0,
                  duration: motion(context, MD.fast),
                  child: Icon2(I.chevRight, size: 17, color: p.soft),
                ),
              ],
            ),
          ),
        ),
        if (_open == i)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (x.said != null)
                  _MarkedText(it: x.it, ok: x.said!.ok, size: 20)
                else ...[
                  if (x.it.k != 'p' && x.it.k != 'g') Text(x.it.zh, locale: zh, style: F.s(20, family: F.hz, w: FontWeight.w600, c: p.fg, h: 1.45)),
                  const SizedBox(height: 10),
                  Text(d.heard, style: F.s(14, c: p.soft)),
                  Text(
                    x.heard.isEmpty ? t.hkNothing : x.heard,
                    locale: x.heard.isEmpty ? null : zh,
                    style: F.s(17, family: x.heard.isEmpty ? F.ui : F.hz, c: p.fg, h: 1.5),
                  ),
                ],
                const SizedBox(height: 10),
                Text(hkWhy(x), style: F.s(16, c: p.soft, h: 1.4)),
              ],
            ),
          ),
      ],
    ]);
  }
}

// =================================================================== small pieces
class _Segments extends StatelessWidget {
  final int n, done;
  const _Segments({required this.n, required this.done});
  @override
  Widget build(BuildContext context) {
    final th = Th.themeOf(context);
    return Row(
      children: [
        for (var k = 0; k < n; k++) ...[
          if (k > 0) const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 5,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: k < done ? th.acc : th.p.line,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _KindDot extends StatelessWidget {
  final String k;
  final double size;
  const _KindDot(this.k, {this.size = 36});
  @override
  Widget build(BuildContext context) {
    final th = Th.themeOf(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: th.acc.withValues(alpha: .16), border: Border.all(color: th.acc.withValues(alpha: .5))),
        child: Text(_kindHan(k), style: F.s(size * .5, family: F.hz, w: FontWeight.w600, c: th.p.fg, h: 1)),
      ),
    );
  }
}

class _KwChip extends StatelessWidget {
  final String w;
  final bool on;
  const _KwChip(this.w, this.on);
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    return AnimatedContainer(
      duration: motion(context, MD.base),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: on ? p.good.withValues(alpha: .16) : Colors.transparent,
        border: Border.all(color: on ? p.good : p.line, width: on ? 1.4 : 1),
      ),
      child: Text(on ? '$w ✓' : w, style: F.s(16, family: F.zh, w: FontWeight.w600, c: on ? p.fg : p.soft)),
    );
  }
}

/// the text with every hanzi marked: right (the text's colour), missed or wrong (red, underlined); [live] while
/// reading: what is still ahead stays faint (never flashes red ahead of the reader's voice)
class _MarkedText extends StatelessWidget {
  final SpkItem it;
  final List<bool> ok;
  final double size;
  final bool live;
  const _MarkedText({required this.it, required this.ok, this.size = 22, this.live = false});
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    final ch = it.zh.runes.map(String.fromCharCode).toList();
    var lastOk = -1;
    for (var k = 0; k < ch.length && k < ok.length; k++) {
      if (ok[k] && isHan(ch[k])) lastOk = k;
    }
    final base = F.s(size, family: F.zh, w: FontWeight.w600, h: 1.75);
    return Text.rich(
      TextSpan(children: [
        for (var k = 0; k < ch.length; k++)
          TextSpan(
            text: ch[k],
            style: base.copyWith(
              color: !isHan(ch[k])
                  ? p.soft
                  : (k < ok.length && ok[k])
                  ? (live ? p.good : p.fg)
                  : (live && (lastOk < 0 || k > lastOk) ? p.mute : p.bad),
              decoration: !live && isHan(ch[k]) && k < ok.length && !ok[k] ? TextDecoration.underline : null,
              decorationColor: p.bad,
            ),
          ),
      ]),
      locale: const Locale('zh', 'CN'),
    );
  }
}

class _Clock extends StatelessWidget {
  final String label;
  final ValueNotifier<int> leftV;
  final int total;
  const _Clock({required this.label, required this.leftV, required this.total});
  @override
  Widget build(BuildContext context) {
    final p = Th.themePal(context);
    String mmss(int s) => '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
    return RepaintBoundary(
      child: Glass(
        radius: 999,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: F.s(13, c: p.soft)),
            if (total > 0) ...[
              const SizedBox(width: 10),
              ValueListenableBuilder<int>(
                valueListenable: leftV,
                builder: (c, left, _) => Text(mmss(left), style: F.s(16, w: FontWeight.w800, c: left <= 10 ? p.gold : p.fg, feat: F.tab)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// the Pinyin switch under a text: a small pill that shows whether the pinyin is on
class _PyChip extends StatelessWidget {
  final bool on;
  final VoidCallback onTap;
  const _PyChip({required this.on, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final th = Th.themeOf(context);
    final p = th.p;
    final label = app.t.hkPinyin;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Press(
        onTap: onTap,
        scale: .95,
        label: label,
        selected: on,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: on ? th.acc : p.line, width: 1.2),
            color: on ? th.acc.withValues(alpha: .14) : null,
          ),
          child: Text(label, style: F.s(13.5, w: FontWeight.w700, c: on ? th.acc : p.soft)),
        ),
      ),
    );
  }
}

// =================================================================== the mock's result
class _HkResult extends StatelessWidget {
  final HkMock mock;
  final void Function(String k) onTrain;
  final VoidCallback onDone;
  const _HkResult({required this.mock, required this.onTrain, required this.onDone});
  @override
  Widget build(BuildContext context) {
    final t = app.t, d = app.dna;
    final parts = mock.partScores();
    final total = mock.total();
    final weak = parts.entries.isEmpty ? null : parts.entries.reduce((a, b) => b.value < a.value ? b : a);
    final hist = [for (final m in app.spkLog.mocks) if (m[1] == mock.lv) (m[2] as num).toInt()];
    // the sentence Laoshi says is about the answer that went worst
    final worst = mock.tasks.isEmpty ? null : mock.tasks.reduce((a, b) => b.score < a.score ? b : a);
    return CalmPage(
      title: t.hkMockTitle,
      onBack: onDone,
      bottom: BottomAct(
        label: weak == null || weak.value >= 90 ? t.tourDone : d.train(hkKindShort(weak.key)),
        onTap: weak == null || weak.value >= 90 ? onDone : () => onTrain(weak.key),
        link: weak == null || weak.value >= 90 ? null : t.tourDone,
        onLink: onDone,
      ),
      children: [
        ScoreHero(
          value: total,
          max: 100,
          cut: 60,
          cutLabel: d.targetAt(60),
          good: total >= 60,
          verdict: total >= 60 ? d.overTarget : d.underTarget,
          sub: hkName(mock.lv),
        ),
        PartRow([for (final e in parts.entries) (hkKindShort(e.key), '${e.value}', null)]),
        if (worst != null) LaoshiAdvice(head: worst.score >= 76 ? d.hkTop : hkWhy(worst), items: hkAdvice(mock.tasks, onTrain)),
        CalmH(d.yourAnswers),
        HkAnswers(mock.tasks),
        if (hist.length > 1) CalmH(t.hkHist),
        if (hist.length > 1)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(hist.reversed.take(8).join(', '), style: F.s(16, w: FontWeight.w700, c: Th.pal(context).soft, feat: F.tab)),
          ),
        _guide(context),
      ],
    );
  }
}
