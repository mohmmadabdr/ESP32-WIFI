import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import '../../Core/Base/routing.dart';
import '../../Core/Constants/app_constants.dart';
import '../../Core/Resource/app_translations.dart';
import '../../Core/Resource/string_management.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppEnvironment.appName,
      debugShowCheckedModeBanner: false,
      initialRoute: Routes.home,
      getPages: BaseRoute.pages(),
      translations: AppTranslations(),
      locale: AppStrings.readSavedLocale(),
      fallbackLocale: const Locale('ar', 'JO'),
      supportedLocales: const [Locale('ar', 'JO'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1D9E75),
        useMaterial3: true,
      ),
    );
  }
}
