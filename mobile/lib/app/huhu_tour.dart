/// State controller & anchor registry for Huhu's animated spotlight coach-mark tour.
///
/// Persists seen screen tours inside `app.note['tg']` (`{'v': tourVersion, 'seen': [...]}`) so zero `xc_*` schema
/// keys change, and both new users (on first open) and existing users (after this update) are guided once per screen.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

import 'app.dart';
import 'huhu_tour_i18n.dart';

class HuhuTour extends ChangeNotifier {
  HuhuTour._();
  static final HuhuTour I = HuhuTour._();

  /// Bump when a major release adds new tour steps that existing users should see once.
  static const int tourVersion = 1;

  /// Auto-triggered tours stay off during automated widget/golden tests unless a tour test opts in.
  @visibleForTesting
  static bool enableInTests = false;

  final Map<String, List<GlobalKey>> _anchors = {};
  String? _tourId;
  List<HuhuTourStep> _steps = const [];
  int _index = 0;
  Timer? _pendingTimer;

  bool get active => _tourId != null && _steps.isNotEmpty;
  String? get tourId => _tourId;
  List<HuhuTourStep> get steps => _steps;
  int get index => _index;
  HuhuTourStep? get current => active && _index < _steps.length ? _steps[_index] : null;
  bool get isLast => active && _index >= _steps.length - 1;

  /// Registers a mounted widget's [GlobalKey] under [anchorId]. Keeping a stack per id avoids collisions during
  /// screen cross-fade transitions when an outgoing screen and incoming screen briefly coexist.
  void register(String anchorId, GlobalKey key) {
    final list = _anchors.putIfAbsent(anchorId, () => <GlobalKey>[]);
    if (!list.contains(key)) list.add(key);
  }

  void unregister(String anchorId, GlobalKey key) {
    final list = _anchors[anchorId];
    if (list == null) return;
    list.remove(key);
    if (list.isEmpty) _anchors.remove(anchorId);
  }

  /// Returns the mounted [BuildContext] of the active widget registered under [anchorId], or null.
  BuildContext? contextFor(String anchorId) {
    final list = _anchors[anchorId];
    if (list == null || list.isEmpty) return null;
    for (var i = list.length - 1; i >= 0; i--) {
      final ctx = list[i].currentContext;
      if (ctx != null && ctx.mounted) return ctx;
    }
    return null;
  }

  /// Resolves the global screen [Rect] of the active widget registered under [anchorId], or null if unmounted/hidden.
  Rect? rectFor(String anchorId) {
    final ctx = contextFor(anchorId);
    if (ctx == null) return null;
    final ro = ctx.findRenderObject();
    if (ro is RenderBox && ro.attached && ro.hasSize && !ro.size.isEmpty) {
      final offset = ro.localToGlobal(Offset.zero);
      if (offset.dx.isFinite && offset.dy.isFinite) {
        return offset & ro.size;
      }
    }
    return null;
  }

  /// Scrolls [anchorId] into the visible viewport if it lives inside a scrollable container.
  Future<void> ensureVisible(String anchorId, {required bool calm}) async {
    final ctx = contextFor(anchorId);
    if (ctx == null || !ctx.mounted) return;
    if (Scrollable.maybeOf(ctx) == null) return;
    try {
      await Scrollable.ensureVisible(
        ctx,
        duration: calm ? Duration.zero : const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        alignment: 0.32,
      );
    } catch (_) {}
  }

  /// Maps an app screen route + BCT mode to its contextual tour id, or null for screens without a tour.
  static String? tourIdForScreen(String screen, {required bool bctMode}) => switch (screen) {
    'home' => bctMode ? 'bct' : 'home',
    'syllabus' => 'syllabus',
    'laoshi' => 'laoshi',
    'hskk' => 'hskk',
    'exam' => 'exam',
    'stats' || 'soul' => 'stats',
    _ => null,
  };

