import 'package:equatable/equatable.dart';

import 'device_test.dart';

/// How a test run ended.
enum TestResult { passed, failed, skipped }

/// The last run of one [DeviceTest].
final class TestRun extends Equatable {
  const TestRun({required this.test, required this.result, required this.at});

  final DeviceTest test;
  final TestResult result;
  final DateTime at;

  @override
  List<Object?> get props => [test, result, at];
}
