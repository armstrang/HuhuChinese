/// Recurring lesson characters guide (`?` button on the Syllabus Map): introduces the eight
/// characters learners meet across HSK 1–6 chapters in one calm scrollable list (no filter chrome),
/// using real cast portraits (`ArtImg.person`) with hanzi fallback and a direct shortcut to set up `你`.
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/me.dart';
import 'art_img.dart';
import 'calm_kit.dart' show CalmList, QuietLine, RowAt;
import 'flat.dart' show FI, Pig;
import 'glass.dart';
import 'icons.dart';
import 'kit.dart' show TextLink;
import 'me_setup.dart' show openMeSheet;
import 'sheet.dart';
import 'theme.dart';

/// Compact `?` button placed beside `MePill` in the Syllabus Map header (`Capsule`).
/// Keeps a full 48×48 dp touch target for Switch Access & TalkBack.
class CastGuideBtn extends StatelessWidget {
  final VoidCallback? onChanged;
  const CastGuideBtn({super.key, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    return Press(
      key: const ValueKey('syllabus_cast_help_btn'),
      onTap: () => openCastSheet(context, onChanged: onChanged),
      scale: .94,
      label: app.t.castGuideL,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        child: Center(
          child: ExcludeSemantics(child: Icon2(I.help, size: 23, color: th.p.fg)),
        ),
      ),
    );
  }
}

typedef _CastItem = ({
  String id,
  String art,
  String hanzi,
  String? extraName,
  String pinyin,
  String tag,
  String level,
  String desc,
  bool isMe,
});

/// Opens the bottom sheet introducing the 8 recurring lesson characters.
void openCastSheet(BuildContext context, {VoidCallback? onChanged}) {
  var openProfile = false;
  openSheet(
    context,
    name: 'castGuide',
    (c) {
      final t = app.t;
      final me = Me.filler(app);
      final set = Me.of(app);
      final customName = set != null && me.callName != '你' ? me.callName : null;

      final items = <_CastItem>[
        (
          id: 'ni',
          art: me.art,
          hanzi: '你',
          extraName: customName,
          pinyin: 'nǐ',
          tag: t.castTagNi,
          level: 'HSK 1–6',
          desc: t.castDescNi,
          isMe: true,
        ),
        (
          id: 'huhu',
          art: 'huhu',
          hanzi: '虎虎',
          extraName: null,
          pinyin: 'Hǔhu',
          tag: t.castTagHuhu,
          level: t.castLvAll,
          desc: t.castDescHuhu,
          isMe: false,
        ),
        (
          id: 'wangdan',
          art: 'wangdan',
          hanzi: '王丹',
          extraName: null,
          pinyin: 'Wáng Dān',
          tag: t.castTagWangdan,
          level: 'HSK 1–6',
          desc: t.castDescWangdan,
          isMe: false,
        ),
        (
          id: 'liuxiaolu',
          art: 'liuxiaolu',
          hanzi: '刘晓露',
          extraName: null,
          pinyin: 'Liú Xiǎolù',
          tag: t.castTagLiuxiaolu,
          level: 'HSK 1–6',
          desc: t.castDescLiuxiaolu,
          isMe: false,
        ),
        (
          id: 'suhaimi',
          art: 'suhaimi',
          hanzi: '苏海蜜',
          extraName: null,
          pinyin: 'Sū Hǎimì',
          tag: t.castTagSuhaimi,
          level: 'HSK 1–6',
          desc: t.castDescSuhaimi,
          isMe: false,
        ),
        (
          id: 'aina',
          art: 'aina',
          hanzi: '艾娜',
          extraName: null,
          pinyin: 'Ài Nà',
          tag: t.castTagAina,
          level: 'HSK 1–6',
          desc: t.castDescAina,
          isMe: false,
        ),
        (
          id: 'zhengximo',
          art: 'zhengximo',
          hanzi: '郑西莫',
          extraName: null,
          pinyin: 'Zhèng Xīmò',
          tag: t.castTagZhengximo,
          level: 'HSK 4–6',
          desc: t.castDescZhengximo,
          isMe: false,
        ),
        (
          id: 'shiyou',
          art: 'shiyou-${me.g}',
          hanzi: '室友',
          extraName: null,
          pinyin: 'shìyǒu',
          tag: t.castTagShiyou,
          level: 'HSK 3 · 5',
          desc: t.castDescShiyou,
          isMe: false,
        ),
      ];

      return SheetBody(
        icon: (FI.person, Pig.cin),
        title: t.castGuideT,
        sub: t.castGuideSub,
        children: [
          const SizedBox(height: 6),
          CalmList([
            for (final x in items)
              RowAt(
                _CastRow.words,
                _CastRow(
                  item: x,
                  onEditMe: x.isMe
                      ? () {
                          openProfile = true;
                          Navigator.of(c).pop();
                        }
                      : null,
                ),
              ),
          ]),
          const SizedBox(height: 12),
          QuietLine(t.castGuideFoot),
        ],
      );
    },
  ).then((_) {
    if (openProfile && context.mounted) {
      openMeSheet(context).then((_) => onChanged?.call());
    }
  });
}

/// one character: the portrait, the name and how it is said, who it is, a line about them
class _CastRow extends StatelessWidget {
  final _CastItem item;
  final VoidCallback? onEditMe;
  const _CastRow({required this.item, this.onEditMe});

  static const _pic = 56.0, words = 14 + _pic + 14;

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 14, 16, onEditMe == null ? 14 : 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Container(
              width: _pic,
              height: _pic,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: p.sky.pc),
              // the portrait takes the hanzi's place as soon as the pictures are on the phone, also while the sheet is open
              child: ValueListenableBuilder(
                valueListenable: ArtStore.I.ready,
                builder: (_, _, _) => ArtStore.I.has(ArtImg.personPath(item.art))
                    ? ClipOval(child: ArtImg.person(item.art, size: _pic))
                    : Text(
                        item.hanzi.characters.first,
                        locale: const Locale('zh', 'CN'),
                        textScaler: TextScaler.noScaling,
                        style: F.s(25, w: FontWeight.w800, family: F.hz, c: p.sky.onPc, h: 1),
                      ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: item.extraName != null ? '${item.hanzi} ${item.extraName}' : item.hanzi,
                              locale: const Locale('zh', 'CN'),
                              style: F.s(20, w: FontWeight.w700, family: F.hz, c: p.fg, h: 1.25),
                            ),
                            TextSpan(text: '  ${item.pinyin}', style: F.s(14, c: p.soft, h: 1.25)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(item.level, style: F.s(14, c: p.soft, h: 1.25)),
                  ],
                ),
                Text(item.tag, style: F.s(16, w: FontWeight.w600, c: p.fg, h: 1.35)),
                const SizedBox(height: 2),
                Text(item.desc, style: F.s(14, c: p.soft, h: 1.42)),
                if (onEditMe != null) TextLink(app.t.meHelpGo, onTap: onEditMe),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
