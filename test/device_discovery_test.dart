import 'package:air_monitor/Core/Helper/device_discovery.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseQr', () {
    test('reads the device id', () {
      expect(DeviceDiscovery.parseQr('AIRMON:8A2A90'), '8A2A90');
      expect(DeviceDiscovery.parseQr(' airmon:8a2a90 '), '8A2A90');
    });

    test('rejects other codes', () {
      expect(DeviceDiscovery.parseQr(null), isNull);
      expect(DeviceDiscovery.parseQr('https://example.com'), isNull);
      expect(DeviceDiscovery.parseQr('AIRMON:XYZ'), isNull);
    });
  });

  group('parseReply', () {
    test('reads the id from a device answer', () {
      expect(DeviceDiscovery.parseReply('AIRMON|8A2A90|192.168.1.159'), '8A2A90');
    });

    test('ignores other packets', () {
      expect(DeviceDiscovery.parseReply('HELLO'), isNull);
      expect(DeviceDiscovery.parseReply('AIRMON|'), isNull);
    });
  });
}
