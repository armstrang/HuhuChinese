/// The guided lesson's answers (ui/lesson.dart): the answer box (type, or speak where the phone listens), the pieces
/// to put in order, and a list of options.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/haptics.dart';
import '../../app/native.dart';
import '../glass.dart';
import '../icons.dart';
import '../keyboard.dart';
import '../live.dart' show lowRoom;
import '../theme.dart';
import '../ans_mark.dart';
import '../answer_room.dart';
import 'common.dart';
import 'motion_fx.dart' show Kick, KickKind;
import '../kit.dart' show Tonal;
import '../turn.dart';
import '../widgets.dart' show OneWord;

/// what the answer box answers: the line or the task, shown again right above the box while the keyboard is open
/// (round 2, Dec 2026: on a phone the keyboard covered the clerk's line the learner was answering)
class AnswerAsk {
  /// who says it (a cast id; null for a task in the learner's own language)
  final String? who;
  final String text;

  /// [text] is a Chinese line (hanzi type), else a task in the interface language
  final bool hanzi;
  final String sub;
  final VoidCallback? onPlay;
  const AnswerAsk(this.text, {this.who, this.hanzi = true, this.sub = '', this.onPlay});
}

/// a free answer: a text field, and the microphone where the phone listens. [onAnswer] gets the text and whether it
/// was spoken (with the speaking score against [target]).
///
/// The dock (round 2): while the field has focus and the keyboard is open, [ask] shows again in one or two lines above
/// the field, and the page keeps the quote, the field and the button just above the keyboard. Nothing animates on its
/// own: it follows the keyboard, which the OS animates.
class AnswerBox extends StatefulWidget {
  final String target;
  final String hint;
  final bool enabled;
  final void Function(String text, {bool spoken, int score}) onAnswer;

  /// with nothing written yet the main button goes on without an answer (the try-first step)
  final VoidCallback? onSkip;

  /// the line or task this answers, quoted in the dock
  final AnswerAsk? ask;

  /// help that stays at hand while typing (the key words of the 景 step), under the quote in the dock
  final Widget? extra;

  /// an answer nobody marks (the 景 step's first try): "Skip for now" as a quiet button while empty, then "Save
  /// answer" (round 2: a main "Next" on an empty box read as being told to answer in hanzi at once)
  final bool free;

  /// the microphone beside the field (plan v10: the mic is only for 仿 Tiru; the other steps are typed)
  final bool talk;
  const AnswerBox({
    super.key,
    required this.target,
    required this.hint,
    required this.onAnswer,
    this.enabled = true,
    this.onSkip,
    this.ask,
    this.extra,
    this.free = false,
    this.talk = true,
  });
  @override
  State<AnswerBox> createState() => AnswerBoxState();
}

class AnswerBoxState extends State<AnswerBox> {
  final _c = TextEditingController();
  final _focus = FocusNode(debugLabel: 'answer');
  final _box = GlobalKey();
  final _row = GlobalKey();
  bool busy = false;
  String partial = '';
  double _kbSeen = 0;

  /// put [s] into the field where the caret is (a key word tapped). Pinyin the keyboard is still composing (shown
  /// underlined in the field) stays the keyboard's: the word goes just before it and the composing range moves with
  /// it, so the keyboard's own commit cannot cut the pinyin or write the word twice. With no caret yet (the field was
  /// never focused) the word goes at the end. Each tap adds the word once more (a line may use a word twice).
  void insert(String s) {
    final v = _c.value;
    final n = v.text.length;
    final comp = v.composing;
    if (comp.isValid && !comp.isCollapsed && comp.end <= n) {
      final sel = v.selection.isValid ? v.selection : TextSelection.collapsed(offset: comp.end);
      int moved(int x) => x >= comp.start ? x + s.length : x;
      _c.value = TextEditingValue(
        text: v.text.replaceRange(comp.start, comp.start, s),
        selection: TextSelection(baseOffset: moved(sel.baseOffset), extentOffset: moved(sel.extentOffset)),
        composing: TextRange(start: comp.start + s.length, end: comp.end + s.length),
      );
    } else {
      final sel = v.selection.isValid ? v.selection : TextSelection.collapsed(offset: n);
      final a = sel.start.clamp(0, n), b = sel.end.clamp(a, n);
      _c.value = TextEditingValue(
        text: v.text.replaceRange(a, b, s),
        selection: TextSelection.collapsed(offset: a + s.length),
      );
    }
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
    if (widget.talk && lessonCanTalk()) unawaited(app.prepareSpeech());
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _focus.dispose();
    _c.dispose();
    if (busy) Native.I.listenStop();
    super.dispose();
  }

