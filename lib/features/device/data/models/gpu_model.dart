import '../../domain/entities/gpu_info.dart';
import 'map_reader.dart';

/// Builds a [GpuInfo] from the native `gpu` section.
GpuInfo gpuFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  return GpuInfo(
    renderer: m.str('renderer'),
    vendor: m.str('vendor'),
    glEsVersion: m.str('glEsVersion'),
    glExtensionCount: m.integer('glExtensionCount'),
    vulkanVersionInt: m.integer('vulkanVersionInt'),
    usagePercent: m.decimal('usagePercent'),
    frequencyMhz: m.decimal('frequencyMhz'),
    maxFrequencyMhz: m.decimal('maxFrequencyMhz'),
  );
}
