/// Settings (settings.js, language.js), the cultivation-days sheet, the short tour and the easter egg.
/// Everything that left the header and Home lives in Settings: theme, visual effects, study language, goal, backup,
/// research code, help and privacy.
library;

import 'dart:math' as math;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../app/app.dart';
import '../app/haptics.dart';
import '../app/huhu_tour.dart';
import '../app/huhu_tour_i18n.dart';
import '../app/speech.dart';
import '../app/native.dart';
import '../app/speaking_i18n.dart';
import '../i18n/l10.dart';
import 'calm_kit.dart';
import 'focus.dart' show backFrom;
import 'glass.dart';
import 'kit.dart';
import 'sky.dart';
import 'motion.dart';
import 'home.dart' show Incense;
import 'icons.dart';
import 'backup_sheet.dart';
import 'sheet.dart';
import 'rewards.dart' show RwBadge;
import 'splash.dart' show splashReplay;
import 'stage.dart' show NoPager;
import 'start_queue.dart' show startAsk;
import 'stats.dart' show openResearch;
import 'theme.dart';
import 'widgets.dart';

const privacyUrl = 'https://armstrang.github.io/HuhuChinese/privacy/';
const termsUrl = 'https://armstrang.github.io/HuhuChinese/terms/';

// ---------------------------------------------------------------- shared pieces
/// a segmented choice (theme, effects)
class Seg extends StatelessWidget {
  final List<(String, String, Widget?)> options; // value, label, icon
  final String value;
  final void Function(String) onPick;
  final String? label;
  const Seg({super.key, required this.options, required this.value, required this.onPick, this.label});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final n = options.length;
    final sel = math.max(0, options.indexWhere((o) => o.$1 == value));
    final on = onAccOf(th);
    // v14 (prototype segCtl): a pill track, the accent's thumb sliding to the choice on a spring
    return Semantics(
      label: label,
      // audit 14 Dec: each choice is 48 dp tall to tap (Android's minimum); the thumb keeps its 3 dp inset
      child: Container(
        decoration: BoxDecoration(color: p.sunk, borderRadius: BorderRadius.circular(999)),
        child: Stack(
          children: [
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: sel.toDouble()),
                duration: motion(context, MD.step),
                curve: const Cubic(.3, 1.35, .5, 1),
                builder: (c, x, _) => FractionallySizedBox(
                  alignment: Alignment(n == 1 ? 0 : -1 + 2 * x / (n - 1), 0),
                  widthFactor: 1 / n,
                  child: const Padding(padding: EdgeInsets.all(3), child: PriLens()),
                ),
              ),
            ),
            Row(
              children: [
                for (final (v, l, ic) in options)
                  Expanded(
                    child: Semantics(
                      inMutuallyExclusiveGroup: true,
                      checked: v == value,
                      button: true,
                      label: l,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (v != value) Hx.tick();
                          onPick(v);
                        },
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                          alignment: Alignment.center,
                          child: ExcludeSemantics(
                            child: AnimatedDefaultTextStyle(
                              duration: motion(context, MD.base),
                              style: F.s(13, w: FontWeight.w700, c: v == value ? on : p.soft, h: 1.2),
                              // with an icon: the icon over its name, so every label keeps the same full size
                              child: Flex(
                                direction: ic != null ? Axis.vertical : Axis.horizontal,
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: ic != null ? MainAxisSize.min : MainAxisSize.max,
                                children: [
                                  if (ic != null) ...[
                                    IconTheme.merge(
                                      data: IconThemeData(color: v == value ? on : p.soft),
                                      child: ic,
                                    ),
                                    const SizedBox(height: 3),
                                  ],
                                  // one line, never broken inside a word: a label too long even so gets a little smaller
                                  Flexible(
                                    child: FittedBox(fit: BoxFit.scaleDown, child: Text(l, maxLines: 1)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String bkDate(int ms) => DateFormat.yMMMMd(app.intlLoc).format(DateTime.fromMillisecondsSinceEpoch(ms));
String bkLastLine() {
  final a = app.bkAge();
  return a == null ? app.t.bkNever : app.t.bkLast(bkDate(app.bkLastAt()), a);
}

// ---------------------------------------------------------------- Settings
/// Settings is a page of its own (Josh, 23 Dec 2026, mock s1): one row a choice with what is chosen now at its end; what
/// needs more room opens in a sheet
void openSettings(BuildContext context) => app.go('settings');

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsState();
}

class _SettingsState extends State<SettingsScreen> {
  /// what plays over Home (the opening, the tours): Home first
  void _home(void Function(BuildContext) f) {
    app.go('home');
    final ctx = Navigator.of(context).context;
    Future.microtask(() {
      if (ctx.mounted) f(ctx);
    });
  }

  void _flipQuizAuto() {
    Hx.tick();
    app.quizAuto = !app.quizAuto;
    app.saveUI();
    app.changed();
    setState(() {});
  }

  void _flipSfx() {
    Hx.tick();
    app.setSfx(!app.sfx);
    if (app.sfx) app.playSfx('ok');
    setState(() {});
  }

  String _goal() {
    final g = app.lm.goal;
    return g != null && g['t'] == 'exam' ? 'HSK ${g['lv']}' : app.goalChip();
  }

  (String, Color?) _backup(Pal p) {
    final ds = app.driveSync.state;
    if (ds.syncing) return (SpeakingCopy(app.lang).bkDriveSyncing, null);
    if (ds.connected && ds.lastSyncMs > 0 && !ds.pendingUpload) return ('Google Drive', null);
    final a = app.bkAge();
    return (a == null ? app.dna.sBackupNone : app.dna.sDays(a), app.bkDue() ? p.sky.primary : null);
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final t = app.t, d = app.dna;
    final voiceOk = !Native.I.isAndroid || Native.I.ttsNow == 'ready';
    final speeds = t.ttsSpeedL;
    final si = ttsRates.indexOf(_nearestRate(app.ttsRate));
    return CalmPage(
      title: t.setT,
      onBack: () => backFrom(context),
      children: [
        SkyBlock(
          padding: const EdgeInsets.fromLTRB(0, 6, 0, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
                child: Semantics(header: true, child: Text(t.theme, style: F.s(16, w: FontWeight.w700, c: p.soft))),
              ),
              const ThemeSwatches(),
            ],
          ),
        ),
        _SetGroup(t.setStudy, [
          _SetRow(d.sGoal, value: _goal(), onTap: () => app.openGoal?.call(context, false)),
          _SetRow(d.sLang, value: t.name, onTap: () => _langSheet(context)),
          _SetRow(
            d.sVoice,
            value: !voiceOk ? d.sVoiceNone : (si >= 0 && si < speeds.length ? L10.text(speeds[si]) : ''),
            ink: voiceOk ? null : p.sky.primary,
            onTap: () => _voiceSheet(context),
          ),
          if (app.canListen)
            _SetRow(d.sSpeak, value: L10.text(t.spkLv[math.max(0, spkLevels.indexOf(app.spk))]), onTap: () => _speakSheet(context)),
          _SetRow(d.sQuiz, on: app.quizAuto, onTap: _flipQuizAuto),
        ]),
        _SetGroup(d.sLook, [
          _SetRow(t.fxT, value: L10.text(t.fxM[app.fxPref]), onTap: () => _fxSheet(context)),
          _SetRow(t.hxT, value: L10.text(t.hxM[app.hx]), onTap: () => _hxSheet(context)),
          _SetRow(d.sSfx, on: app.sfx, onTap: _flipSfx),
        ]),
        _SetGroup(t.setData, [
          ListenableBuilder(
            listenable: app.driveSync,
            builder: (c, _) {
              final (v, ink) = _backup(p);
              return _SetRow(d.sBackup, value: v, ink: ink, onTap: () => openBackup(context));
            },
          ),
          _SetRow(d.sResearch, onTap: openResearch),
        ]),
        _SetGroup(d.sHelp, [
          _SetRow(d.sGuides, onTap: () => _guideSheet(context)),
          _SetRow(d.sTones, onTap: () => app.openInfo?.call(context, null)),
          _SetRow(d.sRate, out: true, onTap: () => Native.I.openPlayPage()),
          _SetRow(d.sLegal, onTap: () => _legalSheet(context)),
        ]),
      ],
    );
  }

  /// closes the sheet, then Home and what plays over it
  VoidCallback _over(BuildContext c, void Function(BuildContext) f) => () {
    Navigator.of(c).pop();
    _home(f);
  };

  void _guideSheet(BuildContext context) {
    final t = app.t, h = HuhuTourCopy(app.lang);
    openSheet(
      context,
      name: 'guides',
      (c) => SheetBody(
        title: app.dna.sGuides,
        children: [
          CalmList([
            _SetRow(t.openingRow, onTap: _over(c, (_) => splashReplay.value = 'full')),
            _SetRow(t.openingShort, onTap: _over(c, (_) => splashReplay.value = 'short')),
            _SetRow(t.tourRow, onTap: _over(c, (x) => openTour(x, false))),
            _SetRow(
              h.replayRow,
              onTap: _over(c, (_) {
                app.toast(HuhuTourCopy(app.lang).replayToast);
                HuhuTour.I.replayFromSettings(app);
              }),
            ),
          ]),
        ],
      ),
    );
  }

  void _legalSheet(BuildContext context) => openSheet(
    context,
    name: 'legal',
    (c) => SheetBody(
      title: app.dna.sLegal,
      children: [
        CalmList([
          _SetRow(app.t.privacy, out: true, onTap: () => Native.I.openUrl(privacyUrl)),
          _SetRow(app.t.terms, out: true, onTap: () => Native.I.openUrl(termsUrl)),
        ]),
      ],
    ),
  );
}

double _nearestRate(double rate) => ttsRates.reduce((a, b) => (rate - b).abs() < (rate - a).abs() ? b : a);

/// a sheet of Settings that follows what is picked in it
void _setSheet(BuildContext context, String name, String Function() title, List<Widget> Function(BuildContext c, Pal p) body) => openSheet(
  context,
  name: name,
  (_) => ListenableBuilder(
    listenable: app,
    builder: (c, _) => SheetBody(title: title(), children: body(c, Th.pal(c))),
  ),
);

Widget _note(String s, Pal p) => Padding(
  padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
  child: Text(s, style: F.s(16, c: p.soft, h: 1.45)),
);

void _langSheet(BuildContext context) => _setSheet(context, 'lang', () => app.dna.sLang, (c, p) => [
  _LangList(onPick: () => Navigator.of(c).pop()),
]);

void _fxSheet(BuildContext context) => _setSheet(context, 'fx', () => app.t.fxT, (c, p) => [
  Seg(
    label: app.t.fxT,
    value: app.fxPref,
    options: [for (final k in fxModes) (k, L10.text(app.t.fxM[k]), null)],
    onPick: (v) {
      if (v != app.fxPref) app.setFx(v);
    },
  ),
  _note(app.t.fxNote(app.fxPref, app.fxDetect()), p),
]);

void _hxSheet(BuildContext context) => _setSheet(context, 'hx', () => app.t.hxT, (c, p) => [
  Seg(
    label: app.t.hxT,
    value: app.hx,
    options: [for (final k in const ['full', 'soft', 'off']) (k, L10.text(app.t.hxM[k]), null)],
    onPick: (v) {
      if (v == app.hx) return;
      app.hx = v;
      app.saveUI();
      app.changed();
      // the new strength, felt at once
      Hx.tick();
    },
  ),
  _note(app.t.hxNote(app.hx), p),
]);

void _speakSheet(BuildContext context) => _setSheet(context, 'spk', () => app.t.spkLvT, (c, p) => [
  Seg(
    label: app.t.spkLvT,
    value: app.spk,
    options: [for (var i = 0; i < spkLevels.length; i++) (spkLevels[i], L10.text(app.t.spkLv[i]), null)],
    onPick: (v) {
      app.spk = v;
      app.saveUI();
      app.changed();
    },
  ),
  _note(L10.text(app.t.spkLvD[math.max(0, spkLevels.indexOf(app.spk))]), p),
]);

void _voiceSheet(BuildContext context) {
  openSheet(context, name: 'voice', (_) => const _VoiceSheet());
}

/// the Mandarin voice: whether it is there, its speed, which one, and the man's voice in the simulations
class _VoiceSheet extends StatefulWidget {
  const _VoiceSheet();
  @override
  State<_VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends State<_VoiceSheet> {
  bool loading = false;
  bool get _voices => app.ttsOK && (Native.I.isAndroid || app.ttsVoices.isNotEmpty);

  @override
  void initState() {
    super.initState();
    if (_voices) _load();
  }

  Future<void> _load() async {
    loading = true;
    await app.loadTtsVoices();
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) {
      final p = Th.pal(context);
      final t = app.t;
      Widget head(String s) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 6),
        child: Semantics(header: true, child: Text(s, style: F.s(17, w: FontWeight.w800, c: p.fg))),
      );
      return SheetBody(
        title: app.dna.sVoice,
        children: [
          if (Native.I.isAndroid)
            CalmList([
              _SetRow(
                Native.I.ttsNow == 'ready' ? t.ttsOk : t.ttsNo,
                out: true,
                onTap: Native.I.openTtsSettings,
              ),
            ]),
          head(t.ttsSpeedT),
          Seg(
            label: t.ttsSpeedT,
            value: _nearestRate(app.ttsRate).toString(),
            options: [
              for (final (i, r) in ttsRates.indexed) (r.toString(), i < t.ttsSpeedL.length ? L10.text(t.ttsSpeedL[i]) : '$r×', null),
            ],
            onPick: (v) {
              app.setTtsRate(double.tryParse(v) ?? 0.9);
              if (app.ttsOK) app.speakText('你好', id: '_rate_preview');
            },
          ),
          if (_voices) ...[
            head(t.ttsVoiceT),
            _VoiceList(loading: loading, onPick: () {}),
            head(t.ttsManT),
            _ManVoiceList(onPick: () {}),
          ],
        ],
      );
    },
  );
}

/// a group of Settings: its name over its rows, on one paper
class _SetGroup extends StatelessWidget {
  final String title;
  final List<Widget> rows;
  const _SetGroup(this.title, this.rows);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Paper(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // on the paper, not on the page: the painting stays while the page scrolls under it
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 2),
            child: Semantics(header: true, child: Text(title, style: F.s(16, c: Th.pal(context).soft))),
          ),
          for (final (i, w) in rows.indexed) ...[
            if (i > 0) Padding(padding: const EdgeInsets.only(left: 20), child: Container(height: 1, color: Th.pal(context).line)),
            w,
          ],
          const SizedBox(height: 4),
        ],
      ),
    ),
  );
}

/// one choice: its name, what is chosen now (or a switch), a chevron; [out] leaves the app. Large text puts the value
/// under the name
class _SetRow extends StatelessWidget {
  final String title;
  final String? value;
  final Color? ink;
  final bool? on;
  final bool out;
  final VoidCallback onTap;
  const _SetRow(this.title, {this.value, this.ink, this.on, this.out = false, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    final val = value == null || value!.isEmpty
        ? null
        : Text(value!, maxLines: 1, overflow: TextOverflow.ellipsis, style: F.s(16, w: ink == null ? FontWeight.w500 : FontWeight.w700, c: ink ?? p.soft));
    final row = Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.fromLTRB(20, 6, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: F.s(16, w: FontWeight.w600, c: p.fg, h: 1.3)),
                if (big && val != null) val,
              ],
            ),
          ),
          if (!big && val != null) ...[
            const SizedBox(width: 12),
            ConstrainedBox(constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .42), child: val),
          ],
          const SizedBox(width: 10),
          if (on != null)
            ExcludeSemantics(child: Switch.adaptive(value: on!, activeTrackColor: th.acc, onChanged: (_) => onTap()))
          else
            out ? ExcludeSemantics(child: Text('↗', style: F.s(17, c: p.soft, h: 1))) : Icon2(I.chevRight, size: 17, color: p.soft),
        ],
      ),
    );
    return Semantics(
      toggled: on,
      child: Press(onTap: onTap, scale: .985, label: [title, ?value].join(', '), child: row),
    );
  }
}

