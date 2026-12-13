import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../Controllers/Scan/scan_controller.dart';

class ScanPage extends GetView<ScanController> {
  const ScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('scan_title'.tr)),
      body: Obx(() {
        if (controller.isSearching.value) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text('scan_searching'.tr),
                const SizedBox(height: 4),
                Text('ID: ${controller.scannedId.value}'),
              ],
            ),
          );
        }
        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.wifi_find, size: 56, color: Theme.of(context).colorScheme.error),
                  const SizedBox(height: 16),
                  Text(controller.errorMessage.value, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: controller.retry,
                    icon: const Icon(Icons.refresh),
                    label: Text('common_retry'.tr),
                  ),
                  TextButton(onPressed: controller.scanAgain, child: Text('scan_again'.tr)),
                ],
              ),
            ),
          );
        }
        return Stack(
          children: [
            MobileScanner(controller: controller.scanner, onDetect: controller.onDetect),
            Center(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 3),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 40,
              child: Text(
                'scan_hint'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16, shadows: [Shadow(blurRadius: 6)]),
              ),
            ),
          ],
        );
      }),
    );
  }
}