  void _onFocus() {
    if (!mounted) return;
    setState(() {});
    if (_focus.hasFocus) _reveal();
  }

  /// keep the whole box (quote, field, button) above the keyboard; only scrolls when its end is hidden
  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _box.currentContext;
      if (!mounted || c == null || !_focus.hasFocus) return;
      Scrollable.ensureVisible(c, alignment: 1, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
    });
  }

  Future<void> _mic() async {
    if (busy) {
      Native.I.listenStop();
      return;
    }
    app.stopSpeaking();
    _focus.unfocus();
    setState(() {
      busy = true;
      partial = '';
    });
    try {
      final r = await app.hear(widget.target, onEvent: (ev) {
        if (mounted && ev['t'] == 'partial') setState(() => partial = '${ev['v']}');
      });
      if (!mounted) return;
      setState(() => busy = false);
      if (r == null || r.heard.isEmpty) return;
      _c.text = r.heard;
      widget.onAnswer(r.heard, spoken: true, score: (r.share(widget.target) * 100).round());
    } catch (_) {
      if (mounted) setState(() => busy = false);
    } finally {
      if (busy && mounted) setState(() => busy = false);
    }
  }

  void _send() {
    final s = _c.text.trim();
    if (s.isEmpty) return;
    _focus.unfocus();
    widget.onAnswer(s);
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final kb = KeyboardRoom.inset(context);
    final docked = _focus.hasFocus && kb > KeyboardRoom.open;
    if (docked && kb != _kbSeen) _reveal();
    _kbSeen = kb;
    final ask = widget.ask;
    // a phone lying down has room for one row over the keyboard: the line stands beside the field, not over it (D4)
    final side = docked && ask != null && lowRoom(context);
    // Josh, 20 Dec 2026 ("tidak bisa buka keyboard sama sekali"): the field's row keeps its element when the dock's
    // quote and key words come in above it. Unkeyed, the Column dropped the row and built a new TextField the
    // moment the keyboard opened; the new one held no connection to the keyboard, so the keyboard closed again
    // at once and the dock folded away.
    final field = Row(
          key: _row,
          children: [
            Expanded(
              child: TextField(
                controller: _c,
                focusNode: _focus,
                enabled: widget.enabled && !busy,
                minLines: 1,
                maxLines: 3,
                scrollPadding: side ? const EdgeInsets.all(4) : fieldScrollPadding,
                style: F.s(19, family: F.hz, c: p.fg),
                decoration: InputDecoration(
                  hintText: busy ? (partial.isEmpty ? t.lsListening : partial) : widget.hint,
                  hintStyle: F.s(14.5, c: p.soft),
                  filled: true,
                  fillColor: p.surface,
                  constraints: const BoxConstraints(minHeight: lessonTap + 8),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: p.line)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: p.line)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: th.acc, width: 1.5)),
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _send(),
                onChanged: (_) => setState(() {}),
              ),
            ),
            if (widget.talk && lessonCanTalk()) ...[
              const SizedBox(width: 8),
              Press(
                onTap: widget.enabled ? _mic : null,
                label: t.lsSay,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: busy ? p.bad : p.sky.primary, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Icon2(busy ? I.pause : I.mic, size: 24, color: p.sky.onPrimary),
                ),
              ),
            ],
            // in the dock the main button sits beside the field (a full-width one would not fit over the keyboard)
            if (docked) ...[
              const SizedBox(width: 8),
              Opacity(
                opacity: _c.text.trim().isEmpty || !widget.enabled ? .45 : 1,
                // QA retest of UI round 2 (minor 5): with nothing typed the button takes no tap, so TalkBack reads
                // it as dimmed (a do-nothing tap was read as an active button)
                child: Press(
                  onTap: _c.text.trim().isEmpty || !widget.enabled ? null : _send,
                  label: widget.free ? t.lsSaveAns : t.lsCheck,
                  child: Container(
                    width: lessonTap,
                    height: lessonTap,
                    decoration: BoxDecoration(color: th.acc, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Icon2(I.check, size: 22, color: p.onAcc),
                  ),
                ),
              ),
            ],
          ],
        );
    return Column(
      key: _box,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (side)
          Row(
            children: [
              Expanded(child: _Quote(key: ValueKey(ask.text), ask: ask, onSize: _reveal, side: true)),
              const SizedBox(width: 10),
              Expanded(child: field),
            ],
          )
        else if (docked && ask != null) _Quote(key: ValueKey(ask.text), ask: ask, onSize: _reveal),
        if (docked && widget.extra != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            // one row that scrolls sideways, so the dock stays low over the keyboard
            child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: widget.extra),
          ),
        if (!side) field,
        if (!docked) const SizedBox(height: 12),
        if (docked)
          const SizedBox(height: 8)
        else if (widget.onSkip != null && _c.text.trim().isEmpty)
          widget.free
              ? Padding(padding: const EdgeInsets.only(top: 8), child: Tonal(label: t.lsSkipNow, wide: true, onTap: widget.enabled ? widget.onSkip : null))
              : LMain(label: t.lsNext, onTap: widget.enabled ? widget.onSkip : null)
        else
          LMain(
            label: widget.free ? t.lsSaveAns : t.lsCheck,
            onTap: widget.enabled && _c.text.trim().isNotEmpty ? _send : null,
          ),
      ],
    );
  }
}