class _LangList extends StatelessWidget {
  final VoidCallback onPick;
  const _LangList({required this.onPick});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final sl = app.sysLang();
    Widget row(String code, Widget lead, String name, String? sub) {
      final on = app.langPref == code;
      return Semantics(
        selected: on,
        button: true,
        label: sub != null ? '$name, $sub' : name,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            onPick();
            if (!on) app.setLang(code);
          },
          child: ExcludeSemantics(
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: on ? th.acc.withValues(alpha: .12) : null,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: on ? th.acc : p.sunk, borderRadius: BorderRadius.circular(8)),
                    child: DefaultTextStyle(
                      style: F.s(11.5, w: FontWeight.w800, c: on ? p.onAcc : p.soft, ls: .5),
                      child: lead,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: F.s(14.5, w: FontWeight.w700, c: p.fg, h: 1.25),
                        ),
                        if (sub != null) Text(sub, style: F.s(11.5, c: p.soft, h: 1.25)),
                      ],
                    ),
                  ),
                  if (on) Icon2(I.check, size: 16, color: th.acc),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        row(
          'auto',
          Icon2(I.device, size: 15, color: app.langPref == 'auto' ? p.onAcc : p.soft),
          t.auto,
          app.texts[sl]!.name,
        ),
        Container(height: 1, color: p.line, margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8)),
        for (final l in const ['id', 'en', 'th', 'vi'])
          Builder(
            builder: (c) {
              final own = app.texts[l]!.name;
              final loc = L10.text(t.names[l]);
              return row(l, Text(l.toUpperCase()), own, loc != own ? loc : null);
            },
          ),
      ],
    );
  }
}

