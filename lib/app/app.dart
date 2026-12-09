import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/app_tokens.dart';

/// Root widget: light/dark theme (following the system), pt-BR, router.
class App extends StatelessWidget {
  const App({super.key, required this.router});

  static const title = 'Spectra';
  static const locale = Locale('pt', 'BR');

  final GoRouter router;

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
          locale: locale,
          supportedLocales: const [locale],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          routerConfig: router,
        ),
      );
}
