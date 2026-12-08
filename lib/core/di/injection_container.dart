import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/env_config.dart';
import '../logging/app_logger.dart';
import '../logging/debug_app_logger.dart';
import '../storage/prefs/preferences_storage.dart';
import '../theme/mode/theme_mode_bloc.dart';

/// The service locator. Only the composition root (this file, `lib/app` and
/// `main.dart`) reads it; widgets get blocs through `BlocProvider`.
final GetIt sl = GetIt.instance;

/// Registers core services, then each feature (`register<Feature>Feature`).
/// The only place in `core/` allowed to import `features/`.
Future<void> setupDependencies(EnvConfig config) async {
  final prefs = await SharedPreferences.getInstance();

  sl
    ..registerSingleton<EnvConfig>(config)
    ..registerSingleton<AppLogger>(const DebugAppLogger())
    ..registerSingleton<PreferencesStorage>(SharedPreferencesStorage(prefs))
    ..registerLazySingleton(() => ThemeModeBloc(sl()));
}
