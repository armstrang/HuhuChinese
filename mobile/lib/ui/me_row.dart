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

class MePill extends StatelessWidget {
  /// called after the profile sheet closed, so the page can show the new name
  final VoidCallback onChanged;
  const MePill({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final set = Me.of(app);
    final me = Me.filler(app);
    final pic = ArtStore.I.has(ArtImg.personPath(me.art));
    return Press(
      // who 你 is comes first, with the button that changes it
      onTap: () => openMeHelp(context, onChanged),
      scale: .95,
      label: '${set?.label ?? '你'}. ${app.t.meHelpL}',
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: th.p.sky.pc),
                child: pic
                    ? ClipOval(child: ArtImg.person(me.art, size: 34))
                    : Text('你', style: F.s(17, w: FontWeight.w900, family: F.hz, c: th.p.sky.onPc, h: 1)),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 96),
                child: Text(
                  me.callName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: F.s(15, w: FontWeight.w800, family: F.hz, c: th.p.fg),
                ),
              ),
            ],
          ),
        ),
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
