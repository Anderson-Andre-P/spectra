import '../entities/battery_info.dart';
import '../entities/camera_info.dart';
import '../entities/capability_tests.dart';
import '../entities/cpu_info.dart';
import '../entities/device_info.dart';
import '../entities/display_info.dart';
import '../entities/gpu_info.dart';
import '../entities/installed_app.dart';
import '../entities/memory_info.dart';
import '../entities/network_info.dart';
import '../entities/sensors_info.dart';
import '../entities/storage_info.dart';
import '../entities/system_info.dart';
import '../entities/thermal_info.dart';
import '../entities/wireless_info.dart';

/// Reads what the phone reports about itself. Every method throws an
/// `AppException` (`UnavailableException` when the platform has no source);
/// the usecases turn that into a `Failure`.
abstract interface class DeviceRepository {
  Future<CpuInfo> cpu();
  Future<GpuInfo> gpu();
  Future<MemoryInfo> memory();
  Future<StorageInfo> storage();
  Future<BatteryInfo> battery();
  Future<DisplayInfo> display();
  Future<CameraInfo> camera();
  Future<ThermalInfo> thermal();
  Future<SensorsInfo> sensors();
  Future<DeviceInfo> device();
  Future<SystemInfo> system();
  Future<NetworkInfo> network();
  Future<WirelessInfo> wireless();
  Future<List<InstalledApp>> apps();
  Future<CapabilityTests> tests();

  /// Live sensor values, about twice a second.
  Stream<SensorReadings> watchSensors();
}
