import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/features/device_tests/application/multitouch_bloc.dart';
import 'package:spectra/features/device_tests/domain/entities/test_capabilities.dart';
import 'package:spectra/features/device_tests/domain/repositories/test_capabilities_repository.dart';
import 'package:spectra/features/device_tests/domain/usecases/read_tests_overview.dart';

import '../presentation/pages/test_page_harness.dart';

class _FailingCapabilities implements TestCapabilitiesRepository {
  @override
  Future<TestCapabilities> read() async =>
      throw const UnavailableException('no channel');
}

MultitouchBloc _bloc([TestCapabilities caps = const TestCapabilities()]) =>
    MultitouchBloc(
      ReadTestsOverview(FakeTestResults(), FakeTestCapabilities(caps)),
    );

const _a = Offset(10, 10);
const _b = Offset(50, 50);

void main() {
  group('MultitouchStarted', () {
    blocTest<MultitouchBloc, MultitouchState>(
      'reads the touches the phone reports',
      build: () => _bloc(const TestCapabilities(maxTouchPoints: 10)),
      act: (bloc) => bloc.add(const MultitouchStarted()),
      expect: () => [const MultitouchState(maxTouchPoints: 10)],
    );

    blocTest<MultitouchBloc, MultitouchState>(
      'an unreadable count stays unknown',
      build: () => MultitouchBloc(
        ReadTestsOverview(FakeTestResults(), _FailingCapabilities()),
      ),
      act: (bloc) => bloc.add(const MultitouchStarted()),
      expect: () => <MultitouchState>[],
    );
  });

  group('pointers', () {
    blocTest<MultitouchBloc, MultitouchState>(
      'one finger is not enough',
      build: _bloc,
      act: (bloc) => bloc.add(const PointerDown(1, _a)),
      expect: () => [
        const MultitouchState(pointers: {1: _a}, maxSeen: 1),
      ],
      verify: (bloc) => expect(bloc.state.passed, isFalse),
    );

    blocTest<MultitouchBloc, MultitouchState>(
      'two fingers at once pass; lifting one keeps the most seen',
      build: _bloc,
      act: (bloc) => bloc
        ..add(const PointerDown(1, _a))
        ..add(const PointerDown(2, _b))
        ..add(const PointerUp(1)),
      expect: () => [
        const MultitouchState(pointers: {1: _a}, maxSeen: 1),
        const MultitouchState(pointers: {1: _a, 2: _b}, maxSeen: 2),
        const MultitouchState(pointers: {2: _b}, maxSeen: 2),
      ],
      verify: (bloc) => expect(bloc.state.passed, isTrue),
    );

    blocTest<MultitouchBloc, MultitouchState>(
      'two fingers one after the other do not pass',
      build: _bloc,
      act: (bloc) => bloc
        ..add(const PointerDown(1, _a))
        ..add(const PointerUp(1))
        ..add(const PointerDown(2, _b)),
      verify: (bloc) {
        expect(bloc.state.maxSeen, 1);
        expect(bloc.state.passed, isFalse);
      },
    );

    blocTest<MultitouchBloc, MultitouchState>(
      'a finger moves; an unknown one is ignored',
      build: _bloc,
      act: (bloc) => bloc
        ..add(const PointerDown(1, _a))
        ..add(const PointerMoved(1, _b))
        ..add(const PointerMoved(7, _a))
        ..add(const PointerUp(7)),
      expect: () => [
        const MultitouchState(pointers: {1: _a}, maxSeen: 1),
        const MultitouchState(pointers: {1: _b}, maxSeen: 1),
      ],
    );
  });

  group('MultitouchReset', () {
    blocTest<MultitouchBloc, MultitouchState>(
      'clears the fingers and the most seen, keeping the phone limit',
      build: _bloc,
      seed: () => const MultitouchState(
        pointers: {1: _a, 2: _b},
        maxSeen: 2,
        maxTouchPoints: 10,
      ),
      act: (bloc) => bloc.add(const MultitouchReset()),
      expect: () => [const MultitouchState(maxTouchPoints: 10)],
    );
  });
}
