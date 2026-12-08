import 'package:equatable/equatable.dart';

/// RAM and swap, in bytes.
final class MemoryInfo extends Equatable {
  const MemoryInfo({
    this.totalBytes,
    this.availableBytes,
    this.cachedBytes,
    this.swapTotalBytes,
    this.swapFreeBytes,
    this.perAppLimitMb,
    this.largeHeapMb,
    this.type,
    this.speedMhz,
  });

  final int? totalBytes;
  final int? availableBytes;
  final int? cachedBytes;
  final int? swapTotalBytes;
  final int? swapFreeBytes;
  final int? perAppLimitMb;
  final int? largeHeapMb;
  final String? type;
  final int? speedMhz;

  int? get usedBytes {
    final (total, free) = (totalBytes, availableBytes);
    return total == null || free == null ? null : total - free;
  }

  /// Used RAM, 0 to 1.
  double? get usedRatio {
    final (used, total) = (usedBytes, totalBytes);
    return used == null || total == null || total <= 0
        ? null
        : (used / total).clamp(0, 1).toDouble();
  }

  int? get swapUsedBytes {
    final (total, free) = (swapTotalBytes, swapFreeBytes);
    return total == null || free == null ? null : total - free;
  }

  double? get swapUsedRatio {
    final (used, total) = (swapUsedBytes, swapTotalBytes);
    return used == null || total == null || total <= 0
        ? null
        : (used / total).clamp(0, 1).toDouble();
  }

  @override
  List<Object?> get props => [
    totalBytes,
    availableBytes,
    cachedBytes,
    swapTotalBytes,
    swapFreeBytes,
    perAppLimitMb,
    largeHeapMb,
    type,
    speedMhz,
  ];
}
