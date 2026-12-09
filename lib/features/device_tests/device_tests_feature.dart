import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/test_capabilities_repository_impl.dart';
import 'data/test_results_repository_impl.dart';
import 'domain/repositories/test_capabilities_repository.dart';
import 'domain/repositories/test_results_repository.dart';
import 'domain/usecases/read_tests_overview.dart';
import 'domain/usecases/save_test_result.dart';
import 'domain/usecases/watch_test_results.dart';

/// Registers the device tests feature. Call it after `registerDeviceFeature`:
/// the capabilities repository reads the `DeviceChannel` it registers.
void registerDeviceTestsFeature(GetIt sl) {
  sl
    ..registerLazySingleton<TestResultsRepository>(
      () => TestResultsRepositoryImpl(sl<SharedPreferences>()),
    )
    ..registerLazySingleton<TestCapabilitiesRepository>(
      () => TestCapabilitiesRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => ReadTestsOverview(sl(), sl()))
    ..registerLazySingleton(() => SaveTestResult(sl()))
    ..registerLazySingleton(() => WatchTestResults(sl()));
}
