import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/preferences_repository_impl.dart';
import 'domain/repositories/preferences_repository.dart';
import 'domain/usecases/read_preferences.dart';
import 'domain/usecases/save_language.dart';
import 'domain/usecases/save_theme.dart';

/// Registers the settings feature. Needs the `SharedPreferences` instance
/// that `setupDependencies` registers first.
void registerSettingsFeature(GetIt sl) {
  sl
    ..registerLazySingleton<PreferencesRepository>(
      () => PreferencesRepositoryImpl(sl<SharedPreferences>()),
    )
    ..registerFactory(() => ReadPreferences(sl()))
    ..registerFactory(() => SaveTheme(sl()))
    ..registerFactory(() => SaveLanguage(sl()));
}
