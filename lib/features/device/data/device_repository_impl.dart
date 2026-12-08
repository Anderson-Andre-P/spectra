import '../../../core/platform/device_channel.dart';
import '../domain/entities/battery_info.dart';
import '../domain/entities/camera_info.dart';
import '../domain/entities/capability_tests.dart';
import '../domain/entities/cpu_info.dart';
import '../domain/entities/device_info.dart';
import '../domain/entities/display_info.dart';
import '../domain/entities/gpu_info.dart';
import '../domain/entities/installed_app.dart';
import '../domain/entities/memory_info.dart';
import '../domain/entities/network_info.dart';
import '../domain/entities/sensors_info.dart';
import '../domain/entities/storage_info.dart';
import '../domain/entities/system_info.dart';
import '../domain/entities/thermal_info.dart';
import '../domain/entities/wireless_info.dart';
import '../domain/repositories/device_repository.dart';
import 'models/apps_model.dart';
import 'models/battery_model.dart';
import 'models/camera_model.dart';
import 'models/cpu_model.dart';
import 'models/device_model.dart';
import 'models/display_model.dart';
import 'models/gpu_model.dart';
import 'models/memory_model.dart';
import 'models/network_model.dart';
import 'models/sensors_model.dart';
import 'models/storage_model.dart';
import 'models/tests_model.dart';
import 'models/thermal_model.dart';
import 'models/wireless_model.dart';

/// [DeviceRepository] over the native [DeviceChannel].
final class DeviceRepositoryImpl implements DeviceRepository {
  const DeviceRepositoryImpl(this._channel);

  final DeviceChannel _channel;

  Future<T> _read<T>(String section, T Function(Map<String, Object?>) parse) =>
      _channel.read(section).then(parse);

  @override
  Future<CpuInfo> cpu() => _read('cpu', cpuFromMap);

  @override
  Future<GpuInfo> gpu() => _read('gpu', gpuFromMap);

  @override
  Future<MemoryInfo> memory() => _read('memory', memoryFromMap);

  @override
  Future<StorageInfo> storage() => _read('storage', storageFromMap);

  @override
  Future<BatteryInfo> battery() => _read('battery', batteryFromMap);

  @override
  Future<DisplayInfo> display() => _read('display', displayFromMap);

  @override
  Future<CameraInfo> camera() => _read('camera', cameraFromMap);

  @override
  Future<ThermalInfo> thermal() => _read('thermal', thermalFromMap);

  @override
  Future<SensorsInfo> sensors() => _read('sensors', sensorsFromMap);

  @override
  Future<DeviceInfo> device() => _read('device', deviceFromMap);

  @override
  Future<SystemInfo> system() => _read('system', systemFromMap);

  @override
  Future<NetworkInfo> network() => _read('network', networkFromMap);

  @override
  Future<WirelessInfo> wireless() => _read('wireless', wirelessFromMap);

  @override
  Future<List<InstalledApp>> apps() => _read('apps', appsFromMap);

  @override
  Future<CapabilityTests> tests() => _read('tests', testsFromMap);

  @override
  Stream<SensorReadings> watchSensors() =>
      _channel.sensors().map(readingsFromMap);
}
