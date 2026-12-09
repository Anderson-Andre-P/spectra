import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/tests_overview.dart';
import '../domain/usecases/read_tests_overview.dart';
import '../domain/usecases/watch_test_results.dart';

sealed class TestsListEvent extends Equatable {
  const TestsListEvent();

  @override
  List<Object?> get props => const [];
}

/// The list (or the Home shortcut) is shown: read the overview, then read it
/// again whenever a result is saved, until the bloc closes.
final class TestsListStarted extends TestsListEvent {
  const TestsListStarted();
}

/// Read the overview again ("Tentar de novo", or a result was saved).
final class TestsListRefreshed extends TestsListEvent {
  const TestsListRefreshed();
}

enum TestsListStatus { loading, ready, failure }

final class TestsListState extends Equatable {
  const TestsListState({this.status = TestsListStatus.loading, this.overview});

  final TestsListStatus status;

  /// The stored results and what the phone can run; null until read.
  final TestsOverview? overview;

  @override
  List<Object?> get props => [status, overview];
}

/// The tests list and the Home shortcut: the last result of every test,
/// kept current while a test screen saves results on top of it.
class TestsListBloc extends Bloc<TestsListEvent, TestsListState> {
  TestsListBloc(this._read, this._watch) : super(const TestsListState()) {
    on<TestsListStarted>(_onStarted);
    // One read at a time, in order: a slow read cannot land after a newer
    // one and show older results.
    on<TestsListRefreshed>(
      (_, emit) => _load(emit),
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  final ReadTestsOverview _read;
  final WatchTestResults _watch;

  bool _watching = false;

  Future<void> _onStarted(
    TestsListStarted event,
    Emitter<TestsListState> emit,
  ) async {
    if (_watching) return;
    _watching = true;
    await _load(emit);
    // Lives until the bloc closes, which cancels the subscription.
    await emit.onEach<void>(
      _watch(),
      onData: (_) => add(const TestsListRefreshed()),
    );
  }

  Future<void> _load(Emitter<TestsListState> emit) async {
    if (state.status == TestsListStatus.failure) {
      emit(const TestsListState());
    }
    final result = await _read(const NoParams());
    switch (result) {
      case Success(:final value):
        emit(TestsListState(status: TestsListStatus.ready, overview: value));
      case ResultFailure():
        // A failed re-read keeps the results already on screen.
        if (state.overview == null) {
          emit(const TestsListState(status: TestsListStatus.failure));
        }
    }
  }
}
