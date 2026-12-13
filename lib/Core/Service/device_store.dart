import '../../Features/Device/device.dart';
import '../Resource/string_management.dart';

/// The only place that reads/writes saved devices in storage.
class DeviceStore {
  const DeviceStore._();

  static List<DeviceModel> all() {
    final raw = AppStrings.storage.read(AppStrings.devicesKey);
    if (raw is! List) return [];
    return [
      for (final e in raw)
        if (e is Map) DeviceModel.fromJson(Map<String, dynamic>.from(e)),
    ].where((d) => d.id.isNotEmpty).toList();
  }

  static DeviceModel? byId(String id) {
    for (final d in all()) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// Adds the device, or updates it if the id already exists.
  static void save(DeviceModel device) {
    final list = all();
    final i = list.indexWhere((d) => d.id == device.id);
    if (i >= 0) {
      list[i] = device;
    } else {
      list.add(device);
    }
    _write(list);
  }

  static void remove(String id) => _write(all()..removeWhere((d) => d.id == id));

  static void _write(List<DeviceModel> list) =>
      AppStrings.storage.write(AppStrings.devicesKey, [for (final d in list) d.toJson()]);
}
