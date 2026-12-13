import 'package:get/get.dart';

import '../../Controllers/Device/device_controller.dart';
import '../../Controllers/Device/provider/device_provider.dart';

class DeviceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DeviceProvider>(() => DeviceProvider());
    Get.lazyPut<DeviceController>(() => DeviceController());
  }
}
