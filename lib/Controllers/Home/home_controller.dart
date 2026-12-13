import 'package:get/get.dart';

import '../../Core/Base/routing.dart';
import '../../Core/Resource/string_management.dart';
import '../../Core/Service/device_store.dart';
import '../../Core/Widget/widgets.dart';
import '../../Features/Device/device.dart';

class HomeController extends GetxController {
  final RxList<DeviceModel> devices = <DeviceModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    reload();
  }

  void reload() => devices.assignAll(DeviceStore.all());

  void openScanner() => Get.toNamed(Routes.scan);

  void openDevice(DeviceModel d) => Get.toNamed(Routes.device, arguments: d.id);

  void rename(DeviceModel d, String name) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    DeviceStore.save(d.copyWith(name: clean));
    reload();
  }

  void remove(DeviceModel d) {
    DeviceStore.remove(d.id);
    reload();
    AppSnackbar.info('home_device_removed'.tr);
  }

  void toggleLanguage() {
    final isArabic = Get.locale?.languageCode == 'ar';
    final next = isArabic ? 'en' : 'ar';
    AppStrings.saveLanguage(next);
    Get.updateLocale(AppStrings.readSavedLocale());
  }
}
