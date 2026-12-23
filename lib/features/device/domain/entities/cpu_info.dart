import 'package:equatable/equatable.dart';

/// One processor core as the kernel reports it. Frequencies are in kHz.
final class CpuCore extends Equatable {
  const CpuCore({
    required this.index,
    this.online,
    this.minKhz,
    this.maxKhz,
    this.curKhz,
    this.governor,
    this.part,
  });

  final int index;
  final bool? online;
  final int? minKhz;
  final int? maxKhz;
  final int? curKhz;
  final String? governor;

  /// The `CPU part` code from `/proc/cpuinfo`, hex ("0xd4e").
  final String? part;

  /// Current speed against the core's maximum, 0 to 1.
  double? get load {
    final (cur, max) = (curKhz, maxKhz);
    return cur == null || max == null || max <= 0
        ? null
        : (cur / max).clamp(0, 1).toDouble();
  }

  @override
  List<Object?> get props => [
    index,
    online,
    minKhz,
    maxKhz,
    curKhz,
    governor,
    part,
  ];
}

/// Where [CpuInfo.usagePercent] comes from.
enum CpuUsageSource {
  /// Measured from `/proc/stat` (old Android).
  stat,

  /// Estimated from the cores' current speed against their range (Android
  /// 8+ denies `/proc/stat` to apps): a load, not a measured use.
  frequency,

  /// Only this app's own CPU time over the cores' capacity (neither `/proc/stat`
  /// nor the cores' speed is readable, as on emulators): not the system's use.
  process,
}

/// The processor: chipset, cores and load.
final class CpuInfo extends Equatable {
  const CpuInfo({
    this.chipset,
    this.abis = const [],
    this.is64Bit,
    this.governor,
    this.cores = const [],
    this.coreCount,
    this.usagePercent,
    this.usageSource,
  });

  final String? chipset;
  final List<String> abis;
  final bool? is64Bit;
  final String? governor;
  final List<CpuCore> cores;
  final int? coreCount;

  /// Measured or estimated by the platform (see [usageSource]); `null` when
  /// it gives neither. Dart never estimates it from the cores.
  final double? usagePercent;

  /// How [usagePercent] was read; `null` when the platform gives neither.
  final CpuUsageSource? usageSource;

  int? get maxFrequencyKhz => _extreme((a, b) => a > b, (c) => c.maxKhz);
  int? get minFrequencyKhz => _extreme((a, b) => a < b, (c) => c.minKhz);

  /// The fastest current clock among the cores.
  int? get currentFrequencyKhz => _extreme((a, b) => a > b, (c) => c.curKhz);

  /// The cores grouped by their top speed, fastest group first (the
  /// clusters of a big.LITTLE chip).
  List<List<CpuCore>> get coreGroups {
    final byMax = <int, List<CpuCore>>{};
    for (final c in cores) {
      byMax.putIfAbsent(c.maxKhz ?? 0, () => []).add(c);
    }
    final keys = byMax.keys.toList()..sort((a, b) => b.compareTo(a));
    return [for (final k in keys) byMax[k]!];
  }

  /// How fast the online cores of the [group]-th of [coreGroups] run
  /// against their top speed, in percent; `null` when there is no such
  /// group or no core gave its speed.
  double? groupLoadPercent(int group) {
    final groups = coreGroups;
    if (group >= groups.length) return null;
    final loads = [
      for (final c in groups[group])
        if (c.online != false) ?c.load,
    ];
    return loads.isEmpty
        ? null
        : loads.reduce((a, b) => a + b) / loads.length * 100;
  }

  int? _extreme(bool Function(int, int) better, int? Function(CpuCore) pick) {
    int? best;
    for (final core in cores) {
      final v = pick(core);
      if (v != null && (best == null || better(v, best))) best = v;
    }
    return best;
  }

  @override
  List<Object?> get props => [
    chipset,
    abis,
    is64Bit,
    governor,
    cores,
    coreCount,
    usagePercent,
    usageSource,
  ];
}
