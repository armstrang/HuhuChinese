/// Home: which layout a screen gets (home14.dart draws it), and small pieces other screens share (the incense, the
/// tai ji of the cultivation days, the HSK lens).
library;


import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/first_steps.dart';
import 'glass.dart';
import 'home14.dart';
import 'home_first.dart';
import 'kit.dart' show SegPill;

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Th.of(context); // (follows the app: the small Home ends the moment Chapter 1 is done)
    if (FirstSteps.due || FirstSteps.small) return const FirstHome();
    // Chapter 1 is done: the whole Home comes, with a word about it
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (FirstSteps.takeOpened()) app.toast(app.first.opened, 6500);
    });
    final size = MediaQuery.sizeOf(context);
    // v14 tablets: the phone's Home in a centred column on the painting (Josh, 23 Dec 2026: the word mastery card beside
    // or under it is gone; the counts are in Statistics). A phone lying down gets the same pieces in two panes.
    final tablet = size.shortestSide >= 600 || (size.width >= 900 && size.height >= 540);
    return Home14(maxW: tablet ? 600 : double.infinity);
  }
}

/// the HSK levels in one row: six, or nine past the gate
class LevelLens extends StatelessWidget {
  final int level;
  final ValueChanged<int> onPick;
  const LevelLens({super.key, required this.level, required this.onPick});
  @override
  Widget build(BuildContext context) {
    final lv = app.vocab.levels;
    return SegPill(items: [for (final l in lv) '$l'], selected: lv.indexOf(level), wide: true, height: 48, label: 'HSK', onSelect: (i) => onPick(lv[i]));
  }
}
