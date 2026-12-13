import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppSnackbar {
  const AppSnackbar._();

  static void success(String message, {String? title}) =>
      _show(title ?? 'common_done'.tr, message, const Color(0xFF0F6E56));

  static void error(String message, {String? title}) =>
      _show(title ?? 'common_error'.tr, message, const Color(0xFFA32D2D));

  static void warning(String message, {String? title}) =>
      _show(title ?? 'common_warning'.tr, message, const Color(0xFF854F0B));

  static void info(String message, {String? title}) =>
      _show(title ?? 'common_info'.tr, message, const Color(0xFF185FA5));

  static void _show(String title, String message, Color color) {
    if (Get.isSnackbarOpen) Get.closeAllSnackbars();
    Get.snackbar(
      title,
      message,
      backgroundColor: color,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 3),
    );
  }
}
