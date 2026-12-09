import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class DisplayTestEvent extends Equatable {
  const DisplayTestEvent();

  @override
  List<Object?> get props => const [];
}

/// The panel was tapped: show the next colour (after the last, the first).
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

/// The display test (frame 38): which of its [colorCount] colours the
/// panel shows. The person ends it with "Falhou" or "Passou".
class DisplayTestBloc extends Bloc<DisplayTestEvent, DisplayTestState> {
  DisplayTestBloc({this.colorCount = defaultColorCount})
    : assert(colorCount > 0, 'the panel needs at least one colour'),
      super(const DisplayTestState()) {
    on<DisplayColorTapped>(
      (event, emit) =>
          emit(DisplayTestState(index: (state.index + 1) % colorCount)),
    );
  }

  /// Red, green, blue, white and black.
  static const defaultColorCount = 5;

  final int colorCount;
}
