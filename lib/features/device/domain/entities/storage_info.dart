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
  });

  final int? totalBytes;
  final int? freeBytes;
  final String? fileSystem;
  final String? encryption;
  final bool? hasSdCard;
  final String? type;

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

  @override
  List<Object?> get props => [
    totalBytes,
    freeBytes,
    fileSystem,
    encryption,
    hasSdCard,
    type,
  ];
}
