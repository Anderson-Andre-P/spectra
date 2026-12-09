import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/device_test.dart';
import '../domain/entities/test_run.dart';
import '../domain/entities/tests_overview.dart';
import '../domain/usecases/read_tests_overview.dart';
import '../domain/usecases/save_test_result.dart';

sealed class TestSessionEvent extends Equatable {
  const TestSessionEvent();

  @override
  List<Object?> get props => const [];
}

/// The test screen opened: read which test comes next and the counts.
final class TestSessionStarted extends TestSessionEvent {
  const TestSessionStarted();
}

/// The test ended with [result]; saved for every test of the session.
final class TestFinished extends TestSessionEvent {
  const TestFinished(this.result);

  final TestResult result;

  @override
  List<Object?> get props => [result];
}

/// One test of a shared screen passed on its own (volume + or −).
final class TestPartPassed extends TestSessionEvent {
  const TestPartPassed(this.test);

  final DeviceTest test;

  @override
  List<Object?> get props => [test];
}

/// "Pular": saves `skipped` for each test not saved in this session, then
/// leaves.
final class TestSkipped extends TestSessionEvent {
  const TestSkipped();
}

/// The test cannot run (a permission was refused): saves `skipped` and
/// stays on the screen, so the person can retry.
final class TestMarkedNotTested extends TestSessionEvent {
  const TestMarkedNotTested();
}

/// "Repetir" on the result: back to the running test, saving nothing.
/// Ignored while the test runs.
final class TestRepeated extends TestSessionEvent {
  const TestRepeated();
}

/// "Próximo teste" or "Concluir" on the result: leave once, saving
/// nothing more.
final class TestNextRequested extends TestSessionEvent {
  const TestNextRequested();
}

enum TestPhase {
  running,
  result,

  /// One-shot: the page navigates to [TestSessionState.next] or the list.
  left,
}

final class TestSessionState extends Equatable {
  const TestSessionState({
    this.phase = TestPhase.running,
    this.run,
    this.summary,
    this.next,
  });

  final TestPhase phase;

  /// The run the result state shows; null while running.
  final TestRun? run;

  /// Counts over the available tests, this session's runs included; null
  /// until read (or when the stored results cannot be read).
  final TestsSummary? summary;

  /// The next available test after the session's last one; null on the
  /// last available test (the page then shows "Concluir").
  final DeviceTest? next;

  TestSessionState copyWith({
    TestPhase? phase,
    TestRun? Function()? run,
    TestsSummary? summary,
    DeviceTest? next,
  }) => TestSessionState(
    phase: phase ?? this.phase,
    run: run == null ? this.run : run(),
    summary: summary ?? this.summary,
    next: next ?? this.next,
  );

  @override
  List<Object?> get props => [phase, run, summary, next];
}

/// One test screen's session: saves its result(s) and tells the screen when
/// to show the result and when to leave. [tests] is one test, or volume +
/// and − together (they share a screen).
class TestSessionBloc extends Bloc<TestSessionEvent, TestSessionState> {
  TestSessionBloc(
    this._tests,
    this._read,
    this._save, {
    this._now = DateTime.now,
  }) : assert(_tests.isNotEmpty, 'a session needs at least one test'),
       super(const TestSessionState()) {
    // One at a time, in order: a save finishes before Pular counts what
    // was saved, and a double tap cannot interleave two finishes.
    on<TestSessionEvent>(
      (event, emit) => switch (event) {
        TestSessionStarted() => _onStarted(emit),
        TestFinished(:final result) => _onFinished(result, emit),
        TestPartPassed(:final test) => _onPartPassed(test),
        TestSkipped() => _onSkipped(emit),
        TestMarkedNotTested() => _onMarkedNotTested(),
        TestRepeated() => _onRepeated(emit),
        TestNextRequested() => _onNextRequested(emit),
      },
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  final List<DeviceTest> _tests;
  final ReadTestsOverview _read;
  final SaveTestResult _save;
  final DateTime Function() _now;

  /// The overview read last; it stands in when a later read fails.
  TestsOverview? _overview;

  /// Runs saved in this session; Pular leaves them as they are.
  final _saved = <DeviceTest, TestRun>{};

  bool get _left => state.phase == TestPhase.left;

  Future<void> _onStarted(Emitter<TestSessionState> emit) async {
    final overview = await _readOverview();
    if (overview == null || _left) return;
    emit(_withOverview(state, overview));
  }

  Future<void> _onFinished(
    TestResult result,
    Emitter<TestSessionState> emit,
  ) async {
    if (state.phase != TestPhase.running) return;
    final at = _now();
    for (final test in _tests) {
      await _store(TestRun(test: test, result: result, at: at));
    }
    final overview = await _readOverview();
    final run = TestRun(test: _tests.first, result: result, at: at);
    final shown = state.copyWith(phase: TestPhase.result, run: () => run);
    emit(overview == null ? shown : _withOverview(shown, overview));
  }

  Future<void> _onPartPassed(DeviceTest test) async {
    if (state.phase != TestPhase.running || !_tests.contains(test)) return;
    await _store(TestRun(test: test, result: TestResult.passed, at: _now()));
  }

  Future<void> _onSkipped(Emitter<TestSessionState> emit) async {
    if (_left) return;
    final at = _now();
    for (final test in _tests) {
      if (_saved.containsKey(test)) continue;
      await _store(TestRun(test: test, result: TestResult.skipped, at: at));
    }
    emit(state.copyWith(phase: TestPhase.left, run: () => null));
  }

  Future<void> _onMarkedNotTested() async {
    if (state.phase != TestPhase.running) return;
    final at = _now();
    for (final test in _tests) {
      // Not kept in [_saved]: a "Não testado" is no result, so Pular after
      // it still saves skipped (the same value).
      await _save(TestRun(test: test, result: TestResult.skipped, at: at));
    }
  }

  Future<void> _onRepeated(Emitter<TestSessionState> emit) async {
    // Only the result offers "Repetir" to the session; a running test
    // restarts its own bloc. What was saved stays saved, so a later Pular
    // never turns a pass into "Não testado".
    if (state.phase != TestPhase.result) return;
    emit(state.copyWith(phase: TestPhase.running, run: () => null));
  }

  Future<void> _onNextRequested(Emitter<TestSessionState> emit) async {
    if (state.phase != TestPhase.result) return;
    emit(state.copyWith(phase: TestPhase.left, run: () => null));
  }

  /// Saves [run]. A failed save is not shown: the result stays on screen
  /// and the counts still include it (see [_withOverview]).
  Future<void> _store(TestRun run) async {
    _saved[run.test] = run;
    await _save(run);
  }

  Future<TestsOverview?> _readOverview() async {
    final result = await _read(const NoParams());
    return switch (result) {
      Success(:final value) => _overview = value,
      ResultFailure() => _overview,
    };
  }

  /// [state] with the summary and next test of [overview], counting this
  /// session's runs even when saving them failed.
  TestSessionState _withOverview(
    TestSessionState state,
    TestsOverview overview,
  ) {
    final merged = TestsOverview(
      runs: {...overview.runs, ..._saved},
      capabilities: overview.capabilities,
    );
    return TestSessionState(
      phase: state.phase,
      run: state.run,
      summary: merged.summary,
      next: overview.nextAvailable(_tests.last),
    );
  }
}