class _VoiceList extends StatelessWidget {
  final bool loading;
  final VoidCallback onPick;
  const _VoiceList({required this.loading, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final voices = app.ttsVoices;
    final sysVoices = [for (final v in voices) if (!v.builtin) v];

    Widget row(String? name, String title, String? sub, {bool selected = false}) {
      return Semantics(
        selected: selected,
        button: true,
        label: sub != null ? '$title, $sub' : title,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            onPick();
            app.setTtsVoice(name);
          },
          child: ExcludeSemantics(
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: selected ? th.acc.withValues(alpha: .12) : null,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: F.s(14.5, w: FontWeight.w700, c: p.fg, h: 1.25),
                        ),
                        if (sub != null)
                          Text(
                            sub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: F.s(11.5, c: p.soft, h: 1.25),
                          ),
                      ],
                    ),
                  ),
                  if (selected) Icon2(I.check, size: 16, color: th.acc),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        row(null, t.ttsVoiceDef, null, selected: app.ttsVoice == null),
        if (loading && sysVoices.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text('…', style: F.s(14, c: p.soft)),
          ),
        if (sysVoices.isNotEmpty) ...[
          Container(height: 1, color: p.line, margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8)),
          for (final v in sysVoices)
            row(
              v.name,
              app.ttsVoiceLabel(v.name),
              '${v.locale}${v.offline ? ' · Offline' : ''}',
              selected: app.ttsVoice == v.name,
            ),
        ],
      ],
    );
  }
}

