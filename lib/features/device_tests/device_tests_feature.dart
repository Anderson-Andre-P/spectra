import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/platform/hardware_test_channel.dart';
import 'application/test_session_bloc.dart';
import 'application/tests_list_bloc.dart';
import 'data/test_capabilities_repository_impl.dart';
import 'data/test_hardware_repository_impl.dart';
import 'data/test_results_repository_impl.dart';
import 'domain/entities/device_test.dart';
import 'domain/repositories/test_capabilities_repository.dart';
import 'domain/repositories/test_hardware_repository.dart';
import 'domain/repositories/test_results_repository.dart';
import 'domain/usecases/authenticate_fingerprint.dart';
import 'domain/usecases/play_recording.dart';
import 'domain/usecases/read_bluetooth.dart';
import 'domain/usecases/read_charging.dart';
import 'domain/usecases/read_tests_overview.dart';
import 'domain/usecases/record_audio.dart';
import 'domain/usecases/run_output.dart';
import 'domain/usecases/save_test_result.dart';
import 'domain/usecases/watch_headphones.dart';
import 'domain/usecases/watch_test_results.dart';
import 'domain/usecases/watch_test_sensors.dart';
import 'domain/usecases/watch_volume_keys.dart';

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
    ..registerLazySingleton(() => WatchTestResults(sl()))
    ..registerLazySingleton<HardwareTestChannel>(
      () => const PlatformHardwareTestChannel(),
    )
    ..registerLazySingleton<TestHardwareRepository>(
      () => TestHardwareRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => RunOutput(sl()))
    ..registerLazySingleton(() => RecordAudio(sl()))
    ..registerLazySingleton(() => PlayRecording(sl()))
    ..registerLazySingleton(() => DiscardRecording(sl()))
    ..registerLazySingleton(() => AuthenticateFingerprint(sl()))
    ..registerLazySingleton(() => WatchVolumeKeys(sl()))
    ..registerLazySingleton(() => WatchTestSensors(sl()))
    ..registerLazySingleton(() => ReadProximityRange(sl()))
    ..registerLazySingleton(() => ReadCharging(sl()))
    ..registerLazySingleton(() => WatchHeadphones(sl()))
    ..registerLazySingleton(() => ReadBluetooth(sl()))
    // One per place that shows it (the Sistema › Testes list, the Home
    // shortcut); each keeps itself current through the saved-results stream.
    ..registerFactory(() => TestsListBloc(sl(), sl()))
    // One per test screen: `sl<TestSessionBloc>(param1: [DeviceTest.x])`.
    ..registerFactoryParam<TestSessionBloc, List<DeviceTest>, void>(
      (tests, _) => TestSessionBloc(tests, sl(), sl()),
    );
}
