/// Audit a9b0d80 (round 2): smaller caches on a phone with little memory, and caches emptied when Android says memory
/// is running short, so a low-end phone keeps the app (and the learner's place in it) instead of closing it.
library;

import 'package:flutter/painting.dart';

import '../app/app.dart';
import '../app/native.dart';
import 'art_img.dart';

/// Phones under this much memory keep the smaller caches (a "3 GB" phone reports a little less than 3 GiB).
const lowRamBytes = 3 << 30;

/// Decoded pictures kept on a low-memory phone (Flutter keeps up to 100 MB by default).
const lowRamImageCache = 48 << 20;

/// Picture files kept in memory on a low-memory phone (20 MB elsewhere).
const lowRamArtCache = 8 << 20;

/// True for what [Native.memInfo] says about a low-memory phone: Android's own flag, or less RAM than [lowRamBytes].
bool lowRamOf(Map<Object?, Object?>? m) {
  if (m == null) return false;
  if (m['low'] == true) return true;
  final total = m['total'];
  return total is num && total > 0 && total < lowRamBytes;
}

/// Asks the phone once, after the first screen, and keeps smaller caches when it has little memory.
Future<void> fitMemory(App a) async {
  if (!lowRamOf(await Native.I.memInfo())) return;
  imageCache.maximumSizeBytes = lowRamImageCache;
  ArtStore.I.cacheBytes = lowRamArtCache;
  a.markLowRam();
}

/// Android says memory is short (Flutter empties its own picture cache): the app's caches go too. Each is filled
/// again when its view is next shown.
void memoryPressure(App a) {
  ArtStore.I.trim();
  a.forgetViews();
}
