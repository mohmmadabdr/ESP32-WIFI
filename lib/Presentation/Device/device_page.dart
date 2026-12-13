import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../Controllers/Device/device_controller.dart';
import '../../Core/Widget/widgets.dart';
import '../../Features/Device/device.dart';
import 'components/metric_widgets.dart';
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
        final m = controller.metrics.value;
        final s = controller.summary.value;
        return RefreshIndicator(
          onRefresh: controller.retry,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (controller.errorMessage.value.isNotEmpty)
                _StaleBanner(message: controller.errorMessage.value),
              if (m != null) ScoreCard(metrics: m),
              ReadingCard(
                icon: Icons.thermostat,
                label: 'device_temperature'.tr,
                value: '${r.temperature.toStringAsFixed(1)} °C',
                trailing: s == null ? null : TrendIcon(trend: s.temperatureTrend),
              ),
              ReadingCard(
                icon: Icons.water_drop_outlined,
                label: 'device_humidity'.tr,
                value: '${r.humidity.toStringAsFixed(1)} %',
                trailing: s == null ? null : TrendIcon(trend: s.humidityTrend),
              ),
              ReadingCard(
                icon: Icons.air,
                label: 'device_air_quality'.tr,
                value: '${r.ppm.round()} ppm',
                caption: '${'quality_${r.quality}'.tr} · ${r.voltage.toStringAsFixed(2)} V',
                color: _qualityColor(r.quality),
                trailing: s == null ? null : TrendIcon(trend: s.ppmTrend),
              ),
              if (!r.sensorOk)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text('device_sensor_error'.tr,
                      style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ),
              if (m != null) ..._metricSections(m),
              if (s != null) _statsSection(s),
              _connectionSection(r),
            ],
          ),
        );
      }),
    );
  }

  List<Widget> _metricSections(IndoorMetrics m) {
    String c(double v) => '${v.toStringAsFixed(1)} °C';
    String yesNo(bool v) => v ? 'common_yes'.tr : 'common_no'.tr;
    return [
      MetricSection(
        title: 'kpi_section_comfort'.tr,
        icon: Icons.self_improvement,
        children: [
          MetricRow(label: 'kpi_heat_index'.tr, hint: 'kpi_heat_index_hint'.tr, value: c(m.heatIndex)),
          MetricRow(label: 'kpi_humidex'.tr, value: c(m.humidex)),
          MetricRow(label: 'kpi_dew_point'.tr, hint: 'kpi_dew_point_hint'.tr, value: c(m.dewPoint)),
          MetricRow(
            label: 'kpi_absolute_humidity'.tr,
            value: '${m.absoluteHumidity.toStringAsFixed(1)} g/m³',
          ),
          MetricRow(label: 'kpi_comfort_zone'.tr, value: m.comfortZone.key.tr, status: m.comfortZone.status),
          MetricRow(
            label: 'kpi_sleep'.tr,
            hint: 'kpi_sleep_hint'.tr,
            value: yesNo(m.sleepSuitable),
            status: m.sleepSuitable ? MetricStatus.good : MetricStatus.warn,
          ),
        ],
      ),
      MetricSection(
        title: 'kpi_section_health'.tr,
        icon: Icons.health_and_safety_outlined,
        children: [
          MetricRow(
            label: 'kpi_humidity_label'.tr,
            value: m.humidityLevel.key.tr,
            status: m.humidityLevel.status,
          ),
          MetricRow(label: 'kpi_mold'.tr, value: m.moldRisk.key.tr, status: m.moldRisk.status),
          MetricRow(label: 'kpi_dust_mites'.tr, value: m.dustMiteRisk.key.tr, status: m.dustMiteRisk.status),
          MetricRow(
            label: 'kpi_virus'.tr,
            hint: 'kpi_virus_hint'.tr,
            value: m.virusRisk.key.tr,
            status: m.virusRisk.status,
          ),
          MetricRow(label: 'kpi_static'.tr, value: m.staticRisk.key.tr, status: m.staticRisk.status),
        ],
      ),
      MetricSection(
        title: 'kpi_section_air'.tr,
        icon: Icons.air,
        children: [
          MetricRow(label: 'kpi_air_level'.tr, value: m.airLevel.key.tr, status: m.airLevel.status),
          MetricRow(
            label: 'kpi_ventilation'.tr,
            value: yesNo(m.ventilationNeeded),
            status: m.ventilationNeeded ? MetricStatus.bad : MetricStatus.good,
          ),
          MetricRow(label: 'kpi_focus_label'.tr, value: m.focusImpact.key.tr, status: m.focusImpact.status),
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 6),
            child: Text('kpi_air_note'.tr, style: Get.textTheme.bodySmall),
          ),
        ],
      ),
    ];
  }

  Widget _statsSection(HistorySummary s) {
    String range(MinMax v, int digits, String unit) =>
        '${v.min.toStringAsFixed(digits)} – ${v.max.toStringAsFixed(digits)}$unit';
    return MetricSection(
      title: 'kpi_section_stats'.tr,
      icon: Icons.insights,
      children: [
        MetricRow(label: 'device_temperature'.tr, hint: 'kpi_minmax_hint'.tr, value: range(s.temperature, 1, ' °C')),
        MetricRow(label: 'device_humidity'.tr, value: range(s.humidity, 1, ' %')),
        MetricRow(label: 'device_air_quality'.tr, value: range(s.ppm, 0, ' ppm')),
      ],
    );
  }

  Widget _connectionSection(ReadingModel r) {
    final updated = controller.lastUpdate.value;
    final age = controller.secondsSinceUpdate.value;
    final online = controller.errorMessage.value.isEmpty && age < 10;
    return MetricSection(
      title: 'kpi_section_connection'.tr,
      icon: Icons.wifi,
      children: [
        MetricRow(
          label: 'kpi_connection'.tr,
          value: online ? 'kpi_online'.tr : 'kpi_offline'.tr,
          status: online ? MetricStatus.good : MetricStatus.bad,
        ),
        if (updated != null)
          MetricRow(
            label: 'device_last_update'.tr,
            value: DateFormat.Hms().format(updated),
            hint: 'kpi_seconds_ago'.trParams({'s': '$age'}),
          ),
        MetricRow(
          label: 'kpi_sensor'.tr,
          value: r.sensorOk ? 'kpi_sensor_ok'.tr : 'kpi_sensor_fail'.tr,
          status: r.sensorOk ? MetricStatus.good : MetricStatus.bad,
        ),
        MetricRow(label: 'IP', value: controller.device.value?.ip ?? '-'),
      ],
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
