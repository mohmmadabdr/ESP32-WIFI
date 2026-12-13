/// One reading from GET /data on the device.
class ReadingModel {
  const ReadingModel({
    required this.id,
    required this.temperature,
    required this.humidity,
    required this.voltage,
    required this.ppm,
    required this.quality,
    required this.sensorOk,
  });

  final String id;
  final double temperature;
  final double humidity;
  final double voltage;
  final double ppm;

  /// "good" | "moderate" | "poor"
  final String quality;
  final bool sensorOk;

  factory ReadingModel.fromJson(Map<String, dynamic> json) => ReadingModel(
        id: (json['id'] ?? '').toString().trim().toUpperCase(),
        temperature: _num(json['temperature']),
        humidity: _num(json['humidity']),
        voltage: _num(json['voltage']),
        ppm: _num(json['ppm']),
        quality: (json['quality'] ?? '').toString().trim().toLowerCase(),
        sensorOk: json.containsKey('sensor_ok') ? _bool(json['sensor_ok']) : true,
      );

  static double _num(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
  static bool _bool(dynamic v) => v == true || v == 1 || v == '1' || v == 'true';
}
