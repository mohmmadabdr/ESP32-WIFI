import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException({required this.message, required this.statusCode, required this.rawBody});
  final String message;
  final int statusCode;
  final String rawBody;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// HTTP layer for talking to devices on the local network.
/// Devices have no TLS and no fixed domain, so every call takes the device host (its IP).
class ApiHelper {
  ApiHelper({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  // Short timeout: a device on the same WiFi answers in milliseconds,
  // so a slow answer means it moved or is off.
  static const Duration _timeout = Duration(seconds: 5);

  Future<dynamic> getRequest({required String host, required String path}) async {
    final uri = Uri.http(host, path);
    Future<http.Response> send() =>
        _client.get(uri, headers: const {'Accept': 'application/json'}).timeout(_timeout);
    try {
      return _decode(await send());
    } on IOException catch (e) {
      _log('GET retry after $e');
    } on http.ClientException catch (e) {
      _log('GET retry after $e');
    }
    // A dropped connection (WiFi waking up) is usually fine a moment later.
    await Future<void>.delayed(const Duration(seconds: 1));
    return _decode(await send());
  }

  dynamic _decode(http.Response res) {
    final body = res.body.trim();
    dynamic json;
    try {
      json = body.isEmpty ? <String, dynamic>{} : jsonDecode(body);
    } catch (_) {
      json = null;
    }
    if (res.statusCode >= 200 && res.statusCode < 300 && json != null) return json;
    final message = json is Map && json['message'] != null ? '${json['message']}' : 'HTTP ${res.statusCode}';
    throw ApiException(message: message, statusCode: res.statusCode, rawBody: body);
  }

  void _log(String m) {
    if (kDebugMode) debugPrint('[Api] $m');
  }
}
