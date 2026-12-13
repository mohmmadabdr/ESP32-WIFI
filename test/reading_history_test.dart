import 'package:air_monitor/Features/Device/device.dart';
import 'package:flutter_test/flutter_test.dart';

ReadingModel r(double t, double rh, double ppm) => ReadingModel(
      id: '8A2A90',
      temperature: t,
      humidity: rh,
      voltage: 0.6,
      ppm: ppm,
      quality: 'good',
      sensorOk: true,
    );

void main() {
  final t0 = DateTime(2026, 12, 13, 22);

  test('first reading is stable and min == max', () {
    final s = ReadingHistory().add(r(20, 50, 400), t0);
    expect(s.temperatureTrend, Trend.stable);
    expect(s.temperature.min, 20);
    expect(s.temperature.max, 20);
  });

  test('detects rising and falling trends, ignores noise', () {
    final h = ReadingHistory();
    h.add(r(20, 50, 400), t0);
    final s = h.add(r(21, 49.5, 600), t0.add(const Duration(minutes: 5)));
    expect(s.temperatureTrend, Trend.up);
    expect(s.humidityTrend, Trend.stable); // 0.5 % is noise
    expect(s.ppmTrend, Trend.up);
  });

  test('trend only looks at the last 10 minutes, min/max covers everything', () {
    final h = ReadingHistory();
    h.add(r(30, 50, 400), t0);
    final s = h.add(r(22, 50, 400), t0.add(const Duration(minutes: 15)));
    expect(s.temperatureTrend, Trend.stable); // the 30 °C point left the window
    expect(s.temperature.min, 22);
    expect(s.temperature.max, 30);
  });
}
