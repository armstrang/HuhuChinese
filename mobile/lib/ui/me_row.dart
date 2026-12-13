/// 你 on the Chapter Map (Josh, Dec 2026, UI/UX audit: "bisa ganti character di bagian peta map, dan ada icon tanda
/// tanya untuk menjelaskan karakter di halaman peta bab supaya orang mengenalnya"): who 你 is now, a Change button
/// that opens the profile, and a question mark that explains who 你 is in the chapter stories.
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/me.dart';
import 'art_img.dart';
import 'glass.dart';
import 'me_setup.dart' show openMeSheet;
import 'sheet.dart';
import 'theme.dart';
import 'widgets.dart';

class MeRow extends StatelessWidget {
  /// called after the profile sheet closed, so the page can show the new name
  final VoidCallback onChanged;
  const MeRow({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final t = app.t;
    final set = Me.of(app);
    final me = Me.filler(app);
    final pic = ArtStore.I.has(ArtImg.personPath(me.art));
    void change() => openMeSheet(context).then((_) => onChanged());
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
      decoration: BoxDecoration(color: p.cardC, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Expanded(
            child: Press(
              onTap: change,
              label: '${set?.label ?? '你'}. ${set == null ? t.meRowNew(me.callName) : t.meRowSub}. ${t.meChange}',
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: th.acc.withValues(alpha: .14)),
                      child: pic
                          ? ClipOval(child: ArtImg.person(me.art, size: 44))
                          : Text('你', style: F.s(22, w: FontWeight.w900, family: F.hz, c: th.acc)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            set == null ? '你' : '你 · ${me.callName}',
                            style: F.s(15, w: FontWeight.w800, family: F.hz, c: p.fg),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            set == null ? t.meRowNew(me.callName) : t.meRowSub,
                            style: F.s(13, c: p.soft, h: 1.3),
                          ),
                          // under the text, so large text keeps the whole width (the row is the tap target)
                          const SizedBox(height: 3),
                          Text(t.meChange, style: F.s(14, w: FontWeight.w700, c: th.acc)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Press(
            onTap: () => openMeHelp(context, onChanged),
            label: t.meHelpL,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: th.acc, width: 1.6)),
                  child: Text('?', style: F.s(15, w: FontWeight.w800, c: th.acc, h: 1)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// who 你 is, in a short sheet, with a button that opens the profile
void openMeHelp(BuildContext context, VoidCallback onChanged) {
  var go = false;
  openSheet(
    context,
    name: 'meHelp',
    (c) {
      final th = Th.of(c);
      final p = th.p;
      final t = app.t;
      return SheetBody(
        title: t.meHelpT,
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 12),
              child: ExcludeSemantics(
                child: Text('你', style: F.s(52, w: FontWeight.w900, family: F.hz, c: th.acc)),
              ),
            ),
          ),
          Rich(t.meHelpB1, style: F.s(15, c: p.fg, h: 1.5), boldColor: p.fg),
          const SizedBox(height: 10),
          Rich(t.meHelpB2, style: F.s(15, c: p.soft, h: 1.5), boldColor: p.fg),
          const SizedBox(height: 18),
          MainBtn(
            t.meHelpGo,
            wide: true,
            onTap: () {
              go = true;
              Navigator.of(c).pop();
            },
          ),
        ],
      );
    },
  ).then((_) {
    if (go && context.mounted) openMeSheet(context).then((_) => onChanged());
  });
}
