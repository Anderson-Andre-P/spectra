import 'package:equatable/equatable.dart';

import 'device_test.dart';
import 'test_capabilities.dart';
import 'test_run.dart';

/// Counts over the available tests only.
final class TestsSummary extends Equatable {
  const TestsSummary({
    required this.passed,
    required this.failed,
    required this.tested,
    required this.available,
    this.last,
  });

  final int passed;
  final int failed;

  /// Available tests whose last result is passed or failed.
  final int tested;
  final int available;

  /// When the newest run of an available test happened.
  final DateTime? last;

  @override
  List<Object?> get props => [passed, failed, tested, available, last];
}

/// The stored results plus what the phone can run.
final class TestsOverview extends Equatable {
  const TestsOverview({required this.runs, required this.capabilities});

  final Map<DeviceTest, TestRun> runs;
  final TestCapabilities capabilities;

  TestsSummary get summary {
    var passed = 0;
    var failed = 0;
    DateTime? last;
    final available = capabilities.available;
    for (final t in available) {
      final run = runs[t];
      if (run == null) continue;
      switch (run.result) {
        case TestResult.passed:
          passed++;
        case TestResult.failed:
          failed++;
        case TestResult.skipped:
          break;
      }
      if (last == null || run.at.isAfter(last)) last = run.at;
    }
    return TestsSummary(
      passed: passed,
      failed: failed,
      tested: passed + failed,
      available: available.length,
      last: last,
    );
  }

  DeviceTest? get firstAvailable {
    final list = capabilities.available;
    return list.isEmpty ? null : list.first;
  }

  /// The next available test after [after], in enum order. Volume down is
  /// skipped while volume up is available, because they share one screen.
  DeviceTest? nextAvailable(DeviceTest after) {
    for (var i = after.index + 1; i < DeviceTest.values.length; i++) {
      final t = DeviceTest.values[i];
      if (t == DeviceTest.volumeDown &&
          capabilities.isAvailable(DeviceTest.volumeUp)) {
        continue;
      }
      if (capabilities.isAvailable(t)) return t;
    }
    return null;
  }

  @override
  List<Object?> get props => [runs, capabilities];
}
