import 'dart:math' as math;

import 'reading_model.dart';

/// Shared traffic-light status used to colour every indicator.
enum MetricStatus { good, warn, bad }

enum RiskLevel {
  low(MetricStatus.good),
  medium(MetricStatus.warn),
  high(MetricStatus.bad);

  const RiskLevel(this.status);
  final MetricStatus status;
  String get key => 'kpi_risk_$name';
}

enum ComfortZone {
  comfortable(MetricStatus.good),
  cold(MetricStatus.warn),
  hot(MetricStatus.bad),
  dry(MetricStatus.warn),
  humid(MetricStatus.warn);

  const ComfortZone(this.status);
  final MetricStatus status;
  String get key => 'kpi_comfort_$name';
}

enum HumidityLevel {
  dry(MetricStatus.bad),
  low(MetricStatus.warn),
  ideal(MetricStatus.good),
  humid(MetricStatus.warn),
  veryHumid(MetricStatus.bad);

  const HumidityLevel(this.status);
  final MetricStatus status;
  String get key => 'kpi_humidity_level_$name';
}

enum AirLevel {
  excellent(MetricStatus.good),
  good(MetricStatus.good),
  moderate(MetricStatus.warn),
  poor(MetricStatus.bad),
  hazardous(MetricStatus.bad);

  const AirLevel(this.status);
  final MetricStatus status;
  String get key => 'kpi_air_$name';
}

enum FocusImpact {
  none(MetricStatus.good),
  reduced(MetricStatus.warn),
  strong(MetricStatus.bad);

  const FocusImpact(this.status);
  final MetricStatus status;
  String get key => 'kpi_focus_$name';
}

enum AdviceTip { allGood, ventilate, dehumidify, humidify, cool, warm }

/// Every indicator derived from one reading. Pure calculations, no Flutter.
///
/// Thresholds follow common indoor guidance (ASHRAE comfort range, 40–60 % RH
/// as the healthy humidity band, CO2 ventilation levels). The MQ135 gives an
/// estimated ppm, so the air indicators are approximate.
class IndoorMetrics {
  const IndoorMetrics({
    required this.heatIndex,
    required this.humidex,
    required this.dewPoint,
    required this.absoluteHumidity,
    required this.comfortZone,
    required this.sleepSuitable,
    required this.humidityLevel,
    required this.moldRisk,
    required this.dustMiteRisk,
    required this.virusRisk,
    required this.staticRisk,
    required this.airLevel,
    required this.ventilationNeeded,
    required this.focusImpact,
    required this.score,
    required this.tips,
  });

  final double heatIndex;
  final double humidex;
  final double dewPoint;

  /// g/m³
  final double absoluteHumidity;
  final ComfortZone comfortZone;
  final bool sleepSuitable;
  final HumidityLevel humidityLevel;
  final RiskLevel moldRisk;
  final RiskLevel dustMiteRisk;
  final RiskLevel virusRisk;
  final RiskLevel staticRisk;
  final AirLevel airLevel;
  final bool ventilationNeeded;
  final FocusImpact focusImpact;

  /// 0–100
  final int score;
  final List<AdviceTip> tips;

  MetricStatus get scoreStatus =>
      score >= 75 ? MetricStatus.good : (score >= 50 ? MetricStatus.warn : MetricStatus.bad);

  factory IndoorMetrics.from(ReadingModel r) {
    final t = r.temperature;
    final rh = r.humidity.clamp(1.0, 100.0).toDouble();
    final ppm = r.ppm;
    final td = dewPointOf(t, rh);

    final air = airLevelOf(ppm);
    final humidityLevel = humidityLevelOf(rh);

    return IndoorMetrics(
      heatIndex: heatIndexOf(t, rh),
      humidex: humidexOf(t, td),
      dewPoint: td,
      absoluteHumidity: absoluteHumidityOf(t, rh),
      comfortZone: comfortZoneOf(t, rh),
      sleepSuitable: t >= 18 && t <= 22 && rh >= 40 && rh <= 60 && ppm < 1000,
      humidityLevel: humidityLevel,
      moldRisk: rh >= 70 || (t - td) < 3
          ? RiskLevel.high
          : (rh >= 60 ? RiskLevel.medium : RiskLevel.low),
      dustMiteRisk: rh >= 65 && t >= 20
          ? RiskLevel.high
          : (rh >= 55 ? RiskLevel.medium : RiskLevel.low),
      virusRisk: rh >= 40 && rh <= 60
          ? RiskLevel.low
          : (rh >= 30 && rh <= 70 ? RiskLevel.medium : RiskLevel.high),
      staticRisk: rh < 30 ? RiskLevel.high : (rh < 40 ? RiskLevel.medium : RiskLevel.low),
      airLevel: air,
      ventilationNeeded: ppm > 1000,
      focusImpact: ppm > 2000
          ? FocusImpact.strong
          : (ppm > 1000 ? FocusImpact.reduced : FocusImpact.none),
      score: scoreOf(t, rh, ppm),
      tips: tipsOf(t, rh, ppm),
    );
  }

