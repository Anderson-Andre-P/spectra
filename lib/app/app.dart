import 'package:intl/intl.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_language.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/app_tokens.dart';

/// Root widget: light/dark theme (following the system), language (pt-BR, en-US or es), router.
class App extends StatelessWidget {
  const App({
    super.key,
    required this.router,
    this.locale,
    this.themeMode = ThemeMode.system,
  });

  static const title = 'Spectra';
  final GoRouter router;

  /// The chosen language; null follows the device.
  final Locale? locale;
  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) =>
      // Above MaterialApp, so the themes are built with sizes for this screen;
      // a new size rebuilds them.
      ScreenUtilPlusInit(
        designSize: AppScreen.designSize,
        minTextAdapt: true,
        builder: (context, _) => MaterialApp.router(
          title: title,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeMode,
          locale: locale,
          supportedLocales: AppLanguage.supportedLocales,
          localeResolutionCallback: (device, _) =>
              AppLanguage.fromLocale(device).locale,
          builder: (context, child) {
            // Numbers follow the language on screen.
            Intl.defaultLocale = AppLanguage.of(context).intlName;
            return child ?? const SizedBox.shrink();
          },
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          routerConfig: router,
        ),
      );
}
