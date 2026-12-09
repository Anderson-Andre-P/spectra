import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:spectra/features/device/domain/entities/battery_info.dart';
import 'package:spectra/features/device/domain/entities/camera_info.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';
import 'package:spectra/features/device/domain/entities/device_overview.dart';
import 'package:spectra/features/device/domain/entities/display_info.dart';
import 'package:spectra/features/device/domain/entities/gpu_info.dart';
import 'package:spectra/features/device/domain/entities/memory_info.dart';
import 'package:spectra/features/device/domain/entities/storage_info.dart';
import 'package:spectra/features/device/domain/entities/thermal_info.dart';
import 'package:spectra/features/device/presentation/hardware_summaries.dart';

void main() {
  setUp(() => Intl.defaultLocale = 'pt_BR');
  tearDown(() => Intl.defaultLocale = null);

  const overview = DeviceOverview(
    cpu: CpuInfo(
      chipset: 'Tensor G3',
      coreCount: 9,
      cores: [CpuCore(index: 0, maxKhz: 2910000)],
    ),
    gpu: GpuInfo(
      renderer: 'Mali-G715',
      vulkanVersionInt: (1 << 22) | (3 << 12),
    ),
    memory: MemoryInfo(totalBytes: 11200000000, availableBytes: 6000000000),
    storage: StorageInfo(totalBytes: 240000000000, freeBytes: 100000000000),
    battery: BatteryInfo(
      levelPercent: 82,
      designCapacityMah: 5050,
      chargeFullUah: 4747000,
    ),
    display: DisplayInfo(
      widthPx: 1344,
      heightPx: 2992,
      xdpi: 489,
      ydpi: 489,
      refreshRateHz: 120,
    ),
    camera: CameraInfo(
      cameras: [
        CameraLens(
          id: '0',
          facing: 'back',
          megapixels: 50,
          aperture: 1.68,
          maxVideo: '8K',
        ),
      ],
    ),
    thermal: ThermalInfo(
      status: 'none',
      zones: [ThermalZone(name: 'cpu', temperatureC: 41)],
    ),
  );

  test('summarises every part on one line', () {
    expect(HardwareSummaries.cpu(overview), 'Tensor G3 · 9 núcleos · 2,91 GHz');
    expect(HardwareSummaries.gpu(overview), 'Mali-G715 · Vulkan 1.3.0');
    expect(HardwareSummaries.memory(overview), '12 GB · 5,2 GB em uso');
    expect(HardwareSummaries.storage(overview), '256 GB · 140 GB usado');
    expect(HardwareSummaries.battery(overview), '82% · 5.050 mAh · saúde 94%');
    expect(HardwareSummaries.display(overview), '6,7" · 120 Hz · 1344 × 2992');
    expect(HardwareSummaries.camera(overview), '50 MP · f/1,68 · 8K');
    expect(HardwareSummaries.thermal(overview), 'CPU 41 °C · Normal');
  });

  test('a part the phone does not report has no summary', () {
    const empty = DeviceOverview();
    expect(HardwareSummaries.cpu(empty), isNull);
    expect(HardwareSummaries.gpu(empty), isNull);
    expect(HardwareSummaries.memory(empty), isNull);
    expect(HardwareSummaries.storage(empty), isNull);
    expect(HardwareSummaries.battery(empty), isNull);
    expect(HardwareSummaries.display(empty), isNull);
    expect(HardwareSummaries.camera(empty), isNull);
    expect(HardwareSummaries.thermal(empty), isNull);
  });
}