  Map<String, dynamic> _tgMap(App a) {
    final raw = a.note['tg'];
    if (raw is Map && raw['v'] == tourVersion) {
      return Map<String, dynamic>.from(raw);
    }
    return <String, dynamic>{'v': tourVersion, 'seen': <String>[]};
  }

  Set<String> seenIds(App a) {
    final seen = _tgMap(a)['seen'];
    if (seen is List) return {for (final x in seen) if (x is String) x};
    return <String>{};
  }

  bool isSeen(App a, String id) => seenIds(a).contains(id);

  void markSeen(App a, String id) {
    final m = _tgMap(a);
    final list = seenIds(a)..add(id);
    m['v'] = tourVersion;
    m['seen'] = list.toList()..sort();
    a.note['tg'] = m;
    a.saveNote();
  }

  /// Clears all seen screen tours so Huhu guides every area again (Settings › Replay Huhu's guide).
  void resetAll(App a) {
    cancelPending();
    a.note['tg'] = <String, dynamic>{'v': tourVersion, 'seen': <String>[]};
    a.saveNote();
    notifyListeners();
  }

  /// Resets all tours, navigates to Home, and starts Huhu's tour after the Settings sheet & route settle.
  void replayFromSettings(App a) {
    resetAll(a);
    a.go('home');
    cancelPending();
    _pendingTimer = Timer(const Duration(milliseconds: 420), () {
      _pendingTimer = null;
      if (active || a.screen != 'home') return;
      start(a, a.bctMode ? 'bct' : 'home', force: true);
    });
  }

  final List<void Function()> _after = [];

  /// [f] now, or once the tour is over: nothing opens over it
  void whenQuiet(void Function() f) => active ? _after.add(f) : f();

  void cancelPending() {
    _pendingTimer?.cancel();
    _pendingTimer = null;
  }

  /// Schedules a contextual tour for [screen] once transitions settle, if not yet seen and no modal is open.
  void maybeScheduleForScreen(
    App a,
    String screen, {
    required bool bctMode,
    required bool Function() canPresent,
    Duration delay = const Duration(milliseconds: 520),
  }) {
    cancelPending();
    if (App.underTest && !enableInTests) return;
    if (active) return;
    final id = tourIdForScreen(screen, bctMode: bctMode);
    if (id == null || isSeen(a, id)) return;
    _pendingTimer = Timer(delay, () {
      _pendingTimer = null;
      if (active || !canPresent()) return;
      final nowId = tourIdForScreen(a.screen, bctMode: a.bctMode);
      if (nowId != id || isSeen(a, id)) return;
      start(a, id);
    });
  }

  /// Starts [tourId] immediately. When [force] is false, skips if already seen.
  bool start(App a, String tourId, {bool force = false}) {
    cancelPending();
    if (!force && isSeen(a, tourId)) return false;
    final steps = HuhuTourCopy(a.lang).stepsFor(tourId);
    if (steps.isEmpty) return false;
    _tourId = tourId;
    _steps = steps;
    _index = 0;
    notifyListeners();
    return true;
  }

  void next(App a) {
    if (!active) return;
    if (_index + 1 < _steps.length) {
      _index++;
      notifyListeners();
    } else {
      dismiss(a);
    }
  }

  void prev() {
    if (!active || _index <= 0) return;
    _index--;
    notifyListeners();
  }

  void dismiss(App a, {bool mark = true}) {
    cancelPending();
    final id = _tourId;
    if (mark && id != null) {
      markSeen(a, id);
      // Mark onboarding seen when the first-launch Home tour finishes so legacy sheets don't stack after Huhu.
      if (id == 'home') {
        a.store.set('xc_onb', 1);
      }
    }
    _tourId = null;
    _steps = const [];
    _index = 0;
    notifyListeners();
    final after = [..._after];
    _after.clear();
    for (final f in after) {
      f();
    }
  }

  /// Resets in-memory state (for tests).
  @visibleForTesting
  void clearMemory() {
    cancelPending();
    _tourId = null;
    _steps = const [];
    _index = 0;
    _after.clear();
    _anchors.clear();
  }
}
