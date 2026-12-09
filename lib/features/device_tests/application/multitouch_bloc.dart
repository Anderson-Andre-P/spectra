import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/usecases/read_tests_overview.dart';

sealed class MultitouchEvent extends Equatable {
  const MultitouchEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened: read how many touches the phone reports.
final class MultitouchStarted extends MultitouchEvent {
  const MultitouchStarted();
}

/// Finger [id] touched the area at [p].
final class PointerDown extends MultitouchEvent {
  const PointerDown(this.id, this.p);

  final int id;
  final Offset p;

  @override
  List<Object?> get props => [id, p];
}

/// Finger [id], already down, moved to [p].
final class PointerMoved extends MultitouchEvent {
  const PointerMoved(this.id, this.p);

  final int id;
  final Offset p;

  @override
  List<Object?> get props => [id, p];
}

/// Finger [id] left the screen.
final class PointerUp extends MultitouchEvent {
  const PointerUp(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

/// "Repetir": no finger and nothing seen yet.
final class MultitouchReset extends MultitouchEvent {
  const MultitouchReset();
}

final class MultitouchState extends Equatable {
  const MultitouchState({
    this.pointers = const {},
    this.maxSeen = 0,
    this.maxTouchPoints,
  });

  /// The fingers on the area now, in the order they landed.
  final Map<int, Offset> pointers;

  /// The most fingers seen on the area at once since the last reset.
  final int maxSeen;

  /// Simultaneous touches the phone reports; null when unknown.
  final int? maxTouchPoints;

  /// The test passes at [MultitouchBloc.minPointers] fingers at once.
  bool get passed => maxSeen >= MultitouchBloc.minPointers;

  MultitouchState copyWith({Map<int, Offset>? pointers, int? maxSeen}) =>
      MultitouchState(
        pointers: pointers ?? this.pointers,
        maxSeen: maxSeen ?? this.maxSeen,
        maxTouchPoints: maxTouchPoints,
      );

  @override
  List<Object?> get props => [pointers, maxSeen, maxTouchPoints];
}

/// The multitouch test (frame 40): the fingers on the area and the most
/// seen at once. It passes at [minPointers] fingers together.
class MultitouchBloc extends Bloc<MultitouchEvent, MultitouchState> {
  MultitouchBloc(this._read) : super(const MultitouchState()) {
    on<MultitouchStarted>(_onStarted);
    on<PointerDown>((event, emit) {
      final pointers = {...state.pointers, event.id: event.p};
      emit(
        state.copyWith(
          pointers: pointers,
          maxSeen: math.max(state.maxSeen, pointers.length),
        ),
      );
    });
    on<PointerMoved>((event, emit) {
      if (!state.pointers.containsKey(event.id)) return;
      emit(state.copyWith(pointers: {...state.pointers, event.id: event.p}));
    });
    on<PointerUp>((event, emit) {
      if (!state.pointers.containsKey(event.id)) return;
      emit(state.copyWith(pointers: {...state.pointers}..remove(event.id)));
    });
    on<MultitouchReset>(
      (_, emit) => emit(MultitouchState(maxTouchPoints: state.maxTouchPoints)),
    );
  }

  /// Fingers at once that pass the test.
  static const minPointers = 2;

  final ReadTestsOverview _read;

  Future<void> _onStarted(
    MultitouchStarted event,
    Emitter<MultitouchState> emit,
  ) async {
    final result = await _read(const NoParams());
    // Unknown (or unreadable) leaves the limit out of the caption.
    if (result case Success(:final value)) {
      emit(
        MultitouchState(
          pointers: state.pointers,
          maxSeen: state.maxSeen,
          maxTouchPoints: value.capabilities.maxTouchPoints,
        ),
      );
    }
  }
}
