import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/application/display_test_bloc.dart';

void main() {
  test('starts on the first step', () {
    expect(DisplayTestBloc().state.index, 0);
  });

  group('DisplayColorTapped', () {
    blocTest<DisplayTestBloc, DisplayTestState>(
      'steps through the six steps',
      build: DisplayTestBloc.new,
      act: (bloc) {
        for (var i = 0; i < 5; i++) {
          bloc.add(const DisplayColorTapped());
        }
      },
      expect: () => [for (var i = 1; i < 6; i++) DisplayTestState(index: i)],
    );

    blocTest<DisplayTestBloc, DisplayTestState>(
      'wraps from the last step to the first',
      build: DisplayTestBloc.new,
      seed: () => const DisplayTestState(index: 5),
      act: (bloc) => bloc.add(const DisplayColorTapped()),
      expect: () => [const DisplayTestState()],
    );
  });
}
