import 'package:equatable/equatable.dart';

import 'battery_info.dart';
import 'camera_info.dart';
import 'cpu_info.dart';
import 'device_info.dart';
import 'display_info.dart';
import 'gpu_info.dart';
import 'memory_info.dart';
import 'storage_info.dart';
import 'system_info.dart';
import 'thermal_info.dart';

/// The glance over every hardware part, for the home and the hardware list.
/// A part the phone cannot report is `null`.
final class DeviceOverview extends Equatable {
  const DeviceOverview({
    this.device,
    this.system,
    this.cpu,
    this.gpu,
    this.memory,
    this.storage,
    this.battery,
    this.display,
    this.camera,
    this.thermal,
  });

  final DeviceInfo? device;
  final SystemInfo? system;
  final CpuInfo? cpu;
  final GpuInfo? gpu;
  final MemoryInfo? memory;
  final StorageInfo? storage;
  final BatteryInfo? battery;
  final DisplayInfo? display;
  final CameraInfo? camera;
  final ThermalInfo? thermal;

  bool get isEmpty => [
    device,
    system,
    cpu,
    gpu,
    memory,
    storage,
    battery,
    display,
    camera,
    thermal,
  ].every((p) => p == null);

  @override
  List<Object?> get props => [
    device,
    system,
    cpu,
    gpu,
    memory,
    storage,
    battery,
    display,
    camera,
    thermal,
  ];
}
