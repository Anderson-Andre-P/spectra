import '../../../core/utils/units.dart';
import '../domain/entities/device_overview.dart';
import 'device_format.dart';
import 'device_strings.dart';
import 'pages/camera_page.dart';
import 'pages/thermal_page.dart';

/// The one-line summary under each hardware part in the list, `null` when
/// the phone does not report the part.
abstract final class HardwareSummaries {
  static String _join(Iterable<String?> parts) =>
      parts.whereType<String>().join(' · ');

  static String? cpu(DeviceOverview o) {
    final cpu = o.cpu;
    if (cpu == null) return null;
    final count =
        cpu.coreCount ?? (cpu.cores.isEmpty ? null : cpu.cores.length);
    final max = cpu.maxFrequencyKhz;
    return _join([
      cpu.chipset,
      count == null ? null : DeviceStrings.cores(count),
      max == null ? null : formatFrequencyKhz(max),
    ]);
  }

  static String? gpu(DeviceOverview o) {
    final gpu = o.gpu;
    if (gpu == null) return null;
    final vk = gpu.vulkanVersion;
    return _join([
      gpu.renderer,
      vk == null ? null : '${DeviceStrings.vulkan} $vk',
    ]);
  }

  static String? memory(DeviceOverview o) {
    final m = o.memory;
    final total = m?.totalBytes;
    if (m == null || total == null) return null;
    final used = m.usedBytes;
    return _join([
      formatMarketedBytes(total),
      used == null
          ? null
          : '${formatBytes(used)} ${DeviceStrings.inUse.toLowerCase()}',
    ]);
  }

  static String? storage(DeviceOverview o) {
    final s = o.storage;
    final total = s?.totalBytes;
    if (s == null || total == null) return null;
    final used = s.usedBytes;
    return _join([
      formatMarketedBytes(total),
      used == null
          ? null
          : '${formatBytes(used)} ${DeviceStrings.used.toLowerCase()}',
    ]);
  }

  static String? battery(DeviceOverview o) {
    final b = o.battery;
    if (b == null) return null;
    final design = b.designCapacityMah;
    final health = b.healthPercent;
    return _join([
      b.levelPercent == null ? null : DeviceFormat.percent(b.levelPercent),
      design == null ? null : '${formatDecimal(design, digits: 0)} mAh',
      health == null
          ? null
          : '${DeviceStrings.health.toLowerCase()} ${DeviceFormat.percent(health)}',
    ]);
  }

  static String? display(DeviceOverview o) {
    final d = o.display;
    if (d == null) return null;
    final inches = d.diagonalInches;
    final (w, h) = (d.widthPx, d.heightPx);
    final rate = d.refreshRateHz;
    return _join([
      inches == null ? null : '${formatDecimal(inches)}"',
      rate == null ? null : '${formatDecimal(rate, digits: 0)} Hz',
      w == null || h == null ? null : '$w × $h',
    ]);
  }

  static String? camera(DeviceOverview o) {
    final main = o.camera?.main;
    if (main == null) return null;
    return _join([CameraPage.lensSummary(main), main.maxVideo]);
  }

  static String? thermal(DeviceOverview o) {
    final t = o.thermal;
    if (t == null) return null;
    final cpu = t.cpuTemperatureC;
    final status = t.status;
    return _join([
      cpu == null ? null : '${DeviceStrings.cpu} ${DeviceFormat.celsius(cpu)}',
      status == null ? null : ThermalPage.statusLabel(status),
    ]);
  }
}