/// the man's voice in the simulations: automatic, one voice for both, or one of the phone's offline Mandarin voices
/// (never the main one); a pick plays a short two-voice dialogue
class _ManVoiceList extends StatelessWidget {
  final VoidCallback onPick;
  const _ManVoiceList({required this.onPick});

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final voices = [for (final v in app.ttsVoices) if (!v.builtin && v.offline && !v.active) v];

    Widget row(String value, String title, String? sub) {
      final selected = app.ttsVoiceM == value;
      return Semantics(
        selected: selected,
        button: true,
        label: sub != null ? '$title, $sub' : title,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            onPick();
            app.setTtsVoiceM(value);
          },
          child: ExcludeSemantics(
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: selected ? th.acc.withValues(alpha: .12) : null,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: F.s(14.5, w: FontWeight.w700, c: p.fg, h: 1.25)),
                        if (sub != null)
                          Text(sub, maxLines: 2, overflow: TextOverflow.ellipsis, style: F.s(11.5, c: p.soft, h: 1.25)),
                      ],
                    ),
                  ),
                  if (selected) Icon2(I.check, size: 16, color: th.acc),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        row('auto', t.ttsManAuto, t.ttsManAutoD),
        row('same', t.ttsManSame, t.ttsManSameD),
        if (voices.isNotEmpty) ...[
          Container(height: 1, color: p.line, margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8)),
          for (final v in voices) row(v.name, app.ttsVoiceLabel(v.name), v.locale),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------- cultivation days
