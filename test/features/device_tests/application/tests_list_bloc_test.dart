import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/features/device_tests/application/tests_list_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/test_capabilities.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/domain/entities/tests_overview.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_capabilities_repository.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_results_repository.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_tests_overview.dart';
import 'package:spectra/features/device_tests/domain/usecases/watch_test_results.dart';

class _Results implements TestResultsRepository {
  final runs = <DeviceTest, TestRun>{};
  final controller = StreamController<void>.broadcast();
  Object? readError;
  var reads = 0;

  @override
  Future<Map<DeviceTest, TestRun>> all() async {
    reads++;
    final e = readError;
    if (e != null) throw e;
    return Map.of(runs);
  }

  @override
  Future<void> save(TestRun run) async {
    runs[run.test] = run;
    controller.add(null);
  }

  @override
  Stream<void> get changes => controller.stream;
}

class _Capabilities implements TestCapabilitiesRepository {
  @override
  Future<TestCapabilities> read() async => const TestCapabilities();
}

final _at = DateTime(2026, 12, 9, 14, 32);
final _passed = TestRun(
  test: DeviceTest.display,
  result: TestResult.passed,
  at: _at,
);

TestsOverview _overview(Map<DeviceTest, TestRun> runs) =>
    TestsOverview(runs: runs, capabilities: const TestCapabilities());

void main() {
  late _Results results;

  setUp(() => results = _Results());
  tearDown(() => results.controller.close());

  TestsListBloc build() => TestsListBloc(
    ReadTestsOverview(results, _Capabilities()),
    WatchTestResults(results),
  );

  test('starts loading with no overview', () {
    final bloc = build();
    expect(bloc.state, const TestsListState());
    expect(bloc.state.status, TestsListStatus.loading);
    expect(bloc.state.overview, isNull);
    bloc.close();
  });

  group('TestsListStarted', () {
    blocTest<TestsListBloc, TestsListState>(
      'reads the overview',
      setUp: () => results.runs[DeviceTest.display] = _passed,
      build: build,
      act: (bloc) => bloc.add(const TestsListStarted()),
      expect: () => [
        TestsListState(
          status: TestsListStatus.ready,
          overview: _overview({DeviceTest.display: _passed}),
        ),
      ],
    );

    blocTest<TestsListBloc, TestsListState>(
      'shows the failure when nothing could be read',
      setUp: () => results.readError = const UnavailableException('boom'),
      build: build,
      act: (bloc) => bloc.add(const TestsListStarted()),
      expect: () => [const TestsListState(status: TestsListStatus.failure)],
    );

    blocTest<TestsListBloc, TestsListState>(
      'reads again when a result is saved while the list is open',
      build: build,
      act: (bloc) async {
        bloc.add(const TestsListStarted());
        await Future<void>.delayed(Duration.zero);
        await results.save(_passed);
      },
      wait: const Duration(milliseconds: 10),
      expect: () => [
        TestsListState(status: TestsListStatus.ready, overview: _overview({})),
        TestsListState(
          status: TestsListStatus.ready,
          overview: _overview({DeviceTest.display: _passed}),
        ),
      ],
    );

    blocTest<TestsListBloc, TestsListState>(
      'a second start does not listen twice',
      build: build,
      act: (bloc) async {
        bloc
          ..add(const TestsListStarted())
          ..add(const TestsListStarted());
        await Future<void>.delayed(Duration.zero);
        await results.save(_passed);
      },
      wait: const Duration(milliseconds: 10),
      verify: (_) => expect(results.reads, 2),
    );

    test('closing stops listening for saved results', () async {
      final bloc = build()..add(const TestsListStarted());
      await Future<void>.delayed(Duration.zero);
      expect(results.controller.hasListener, isTrue);
      await bloc.close();
      expect(results.controller.hasListener, isFalse);
    });
  });

  group('TestsListRefreshed', () {
    blocTest<TestsListBloc, TestsListState>(
      'after a failure shows loading, then the overview',
      build: build,
      seed: () => const TestsListState(status: TestsListStatus.failure),
      act: (bloc) => bloc.add(const TestsListRefreshed()),
      expect: () => [
        const TestsListState(),
        TestsListState(status: TestsListStatus.ready, overview: _overview({})),
      ],
    );

    blocTest<TestsListBloc, TestsListState>(
      'a failed read keeps the overview on screen',
      setUp: () => results.readError = const UnavailableException('boom'),
      build: build,
      seed: () => TestsListState(
        status: TestsListStatus.ready,
        overview: _overview({}),
      ),
      act: (bloc) => bloc.add(const TestsListRefreshed()),
      expect: () => <TestsListState>[],
    );
  });
}
