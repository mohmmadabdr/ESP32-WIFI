import 'package:air_monitor/Features/Device/device.dart';
import 'package:flutter_test/flutter_test.dart';

ReadingModel reading({double t = 22, double rh = 50, double ppm = 450, bool ok = true}) => ReadingModel(
      id: '8A2A90',
      temperature: t,
      humidity: rh,
      voltage: 0.6,
      ppm: ppm,
      quality: 'good',
      sensorOk: ok,
    );

void main() {
  group('formulas', () {
    test('dew point (Magnus)', () {
      expect(IndoorMetrics.dewPointOf(25, 50), closeTo(13.85, 0.05));
      expect(IndoorMetrics.dewPointOf(20.5, 69.9), closeTo(14.82, 0.05));
    });

    test('heat index matches the NOAA table', () {
      // 90 °F / 60 % -> about 100 °F (37.8 °C) in the NWS table
      expect(IndoorMetrics.heatIndexOf(32, 60), closeTo(37.5, 0.8));
      // in a mild room it stays close to the real temperature
      expect(IndoorMetrics.heatIndexOf(20.5, 69.9), closeTo(20.4, 0.3));
    });

    test('absolute humidity and humidex', () {
      expect(IndoorMetrics.absoluteHumidityOf(25, 50), closeTo(11.5, 0.1));
      expect(IndoorMetrics.humidexOf(32, IndoorMetrics.dewPointOf(32, 60)), closeTo(42.5, 0.3));
    });
  });

  group('levels', () {
    test('humidity bands', () {
      expect(IndoorMetrics.humidityLevelOf(25), HumidityLevel.dry);
      expect(IndoorMetrics.humidityLevelOf(35), HumidityLevel.low);
      expect(IndoorMetrics.humidityLevelOf(50), HumidityLevel.ideal);
      expect(IndoorMetrics.humidityLevelOf(65), HumidityLevel.humid);
      expect(IndoorMetrics.humidityLevelOf(80), HumidityLevel.veryHumid);
    });

    test('air bands', () {
      expect(IndoorMetrics.airLevelOf(420), AirLevel.excellent);
      expect(IndoorMetrics.airLevelOf(950), AirLevel.good);
      expect(IndoorMetrics.airLevelOf(1200), AirLevel.moderate);
      expect(IndoorMetrics.airLevelOf(1800), AirLevel.poor);
      expect(IndoorMetrics.airLevelOf(2500), AirLevel.hazardous);
    });

    test('comfort zone checks temperature before humidity', () {
      expect(IndoorMetrics.comfortZoneOf(18, 80), ComfortZone.cold);
      expect(IndoorMetrics.comfortZoneOf(22, 70), ComfortZone.humid);
      expect(IndoorMetrics.comfortZoneOf(22, 50), ComfortZone.comfortable);
    });
  });

  group('IndoorMetrics.from', () {
    test('ideal room scores 100 with no warnings', () {
      final m = IndoorMetrics.from(reading(t: 21, rh: 50, ppm: 450));
      expect(m.score, 100);
      expect(m.sleepSuitable, isTrue);
      expect(m.ventilationNeeded, isFalse);
      expect(m.moldRisk, RiskLevel.low);
      expect(m.tips, [AdviceTip.allGood]);
    });

    test('the real reading from the device (20.5 °C, 69.9 %)', () {
      final m = IndoorMetrics.from(reading(t: 20.5, rh: 69.9, ppm: 133));
      expect(m.humidityLevel, HumidityLevel.humid);
      expect(m.moldRisk, RiskLevel.medium);
      expect(m.dustMiteRisk, RiskLevel.high);
      expect(m.tips, contains(AdviceTip.dehumidify));
      expect(m.sleepSuitable, isFalse);
    });

    test('stuffy hot room asks to ventilate and cool', () {
      final m = IndoorMetrics.from(reading(t: 29, rh: 45, ppm: 1600));
      expect(m.ventilationNeeded, isTrue);
      expect(m.focusImpact, FocusImpact.reduced);
      expect(m.tips, containsAll([AdviceTip.ventilate, AdviceTip.cool]));
      expect(m.score, lessThan(60));
    });

    test('score stays within 0..100', () {
      final m = IndoorMetrics.from(reading(t: 45, rh: 5, ppm: 5000));
      expect(m.score, inInclusiveRange(0, 100));
    });
  });
}
