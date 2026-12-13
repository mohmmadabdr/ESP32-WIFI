import 'package:get/get.dart';

import '../../Presentation/Device/device_page.dart';
import '../../Presentation/Home/home_page.dart';
import '../../Presentation/Scan/scan_page.dart';
import '../Binding/device_binding.dart';
import '../Binding/home_binding.dart';
import '../Binding/scan_binding.dart';

abstract class Routes {
  static const home = '/';
  static const scan = '/scan';
  static const device = '/device';
}

class BaseRoute {
  static List<GetPage> pages() => [
        GetPage(name: Routes.home, page: () => const HomePage(), binding: HomeBinding()),
        GetPage(
          name: Routes.scan,
          page: () => const ScanPage(),
          binding: ScanBinding(),
          transition: Transition.downToUp,
        ),
        GetPage(
          name: Routes.device,
          page: () => const DevicePage(),
          binding: DeviceBinding(),
          transition: Transition.rightToLeft,
        ),
      ];
}
