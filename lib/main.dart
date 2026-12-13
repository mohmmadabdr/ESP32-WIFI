import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

import 'Core/Resource/app_translations.dart';
import 'Presentation/App/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await AppTranslations().load();
  runApp(const App());
}
