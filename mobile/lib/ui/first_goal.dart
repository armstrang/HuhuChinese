/// The first goal, asked once when the first lesson has been a success: minutes a day, and a reminder if they want one.
library;

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/first_steps.dart';
import '../app/native.dart';
import 'calm_kit.dart';
import 'glass.dart';
import 'icons.dart';
import 'kit.dart' show Paper;
import 'sky.dart' show PaintedSky;
import 'theme.dart';

Future<void> openFirstGoal(BuildContext context) => Navigator.of(context).push(
  MaterialPageRoute<void>(settings: const RouteSettings(name: 'first_goal'), builder: (_) => const FirstGoalPage()),
);

class FirstGoalPage extends StatefulWidget {
  const FirstGoalPage({super.key});
  @override
  State<FirstGoalPage> createState() => _FirstGoalPageState();
}

class _FirstGoalPageState extends State<FirstGoalPage> {
  int n = 10;
  bool remind = false;

  @override
  void initState() {
    super.initState();
    FirstSteps.goalAsked();
  }

  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    _saving = true;
    final nav = Navigator.of(context);
    if (remind && await Native.I.notifStatus() != 'granted') {
      if (!await Native.I.requestNotifications()) {
        remind = false;
        app.toast(app.t.remDenied);
      }
    }
    // no exam, no date: only the minutes. The full goal stays in Settings
    app.lm.setGoal({'t': 'none', 'pace': 'min', 'n': n});
    if (remind) {
      app.rem = {...app.rem, 'on': true};
      app.store.set('xc_rem', app.rem);
    }
    app.runner.reset();
    app.changed();
    app.syncReminder();
    if (nav.mounted && nav.canPop()) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = Th.pal(context);
    final th = Th.of(context);
    final c = app.first;
    final time = '${'${app.rem['h']}'.padLeft(2, '0')}.${'${app.rem['m']}'.padLeft(2, '0')}';
    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PaintedSky(live: false),
          CalmPage(
            title: '',
            bare: true,
            bottom: BottomAct(label: c.save, onTap: _save, link: c.later, onLink: () => Navigator.of(context).pop()),
            children: [
              SkySay(c.goalQ, sub: c.goalD),
              for (final (k, m) in const [5, 10, 20, 30].indexed) ...[
                if (k > 0) const SizedBox(height: 10),
                Semantics(
                  selected: n == m,
                  child: Press(
                    onTap: () => setState(() => n = m),
                    scale: .98,
                    label: '${c.minutes(m)}, ${c.pace(m)}',
                    child: AnimatedContainer(
                      duration: motion(context, MD.fast),
                      constraints: const BoxConstraints(minHeight: 64),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: n == m ? Color.alphaBlend(th.acc.withValues(alpha: .12), p.surface) : p.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: n == m ? th.acc : p.line, width: n == m ? 2 : 1.2),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            // (large text on a narrow phone: smaller before a word breaks in two)
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(c.minutes(m), style: F.s(20, w: FontWeight.w800, c: p.fg, h: 1.25)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(c.pace(m), textAlign: TextAlign.end, style: F.s(16, c: p.soft, h: 1.3))),
                          const SizedBox(width: 10),
                          Opacity(opacity: n == m ? 1 : 0, child: Icon2(I.check, size: 20, color: th.acc)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              if (app.canRemind) ...[
                const SizedBox(height: 18),
                Paper(
                  padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
                  child: Semantics(
                    toggled: remind,
                    child: Press(
                      onTap: () => setState(() => remind = !remind),
                      scale: .985,
                      label: c.remind(time),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 52),
                        child: Row(
                          children: [
                            Expanded(child: Text(c.remind(time), style: F.s(17, w: FontWeight.w700, c: p.fg, h: 1.3))),
                            ExcludeSemantics(child: Switch.adaptive(value: remind, activeTrackColor: th.acc, onChanged: (v) => setState(() => remind = v))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
