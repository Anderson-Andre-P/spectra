import 'package:equatable/equatable.dart';

/// Internal storage, in bytes.
final class StorageInfo extends Equatable {
  const StorageInfo({
    this.totalBytes,
    this.freeBytes,
    this.fileSystem,
    this.encryption,
    this.hasSdCard,
    this.type,
    this.sdTotalBytes,
    this.sdFreeBytes,
  });

  final int? totalBytes;
  final int? freeBytes;
  final String? fileSystem;
  final String? encryption;
  final bool? hasSdCard;
  final String? type;
  final int? sdTotalBytes;
  final int? sdFreeBytes;

  int? get usedBytes {
    final (total, free) = (totalBytes, freeBytes);
    return total == null || free == null ? null : total - free;
  }

  double? get usedRatio {
    final (used, total) = (usedBytes, totalBytes);
    return used == null || total == null || total <= 0
        ? null
        : (used / total).clamp(0, 1).toDouble();
  }

  int? get sdUsedBytes {
    final (total, free) = (sdTotalBytes, sdFreeBytes);
    return total == null || free == null ? null : total - free;
  }

  double? get sdUsedRatio {
    final (used, total) = (sdUsedBytes, sdTotalBytes);
    return used == null || total == null || total <= 0
        ? null
        : (used / total).clamp(0, 1).toDouble();
  }

  @override
  List<Object?> get props => [
    totalBytes,
    freeBytes,
    fileSystem,
    encryption,
    hasSdCard,
    type,
    sdTotalBytes,
    sdFreeBytes,
  ];
}
