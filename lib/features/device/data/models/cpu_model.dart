import '../../domain/entities/cpu_info.dart';
import 'map_reader.dart';

/// Builds a [CpuInfo] from the native `cpu` section.
CpuInfo cpuFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  return CpuInfo(
    chipset: m.str('chipset'),
    abis: m.strings('abis'),
    is64Bit: m.boolean('is64Bit'),
    governor: m.str('governor'),
    coreCount: m.integer('coreCount'),
    usagePercent: m.decimal('usagePercent'),
    usageSource: switch (m.str('usageSource')) {
      'stat' => CpuUsageSource.stat,
      'frequency' => CpuUsageSource.frequency,
      _ => null,
    },
    cores: [
      for (final c in m.maps('cores'))
        CpuCore(
          index: c.integer('index') ?? 0,
          online: c.boolean('online'),
          minKhz: c.integer('minKhz'),
          maxKhz: c.integer('maxKhz'),
          curKhz: c.integer('curKhz'),
          governor: c.str('governor'),
          part: c.str('part'),
        ),
    ],
  );
}
