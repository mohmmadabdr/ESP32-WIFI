abstract class AppEnvironment {
  static const String appName = 'Air Monitor';

  /// QR text printed on every device: "AIRMON:<6 hex chars>".
  static const String qrPrefix = 'AIRMON:';

  /// UDP port the ESP32 listens on for discovery broadcasts.
  static const int discoveryPort = 4210;
  static const String discoveryRequest = 'AIRMON_DISCOVER';
  static const String discoveryReplyTag = 'AIRMON';
}
