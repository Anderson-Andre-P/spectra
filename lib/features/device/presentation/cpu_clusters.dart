import '../../../core/theme/app_colors.dart';
import '../domain/entities/cpu_info.dart';
import 'device_strings.dart';

/// Which tier of the chip a group of cores is.
enum CpuClusterKind {
  prime(AppAccent.violet),
  performance(AppAccent.blue),
  efficiency(AppAccent.green);

  const CpuClusterKind(this.accent);

  final AppAccent accent;

  String label(DeviceStrings s) => switch (this) {
    prime => s.clusterPrime,
    performance => s.clusterPerformance,
    efficiency => s.clusterEfficiency,
  };
}

/// Cores that share a top speed.
final class CpuCluster {
  const CpuCluster(this.kind, this.cores);

  final CpuClusterKind kind;
  final List<CpuCore> cores;

  /// The top speed of the cluster, in kHz.
  int? get maxKhz => cores
      .map((c) => c.maxKhz)
      .whereType<int>()
      .fold<int?>(null, (a, b) => a == null || b > a ? b : a);

  /// The lowest floor among the cores, in kHz.
  int? get minKhz => cores
      .map((c) => c.minKhz)
      .whereType<int>()
      .fold<int?>(null, (a, b) => a == null || b < a ? b : a);

  /// The fastest current clock among the online cores, in kHz.
  int? get currentKhz => cores
      .where((c) => c.online != false)
      .map((c) => c.curKhz)
      .whereType<int>()
      .fold<int?>(null, (a, b) => a == null || b > a ? b : a);

  /// Groups the cores of a [CpuInfo] by top speed, fastest first. One group is the
  /// performance tier; two are performance and efficiency; three or more
  /// are prime (the single fastest group), performance (the middle ones)
  /// and efficiency (the slowest).
  static List<CpuCluster> group(CpuInfo cpu) {
    final groups = cpu.coreGroups;
    final n = groups.length;
    return [
      for (final (i, cores) in groups.indexed)
        CpuCluster(switch ((n, i)) {
          (1, _) => CpuClusterKind.performance,
          (_, 0) when n >= 3 => CpuClusterKind.prime,
          (_, final j) when j == n - 1 => CpuClusterKind.efficiency,
          _ => CpuClusterKind.performance,
        }, cores),
    ];
  }
}
