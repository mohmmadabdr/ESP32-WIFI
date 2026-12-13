import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/Home/home_controller.dart';
import 'components/device_tile.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('home_title'.tr),
        actions: [
          IconButton(
            tooltip: 'home_language'.tr,
            icon: const Icon(Icons.translate),
            onPressed: controller.toggleLanguage,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.openScanner,
        icon: const Icon(Icons.qr_code_scanner),
        label: Text('home_add_device'.tr),
      ),
      body: Obx(() {
        if (controller.devices.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.sensors, size: 64, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 16),
                  Text('home_empty'.tr, textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: controller.devices.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => DeviceTile(device: controller.devices[i]),
        );
      }),
    );
  }
}
