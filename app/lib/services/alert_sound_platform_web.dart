import 'dart:js_interop';

import 'package:web/web.dart' as web;

const bool isSupported = true;

web.HTMLAudioElement? _audio;

Future<void> playSound({bool loop = false}) async {
  final audio = _audio ??= (web.HTMLAudioElement()
    ..src = Uri.base.resolve('assets/assets/sounds/soil_alert.wav').toString()
    ..preload = 'auto'
    ..volume = 0.7);
  audio.loop = loop;
  audio.pause();
  audio.currentTime = 0;
  await audio.play().toDart;
}

Future<void> stopSound() async {
  final audio = _audio;
  if (audio == null) return;
  audio.pause();
  audio.currentTime = 0;
  audio.loop = false;
}
