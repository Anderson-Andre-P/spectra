import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_language.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/app_tokens.dart';
import '../features/settings/application/preferences_bloc.dart';
import '../features/settings/domain/entities/app_preferences.dart';

/// Root widget: theme, language (pt-BR, en-US or es) and router. Theme and
/// language come from the [PreferencesBloc] above it.
class App extends StatelessWidget {
  const App({super.key, required this.router});

  static const title = 'Spectra';
  final GoRouter router;

  /// The Flutter theme mode for a stored [ThemeChoice].
  static ThemeMode themeModeOf(ThemeChoice choice) => switch (choice) {
    ThemeChoice.system => ThemeMode.system,
    ThemeChoice.light => ThemeMode.light,
    ThemeChoice.dark => ThemeMode.dark,
  };

  /// The locale for a stored [LanguageChoice]; null follows the device.
  static Locale? localeOf(LanguageChoice choice) => switch (choice) {
    LanguageChoice.system => null,
    LanguageChoice.ptBr => AppLanguage.ptBr.locale,
    LanguageChoice.enUs => AppLanguage.enUs.locale,
    LanguageChoice.es => AppLanguage.es.locale,
  };

  @override
  Widget build(BuildContext context) =>
      // Above MaterialApp, so the themes are built with sizes for this screen;
      // a new size rebuilds them.
      ScreenUtilPlusInit(
        designSize: AppScreen.designSize,
        minTextAdapt: true,
        builder: (context, _) => BlocBuilder<PreferencesBloc, PreferencesState>(
          builder: (context, state) => MaterialApp.router(
            title: title,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeModeOf(state.prefs.theme),
            locale: localeOf(state.prefs.language),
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
        ),
      );
}
