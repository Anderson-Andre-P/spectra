import '../../domain/entities/storage_info.dart';
import 'map_reader.dart';

/// Builds a [StorageInfo] from the native `storage` section.
StorageInfo storageFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  return StorageInfo(
    totalBytes: m.integer('totalBytes'),
    freeBytes: m.integer('freeBytes'),
    fileSystem: m.str('fileSystem'),
    encryption: m.str('encryption'),
    hasSdCard: m.boolean('hasSdCard'),
    type: m.str('type'),
    sdTotalBytes: m.integer('sdTotalBytes'),
    sdFreeBytes: m.integer('sdFreeBytes'),
  );
}
