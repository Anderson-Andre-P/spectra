import 'package:get_it/get_it.dart';

import '../../features/device/device_feature.dart';
import '../logging/app_logger.dart';
import '../logging/debug_app_logger.dart';

/// The service locator. Only the composition root (this file, `lib/app` and
/// `main.dart`) reads it; widgets get blocs through `BlocProvider`.
final GetIt sl = GetIt.instance;

/// Registers core services, then each feature (`register<Feature>Feature`).
/// The only place in `core/` allowed to import `features/`.
void setupDependencies() {
  sl.registerSingleton<AppLogger>(const DebugAppLogger());

  registerDeviceFeature(sl);
}
