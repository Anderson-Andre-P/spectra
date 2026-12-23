import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/features/device_tests/application/test_session_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/device_test.dart';
import 'package:spectra/features/device_tests/domain/entities/test_capabilities.dart';
import 'package:spectra/features/device_tests/domain/entities/test_run.dart';
import 'package:spectra/features/device_tests/domain/entities/tests_overview.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_capabilities_repository.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_results_repository.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_tests_overview.dart';
import 'package:spectra/features/device_tests/domain/usecases/save_test_result.dart';

class _Results implements TestResultsRepository {
  final runs = <DeviceTest, TestRun>{};
  final saved = <TestRun>[];
  Object? saveError;
  Object? readError;

  @override
  Future<Map<DeviceTest, TestRun>> all() async {
    final e = readError;
    if (e != null) throw e;
    return Map.of(runs);
  }

  @override
  Future<void> save(TestRun run) async {
    final e = saveError;
    if (e != null) throw e;
    saved.add(run);
    runs[run.test] = run;
  }

  @override
  Stream<void> get changes => const Stream.empty();
}

class _Capabilities implements TestCapabilitiesRepository {
  TestCapabilities value = const TestCapabilities();

  @override
  Future<TestCapabilities> read() async => value;
}

final _at = DateTime(2026, 12, 9, 14, 32);
final _earlier = DateTime(2026, 12, 8, 9, 5);

