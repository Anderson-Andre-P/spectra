import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/test_capabilities.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/domain/entities/tests_overview.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_capabilities_repository.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_results_repository.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_tests_overview.dart';
import 'package:spectra/features/device_tests/domain/usecases/save_test_result.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_test_results.dart';

final _run = TestRun(
  test: DeviceTest.display,
  result: TestResult.passed,
  at: DateTime.fromMillisecondsSinceEpoch(1),
);

class _Results implements TestResultsRepository {
  _Results({this.fail = false});

  final bool fail;
  final saved = <TestRun>[];
  final _changes = Stream<void>.value(null);

  @override
  Future<Map<DeviceTest, TestRun>> all() async {
    if (fail) throw const AppException('boom');
    return {for (final r in saved) r.test: r};
  }

  @override
  Future<void> save(TestRun run) async {
    if (fail) throw const AppException('boom');
    saved.add(run);
  }

  @override
  Stream<void> get changes => _changes;
}

class _Capabilities implements TestCapabilitiesRepository {
  @override
  Future<TestCapabilities> read() async => const TestCapabilities();
}

void main() {
  test('ReadTestsOverview joins the runs and the capabilities', () async {
    final results = _Results()..saved.add(_run);

    final result = await ReadTestsOverview(results, _Capabilities())(
      const NoParams(),
    );

    final overview = (result as Success<TestsOverview>).value;
    expect(overview.runs, {DeviceTest.display: _run});
    expect(overview.capabilities, const TestCapabilities());
  });

  test('ReadTestsOverview turns a throw into a failure', () async {
    final result = await ReadTestsOverview(
      _Results(fail: true),
      _Capabilities(),
    )(const NoParams());

    expect(result, isA<ResultFailure<TestsOverview>>());
  });

  test('SaveTestResult saves and succeeds', () async {
    final results = _Results();

    final result = await SaveTestResult(results)(_run);

    expect(result, isA<Success<void>>());
    expect(results.saved, [_run]);
  });

  test('SaveTestResult turns a throw into a failure', () async {
    final result = await SaveTestResult(_Results(fail: true))(_run);

    expect(result, isA<ResultFailure<void>>());
    expect((result as ResultFailure<void>).failure, isA<Failure>());
  });

  test('WatchTestResults exposes the repository changes', () async {
    await expectLater(WatchTestResults(_Results())(), emits(null));
  });
}
