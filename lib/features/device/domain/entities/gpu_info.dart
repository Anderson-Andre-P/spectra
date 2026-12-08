import 'package:equatable/equatable.dart';

/// The graphics processor, from an offscreen GL context.
final class GpuInfo extends Equatable {
  const GpuInfo({
    this.renderer,
    this.vendor,
    this.glEsVersion,
    this.glExtensionCount,
    this.vulkanVersionInt,
    this.usagePercent,
    this.frequencyMhz,
    this.maxFrequencyMhz,
  });

  final String? renderer;
  final String? vendor;
  final String? glEsVersion;
  final int? glExtensionCount;

  /// Android's packed Vulkan version: `major << 22 | minor << 12 | patch`.
  final int? vulkanVersionInt;
  final double? usagePercent;
  final double? frequencyMhz;
  final double? maxFrequencyMhz;

  /// `1.3.128` from [vulkanVersionInt].
  String? get vulkanVersion {
    final v = vulkanVersionInt;
    if (v == null || v <= 0) return null;
    return '${v >> 22}.${(v >> 12) & 0x3ff}.${v & 0xfff}';
  }

  @override
  List<Object?> get props => [
    renderer,
    vendor,
    glEsVersion,
    glExtensionCount,
    vulkanVersionInt,
    usagePercent,
    frequencyMhz,
    maxFrequencyMhz,
  ];
}
