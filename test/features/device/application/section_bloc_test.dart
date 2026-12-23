import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device/application/section_bloc.dart';

class _Sequence implements UseCase<int, NoParams> {
  _Sequence(this.results);

  final List<Result<int>> results;
  var calls = 0;

  @override
  Future<Result<int>> call(NoParams params) async {
    final i = calls < results.length ? calls : results.length - 1;
    calls++;
    return results[i];
  }
}

void main() {
  const poll = Duration(milliseconds: 10);

  blocTest<SectionBloc<int>, SectionState<int>>(
    'reads once without an interval',
    build: () => SectionBloc<int>(_Sequence([const Success(1)])),
    act: (b) => b.add(const SectionStarted()),
    wait: const Duration(milliseconds: 40),
    expect: () => [
      const SectionState<int>(status: SectionStatus.ready, data: 1, reads: 1),
    ],
  );

  blocTest<SectionBloc<int>, SectionState<int>>(
    'a first failure is shown',
    build: () => SectionBloc<int>(
      _Sequence([const ResultFailure(UnavailableFailure())]),
    ),
    act: (b) => b.add(const SectionStarted()),
    expect: () => [
      const SectionState<int>(
        status: SectionStatus.failure,
        failure: UnavailableFailure(),
      ),
    ],
  );

  blocTest<SectionBloc<int>, SectionState<int>>(
    'polls, plots the sample and keeps only the latest points',
    build: () => SectionBloc<int>(
      _Sequence([const Success(1), const Success(2), const Success(3)]),
      interval: poll,
      sample: (v) => v.toDouble(),
      historyLimit: 2,
    ),
    act: (b) => b.add(const SectionStarted()),
    wait: const Duration(milliseconds: 25),
    verify: (b) {
      expect(b.state.history, [2, 3]);
      expect(b.state.data, 3);
      expect(b.state.reads, 3);
    },
  );

  blocTest<SectionBloc<int>, SectionState<int>>(
    'keeps the extra lanes, a slot with no reading as null',
    build: () => SectionBloc<int>(
      _Sequence([const Success(1), const Success(2), const Success(3)]),
      interval: poll,
      lanes: [(v) => v * 10.0, (v) => v.isOdd ? null : v.toDouble()],
      historyLimit: 2,
    ),
    act: (b) => b.add(const SectionStarted()),
    wait: const Duration(milliseconds: 25),
    verify: (b) {
      expect(b.state.lanes, [
        [20, 30],
        [2, null],
      ]);
    },
  );

  blocTest<SectionBloc<int>, SectionState<int>>(
    'a failed refresh keeps the last reading',
    build: () => SectionBloc<int>(
      _Sequence([const Success(1), const ResultFailure(UnexpectedFailure())]),
      interval: poll,
    ),
    act: (b) => b.add(const SectionStarted()),
    wait: const Duration(milliseconds: 25),
    verify: (b) {
      expect(b.state.status, SectionStatus.ready);
      expect(b.state.data, 1);
      // Only successful reads count.
      expect(b.state.reads, 1);
    },
  );

  test('stops polling while paused and resumes with a read', () async {
    final read = _Sequence([const Success(1)]);
    final bloc = SectionBloc<int>(read, interval: poll);
    bloc.add(const SectionStarted());
    await Future<void>.delayed(const Duration(milliseconds: 25));
    bloc.add(const SectionPaused());
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final paused = read.calls;
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(read.calls, paused);

    bloc.add(const SectionResumed());
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(read.calls, greaterThan(paused));
    await bloc.close();
  });
}
