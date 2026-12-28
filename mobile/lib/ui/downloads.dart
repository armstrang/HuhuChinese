/// Home's small download button and the Downloads sheet (Josh, 27 Dec 2026): what is not on the phone yet, how large
/// it is, one button for all of it. Mobile data is asked about first, with the size. When nothing is missing the
/// button is gone; Settings › Data keeps a way in.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/downloads.dart';
import '../app/downloads_i18n.dart';
import '../app/native.dart';
import 'calm_kit.dart';
import 'flat.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart';
import 'sheet.dart';
import 'theme.dart';
import 'word_ui.dart' show askTts;

DownloadsCopy get _c => DownloadsCopy(app.lang);

/// the packs, and the app for the phone's voice (and a change of language or theme)
Listenable get _news => Listenable.merge([Downloads.I, app]);

/// what Settings' row and TalkBack say: how far it is, else how much is missing
String downloadsState() {
  final d = Downloads.I;
  final v = d.progress;
  if (v != null) return _c.pct((v * 100).floor());
  if (d.missingN > 0) return _c.missing(d.missingN);
  return d.complete ? _c.here : '';
}

/// under Settings on Home: there only while something is missing; a ring runs around it during a download
class DownloadBtn extends StatefulWidget {
  const DownloadBtn({super.key});
  @override
  State<DownloadBtn> createState() => _DownloadBtnState();
}

