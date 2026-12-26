/// Recurring lesson characters guide (`?` button on the Syllabus Map): introduces the eight
/// characters learners meet across HSK 1–6 chapters in one calm scrollable list (no filter chrome),
/// using real cast portraits (`ArtImg.person`) with hanzi fallback and a direct shortcut to set up `你`.
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/me.dart';
import 'art_img.dart';
import 'glass.dart';
import 'icons.dart';
import 'me_setup.dart' show openMeSheet;
import 'sheet.dart';
import 'theme.dart';
import 'widgets.dart';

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
          child: ExcludeSemantics(
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: th.acc.withValues(alpha: .13),
                border: Border.all(color: th.acc.withValues(alpha: .42), width: 1.2),
              ),
              child: Icon2(I.help, size: 19, color: th.acc),
            ),
          ),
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
      final th = Th.of(c);
      final p = th.p;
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
        title: t.castGuideT,
        children: [
          Text(t.castGuideSub, style: F.s(14, c: p.soft, h: 1.45)),
          const SizedBox(height: 14),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _CastCard(
              item: items[i],
              onEditMe: items[i].isMe
                  ? () {
                      openProfile = true;
                      Navigator.of(c).pop();
                    }
                  : null,
            ),
          ],
          const SizedBox(height: 14),
          Text(t.castGuideFoot, style: F.s(12.5, c: p.mute, h: 1.45)),
        ],
      );
    },
  ).then((_) {
    if (openProfile && context.mounted) {
      openMeSheet(context).then((_) => onChanged?.call());
    }
  });
}

class _CastCard extends StatelessWidget {
  final _CastItem item;
  final VoidCallback? onEditMe;
  const _CastCard({required this.item, this.onEditMe});

  @override
  Widget build(BuildContext context) {
    final th = Th.of(context);
    final p = th.p;
    final hasArt = ArtStore.I.has(ArtImg.personPath(item.art));
    final badgeBg = item.id == 'zhengximo' ? p.gold.withValues(alpha: .14) : p.good.withValues(alpha: .13);
    final badgeFg = item.id == 'zhengximo' ? p.gold : p.good;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.sunk,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: item.isMe ? th.acc.withValues(alpha: .32) : p.line, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.sky.pc,
                border: Border.all(color: p.line, width: 1),
              ),
              child: hasArt
                  ? ClipOval(child: ArtImg.person(item.art, size: 48))
                  : Text(
                      item.hanzi.characters.first,
                      locale: const Locale('zh', 'CN'),
                      style: F.s(20, w: FontWeight.w800, family: F.hz, c: p.sky.onPc, h: 1),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      item.extraName != null ? '${item.hanzi} · ${item.extraName}' : item.hanzi,
                      locale: const Locale('zh', 'CN'),
                      style: F.s(16, w: FontWeight.w800, family: F.hz, c: p.fg, h: 1.2),
                    ),
                    Text(
                      item.pinyin,
                      style: F.s(12.5, w: FontWeight.w500, c: p.mute, h: 1.2),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        item.level,
                        style: F.s(11.5, w: FontWeight.w700, c: badgeFg, h: 1.2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.tag,
                  style: F.s(13, w: FontWeight.w700, c: th.acc, h: 1.3),
                ),
                const SizedBox(height: 4),
                Text(
                  item.desc,
                  style: F.s(13.5, c: p.soft, h: 1.42),
                ),
                if (onEditMe != null) ...[
                  const SizedBox(height: 10),
                  MainBtn(app.t.meHelpGo, onTap: onEditMe!, wide: true),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
