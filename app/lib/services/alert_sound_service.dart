import 'package:flutter/foundation.dart';

import '../models/device_status.dart';
import 'alert_sound_platform_stub.dart'
    if (dart.library.html) 'alert_sound_platform_web.dart'
    as platform;

class AlertSoundService {
  AlertSoundService._();

  static bool _sirenRequested = false;
  static bool _sirenPlaying = false;

  static bool get isSupported => platform.isSupported;

  static bool soilRiskIncreased(DeviceStatus? before, DeviceStatus after) =>
      before != null && before.soilLevel.index < after.soilLevel.index;

  static bool isSirenCondition(DeviceStatus? status) =>
      status != null &&
      (status.level == StatusLevel.critical ||
          status.soilLevel == StatusLevel.critical ||
          status.tiltLevel == StatusLevel.critical ||
          (status.adxlReady &&
              status.seismicLevel.index >= SeismicLevel.strong.index));

  static bool shouldStopSiren(DeviceStatus? before, DeviceStatus after) =>
      isSirenCondition(before) && !isSirenCondition(after);

  static Future<void> playAlert() async {
    if (!isSupported) return;
    try {
      await platform.playSound();
    } catch (e, stackTrace) {
      debugPrint('Automatic alert sound failed: $e\n$stackTrace');
    }
  }

  static Future<bool> startSiren() async {
    if (!isSupported) return false;
    _sirenRequested = true;
    if (_sirenPlaying) return true;
    try {
      await platform.playSound(loop: true);
      _sirenPlaying = true;
      return true;
    } catch (e, stackTrace) {
      _sirenPlaying = false;
      debugPrint('Alert siren sound failed: $e\n$stackTrace');
      return false;
    }
  }

  static Future<void> stopSiren() async {
    _sirenRequested = false;
    _sirenPlaying = false;
    if (!isSupported) return;
    try {
      await platform.stopSound();
    } catch (e, stackTrace) {
      debugPrint('Could not stop alert siren sound: $e\n$stackTrace');
    }
  }

  static Future<void> playTestSound() async {
    if (!isSupported) return;
    _sirenPlaying = false;
    await platform.playSound();
    if (_sirenRequested) {
      final started = await startSiren();
      if (!started) throw StateError('The alert siren did not start.');
    }
  }
}