  // ---------- formulas ----------

  /// Magnus formula.
  static double dewPointOf(double t, double rh) {
    const a = 17.62, b = 243.12;
    final g = math.log(rh / 100) + a * t / (b + t);
    return b * g / (a - g);
  }

  /// NOAA heat index (Rothfusz with adjustments), °C in, °C out.
  static double heatIndexOf(double t, double rh) {
    final f = t * 9 / 5 + 32;
    var hi = 0.5 * (f + 61.0 + (f - 68.0) * 1.2 + rh * 0.094);
    if ((hi + f) / 2 >= 80) {
      hi = -42.379 +
          2.04901523 * f +
          10.14333127 * rh -
          0.22475541 * f * rh -
          0.00683783 * f * f -
          0.05481717 * rh * rh +
          0.00122874 * f * f * rh +
          0.00085282 * f * rh * rh -
          0.00000199 * f * f * rh * rh;
      if (rh < 13 && f >= 80 && f <= 112) {
        hi -= ((13 - rh) / 4) * math.sqrt((17 - (f - 95).abs()) / 17);
      } else if (rh > 85 && f >= 80 && f <= 87) {
        hi += ((rh - 85) / 10) * ((87 - f) / 5);
      }
    }
    return (hi - 32) * 5 / 9;
  }

  static double humidexOf(double t, double dewPoint) {
    final e = 6.11 * math.exp(5417.7530 * (1 / 273.16 - 1 / (273.15 + dewPoint)));
    return t + 0.5555 * (e - 10);
  }

  static double absoluteHumidityOf(double t, double rh) =>
      6.112 * math.exp(17.67 * t / (t + 243.5)) * rh * 2.1674 / (273.15 + t);

  static ComfortZone comfortZoneOf(double t, double rh) {
    if (t < 20) return ComfortZone.cold;
    if (t > 26) return ComfortZone.hot;
    if (rh > 60) return ComfortZone.humid;
    if (rh < 30) return ComfortZone.dry;
    return ComfortZone.comfortable;
  }

  static HumidityLevel humidityLevelOf(double rh) {
    if (rh < 30) return HumidityLevel.dry;
    if (rh < 40) return HumidityLevel.low;
    if (rh <= 60) return HumidityLevel.ideal;
    if (rh <= 70) return HumidityLevel.humid;
    return HumidityLevel.veryHumid;
  }

  static AirLevel airLevelOf(double ppm) {
    if (ppm <= 800) return AirLevel.excellent;
    if (ppm <= 1000) return AirLevel.good;
    if (ppm <= 1500) return AirLevel.moderate;
    if (ppm <= 2000) return AirLevel.poor;
    return AirLevel.hazardous;
  }

  /// 30 % temperature, 30 % humidity, 40 % air.
  static int scoreOf(double t, double rh, double ppm) {
    double band(double v, double lo, double hi, double perUnit) {
      if (v >= lo && v <= hi) return 100;
      final d = v < lo ? lo - v : v - hi;
      return (100 - d * perUnit).clamp(0, 100).toDouble();
    }

    final tScore = band(t, 20, 24, 10);
    final hScore = band(rh, 40, 60, 3);
    final aScore = ppm <= 800 ? 100.0 : (100 - (ppm - 800) / 12).clamp(0, 100).toDouble();
    return (tScore * 0.3 + hScore * 0.3 + aScore * 0.4).round();
  }

  static List<AdviceTip> tipsOf(double t, double rh, double ppm) {
    final tips = <AdviceTip>[
      if (ppm > 1000) AdviceTip.ventilate,
      if (rh > 60) AdviceTip.dehumidify,
      if (rh < 30) AdviceTip.humidify,
      if (t > 26) AdviceTip.cool,
      if (t < 18) AdviceTip.warm,
    ];
    return tips.isEmpty ? const [AdviceTip.allGood] : tips;
  }
}
