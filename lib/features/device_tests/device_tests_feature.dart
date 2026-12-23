import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/platform/hardware_test_channel.dart';
import '../../core/platform/signal_test_channel.dart';
import 'application/camera_test_bloc.dart';
import 'application/compass_bloc.dart';
import 'application/gps_bloc.dart';
import 'application/gyroscope_bloc.dart';
import 'application/haptics_bloc.dart';
import 'application/orientation_bloc.dart';
import 'application/power_button_bloc.dart';
import 'application/signal_access.dart';
import 'application/sim_signal_bloc.dart';
import 'application/bluetooth_scan_bloc.dart';
import 'application/wifi_scan_bloc.dart';
import 'data/test_actions_repository_impl.dart';
import 'data/test_motion_repository_impl.dart';
import 'data/test_signals_repository_impl.dart';
import 'domain/entities/action_outcomes.dart';
import 'domain/entities/test_access.dart';
import 'domain/repositories/test_actions_repository.dart';
import 'domain/repositories/test_motion_repository.dart';
import 'domain/repositories/test_signals_repository.dart';
import 'domain/usecases/scan_wifi.dart';
import 'domain/usecases/test_access_usecases.dart';
import 'domain/usecases/test_actions_usecases.dart';
import 'domain/usecases/watch_motion.dart';
import 'domain/usecases/watch_signals.dart';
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
    ..registerLazySingleton<SignalTestChannel>(
      () => const PlatformSignalTestChannel(),
    )
    ..registerLazySingleton(() => const TestPermissionGateway())
    ..registerLazySingleton<TestSignalsRepository>(
      () => TestSignalsRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<TestMotionRepository>(
      () => TestMotionRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<TestActionsRepository>(
      () => TestActionsRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => CheckTestAccess(sl()))
    ..registerLazySingleton(() => RequestTestAccess(sl()))
    ..registerLazySingleton(() => OpenTestSettings(sl()))
    ..registerLazySingleton(() => ScanWifi(sl()))
    ..registerLazySingleton(() => WatchGps(sl()))
    ..registerLazySingleton(() => WatchBluetoothScan(sl()))
    ..registerLazySingleton(() => WatchSimSignals(sl()))
    ..registerLazySingleton(() => WatchCompass(sl()))
    ..registerLazySingleton(() => WatchGyroscope(sl()))
    ..registerLazySingleton(() => WatchOrientation(sl()))
    ..registerLazySingleton(() => WatchPowerButton(sl()))
    ..registerLazySingleton(() => CaptureCamera(sl()))
    ..registerLazySingleton(() => PlayHaptic(sl()))
    // One per test screen: Wi-Fi and GPS need the location permission, the
    // SIM signal the phone permission.
    ..registerFactory(
      () => WifiScanBloc(_gate(sl, TestPermission.location), sl()),
    )
    ..registerFactory(() => GpsBloc(_gate(sl, TestPermission.location), sl()))
    ..registerFactory(
      () => BluetoothScanBloc(_gate(sl, TestPermission.nearbyDevices), sl()),
    )
    ..registerFactory(
      () => SimSignalBloc(_gate(sl, TestPermission.phone), sl()),
    )
    ..registerFactory(() => CompassBloc(sl()))
    ..registerFactory(() => GyroscopeBloc(sl()))
    ..registerFactory(() => OrientationBloc(sl()))
    ..registerFactory(() => PowerButtonBloc(sl()))
    ..registerFactory(() => HapticsBloc(sl()))
    // `sl<CameraTestBloc>(param1: CameraFacing.front)`.
    ..registerFactoryParam<CameraTestBloc, CameraFacing, void>(
      (facing, _) => CameraTestBloc(facing, sl()),
    )
    // One per place that shows it (the Sistema › Testes list, the Home
    // shortcut); each keeps itself current through the saved-results stream.
    ..registerFactory(() => TestsListBloc(sl(), sl()))
    // One per test screen: `sl<TestSessionBloc>(param1: [DeviceTest.x])`.
    ..registerFactoryParam<TestSessionBloc, List<DeviceTest>, void>(
      (tests, _) => TestSessionBloc(tests, sl(), sl()),
    );
}

SignalAccessGate _gate(GetIt sl, TestPermission permission) =>
    SignalAccessGate(permission, sl(), sl(), sl());
