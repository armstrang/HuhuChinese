/// 你's profile (app/me.dart): shown once before the first lesson, and from the chapter sheet to change it. Gender,
/// an optional Chinese name, home country, one of four ink looks. One main button.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsService;

import '../app/app.dart';
import '../app/haptics.dart';
import '../app/me.dart';
import 'art_img.dart';
import 'kit.dart' show Hit48, SegPill;
import '../app/own_voice.dart';
import '../app/speaking_i18n.dart';
import 'lesson/common.dart' show LMain;
import 'glass.dart';
import 'sheet.dart';
import 'theme.dart';

class MeSetup extends StatefulWidget {
  /// called after the profile was saved
  final VoidCallback onDone;
  const MeSetup({super.key, required this.onDone});
  @override
  State<MeSetup> createState() => _MeSetupState();
}

class _MeSetupState extends State<MeSetup> {
  late Me me = Me.of(app) ?? Me.first(app.lang);
  late final TextEditingController name = TextEditingController(text: me.name);

  /// Josh, 14 Dec (UI/UX audit): a first profile starts with no gender picked, except in Thai, whose lines change
  /// with 你's gender (ผม/ฉัน, ครับ/ค่ะ) and so start male
  late bool picked = Me.of(app) != null || app.lang == 'th';

  /// a tap on Save before a gender is picked: the gender row lights up for a moment
  bool _nudge = false;
  Timer? _nudgeTm;

  @override
  void dispose() {
    _nudgeTm?.cancel();
    name.dispose();
    super.dispose();
  }

  void _save() {
    if (!picked) {
      Hx.no();
      // QA retest 15 Dec (R3-4): the flash and the buzz reach nobody who listens with TalkBack, so it is said too
      SemanticsService.sendAnnouncement(
        View.of(context),
        SpeakingCopy(app.lang).meGenderFirst,
        Directionality.of(context),
      );
      setState(() => _nudge = true);
      _nudgeTm?.cancel();
      _nudgeTm = Timer(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => _nudge = false);
      });
      return;
    }
    final n = name.text.trim();
    Hx.ok();
    Me.save(app, me.copyWith(name: n, py: n.isEmpty ? '' : Me.pinyinOf(app, n)));
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final lang = app.lang;
    Widget head(String s) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Text(s, style: F.s(16, w: FontWeight.w700, c: p.fg)),
    );
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.meSub, style: F.s(16, c: p.soft, h: 1.4)),
          head(t.meGender),
          AnimatedContainer(
            duration: motion(context, MD.base),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _nudge ? th.acc : Colors.transparent, width: 2),
            ),
            child: SegPill(
              wide: true,
              height: 48,
              items: [t.meMale, t.meFemale],
              selected: picked ? (me.female ? 1 : 0) : -1,
              onSelect: (i) => setState(() {
                picked = true;
                me = me.copyWith(g: i == 1 ? 'f' : 'm');
              }),
              label: t.meGender,
            ),
          ),
          head(t.meLook),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var k = 0; k < meLooks; k++)
                Builder(
                  builder: (context) {
                    // the looks are drawn per gender: before a pick they take turns, and choosing one chooses its gender too
                    final g = picked ? me.g : (k.isEven ? 'm' : 'f');
                    final on = picked && k == me.look;
                    return Press(
                      label: '${t.meLook} ${k + 1}, ${g == 'f' ? t.meFemale : t.meMale}',
                      selected: on,
                      onTap: () => setState(() {
                        picked = true;
                        me = me.copyWith(g: g, look: k);
                      }),
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: p.sky.pc,
                          border: Border.all(color: on ? p.pick : Colors.transparent, width: 3),
                        ),
                        alignment: Alignment.center,
                        child: ExcludeSemantics(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // (its number, until the pictures are on the phone)
                              Text('${k + 1}', style: F.s(20, w: FontWeight.w700, c: p.sky.onPc)),
                              ClipOval(child: ArtImg.person('ni-$g$k', size: 66)),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
          head(t.meName),
          DecoratedBox(
            decoration: BoxDecoration(color: p.cardC, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line)),
            child: TextField(
              controller: name,
              maxLength: Me.nameMost,
              style: F.s(20, family: F.hz, c: p.fg),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: t.meNameHint,
                hintStyle: F.s(16, c: p.soft),
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(t.meNameNote, style: F.s(13, c: p.soft, h: 1.35)),
          head(t.meCountry),
          Wrap(
            spacing: 8,
            // audit 14 Dec: each chip has a 48 dp finger area, which already spaces the rows
            runSpacing: 0,
            children: [
              for (final c in meCountries)
                Press(
                  onTap: () => setState(() => me = me.copyWith(country: c.code)),
                  child: Hit48(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: c.code == me.country ? p.pick : p.cardC,
                        border: Border.all(color: c.code == me.country ? p.pick : p.line),
                      ),
                      child: Text(
                        c.tr[lang] ?? c.tr['en']!,
                        style: F.s(14, w: FontWeight.w700, c: c.code == me.country ? p.onPick : p.fg),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          // before a gender is picked Save looks as if it waits but still answers, pointing at the gender row
          LMain(label: t.meSave, wait: !picked, onTap: _save),
          // 你's lines recorded in the learner's own voice stay on the phone; one tap deletes them all
          FutureBuilder<Set<String>>(
            future: OwnVoice.instance.known(),
            builder: (context, snap) => (snap.data?.isNotEmpty ?? false)
                ? Center(
                    child: TextButton(
                      onPressed: () async {
                        await OwnVoice.instance.deleteAll();
                        if (!context.mounted) return;
                        ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(t.meDelVoiceDone)));
                        setState(() {});
                      },
                      child: Text(t.meDelVoice),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
    );
  }
}

/// the profile in a sheet (from the chapter sheet)
Future<void> openMeSheet(BuildContext context) => openSheet<void>(
  context,
  (ctx) => SheetBody(
    title: app.t.meTitle,
    children: [MeSetup(onDone: () => Navigator.of(ctx).maybePop())],
  ),
);
