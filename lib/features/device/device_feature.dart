import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/platform/device_channel.dart';
import '../../core/usecase/usecase.dart';
import 'application/dashboard_bloc.dart';
import 'application/permission_bloc.dart';
import 'application/section_bloc.dart';
import 'application/sensors_bloc.dart';
import 'application/tab_bloc.dart';
import 'data/dashboard_prefs_repository_impl.dart';
import 'data/device_repository_impl.dart';
import 'data/history_repository_impl.dart';
import 'data/permission_gateway.dart';
import 'data/permission_repository_impl.dart';
import 'domain/entities/battery_info.dart';
import 'domain/entities/camera_info.dart';
import 'domain/entities/cpu_info.dart';
import 'domain/entities/device_info.dart';
import 'domain/entities/device_overview.dart';
import 'domain/entities/display_info.dart';
import 'domain/entities/gpu_info.dart';
import 'domain/entities/installed_app.dart';
import 'domain/entities/memory_info.dart';
import 'domain/entities/network_info.dart';
import 'domain/entities/sensors_info.dart';
import 'domain/entities/storage_info.dart';
import 'domain/entities/system_info.dart';
import 'domain/entities/thermal_info.dart';
import 'domain/entities/wireless_info.dart';
import 'domain/repositories/dashboard_prefs_repository.dart';
import 'domain/repositories/device_repository.dart';
import 'domain/repositories/history_repository.dart';
import 'domain/entities/app_permission.dart';
import 'domain/repositories/permission_repository.dart';
import 'domain/usecases/check_permission.dart';
import 'domain/usecases/decline_permission.dart';
import 'domain/usecases/open_permission_settings.dart';
import 'domain/usecases/read_dashboard_period.dart';
import 'domain/usecases/read_history.dart';
import 'domain/usecases/read_overview.dart';
import 'domain/usecases/read_section.dart';
import 'domain/usecases/request_permission.dart';
import 'domain/usecases/save_dashboard_period.dart';
import 'domain/usecases/start_history.dart';
import 'domain/usecases/watch_sensors.dart';

/// How often each live section is read while its screen is seen.
const _fast = Duration(seconds: 2);
const _slow = Duration(seconds: 5);
const _rare = Duration(seconds: 30);

/// Points kept for a chart: 30 reads of 2 s are one minute; the thermal
/// chart reads every 5 s and keeps ten minutes.
const _minute = 30;

/// Readings the battery keeps: its current, every few seconds.
const _batteryPoints = 48;

/// Clusters of cores whose load the CPU screen plots.
const _maxClusters = 3;
const _tenMinutes = 120;