/// the dock's quote: who speaks and the line, one or two lines (one at large text), tap to hear it again.
/// QA retest of UI round 2 (minor 4): a tap on the line shows all of it (at the largest text one line cut most
/// lines short); another tap folds it again
class _Quote extends StatefulWidget {
  final AnswerAsk ask;

  /// called after the line opens or folds, so the box keeps its field and button above the keyboard
  final VoidCallback onSize;

  /// beside the field: two lines also at large text
  final bool side;
  const _Quote({super.key, required this.ask, required this.onSize, this.side = false});
  @override
  State<_Quote> createState() => _QuoteState();
}

class _QuoteState extends State<_Quote> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final ask = widget.ask;
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final big = MediaQuery.textScalerOf(context).scale(10) > 13;
    final line = Text(
      ask.text,
      maxLines: _open ? null : (big && !widget.side ? 1 : 2),
      overflow: _open ? TextOverflow.visible : TextOverflow.ellipsis,
      style: ask.hanzi ? F.s(17, family: F.hz, c: p.fg, h: 1.3) : F.s(14.5, w: FontWeight.w600, c: p.fg, h: 1.35),
    );
    return Semantics(
      container: true,
      // a line someone says is an "Ucapan", a task with no speaker a "Tugas" (QA UR2-8: "Pertanyaan" read every
      // line as a question)
      label: '${ask.who != null ? t.lsAskLabel : t.lsAskTask}: ${ask.text}${ask.sub.isEmpty ? '' : ', ${ask.sub}'}',
      excludeSemantics: ask.onPlay == null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
        decoration: BoxDecoration(
          color: p.cardC,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.line),
        ),
        child: Row(
          children: [
            if (ask.who != null) ...[Avatar(ask.who!, size: 24), const SizedBox(width: 8)],
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  setState(() => _open = !_open);
                  widget.onSize();
                },
                child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: ExcludeSemantics(child: line)),
              ),
            ),
            if (ask.onPlay != null)
              Press(
                onTap: ask.onPlay!,
                label: t.lsAskPlay,
                child: SizedBox(
                  width: lessonTap,
                  height: lessonTap,
                  child: Center(child: Icon2(I.speaker, size: 20, color: th.acc)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// a Chinese text with its pinyin under it; [py] null or empty = the text alone
class WithPy extends StatelessWidget {
  final String? py;
  final Widget child;
  const WithPy(this.py, this.child, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = py ?? '';
    if (s.isEmpty) return child;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [child, OneWord(s, style: F.s(14, w: FontWeight.w500, c: Th.of(context).p.soft, h: 1.3))],
    );
  }
}

/// the pieces of a sentence: tap them in order; the built sentence goes to [onDone] once all are placed
class PiecesBox extends StatefulWidget {
  final List<String> pieces;

  /// the pinyin of each piece, written under it (HSK 1: a beginner cannot read them yet)
  final List<String>? py;
  final int seed;
  final void Function(String built) onDone;
  final bool enabled;
  const PiecesBox({super.key, required this.pieces, required this.onDone, this.py, this.seed = 0, this.enabled = true});
  @override
  State<PiecesBox> createState() => _PiecesBoxState();
}

class _PiecesBoxState extends State<PiecesBox> {
  late List<int> order = _mixed();
  final picked = <int>[];

  /// shuffled, but never already in order
  List<int> _mixed() {
    final n = widget.pieces.length;
    final o = List.generate(n, (i) => i)..shuffle(math.Random(widget.seed));
    if (n > 1 && List.generate(n, (i) => o[i] == i).every((x) => x)) o.insert(0, o.removeLast());
    return o;
  }

  void _tap(int k) {
    if (!widget.enabled || picked.contains(k)) return;
    Hx.tick();
    setState(() => picked.add(k));
    if (picked.length == widget.pieces.length) widget.onDone(picked.map((i) => widget.pieces[i]).join());
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final big = roomy(context);
    Widget chip(int k, {bool placed = false}) => Press(
      onTap: () => placed ? null : _tap(k),
      label: widget.pieces[k],
      child: Container(
        constraints: BoxConstraints(minHeight: big ? 60 : lessonTap, minWidth: big ? 60 : lessonTap),
        padding: EdgeInsets.symmetric(horizontal: big ? 17 : 14, vertical: widget.py == null ? 0 : 6),
        decoration: BoxDecoration(
          color: placed ? Color.alphaBlend(th.acc.withValues(alpha: .14), p.cardC) : p.cardC,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: placed ? th.acc : p.line),
        ),
        // as wide as the piece (a Container's own alignment would stretch it over the whole row)
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: WithPy(
            widget.py?[k],
            Text(widget.pieces[k], style: F.s(big ? 25 : 20, family: F.hz, w: big ? FontWeight.w600 : FontWeight.w400, c: p.fg)),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: BoxConstraints(minHeight: big ? 148 : lessonTap + 16),
          padding: EdgeInsets.all(big ? 12 : 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(big ? 24 : 16),
            border: Border.all(color: p.line),
            color: p.surface,
          ),
          child: Wrap(spacing: 6, runSpacing: 6, children: [for (final k in picked) chip(k, placed: true)]),
        ),
        SizedBox(height: big ? 16 : 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in order)
              AnimatedOpacity(
                opacity: picked.contains(k) ? 0 : 1,
                duration: motion(context, MD.fast),
                child: IgnorePointer(ignoring: picked.contains(k), child: chip(k)),
              ),
          ],
        ),
        if (picked.isNotEmpty && widget.enabled)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(picked.clear),
              style: TextButton.styleFrom(minimumSize: const Size(lessonTap, lessonTap)),
              child: Text(t.lsClear, style: F.s(14, w: FontWeight.w700, c: th.acc)),
            ),
          ),
      ],
    );
  }
}