class _DownloadBtnState extends State<DownloadBtn> {
  @override
  void initState() {
    super.initState();
    if (Native.I.isAndroid) unawaited(Downloads.I.refresh());
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _news,
    builder: (context, _) {
      final d = Downloads.I;
      if (d.missingN == 0) return const SizedBox.shrink();
      final p0 = Th.of(context).p, p = p0.paper ?? p0;
      final v = d.progress;
      return Press(
        onTap: () => openDownloads(context),
        scale: .9,
        label: '${_c.title}, ${downloadsState()}',
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: p.cardC, shape: BoxShape.circle),
              child: CustomPaint(
                painter: v == null ? null : _Ring(v, p.sky.primary, p.line),
                child: Center(child: Icon2(I.download, size: v == null ? 21 : 17, color: p.sky.primary)),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _Ring extends CustomPainter {
  final double v;
  final Color ink, track;
  const _Ring(this.v, this.ink, this.track);
  @override
  void paint(Canvas c, Size s) {
    final r = (Offset.zero & s).deflate(3.5);
    final b = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    c
      ..drawArc(r, 0, 6.2832, false, b..color = track)
      ..drawArc(r, -1.5708, 6.2832 * v.clamp(.02, 1), false, b..color = ink);
  }

  @override
  bool shouldRepaint(_Ring o) => o.v != v || o.ink != ink || o.track != track;
}

void openDownloads(BuildContext context) {
  unawaited(Downloads.I.refresh());
  openSheet(context, name: 'downloads', (_) => const _Downloads());
}

class _Downloads extends StatefulWidget {
  const _Downloads();
  @override
  State<_Downloads> createState() => _DownloadsState();
}

class _DownloadsState extends State<_Downloads> {
  /// asked for off Wi-Fi: the sheet asks about mobile data first
  List<String>? _ask;

  Future<void> _get(List<String> ids) async {
    // (the network may have changed since the sheet opened)
    await Downloads.I.refresh();
    if (!mounted) return;
    if (Downloads.I.metered) {
      setState(() => _ask = ids);
    } else {
      unawaited(Downloads.I.start(ids));
    }
  }

  void _answer(bool data) {
    unawaited(Downloads.I.start(_ask!, data: data));
    setState(() => _ask = null);
  }

  Widget _mark(Pal p) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(color: p.sky.primary, shape: BoxShape.circle),
    child: Center(child: Icon2(I.download, size: 21, color: p.sky.onPrimary)),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _news,
    builder: (context, _) {
      final p = Th.themePal(context), c = _c, d = Downloads.I;
      final ask = _ask;
      if (ask != null) {
        final mb = d.packs.where((x) => ask.contains(x.id)).fold(0, (n, x) => n + x.mb);
        return SheetBody(
          key: const ValueKey('ask'),
          title: c.askT,
          lead: _mark(p),
          sub: c.askSub,
          children: [
            Text(c.askD(mb), style: F.s(16, c: p.fg, h: 1.45)),
            const SizedBox(height: 18),
            GoBtn(label: c.askWait, wide: true, onTap: () => _answer(false)),
            const SizedBox(height: 4),
            QuietLink(c.askNow, onTap: () => _answer(true)),
          ],
        );
      }
      final open = [for (final x in d.missing) if (x.open) x];
      final active = [for (final x in d.missing) if (x.active) x];
      final waiting = [for (final x in active) if (x.s == 'wait') x];
      return SheetBody(
        key: const ValueKey('list'),
        title: c.title,
        lead: _mark(p),
        sub: d.missingN == 0
            ? (d.complete ? c.subAll : null)
            : d.missing.isEmpty
            ? c.subVoice
            : d.progress != null
            ? c.subBusy
            : c.sub,
        children: [
          CalmList([
            for (final x in d.packs) _PackRow(x, onGet: () => _get([x.id])),
            if (Native.I.isAndroid)
              CalmRow(
                icon: (FI.ears, Pig.cin),
                title: c.name('tts'),
                sub: c.what('tts'),
                trailing: d.voiceMissing
                    ? _Act(c.install, '${c.install}, ${c.name('tts')}', () {
                        final nav = Navigator.of(context);
                        nav.pop();
                        unawaited(askTts(nav.context));
                      })
                    : _Here(c.here),
              ),
          ]),
          if (open.length > 1) ...[
            const SizedBox(height: 14),
            GoBtn(
              label: c.all(open.fold(0, (n, x) => n + x.mb)),
              wide: true,
              onTap: () => _get([for (final x in open) x.id]),
            ),
          ],
          if (waiting.isNotEmpty && d.metered)
            QuietLink(c.askNow, onTap: () => unawaited(d.start([for (final x in waiting) x.id], data: true)))
          else if (open.isEmpty && active.length > 1)
            QuietLink(c.stopAll, onTap: () => unawaited(d.cancel([for (final x in active) x.id]))),
          if (open.length > 1) ...[
            const SizedBox(height: 10),
            Text(c.free, textAlign: TextAlign.center, style: F.s(14, c: p.soft, h: 1.35)),
          ],
        ],
      );
    },
  );
}

/// one pack: its picture, what it is for and its size, how far it is, what can be done
class _PackRow extends StatelessWidget implements RowEdge {
  final Pack x;
  final VoidCallback onGet;
  const _PackRow(this.x, {required this.onGet});
  @override
  double get edge => CalmRow.words;

  static const _icon = {'voice': (FI.wave, Pig.az), 'art': (FI.image, Pig.och), 'asr': (FI.talk, Pig.mal)};

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context), c = _c;
    final name = c.name(x.id);
    final size = c.mb(x.mb);
    final sub = switch (x.s) {
      'dl' => x.total > 0 ? c.of(x.doneMb, x.mb) : '${c.starting} · $size',
      'wait' => '${c.waits} · $size',
      'fail' => c.failed(x.why),
      'here' => c.what(x.id),
      _ => '${c.what(x.id)} · $size',
    };
    void stop() => unawaited(Downloads.I.cancel([x.id]));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalmRow(
          icon: _icon[x.id],
          title: name,
          sub: sub,
          trailing: switch (x.s) {
            'here' => _Here(c.here),
            'dl' || 'wait' => _Act(c.stop, '${c.stop}, $name', stop),
            'fail' => _Act(c.again, '${c.again}, $name', onGet),
            _ => _Act(c.get, '${c.get}, $name, $size', onGet),
          },
        ),
        if (x.s == 'dl')
          Padding(
            padding: const EdgeInsets.fromLTRB(CalmRow.words, 0, 14, 12),
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  height: 5,
                  color: p.line,
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: x.total > 0 ? (x.done / x.total).clamp(.02, 1.0) : .02,
                    heightFactor: 1,
                    child: ColoredBox(color: p.sky.primary),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Act extends StatelessWidget {
  final String text, label;
  final VoidCallback onTap;
  const _Act(this.text, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => Press(
    onTap: onTap,
    scale: .95,
    label: label,
    // (48 to tap, the word at the row's right edge however short it is)
    child: ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: Align(
        alignment: Alignment.centerRight,
        widthFactor: 1,
        heightFactor: 1,
        child: Text(text, style: F.s(16, w: FontWeight.w700, c: Th.of(context).acc)),
      ),
    ),
  );
}

class _Here extends StatelessWidget {
  final String text;
  const _Here(this.text);
  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon2(I.check, size: 17, color: p.good),
        const SizedBox(width: 5),
        Text(text, style: F.s(14, c: p.soft)),
      ],
    );
  }
}
