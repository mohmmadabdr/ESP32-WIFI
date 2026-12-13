import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../Controllers/Device/device_controller.dart';
import '../../Core/Widget/widgets.dart';
import 'components/reading_card.dart';

class DevicePage extends GetView<DeviceController> {
  const DevicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Obx(() => Text(controller.device.value?.name ?? 'device_title'.tr))),
      body: Obx(() {
        if (controller.isLoading.value && controller.reading.value == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final r = controller.reading.value;
        if (r == null) {
          if (controller.isSearching.value) {
            return Center(child: Text('scan_searching'.tr));
          }
          return AppErrorView(
            message: controller.errorMessage.value.isEmpty
                ? 'errors_unexpected'.tr
                : controller.errorMessage.value,
            onRetry: controller.retry,
          );
        }
        final updated = controller.lastUpdate.value;
        return RefreshIndicator(
          onRefresh: controller.retry,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (controller.errorMessage.value.isNotEmpty)
                _StaleBanner(message: controller.errorMessage.value),
              ReadingCard(
                icon: Icons.thermostat,
                label: 'device_temperature'.tr,
                value: '${r.temperature.toStringAsFixed(1)} °C',
              ),
              ReadingCard(
                icon: Icons.water_drop_outlined,
                label: 'device_humidity'.tr,
                value: '${r.humidity.toStringAsFixed(1)} %',
              ),
              ReadingCard(
                icon: Icons.air,
                label: 'device_air_quality'.tr,
                value: '${r.ppm.round()} ppm',
                caption: '${'quality_${r.quality}'.tr} · ${r.voltage.toStringAsFixed(2)} V',
                color: _qualityColor(r.quality),
              ),
              if (!r.sensorOk)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('device_sensor_error'.tr,
                      style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ),
              const SizedBox(height: 16),
              if (updated != null)
                Text(
                  '${'device_last_update'.tr}: ${DateFormat.Hms().format(updated)}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              Text(
                'IP: ${controller.device.value?.ip ?? '-'}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );
      }),
    );
  }

  static Color _qualityColor(String q) => switch (q) {
        'good' => const Color(0xFF0F6E56),
        'moderate' => const Color(0xFF854F0B),
        _ => const Color(0xFFA32D2D),
      };
}

class _StaleBanner extends StatelessWidget {
  const _StaleBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}
