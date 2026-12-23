import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';
import 'package:spectra/features/device/presentation/cpu_clusters.dart';
import 'package:spectra/features/device/presentation/device_strings_en.dart';

CpuInfo _cpu(List<int> maxes) => CpuInfo(
  cores: [
    for (final (i, m) in maxes.indexed)
      CpuCore(index: i, minKhz: 100, maxKhz: m, curKhz: m ~/ 2),
  ],
);

List<CpuClusterKind> _kinds(List<int> maxes) => [
  for (final c in CpuCluster.group(_cpu(maxes))) c.kind,
];

void main() {
  test('one group is the performance tier', () {
    expect(_kinds([2, 2]), [CpuClusterKind.performance]);
  });

  test('two groups are performance and efficiency', () {
    expect(_kinds([3, 1, 1]), [
      CpuClusterKind.performance,
      CpuClusterKind.efficiency,
    ]);
  });

  test('three groups add a prime core on top', () {
    expect(_kinds([3, 2, 2, 1]), [
      CpuClusterKind.prime,
      CpuClusterKind.performance,
      CpuClusterKind.efficiency,
    ]);
  });

  test('a cluster knows its range and its fastest online clock', () {
    final cluster = CpuCluster.group(_cpu([4, 4])).single;
    expect(cluster.minKhz, 100);
    expect(cluster.maxKhz, 4);
    expect(cluster.currentKhz, 2);
  });

  test('each tier has its colour and its name', () {
    expect(CpuClusterKind.prime.accent, AppAccent.violet);
    expect(CpuClusterKind.performance.accent, AppAccent.blue);
    expect(CpuClusterKind.efficiency.accent, AppAccent.green);
    expect(
      CpuClusterKind.efficiency.label(const DeviceStringsEn()),
      'Efficiency',
    );
  });
}
