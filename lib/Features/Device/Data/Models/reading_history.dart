import 'reading_model.dart';

enum Trend { up, down, stable }

class MinMax {
  const MinMax(this.min, this.max);
  final double min;
  final double max;
}

/// Snapshot shown on the screen: trends over the window and min/max since opened.
class HistorySummary {
  const HistorySummary({
    required this.temperatureTrend,
    required this.humidityTrend,
    required this.ppmTrend,
    required this.temperature,
    required this.humidity,
    required this.ppm,
  });

  final Trend temperatureTrend;
  final Trend humidityTrend;
  final Trend ppmTrend;
  final MinMax temperature;
  final MinMax humidity;
  final MinMax ppm;
}

/// In-memory history for the open device screen (cleared when the screen closes).
class ReadingHistory {
  ReadingHistory({this.window = const Duration(minutes: 10)});

  final Duration window;
  final List<({DateTime at, ReadingModel reading})> _points = [];

  double? _tMin, _tMax, _hMin, _hMax, _pMin, _pMax;

  // Changes smaller than these are sensor noise, not a trend.
  static const double _tStep = 0.3, _hStep = 1.0, _pStep = 50;

  HistorySummary add(ReadingModel r, DateTime at) {
    _points.add((at: at, reading: r));
    _points.removeWhere((p) => at.difference(p.at) > window);

    _tMin = _min(_tMin, r.temperature);
    _tMax = _max(_tMax, r.temperature);
    _hMin = _min(_hMin, r.humidity);
    _hMax = _max(_hMax, r.humidity);
    _pMin = _min(_pMin, r.ppm);
    _pMax = _max(_pMax, r.ppm);

    final first = _points.first.reading;
    return HistorySummary(
      temperatureTrend: _trend(r.temperature - first.temperature, _tStep),
      humidityTrend: _trend(r.humidity - first.humidity, _hStep),
      ppmTrend: _trend(r.ppm - first.ppm, _pStep),
      temperature: MinMax(_tMin!, _tMax!),
      humidity: MinMax(_hMin!, _hMax!),
      ppm: MinMax(_pMin!, _pMax!),
    );
  }

  static double _min(double? a, double b) => a == null || b < a ? b : a;
  static double _max(double? a, double b) => a == null || b > a ? b : a;

  static Trend _trend(double delta, double step) =>
      delta >= step ? Trend.up : (delta <= -step ? Trend.down : Trend.stable);
}
