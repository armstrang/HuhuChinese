/// Reading the bigger data files (mock papers, lessons, readings, dialogues, the HSKK bank) off the screen's thread.
/// On a low-end phone json.decode of mock.json alone takes a few hundred milliseconds, which froze the first open of
/// a paper or a lesson (audit a9b0d80, S6). Isolate.run hands the result back without copying it.
library;

import 'dart:convert';
import 'dart:isolate';

/// [work] on a background isolate, or here when this host cannot start one
Future<T> offThread<T>(T Function() work) async {
  try {
    return await Isolate.run(work);
  } on IsolateSpawnException {
    return work();
  }
}

/// json.decode([text]) on a background isolate
Future<Object?> decodeJsonOff(String text) => offThread(() => json.decode(text));
