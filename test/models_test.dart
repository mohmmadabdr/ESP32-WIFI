import 'dart:async';

import 'package:air_monitor/Core/Helper/app_error_text.dart';
import 'package:air_monitor/Core/Helper/api_helper.dart';
import 'package:air_monitor/Features/Device/device.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ReadingModel parses the real /data response', () {
    final r = ReadingModel.fromJson({
      'id': '8A2A90',
      'temperature': 20.5,
      'humidity': 69.9,
      'voltage': 0.60,
      'ppm': 133,
      'quality': 'good',
      'sensor_ok': true,
    });
    expect(r.id, '8A2A90');
    expect(r.temperature, 20.5);
    expect(r.ppm, 133);
    expect(r.quality, 'good');
    expect(r.sensorOk, isTrue);
  });

  test('ReadingModel tolerates strings and missing fields', () {
    final r = ReadingModel.fromJson({'temperature': '21.3', 'quality': 'GOOD'});
    expect(r.temperature, 21.3);
    expect(r.humidity, 0);
    expect(r.quality, 'good');
    expect(r.sensorOk, isTrue);
  });

  test('DeviceModel round-trips through JSON', () {
    const d = DeviceModel(id: '8a2a90', name: 'Room', ip: '192.168.1.159');
    final back = DeviceModel.fromJson(d.toJson());
    expect(back.id, '8A2A90');
    expect(back.ip, '192.168.1.159');
  });

  test('AppErrorText detects connection errors', () {
    expect(AppErrorText.isConnectionError(TimeoutException('x')), isTrue);
    expect(
      AppErrorText.isConnectionError(ApiException(message: 'm', statusCode: 500, rawBody: '')),
      isFalse,
    );
  });
}