/// options to pick from; after the pick the right one turns green and a wrong pick red
class Choices extends StatelessWidget {
  final List<String> opts;

  /// the pinyin of each option, written under it (HSK 1)
  final List<String>? py;
  final int ans;
  final int? picked;
  final bool hanzi;
  final void Function(int k) onPick;
  const Choices({super.key, required this.opts, required this.ans, required this.picked, required this.onPick, this.py, this.hanzi = true});
  @override
  Widget build(BuildContext context) {
    final p = Th.of(context).p;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var k = 0; k < opts.length; k++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Trail(k: k + 1, child: Press(
              onTap: () => picked == null ? onPick(k) : null,
              label: opts[k],
              // the right option pops, a wrong pick shakes (plan v8 E)
              child: Kick(
                kind: picked == null ? KickKind.none : (k == ans ? KickKind.pop : (k == picked ? KickKind.shake : KickKind.none)),
                child: AnimatedContainer(
                duration: motion(context, MD.base),
                constraints: BoxConstraints(minHeight: AnsRoom.of(context) ?? 64),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: picked == null ? p.cardC : (k == ans ? p.sky.okBg : (k == picked ? p.sky.badBg : p.cardC)),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: picked != null && k == ans ? p.good : (picked == k ? p.bad : p.line),
                    width: picked != null && (k == ans || k == picked) ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: WithPy(
                        py?[k],
                        AnsText(child: Text(
                          opts[k],
                          style: hanzi
                              ? F.s(opts[k].runes.length > 12 ? 20 : 25, family: F.hz, w: FontWeight.w600, c: picked == null || k == ans || k == picked ? p.fg : p.soft, h: 1.3)
                              : F.s(17, w: FontWeight.w600, c: picked == null || k == ans || k == picked ? p.fg : p.soft, h: 1.35),
                        )),
                      ),
                    ),
                    if (picked != null && (k == ans || k == picked)) ...[
                      const SizedBox(width: 10),
                      AnsMark(ok: k == ans, word: AnsMark.roomFor(context)),
                    ],
                  ],
                ),
              ),
              ),
            )),
          ),
      ],
    );
  }
}

