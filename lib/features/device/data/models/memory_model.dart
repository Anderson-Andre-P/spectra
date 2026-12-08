import '../../domain/entities/memory_info.dart';
import 'map_reader.dart';

/// Builds a [MemoryInfo] from the native `memory` section.
MemoryInfo memoryFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  return MemoryInfo(
    totalBytes: m.integer('totalBytes'),
    availableBytes: m.integer('availableBytes'),
    cachedBytes: m.integer('cachedBytes'),
    swapTotalBytes: m.integer('swapTotalBytes'),
    swapFreeBytes: m.integer('swapFreeBytes'),
    perAppLimitMb: m.integer('perAppLimitMb'),
    largeHeapMb: m.integer('largeHeapMb'),
    type: m.str('type'),
    speedMhz: m.integer('speedMhz'),
  );
}
