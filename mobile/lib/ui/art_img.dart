/// Original pictures (Huhu's "ink and seal" art, docs/bab-hidup.md, mobile/tool/make_art.py): word pictures, chapter
/// scenes and the fixed cast, as WebP.
///
/// Where they come from ([ArtStore]): the app's own assets, on Google Play too (ArtPack.kt, read through the native
/// channel). In a build without them, and for a word without a picture, a word shows its hanzi large and a scene or
/// person shows nothing, so every caller works without pictures.
///
/// Look: the pictures are drawn on cream paper; here they sit in a rounded paper card with a hairline of ink, which
/// reads the same on all seven themes (on the dark ones the card is dimmed a little so it does not glare).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/native.dart';
import '../data/words.dart';
import 'glass.dart';
import 'theme.dart';

/// the pictures on the phone: an index of what exists and a small cache of their bytes
class ArtStore {
  ArtStore._();
  static final ArtStore I = ArtStore._();

  /// in tests: answers instead of the phone (index = the files that exist, read = one file's bytes)
  static Set<String>? testIndex;
  static Future<Uint8List?> Function(String path)? testRead;

  /// bumps when the list is there (pictures listen to it and fade in)
  final ready = ValueNotifier<int>(0);

  Set<String> _index = const {};
  Future<void>? _init;

  int cacheBytes = 20 << 20; // plan 9: the picture cache stays under 20 MB (8 MB on a low-memory phone)
  final _cache = <String, Uint8List>{}; // insertion-ordered: the oldest first
  int _cached = 0;
  final _loading = <String, Future<Uint8List?>>{};

  /// pictures that could not be read or drawn: from then on as if they were not there, so a word shows its hanzi and
  /// a question that hangs on the picture is not asked (QA P1: an empty card)
  final _bad = <String>{};

  bool has(String path) {
    unawaited(ensure());
    return !_bad.contains(path) && (testIndex ?? _index).contains(path);
  }

  void spoil(String path) {
    if (!_bad.add(path)) return;
    _cached -= _cache.remove(path)?.length ?? 0;
    ready.value++;
  }

  /// reads the list of the pictures once (cheap)
  Future<void> ensure() => _init ??= _locate();

  Future<void> _locate() async {
    if (testIndex != null) return;
    try {
      final idx = await _read('index.txt');
      if (idx == null) {
        _init = null;
        return;
      }
      _index = {
        for (final l in String.fromCharCodes(idx).split('\n'))
          if (l.trim().isNotEmpty) l.trim(),
      };
      ready.value++;
    } catch (_) {
      _init = null;
    }
  }

  Future<Uint8List?> _read(String path) => (testRead ?? Native.I.artRead)(path);

  /// the picture's bytes if they are in the cache (and it moves to the back of the queue)
  Uint8List? cached(String path) {
    final b = _cache.remove(path);
    if (b != null) _cache[path] = b;
    return b;
  }

  /// the picture's bytes, cached (the oldest leave first once the cache passes its size)
  Future<Uint8List?> bytes(String path) {
    final c = cached(path);
    if (c != null) return Future.value(c);
    final existing = _loading[path];
    if (existing != null) return existing;
    late final Future<Uint8List?> fut;
    fut = _read(path).then((b) {
      if (identical(_loading[path], fut)) _loading.remove(path);
      if (b != null && b.isNotEmpty) {
        _cache[path] = b;
        _cached += b.length;
        while (_cached > cacheBytes && _cache.length > 1) {
          _cached -= _cache.remove(_cache.keys.first)!.length;
        }
      }
      return b;
    }, onError: (Object e, StackTrace st) {
      if (identical(_loading[path], fut)) _loading.remove(path);
      return Future<Uint8List?>.error(e, st);
    });
    return _loading[path] = fut;
  }

  /// tests: forget everything
  /// The phone is short of memory: the bytes go (each picture is read again when it is next shown); the index stays.
  void trim() {
    _cache.clear();
    _cached = 0;
  }

