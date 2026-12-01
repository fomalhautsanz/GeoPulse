import 'package:flutter_test/flutter_test.dart';
import 'package:geopulse/models/device_status.dart';
import 'package:geopulse/utils/alert_text.dart';

void main() {
  test('unavailable ADXL readings do not raise motion alerts', () {
    final status = DeviceStatus(
      nodeId: 'GP-01',
      level: StatusLevel.stable,
      soilMoisturePercent: 20,
      vibrationPerMin: 90,
      tiltDegrees: 20,
      adxlReady: false,
      online: true,
      lastUpdate: DateTime(2025),
    );

    expect(status.vibrationLevel, StatusLevel.stable);
    expect(status.tiltLevel, StatusLevel.stable);
  });

  test('brief vibration events do not raise a critical vibration alert', () {
    final status = DeviceStatus(
      nodeId: 'GP-01',
      level: StatusLevel.stable,
      soilMoisturePercent: 20,
      vibrationPerMin: 14,
      tiltDegrees: 0,
      adxlReady: true,
      online: true,
      lastUpdate: DateTime(2025),
    );

    expect(status.vibrationLevel, StatusLevel.stable);
  });

  test('sustained vibration above the configured count raises an alert', () {
    final status = DeviceStatus(
      nodeId: 'GP-01',
      level: StatusLevel.critical,
      soilMoisturePercent: 20,
      vibrationPerMin: 14,
      tiltDegrees: 0,
      sustainedVibration: true,
      adxlReady: true,
      online: true,
      lastUpdate: DateTime(2025),
    );

    expect(status.vibrationLevel, StatusLevel.critical);
  });

  test('uses the reported seismic level and peak acceleration', () {
    final status = DeviceStatus(
      nodeId: 'GP-01',
      level: StatusLevel.watch,
      soilMoisturePercent: 20,
      vibrationPerMin: 2,
      tiltDegrees: 0,
      adxlReady: true,
      reportedSeismicLevel: SeismicLevel.moderate,
      vibrationPeakMs2: 1.24,
      online: true,
      lastUpdate: DateTime(2025),
    );

    expect(status.seismicLevel, SeismicLevel.moderate);
    expect(status.vibrationPeakMs2, 1.24);
  });

  test('older firmware falls back to the existing normal/strong states', () {
    final normal = DeviceStatus(
      nodeId: 'GP-01',
      level: StatusLevel.stable,
      soilMoisturePercent: 20,
      vibrationPerMin: 2,
      tiltDegrees: 0,
      adxlReady: true,
      online: true,
      lastUpdate: DateTime(2025),
    );
    final strong = DeviceStatus(
      nodeId: 'GP-01',
      level: StatusLevel.critical,
      soilMoisturePercent: 20,
      vibrationPerMin: 5,
      tiltDegrees: 0,
      sustainedVibration: true,
      adxlReady: true,
      online: true,
      lastUpdate: DateTime(2025),
    );

    expect(normal.seismicLevel, SeismicLevel.normal);
    expect(strong.seismicLevel, SeismicLevel.strong);
  });

  test('critical vibration headline includes its seismic level and peak', () {
    final status = DeviceStatus(
      nodeId: 'GP-01',
      level: StatusLevel.critical,
      soilMoisturePercent: 20,
      vibrationPerMin: 5,
      tiltDegrees: 0,
      sustainedVibration: true,
      adxlReady: true,
      reportedSeismicLevel: SeismicLevel.severe,
      vibrationPeakMs2: 3.4,
      online: true,
      lastUpdate: DateTime(2025),
    );

    expect(criticalHeadline(status), (
      'Severe Vibration Alert',
      'Critical · severe ground vibration (peak 3.40 m/s²) detected',
    ));
  });

  test(
    'tilt can remain critical without classifying vibration as sustained',
    () {
      final status = DeviceStatus(
        nodeId: 'GP-01',
        level: StatusLevel.critical,
        soilMoisturePercent: 20,
        vibrationPerMin: 0,
        tiltDegrees: 3.5,
        adxlReady: true,
        online: true,
        lastUpdate: DateTime(2025),
      );

      expect(status.tiltLevel, StatusLevel.critical);
      expect(status.vibrationLevel, StatusLevel.stable);
    },
  );

  test('soil status uses the configured warning and critical thresholds', () {
    final status = DeviceStatus(
      nodeId: 'GP-01',
      level: StatusLevel.high,
      soilMoisturePercent: 70,
      vibrationPerMin: 0,
      tiltDegrees: 0,
      soilWatchThresholdPercent: 60,
      soilCriticalThresholdPercent: 80,
      online: true,
      lastUpdate: DateTime(2025),
    );

    expect(status.soilLevel, StatusLevel.high);
  });
}
