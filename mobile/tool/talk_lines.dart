// ignore_for_file: avoid_print
import 'dart:convert';

import 'package:xueci/app/talk/voice_lines.dart';

/// The heard lines of Bicara BCT as JSON, for make_speak_voice.py: dart run tool/talk_lines.dart
void main() => print(jsonEncode([for (final x in talkVoiceLines()) [x.who, x.lv, x.zh]]));
