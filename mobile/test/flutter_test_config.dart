import 'dart:async';

import 'package:xueci/ui/run_view.dart';

/// every test file: the quiz waits for the test, it does not go on by itself (quiz_auto_test switches it on)
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  quizAutoOn = false;
  await testMain();
}
