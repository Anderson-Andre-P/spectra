import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class DisplayTestEvent extends Equatable {
  const DisplayTestEvent();

  @override
  List<Object?> get props => const [];
}

/// The run was tapped: show the next step (after the last, the first).
final class DisplayColorTapped extends DisplayTestEvent {
  const DisplayColorTapped();
}

final class DisplayTestState extends Equatable {
  const DisplayTestState({this.index = 0});

  /// The colour shown, from 0.
  final int index;

  @override
  List<Object?> get props => [index];
}

/// The display test: which of its [colorCount] steps the full-screen run
/// shows. The person ends the test with "Falhou" or "Passou".
class DisplayTestBloc extends Bloc<DisplayTestEvent, DisplayTestState> {
  DisplayTestBloc({this.colorCount = defaultColorCount})
    : assert(colorCount > 0, 'the run needs at least one step'),
      super(const DisplayTestState()) {
    on<DisplayColorTapped>(
      (event, emit) =>
          emit(DisplayTestState(index: (state.index + 1) % colorCount)),
    );
  }

  /// Red, green, blue, white, black and a gradient.
  static const defaultColorCount = 6;

  final int colorCount;
}
