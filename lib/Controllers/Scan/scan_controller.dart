import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../Core/Base/routing.dart';
import '../../Core/Helper/device_discovery.dart';
import '../../Core/Service/device_store.dart';
import '../../Core/Widget/widgets.dart';
import '../../Features/Device/device.dart';
import '../Home/home_controller.dart';

class ScanController extends GetxController {
  final MobileScannerController scanner = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );

  final RxBool isSearching = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString scannedId = ''.obs;

  bool _handling = false;

  @override
  void onClose() {
    scanner.dispose();
    super.onClose();
  }

  Future<void> onDetect(BarcodeCapture capture) async {
    if (_handling) return;
    final raw = capture.barcodes.isEmpty ? null : capture.barcodes.first.rawValue;
    final id = DeviceDiscovery.parseQr(raw);
    if (id == null) {
      AppSnackbar.warning('scan_invalid_qr'.tr);
      return;
    }
    _handling = true;
    scannedId.value = id;
    await scanner.stop();
    await _connect(id);
  }

  Future<void> retry() async {
    if (scannedId.value.isEmpty) return;
    await _connect(scannedId.value);
  }

  Future<void> scanAgain() async {
    errorMessage.value = '';
    scannedId.value = '';
    // The MobileScanner widget is rebuilt on this change and starts the camera itself.
    _handling = false;
  }

  Future<void> _connect(String id) async {
    if (isSearching.value) return;
    isSearching.value = true;
    errorMessage.value = '';
    try {
      final ip = await DeviceDiscovery.findIp(id);
      if (ip == null) {
        errorMessage.value = 'scan_not_found'.tr;
        return;
      }
      final existing = DeviceStore.byId(id);
      DeviceStore.save(DeviceModel(
        id: id,
        name: existing?.name.isNotEmpty == true ? existing!.name : '${'device_default_name'.tr} $id',
        ip: ip,
      ));
      if (Get.isRegistered<HomeController>()) Get.find<HomeController>().reload();
      AppSnackbar.success('scan_added'.tr);
      Get.offNamed(Routes.device, arguments: id);
    } finally {
      isSearching.value = false;
    }
  }
}
