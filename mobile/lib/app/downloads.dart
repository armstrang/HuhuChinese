/// What still has to come onto the phone (Josh, 27 Dec 2026): the three packs Google Play delivers on demand (the
/// recorded voices, the pictures, the speech model) and the phone's own Mandarin voice. Home's small button and the
/// Downloads sheet (ui/downloads.dart) show it; the work is PackDownloads.kt. The APK shared outside Play carries the
/// packs inside, so there only the voice can be missing.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'native.dart';

class Pack {
  /// voice, art or asr
  final String id;

  /// here, none (this install cannot have it), idle, wait (for Wi-Fi), dl, fail
  final String s;
  final int done, total;

  /// why it failed: full, net or ''
  final String why;
  const Pack(this.id, this.s, {this.done = 0, this.total = 0, this.why = ''});

  /// what the pack weighs when Play has not said it yet (dialogue voices, pictures and model of December 2026)
  static const _about = {'voice': 50, 'art': 16, 'asr': 60};
  int get mb => total > 0 ? (total / 1e6).ceil() : _about[id] ?? 0;
  int get doneMb => (done / 1e6).floor();
  bool get open => s == 'idle' || s == 'fail';
  bool get active => s == 'dl' || s == 'wait';
}

class Downloads extends ChangeNotifier {
  Downloads._() {
    Native.I.packEv = _onEv;
  }
  static final Downloads I = Downloads._();
  static const ids = ['voice', 'art', 'asr'];

  final _packs = <String, Pack>{};
  bool metered = false;

  /// a pack arrived while the app was open: whoever reads it looks again
  void Function(String id)? onHere;

  /// the packs this install can have, in the sheet's order
  List<Pack> get packs => [for (final i in ids) if (_packs[i] case final p? when p.s != 'none') p];
  List<Pack> get missing => [for (final p in packs) if (p.s != 'here') p];

  /// every pack is on the phone (one this install cannot have is not)
  bool get complete => ids.every((i) => _packs[i]?.s == 'here');

  /// the phone cannot read Mandarin aloud (not while its engine is still starting)
  bool get voiceMissing => Native.I.isAndroid && Native.I.ttsNow != 'ready' && Native.I.ttsNow != 'init';
  int get missingN => missing.length + (voiceMissing ? 1 : 0);

  /// 0..1 over everything that is downloading now, null when nothing is
  double? get progress {
    final on = [for (final p in packs) if (p.s == 'dl') p];
    if (on.isEmpty) return null;
    var a = 0.0, b = 0.0;
    for (final p in on) {
      final t = p.total > 0 ? p.total.toDouble() : p.mb * 1e6;
      a += p.done.clamp(0, t);
      b += t;
    }
    return b <= 0 ? 0 : (a / b).clamp(0.0, 1.0);
  }

  Future<void>? _asking;

  /// asks the phone (cheap); calls while one runs share it
  Future<void> refresh() => _asking ??= _ask().whenComplete(() => _asking = null);
  Future<void> _ask() async {
    final raw = await Native.I.packStatus();
    if (raw == null) return;
    try {
      final j = json.decode(raw) as Map;
      metered = j['metered'] == true;
      for (final x in (j['packs'] as List).whereType<Map>()) {
        _put(x);
      }
    } catch (_) {}
    notifyListeners();
  }

  void _onEv(Map ev) {
    if (_put(ev)) notifyListeners();
  }

  bool _put(Map x) {
    final id = '${x['n']}', s = '${x['s']}';
    if (!ids.contains(id)) return false;
    final old = _packs[id];
    final t = (x['t'] as num?)?.toInt() ?? 0;
    // (an event without a size keeps the one known)
    final now = Pack(id, s, done: (x['d'] as num?)?.toInt() ?? 0, total: t > 0 ? t : old?.total ?? 0, why: '${x['e'] ?? ''}');
    if (old != null && old.s == now.s && old.done == now.done && old.total == now.total && old.why == now.why) return false;
    _packs[id] = now;
    if (s == 'here' && old != null && old.s != 'here') onHere?.call(id);
    return true;
  }

  Future<void> start(Iterable<String> which, {bool data = false}) => Native.I.packFetch(which.toList(), data: data);
  Future<void> cancel(Iterable<String> which) => Native.I.packCancel(which.toList());

  @visibleForTesting
  void reset() {
    _packs.clear();
    metered = false;
    _asking = null;
  }
}
