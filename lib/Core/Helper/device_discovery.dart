import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../Constants/app_constants.dart';

/// Finds devices on the home WiFi.
///
/// The app broadcasts "AIRMON_DISCOVER" over UDP and every device answers
/// "AIRMON|<id>|<ip>". A plain broadcast is used instead of mDNS because
/// Android often drops incoming multicast unless the app holds a multicast lock.
class DeviceDiscovery {
  const DeviceDiscovery._();

  /// Returns {deviceId: ip} for every device that answered.
  static Future<Map<String, String>> discover({
    Duration listenFor = const Duration(seconds: 3),
  }) async {
    final found = <String, String>{};
    RawDatagramSocket? socket;
    StreamSubscription<RawSocketEvent>? sub;
    try {
      socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      socket.broadcastEnabled = true;
      final s = socket;
      sub = s.listen((event) {
        if (event != RawSocketEvent.read) return;
        final datagram = s.receive();
        if (datagram == null) return;
        final parsed = parseReply(utf8.decode(datagram.data, allowMalformed: true));
        // The sender address is what we actually reach, so prefer it over the text.
        if (parsed != null) found[parsed] = datagram.address.address;
      });

      final request = utf8.encode(AppEnvironment.discoveryRequest);
      final target = InternetAddress('255.255.255.255');
      // UDP can drop packets, so send a few times.
      for (var i = 0; i < 3; i++) {
        s.send(request, target, AppEnvironment.discoveryPort);
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
      await Future<void>.delayed(listenFor);
    } catch (e) {
      if (kDebugMode) debugPrint('[Discovery] $e');
    } finally {
      await sub?.cancel();
      socket?.close();
    }
    return found;
  }

  static Future<String?> findIp(String deviceId) async {
    final all = await discover();
    return all[deviceId.toUpperCase()];
  }

  /// "AIRMON|8A2A90|192.168.1.159" -> "8A2A90"
  static String? parseReply(String message) {
    final parts = message.trim().split('|');
    if (parts.length < 2 || parts[0] != AppEnvironment.discoveryReplyTag) return null;
    final id = parts[1].trim().toUpperCase();
    return id.isEmpty ? null : id;
  }

  /// "AIRMON:8A2A90" -> "8A2A90", anything else -> null
  static String? parseQr(String? raw) {
    if (raw == null) return null;
    final text = raw.trim().toUpperCase();
    final match = RegExp(r'^AIRMON:([0-9A-F]{6})$').firstMatch(text);
    return match?.group(1);
  }
}
