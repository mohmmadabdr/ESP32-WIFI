import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

class AppStrings {
  static final storage = GetStorage();

  static const languageCodeKey = 'language_code';

  /// List of saved devices: [{id, name, ip}].
  static const devicesKey = 'saved_devices';

  static Locale readSavedLocale() =>
      (storage.read(languageCodeKey)?.toString() ?? 'ar').startsWith('ar')
          ? const Locale('ar', 'JO')
          : const Locale('en', 'US');

  static void saveLanguage(String code) => storage.write(languageCodeKey, code);
}
