import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:get/get.dart';

class AppTranslations extends Translations {
  AppTranslations._();
  static final AppTranslations _instance = AppTranslations._();
  factory AppTranslations() => _instance;

  final Map<String, Map<String, String>> _keys = {};

  Future<void> load() async {
    for (final locale in const ['ar_JO', 'en_US']) {
      final raw = await rootBundle.loadString('assets/localization/$locale.json');
      final decoded = jsonDecode(raw);
      final flat = <String, String>{};
      if (decoded is Map) _flatten(decoded, '', flat);
      _keys[locale] = flat;
    }
  }

  static void _flatten(Map<dynamic, dynamic> map, String prefix, Map<String, String> out) {
    map.forEach((key, value) {
      final k = prefix.isEmpty ? '$key' : '${prefix}_$key';
      if (value is Map) {
        _flatten(value, k, out);
      } else {
        out[k] = '$value';
      }
    });
  }

  @override
  Map<String, Map<String, String>> get keys => _keys;
}