  @visibleForTesting
  void reset() {
    _index = const {};
    _init = null;
    _cache.clear();
    _cached = 0;
    _loading.clear();
    _bad.clear();
    ready.value++;
  }
}

class ArtImg extends StatelessWidget {
  final Word? word;

  /// a word picture named by its hanzi alone ([ArtImg.han]: a word the list may not hold, e.g. 面条儿)
  final String? han;
  final String? scene;

  /// a story picture of a chapter ([ArtImg.panel]), drawn without the card's own corners
  final String? panelId;
  final String? person;
  final double? size;
  final double? width;
  final double? height;

  /// no corners of its own (the card around it has them)
  final bool flat;

  const ArtImg.word(Word w, {super.key, this.size = 96})
      : flat = false,
        word = w,
        han = null,
        scene = null,
        person = null,
        width = null,
        height = null,
        panelId = null;

  const ArtImg.scene(String sceneId, {super.key, this.width, this.height, this.flat = false})
      : scene = sceneId,
        word = null,
        han = null,
        person = null,
        size = null,
        panelId = null;

  const ArtImg.panel(String id, {super.key, required this.width, required this.height})
      : flat = false,
        panelId = id,
        scene = null,
        word = null,
        han = null,
        person = null,
        size = null;

  const ArtImg.person(String castId, {super.key, this.size = 56})
      : flat = false,
        person = castId,
        word = null,
        han = null,
        scene = null,
        width = null,
        height = null,
        panelId = null;

  const ArtImg.han(String hanzi, {super.key, this.size = 96})
      : flat = false,
        han = hanzi,
        word = null,
        scene = null,
        person = null,
        width = null,
        height = null,
        panelId = null;

  /// the file of a word's picture: its hanzi's code points in hex (make_art.py word_file builds the same name)
  static String wordPath(String hanzi) => 'words/${hanzi.runes.map((r) => r.toRadixString(16)).join('_')}.webp';
  static String scenePath(String id) => 'scenes/$id.webp';
  static String panelPath(String id) => 'panels/$id.webp';
  static String personPath(String id) => 'cast/$id.webp';

  /// whether a picture exists for this word (false while the pack is missing)
  static bool hasWord(Word w) => ArtStore.I.has(wordPath(w.h));

  /// whether a picture exists for this scene
  static bool hasScene(String sceneId) => ArtStore.I.has(scenePath(sceneId));

  /// a story picture is 9 : 5 (900 × 500)
  static const panelAspect = 1.8;

  /// a scene's picture is 3 : 2 (720 × 480)
  static const sceneAspect = 1.5;

  /// the fallback hanzi: this share of the box, smaller for long words
  static const _hzShare = .42;
  static const _hzLong = 1.4;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: ArtStore.I.ready,
    builder: (c, _, _) => _build(c),
  );

  Widget _build(BuildContext context) {
    final w = word;
    final hz = w?.h ?? han;
    if (hz != null) {
      final s = size ?? 96;
      final path = wordPath(hz);
      if (ArtStore.I.has(path)) return _Pic(path: path, width: s, height: s, label: w == null ? hz : _label(w));
      return SizedBox(
        width: s,
        height: s,
        child: Center(
          child: Text(
            hz,
            locale: const Locale('zh', 'CN'),
            maxLines: 1,
            textScaler: TextScaler.noScaling, // the box has the picture's size: at large text the word was cut in it
            style: F.s(s * _hzShare / (hz.length > 2 ? _hzLong : 1), family: F.hz, w: FontWeight.w500),
          ),
        ),
      );
    }
    final pn = panelId;
    if (pn != null) {
      final path = panelPath(pn);
      if (!ArtStore.I.has(path)) return SizedBox(width: width, height: height);
      return _Pic(path: path, width: width!, height: height!, square: true);
    }
    final sc = scene;
    if (sc != null) {
      final wd = width, ht = height;
      final path = scenePath(sc);
      if (!ArtStore.I.has(path)) return SizedBox(width: wd ?? 0, height: ht ?? 0);
      final pw = wd ?? (ht != null ? ht * sceneAspect : null);
      final ph = ht ?? (wd != null ? wd / sceneAspect : null);
      if (pw == null || ph == null) {
        return AspectRatio(
          aspectRatio: sceneAspect,
          child: LayoutBuilder(builder: (c, bc) => _Pic(path: path, width: bc.maxWidth, height: bc.maxHeight)),
        );
      }
      return _Pic(path: path, width: pw, height: ph, square: flat);
    }
    final s = size ?? 56;
    final pr = person;
    if (pr == null || !ArtStore.I.has(personPath(pr))) return SizedBox(width: s, height: s);
    return _Pic(path: personPath(pr), width: s, height: s, round: true);
  }

  /// what a screen reader says for a word picture: hanzi, pinyin, meaning (plan 8)
  static String _label(Word w) {
    var m = '';
    try {
      m = app.m(w);
    } catch (_) {}
    return [w.h, w.p, m].where((e) => e.isNotEmpty).join(', ');
  }
}

