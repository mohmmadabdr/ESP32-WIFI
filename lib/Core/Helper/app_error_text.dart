import 'dart:async';
import 'dart:io';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'api_helper.dart';

class AppErrorText {
  const AppErrorText._();

  static bool isConnectionError(Object e) =>
      e is IOException || e is TimeoutException || e is http.ClientException;

  static String of(Object e, {String? fallback}) {
    if (isConnectionError(e)) return 'errors_connection'.tr;
    if (e is ApiException && e.message.trim().isNotEmpty) return e.message;
    return fallback ?? 'errors_unexpected'.tr;
  }
}