void registerDeviceFeature(GetIt sl) {
  sl
    ..registerLazySingleton<DeviceChannel>(PlatformDeviceChannel.new)
    ..registerLazySingleton<DeviceRepository>(() => DeviceRepositoryImpl(sl()))
    ..registerLazySingleton(() => ReadOverview(sl()))
    ..registerLazySingleton(() => WatchSensors(sl()))
    ..registerLazySingleton<HistoryRepository>(
      () => HistoryRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => ReadHistory(sl()))
    ..registerLazySingleton(() => StartHistory(sl()))
    ..registerLazySingleton<DashboardPrefsRepository>(
      () => DashboardPrefsRepositoryImpl(sl<SharedPreferences>()),
    )
    ..registerLazySingleton(() => ReadDashboardPeriod(sl()))
    ..registerLazySingleton(() => SaveDashboardPeriod(sl()))
    ..registerLazySingleton(PermissionGateway.new)
    ..registerLazySingleton<PermissionRepository>(
      () => PermissionRepositoryImpl(sl(), sl<SharedPreferences>(), sl()),
    )
    ..registerLazySingleton(() => CheckPermission(sl()))
    ..registerLazySingleton(() => RequestPermission(sl()))
    ..registerLazySingleton(() => DeclinePermission(sl()))
    ..registerLazySingleton(() => OpenPermissionSettings(sl()));

  _live<DeviceOverview>(
    sl,
    (_) => sl<ReadOverview>(),
    interval: _fast,
    // The GPU's load, for the hardware list's mini chart.
    sample: (o) => o.gpu?.usagePercent,
  );
  _live<CpuInfo>(
    sl,
    (r) => ReadSection(r.cpu),
    interval: _fast,
    sample: (c) => c.usagePercent,
    // The load of each cluster, fastest first.
    lanes: [
      for (var i = 0; i < _maxClusters; i++) (c) => c.groupLoadPercent(i),
    ],
    limit: _minute,
  );
  _live<GpuInfo>(
    sl,
    (r) => ReadSection(r.gpu),
    interval: _fast,
    sample: (g) => g.usagePercent,
    lanes: [(g) => g.frequencyMhz],
    limit: _minute,
  );
  _live<MemoryInfo>(
    sl,
    (r) => ReadSection(r.memory),
    interval: _fast,
    sample: (m) => switch (m.usedRatio) {
      final r? => r * 100,
      null => null,
    },
    limit: _minute,
  );
  _live<StorageInfo>(sl, (r) => ReadSection(r.storage));
  _live<BatteryInfo>(
    sl,
    (r) => ReadSection(r.battery),
    interval: _slow,
    sample: (b) => b.levelPercent,
    // The current in mA (negative: discharging), for the charge bars.
    lanes: [
      (b) => switch (b.currentUa) {
        final ua? => ua / 1000,
        null => null,
      },
    ],
    limit: _batteryPoints,
  );
  _live<DisplayInfo>(sl, (r) => ReadSection(r.display));
  _live<CameraInfo>(sl, (r) => ReadSection(r.camera));
  _live<ThermalInfo>(
    sl,
    (r) => ReadSection(r.thermal),
    interval: _slow,
    sample: (t) => t.cpuTemperatureC,
    limit: _tenMinutes,
  );
  _live<DeviceInfo>(sl, (r) => ReadSection(r.device));
  _live<SystemInfo>(sl, (r) => ReadSection(r.system), interval: _rare);
  _live<NetworkInfo>(
    sl,
    (r) => ReadSection(r.network),
    interval: _slow,
    // The Wi-Fi signal in dBm, for the plot of the network tab.
    sample: (n) => n.wifi?.rssiDbm?.toDouble(),
  );
  _live<WirelessInfo>(sl, (r) => ReadSection(r.wireless), interval: _rare);
  _live<List<InstalledApp>>(sl, (r) => ReadSection(r.apps));

  sl
    ..registerFactory(
      () => SensorsBloc(
        ReadSection<SensorsInfo>(sl<DeviceRepository>().sensors),
        sl(),
      ),
    )
    ..registerFactory(TabBloc.new)
    ..registerFactory(
      () => DashboardBloc(
        readPeriod: sl(),
        savePeriod: sl(),
        startHistory: sl(),
        readHistory: sl(),
      ),
    )
    ..registerFactory(
      () => PermissionBloc(
        sl<CheckPermission>(),
        sl<RequestPermission>(),
        sl<DeclinePermission>(),
        sl<OpenPermissionSettings>(),
      ),
    )
    // The dashboard asks only for notifications (the history service's).
    ..registerFactory(
      () => PermissionBloc(
        sl<CheckPermission>(),
        sl<RequestPermission>(),
        sl<DeclinePermission>(),
        sl<OpenPermissionSettings>(),
        permissions: const [AppPermission.notification],
      ),
      instanceName: dashboardPermissions,
    )
    // The microphone test asks only for the microphone.
    ..registerFactory(
      () => PermissionBloc(
        sl<CheckPermission>(),
        sl<RequestPermission>(),
        sl<DeclinePermission>(),
        sl<OpenPermissionSettings>(),
        permissions: const [AppPermission.microphone],
      ),
      instanceName: microphonePermissions,
    )
    // The sensors tab asks only for the activity (the step counter's).
    ..registerFactory(
      () => PermissionBloc(
        sl<CheckPermission>(),
        sl<RequestPermission>(),
        sl<DeclinePermission>(),
        sl<OpenPermissionSettings>(),
        permissions: const [AppPermission.activity],
      ),
      instanceName: activityPermissions,
    );
}

/// Registration name of the notification-only [PermissionBloc].
const dashboardPermissions = 'dashboardPermissions';

/// Registration name of the microphone-only [PermissionBloc].
const microphonePermissions = 'microphone';

/// Registration name of the activity-only [PermissionBloc].
const activityPermissions = 'activity';

/// Registers a factory of [SectionBloc<T>]: the usecase is built from the
/// repository, so each screen gets its own bloc over the shared channel.
void _live<T>(
  GetIt sl,
  UseCase<T, NoParams> Function(DeviceRepository repository) usecase, {
  Duration? interval,
  double? Function(T data)? sample,
  List<double? Function(T data)> lanes = const [],
  int limit = _minute,
}) => sl.registerFactory(
  () => SectionBloc<T>(
    usecase(sl()),
    interval: interval,
    sample: sample,
    lanes: lanes,
    historyLimit: limit,
  ),
);