/// one picture in its paper card: loads, then fades in
class _Pic extends StatefulWidget {
  final String path;
  final double width, height;
  final String? label;
  final bool round;

  /// no corners and no hairline of its own (it lies inside a paper)
  final bool square;
  const _Pic({required this.path, required this.width, required this.height, this.label, this.round = false, this.square = false});
  @override
  State<_Pic> createState() => _PicState();
}

class _PicState extends State<_Pic> {
  Uint8List? _b;
  ImageProvider? _img;

  static const _fadeMs = 220;
  static const _dimDark = .9; // the paper card on a dark theme
  static const _corner = .16; // of the shorter side
  static const _paper = Color(0xFFFBF3E6); // the pictures' own paper
  static const _ink = Color(0x2E2A2220); // a hairline of their ink

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_Pic old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path) _load();
  }

  void _load() {
    final c = ArtStore.I.cached(widget.path);
    if (c != null) return _set(c);
    _b = null;
    _img = null;
    final path = widget.path;
    ArtStore.I.bytes(path).then((b) {
      if (b == null || b.isEmpty) return ArtStore.I.spoil(path);
      if (mounted && path == widget.path) setState(() => _set(b));
    }).catchError((_) => ArtStore.I.spoil(path));
  }

  void _set(Uint8List b) {
    if (identical(b, _b)) return;
    _b = b;
    _img = MemoryImage(b);
  }

  @override
  Widget build(BuildContext context) {
    final th = InheritedModel.inheritFrom<Th>(context, aspect: ThAspect.theme);
    final dark = th?.p.dark ?? false;
    final w = widget.width, h = widget.height;
    final short = w < h ? w : h;
    final img = _img;
    Widget child = img == null
        ? const SizedBox.expand()
        : Image(
            image: img,
            width: w,
            height: h,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            // round 2 (m3): the dim on a dark theme is the image's own opacity, not an Opacity layer over it
            opacity: dark ? const AlwaysStoppedAnimation(_dimDark) : null,
            frameBuilder: (c, child, frame, sync) => sync
                ? child
                : AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: motion(c, _fadeMs),
                    curve: Curves.easeOut,
                    child: child,
                  ),
            errorBuilder: (c, e, s) {
              WidgetsBinding.instance.addPostFrameCallback((_) => ArtStore.I.spoil(widget.path));
              return const SizedBox.expand();
            },
          );
    final card = Container(
      width: w,
      height: h,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: dark ? _paper.withValues(alpha: _dimDark) : _paper,
        borderRadius: widget.square ? null : BorderRadius.circular(widget.round ? short / 2 : short * _corner),
        border: widget.square ? null : Border.all(color: _ink),
      ),
      child: child,
    );
    final label = widget.label;
    return label == null ? ExcludeSemantics(child: card) : Semantics(image: true, label: label, child: card);
  }
}
