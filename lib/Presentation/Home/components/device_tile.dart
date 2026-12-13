import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../Controllers/Home/home_controller.dart';
import '../../../Features/Device/device.dart';

class DeviceTile extends GetView<HomeController> {
  const DeviceTile({super.key, required this.device});

  final DeviceModel device;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const CircleAvatar(child: Icon(Icons.air)),
        title: Text(device.name),
        subtitle: Text('ID: ${device.id}'),
        onTap: () => controller.openDevice(device),
        trailing: PopupMenuButton<String>(
          onSelected: (v) => v == 'rename' ? _rename(context) : _confirmRemove(),
          itemBuilder: (_) => [
            PopupMenuItem(value: 'rename', child: Text('home_rename'.tr)),
            PopupMenuItem(value: 'remove', child: Text('home_remove'.tr)),
          ],
        ),
      ),
    );
  }

  void _rename(BuildContext context) {
    final text = TextEditingController(text: device.name);
    Get.defaultDialog(
      title: 'home_rename'.tr,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: TextField(controller: text, autofocus: true),
      ),
      textConfirm: 'common_save'.tr,
      textCancel: 'common_cancel'.tr,
      onConfirm: () {
        controller.rename(device, text.text);
        Get.back();
      },
    );
  }

  void _confirmRemove() {
    Get.defaultDialog(
      title: 'home_remove'.tr,
      middleText: 'home_remove_confirm'.tr,
      textConfirm: 'home_remove'.tr,
      textCancel: 'common_cancel'.tr,
      onConfirm: () {
        Get.back();
        controller.remove(device);
      },
    );
  }
}
