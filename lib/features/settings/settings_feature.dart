import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/platform/device_channel.dart';

import 'application/background_history_bloc.dart';
import 'data/app_info_repository_impl.dart';
import 'data/background_history_repository_impl.dart';
import 'data/preferences_repository_impl.dart';
import 'domain/repositories/app_info_repository.dart';
import 'domain/repositories/background_history_repository.dart';
import 'domain/repositories/preferences_repository.dart';
import 'domain/usecases/read_app_info.dart';
import 'domain/usecases/read_background_history.dart';
import 'domain/usecases/read_preferences.dart';
import 'domain/usecases/save_language.dart';
import 'domain/usecases/save_theme.dart';
import 'domain/usecases/set_background_history.dart';

/// Registers the settings feature. Needs the `SharedPreferences` instance
/// that `setupDependencies` registers first, and the `DeviceChannel` that
/// `registerDeviceFeature` registers (so it runs after the device feature).
void registerSettingsFeature(GetIt sl) {
  sl
    ..registerLazySingleton<PreferencesRepository>(
      () => PreferencesRepositoryImpl(sl<SharedPreferences>()),
    )
    ..registerLazySingleton<AppInfoRepository>(
      () => AppInfoRepositoryImpl(sl<DeviceChannel>()),
    )
    ..registerLazySingleton<BackgroundHistoryRepository>(
      () => BackgroundHistoryRepositoryImpl(sl<DeviceChannel>()),
    )
    ..registerFactory(() => ReadAppInfo(sl()))
    ..registerFactory(() => ReadBackgroundHistory(sl()))
    ..registerFactory(() => SetBackgroundHistory(sl()))
    ..registerFactory(() => BackgroundHistoryBloc(read: sl(), set: sl()))
    ..registerFactory(() => ReadPreferences(sl()))
    ..registerFactory(() => SaveTheme(sl()))
    ..registerFactory(() => SaveLanguage(sl()));
}
