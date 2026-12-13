import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../Core/Helper/app_error_text.dart';
import '../../Core/Helper/device_discovery.dart';
import '../../Core/Service/device_store.dart';
import '../../Features/Device/device.dart';
import 'provider/device_provider.dart';

class DeviceController extends GetxController with WidgetsBindingObserver {
  final DeviceProvider _provider = Get.find<DeviceProvider>();

  final Rxn<DeviceModel> device = Rxn<DeviceModel>();
  final Rxn<ReadingModel> reading = Rxn<ReadingModel>();
  final RxBool isLoading = true.obs;
  final RxBool isSearching = false.obs;
  final RxString errorMessage = ''.obs;
  final Rxn<DateTime> lastUpdate = Rxn<DateTime>();
  final Rxn<IndoorMetrics> metrics = Rxn<IndoorMetrics>();
  final Rxn<HistorySummary> summary = Rxn<HistorySummary>();
  final RxInt secondsSinceUpdate = 0.obs;

  final ReadingHistory _history = ReadingHistory();

  static const Duration _interval = Duration(seconds: 2);
  Timer? _timer;
  bool _inFlight = false;
  int _failures = 0;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    final id = Get.arguments?.toString() ?? '';
    device.value = DeviceStore.byId(id);
    if (device.value == null) {
      isLoading.value = false;
      errorMessage.value = 'device_not_saved'.tr;
      return;
    }
    refreshNow();
    _startPolling();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _timer?.cancel();
    } else if (state == AppLifecycleState.resumed && device.value != null) {
      refreshNow();
      _startPolling();
    }
  }

  void _startPolling() {
    _timer?.cancel();
    _timer = Timer.periodic(_interval, (_) {
      _tickAge();
      refreshNow();
    });
  }

  // Keeps "updated X s ago" moving even while the device is not answering.
  void _tickAge() {
    final last = lastUpdate.value;
    if (last != null) secondsSinceUpdate.value = DateTime.now().difference(last).inSeconds;
  }

  Future<void> refreshNow() async {
    final d = device.value;
    if (d == null || _inFlight) return;
    _inFlight = true;
    try {
      if (d.ip.isEmpty) {
        await _rediscover();
      } else {
        final r = await _provider.getReading(d.ip);
        _applyReading(r);
      }
    } catch (e) {
      _failures++;
      // The router may have given the device a new IP: look for it again.
      if (_failures >= 2) {
        await _rediscover();
      } else if (reading.value == null) {
        errorMessage.value = AppErrorText.of(e);
      }
    } finally {
      isLoading.value = false;
      _inFlight = false;
    }
  }

  Future<void> retry() async {
    errorMessage.value = '';
    isLoading.value = reading.value == null;
    _failures = 2; // go straight to discovery on the next failure
    await refreshNow();
  }

  Future<void> _rediscover() async {
    final d = device.value;
    if (d == null || isSearching.value) return;
    isSearching.value = true;
    try {
      final ip = await DeviceDiscovery.findIp(d.id);
      if (ip == null) {
        errorMessage.value = 'device_not_found'.tr;
        return;
      }
      final updated = d.copyWith(ip: ip);
      DeviceStore.save(updated);
      device.value = updated;
      _applyReading(await _provider.getReading(ip));
    } catch (e) {
      errorMessage.value = AppErrorText.of(e);
    } finally {
      isSearching.value = false;
    }
  }

  void _applyReading(ReadingModel r) {
    final now = DateTime.now();
    reading.value = r;
    lastUpdate.value = now;
    secondsSinceUpdate.value = 0;
    // A failed DHT22 reports 0 °C / 0 %, which would produce nonsense indicators.
    if (r.sensorOk) {
      metrics.value = IndoorMetrics.from(r);
      summary.value = _history.add(r, now);
    } else {
      metrics.value = null;
    }
    errorMessage.value = '';
    _failures = 0;
  }
}
