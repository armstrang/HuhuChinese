/// What a speaking exercise needs from the phone, each with its own button (Josh, 23 Dec 2026, mocks n4 and r08): the
/// microphone, a recognizer, a Mandarin voice. Nothing here is a dead end.
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/native.dart';
import 'calm_kit.dart';
import 'glass.dart';
import 'icons.dart';
import 'live.dart' show PaperLight;
import 'theme.dart';
import 'word_ui.dart' show openTtsGuide;

class SpeechSetup extends StatefulWidget {
  /// also the voice that reads aloud
  final bool tts;
  const SpeechSetup({super.key, this.tts = false});

  static bool missing({bool tts = false}) => !app.micOK || !app.canListen || tts && !app.ttsOK;

  @override
  State<SpeechSetup> createState() => _SpeechSetupState();
}

class _SpeechSetupState extends State<SpeechSetup> {
  String? _busy;

  Future<void> _do(String k, Future<void> Function() f) async {
    if (_busy != null) return;
    setState(() => _busy = k);
    try {
      await f();
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final d = app.dna;
    Widget row(String k, String name, bool ok, String off, String act, Future<void> Function() f) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 14, 12),
      child: Row(
        children: [
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: F.s(16, w: FontWeight.w700, c: p.fg)),
                  Text(ok ? d.micOn : off, style: F.s(14, c: p.soft)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          if (ok)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Icon2(I.check, size: 20, color: p.good, width: 2.8),
            )
          else
            Press(
              onTap: () => _do(k, f),
              label: '$act, $name',
              child: Container(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 88),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: p.sky.pc, borderRadius: BorderRadius.circular(99)),
                child: _busy == k
                    ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: p.sky.onPc))
                    : Text(act, style: F.s(16, w: FontWeight.w700, c: p.sky.onPc)),
              ),
            ),
        ],
      ),
    );
    return CalmList([
      row('mic', d.micT, app.micOK, d.micOff, d.allow, app.askMic),
      if (!app.canListen) row('rec', d.recT, false, d.recOff, d.install, app.addRecognizer),
      if (widget.tts)
        row('tts', d.voiceT, app.ttsOK, d.voiceOff, d.install, () async {
          Native.I.isAndroid ? await Native.I.openTtsSettings() : openTtsGuide(context);
        }),
    ]);
  }
}

/// a spoken exercise before the phone can listen: who waits, what to set up, a way to practise without speaking
class SpeechGate extends StatelessWidget {
  final String title;
  final VoidCallback onOther;
  final double bottom;
  const SpeechGate({super.key, required this.title, required this.onOther, this.bottom = 0});
  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final d = app.dna;
    final room = MediaQuery.sizeOf(context).height > 760;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            children: [
              SizedBox(height: room ? 48 : 12),
              Center(
                child: ExcludeSemantics(
                  child: Container(
                    width: room ? 120 : 92,
                    height: room ? 120 : 92,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: p.sky.primary),
                    child: Center(child: Icon2(I.mic, size: room ? 48 : 38, color: p.onAcc, width: 2)),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: CustomPaint(
                  painter: PaperLight(p.bg),
                  child: SizedBox(
                  width: 340,
                  child: Column(
                    children: [
                      Semantics(
                        header: true,
                        child: Text(title, textAlign: TextAlign.center, style: F.s(25, w: FontWeight.w800, c: p.fg, h: 1.2, ls: -.3)),
                      ),
                      const SizedBox(height: 8),
                      Text(d.micD, textAlign: TextAlign.center, style: F.s(16, c: p.soft, h: 1.45)),
                    ],
                  ),
                ),
                ),
              ),
              const SizedBox(height: 22),
              const SpeechSetup(),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, bottom + 14),
          child: QuietLink(d.noMicOther, onTap: onOther),
        ),
      ],
    );
  }
}
