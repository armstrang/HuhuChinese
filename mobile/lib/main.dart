import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'ui/shell.dart';
import 'ui/trouble.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  useTroubleBox();
  await _start();
}

Future<void> _start() async {
  try {
    app = await App.boot(lazyExtras: true);
  } catch (e, s) {
    debugPrint('boot failed: $e\n$s');
    // a file read half-way is not kept: the next try reads it again
    rootBundle.clear();
    runApp(const BootFail(retry: _start));
    return;
  }
  runApp(const XueCiApp());
}
