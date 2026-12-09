import 'dart:ui';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device_tests/application/touch_grid_bloc.dart';

// 6 × 8 cells of 10 × 10.
const _area = Size(60, 80);

void main() {
  test('starts with 48 untouched cells', () {
    final state = TouchGridBloc().state;
    expect(state.total, 48);
    expect(state.touched, isEmpty);
    expect(state.complete, isFalse);
  });

  group('TouchGridPointer', () {
    blocTest<TouchGridBloc, TouchGridState>(
      'a touch marks the cell under it',
      build: TouchGridBloc.new,
      act: (bloc) => bloc.add(const TouchGridPointer(Offset(15, 25), _area)),
      expect: () => [
        const TouchGridState(total: 48, touched: {13}),
      ],
    );

    blocTest<TouchGridBloc, TouchGridState>(
      'a drag across a row marks its 6 cells, even in one jump',
      build: TouchGridBloc.new,
      act: (bloc) => bloc
        ..add(const TouchGridPointer(Offset(1, 5), _area))
        ..add(const TouchGridPointer(Offset(59, 5), _area)),
      expect: () => [
        const TouchGridState(total: 48, touched: {0}),
        const TouchGridState(total: 48, touched: {0, 1, 2, 3, 4, 5}),
      ],
    );

    blocTest<TouchGridBloc, TouchGridState>(
      'a new touch after lifting does not join the two',
      build: TouchGridBloc.new,
      act: (bloc) => bloc
        ..add(const TouchGridPointer(Offset(1, 5), _area))
        ..add(const TouchGridPointerUp())
        ..add(const TouchGridPointer(Offset(59, 5), _area)),
      expect: () => [
        const TouchGridState(total: 48, touched: {0}),
        const TouchGridState(total: 48, touched: {0, 5}),
      ],
    );

    blocTest<TouchGridBloc, TouchGridState>(
      'two fingers drag apart, each from its own place',
      build: TouchGridBloc.new,
      act: (bloc) => bloc
        ..add(const TouchGridPointer(Offset(5, 5), _area, pointer: 1))
        ..add(const TouchGridPointer(Offset(5, 75), _area, pointer: 2))
        ..add(const TouchGridPointer(Offset(15, 5), _area, pointer: 1)),
      expect: () => [
        const TouchGridState(total: 48, touched: {0}),
        const TouchGridState(total: 48, touched: {0, 42}),
        const TouchGridState(total: 48, touched: {0, 42, 1}),
      ],
    );

    blocTest<TouchGridBloc, TouchGridState>(
      'a pointer outside the area is ignored',
      build: TouchGridBloc.new,
      act: (bloc) => bloc
        ..add(const TouchGridPointer(Offset(-1, 5), _area, pointer: 1))
        ..add(const TouchGridPointer(Offset(60, 5), _area, pointer: 2))
        ..add(const TouchGridPointer(Offset(5, 80), _area, pointer: 3)),
      expect: () => <TouchGridState>[],
    );

    blocTest<TouchGridBloc, TouchGridState>(
      'touching all 48 cells completes the grid',
      build: TouchGridBloc.new,
      act: (bloc) {
        for (var row = 0; row < 8; row++) {
          bloc
            ..add(TouchGridPointer(Offset(1, row * 10 + 5), _area))
            ..add(TouchGridPointer(Offset(59, row * 10 + 5), _area))
            ..add(const TouchGridPointerUp());
        }
      },
      verify: (bloc) {
        expect(bloc.state.touched, hasLength(48));
        expect(bloc.state.complete, isTrue);
      },
    );
  });

  group('TouchGridReset', () {
    blocTest<TouchGridBloc, TouchGridState>(
      'clears every cell and forgets the finger',
      build: TouchGridBloc.new,
      act: (bloc) => bloc
        ..add(const TouchGridPointer(Offset(1, 5), _area))
        ..add(const TouchGridReset())
        ..add(const TouchGridPointer(Offset(59, 5), _area)),
      expect: () => [
        const TouchGridState(total: 48, touched: {0}),
        const TouchGridState(total: 48),
        const TouchGridState(total: 48, touched: {5}),
      ],
    );
  });
}