void main() {
  late _Results results;
  late _Capabilities capabilities;

  setUp(() {
    results = _Results();
    capabilities = _Capabilities();
  });

  TestSessionBloc build(List<DeviceTest> tests) => TestSessionBloc(
    tests,
    ReadTestsOverview(results, capabilities),
    SaveTestResult(results),
    now: () => _at,
  );

  group('TestSessionStarted', () {
    blocTest<TestSessionBloc, TestSessionState>(
      'reads the next available test and the summary',
      setUp: () => results.runs[DeviceTest.display] = TestRun(
        test: DeviceTest.display,
        result: TestResult.passed,
        at: _earlier,
      ),
      build: () => build([DeviceTest.display]),
      act: (b) => b.add(const TestSessionStarted()),
      expect: () => [
        TestSessionState(
          phase: TestPhase.running,
          next: DeviceTest.touchscreen,
          summary: TestsSummary(
            passed: 1,
            failed: 0,
            tested: 1,
            available: 26,
            last: _earlier,
          ),
        ),
      ],
    );

    blocTest<TestSessionBloc, TestSessionState>(
      'skips unavailable tests for next (iOS chain ends at multitouch)',
      setUp: () => capabilities.value = const TestCapabilities.flutterOnly(),
      build: () => build([DeviceTest.multitouch]),
      act: (b) => b.add(const TestSessionStarted()),
      expect: () => [
        const TestSessionState(
          phase: TestPhase.running,
          summary: TestsSummary(passed: 0, failed: 0, tested: 0, available: 3),
        ),
      ],
    );
  });

  group('TestFinished', () {
    blocTest<TestSessionBloc, TestSessionState>(
      "saves a run at the clock's time and shows the result",
      build: () => build([DeviceTest.display]),
      act: (b) => b
        ..add(const TestSessionStarted())
        ..add(const TestFinished(TestResult.passed)),
      skip: 1,
      expect: () => [
        TestSessionState(
          phase: TestPhase.result,
          run: TestRun(
            test: DeviceTest.display,
            result: TestResult.passed,
            at: _at,
          ),
          next: DeviceTest.touchscreen,
          summary: TestsSummary(
            passed: 1,
            failed: 0,
            tested: 1,
            available: 26,
            last: _at,
          ),
        ),
      ],
      verify: (_) => expect(results.saved, [
        TestRun(test: DeviceTest.display, result: TestResult.passed, at: _at),
      ]),
    );

    blocTest<TestSessionBloc, TestSessionState>(
      'saves the result for every test of the session',
      build: () => build([DeviceTest.volumeUp, DeviceTest.volumeDown]),
      act: (b) => b.add(const TestFinished(TestResult.failed)),
      verify: (b) {
        expect(results.saved.map((r) => (r.test, r.result)), [
          (DeviceTest.volumeUp, TestResult.failed),
          (DeviceTest.volumeDown, TestResult.failed),
        ]);
        expect(b.state.phase, TestPhase.result);
        expect(b.state.summary?.failed, 2);
        // The proximity test comes after volume down.
        expect(b.state.next, DeviceTest.powerButton);
      },
    );

    blocTest<TestSessionBloc, TestSessionState>(
      'a save failure still shows the result, counting the run',
      setUp: () => results.saveError = const UnavailableException('disk full'),
      build: () => build([DeviceTest.display]),
      act: (b) => b.add(const TestFinished(TestResult.passed)),
      expect: () => [
        TestSessionState(
          phase: TestPhase.result,
          run: TestRun(
            test: DeviceTest.display,
            result: TestResult.passed,
            at: _at,
          ),
          next: DeviceTest.touchscreen,
          summary: TestsSummary(
            passed: 1,
            failed: 0,
            tested: 1,
            available: 26,
            last: _at,
          ),
        ),
      ],
    );

    blocTest<TestSessionBloc, TestSessionState>(
      'a read failure still shows the result, without a summary',
      setUp: () => results.readError = const UnavailableException('broken'),
      build: () => build([DeviceTest.display]),
      act: (b) => b.add(const TestFinished(TestResult.failed)),
      expect: () => [
        TestSessionState(
          phase: TestPhase.result,
          run: TestRun(
            test: DeviceTest.display,
            result: TestResult.failed,
            at: _at,
          ),
        ),
      ],
    );

    blocTest<TestSessionBloc, TestSessionState>(
      'a second finish while the result shows saves nothing more',
      build: () => build([DeviceTest.display]),
      act: (b) => b
        ..add(const TestFinished(TestResult.passed))
        ..add(const TestFinished(TestResult.failed)),
      verify: (b) {
        expect(results.saved, hasLength(1));
        expect(b.state.run?.result, TestResult.passed);
      },
    );
  });

  group('TestSkipped', () {
    blocTest<TestSessionBloc, TestSessionState>(
      'saves skipped and leaves',
      build: () => build([DeviceTest.display]),
      act: (b) => b
        ..add(const TestSessionStarted())
        ..add(const TestSkipped()),
      skip: 1,
      expect: () => [
        isA<TestSessionState>()
            .having((s) => s.phase, 'phase', TestPhase.left)
            .having((s) => s.next, 'next', DeviceTest.touchscreen),
      ],
      verify: (_) => expect(results.saved, [
        TestRun(test: DeviceTest.display, result: TestResult.skipped, at: _at),
      ]),
    );

    blocTest<TestSessionBloc, TestSessionState>(
      'keeps a part that already passed (volume up passed, then Pular)',
      build: () => build([DeviceTest.volumeUp, DeviceTest.volumeDown]),
      act: (b) => b
        ..add(const TestPartPassed(DeviceTest.volumeUp))
        ..add(const TestSkipped()),
      verify: (b) {
        expect(results.saved.map((r) => (r.test, r.result)), [
          (DeviceTest.volumeUp, TestResult.passed),
          (DeviceTest.volumeDown, TestResult.skipped),
        ]);
        expect(b.state.phase, TestPhase.left);
      },
    );

    blocTest<TestSessionBloc, TestSessionState>(
      'leaves even when the save fails',
      setUp: () => results.saveError = const UnavailableException('disk full'),
      build: () => build([DeviceTest.display]),
      act: (b) => b.add(const TestSkipped()),
      verify: (b) => expect(b.state.phase, TestPhase.left),
    );
  });

  group('TestPartPassed', () {
    blocTest<TestSessionBloc, TestSessionState>(
      'saves passed for that test only and keeps running',
      build: () => build([DeviceTest.volumeUp, DeviceTest.volumeDown]),
      act: (b) => b.add(const TestPartPassed(DeviceTest.volumeDown)),
      expect: () => const <TestSessionState>[],
      verify: (b) {
        expect(results.saved, [
          TestRun(
            test: DeviceTest.volumeDown,
            result: TestResult.passed,
            at: _at,
          ),
        ]);
        expect(b.state.phase, TestPhase.running);
      },
    );
  });

  group('TestRepeated', () {
    blocTest<TestSessionBloc, TestSessionState>(
      'returns to running without saving',
      build: () => build([DeviceTest.display]),
      act: (b) async {
        b.add(const TestFinished(TestResult.failed));
        await Future<void>.delayed(Duration.zero);
        results.saved.clear();
        b.add(const TestRepeated());
      },
      skip: 1,
      expect: () => [
        isA<TestSessionState>()
            .having((s) => s.phase, 'phase', TestPhase.running)
            .having((s) => s.run, 'run', isNull)
            .having((s) => s.next, 'next', DeviceTest.touchscreen),
      ],
      verify: (_) => expect(results.saved, isEmpty),
    );

    blocTest<TestSessionBloc, TestSessionState>(
      'is ignored while the test runs',
      build: () => build([DeviceTest.display]),
      act: (b) => b.add(const TestRepeated()),
      expect: () => const <TestSessionState>[],
    );

    blocTest<TestSessionBloc, TestSessionState>(
      'Passou, Repetir, Pular keeps passed',
      build: () => build([DeviceTest.display]),
      act: (b) => b
        ..add(const TestFinished(TestResult.passed))
        ..add(const TestRepeated())
        ..add(const TestSkipped()),
      verify: (b) {
        expect(results.saved.map((r) => (r.test, r.result)), [
          (DeviceTest.display, TestResult.passed),
        ]);
        expect(results.runs[DeviceTest.display]?.result, TestResult.passed);
        expect(b.state.phase, TestPhase.left);
      },
    );

    blocTest<TestSessionBloc, TestSessionState>(
      'a passed volume key survives Repetir and Pular',
      build: () => build([DeviceTest.volumeUp, DeviceTest.volumeDown]),
      act: (b) => b
        ..add(const TestPartPassed(DeviceTest.volumeUp))
        ..add(const TestRepeated())
        ..add(const TestSkipped()),
      verify: (_) => expect(results.saved.map((r) => (r.test, r.result)), [
        (DeviceTest.volumeUp, TestResult.passed),
        (DeviceTest.volumeDown, TestResult.skipped),
      ]),
    );
  });

  group('TestNextRequested', () {
    blocTest<TestSessionBloc, TestSessionState>(
      'leaves once from the result, saving nothing more',
      build: () => build([DeviceTest.display]),
      act: (b) async {
        b.add(const TestFinished(TestResult.passed));
        await Future<void>.delayed(Duration.zero);
        b
          ..add(const TestNextRequested())
          ..add(const TestNextRequested());
      },
      skip: 1,
      expect: () => [
        isA<TestSessionState>()
            .having((s) => s.phase, 'phase', TestPhase.left)
            .having((s) => s.next, 'next', DeviceTest.touchscreen),
      ],
      verify: (_) => expect(results.saved, hasLength(1)),
    );

    blocTest<TestSessionBloc, TestSessionState>(
      'is ignored while the test runs',
      build: () => build([DeviceTest.display]),
      act: (b) => b.add(const TestNextRequested()),
      expect: () => const <TestSessionState>[],
    );
  });

  group('TestMarkedNotTested', () {
    blocTest<TestSessionBloc, TestSessionState>(
      'saves skipped and stays running',
      build: () => build([DeviceTest.microphone]),
      act: (b) => b.add(const TestMarkedNotTested()),
      expect: () => const <TestSessionState>[],
      verify: (b) {
        expect(results.saved, [
          TestRun(
            test: DeviceTest.microphone,
            result: TestResult.skipped,
            at: _at,
          ),
        ]);
        expect(b.state.phase, TestPhase.running);
      },
    );
  });

  test('events after leaving save nothing', () async {
    final bloc = build([DeviceTest.display]);
    final left = Completer<void>();
    final sub = bloc.stream.listen((s) {
      if (s.phase == TestPhase.left && !left.isCompleted) left.complete();
    });
    bloc.add(const TestSkipped());
    await left.future;
    results.saved.clear();
    bloc
      ..add(const TestFinished(TestResult.passed))
      ..add(const TestMarkedNotTested());
    await Future<void>.delayed(Duration.zero);
    expect(results.saved, isEmpty);
    expect(bloc.state.phase, TestPhase.left);
    await sub.cancel();
    await bloc.close();
  });
}
