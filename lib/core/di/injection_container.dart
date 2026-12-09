import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/device/device_feature.dart';
import '../../features/device_tests/device_tests_feature.dart';
import '../../features/settings/settings_feature.dart';
import '../platform/external_links.dart';

/// The service locator. Only the composition root (this file, `lib/app` and
/// `main.dart`) reads it; widgets get blocs through `BlocProvider`.
final GetIt sl = GetIt.instance;

/// Registers [prefs] (already loaded, so reads are synchronous), then each feature (`register<Feature>Feature`).
/// The only place in `core/` allowed to import `features/`.
void setupDependencies(SharedPreferences prefs) {
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerLazySingleton<ExternalLinks>(UrlLauncherLinks.new);
  registerDeviceFeature(sl);
  // After the device feature: device tests read the DeviceChannel it registers.
  registerDeviceTestsFeature(sl);
  // After the device feature: settings data reads the DeviceChannel it registers.
  registerSettingsFeature(sl);
}
