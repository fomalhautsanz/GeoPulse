import 'package:flutter_test/flutter_test.dart';
import 'package:geopulse/models/device_status.dart';
import 'package:geopulse/services/alert_sound_service.dart';

import 'test_data.dart';

void main() {
  test('soil alert sounds only when the soil risk level increases', () {
    expect(
      AlertSoundService.soilRiskIncreased(
        null,
        mockStatus(StatusLevel.critical),
      ),
      isFalse,
    );
    expect(
      AlertSoundService.soilRiskIncreased(
        mockStatus(StatusLevel.stable),
        mockStatus(StatusLevel.watch),
      ),
      isTrue,
    );
    expect(
      AlertSoundService.soilRiskIncreased(
        mockStatus(StatusLevel.watch),
        mockStatus(StatusLevel.high),
      ),
      isTrue,
    );
    expect(
      AlertSoundService.soilRiskIncreased(
        mockStatus(StatusLevel.high),
        mockStatus(StatusLevel.stable),
      ),
      isFalse,
    );
  });

  test('siren starts for strong vibration and stops below Strong', () {
    final normal = _sirenStatus();
    final strong = _sirenStatus(seismicLevel: SeismicLevel.strong);
    final severe = _sirenStatus(seismicLevel: SeismicLevel.severe);

    expect(AlertSoundService.isSirenCondition(strong), isTrue);
    expect(AlertSoundService.isSirenCondition(severe), isTrue);
    expect(AlertSoundService.isSirenCondition(normal), isFalse);
    expect(AlertSoundService.shouldStopSiren(severe, strong), isFalse);
    expect(AlertSoundService.shouldStopSiren(strong, normal), isTrue);
  });

  test('siren starts and stops at soil and tilt critical thresholds', () {
    final normal = _sirenStatus(adxlReady: false);
    final criticalSoil = _sirenStatus(
      soilMoisturePercent: DeviceStatus.soilCriticalPercent,
      adxlReady: false,
    );
    final criticalTilt = _sirenStatus(
      tiltDegrees: DeviceStatus.tiltLimitDegrees,
    );
    final belowCriticalTilt = _sirenStatus(tiltDegrees: 1.9);

    expect(AlertSoundService.isSirenCondition(criticalSoil), isTrue);
    expect(AlertSoundService.shouldStopSiren(criticalSoil, normal), isTrue);
    expect(AlertSoundService.isSirenCondition(criticalTilt), isTrue);
    expect(
      AlertSoundService.shouldStopSiren(criticalTilt, belowCriticalTilt),
      isTrue,
    );
  });
}

DeviceStatus _sirenStatus({
  StatusLevel statusLevel = StatusLevel.high,
  SeismicLevel seismicLevel = SeismicLevel.normal,
  int soilMoisturePercent = 0,
  double tiltDegrees = 0,
  bool adxlReady = true,
}) => DeviceStatus(
  nodeId: 'GP-01',
  level: statusLevel,
  soilMoisturePercent: soilMoisturePercent,
  vibrationPerMin: 0,
  tiltDegrees: tiltDegrees,
  reportedSeismicLevel: seismicLevel,
  adxlReady: adxlReady,
  online: true,
  lastUpdate: DateTime.utc(2025),
);
