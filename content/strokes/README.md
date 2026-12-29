# Stroke outlines and medians

`*.z` are made from `graphics.txt` of [Make Me a Hanzi](https://github.com/skishore/makemeahanzi), which is derived from
the fonts Arphic PL KaitiM GB and Arphic PL UKai, Copyright (C) 1999 Arphic Technology Co., Ltd.

**Changed files** (Arphic Public License, section 2a), December 2026, by Armstrang for Huhu Chinese: only the characters the
app teaches were kept, and they were written as one compressed JSON map `character → [strokes, medians]` (zlib). The outlines
and medians themselves are exactly those of `graphics.txt`. The few characters in `mobile/lib/ui/opening_strokes.dart` come
from the same data.

These files stay under the **Arphic Public License**, free for anyone to copy and change under the same terms. The full text
is in `mobile/assets/legal/licenses.txt` (in the app: About → Licences).
