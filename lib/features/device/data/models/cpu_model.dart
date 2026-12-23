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
      'process' => CpuUsageSource.process,
      _ => null,
    },
    cores: [for (final c in m.maps('cores')) _core(c)],
  );
}

/// A top clock below this is not a real CPU limit: emulators report 1-2 kHz.
const _minPlausibleMaxKhz = 100000;

CpuCore _core(MapReader c) {
  final max = c.integer('maxKhz');
  // The clocks of a core with a bogus limit mean nothing: leave them out
  // instead of showing "0 MHz" and a made-up load.
  final bogus = max != null && max < _minPlausibleMaxKhz;
  return CpuCore(
    index: c.integer('index') ?? 0,
    online: c.boolean('online'),
    minKhz: bogus ? null : c.integer('minKhz'),
    maxKhz: bogus ? null : max,
    curKhz: bogus ? null : c.integer('curKhz'),
    governor: c.str('governor'),
    part: c.str('part'),
  );
}
