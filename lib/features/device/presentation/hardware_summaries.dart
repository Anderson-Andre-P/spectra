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

  static String? cpu(DeviceStrings s, DeviceOverview o) {
    final cpu = o.cpu;
    if (cpu == null) return null;
    final count =
        cpu.coreCount ?? (cpu.cores.isEmpty ? null : cpu.cores.length);
    final max = cpu.maxFrequencyKhz;
    return _join([
      cpu.chipset,
      count == null ? null : s.cores(count),
      max == null ? null : formatFrequencyKhz(max),
    ]);
  }

  static String? gpu(DeviceStrings s, DeviceOverview o) {
    final gpu = o.gpu;
    if (gpu == null) return null;
    final vk = gpu.vulkanVersion;
    return _join([
      DeviceFormat.gpuName(gpu.renderer),
      vk == null ? null : '${s.vulkan} $vk',
    ]);
  }

  static String? memory(DeviceStrings s, DeviceOverview o) {
    final m = o.memory;
    final total = m?.totalBytes;
    if (m == null || total == null) return null;
    final used = m.usedBytes;
    return _join([
      formatMarketedBytes(total),
      used == null ? null : '${formatBytes(used)} ${s.inUse.toLowerCase()}',
    ]);
  }

  static String? storage(DeviceStrings s, DeviceOverview o) {
    final st = o.storage;
    final total = st?.totalBytes;
    if (st == null || total == null) return null;
    final used = st.usedBytes;
    return _join([
      formatMarketedBytes(total),
      used == null ? null : '${formatBytes(used)} ${s.used.toLowerCase()}',
    ]);
  }

  static String? battery(DeviceStrings s, DeviceOverview o) {
    final b = o.battery;
    if (b == null) return null;
    final design = b.designCapacityMah;
    final health = b.healthPercent;
    return _join([
      b.levelPercent == null ? null : DeviceFormat.percent(b.levelPercent),
      design == null ? null : '${formatDecimal(design, digits: 0)} mAh',
      health == null
          ? null
          : '${s.health.toLowerCase()} ${DeviceFormat.percent(health)}',
    ]);
  }

  static String? display(DeviceStrings s, DeviceOverview o) {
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

  static String? camera(DeviceStrings s, DeviceOverview o) {
    final main = o.camera?.main;
    if (main == null) return null;
    return _join([CameraPage.lensSummary(s, main), main.maxVideo]);
  }

  static String? thermal(DeviceStrings s, DeviceOverview o) {
    final t = o.thermal;
    if (t == null) return null;
    final cpu = t.cpuTemperatureC;
    final status = t.status;
    return _join([
      cpu == null ? null : '${s.cpu} ${DeviceFormat.celsius(cpu)}',
      status == null ? null : ThermalPage.statusLabel(s, status),
    ]);
  }
}