/// the longest run: the same rules as LM.streak (practice counts, a meditation weekday and one free day a week keep it)
int bestRun(Set<int> s) {
  final all = s.toList()..sort();
  if (all.isEmpty) return 0;
  final lm = app.lm;
  var best = 0;
  for (var i = 0; i < all.length; i++) {
    if (i > 0 && s.contains(all[i] - 1)) continue;
    var d = all[i], n = 0, grace = -99;
    final end = lm.today();
    for (; d <= end; d++) {
      if (s.contains(d) || lm.isRest(d)) {
        n++;
      } else if (grace == -99 || d - grace >= 7) {
        grace = d;
        n++;
      } else {
        break;
      }
    }
    while (n > 0 && !s.contains(d - 1) && d - 1 >= all[i]) {
      d--;
      n--;
    }
    if (n > best) best = n;
  }
  return best;
}

void openStreak(BuildContext context) {
  openSheet(context, name: 'streak', (c) {
    final p = Th.pal(c);
    final t = app.t;
    final lm = app.lm;
    final s = app.memo('streak', lm.streak);
    final days = app.memo('studyDays', lm.studyDays);
    final today = lm.today();
    final wd = lm.weekday(today);
    final start = today - wd - 28;
    final best = bestRun(days);
    Widget cell(String cls, {bool now = false, String text = '', double size = 0}) {
      final done = cls == 'done', rest = cls == 'rest', fut = cls == 'fut';
      return Opacity(
        opacity: fut ? .35 : 1,
        child: Container(
          width: size > 0 ? size : null,
          height: size > 0 ? size : null,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done || fut ? null : (rest ? p.l(2).withValues(alpha: .22) : p.fgA(.05)),
            gradient: done
                ? const LinearGradient(
                    begin: Alignment(-.3, -1),
                    end: Alignment(.3, 1),
                    colors: [Color(0xffb85219), Color(0xff9c301a)],
                  )
                : null,
            border: now ? Border.all(color: p.fg, width: 2) : null,
          ),
          child: text.isEmpty
              ? null
              : Text(
                  text,
                  style: F.s(12.5, w: FontWeight.w700, c: done ? Colors.white : (rest ? p.fg : p.soft)),
                ),
        ),
      );
    }

    return SheetBody(
      title: t.strkT,
      children: [
        Row(
          children: [
            Incense(lit: s.today, size: 52),
            const SizedBox(width: 12),
            Text(
              app.fmt(s.days),
              style: F.s(40, w: FontWeight.w800, c: p.fg, h: 1, feat: F.tab),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                t.streakU(s.days),
                style: F.s(15, w: FontWeight.w700, c: p.soft),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 12),
          child: Text(
            s.today ? t.strkToday : t.strkNot,
            style: F.s(14, w: s.today ? FontWeight.w700 : FontWeight.w400, c: s.today ? p.good : p.soft),
          ),
        ),
        Semantics(
          image: true,
          label: t.strkT,
          child: ExcludeSemantics(
            child: GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              children: [
                for (final w in t.strkWd)
                  Center(
                    child: Text(
                      L10.text(w),
                      style: F.s(11, w: FontWeight.w800, c: p.mute),
                    ),
                  ),
                for (var d = start; d <= today - wd + 6; d++)
                  cell(
                    d > today ? 'fut' : (days.contains(d) ? 'done' : (lm.isRest(d) ? 'rest' : '')),
                    now: d == today,
                    text: '${lm.dayDate(d).day}',
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 4),
          child: Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              for (final (cls, i) in const [('done', 0), ('rest', 1), ('now', 3)])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    cell(cls == 'now' ? '' : cls, now: cls == 'now', size: 14),
                    const SizedBox(width: 6),
                    Text(L10.text(t.strkKey[i]), style: F.s(12, c: p.soft)),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(t.strkLead, style: F.s(13.5, c: p.soft, h: 1.45)),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            t.strkBest(app.fmt(best > s.days ? best : s.days)),
            style: F.s(13, w: FontWeight.w700, c: p.fg),
          ),
        ),
      ],
    );
  });
}

// ---------------------------------------------------------------- the short tour
/// The short tour. On first start it ends in the Chapter Map (Josh, Dec 2026, UI/UX audit); from Settings it
/// just closes. Every step can be skipped, and the sheet closes with a swipe or back as well.
void openTour(BuildContext context, bool first) {
  if (first) markNewsSeen(); // a fresh install already has what the "what's new" sheet would tell
  var toMap = false;
  final t = app.t;
  openSheet(
    context,
    name: 'tour',
    (c) => _Tour(
      steps: t.tour,
      art: _tourArt,
      lastLabel: first ? t.tourMap : t.tourDone,
      onLast: () => toMap = first,
    ),
  ).then((_) {
    if (first) {
      app.store.set('xc_onb', 1);
      if (toMap && context.mounted) app.go('syllabus');
      // Josh, 14 Dec (UI/UX audit): the daily goal and reminder sheet follows the tour once, through the start-up
      // queue so it never stacks on another sheet. Skipped, it isn't asked again (Settings and Home still open it).
      startAsk(const Duration(milliseconds: 700), (c) {
        if (app.lm.goal == null && (app.screen == 'home' || app.screen == 'syllabus')) app.openGoal?.call(c, true);
      });
    }
  });
}

// ---------------------------------------------------------------- what's new
/// Bump [whatsNewId] and replace the `news` list in content/i18n when an update brings something worth a short
/// tour. The sheet shows once per id, after the first start; the id seen is kept in `note['wn']` (ui-only).
const whatsNewId = 2;

void markNewsSeen() {
  app.note['wn'] = whatsNewId;
  app.saveNote();
}

bool get newsDue => ((app.note['wn'] as num?) ?? 0) < whatsNewId && app.t.news.isNotEmpty;

void openNews(BuildContext context) {
  markNewsSeen();
  final t = app.t;
  openSheet(
    context,
    name: 'news',
    (c) => _Tour(steps: t.news, art: _newsArt, head: t.newsHead, lastLabel: t.tourDone),
  );
}

/// Huhu tells it himself, in one of his costumes (Josh, 23 Dec 2026, mock n8)
String _tourArt(int i) => const ['start', 'bt1', 'guomu', 'r7'][i % 4];
String _newsArt(int i) => const ['start', 'spk50', 'r30', 'ear20'][i % 4];

class _Tour extends StatefulWidget {
  final List<dynamic> steps;
  final String Function(int) art;
  final String? head;
  final String lastLabel;
  final VoidCallback? onLast;
  const _Tour({required this.steps, required this.art, required this.lastLabel, this.head, this.onLast});
  @override
  State<_Tour> createState() => _TourState();
}

class _TourState extends State<_Tour> {
  int i = 0;
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final steps = widget.steps;
    final step = steps[i] as List;
    final last = i == steps.length - 1;
    return SheetBody(
      close: false,
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 12),
      children: [
        if (widget.head != null)
          Text(widget.head!, textAlign: TextAlign.center, style: F.s(14, w: FontWeight.w700, c: p.soft)),
        const SizedBox(height: 10),
        // the texts change under a still button: each step takes the height of the longest
        AnimatedSwitcher(
          duration: throughIn(context),
          reverseDuration: throughOut(context),
          transitionBuilder: fadeThrough,
          layoutBuilder: topStack,
          child: Column(
            key: ValueKey(i),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: ExcludeSemantics(child: RwBadge(widget.art(i), size: 148))),
              const SizedBox(height: 16),
              Semantics(
                header: true,
                child: Text(
                  L10.text(step[0]),
                  textAlign: TextAlign.center,
                  style: F.s(25, w: FontWeight.w800, c: p.fg, h: 1.2, ls: -.3),
                ),
              ),
              const SizedBox(height: 8),
              Rich(
                L10.text(step[1]),
                align: TextAlign.center,
                style: F.s(16, c: p.soft, h: 1.45),
                boldColor: p.fg,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Semantics(
          label: '${i + 1} / ${steps.length}',
          child: ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var k = 0; k < steps.length; k++)
                  AnimatedContainer(
                    duration: motion(context, MD.base),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: k == i ? 20 : 7,
                    height: 7,
                    decoration: BoxDecoration(color: k == i ? th.acc : p.fgA(.18), borderRadius: BorderRadius.circular(4)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        GoBtn(
          label: last ? widget.lastLabel : t.tourNext,
          wide: true,
          onTap: () {
            if (!last) {
              setState(() => i++);
            } else {
              widget.onLast?.call();
              Navigator.of(context).pop();
            }
          },
        ),
        if (!last) QuietLink(t.tourSkip, onTap: () => Navigator.of(context).pop()) else const SizedBox(height: 10),
      ],
    );
  }
}

// ---------------------------------------------------------------- the easter egg
/// seven taps on the wordmark within 2.5 s: a vermilion seal stamps 天外有天 (封 before the seal opens, 开 after)
final List<int> _eggTaps = [];
void eggTap(BuildContext context) {
  final now = DateTime.now().millisecondsSinceEpoch;
  _eggTaps.removeWhere((x) => now - x >= 2500);
  _eggTaps.add(now);
  if (_eggTaps.length < 7) return;
  _eggTaps.clear();
  Hx.seal();
  app.note['egg'] = ((app.note['egg'] as num?) ?? 0) + 1;
  app.saveNote();
  final open = app.band;
  final t = app.t;
  Timer? tm;
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: t.close,
    barrierColor: const Color.fromRGBO(14, 10, 8, .9),
    transitionDuration: motion(context, MD.step),
    pageBuilder: (c, a, _) {
      tm ??= Timer(const Duration(milliseconds: 5200), () {
        if (c.mounted) Navigator.of(c).maybePop();
      });
      return GestureDetector(
        onTap: () => Navigator.of(c).maybePop(),
        child: Semantics(
          label: '天外有天 · ${t.eggM}',
          child: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -.16),
                radius: .75,
                colors: [Color.fromRGBO(120, 24, 18, .55), Color.fromRGBO(120, 24, 18, 0)],
              ),
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(24),
            child: Material(
              type: MaterialType.transparency,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      margin: const EdgeInsets.only(bottom: 18),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFB3261E),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: sh(const [BoxShadow(color: Color.fromRGBO(179, 38, 30, .5), blurRadius: 40)]),
                      ),
                      child: Text(
                        open ? '开' : '封',
                        style: F.s(64, w: FontWeight.w900, family: F.hz, c: const Color(0xFFFFF4EA), h: 1),
                      ),
                    ),
                    Text(
                      '天外有天',
                      style: F.s(40, w: FontWeight.w900, family: F.hz, c: const Color(0xFFF3D9A0), ls: 4.8),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 12),
                      child: Text('tiān wài yǒu tiān', style: F.s(14, c: const Color(0xFFE8DCCB), ls: .6)),
                    ),
                    Text(
                      t.eggM,
                      textAlign: TextAlign.center,
                      style: F.s(16, w: FontWeight.w700, c: const Color(0xFFF6EFE4)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      open ? t.eggOpen : t.eggSealed,
                      textAlign: TextAlign.center,
                      style: F.s(13.5, c: const Color(0xFFD9CFC0)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (c, a, _, child) => FadeTransition(
      opacity: a,
      child: ScaleTransition(
        scale: Tween(begin: 1.15, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
        child: child,
      ),
    ),
  ).then((_) => tm?.cancel());
}

/// v14: the themes as small paintings (sky and the theme's ink); a pick makes time pass: the sun or moon sets behind
/// the mountains, the colours change while it is down, the new one rises with a little bounce (light motion: the
/// colours only)
class ThemeSwatches extends StatelessWidget {
  const ThemeSwatches({super.key});

  static void pick(BuildContext context, String k) {
    if (k == app.theme) return;
    Hx.tick();
    if (calmOf(context)) {
      app.setTheme(k);
      return;
    }
    sky.dip.to(
      1,
      Spr.soft,
      done: () {
        app.setTheme(k);
        sky.dip.to(0, Spr.bounce);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    Widget pv(String k) {
      if (k == 'auto') {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final s in const [SkyPal.pagi, SkyPal.sore, SkyPal.malam])
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [s.sky1, s.sky2, s.sky3],
                    ),
                  ),
                ),
              ),
          ],
        );
      }
      final q = Pal.byKey(k);
      final s = q.sky;
      return Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [s.sky1, s.sky2, s.sky3],
                  stops: const [0, .6, 1],
                ),
              ),
            ),
          ),
          if (q.black) Positioned(left: 0, right: 0, bottom: 0, height: 14, child: ColoredBox(color: q.bg)),
          Positioned(
            right: 10,
            top: 8,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(shape: BoxShape.circle, color: s.sun),
            ),
          ),
          Positioned(
            left: 8,
            bottom: 8,
            child: Container(
              width: 26,
              height: 10,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(5), color: s.primary),
            ),
          ),
        ],
      );
    }

    // one row that slides, the chosen one in view (Josh, 23 Dec 2026, mock r12)
    return Semantics(
      container: true,
      label: t.theme,
      child: NoPager(
        child: _ScrollFrom(math.max(0, themes.indexOf(app.theme) - 2) * 84.0, (c) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          controller: c,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, k) in themes.indexed)
                Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                  child: Press(
                    onTap: () => pick(context, k),
                    scale: .95,
                    selected: k == app.theme,
                    label: L10.text(t.th[k]),
                    child: SizedBox(
                      width: 76,
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: motion(context, MD.base),
                            height: 92,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: k == app.theme ? th.acc : Colors.transparent, width: 3),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: SizedBox(width: double.infinity, child: pv(k)),
                            ),
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              L10.text(t.th[k]),
                              maxLines: 1,
                              style: F.s(14, w: k == app.theme ? FontWeight.w800 : FontWeight.w500, c: p.fg, h: 1.2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        )),
      ),
    );
  }
}

/// a sideways row that starts at [from]
class _ScrollFrom extends StatefulWidget {
  final double from;
  final Widget Function(ScrollController) build;
  const _ScrollFrom(this.from, this.build);
  @override
  State<_ScrollFrom> createState() => _ScrollFromState();
}

class _ScrollFromState extends State<_ScrollFrom> {
  late final _c = ScrollController(initialScrollOffset: widget.from);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.build(_c);
}
